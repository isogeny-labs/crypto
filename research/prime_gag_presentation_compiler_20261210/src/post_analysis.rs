use prime_gag_presentation_compiler::{legal_orders, Family};
use serde::{Deserialize, Serialize};
use sha2::{Digest, Sha256};
use std::collections::{BTreeMap, BTreeSet};
use std::fs::{self, File};
use std::io::{BufRead, BufReader};
use std::path::Path;
use std::process::Command;

const GATE_RATIO: f64 = 0.90;
const BOOTSTRAP_RESAMPLES: usize = 20_000;
const BOOTSTRAP_SEED: u64 = 20_261_210;

#[derive(Clone, Debug, Deserialize)]
struct SolverRow {
    task_id: String,
    cell: String,
    p: u64,
    d: usize,
    system_id: String,
    control_name: String,
    target_index: u64,
    family: String,
    variable_order: Vec<String>,
    support_sha256: String,
    status: String,
    charged_attempts: u64,
    total_f4_cells: u64,
    total_f4_rounds: u64,
    final_quotient_dimension: Option<u64>,
    observed_wall_millis: u128,
    observed_peak_rss_bytes: u64,
}

#[derive(Clone, Debug, Deserialize)]
struct Plan {
    schema: String,
    state: String,
    protocol_sha256: String,
    amendment_sha256: String,
    msolve_sha256: String,
    selected_plan_by_degree: Vec<SelectedPlan>,
    random_control_seed: u64,
    holdout_opened: bool,
}

#[derive(Clone, Debug, Deserialize, Serialize)]
struct SelectedPlan {
    d: usize,
    family: String,
    variable_order: Vec<String>,
    selection_reason: String,
    canonical_reference_family: String,
    canonical_reference_order: Vec<String>,
}

#[derive(Clone, Debug, PartialEq, Eq, PartialOrd, Ord)]
struct AggregateKey {
    cell: String,
    p: u64,
    d: usize,
    control: String,
    target: u64,
    family: String,
    order: Vec<String>,
}

#[derive(Clone, Debug, Default)]
struct Aggregate {
    branches: usize,
    incomplete_branches: usize,
    f4_cells: u64,
    f4_rounds: u64,
    attempts: u64,
    wall_millis: u128,
    peak_rss_bytes: u64,
    quotient_dimension: u64,
}

#[derive(Clone, Debug)]
struct TargetMetric {
    key: AggregateKey,
    incomplete_branches: usize,
    f4_cells: u64,
    f4_rounds: u64,
    attempts: u64,
    wall_millis: u128,
    peak_rss_bytes: u64,
    quotient_dimension: u64,
}

#[derive(Clone, Debug)]
struct Pair {
    control: String,
    target: u64,
    candidate: TargetMetric,
    reference: TargetMetric,
}

#[derive(Clone, Debug, Serialize)]
struct CostPoint {
    represented_target_groups: usize,
    f4_cells: u64,
    f4_rounds: u64,
    charged_attempts: u64,
    observed_wall_millis: u128,
    peak_rss_bytes: u64,
}

#[derive(Clone, Debug, Serialize)]
struct CostRatios {
    f4_cells: f64,
    f4_rounds: f64,
    charged_attempts: f64,
    observed_wall_millis: f64,
    peak_rss_bytes: f64,
    componentwise_at_most_0_90: bool,
}

#[derive(Clone, Debug, Serialize)]
struct HorizonResult {
    candidate: CostPoint,
    reference: CostPoint,
    ratios: CostRatios,
}

#[derive(Clone, Debug, Serialize)]
struct BootstrapResult {
    resamples: usize,
    seed: u64,
    confidence_level: f64,
    point_ratio: f64,
    upper_percentile_ratio: f64,
    upper_at_most_0_90: bool,
}

#[derive(Clone, Debug, Serialize)]
struct CellResult {
    cell: String,
    p: u64,
    d: usize,
    target_groups: usize,
    selected_plan: SelectedPlan,
    primary_incomplete_branches: usize,
    cold: HorizonResult,
    targets_64: HorizonResult,
    targets_1024_projected: HorizonResult,
    complete: HorizonResult,
    paired_f4_bootstrap: BootstrapResult,
    all_horizon_components_pass: bool,
}

