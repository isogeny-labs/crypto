use prime_gag_presentation_compiler::{
    compile_system, eval_univariate, evaluate, legal_orders, point_add, structural_features,
    Protocol, StructuralFeatures, System, SystemBundle,
};
use serde::Serialize;
use sha2::{Digest, Sha256};
use std::collections::{BTreeMap, BTreeSet};
use std::env;
use std::fs;
use std::path::Path;

mod analyzer;
mod post_analysis;
mod runner;

#[derive(Clone, Debug, PartialEq, Eq, PartialOrd, Ord)]
struct RelationKey {
    x: u64,
    x_sign: i8,
    z: u64,
    z_sign: i8,
    slope: u64,
}

#[derive(Default)]
struct ControlAccumulator {
    rows: BTreeSet<Vec<u64>>,
    target_groups: u64,
    dense_roots: u64,
    retained_roots: u64,
    failed_lifts: u64,
}

#[derive(Debug, Serialize)]
struct ControlSummary {
    control_name: String,
    target_groups: u64,
    dense_roots: u64,
    retained_roots: u64,
    failed_lifts: u64,
    unique_relation_rows: usize,
    relation_rank: usize,
}

#[derive(Debug, Serialize)]
struct CellSummary {
    directory: String,
    p: u64,
    d: usize,
    role: String,
    systems: usize,
    systems_sha256: String,
    target_groups: usize,
    regenerated_systems: usize,
    controls: Vec<ControlSummary>,
}

#[derive(Debug, Serialize)]
struct InspectResult {
    schema: &'static str,
    protocol_id: String,
    protocol_sha256: String,
    role: String,
    cells: Vec<CellSummary>,
    unique_feature_records: Vec<StructuralFeatures>,
    systems: usize,
    target_groups: usize,
    semantic_failures: usize,
    solver_invocations: usize,
    outcome: &'static str,
}

fn digest(bytes: &[u8]) -> String {
    format!("{:x}", Sha256::digest(bytes))
}

fn read_bytes(path: &Path) -> Result<Vec<u8>, String> {
    fs::read(path).map_err(|error| format!("cannot read {}: {error}", path.display()))
}

fn sign_value(h: u64, sign: i8, p: u64) -> Result<u64, String> {
    match sign {
        1 => Ok(h),
        -1 => Ok((p - h) % p),
        _ => Err(format!("invalid sign {sign}")),
    }
}

fn relation_row(system: &System, relation: &RelationKey) -> Result<Vec<u64>, String> {
    let mut row = vec![0u64; system.base_x.len()];
    for (x, sign) in [(relation.x, relation.x_sign), (relation.z, relation.z_sign)] {
        let index = system
            .base_x
            .iter()
            .position(|candidate| *candidate == x)
            .ok_or_else(|| format!("{} relation x is outside the base", system.id))?;
        let coefficient = if sign == 1 {
            1
        } else if sign == -1 {
            system.curve.group_order - 1
        } else {
            return Err(format!("{} has invalid relation sign", system.id));
        };
        row[index] = (row[index] + coefficient) % system.curve.group_order;
    }
    Ok(row)
}

fn modular_inverse(value: u64, modulus: u64) -> Result<u64, String> {
    let (mut old_r, mut r) = (modulus as i128, value as i128);
    let (mut old_t, mut t) = (0i128, 1i128);
    while r != 0 {
        let quotient = old_r / r;
        (old_r, r) = (r, old_r - quotient * r);
        (old_t, t) = (t, old_t - quotient * t);
    }
    if old_r != 1 {
        return Err("rank pivot is not invertible".into());
    }
    Ok(old_t.rem_euclid(modulus as i128) as u64)
}

fn rank(mut rows: Vec<Vec<u64>>, modulus: u64) -> Result<usize, String> {
    if rows.is_empty() {
        return Ok(0);
    }
    let width = rows[0].len();
    if rows.iter().any(|row| row.len() != width) {
        return Err("rank matrix is ragged".into());
    }
    let mut pivot_row = 0;
    for column in 0..width {
        let Some(found) = (pivot_row..rows.len()).find(|row| rows[*row][column] != 0) else {
            continue;
        };
        rows.swap(pivot_row, found);
        let inverse = modular_inverse(rows[pivot_row][column], modulus)?;
        for value in &mut rows[pivot_row] {
            *value = ((*value as u128 * inverse as u128) % modulus as u128) as u64;
        }
        let pivot = rows[pivot_row].clone();
        for (row_index, row) in rows.iter_mut().enumerate() {
            if row_index == pivot_row || row[column] == 0 {
                continue;
            }
            let multiple = row[column];
            for (value, pivot_value) in row.iter_mut().zip(&pivot) {
                *value = ((*value as i128 - multiple as i128 * *pivot_value as i128)
                    .rem_euclid(modulus as i128)) as u64;
            }
        }
        pivot_row += 1;
        if pivot_row == rows.len() {
            break;
        }
    }
    Ok(pivot_row)
}

