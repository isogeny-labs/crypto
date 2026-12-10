use prime_gag_presentation_compiler::{legal_orders, Family};
use serde::{Deserialize, Serialize};
use sha2::{Digest, Sha256};
use std::cmp::Ordering;
use std::collections::{BTreeMap, BTreeSet};
use std::fs::{self, File};
use std::io::{BufRead, BufReader};
use std::path::Path;
use std::process::Command;

#[derive(Clone, Debug, Deserialize)]
struct SolverRow {
    cell: String,
    p: u64,
    d: usize,
    control_name: String,
    target_index: u64,
    family: String,
    variable_order: Vec<String>,
    support_sha256: String,
    induced_width: usize,
    status: String,
    charged_attempts: usize,
    total_f4_cells: u64,
    total_f4_rounds: usize,
    max_f4_matrix_cells: u64,
    max_f4_degree: Option<u32>,
    final_quotient_dimension: Option<u64>,
    observed_wall_millis: u128,
    observed_peak_rss_bytes: u64,
}

#[derive(Clone, Debug, PartialEq, Eq, PartialOrd, Ord)]
struct PlanKey {
    cell: String,
    p: u64,
    d: usize,
    control: String,
    target: u64,
    family: String,
    order: Vec<String>,
}

#[derive(Clone, Debug, Default)]
struct PlanAccumulator {
    branches: usize,
    f4_cells: u64,
    f4_rounds: usize,
    charged_attempts: usize,
    max_f4_matrix_cells: u64,
    max_f4_degree: Option<u32>,
    quotient_dimension: u64,
    observed_wall_millis: u128,
    peak_rss_bytes: u64,
    induced_width: usize,
    support_sha256: BTreeSet<String>,
}

#[derive(Clone, Debug)]
struct PlanMetric {
    key: PlanKey,
    f4_cells: u64,
    f4_rounds: usize,
    charged_attempts: usize,
    max_f4_matrix_cells: u64,
    max_f4_degree: Option<u32>,
    quotient_dimension: u64,
    observed_wall_millis: u128,
    peak_rss_bytes: u64,
    induced_width: usize,
    support_sha256: Vec<String>,
}

#[derive(Clone, Copy, Debug, Serialize, PartialEq, Eq)]
struct ExactMedian {
    numerator: u64,
    denominator: u64,
}

impl ExactMedian {
    fn from_values(values: &mut [u64]) -> Result<Self, String> {
        if values.is_empty() {
            return Err("cannot take an empty median".into());
        }
        values.sort_unstable();
        if values.len() % 2 == 1 {
            Ok(Self {
                numerator: values[values.len() / 2],
                denominator: 1,
            })
        } else {
            let upper = values[values.len() / 2];
            let lower = values[values.len() / 2 - 1];
            Ok(Self {
                numerator: lower
                    .checked_add(upper)
                    .ok_or("median numerator overflow")?,
                denominator: 2,
            })
        }
    }

    fn compare(self, other: Self) -> Ordering {
        (self.numerator as u128 * other.denominator as u128)
            .cmp(&(other.numerator as u128 * self.denominator as u128))
    }
}

#[derive(Clone, Debug, Serialize)]
struct OrderSummary {
    d: usize,
    family: String,
    variable_order: Vec<String>,
    target_groups: usize,
    median_branch_summed_f4_cells: ExactMedian,
    total_f4_cells: u64,
    total_f4_rounds: usize,
    total_charged_attempts: usize,
    total_observed_wall_millis: u128,
    peak_rss_bytes: u64,
    maximum_f4_matrix_cells: u64,
    maximum_f4_degree: Option<u32>,
    maximum_induced_width: usize,
    support_sha256: Vec<String>,
}

#[derive(Clone, Debug, Serialize)]
struct CostPoint {
    target_rule: String,
    represented_target_groups: usize,
    f4_cells: u64,
    f4_rounds: u64,
    charged_attempts: u64,
    observed_wall_millis: u128,
    peak_rss_bytes: u64,
}

#[derive(Clone, Debug, Serialize)]
struct FamilyVector {
    d: usize,
    family: String,
    selected_order: Vec<String>,
    cold: CostPoint,
    targets_64: CostPoint,
    targets_1024_projected: CostPoint,
    complete_development_cells: CostPoint,
}