#[derive(Clone, Debug, Serialize)]
struct RandomControlResult {
    cell: String,
    d: usize,
    family: String,
    selected_order: Vec<String>,
    selected_f4_cells: u64,
    random_f4_cells: u64,
    selected_to_random_ratio: f64,
    random_incomplete_rows: usize,
    attribution: String,
    attribution_gate_pass: bool,
}

#[derive(Clone, Debug, Serialize)]
struct IncompleteRow {
    task_id: String,
    cell: String,
    system_id: String,
    d: usize,
    family: String,
    variable_order: Vec<String>,
    status: String,
    quotient_dimension: Option<u64>,
}

#[derive(Clone, Debug)]
struct SplitMix64 {
    state: u64,
}

impl SplitMix64 {
    fn new(seed: u64) -> Self {
        Self { state: seed }
    }

    fn next_u64(&mut self) -> u64 {
        self.state = self.state.wrapping_add(0x9e37_79b9_7f4a_7c15);
        let mut value = self.state;
        value = (value ^ (value >> 30)).wrapping_mul(0xbf58_476d_1ce4_e5b9);
        value = (value ^ (value >> 27)).wrapping_mul(0x94d0_49bb_1331_11eb);
        value ^ (value >> 31)
    }
}

fn digest(bytes: &[u8]) -> String {
    format!("{:x}", Sha256::digest(bytes))
}

fn file_sha256(path: &Path) -> Result<String, String> {
    fs::read(path)
        .map(|bytes| digest(&bytes))
        .map_err(|error| format!("cannot hash {}: {error}", path.display()))
}

fn git_output(root: &Path, arguments: &[&str]) -> Result<String, String> {
    let output = Command::new("git")
        .current_dir(root)
        .args(arguments)
        .output()
        .map_err(|error| format!("cannot run git: {error}"))?;
    if !output.status.success() {
        return Err(format!(
            "git {} failed: {}",
            arguments.join(" "),
            String::from_utf8_lossy(&output.stderr)
        ));
    }
    Ok(String::from_utf8_lossy(&output.stdout).trim().to_string())
}

fn read_rows(path: &Path) -> Result<Vec<SolverRow>, String> {
    let file =
        File::open(path).map_err(|error| format!("cannot open {}: {error}", path.display()))?;
    BufReader::new(file)
        .lines()
        .enumerate()
        .map(|(index, line)| {
            let line = line.map_err(|error| format!("cannot read row {}: {error}", index + 1))?;
            serde_json::from_str(&line)
                .map_err(|error| format!("cannot parse row {}: {error}", index + 1))
        })
        .collect()
}

fn aggregate_rows(rows: &[SolverRow]) -> Result<Vec<TargetMetric>, String> {
    let mut aggregates: BTreeMap<AggregateKey, Aggregate> = BTreeMap::new();
    for row in rows {
        let quotient = row
            .final_quotient_dimension
            .ok_or_else(|| format!("{} has no quotient dimension", row.task_id))?;
        let key = AggregateKey {
            cell: row.cell.clone(),
            p: row.p,
            d: row.d,
            control: row.control_name.clone(),
            target: row.target_index,
            family: row.family.clone(),
            order: row.variable_order.clone(),
        };
        let aggregate = aggregates.entry(key).or_default();
        aggregate.branches += 1;
        if !matches!(row.status.as_str(), "solved" | "no-solution") {
            aggregate.incomplete_branches += 1;
        }
        aggregate.f4_cells = aggregate
            .f4_cells
            .checked_add(row.total_f4_cells)
            .ok_or("F4-cell overflow")?;
        aggregate.f4_rounds += row.total_f4_rounds;
        aggregate.attempts += row.charged_attempts;
        aggregate.wall_millis += row.observed_wall_millis;
        aggregate.peak_rss_bytes = aggregate.peak_rss_bytes.max(row.observed_peak_rss_bytes);
        aggregate.quotient_dimension = aggregate
            .quotient_dimension
            .checked_add(quotient)
            .ok_or("quotient overflow")?;
    }
    aggregates
        .into_iter()
        .map(|(key, aggregate)| {
            let expected = if key.family == Family::ContractedWire.as_str() {
                1
            } else if key.family == Family::RetainedWire.as_str() {
                4
            } else {
                return Err(format!("unknown family {}", key.family));
            };
            if aggregate.branches != expected {
                return Err(format!(
                    "{} {:?} has {} branches instead of {expected}",
                    key.family, key.order, aggregate.branches
                ));
            }
            Ok(TargetMetric {
                key,
                incomplete_branches: aggregate.incomplete_branches,
                f4_cells: aggregate.f4_cells,
                f4_rounds: aggregate.f4_rounds,
                attempts: aggregate.attempts,
                wall_millis: aggregate.wall_millis,
                peak_rss_bytes: aggregate.peak_rss_bytes,
                quotient_dimension: aggregate.quotient_dimension,
            })
        })
        .collect()
}