fn validate_group(
    systems: &[&System],
    accumulator: &mut ControlAccumulator,
) -> Result<Vec<StructuralFeatures>, String> {
    if systems.len() != 5 {
        return Err(format!(
            "target group has {} systems instead of five",
            systems.len()
        ));
    }
    let dense: Vec<_> = systems
        .iter()
        .copied()
        .filter(|system| system.signs.is_none())
        .collect();
    if dense.len() != 1 {
        return Err("target group does not have exactly one contracted system".into());
    }
    let dense = dense[0];
    let target = dense.target;
    if systems.iter().any(|system| system.target != target) {
        return Err(format!("{} target group mixes targets", dense.id));
    }

    let mut features = Vec::new();
    let mut predicate_hash = None;
    for system in systems {
        let compiled = compile_system(system)?;
        if let Some(expected) = &predicate_hash {
            if expected != &compiled.predicate_sha256 {
                return Err(format!("{} target group mixes predicate hashes", dense.id));
            }
        } else {
            predicate_hash = Some(compiled.predicate_sha256.clone());
        }
        for root in &system.expected_roots {
            if root.len() != compiled.canonical_variables.len() {
                return Err(format!("{} has a malformed expected root", system.id));
            }
            if compiled
                .polynomials
                .iter()
                .any(|polynomial| evaluate(polynomial, root, system.p) != 0)
            {
                return Err(format!(
                    "{} expected root fails regenerated lowering",
                    system.id
                ));
            }
        }
        for order in legal_orders(compiled.family) {
            features.push(structural_features(system, &compiled, &order)?);
        }
    }

    let dense_roots: BTreeSet<_> = dense.expected_roots.iter().cloned().collect();
    if dense_roots.len() != dense.expected_roots.len() {
        return Err(format!("{} has duplicate dense roots", dense.id));
    }
    let mut projected = BTreeSet::new();
    let mut retained_relations = BTreeSet::new();
    let expected_signs: BTreeSet<_> = [[1, 1], [1, -1], [-1, 1], [-1, -1]].into_iter().collect();
    let observed_signs: BTreeSet<_> = systems.iter().filter_map(|system| system.signs).collect();
    if observed_signs != expected_signs {
        return Err(format!(
            "{} does not contain all four sign branches",
            dense.id
        ));
    }
    for system in systems
        .iter()
        .copied()
        .filter(|system| system.signs.is_some())
    {
        let signs = system.signs.expect("filtered sign branch");
        for root in &system.expected_roots {
            if root.len() != 3 {
                return Err(format!("{} retained root has wrong width", system.id));
            }
            projected.insert(vec![root[0], root[1]]);
            let left_y = sign_value(
                eval_univariate(&system.h_low_to_high, root[0], system.p),
                signs[0],
                system.p,
            )?;
            let right_y = sign_value(
                eval_univariate(&system.h_low_to_high, root[1], system.p),
                signs[1],
                system.p,
            )?;
            let (sum, slope) = point_add(&system.curve, [root[0], left_y], [root[1], right_y])?;
            if sum != Some(target) || slope != Some(root[2]) {
                return Err(format!(
                    "{} retained root fails independent group replay",
                    system.id
                ));
            }
            retained_relations.insert(RelationKey {
                x: root[0],
                x_sign: signs[0],
                z: root[1],
                z_sign: signs[1],
                slope: root[2],
            });
        }
    }
    if projected != dense_roots {
        return Err(format!(
            "{} projected retained roots disagree with contracted roots",
            dense.id
        ));
    }

    let mut lifted_relations = BTreeSet::new();
    let mut attempted_lifts = 0u64;
    for root in &dense_roots {
        if root.len() != 2 {
            return Err(format!("{} dense root has wrong width", dense.id));
        }
        for signs in [[1, 1], [1, -1], [-1, 1], [-1, -1]] {
            attempted_lifts += 1;
            let left_y = sign_value(
                eval_univariate(&dense.h_low_to_high, root[0], dense.p),
                signs[0],
                dense.p,
            )?;
            let right_y = sign_value(
                eval_univariate(&dense.h_low_to_high, root[1], dense.p),
                signs[1],
                dense.p,
            )?;
            let Ok((sum, slope)) = point_add(&dense.curve, [root[0], left_y], [root[1], right_y])
            else {
                continue;
            };
            if sum == Some(target) {
                let slope =
                    slope.ok_or_else(|| format!("{} lift has no finite slope", dense.id))?;
                lifted_relations.insert(RelationKey {
                    x: root[0],
                    x_sign: signs[0],
                    z: root[1],
                    z_sign: signs[1],
                    slope,
                });
            }
        }
    }
    if lifted_relations != retained_relations {
        return Err(format!(
            "{} bidirectional lifted relation set disagrees",
            dense.id
        ));
    }
    for relation in &lifted_relations {
        accumulator.rows.insert(relation_row(dense, relation)?);
    }
    accumulator.target_groups += 1;
    accumulator.dense_roots += dense_roots.len() as u64;
    accumulator.retained_roots += retained_relations.len() as u64;
    accumulator.failed_lifts += attempted_lifts - lifted_relations.len() as u64;
    Ok(features)
}

