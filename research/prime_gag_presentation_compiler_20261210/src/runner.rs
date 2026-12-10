use prime_gag_presentation_compiler::{
    compile_system, dense_polynomials, evaluate, legal_orders, parse_msolve, render_msolve,
    secant_polynomials, structural_features, CompiledSystem, CurveRecord, Family, ParsedMsolve,
    Protocol, StructuralFeatures, SystemBundle,
};
use serde::{Deserialize, Serialize};
use sha2::{Digest, Sha256};
use std::collections::{BTreeMap, VecDeque};
use std::fs::{self, File};
use std::io::{BufWriter, Write};
use std::path::Path;
use std::process::{Command, Stdio};
use std::sync::atomic::{AtomicBool, Ordering};
use std::sync::{mpsc, Arc, Mutex};
use std::thread;
use std::time::{Duration, Instant, SystemTime, UNIX_EPOCH};

#[derive(Clone, Debug, Deserialize)]
struct Amendment {
    schema: String,
    state: String,
    parent_protocol_sha256: String,
    execution: ExecutionLimits,
    holdout_opened: bool,
}

#[derive(Clone, Debug, Deserialize)]
struct FrozenPlan {
    schema: String,
    state: String,
    protocol_sha256: String,
    amendment_sha256: String,
    msolve_sha256: String,
    analyzer_source_commit: String,
    source_manifest_sha256: String,
    selected_plan_by_degree: Vec<FrozenDegreePlan>,
    holdout_opened: bool,
}

#[derive(Clone, Debug, Deserialize)]
struct FrozenDegreePlan {
    d: usize,
    family: String,
    variable_order: Vec<String>,
}

#[derive(Clone, Debug, Deserialize)]
struct ExecutionLimits {
    workers: usize,
    solver_threads_per_process: usize,
    attempt_timeout_seconds: u64,
    maximum_attempts: usize,
    first_genericity_mode: u8,
    recovery_genericity_mode: u8,
    process_rss_limit_bytes: u64,
    host_mem_available_floor_bytes: u64,
    overall_development_timeout_seconds: u64,
    automatic_task_retries: usize,
    resume_in_place: bool,
}

#[derive(Clone, Debug)]
struct Task {
    task_id: String,
    cell: String,
    p: u64,
    d: usize,
    system_id: String,
    control_name: String,
    target_index: u64,
    family: Family,
    signs: Option<[i8; 2]>,
    order: Vec<String>,
    input: String,
    input_sha256: String,
    features: StructuralFeatures,
    retain_success: bool,
}

#[derive(Clone, Debug, Serialize)]
struct AttemptRecord {
    attempt: usize,
    genericity_mode: u8,
    status: String,
    exit_code: Option<i32>,
    observed_wall_millis: u128,
    observed_peak_rss_bytes: u64,
    stdout_bytes: usize,
    stderr_bytes: usize,
    output_bytes: usize,
    stdout_sha256: String,
    stderr_sha256: String,
    output_sha256: String,
    parsed: ParsedMsolve,
    retained_raw: Option<String>,
}

#[derive(Clone, Debug, Serialize)]
struct SolverRow {
    schema: &'static str,
    task_id: String,
    cell: String,
    p: u64,
    d: usize,
    system_id: String,
    control_name: String,
    target_index: u64,
    family: String,
    signs: Option<[i8; 2]>,
    variable_order: Vec<String>,
    input_sha256: String,
    support_sha256: String,
    induced_width: usize,
    degree_multiset: Vec<u32>,
    term_count_multiset: Vec<usize>,
    status: String,
    attempts: Vec<AttemptRecord>,
    charged_attempts: usize,
    total_f4_cells: u64,
    total_f4_rounds: usize,
    max_f4_matrix_cells: u64,
    max_f4_degree: Option<u32>,
    final_quotient_dimension: Option<u64>,
    observed_wall_millis: u128,
    reported_cpu_seconds: Option<f64>,
    observed_peak_rss_bytes: u64,
}

#[derive(Clone, Debug, Serialize)]
struct QualificationRecord {
    name: String,
    expected_roots: Option<u64>,
    status: String,
    attempts: Vec<AttemptRecord>,
}

#[derive(Clone, Debug, Serialize)]
struct MatrixResult {
    schema: String,
    role: String,
    protocol_id: String,
    protocol_sha256: String,
    amendment_sha256: String,
    source_commit: String,
    msolve_sha256: String,
    started_unix_seconds: u64,
    elapsed_millis: u128,
    workers: usize,
    qualification: Vec<QualificationRecord>,
    cells: Vec<String>,
    fixture_systems: usize,
    planned_solver_tasks: usize,
    completed_solver_tasks: usize,
    incomplete_solver_tasks: usize,
    charged_attempts: usize,
    total_f4_cells: u64,
    total_f4_rounds: usize,
    peak_observed_process_rss_bytes: u64,
    rows_sha256: String,
    plan_sha256: Option<String>,
    outcome: String,
    holdout_opened: bool,
}