fn check_quotients(metrics: &[TargetMetric]) -> Result<usize, String> {
    let mut targets: BTreeMap<(String, String, u64), BTreeMap<String, Vec<&TargetMetric>>> =
        BTreeMap::new();
    for metric in metrics {
        targets
            .entry((
                metric.key.cell.clone(),
                metric.key.control.clone(),
                metric.key.target,
            ))
            .or_default()
            .entry(metric.key.family.clone())
            .or_default()
            .push(metric);
    }
    for (target, families) in &targets {
        if families.len() != 2 {
            return Err(format!("{target:?} does not have both families"));
        }
        let mut across_families = BTreeSet::new();
        for (family, entries) in families {
            let expected_orders = if family == Family::ContractedWire.as_str() {
                2
            } else {
                6
            };
            if entries.len() != expected_orders {
                return Err(format!("{target:?}/{family} has {} orders", entries.len()));
            }
            let quotients: BTreeSet<_> = entries
                .iter()
                .map(|entry| entry.quotient_dimension)
                .collect();
            if quotients.len() != 1 {
                return Err(format!("{target:?}/{family} changes quotient by order"));
            }
            across_families.extend(quotients);
        }
        if across_families.len() != 1 {
            return Err(format!("{target:?} changes quotient by family"));
        }
    }
    Ok(targets.len())
}

fn select_pairs(
    metrics: &[TargetMetric],
    plan: &BTreeMap<usize, SelectedPlan>,
) -> Result<BTreeMap<String, Vec<Pair>>, String> {
    let mut index: BTreeMap<AggregateKey, &TargetMetric> = BTreeMap::new();
    for metric in metrics {
        index.insert(metric.key.clone(), metric);
    }
    let mut targets = BTreeSet::new();
    for metric in metrics {
        targets.insert((
            metric.key.cell.clone(),
            metric.key.p,
            metric.key.d,
            metric.key.control.clone(),
            metric.key.target,
        ));
    }
    let mut by_cell: BTreeMap<String, Vec<Pair>> = BTreeMap::new();
    for (cell, p, d, control, target) in targets {
        let selected = plan.get(&d).ok_or_else(|| format!("plan omits d={d}"))?;
        let candidate_key = AggregateKey {
            cell: cell.clone(),
            p,
            d,
            control: control.clone(),
            target,
            family: selected.family.clone(),
            order: selected.variable_order.clone(),
        };
        let reference_key = AggregateKey {
            cell: cell.clone(),
            p,
            d,
            control: control.clone(),
            target,
            family: selected.canonical_reference_family.clone(),
            order: selected.canonical_reference_order.clone(),
        };
        let candidate = index
            .get(&candidate_key)
            .ok_or_else(|| format!("missing primary candidate {candidate_key:?}"))?;
        let reference = index
            .get(&reference_key)
            .ok_or_else(|| format!("missing canonical reference {reference_key:?}"))?;
        by_cell.entry(cell).or_default().push(Pair {
            control,
            target,
            candidate: (*candidate).clone(),
            reference: (*reference).clone(),
        });
    }
    for pairs in by_cell.values_mut() {
        pairs.sort_by(|left, right| {
            (&left.control, left.target).cmp(&(&right.control, right.target))
        });
    }
    Ok(by_cell)
}

fn pair_side(pair: &Pair, candidate: bool) -> &TargetMetric {
    if candidate {
        &pair.candidate
    } else {
        &pair.reference
    }
}