fn validate_cell(
    cell: &prime_gag_presentation_compiler::ProtocolCell,
    root: &Path,
    feature_map: &mut BTreeMap<String, StructuralFeatures>,
) -> Result<CellSummary, String> {
    let path = root.join(&cell.directory).join("systems.json");
    let bytes = read_bytes(&path)?;
    let hash = digest(&bytes);
    if hash != cell.systems_sha256 {
        return Err(format!("{} hash mismatch", path.display()));
    }
    let bundle: SystemBundle = serde_json::from_slice(&bytes)
        .map_err(|error| format!("cannot parse {}: {error}", path.display()))?;
    if bundle.schema != "secant-graph-systems/v1" || bundle.systems.len() != cell.systems {
        return Err(format!("{} schema/count mismatch", path.display()));
    }
    if bundle
        .systems
        .iter()
        .any(|system| system.p != cell.p || system.d != cell.d)
    {
        return Err(format!("{} mixes protocol cells", path.display()));
    }
    let mut groups: BTreeMap<(String, u64), Vec<&System>> = BTreeMap::new();
    for system in &bundle.systems {
        groups
            .entry((system.control_name.clone(), system.target_index))
            .or_default()
            .push(system);
    }
    let mut accumulators: BTreeMap<String, ControlAccumulator> = BTreeMap::new();
    for ((control_name, _), systems) in &groups {
        let accumulator = accumulators.entry(control_name.clone()).or_default();
        for feature in validate_group(systems, accumulator)? {
            let key = serde_json::to_string(&feature).map_err(|error| error.to_string())?;
            feature_map.entry(key).or_insert(feature);
        }
    }
    let mut controls = Vec::new();
    for (control_name, accumulator) in accumulators {
        let modulus = bundle
            .systems
            .iter()
            .find(|system| system.control_name == control_name)
            .ok_or("missing control metadata")?
            .curve
            .group_order;
        let relation_rank = rank(accumulator.rows.iter().cloned().collect(), modulus)?;
        controls.push(ControlSummary {
            control_name,
            target_groups: accumulator.target_groups,
            dense_roots: accumulator.dense_roots,
            retained_roots: accumulator.retained_roots,
            failed_lifts: accumulator.failed_lifts,
            unique_relation_rows: accumulator.rows.len(),
            relation_rank,
        });
    }
    Ok(CellSummary {
        directory: cell.directory.clone(),
        p: cell.p,
        d: cell.d,
        role: cell.role.clone(),
        systems: bundle.systems.len(),
        systems_sha256: hash,
        target_groups: groups.len(),
        regenerated_systems: bundle.systems.len(),
        controls,
    })
}