fn digest(bytes: &[u8]) -> String {
    format!("{:x}", Sha256::digest(bytes))
}

fn read_bytes(path: &Path) -> Result<Vec<u8>, String> {
    fs::read(path).map_err(|error| format!("cannot read {}: {error}", path.display()))
}

fn write_new(path: &Path, bytes: &[u8]) -> Result<(), String> {
    if path.exists() {
        return Err(format!("refusing existing file {}", path.display()));
    }
    fs::write(path, bytes).map_err(|error| format!("cannot write {}: {error}", path.display()))
}

fn host_mem_available() -> Result<u64, String> {
    let text = fs::read_to_string("/proc/meminfo")
        .map_err(|error| format!("cannot read /proc/meminfo: {error}"))?;
    let kib = text
        .lines()
        .find_map(|line| line.strip_prefix("MemAvailable:"))
        .and_then(|rest| rest.split_whitespace().next())
        .and_then(|value| value.parse::<u64>().ok())
        .ok_or("cannot parse MemAvailable")?;
    Ok(kib.saturating_mul(1024))
}

fn process_rss(pid: u32) -> u64 {
    let Ok(text) = fs::read_to_string(format!("/proc/{pid}/status")) else {
        return 0;
    };
    text.lines()
        .find_map(|line| line.strip_prefix("VmRSS:"))
        .and_then(|rest| rest.split_whitespace().next())
        .and_then(|value| value.parse::<u64>().ok())
        .unwrap_or(0)
        .saturating_mul(1024)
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

fn git_success(root: &Path, arguments: &[&str]) -> Result<bool, String> {
    Command::new("git")
        .current_dir(root)
        .args(arguments)
        .status()
        .map(|status| status.success())
        .map_err(|error| format!("cannot run git: {error}"))
}

fn verify_source_manifest(path: &Path) -> Result<(), String> {
    let root = path.parent().ok_or("source manifest has no parent")?;
    let text = fs::read_to_string(path)
        .map_err(|error| format!("cannot read {}: {error}", path.display()))?;
    for (index, line) in text.lines().enumerate() {
        let (expected, relative) = line
            .split_once("  ")
            .ok_or_else(|| format!("malformed source-manifest line {}", index + 1))?;
        let candidate = root.join(relative);
        if file_sha256(&candidate)? != expected {
            return Err(format!(
                "source-manifest mismatch for {}",
                candidate.display()
            ));
        }
    }
    Ok(())
}

fn validate_committed_plan(
    repo_root: &Path,
    protocol_path: &Path,
    amendment_path: &Path,
    plan_path: &Path,
    msolve: &Path,
) -> Result<String, String> {
    let relative = plan_path
        .strip_prefix(repo_root)
        .map_err(|_| "plan is outside the repository")?;
    let relative = relative.to_str().ok_or("plan path is not UTF-8")?;
    if !git_output(
        repo_root,
        &[
            "status",
            "--porcelain",
            "--untracked-files=all",
            "--",
            relative,
        ],
    )?
    .is_empty()
    {
        return Err("holdout plan is uncommitted or dirty".into());
    }
    git_output(repo_root, &["ls-files", "--error-unmatch", "--", relative])?;
    let plan_commit = git_output(repo_root, &["log", "-1", "--format=%H", "--", relative])?;
    if plan_commit.is_empty()
        || !git_success(
            repo_root,
            &["merge-base", "--is-ancestor", &plan_commit, "HEAD"],
        )?
    {
        return Err("holdout plan commit is not ancestral to HEAD".into());
    }
    let bytes = read_bytes(plan_path)?;
    let plan_sha256 = digest(&bytes);
    let plan: FrozenPlan = serde_json::from_slice(&bytes)
        .map_err(|error| format!("cannot parse frozen plan: {error}"))?;
    if plan.schema != "prime-gag-frozen-plan/v1"
        || plan.state != "frozen-before-holdout"
        || plan.holdout_opened
    {
        return Err("plan is not frozen before holdout".into());
    }
    if !git_success(
        repo_root,
        &[
            "merge-base",
            "--is-ancestor",
            &plan.analyzer_source_commit,
            "HEAD",
        ],
    )? {
        return Err("plan analyzer source is not ancestral to HEAD".into());
    }
    if digest(&read_bytes(protocol_path)?) != plan.protocol_sha256
        || digest(&read_bytes(amendment_path)?) != plan.amendment_sha256
        || file_sha256(msolve)? != plan.msolve_sha256
    {
        return Err("plan protocol/amendment/solver binding failed".into());
    }
    let study_root = protocol_path.parent().ok_or("protocol has no parent")?;
    let source_manifest = study_root.join("SOURCE-MANIFEST.sha256");
    if file_sha256(&source_manifest)? != plan.source_manifest_sha256 {
        return Err("plan source-manifest hash changed".into());
    }
    verify_source_manifest(&source_manifest)?;
    let degrees: BTreeMap<_, _> = plan
        .selected_plan_by_degree
        .iter()
        .map(|entry| (entry.d, entry))
        .collect();
    if degrees.keys().copied().collect::<Vec<_>>() != vec![3, 4, 5] {
        return Err("plan does not select exactly d=3,4,5".into());
    }
    for entry in degrees.values() {
        let family = match entry.family.as_str() {
            "contracted-wire" => Family::ContractedWire,
            "retained-wire" => Family::RetainedWire,
            _ => return Err("plan contains an unknown family".into()),
        };
        if !legal_orders(family).contains(&entry.variable_order) {
            return Err(format!("plan has an illegal d={} order", entry.d));
        }
    }
    Ok(plan_sha256)
}

fn retain_attempt(attempt_dir: &Path, raw_root: &Path, label: &str) -> Result<String, String> {
    let destination = raw_root.join(label);
    if destination.exists() {
        return Err(format!(
            "duplicate raw destination {}",
            destination.display()
        ));
    }
    fs::rename(attempt_dir, &destination).map_err(|error| {
        format!(
            "cannot retain {} as {}: {error}",
            attempt_dir.display(),
            destination.display()
        )
    })?;
    Ok(format!("raw/{label}"))
}

fn invoke(
    msolve: &Path,
    input: &str,
    genericity_mode: u8,
    attempt: usize,
    attempt_dir: &Path,
    limits: &ExecutionLimits,
) -> Result<AttemptRecord, String> {
    fs::create_dir_all(attempt_dir)
        .map_err(|error| format!("cannot create {}: {error}", attempt_dir.display()))?;
    let input_path = attempt_dir.join("input.ms");
    let output_path = attempt_dir.join("output.ms");
    let stdout_path = attempt_dir.join("stdout.log");
    let stderr_path = attempt_dir.join("stderr.log");
    fs::write(&input_path, input)
        .map_err(|error| format!("cannot write {}: {error}", input_path.display()))?;
    let stdout_file = File::create(&stdout_path)
        .map_err(|error| format!("cannot create {}: {error}", stdout_path.display()))?;
    let stderr_file = File::create(&stderr_path)
        .map_err(|error| format!("cannot create {}: {error}", stderr_path.display()))?;
    let mut child = Command::new(msolve)
        .arg("-c")
        .arg(genericity_mode.to_string())
        .args(["-P", "1", "-t", "1", "-v", "2", "-f"])
        .arg(&input_path)
        .arg("-o")
        .arg(&output_path)
        .stdout(Stdio::from(stdout_file))
        .stderr(Stdio::from(stderr_file))
        .spawn()
        .map_err(|error| format!("cannot spawn {}: {error}", msolve.display()))?;
    let started = Instant::now();
    let mut peak_rss = 0u64;
    let mut forced_status = None;
    let exit_status = loop {
        peak_rss = peak_rss.max(process_rss(child.id()));
        if peak_rss > limits.process_rss_limit_bytes {
            forced_status = Some("rss-limit".to_string());
            let _ = child.kill();
            break child
                .wait()
                .map_err(|error| format!("cannot reap msolve: {error}"))?;
        }
        if started.elapsed() > Duration::from_secs(limits.attempt_timeout_seconds) {
            forced_status = Some("timeout".to_string());
            let _ = child.kill();
            break child
                .wait()
                .map_err(|error| format!("cannot reap msolve: {error}"))?;
        }
        if let Some(status) = child
            .try_wait()
            .map_err(|error| format!("cannot poll msolve: {error}"))?
        {
            break status;
        }
        thread::sleep(Duration::from_millis(1));
    };
    let stdout = fs::read(&stdout_path).unwrap_or_default();
    let stderr = fs::read(&stderr_path).unwrap_or_default();
    let output = fs::read(&output_path).unwrap_or_default();
    let stdout_text = String::from_utf8_lossy(&stdout);
    let stderr_text = String::from_utf8_lossy(&stderr);
    let output_text = String::from_utf8_lossy(&output);
    let parsed = parse_msolve(&stdout_text, &stderr_text, &output_text);
    let status = forced_status.unwrap_or_else(|| {
        if parsed.genericity_failed {
            "genericity-failed".to_string()
        } else if !exit_status.success() {
            "nonzero-exit".to_string()
        } else if parsed.no_solution {
            "no-solution".to_string()
        } else if parsed.positive_dimensional {
            "positive-dimensional".to_string()
        } else if parsed.quotient_dimension.is_some() {
            "solved".to_string()
        } else {
            "malformed-output".to_string()
        }
    });
    Ok(AttemptRecord {
        attempt,
        genericity_mode,
        status,
        exit_code: exit_status.code(),
        observed_wall_millis: started.elapsed().as_millis(),
        observed_peak_rss_bytes: peak_rss,
        stdout_bytes: stdout.len(),
        stderr_bytes: stderr.len(),
        output_bytes: output.len(),
        stdout_sha256: digest(&stdout),
        stderr_sha256: digest(&stderr),
        output_sha256: digest(&output),
        parsed,
        retained_raw: None,
    })
}

fn execute_task(
    task: Task,
    msolve: &Path,
    output_root: &Path,
    limits: &ExecutionLimits,
    overall_started: Instant,
) -> SolverRow {
    let mut attempts = Vec::new();
    let mut final_status = "incomplete".to_string();
    for attempt_number in 1..=limits.maximum_attempts {
        if overall_started.elapsed()
            > Duration::from_secs(limits.overall_development_timeout_seconds)
        {
            final_status = "overall-timeout-before-launch".into();
            break;
        }
        match host_mem_available() {
            Ok(available) if available >= limits.host_mem_available_floor_bytes => {}
            Ok(_) => {
                final_status = "host-memory-floor-before-launch".into();
                break;
            }
            Err(_) => {
                final_status = "host-memory-unavailable".into();
                break;
            }
        }
        let mode = if attempt_number == 1 {
            limits.first_genericity_mode
        } else {
            limits.recovery_genericity_mode
        };
        let attempt_dir = output_root
            .join("scratch")
            .join(&task.task_id)
            .join(format!("attempt-{attempt_number}"));
        let mut record = match invoke(
            msolve,
            &task.input,
            mode,
            attempt_number,
            &attempt_dir,
            limits,
        ) {
            Ok(record) => record,
            Err(error) => {
                let error_bytes = error.into_bytes();
                attempts.push(AttemptRecord {
                    attempt: attempt_number,
                    genericity_mode: mode,
                    status: "runner-error".into(),
                    exit_code: None,
                    observed_wall_millis: 0,
                    observed_peak_rss_bytes: 0,
                    stdout_bytes: 0,
                    stderr_bytes: error_bytes.len(),
                    output_bytes: 0,
                    stdout_sha256: digest(&[]),
                    stderr_sha256: digest(&error_bytes),
                    output_sha256: digest(&[]),
                    parsed: parse_msolve("", "", ""),
                    retained_raw: None,
                });
                final_status = "runner-error".into();
                break;
            }
        };
        let solved = matches!(record.status.as_str(), "solved" | "no-solution");
        let retry = record.status == "genericity-failed"
            && attempt_number == 1
            && limits.maximum_attempts >= 2;
        if task.retain_success || !solved {
            let label = format!("{}-a{attempt_number}", task.task_id);
            match retain_attempt(&attempt_dir, &output_root.join("raw"), &label) {
                Ok(path) => record.retained_raw = Some(path),
                Err(_) => {
                    record.status = "raw-retention-error".into();
                    final_status = "raw-retention-error".into();
                }
            }
        } else if fs::remove_dir_all(&attempt_dir).is_err() {
            record.status = "scratch-cleanup-error".into();
            final_status = "scratch-cleanup-error".into();
        }
        let record_status = record.status.clone();
        attempts.push(record);
        if solved && final_status == "incomplete" {
            final_status = record_status;
            break;
        }
        if retry && final_status == "incomplete" {
            continue;
        }
        if final_status == "incomplete" {
            final_status = record_status;
        }
        break;
    }
    let total_f4_cells = attempts.iter().map(|attempt| attempt.parsed.f4_cells).sum();
    let total_f4_rounds = attempts
        .iter()
        .map(|attempt| attempt.parsed.rounds.len())
        .sum();
    let max_f4_matrix_cells = attempts
        .iter()
        .flat_map(|attempt| &attempt.parsed.rounds)
        .map(|round| round.rows.saturating_mul(round.columns))
        .max()
        .unwrap_or(0);
    let max_f4_degree = attempts
        .iter()
        .filter_map(|attempt| attempt.parsed.max_degree)
        .max();
    let final_quotient_dimension = attempts.last().and_then(|attempt| {
        if attempt.parsed.no_solution {
            Some(0)
        } else {
            attempt.parsed.quotient_dimension
        }
    });
    let observed_wall_millis = attempts
        .iter()
        .map(|attempt| attempt.observed_wall_millis)
        .sum();
    let reported_cpu_seconds = if attempts
        .iter()
        .all(|attempt| attempt.parsed.reported_cpu_seconds.is_some())
    {
        Some(
            attempts
                .iter()
                .filter_map(|attempt| attempt.parsed.reported_cpu_seconds)
                .sum(),
        )
    } else {
        None
    };
    let observed_peak_rss_bytes = attempts
        .iter()
        .map(|attempt| attempt.observed_peak_rss_bytes)
        .max()
        .unwrap_or(0);
    SolverRow {
        schema: "prime-gag-msolve-row/v1",
        task_id: task.task_id,
        cell: task.cell,
        p: task.p,
        d: task.d,
        system_id: task.system_id,
        control_name: task.control_name,
        target_index: task.target_index,
        family: task.family.as_str().into(),
        signs: task.signs,
        variable_order: task.order,
        input_sha256: task.input_sha256,
        support_sha256: task.features.support_sha256,
        induced_width: task.features.induced_width,
        degree_multiset: task.features.degree_multiset,
        term_count_multiset: task.features.term_count_multiset,
        status: final_status,
        charged_attempts: attempts.len(),
        attempts,
        total_f4_cells,
        total_f4_rounds,
        max_f4_matrix_cells,
        max_f4_degree,
        final_quotient_dimension,
        observed_wall_millis,
        reported_cpu_seconds,
        observed_peak_rss_bytes,
    }
}

fn count_roots(
    polynomials: &[prime_gag_presentation_compiler::Polynomial],
    p: u64,
    width: usize,
) -> u64 {
    fn visit(
        polynomials: &[prime_gag_presentation_compiler::Polynomial],
        p: u64,
        width: usize,
        point: &mut Vec<u64>,
        count: &mut u64,
    ) {
        if point.len() == width {
            if polynomials
                .iter()
                .all(|polynomial| evaluate(polynomial, point, p) == 0)
            {
                *count += 1;
            }
            return;
        }
        for value in 0..p {
            point.push(value);
            visit(polynomials, p, width, point, count);
            point.pop();
        }
    }
    let mut count = 0;
    visit(polynomials, p, width, &mut Vec::new(), &mut count);
    count
}

fn qualification_attempt(
    name: &str,
    input: &str,
    mode: u8,
    expected_roots: Option<u64>,
    msolve: &Path,
    output_root: &Path,
    limits: &ExecutionLimits,
) -> Result<QualificationRecord, String> {
    let directory = output_root.join("qualification").join(name);
    let mut record = invoke(msolve, input, mode, 1, &directory, limits)?;
    record.retained_raw = Some(format!("qualification/{name}"));
    let observed = if record.parsed.no_solution {
        Some(0)
    } else {
        record.parsed.quotient_dimension
    };
    let pass = matches!(record.status.as_str(), "solved" | "no-solution")
        && expected_roots.is_none_or(|expected| observed == Some(expected));
    Ok(QualificationRecord {
        name: name.into(),
        expected_roots,
        status: if pass { "pass" } else { "fail" }.into(),
        attempts: vec![record],
    })
}

fn qualify(
    msolve: &Path,
    output_root: &Path,
    limits: &ExecutionLimits,
) -> Result<Vec<QualificationRecord>, String> {
    let mut records = Vec::new();
    records.push(qualification_attempt(
        "inconsistent-f17",
        "x\n17\nx-1,\nx-2\n",
        0,
        Some(0),
        msolve,
        output_root,
        limits,
    )?);
    records.push(qualification_attempt(
        "four-roots-f17",
        "x,y\n17\nx^2-1,\ny^2-1\n",
        2,
        Some(4),
        msolve,
        output_root,
        limits,
    )?);

    let curve = CurveRecord {
        p: 17,
        a: 2,
        b: 2,
        group_order: 19,
        generator: [0, 6],
    };
    let base_x = [5, 6, 10, 16];
    let h = [9, 9, 4];
    let dense = CompiledSystem {
        source_id: "f17-dense".into(),
        family: Family::ContractedWire,
        canonical_variables: vec!["x".into(), "z".into()],
        polynomials: dense_polynomials(&curve, &base_x, 10),
        predicate_sha256: "qualification".into(),
    };
    let dense_count = count_roots(&dense.polynomials, 17, 2);
    records.push(qualification_attempt(
        "decomposition-f17-contracted",
        &render_msolve(&dense, &["x".into(), "z".into()], 17)?,
        2,
        Some(dense_count),
        msolve,
        output_root,
        limits,
    )?);
    let mut retained_count = 0;
    for signs in [[1, 1], [1, -1], [-1, 1], [-1, -1]] {
        let compiled = CompiledSystem {
            source_id: format!("f17-retained-{}-{}", signs[0], signs[1]),
            family: Family::RetainedWire,
            canonical_variables: vec!["x".into(), "z".into(), "m".into()],
            polynomials: secant_polynomials(&curve, &h, &base_x, [10, 6], signs, true),
            predicate_sha256: "qualification".into(),
        };
        let expected = count_roots(&compiled.polynomials, 17, 3);
        retained_count += expected;
        records.push(qualification_attempt(
            &format!("decomposition-f17-retained-{}-{}", signs[0], signs[1]),
            &render_msolve(&compiled, &["x".into(), "z".into(), "m".into()], 17)?,
            2,
            Some(expected),
            msolve,
            output_root,
            limits,
        )?);
    }
    if retained_count != dense_count || records.iter().any(|record| record.status != "pass") {
        return Err("solver qualification failed".into());
    }
    Ok(records)
}

fn build_tasks(
    protocol: &Protocol,
    fixture_root: &Path,
    role: &str,
) -> Result<(Vec<Task>, Vec<String>, usize), String> {
    let mut tasks = Vec::new();
    let mut cells = Vec::new();
    let mut systems = 0;
    for cell in protocol
        .inputs
        .cells
        .iter()
        .filter(|cell| cell.role == role)
    {
        let path = fixture_root.join(&cell.directory).join("systems.json");
        let bytes = read_bytes(&path)?;
        if digest(&bytes) != cell.systems_sha256 {
            return Err(format!("{} hash mismatch", path.display()));
        }
        let bundle: SystemBundle = serde_json::from_slice(&bytes)
            .map_err(|error| format!("cannot parse {}: {error}", path.display()))?;
        if bundle.schema != "secant-graph-systems/v1" || bundle.systems.len() != cell.systems {
            return Err(format!("{} schema/count mismatch", path.display()));
        }
        cells.push(cell.directory.clone());
        systems += bundle.systems.len();
        for system in &bundle.systems {
            if system.p != cell.p || system.d != cell.d {
                return Err(format!("{} crosses protocol cell", system.id));
            }
            let compiled = compile_system(system)?;
            for root in &system.expected_roots {
                if compiled
                    .polynomials
                    .iter()
                    .any(|polynomial| evaluate(polynomial, root, system.p) != 0)
                {
                    return Err(format!(
                        "{} expected root fails regenerated input",
                        system.id
                    ));
                }
            }
            for order in legal_orders(compiled.family) {
                let features = structural_features(system, &compiled, &order)?;
                let input = render_msolve(&compiled, &order, system.p)?;
                let input_sha256 = digest(input.as_bytes());
                let identity = serde_json::json!({
                    "schema": "prime-gag-task/v1",
                    "cell": cell.directory,
                    "system_id": system.id,
                    "family": compiled.family.as_str(),
                    "order": order,
                    "input_sha256": input_sha256,
                });
                let task_id =
                    digest(&serde_json::to_vec(&identity).map_err(|error| error.to_string())?)
                        [..20]
                        .to_string();
                tasks.push(Task {
                    task_id,
                    cell: cell.directory.clone(),
                    p: system.p,
                    d: system.d,
                    system_id: system.id.clone(),
                    control_name: system.control_name.clone(),
                    target_index: system.target_index,
                    family: compiled.family,
                    signs: system.signs,
                    order,
                    input,
                    input_sha256,
                    features,
                    retain_success: system.target_index == 0,
                });
            }
        }
    }
    tasks.sort_by(|left, right| left.task_id.cmp(&right.task_id));
    if tasks
        .windows(2)
        .any(|pair| pair[0].task_id == pair[1].task_id)
    {
        return Err("task-id collision".into());
    }
    Ok((tasks, cells, systems))
}

fn execute_tasks(
    tasks: Vec<Task>,
    msolve: &Path,
    output_root: &Path,
    limits: &ExecutionLimits,
    overall_started: Instant,
    role: &str,
) -> Result<Vec<SolverRow>, String> {
    let task_count = tasks.len();
    let queue = Arc::new(Mutex::new(VecDeque::from(tasks)));
    let abort = Arc::new(AtomicBool::new(false));
    let (sender, receiver) = mpsc::channel();
    let mut handles = Vec::new();
    for _ in 0..limits.workers {
        let queue = Arc::clone(&queue);
        let abort = Arc::clone(&abort);
        let sender = sender.clone();
        let msolve = msolve.to_path_buf();
        let output_root = output_root.to_path_buf();
        let limits = limits.clone();
        handles.push(thread::spawn(move || loop {
            if abort.load(Ordering::Relaxed) {
                break;
            }
            let task = match queue.lock() {
                Ok(mut queue) => queue.pop_front(),
                Err(_) => {
                    abort.store(true, Ordering::Relaxed);
                    break;
                }
            };
            let Some(task) = task else {
                break;
            };
            let row = execute_task(task, &msolve, &output_root, &limits, overall_started);
            if matches!(
                row.status.as_str(),
                "overall-timeout-before-launch"
                    | "host-memory-floor-before-launch"
                    | "host-memory-unavailable"
            ) {
                abort.store(true, Ordering::Relaxed);
            }
            if sender.send(row).is_err() {
                abort.store(true, Ordering::Relaxed);
                break;
            }
        }));
    }
    drop(sender);
    let mut rows = Vec::with_capacity(task_count);
    for row in receiver {
        rows.push(row);
        if rows.len() % 500 == 0 || rows.len() == task_count {
            eprintln!(
                "{role} progress: {}/{} solver tasks ({:.1}%)",
                rows.len(),
                task_count,
                100.0 * rows.len() as f64 / task_count as f64
            );
        }
    }
    for handle in handles {
        handle.join().map_err(|_| "worker thread panicked")?;
    }
    if !abort.load(Ordering::Relaxed) && rows.len() != task_count {
        return Err(format!(
            "received {} rows for {task_count} tasks",
            rows.len()
        ));
    }
    rows.sort_by(|left, right| left.task_id.cmp(&right.task_id));
    Ok(rows)
}

fn file_sha256(path: &Path) -> Result<String, String> {
    read_bytes(path).map(|bytes| digest(&bytes))
}

struct MatrixRun<'a> {
    repo_root: &'a Path,
    protocol_path: &'a Path,
    amendment_path: &'a Path,
    fixture_root: &'a Path,
    msolve: &'a Path,
    output_root: &'a Path,
    role: &'a str,
    plan_sha256: Option<String>,
}