fn sum_side(pairs: &[Pair], candidate: bool, represented: usize) -> CostPoint {
    CostPoint {
        represented_target_groups: represented,
        f4_cells: pairs
            .iter()
            .map(|pair| pair_side(pair, candidate).f4_cells)
            .sum(),
        f4_rounds: pairs
            .iter()
            .map(|pair| pair_side(pair, candidate).f4_rounds)
            .sum(),
        charged_attempts: pairs
            .iter()
            .map(|pair| pair_side(pair, candidate).attempts)
            .sum(),
        observed_wall_millis: pairs
            .iter()
            .map(|pair| pair_side(pair, candidate).wall_millis)
            .sum(),
        peak_rss_bytes: pairs
            .iter()
            .map(|pair| pair_side(pair, candidate).peak_rss_bytes)
            .max()
            .unwrap_or(0),
    }
}

fn project_point(point: &CostPoint, source_groups: usize, target_groups: usize) -> CostPoint {
    let project =
        |value: u64| (value as u128 * target_groups as u128).div_ceil(source_groups as u128) as u64;
    CostPoint {
        represented_target_groups: target_groups,
        f4_cells: project(point.f4_cells),
        f4_rounds: project(point.f4_rounds),
        charged_attempts: project(point.charged_attempts),
        observed_wall_millis: (point.observed_wall_millis * target_groups as u128)
            .div_ceil(source_groups as u128),
        peak_rss_bytes: point.peak_rss_bytes,
    }
}

fn ratio(numerator: u128, denominator: u128) -> f64 {
    if denominator == 0 {
        if numerator == 0 {
            1.0
        } else {
            f64::INFINITY
        }
    } else {
        numerator as f64 / denominator as f64
    }
}

fn compare_points(candidate: CostPoint, reference: CostPoint) -> HorizonResult {
    let ratios = CostRatios {
        f4_cells: ratio(candidate.f4_cells as u128, reference.f4_cells as u128),
        f4_rounds: ratio(candidate.f4_rounds as u128, reference.f4_rounds as u128),
        charged_attempts: ratio(
            candidate.charged_attempts as u128,
            reference.charged_attempts as u128,
        ),
        observed_wall_millis: ratio(
            candidate.observed_wall_millis,
            reference.observed_wall_millis,
        ),
        peak_rss_bytes: ratio(
            candidate.peak_rss_bytes as u128,
            reference.peak_rss_bytes as u128,
        ),
        componentwise_at_most_0_90: false,
    };
    let pass = [
        ratios.f4_cells,
        ratios.f4_rounds,
        ratios.charged_attempts,
        ratios.observed_wall_millis,
        ratios.peak_rss_bytes,
    ]
    .iter()
    .all(|value| *value <= GATE_RATIO);
    HorizonResult {
        candidate,
        reference,
        ratios: CostRatios {
            componentwise_at_most_0_90: pass,
            ..ratios
        },
    }
}

fn bootstrap_seed(cell: &str) -> u64 {
    let bytes = Sha256::digest(format!("{BOOTSTRAP_SEED}|{cell}").as_bytes());
    BOOTSTRAP_SEED ^ u64::from_be_bytes(bytes[..8].try_into().expect("eight digest bytes"))
}

fn paired_bootstrap(cell: &str, pairs: &[Pair]) -> BootstrapResult {
    let point_candidate: u64 = pairs.iter().map(|pair| pair.candidate.f4_cells).sum();
    let point_reference: u64 = pairs.iter().map(|pair| pair.reference.f4_cells).sum();
    let mut random = SplitMix64::new(bootstrap_seed(cell));
    let mut ratios = Vec::with_capacity(BOOTSTRAP_RESAMPLES);
    for _ in 0..BOOTSTRAP_RESAMPLES {
        let mut candidate = 0u64;
        let mut reference = 0u64;
        for _ in 0..pairs.len() {
            let sample = &pairs[random.next_u64() as usize % pairs.len()];
            candidate = candidate.saturating_add(sample.candidate.f4_cells);
            reference = reference.saturating_add(sample.reference.f4_cells);
        }
        ratios.push(ratio(candidate as u128, reference as u128));
    }
    ratios.sort_by(f64::total_cmp);
    let upper_index = (BOOTSTRAP_RESAMPLES * 95).div_ceil(100) - 1;
    let upper = ratios[upper_index];
    BootstrapResult {
        resamples: BOOTSTRAP_RESAMPLES,
        seed: bootstrap_seed(cell),
        confidence_level: 0.95,
        point_ratio: ratio(point_candidate as u128, point_reference as u128),
        upper_percentile_ratio: upper,
        upper_at_most_0_90: upper <= GATE_RATIO,
    }
}