fn inspect(
    protocol_path: &Path,
    fixture_root: &Path,
    output: &Path,
    role: &str,
) -> Result<(), String> {
    if !matches!(role, "development" | "holdout") {
        return Err("role must be development or holdout".into());
    }
    if output.exists() {
        return Err(format!("refusing existing output {}", output.display()));
    }
    let protocol_bytes = read_bytes(protocol_path)?;
    let protocol_hash = digest(&protocol_bytes);
    let protocol: Protocol = serde_json::from_slice(&protocol_bytes)
        .map_err(|error| format!("cannot parse protocol: {error}"))?;
    if protocol.schema != "prime-gag-presentation-compiler-protocol/v1"
        || protocol.state != "frozen-before-implementation-and-fixture-measurement"
    {
        return Err("protocol is not the frozen v1 schema".into());
    }
    let cells: Vec<_> = protocol
        .inputs
        .cells
        .iter()
        .filter(|cell| cell.role == role)
        .collect();
    let expected = if role == "development" { 5 } else { 4 };
    if cells.len() != expected {
        return Err(format!(
            "protocol has {} {role} cells, expected {expected}",
            cells.len()
        ));
    }
    let mut feature_map = BTreeMap::new();
    let mut summaries = Vec::new();
    for cell in cells {
        summaries.push(validate_cell(cell, fixture_root, &mut feature_map)?);
    }
    let systems = summaries.iter().map(|cell| cell.systems).sum();
    let target_groups = summaries.iter().map(|cell| cell.target_groups).sum();
    let result = InspectResult {
        schema: "prime-gag-presentation-inspect/v1",
        protocol_id: protocol.protocol_id,
        protocol_sha256: protocol_hash,
        role: role.to_string(),
        cells: summaries,
        unique_feature_records: feature_map.into_values().collect(),
        systems,
        target_groups,
        semantic_failures: 0,
        solver_invocations: 0,
        outcome: "EXACT_IR_REGENERATION_AND_BIDIRECTIONAL_BRIDGE_PASS",
    };
    let bytes = serde_json::to_vec_pretty(&result).map_err(|error| error.to_string())?;
    fs::write(output, bytes)
        .map_err(|error| format!("cannot write {}: {error}", output.display()))?;
    Ok(())
}

fn usage() -> String {
    "usage:\n  prime-gag-presentation-compiler inspect ROLE PROTOCOL FIXTURE_ROOT FRESH_OUTPUT\n  prime-gag-presentation-compiler develop REPO_ROOT PROTOCOL AMENDMENT FIXTURE_ROOT MSOLVE FRESH_OUTPUT\n  prime-gag-presentation-compiler plan REPO_ROOT PROTOCOL AMENDMENT DEVELOPMENT_ROOT FRESH_PLAN\n  prime-gag-presentation-compiler holdout REPO_ROOT PROTOCOL AMENDMENT COMMITTED_PLAN FIXTURE_ROOT MSOLVE FRESH_OUTPUT\n  prime-gag-presentation-compiler analyze-holdout REPO_ROOT PLAN HOLDOUT_ROOT SEMANTIC_RESULT FRESH_OUTPUT".into()
}

fn main() {
    let args: Vec<_> = env::args().collect();
    let result = match args.as_slice() {
        [_, command, role, protocol, fixture_root, output] if command == "inspect" => inspect(
            Path::new(protocol),
            Path::new(fixture_root),
            Path::new(output),
            role,
        ),
        [_, command, repo_root, protocol, amendment, fixture_root, msolve, output]
            if command == "develop" =>
        {
            runner::run_development(
                Path::new(repo_root),
                Path::new(protocol),
                Path::new(amendment),
                Path::new(fixture_root),
                Path::new(msolve),
                Path::new(output),
            )
        }
        [_, command, repo_root, protocol, amendment, development_root, output]
            if command == "plan" =>
        {
            analyzer::freeze_plan(
                Path::new(repo_root),
                Path::new(protocol),
                Path::new(amendment),
                Path::new(development_root),
                Path::new(output),
            )
        }
        [_, command, repo_root, protocol, amendment, plan, fixture_root, msolve, output]
            if command == "holdout" =>
        {
            runner::run_holdout(
                Path::new(repo_root),
                Path::new(protocol),
                Path::new(amendment),
                Path::new(plan),
                Path::new(fixture_root),
                Path::new(msolve),
                Path::new(output),
            )
        }
        [_, command, repo_root, plan, holdout_root, semantic_result, output]
            if command == "analyze-holdout" =>
        {
            post_analysis::analyze_holdout(
                Path::new(repo_root),
                Path::new(plan),
                Path::new(holdout_root),
                Path::new(semantic_result),
                Path::new(output),
            )
        }
        _ => Err(usage()),
    };
    if let Err(error) = result {
        eprintln!("{error}");
        std::process::exit(2);
    }
}