#[derive(Clone, Debug, Serialize)]
struct SelectedPlan {
    d: usize,
    family: String,
    variable_order: Vec<String>,
    selection_reason: String,
    canonical_reference_family: String,
    canonical_reference_order: Vec<String>,
}

#[derive(Clone, Debug, Serialize)]
struct FrozenPlan {
    schema: &'static str,
    protocol_id: String,
    state: &'static str,
    protocol_sha256: String,
    amendment_sha256: String,
    msolve_sha256: String,
    development_source_commit: String,
    analyzer_source_commit: String,
    source_manifest_sha256: String,
    development_rows_sha256: String,
    development_result_sha256: String,
    development_manifest_sha256: String,
    semantic_receipt_sha256: String,
    development_solver_rows: usize,
    target_groups: usize,
    order_quotient_failures: usize,
    family_quotient_failures: usize,
    incomplete_rows: usize,
    order_selection_rule: &'static str,
    family_selection_rule: &'static str,
    target_accounting_rule: &'static str,
    random_control_rule: &'static str,
    random_control_seed: u64,
    selected_orders_by_family: Vec<OrderSummary>,
    all_order_summaries: Vec<OrderSummary>,
    family_cost_vectors: Vec<FamilyVector>,
    selected_plan_by_degree: Vec<SelectedPlan>,
    holdout_opened: bool,
    claim_status: &'static str,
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

fn aggregate_rows(rows: Vec<SolverRow>) -> Result<Vec<PlanMetric>, String> {
    let mut plans: BTreeMap<PlanKey, PlanAccumulator> = BTreeMap::new();
    for row in rows {
        if !matches!(row.status.as_str(), "solved" | "no-solution") {
            return Err(format!("incomplete solver row in {}", row.cell));
        }
        let quotient = row
            .final_quotient_dimension
            .ok_or_else(|| format!("missing quotient dimension in {}", row.cell))?;
        let key = PlanKey {
            cell: row.cell,
            p: row.p,
            d: row.d,
            control: row.control_name,
            target: row.target_index,
            family: row.family,
            order: row.variable_order,
        };
        let aggregate = plans.entry(key).or_default();
        aggregate.branches += 1;
        aggregate.f4_cells = aggregate
            .f4_cells
            .checked_add(row.total_f4_cells)
            .ok_or("F4-cell overflow")?;
        aggregate.f4_rounds += row.total_f4_rounds;
        aggregate.charged_attempts += row.charged_attempts;
        aggregate.max_f4_matrix_cells = aggregate.max_f4_matrix_cells.max(row.max_f4_matrix_cells);
        aggregate.max_f4_degree = aggregate.max_f4_degree.max(row.max_f4_degree);
        aggregate.quotient_dimension = aggregate
            .quotient_dimension
            .checked_add(quotient)
            .ok_or("quotient-dimension overflow")?;
        aggregate.observed_wall_millis += row.observed_wall_millis;
        aggregate.peak_rss_bytes = aggregate.peak_rss_bytes.max(row.observed_peak_rss_bytes);
        aggregate.induced_width = aggregate.induced_width.max(row.induced_width);
        aggregate.support_sha256.insert(row.support_sha256);
    }
    plans
        .into_iter()
        .map(|(key, value)| {
            let expected_branches = if key.family == Family::ContractedWire.as_str() {
                1
            } else if key.family == Family::RetainedWire.as_str() {
                4
            } else {
                return Err(format!("unknown family {}", key.family));
            };
            if value.branches != expected_branches {
                return Err(format!(
                    "{} {:?} has {} branches instead of {expected_branches}",
                    key.family, key.order, value.branches
                ));
            }
            Ok(PlanMetric {
                key,
                f4_cells: value.f4_cells,
                f4_rounds: value.f4_rounds,
                charged_attempts: value.charged_attempts,
                max_f4_matrix_cells: value.max_f4_matrix_cells,
                max_f4_degree: value.max_f4_degree,
                quotient_dimension: value.quotient_dimension,
                observed_wall_millis: value.observed_wall_millis,
                peak_rss_bytes: value.peak_rss_bytes,
                induced_width: value.induced_width,
                support_sha256: value.support_sha256.into_iter().collect(),
            })
        })
        .collect()
}

fn check_quotient_invariants(plans: &[PlanMetric]) -> Result<usize, String> {
    let mut targets: BTreeMap<(String, String, u64), BTreeMap<String, Vec<&PlanMetric>>> =
        BTreeMap::new();
    for plan in plans {
        targets
            .entry((
                plan.key.cell.clone(),
                plan.key.control.clone(),
                plan.key.target,
            ))
            .or_default()
            .entry(plan.key.family.clone())
            .or_default()
            .push(plan);
    }
    for (target, families) in &targets {
        if families.len() != 2 {
            return Err(format!("target {target:?} does not contain both families"));
        }
        let mut family_quotients = BTreeSet::new();
        for (family, entries) in families {
            let expected_orders = if family == Family::ContractedWire.as_str() {
                legal_orders(Family::ContractedWire).len()
            } else {
                legal_orders(Family::RetainedWire).len()
            };
            if entries.len() != expected_orders {
                return Err(format!(
                    "target {target:?} family {family} has {} orders",
                    entries.len()
                ));
            }
            let quotients: BTreeSet<_> = entries
                .iter()
                .map(|entry| entry.quotient_dimension)
                .collect();
            if quotients.len() != 1 {
                return Err(format!("target {target:?} changes quotient by order"));
            }
            family_quotients.extend(quotients);
        }
        if family_quotients.len() != 1 {
            return Err(format!("target {target:?} changes quotient by family"));
        }
    }
    Ok(targets.len())
}

fn summarize_orders(plans: &[PlanMetric]) -> Result<Vec<OrderSummary>, String> {
    let mut groups: BTreeMap<(usize, String, Vec<String>), Vec<&PlanMetric>> = BTreeMap::new();
    for plan in plans {
        groups
            .entry((plan.key.d, plan.key.family.clone(), plan.key.order.clone()))
            .or_default()
            .push(plan);
    }
    groups
        .into_iter()
        .map(|((d, family, order), entries)| {
            let mut f4_values: Vec<_> = entries.iter().map(|entry| entry.f4_cells).collect();
            let mut support = BTreeSet::new();
            for entry in &entries {
                support.extend(entry.support_sha256.iter().cloned());
            }
            Ok(OrderSummary {
                d,
                family,
                variable_order: order,
                target_groups: entries.len(),
                median_branch_summed_f4_cells: ExactMedian::from_values(&mut f4_values)?,
                total_f4_cells: entries.iter().map(|entry| entry.f4_cells).sum(),
                total_f4_rounds: entries.iter().map(|entry| entry.f4_rounds).sum(),
                total_charged_attempts: entries.iter().map(|entry| entry.charged_attempts).sum(),
                total_observed_wall_millis: entries
                    .iter()
                    .map(|entry| entry.observed_wall_millis)
                    .sum(),
                peak_rss_bytes: entries
                    .iter()
                    .map(|entry| entry.peak_rss_bytes)
                    .max()
                    .unwrap_or(0),
                maximum_f4_matrix_cells: entries
                    .iter()
                    .map(|entry| entry.max_f4_matrix_cells)
                    .max()
                    .unwrap_or(0),
                maximum_f4_degree: entries.iter().filter_map(|entry| entry.max_f4_degree).max(),
                maximum_induced_width: entries
                    .iter()
                    .map(|entry| entry.induced_width)
                    .max()
                    .unwrap_or(0),
                support_sha256: support.into_iter().collect(),
            })
        })
        .collect()
}

fn choose_orders(summaries: &[OrderSummary]) -> Result<Vec<OrderSummary>, String> {
    let mut groups: BTreeMap<(usize, String), Vec<&OrderSummary>> = BTreeMap::new();
    for summary in summaries {
        groups
            .entry((summary.d, summary.family.clone()))
            .or_default()
            .push(summary);
    }
    groups
        .into_values()
        .map(|mut candidates| {
            candidates.sort_by(|left, right| {
                left.median_branch_summed_f4_cells
                    .compare(right.median_branch_summed_f4_cells)
                    .then_with(|| {
                        left.total_charged_attempts
                            .cmp(&right.total_charged_attempts)
                    })
                    .then_with(|| left.maximum_induced_width.cmp(&right.maximum_induced_width))
                    .then_with(|| left.variable_order.cmp(&right.variable_order))
            });
            candidates
                .first()
                .map(|summary| (*summary).clone())
                .ok_or_else(|| "empty order candidate group".to_string())
        })
        .collect()
}

fn sum_entries(label: &str, entries: &[&PlanMetric], represented: usize) -> CostPoint {
    CostPoint {
        target_rule: label.into(),
        represented_target_groups: represented,
        f4_cells: entries.iter().map(|entry| entry.f4_cells).sum(),
        f4_rounds: entries.iter().map(|entry| entry.f4_rounds as u64).sum(),
        charged_attempts: entries
            .iter()
            .map(|entry| entry.charged_attempts as u64)
            .sum(),
        observed_wall_millis: entries.iter().map(|entry| entry.observed_wall_millis).sum(),
        peak_rss_bytes: entries
            .iter()
            .map(|entry| entry.peak_rss_bytes)
            .max()
            .unwrap_or(0),
    }
}

fn project_1024(cells: &BTreeMap<String, Vec<&PlanMetric>>) -> Result<CostPoint, String> {
    let mut point = CostPoint {
        target_rule: "per-cell complete mean projected to 1024 targets with integer ceiling".into(),
        represented_target_groups: 1024 * cells.len(),
        f4_cells: 0,
        f4_rounds: 0,
        charged_attempts: 0,
        observed_wall_millis: 0,
        peak_rss_bytes: 0,
    };
    for entries in cells.values() {
        let count = u64::try_from(entries.len()).map_err(|error| error.to_string())?;
        let project = |value: u64| -> Result<u64, String> {
            value
                .checked_mul(1024)
                .and_then(|scaled| scaled.checked_add(count - 1))
                .map(|scaled| scaled / count)
                .ok_or_else(|| "1024-target projection overflow".to_string())
        };
        point.f4_cells = point
            .f4_cells
            .checked_add(project(entries.iter().map(|entry| entry.f4_cells).sum())?)
            .ok_or("projected F4 overflow")?;
        point.f4_rounds = point
            .f4_rounds
            .checked_add(project(
                entries.iter().map(|entry| entry.f4_rounds as u64).sum(),
            )?)
            .ok_or("projected round overflow")?;
        point.charged_attempts = point
            .charged_attempts
            .checked_add(project(
                entries
                    .iter()
                    .map(|entry| entry.charged_attempts as u64)
                    .sum(),
            )?)
            .ok_or("projected attempt overflow")?;
        let wall: u128 = entries.iter().map(|entry| entry.observed_wall_millis).sum();
        point.observed_wall_millis += (wall * 1024).div_ceil(count as u128);
        point.peak_rss_bytes = point.peak_rss_bytes.max(
            entries
                .iter()
                .map(|entry| entry.peak_rss_bytes)
                .max()
                .unwrap_or(0),
        );
    }
    Ok(point)
}

fn family_vectors(
    plans: &[PlanMetric],
    selected_orders: &[OrderSummary],
) -> Result<Vec<FamilyVector>, String> {
    let selected: BTreeMap<_, _> = selected_orders
        .iter()
        .map(|summary| {
            (
                (summary.d, summary.family.clone()),
                summary.variable_order.clone(),
            )
        })
        .collect();
    let mut groups: BTreeMap<(usize, String), Vec<&PlanMetric>> = BTreeMap::new();
    for plan in plans {
        if selected.get(&(plan.key.d, plan.key.family.clone())) == Some(&plan.key.order) {
            groups
                .entry((plan.key.d, plan.key.family.clone()))
                .or_default()
                .push(plan);
        }
    }
    groups
        .into_iter()
        .map(|((d, family), entries)| {
            let mut cells: BTreeMap<String, Vec<&PlanMetric>> = BTreeMap::new();
            for entry in entries {
                cells.entry(entry.key.cell.clone()).or_default().push(entry);
            }
            for entries in cells.values_mut() {
                entries.sort_by(|left, right| {
                    (&left.key.control, left.key.target)
                        .cmp(&(&right.key.control, right.key.target))
                });
            }
            let cold_entries: Vec<_> = cells
                .values()
                .filter_map(|entries| entries.first().copied())
                .collect();
            let entries_64: Vec<_> = cells
                .values()
                .flat_map(|entries| entries.iter().take(64).copied())
                .collect();
            let complete: Vec<_> = cells.values().flatten().copied().collect();
            Ok(FamilyVector {
                d,
                family: family.clone(),
                selected_order: selected
                    .get(&(d, family))
                    .ok_or("missing selected order")?
                    .clone(),
                cold: sum_entries(
                    "first public (control,target) per development cell",
                    &cold_entries,
                    cold_entries.len(),
                ),
                targets_64: sum_entries(
                    "first 64 public (control,target) groups per development cell",
                    &entries_64,
                    entries_64.len(),
                ),
                targets_1024_projected: project_1024(&cells)?,
                complete_development_cells: sum_entries(
                    "every target group in every development cell",
                    &complete,
                    complete.len(),
                ),
            })
        })
        .collect()
}

fn f4_points(vector: &FamilyVector) -> [u64; 4] {
    [
        vector.cold.f4_cells,
        vector.targets_64.f4_cells,
        vector.targets_1024_projected.f4_cells,
        vector.complete_development_cells.f4_cells,
    ]
}

fn choose_families(vectors: &[FamilyVector]) -> Result<Vec<SelectedPlan>, String> {
    let mut by_degree: BTreeMap<usize, Vec<&FamilyVector>> = BTreeMap::new();
    for vector in vectors {
        by_degree.entry(vector.d).or_default().push(vector);
    }
    by_degree
        .into_iter()
        .map(|(d, candidates)| {
            if candidates.len() != 2 {
                return Err(format!("d={d} does not have two family vectors"));
            }
            let left = candidates[0];
            let right = candidates[1];
            let left_points = f4_points(left);
            let right_points = f4_points(right);
            let left_dominates = left_points
                .iter()
                .zip(right_points)
                .all(|(left, right)| *left <= right)
                && left_points
                    .iter()
                    .zip(right_points)
                    .any(|(left, right)| *left < right);
            let right_dominates = right_points
                .iter()
                .zip(left_points)
                .all(|(right, left)| *right <= left)
                && right_points
                    .iter()
                    .zip(left_points)
                    .any(|(right, left)| *right < left);
            let (winner, selection_reason) = match (left_dominates, right_dominates) {
                (true, false) => (
                    left,
                    "unique componentwise F4 winner across cold, 64, projected 1024 and complete accounting",
                ),
                (false, true) => (
                    right,
                    "unique componentwise F4 winner across cold, 64, projected 1024 and complete accounting",
                ),
                _ => (
                    candidates
                        .iter()
                        .copied()
                        .find(|candidate| candidate.family == Family::RetainedWire.as_str())
                        .ok_or("missing canonical retained-family fallback")?,
                    "no componentwise F4 winner; conservative fallback to the canonical retained family",
                ),
            };
            Ok(SelectedPlan {
                d,
                family: winner.family.clone(),
                variable_order: winner.selected_order.clone(),
                selection_reason: selection_reason.into(),
                canonical_reference_family: Family::RetainedWire.as_str().into(),
                canonical_reference_order: vec!["x".into(), "z".into(), "m".into()],
            })
        })
        .collect()
}

pub fn freeze_plan(
    repo_root: &Path,
    protocol_path: &Path,
    amendment_path: &Path,
    development_root: &Path,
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
        return Err("refusing plan generation from a tracked-dirty tree".into());
    }
    let protocol_bytes =
        fs::read(protocol_path).map_err(|error| format!("cannot read protocol: {error}"))?;
    let amendment_bytes =
        fs::read(amendment_path).map_err(|error| format!("cannot read amendment: {error}"))?;
    let protocol: serde_json::Value =
        serde_json::from_slice(&protocol_bytes).map_err(|error| error.to_string())?;
    let result_path = development_root.join("result.json");
    let manifest_path = development_root.join("manifest.json");
    let rows_path = development_root.join("rows.jsonl");
    let result: serde_json::Value = serde_json::from_slice(
        &fs::read(&result_path).map_err(|error| format!("cannot read result: {error}"))?,
    )
    .map_err(|error| error.to_string())?;
    let manifest: serde_json::Value = serde_json::from_slice(
        &fs::read(&manifest_path).map_err(|error| format!("cannot read manifest: {error}"))?,
    )
    .map_err(|error| error.to_string())?;
    let rows_sha256 = file_sha256(&rows_path)?;
    if manifest["rows_sha256"].as_str() != Some(&rows_sha256)
        || result["rows_sha256"].as_str() != Some(&rows_sha256)
        || result["outcome"].as_str() != Some("DEVELOPMENT_COMPLETE_PLAN_NOT_FROZEN")
        || result["holdout_opened"].as_bool() != Some(false)
        || manifest["holdout_opened"].as_bool() != Some(false)
    {
        return Err("development result/manifest binding failed".into());
    }
    let rows = read_rows(&rows_path)?;
    let row_count = rows.len();
    let plans = aggregate_rows(rows)?;
    let target_groups = check_quotient_invariants(&plans)?;
    let mut all_summaries = summarize_orders(&plans)?;
    all_summaries.sort_by(|left, right| {
        (left.d, &left.family, &left.variable_order).cmp(&(
            right.d,
            &right.family,
            &right.variable_order,
        ))
    });
    let mut selected_orders = choose_orders(&all_summaries)?;
    selected_orders.sort_by(|left, right| (left.d, &left.family).cmp(&(right.d, &right.family)));
    let mut vectors = family_vectors(&plans, &selected_orders)?;
    vectors.sort_by(|left, right| (left.d, &left.family).cmp(&(right.d, &right.family)));
    let selected_plan = choose_families(&vectors)?;
    let study_root = protocol_path
        .parent()
        .ok_or("protocol has no parent directory")?;
    let source_manifest = study_root.join("SOURCE-MANIFEST.sha256");
    let semantic_receipt = study_root.join("artifacts/development-inspect-summary.json");
    let plan = FrozenPlan {
        schema: "prime-gag-frozen-plan/v1",
        protocol_id: protocol["protocol_id"]
            .as_str()
            .ok_or("missing protocol id")?
            .into(),
        state: "frozen-before-holdout",
        protocol_sha256: digest(&protocol_bytes),
        amendment_sha256: digest(&amendment_bytes),
        msolve_sha256: result["msolve_sha256"]
            .as_str()
            .ok_or("missing msolve hash")?
            .into(),
        development_source_commit: result["source_commit"]
            .as_str()
            .ok_or("missing development source commit")?
            .into(),
        analyzer_source_commit: git_output(repo_root, &["rev-parse", "HEAD"])?,
        source_manifest_sha256: file_sha256(&source_manifest)?,
        development_rows_sha256: rows_sha256,
        development_result_sha256: file_sha256(&result_path)?,
        development_manifest_sha256: file_sha256(&manifest_path)?,
        semantic_receipt_sha256: file_sha256(&semantic_receipt)?,
        development_solver_rows: row_count,
        target_groups,
        order_quotient_failures: 0,
        family_quotient_failures: 0,
        incomplete_rows: 0,
        order_selection_rule: "per (d,family): minimum exact median branch-summed F4 cells; ties by total charged attempts, maximum induced width, lexical order",
        family_selection_rule: "per d: select a unique componentwise minimum F4 family at cold, 64-target, projected-1024-target and complete-development accounting; if neither family dominates, conservatively retain the canonical retained-wire family; every non-F4 component remains a holdout decision gate",
        target_accounting_rule: "sort by public (cell,control_name,target_index); cold takes first group per cell; 64 takes first 64 per cell; 1024 is each complete-cell mean times 1024 with integer ceiling; complete takes every group",
        random_control_rule: "SHA-256 of canonical support signature, decimal seed 20261210 and family; big-endian digest modulo legal-order count",
        random_control_seed: 20_261_210,
        selected_orders_by_family: selected_orders,
        all_order_summaries: all_summaries,
        family_cost_vectors: vectors,
        selected_plan_by_degree: selected_plan,
        holdout_opened: false,
        claim_status: "[pcc:unverified]",
    };
    fs::write(
        output,
        serde_json::to_vec_pretty(&plan).map_err(|error| error.to_string())?,
    )
    .map_err(|error| format!("cannot write {}: {error}", output.display()))?;
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn exact_median_handles_odd_and_even_samples() {
        assert_eq!(
            ExactMedian::from_values(&mut [9, 1, 5]).unwrap(),
            ExactMedian {
                numerator: 5,
                denominator: 1
            }
        );
        assert_eq!(
            ExactMedian::from_values(&mut [9, 1, 5, 3]).unwrap(),
            ExactMedian {
                numerator: 8,
                denominator: 2
            }
        );
    }

    #[test]
    fn exact_median_comparison_avoids_floating_point() {
        let left = ExactMedian {
            numerator: 7,
            denominator: 2,
        };
        let right = ExactMedian {
            numerator: 4,
            denominator: 1,
        };
        assert_eq!(left.compare(right), Ordering::Less);
    }
}