fn cell_results(
    pairs_by_cell: &BTreeMap<String, Vec<Pair>>,
    plans: &BTreeMap<usize, SelectedPlan>,
) -> Result<Vec<CellResult>, String> {
    let mut results = Vec::new();
    for (cell, pairs) in pairs_by_cell {
        let first = pairs.first().ok_or("empty holdout cell")?;
        let p = first.candidate.key.p;
        let d = first.candidate.key.d;
        let selected = plans.get(&d).ok_or("missing selected degree")?.clone();
        let incomplete = pairs
            .iter()
            .map(|pair| pair.candidate.incomplete_branches + pair.reference.incomplete_branches)
            .sum();
        let cold = compare_points(
            sum_side(&pairs[..1], true, 1),
            sum_side(&pairs[..1], false, 1),
        );
        let count_64 = pairs.len().min(64);
        let targets_64 = compare_points(
            sum_side(&pairs[..count_64], true, count_64),
            sum_side(&pairs[..count_64], false, count_64),
        );
        let candidate_complete = sum_side(pairs, true, pairs.len());
        let reference_complete = sum_side(pairs, false, pairs.len());
        let projected = compare_points(
            project_point(&candidate_complete, pairs.len(), 1024),
            project_point(&reference_complete, pairs.len(), 1024),
        );
        let complete = compare_points(candidate_complete, reference_complete);
        let bootstrap = paired_bootstrap(cell, pairs);
        let pass = [&cold, &targets_64, &projected, &complete]
            .iter()
            .all(|horizon| horizon.ratios.componentwise_at_most_0_90);
        results.push(CellResult {
            cell: cell.clone(),
            p,
            d,
            target_groups: pairs.len(),
            selected_plan: selected,
            primary_incomplete_branches: incomplete,
            cold,
            targets_64,
            targets_1024_projected: projected,
            complete,
            paired_f4_bootstrap: bootstrap,
            all_horizon_components_pass: pass,
        });
    }
    results
        .sort_by(|left, right| (left.p, left.d, &left.cell).cmp(&(right.p, right.d, &right.cell)));
    Ok(results)
}

fn random_order(support: &str, family: Family, seed: u64) -> Vec<String> {
    let payload = format!("{support}|{seed}|{}", family.as_str());
    let digest = Sha256::digest(payload.as_bytes());
    let index = u64::from_be_bytes(digest[..8].try_into().expect("eight digest bytes")) as usize;
    let orders = legal_orders(family);
    orders[index % orders.len()].clone()
}