fn run_matrix(run: MatrixRun<'_>) -> Result<(), String> {
    let MatrixRun {
        repo_root,
        protocol_path,
        amendment_path,
        fixture_root,
        msolve,
        output_root,
        role,
        plan_sha256,
    } = run;
    if !matches!(role, "development" | "holdout") {
        return Err("matrix role must be development or holdout".into());
    }
    if output_root.exists() {
        return Err(format!(
            "refusing existing output {}",
            output_root.display()
        ));
    }
    let dirty = git_output(
        repo_root,
        &["status", "--porcelain", "--untracked-files=no"],
    )?;
    if !dirty.is_empty() {
        return Err(format!("refusing {role} run from a tracked-dirty tree"));
    }
    let source_commit = git_output(repo_root, &["rev-parse", "HEAD"])?;
    let protocol_bytes = read_bytes(protocol_path)?;
    let protocol_sha256 = digest(&protocol_bytes);
    let protocol: Protocol = serde_json::from_slice(&protocol_bytes)
        .map_err(|error| format!("cannot parse protocol: {error}"))?;
    let amendment_bytes = read_bytes(amendment_path)?;
    let amendment_sha256 = digest(&amendment_bytes);
    let amendment: Amendment = serde_json::from_slice(&amendment_bytes)
        .map_err(|error| format!("cannot parse amendment: {error}"))?;
    if amendment.schema != "prime-gag-presentation-compiler-amendment/v1"
        || amendment.state != "frozen-before-bound-fixture-msolve"
        || amendment.parent_protocol_sha256 != protocol_sha256
        || amendment.holdout_opened
    {
        return Err("protocol/amendment binding failed".into());
    }
    let limits = &amendment.execution;
    if limits.workers != 5
        || limits.solver_threads_per_process != 1
        || limits.maximum_attempts != 2
        || limits.automatic_task_retries != 0
        || limits.resume_in_place
    {
        return Err("amended execution envelope changed".into());
    }
    let msolve_sha256 = file_sha256(msolve)?;
    if msolve_sha256 != protocol.solver.binary_sha256 {
        return Err("msolve hash mismatch".into());
    }
    let flint = msolve
        .parent()
        .and_then(Path::parent)
        .ok_or("msolve path has no bundle root")?
        .join("lib/libflint.so.19.0.0");
    if file_sha256(&flint)? != protocol.solver.flint_shared_object_sha256 {
        return Err("FLINT shared-object hash mismatch".into());
    }
    if host_mem_available()? < limits.host_mem_available_floor_bytes {
        return Err("host starts below amended memory floor".into());
    }
    fs::create_dir_all(output_root.join("raw"))
        .map_err(|error| format!("cannot create output: {error}"))?;
    fs::create_dir_all(output_root.join("scratch"))
        .map_err(|error| format!("cannot create scratch: {error}"))?;
    let started_unix_seconds = SystemTime::now()
        .duration_since(UNIX_EPOCH)
        .map_err(|error| error.to_string())?
        .as_secs();
    let overall_started = Instant::now();
    let running = serde_json::json!({
        "schema": format!("prime-gag-{role}-running/v1"),
        "role": role,
        "source_commit": source_commit,
        "protocol_sha256": protocol_sha256,
        "amendment_sha256": amendment_sha256,
        "msolve_sha256": msolve_sha256,
        "plan_sha256": plan_sha256.clone(),
        "holdout_opened": role == "holdout",
    });
    write_new(
        &output_root.join("run-start.json"),
        &serde_json::to_vec_pretty(&running).map_err(|error| error.to_string())?,
    )?;
    let qualification = qualify(msolve, output_root, limits)?;
    let (tasks, cells, fixture_systems) = build_tasks(&protocol, fixture_root, role)?;
    let expected_cells = if role == "development" { 5 } else { 4 };
    let expected_tasks = if role == "development" {
        33_228
    } else {
        39_780
    };
    if cells.len() != expected_cells || tasks.len() != expected_tasks {
        return Err(format!(
            "{role} matrix has {} cells/{} tasks, expected {expected_cells}/{expected_tasks}",
            cells.len(),
            tasks.len()
        ));
    }
    let planned_solver_tasks = tasks.len();
    let rows = execute_tasks(tasks, msolve, output_root, limits, overall_started, role)?;
    let rows_path = output_root.join("rows.jsonl");
    let rows_file = File::create(&rows_path)
        .map_err(|error| format!("cannot create {}: {error}", rows_path.display()))?;
    let mut writer = BufWriter::new(rows_file);
    for row in &rows {
        serde_json::to_writer(&mut writer, row).map_err(|error| error.to_string())?;
        writer.write_all(b"\n").map_err(|error| error.to_string())?;
    }
    writer.flush().map_err(|error| error.to_string())?;
    let rows_sha256 = file_sha256(&rows_path)?;
    let incomplete_solver_tasks = rows
        .iter()
        .filter(|row| !matches!(row.status.as_str(), "solved" | "no-solution"))
        .count();
    let completed_solver_tasks = rows.len() - incomplete_solver_tasks;
    let charged_attempts = rows.iter().map(|row| row.charged_attempts).sum();
    let total_f4_cells = rows.iter().map(|row| row.total_f4_cells).sum();
    let total_f4_rounds = rows.iter().map(|row| row.total_f4_rounds).sum();
    let peak_observed_process_rss_bytes = rows
        .iter()
        .map(|row| row.observed_peak_rss_bytes)
        .max()
        .unwrap_or(0);
    let outcome = if incomplete_solver_tasks == 0 && completed_solver_tasks == planned_solver_tasks
    {
        if role == "development" {
            "DEVELOPMENT_COMPLETE_PLAN_NOT_FROZEN"
        } else {
            "HOLDOUT_COMPLETE_ANALYSIS_PENDING"
        }
    } else {
        "INCOMPLETE"
    };
    let result = MatrixResult {
        schema: format!("prime-gag-{role}-result/v1"),
        role: role.into(),
        protocol_id: protocol.protocol_id,
        protocol_sha256,
        amendment_sha256,
        source_commit,
        msolve_sha256,
        started_unix_seconds,
        elapsed_millis: overall_started.elapsed().as_millis(),
        workers: limits.workers,
        qualification,
        cells,
        fixture_systems,
        planned_solver_tasks,
        completed_solver_tasks,
        incomplete_solver_tasks,
        charged_attempts,
        total_f4_cells,
        total_f4_rounds,
        peak_observed_process_rss_bytes,
        rows_sha256,
        plan_sha256: plan_sha256.clone(),
        outcome: outcome.into(),
        holdout_opened: role == "holdout",
    };
    let result_path = output_root.join("result.json");
    write_new(
        &result_path,
        &serde_json::to_vec_pretty(&result).map_err(|error| error.to_string())?,
    )?;
    let manifest = serde_json::json!({
        "schema": format!("prime-gag-{role}-manifest/v1"),
        "role": role,
        "result_sha256": file_sha256(&result_path)?,
        "rows_sha256": file_sha256(&rows_path)?,
        "source_commit": result.source_commit,
        "protocol_sha256": result.protocol_sha256,
        "amendment_sha256": result.amendment_sha256,
        "plan_sha256": plan_sha256,
        "outcome": result.outcome,
        "holdout_opened": role == "holdout",
    });
    write_new(
        &output_root.join("manifest.json"),
        &serde_json::to_vec_pretty(&manifest).map_err(|error| error.to_string())?,
    )?;
    if output_root.join("scratch").exists() {
        fs::remove_dir_all(output_root.join("scratch"))
            .map_err(|error| format!("cannot remove scoped scratch: {error}"))?;
    }
    Ok(())
}

pub fn run_development(
    repo_root: &Path,
    protocol_path: &Path,
    amendment_path: &Path,
    fixture_root: &Path,
    msolve: &Path,
    output_root: &Path,
) -> Result<(), String> {
    run_matrix(MatrixRun {
        repo_root,
        protocol_path,
        amendment_path,
        fixture_root,
        msolve,
        output_root,
        role: "development",
        plan_sha256: None,
    })
}

pub fn run_holdout(
    repo_root: &Path,
    protocol_path: &Path,
    amendment_path: &Path,
    plan_path: &Path,
    fixture_root: &Path,
    msolve: &Path,
    output_root: &Path,
) -> Result<(), String> {
    let plan_sha256 =
        validate_committed_plan(repo_root, protocol_path, amendment_path, plan_path, msolve)?;
    run_matrix(MatrixRun {
        repo_root,
        protocol_path,
        amendment_path,
        fixture_root,
        msolve,
        output_root,
        role: "holdout",
        plan_sha256: Some(plan_sha256),
    })
}