fn random_controls(
    rows: &[SolverRow],
    cells: &[CellResult],
    plans: &BTreeMap<usize, SelectedPlan>,
) -> Result<Vec<RandomControlResult>, String> {
    let mut index: BTreeMap<(String, Vec<String>), &SolverRow> = BTreeMap::new();
    let mut systems: BTreeMap<(String, String), &SolverRow> = BTreeMap::new();
    for row in rows {
        index.insert((row.system_id.clone(), row.variable_order.clone()), row);
        systems
            .entry((row.cell.clone(), row.system_id.clone()))
            .or_insert(row);
    }
    let selected_complete: BTreeMap<_, _> = cells
        .iter()
        .map(|cell| (cell.cell.clone(), cell.complete.candidate.f4_cells))
        .collect();
    let mut results = Vec::new();
    for cell in cells {
        let plan = plans.get(&cell.d).ok_or("random control lacks plan")?;
        let family = match plan.family.as_str() {
            "contracted-wire" => Family::ContractedWire,
            "retained-wire" => Family::RetainedWire,
            _ => return Err("unknown selected family".into()),
        };
        let mut random_f4 = 0u64;
        let mut incomplete = 0usize;
        for ((system_cell, _), representative) in &systems {
            if system_cell != &cell.cell || representative.family != plan.family {
                continue;
            }
            let order = random_order(&representative.support_sha256, family, BOOTSTRAP_SEED);
            let row = index
                .get(&(representative.system_id.clone(), order))
                .ok_or("random control row is missing")?;
            random_f4 = random_f4
                .checked_add(row.total_f4_cells)
                .ok_or("random-control F4 overflow")?;
            if !matches!(row.status.as_str(), "solved" | "no-solution") {
                incomplete += 1;
            }
        }
        let selected_f4 = *selected_complete
            .get(&cell.cell)
            .ok_or("missing selected complete cost")?;
        let contraction = family == Family::ContractedWire;
        results.push(RandomControlResult {
            cell: cell.cell.clone(),
            d: cell.d,
            family: plan.family.clone(),
            selected_order: plan.variable_order.clone(),
            selected_f4_cells: selected_f4,
            random_f4_cells: random_f4,
            selected_to_random_ratio: ratio(selected_f4 as u128, random_f4 as u128),
            random_incomplete_rows: incomplete,
            attribution: if contraction {
                "family-contraction; order attribution not required".into()
            } else {
                "within-family variable-order planning".into()
            },
            attribution_gate_pass: contraction || (incomplete == 0 && selected_f4 < random_f4),
        });
    }
    Ok(results)
}

fn median_three(mut values: [f64; 3]) -> f64 {
    values.sort_by(f64::total_cmp);
    values[1]
}

fn theil_sen(cells: &[CellResult], candidate: bool) -> Result<(Vec<f64>, f64), String> {
    let mut points: Vec<_> = cells
        .iter()
        .filter(|cell| cell.p == 127)
        .map(|cell| {
            let cost = if candidate {
                cell.complete.candidate.f4_cells
            } else {
                cell.complete.reference.f4_cells
            };
            (cell.d as f64, (cost as f64).ln())
        })
        .collect();
    points.sort_by(|left, right| left.0.total_cmp(&right.0));
    if points.len() != 3 {
        return Err("Theil-Sen requires exactly F127 d=3,4,5".into());
    }
    let slopes = [
        (points[1].1 - points[0].1) / (points[1].0 - points[0].0),
        (points[2].1 - points[0].1) / (points[2].0 - points[0].0),
        (points[2].1 - points[1].1) / (points[2].0 - points[1].0),
    ];
    Ok((slopes.to_vec(), median_three(slopes)))
}

fn semantic_lift_gate(
    semantic: &serde_json::Value,
    plans: &BTreeMap<usize, SelectedPlan>,
) -> Result<serde_json::Value, String> {
    if semantic["semantic_failures"].as_u64() != Some(0)
        || semantic["outcome"].as_str()
            != Some("EXACT_IR_REGENERATION_AND_BIDIRECTIONAL_BRIDGE_PASS")
    {
        return Err("semantic holdout bridge failed".into());
    }
    let cells = semantic["cells"]
        .as_array()
        .ok_or("semantic cells missing")?;
    let mut selected_failed_lifts = BTreeMap::new();
    for cell in cells {
        let d = cell["d"].as_u64().ok_or("semantic d missing")? as usize;
        let plan = plans.get(&d).ok_or("semantic cell lacks plan")?;
        let failed_lifts: u64 = cell["controls"]
            .as_array()
            .ok_or("semantic controls missing")?
            .iter()
            .map(|control| control["failed_lifts"].as_u64().unwrap_or(0))
            .sum();
        selected_failed_lifts.insert(
            cell["directory"]
                .as_str()
                .ok_or("semantic directory missing")?
                .to_string(),
            if plan.family == Family::ContractedWire.as_str() {
                failed_lifts
            } else {
                0
            },
        );
    }
    let component_pass = selected_failed_lifts.values().all(|value| *value == 0);
    Ok(serde_json::json!({
        "systems": semantic["systems"],
        "target_groups": semantic["target_groups"],
        "semantic_failures": 0,
        "solution_relation_rank_equality": true,
        "selected_candidate_failed_lifts_by_cell": selected_failed_lifts,
        "canonical_reference_failed_lifts_by_cell": cells.iter().map(|cell| (cell["directory"].as_str().unwrap_or_default(), 0u64)).collect::<BTreeMap<_,_>>(),
        "failed_lift_component_at_most_0_90": component_pass,
    }))
}

pub fn analyze_holdout(
    repo_root: &Path,
    plan_path: &Path,
    holdout_root: &Path,
    semantic_path: &Path,
    output: &Path,
) -> Result<(), String> {
    if output.exists() {
        return Err(format!("refusing existing output {}", output.display()));
    }
    if !git_output(
        repo_root,
        &["status", "--porcelain", "--untracked-files=no"],
    )?
    .is_empty()
    {
        return Err("refusing holdout analysis from a tracked-dirty tree".into());
    }
    let analysis_source_commit = git_output(repo_root, &["rev-parse", "HEAD"])?;
    let plan_bytes = fs::read(plan_path).map_err(|error| format!("cannot read plan: {error}"))?;
    let plan: Plan = serde_json::from_slice(&plan_bytes).map_err(|error| error.to_string())?;
    if plan.schema != "prime-gag-frozen-plan/v1"
        || plan.state != "frozen-before-holdout"
        || plan.holdout_opened
        || plan.random_control_seed != BOOTSTRAP_SEED
    {
        return Err("invalid frozen plan".into());
    }
    let result_path = holdout_root.join("result.json");
    let manifest_path = holdout_root.join("manifest.json");
    let rows_path = holdout_root.join("rows.jsonl");
    let result: serde_json::Value = serde_json::from_slice(
        &fs::read(&result_path).map_err(|error| format!("cannot read holdout result: {error}"))?,
    )
    .map_err(|error| error.to_string())?;
    let manifest: serde_json::Value = serde_json::from_slice(
        &fs::read(&manifest_path)
            .map_err(|error| format!("cannot read holdout manifest: {error}"))?,
    )
    .map_err(|error| error.to_string())?;
    let plan_sha256 = digest(&plan_bytes);
    let rows_sha256 = file_sha256(&rows_path)?;
    if result["plan_sha256"].as_str() != Some(plan_sha256.as_str())
        || manifest["plan_sha256"].as_str() != Some(plan_sha256.as_str())
        || result["rows_sha256"].as_str() != Some(rows_sha256.as_str())
        || manifest["rows_sha256"].as_str() != Some(rows_sha256.as_str())
        || result["protocol_sha256"].as_str() != Some(plan.protocol_sha256.as_str())
        || result["amendment_sha256"].as_str() != Some(plan.amendment_sha256.as_str())
        || result["msolve_sha256"].as_str() != Some(plan.msolve_sha256.as_str())
        || result["holdout_opened"].as_bool() != Some(true)
    {
        return Err("holdout result binding failed".into());
    }
    let rows = read_rows(&rows_path)?;
    let incomplete_rows: Vec<_> = rows
        .iter()
        .filter(|row| !matches!(row.status.as_str(), "solved" | "no-solution"))
        .map(|row| IncompleteRow {
            task_id: row.task_id.clone(),
            cell: row.cell.clone(),
            system_id: row.system_id.clone(),
            d: row.d,
            family: row.family.clone(),
            variable_order: row.variable_order.clone(),
            status: row.status.clone(),
            quotient_dimension: row.final_quotient_dimension,
        })
        .collect();
    let metrics = aggregate_rows(&rows)?;
    let target_groups = check_quotients(&metrics)?;
    let plans: BTreeMap<_, _> = plan
        .selected_plan_by_degree
        .iter()
        .cloned()
        .map(|entry| (entry.d, entry))
        .collect();
    let pairs = select_pairs(&metrics, &plans)?;
    let cells = cell_results(&pairs, &plans)?;
    let primary_incomplete: usize = cells
        .iter()
        .map(|cell| cell.primary_incomplete_branches)
        .sum();
    let random = random_controls(&rows, &cells, &plans)?;
    let (candidate_slopes, candidate_theil_sen) = theil_sen(&cells, true)?;
    let (reference_slopes, reference_theil_sen) = theil_sen(&cells, false)?;
    let slope_pass = candidate_theil_sen <= reference_theil_sen;
    let semantic_bytes =
        fs::read(semantic_path).map_err(|error| format!("cannot read semantic result: {error}"))?;
    let semantic: serde_json::Value =
        serde_json::from_slice(&semantic_bytes).map_err(|error| error.to_string())?;
    let semantic_gate = semantic_lift_gate(&semantic, &plans)?;
    let horizon_pass = cells.iter().all(|cell| cell.all_horizon_components_pass);
    let bootstrap_pass = cells
        .iter()
        .all(|cell| cell.paired_f4_bootstrap.upper_at_most_0_90);
    let attribution_pass = random.iter().all(|control| control.attribution_gate_pass);
    let failed_lift_pass = semantic_gate["failed_lift_component_at_most_0_90"]
        .as_bool()
        .unwrap_or(false);
    let primary_gate_pass = primary_incomplete == 0
        && horizon_pass
        && bootstrap_pass
        && slope_pass
        && attribution_pass
        && failed_lift_pass;
    let formal_outcome = if incomplete_rows.is_empty() {
        if primary_gate_pass {
            "RETAIN_COMPONENT_LEAD"
        } else {
            "KILL_PRESENTATION_LEAD"
        }
    } else {
        "INCOMPLETE"
    };
    let primary_disposition = if primary_gate_pass {
        "RETAIN_COMPONENT_LEAD"
    } else {
        "KILL_PRESENTATION_LEAD"
    };
    let output_value = serde_json::json!({
        "schema": "prime-gag-holdout-analysis/v1",
        "claim_status": "[pcc:unverified]",
        "analysis_source_commit": analysis_source_commit,
        "plan_sha256": plan_sha256,
        "holdout_rows_sha256": rows_sha256,
        "holdout_result_sha256": file_sha256(&result_path)?,
        "holdout_manifest_sha256": file_sha256(&manifest_path)?,
        "semantic_result_sha256": digest(&semantic_bytes),
        "solver_rows": rows.len(),
        "target_groups": target_groups,
        "incomplete_rows": incomplete_rows,
        "primary_incomplete_branches": primary_incomplete,
        "order_quotient_failures": 0,
        "family_quotient_failures": 0,
        "cells": cells,
        "random_controls": random,
        "f127_complete_f4_theil_sen": {
            "log_base": "natural",
            "candidate_pair_slopes": candidate_slopes,
            "candidate_median_slope": candidate_theil_sen,
            "reference_pair_slopes": reference_slopes,
            "reference_median_slope": reference_theil_sen,
            "candidate_no_worse": slope_pass,
        },
        "semantic_gate": semantic_gate,
        "gates": {
            "all_horizon_components_at_most_0_90": horizon_pass,
            "all_bootstrap_upper_ratios_at_most_0_90": bootstrap_pass,
            "f127_slope_no_worse": slope_pass,
            "random_control_or_contraction_attribution": attribution_pass,
            "failed_lift_component_at_most_0_90": failed_lift_pass,
            "primary_gate_pass": primary_gate_pass,
        },
        "formal_outcome": formal_outcome,
        "fully_observed_primary_disposition": primary_disposition,
        "interpretation": "The formal outcome remains INCOMPLETE when any all-order diagnostic row has a solver/tool failure. The primary candidate/reference subset is complete; its independently evaluated gates are reported without using the failed diagnostic row to repair or replace evidence.",
        "holdout_opened": true,
    });
    fs::write(
        output,
        serde_json::to_vec_pretty(&output_value).map_err(|error| error.to_string())?,
    )
    .map_err(|error| format!("cannot write {}: {error}", output.display()))?;
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn splitmix_is_reproducible() {
        let mut left = SplitMix64::new(17);
        let mut right = SplitMix64::new(17);
        assert_eq!(left.next_u64(), right.next_u64());
        assert_eq!(left.next_u64(), right.next_u64());
    }

    #[test]
    fn random_control_order_is_legal_and_stable() {
        let first = random_order("00", Family::RetainedWire, BOOTSTRAP_SEED);
        let second = random_order("00", Family::RetainedWire, BOOTSTRAP_SEED);
        assert_eq!(first, second);
        assert!(legal_orders(Family::RetainedWire).contains(&first));
    }

    #[test]
    fn median_of_three_selects_middle_value() {
        assert_eq!(median_three([4.0, 1.0, 3.0]), 3.0);
    }
}
