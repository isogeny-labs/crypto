// Satisfiable planted-relation cells for the cover experiment.
// See PLAN_PLANTED.md. All construction, verification, execution and parsing are Rust.

use super::*;

const PLANTED_CONTROL_SEED: u64 = 0xa54f_f53a_5f1d_36f1;

#[derive(Clone)]
struct Build {
    name: String,
    m: usize,
    size: usize,
    arm: String,
    base: Vec<u64>,
    indices: Vec<usize>,
    points: Vec<(u64, u64)>,
    target: (u64, u64),
    polys: Vec<Poly>,
}

fn planted_name(m: usize, size: usize, arm: &str) -> String {
    format!("planted_m{}_B{}_{}", m, size, arm)
}
fn vars_for(m: usize) -> Vec<String> { (0..m).map(|i| format!("x{}", i + 1)).collect() }
fn input_text(f: &Fp, b: &Build) -> String {
    let vars = vars_for(b.m);
    format!("{}\n{}\n{}\n", vars.join(","), P,
        b.polys.iter().map(|p| p.to_msolve(f, &vars)).collect::<Vec<_>>().join(",\n"))
}
fn join_nums(v: &[u64]) -> String { v.iter().map(|x| x.to_string()).collect::<Vec<_>>().join(";") }
fn join_indices(v: &[usize]) -> String { v.iter().map(|x| x.to_string()).collect::<Vec<_>>().join(";") }
fn join_points(v: &[(u64, u64)]) -> String {
    v.iter().map(|(x, y)| format!("{}:{}", x, y)).collect::<Vec<_>>().join(";")
}
fn sum_points(f: &Fp, e: &WC, points: &[(u64, u64)]) -> Pt {
    let mut sum = None;
    for &p in points { sum = w_add(f, e, sum, Some(p)); }
    sum
}

fn choose_planted(f: &Fp, e: &WC, base: &[u64], m: usize) -> (Vec<usize>, Vec<(u64, u64)>, (u64, u64)) {
    let canonical: Vec<(u64, u64)> = base.iter().map(|&x| {
        let y = f.sqroot(w_rhs(f, e, x)).expect("base x is not on curve");
        assert!(y != 0);
        (x, y)
    }).collect();
    match m {
        2 => {
            for i in 0..canonical.len() {
                for j in i + 1..canonical.len() {
                    let points = vec![canonical[i], canonical[j]];
                    if let Some(target) = sum_points(f, e, &points) {
                        return (vec![i, j], points, target);
                    }
                }
            }
        }
        3 => {
            for i in 0..canonical.len() {
                for j in i + 1..canonical.len() {
                    for k in j + 1..canonical.len() {
                        let points = vec![canonical[i], canonical[j], canonical[k]];
                        if let Some(target) = sum_points(f, e, &points) {
                            return (vec![i, j, k], points, target);
                        }
                    }
                }
            }
        }
        _ => unreachable!(),
    }
    panic!("no affine planted combination")
}

fn real_build(f: &Fp, e: &WC, s3: &Poly, s4: &Poly, m: usize, size: usize, arm: &str, base: &[u64]) -> Build {
    let (indices, points, target) = choose_planted(f, e, base, m);
    let xs: Vec<u64> = points.iter().map(|p| p.0).collect();
    let summation = if m == 2 {
        s3.remove_var_with_value(f, 2, target.0)
    } else {
        s4.remove_var_with_value(f, 3, target.0)
    };
    let mut polys = vec![summation];
    for i in 0..m { polys.push(membership_poly(f, m, i, base)); }
    for &p in &points { assert!(w_on(f, e, &Some(p))); }
    assert_eq!(sum_points(f, e, &points), Some(target));
    assert!(polys.iter().all(|p| p.eval(f, &xs) == 0));
    Build { name: planted_name(m, size, arm), m, size, arm: arm.to_string(),
        base: base.to_vec(), indices, points, target, polys }
}

fn monomial_value(f: &Fp, exponents: &[u32], values: &[u64]) -> u64 {
    let mut out = 1;
    for (i, k) in exponents.iter().enumerate() { out = f.mul(out, f.pow(values[i], *k as u64)); }
    out
}

fn control_build(f: &Fp, e: &WC, map: &Build) -> Build {
    let xs: Vec<u64> = map.points.iter().map(|p| p.0).collect();
    let original = &map.polys[0];
    let mut rng = Rng(PLANTED_CONTROL_SEED ^ ((map.m as u64) << 32) ^ map.size as u64);
    let mut conditioned = None;
    for _ in 0..10000 {
        let candidate = original.randomize_support(f, &mut rng, None);
        let value = candidate.eval(f, &xs);
        if value == 0 { continue; }
        let terms: Vec<(Vec<u32>, u64)> = candidate.terms.iter().map(|(e, c)| (e.clone(), *c)).collect();
        for (exponents, coefficient) in terms {
            let monomial = monomial_value(f, &exponents, &xs);
            assert_ne!(monomial, 0); // non-2-torsion base x-values are nonzero
            let adjusted = f.sub(coefficient, f.div(value, monomial));
            if adjusted == 0 { continue; } // preserve exact support
            let mut rooted = candidate.clone();
            rooted.terms.insert(exponents, adjusted);
            if rooted.eval(f, &xs) == 0 && rooted.terms.len() == original.terms.len() {
                conditioned = Some(rooted);
                break;
            }
        }
        if conditioned.is_some() { break; }
    }
    let summation = conditioned.expect("could not condition random control on planted root");
    assert_eq!(summation.total_degree(), original.total_degree());
    for i in 0..map.m { assert_eq!(summation.degree_var(i), original.degree_var(i)); }
    assert!(summation.terms.keys().eq(original.terms.keys()));
    let mut polys = vec![summation];
    polys.extend(map.polys[1..].iter().cloned());
    assert!(polys.iter().all(|p| p.eval(f, &xs) == 0));
    assert_eq!(sum_points(f, e, &map.points), Some(map.target));
    Build { name: planted_name(map.m, map.size, "control"), m: map.m, size: map.size,
        arm: "control".to_string(), base: map.base.clone(), indices: map.indices.clone(),
        points: map.points.clone(), target: map.target, polys }
}

fn builds() -> Vec<Build> {
    let f = Fp::new(P);
    let e = WC { a: A, b: BCOEF, c: CCOEF };
    let s3 = s3_poly(&f, &e, 3, [0, 1, 2]);
    let s4 = s4_poly(&f, &e);
    let mut out = Vec::new();
    for &size in &LADDER_B {
        let (_generic, interval, map, _map_s, random) = select_bases(&f, &e, size);
        for &m in &[2usize, 3usize] {
            let map_build = real_build(&f, &e, &s3, &s4, m, size, "map", &map);
            for arm in ARMS {
                let b = match arm {
                    "map" => map_build.clone(),
                    "interval" => real_build(&f, &e, &s3, &s4, m, size, arm, &interval),
                    "random" => real_build(&f, &e, &s3, &s4, m, size, arm, &random),
                    "control" => control_build(&f, &e, &map_build),
                    _ => unreachable!(),
                };
                let xs: Vec<u64> = b.points.iter().map(|p| p.0).collect();
                assert!(b.polys.iter().all(|p| p.eval(&f, &xs) == 0));
                assert_eq!(sum_points(&f, &e, &b.points), Some(b.target));
                out.push(b);
            }
        }
    }
    assert_eq!(out.len(), 24);
    out
}

pub fn generate() {
    for d in ["planted_inputs", "planted_logs", "planted_outputs", "planted_time"] {
        fs::create_dir_all(d).unwrap();
    }
    let f = Fp::new(P);
    let cells = builds();
    let mut systems = String::from("cell\tm\tB\tarm\tnvars\tnequations\tequation_total_degrees\tequation_per_variable_degrees\tequation_monomials\tbase_x\tselected_indices\tplanted_points_x_y\ttarget_x\ttarget_y\tplanted_input_zero\tgroup_sum_verified\n");
    let mut validation = String::from(format!("planted_cells=24 planted_control_seed={} control=random_semaev_conditioned_on_map_root_with_map_membership\n", PLANTED_CONTROL_SEED));
    for b in &cells {
        fs::write(Path::new("planted_inputs").join(format!("{}.ms", b.name)), input_text(&f, b)).unwrap();
        let degrees = b.polys.iter().map(|p| p.total_degree().to_string()).collect::<Vec<_>>().join(";");
        let pervar = b.polys.iter().map(|p| (0..b.m).map(|i| p.degree_var(i).to_string()).collect::<Vec<_>>().join(",")).collect::<Vec<_>>().join(";");
        let monomials = b.polys.iter().map(|p| p.terms.len().to_string()).collect::<Vec<_>>().join(";");
        systems.push_str(&format!("{}\t{}\t{}\t{}\t{}\t{}\t{}\t{}\t{}\t{}\t{}\t{}\t{}\t{}\tyes\tyes\n",
            b.name, b.m, b.size, b.arm, b.m, b.polys.len(), degrees, pervar, monomials,
            join_nums(&b.base), join_indices(&b.indices), join_points(&b.points), b.target.0, b.target.1));
        validation.push_str(&format!("{} target=({},{}) planted=({}) input_zero=yes group_sum=yes\n",
            b.name, b.target.0, b.target.1, join_points(&b.points)));
    }
    fs::write("planted_systems.tsv", systems).unwrap();
    fs::write("planted_validation.txt", validation).unwrap();
    println!("generated and certified 24 planted-relation inputs");
}

pub fn run() {
    for b in builds() {
        let log_path = Path::new("planted_logs").join(format!("{}.log", b.name));
        if log_path.exists() {
            eprintln!("refusing to overwrite existing planted cell log: {}", log_path.display());
            continue;
        }
        let input = Path::new("planted_inputs").join(format!("{}.ms", b.name));
        let output = Path::new("planted_outputs").join(format!("{}.out", b.name));
        let timing = Path::new("planted_time").join(format!("{}.time", b.name));
        let log = File::create(&log_path).unwrap();
        let err = log.try_clone().unwrap();
        let start = Instant::now();
        let status = Command::new("/usr/bin/prlimit")
            .arg(format!("--as={}", ADDRESS_SPACE_BYTES))
            .arg("--")
            .arg("/usr/bin/time")
            .arg("-v")
            .arg("-o").arg(&timing)
            .arg("/usr/bin/timeout")
            .arg("--signal=TERM")
            .arg("--kill-after=10s")
            .arg(format!("{}s", TIMEOUT_SECONDS))
            .arg("/usr/bin/msolve")
            .arg("-f").arg(&input)
            .arg("-o").arg(&output)
            .arg("-v").arg("2")
            .arg("-t").arg("1")
            .arg("-c").arg("0")
            .arg("-d").arg("0")
            .stdout(Stdio::from(log))
            .stderr(Stdio::from(err))
            .status()
            .unwrap();
        let elapsed = start.elapsed();
        let mut status_file = File::create(Path::new("planted_logs").join(format!("{}.status", b.name))).unwrap();
        writeln!(status_file, "cell={}", b.name).unwrap();
        writeln!(status_file, "exit_code={}", status.code().map(|x| x.to_string()).unwrap_or_else(|| "signal".to_string())).unwrap();
        writeln!(status_file, "rust_wall_seconds={:.6}", elapsed.as_secs_f64()).unwrap();
        writeln!(status_file, "timeout_seconds={}", TIMEOUT_SECONDS).unwrap();
        writeln!(status_file, "address_space_limit_bytes={}", ADDRESS_SPACE_BYTES).unwrap();
        eprintln!("{} exit={} wall={:.3}s", b.name, status, elapsed.as_secs_f64());
    }
}

struct Stats {
    degrees: Vec<u32>,
    matrices: Vec<(u32, usize, usize)>,
    selected_pairs_sum: u64,
    matrix_work: u128,
    max_rows: usize,
    max_cols: usize,
    final_matrix: String,
}
fn f4_stats(log: &str) -> Stats {
    let mut degrees = Vec::new();
    let mut matrices = Vec::new();
    let mut selected_pairs_sum = 0;
    let mut matrix_work = 0u128;
    let mut max_rows = 0;
    let mut max_cols = 0;
    let mut final_matrix = "NA".to_string();
    for line in log.lines() {
        let t: Vec<&str> = line.split_whitespace().collect();
        if t.len() >= 12 && t[4] == "x" && t.iter().any(|v| *v == "new") && t.iter().any(|v| *v == "zero") {
            if let (Ok(deg), Ok(sel), Ok(_pairs), Ok(rows), Ok(cols)) = (
                t[0].parse::<u32>(), t[1].parse::<u64>(), t[2].parse::<u64>(),
                t[3].parse::<usize>(), t[5].parse::<usize>()) {
                degrees.push(deg);
                matrices.push((deg, rows, cols));
                selected_pairs_sum += sel;
                matrix_work += rows as u128 * cols as u128;
                max_rows = max_rows.max(rows);
                max_cols = max_cols.max(cols);
            }
        }
        if t.len() >= 6 && t[0] == "reduce" && t[1] == "final" && t[2] == "basis" && t[4] == "x" {
            if let (Ok(rows), Ok(cols)) = (t[3].parse::<usize>(), t[5].parse::<usize>()) {
                final_matrix = format!("{} x {}", rows, cols);
            }
        }
    }
    Stats { degrees, matrices, selected_pairs_sum, matrix_work, max_rows, max_cols, final_matrix }
}

pub fn parse() {
    let f = Fp::new(P);
    let e = WC { a: A, b: BCOEF, c: CCOEF };
    let mut out = String::from("cell\tm\tB\tarm\texit_code\tsolution_status\tsolution_found\tplanted_certified\trecovered\trust_wall_seconds\ttime_wall_seconds\tmsolve_overall_seconds\tpeak_rss_kb\tmax_step_degree\tstep_degrees\tf4_rounds\tmatrix_dimensions_deg_rows_cols\tmatrix_work_sum_rows_cols\tmax_matrix_rows\tmax_matrix_columns\tmsolve_max_matrix\tfinal_reduction_matrix\tselected_pairs_sum\tpairs_reduced\trows_reduced\tzero_reductions\tgm_criterion\tbasis_size\tbasis_terms\tfirst_fall_degree\tfield_multiplications\tnote\n");
    let mut table = String::from("| m | B | arm | status | recovered | dmax | rounds | max matrix | rows | zero red. | pairs | matrix work | ext s | msolve s | peak KiB |\n|---:|---:|---|---|---|---:|---:|---|---:|---:|---:|---:|---:|---:|---:|\n");
    let mut solution_count = 0usize;
    let mut recovered_count = 0usize;
    let mut max_external = 0f64;
    let mut max_peak = 0u64;
    for b in builds() {
        // Recompute the mathematical input and both halves of the recovery certificate.
        let expected_input = input_text(&f, &b);
        let actual_input = fs::read_to_string(Path::new("planted_inputs").join(format!("{}.ms", b.name))).unwrap();
        assert_eq!(expected_input, actual_input, "planted input changed after generation");
        let xs: Vec<u64> = b.points.iter().map(|p| p.0).collect();
        let input_zero = b.polys.iter().all(|p| p.eval(&f, &xs) == 0);
        let group_ok = b.points.iter().all(|p| w_on(&f, &e, &Some(*p)))
            && sum_points(&f, &e, &b.points) == Some(b.target);
        let planted_certified = input_zero && group_ok;

        let status_text = fs::read_to_string(Path::new("planted_logs").join(format!("{}.status", b.name))).unwrap_or_default();
        let exit = status_text.lines().find_map(|l| l.strip_prefix("exit_code=")).unwrap_or("NA");
        let rust_wall = status_text.lines().find_map(|l| l.strip_prefix("rust_wall_seconds=")).unwrap_or("NA");
        let timing = fs::read_to_string(Path::new("planted_time").join(format!("{}.time", b.name))).unwrap_or_default();
        let time_wall = timing.lines().find_map(|l| l.split_once(": ").and_then(|(k, v)|
            if k.trim() == "Elapsed (wall clock) time (h:mm:ss or m:ss)" { Some(v.trim()) } else { None })).unwrap_or("NA");
        let time_wall_seconds = clock_seconds(time_wall).map(|v| format!("{:.6}", v)).unwrap_or_else(|| "NA".to_string());
        let peak = timing.lines().find_map(|l| l.split_once(": ").and_then(|(k, v)|
            if k.trim() == "Maximum resident set size (kbytes)" { Some(v.trim()) } else { None })).unwrap_or("NA");
        let log = fs::read_to_string(Path::new("planted_logs").join(format!("{}.log", b.name))).unwrap_or_default();
        let output = fs::read_to_string(Path::new("planted_outputs").join(format!("{}.out", b.name))).unwrap_or_default();
        let stats = f4_stats(&log);
        let solution_status = if exit != "0" {
            "process_failure"
        } else if log.contains("Computation failed") || log.contains("Staircase is not generic") {
            "unfinished_nongeneric"
        } else if output.trim_start().starts_with("[-1]") || log.contains("No solution") {
            "no_solution"
        } else if output.trim().is_empty() {
            "no_output"
        } else if output.trim_start().starts_with("[1,") {
            "positive_dimensional"
        } else {
            "finite"
        };
        let solution_found = solution_status == "finite" || solution_status == "positive_dimensional";
        let recovered = solution_found && planted_certified;
        let max_degree = stats.degrees.iter().max().map(|d| d.to_string()).unwrap_or_else(|| "NA".to_string());
        let degrees = if stats.degrees.is_empty() { "NA".to_string() } else {
            stats.degrees.iter().map(|d| d.to_string()).collect::<Vec<_>>().join(";") };
        let matrices = if stats.matrices.is_empty() { "NA".to_string() } else {
            stats.matrices.iter().map(|(d, r, c)| format!("{}:{}x{}", d, r, c)).collect::<Vec<_>>().join(";") };
        let msolve_time = log_f64(&log, "msolve overall time").map(|v| format!("{:.6}", v)).unwrap_or_else(|| "NA".to_string());
        let max_matrix = log_scalar(&log, "max. matrix data").and_then(|v| v.split('(').next().map(|s| s.trim().to_string())).unwrap_or_else(|| "NA".to_string());
        let pairs_reduced = log_u64(&log, "#pairs reduced").map(|v| v.to_string()).unwrap_or_else(|| "NA".to_string());
        let rows_reduced = log_u64(&log, "#rows reduced").map(|v| v.to_string()).unwrap_or_else(|| "NA".to_string());
        let zero_reductions = log_u64(&log, "#zero reductions").map(|v| v.to_string()).unwrap_or_else(|| "NA".to_string());
        let gm = log_u64(&log, "#GM criterion").map(|v| v.to_string()).unwrap_or_else(|| "NA".to_string());
        let basis_size = log_u64(&log, "size of basis").map(|v| v.to_string()).unwrap_or_else(|| "NA".to_string());
        let basis_terms = log_u64(&log, "#terms in basis").map(|v| v.to_string()).unwrap_or_else(|| "NA".to_string());
        let note = if recovered { "planted_root_and_group_sum_verified" } else { "recovery_gate_failed_or_solver_unfinished" };
        out.push_str(&format!("{}\t{}\t{}\t{}\t{}\t{}\t{}\t{}\t{}\t{}\t{}\t{}\t{}\t{}\t{}\t{}\t{}\t{}\t{}\t{}\t{}\t{}\t{}\t{}\t{}\t{}\t{}\t{}\t{}\tNA\tNA\t{}\n",
            b.name, b.m, b.size, b.arm, exit, solution_status,
            if solution_found { "yes" } else { "no" }, if planted_certified { "yes" } else { "no" },
            if recovered { "yes" } else { "no" }, rust_wall, time_wall_seconds, msolve_time, peak,
            max_degree, degrees, stats.degrees.len(), matrices, stats.matrix_work,
            stats.max_rows, stats.max_cols, max_matrix, stats.final_matrix, stats.selected_pairs_sum,
            pairs_reduced, rows_reduced, zero_reductions, gm, basis_size, basis_terms, note));
        if solution_found { solution_count += 1; }
        if recovered { recovered_count += 1; }
        max_external = max_external.max(rust_wall.parse::<f64>().unwrap_or(0.0));
        max_peak = max_peak.max(peak.parse::<u64>().unwrap_or(0));
        table.push_str(&format!("| {} | {} | {} | {} | {} | {} | {} | {} | {} | {} | {} | {} | {} | {} | {} |\n",
            b.m, b.size, b.arm, solution_status, if recovered { "yes" } else { "no" },
            max_degree, stats.degrees.len(), max_matrix, rows_reduced, zero_reductions,
            pairs_reduced, stats.matrix_work, rust_wall, msolve_time, peak));
    }
    fs::write("planted_results.tsv", out).unwrap();
    fs::write("planted_table.md", table).unwrap();
    fs::write("planted_run_summary.txt", format!("cells=24 solution_found={} recovered={} planted_certified=24 max_external_seconds={:.6} max_peak_rss_kb={}\n",
        solution_count, recovered_count, max_external, max_peak)).unwrap();
    println!("wrote planted_results.tsv, planted_table.md, and recovery summary; first-fall and field multiplications NA");
}

#[derive(Clone)]
struct Row {
    m: usize,
    size: usize,
    arm: String,
    status: String,
    recovered: bool,
    rows: f64,
    zeros: f64,
    pairs: f64,
    work: f64,
    rust_wall: f64,
    max_degree: u32,
    degrees: String,
    matrices: String,
}
fn read_rows() -> Vec<Row> {
    let text = fs::read_to_string("planted_results.tsv").unwrap();
    let mut lines = text.lines();
    let header: Vec<&str> = lines.next().unwrap().split('\t').collect();
    let col = |name: &str| header.iter().position(|h| *h == name).unwrap();
    let indices = (col("m"), col("B"), col("arm"), col("solution_status"), col("recovered"),
        col("rows_reduced"), col("zero_reductions"), col("pairs_reduced"),
        col("matrix_work_sum_rows_cols"), col("rust_wall_seconds"), col("max_step_degree"),
        col("step_degrees"), col("matrix_dimensions_deg_rows_cols"));
    lines.map(|line| {
        let c: Vec<&str> = line.split('\t').collect();
        Row { m: c[indices.0].parse().unwrap(), size: c[indices.1].parse().unwrap(),
            arm: c[indices.2].to_string(), status: c[indices.3].to_string(),
            recovered: c[indices.4] == "yes", rows: c[indices.5].parse().unwrap(),
            zeros: c[indices.6].parse().unwrap(), pairs: c[indices.7].parse().unwrap(),
            work: c[indices.8].parse().unwrap(), rust_wall: c[indices.9].parse().unwrap(),
            max_degree: c[indices.10].parse().unwrap(), degrees: c[indices.11].to_string(),
            matrices: c[indices.12].to_string() }
    }).collect()
}

pub fn analyze() {
    let rows = read_rows();
    let mut slopes = String::from("m\tarm\talpha_rows_reduced\talpha_matrix_work\talpha_rust_wall_with_process_overhead\tmitm_reference\trecovery_note\n");
    for &m in &[2usize, 3usize] {
        for arm in ARMS {
            let mut cells: Vec<&Row> = rows.iter().filter(|r| r.m == m && r.arm == arm).collect();
            cells.sort_by_key(|r| r.size);
            let work_rows: Vec<(f64, f64)> = cells.iter().map(|r| (r.size as f64, r.rows)).collect();
            let work_matrices: Vec<(f64, f64)> = cells.iter().map(|r| (r.size as f64, r.work)).collect();
            let wall: Vec<(f64, f64)> = cells.iter().map(|r| (r.size as f64, r.rust_wall)).collect();
            let all_recovered = cells.iter().all(|r| r.recovered);
            slopes.push_str(&format!("{}\t{}\t{:.6}\t{:.6}\t{:.6}\t{}\t{}\n", m, arm,
                log_slope(&work_rows), log_slope(&work_matrices), log_slope(&wall), m - 1,
                if all_recovered { "all_recovered" } else { "contains_unfinished_or_recovery_failure" }));
        }
    }
    fs::write("planted_slopes.tsv", slopes).unwrap();

    let mut ratios = String::from("m\tB\tmap_rows\tinterval_rows\trandom_rows\tcontrol_rows\tmap_over_interval\tmap_over_random\tmap_over_control\tmap_degree\tinterval_degree\trandom_degree\tcontrol_degree\tall_recovered\n");
    for &m in &[2usize, 3usize] {
        for &size in &LADDER_B {
            let get = |arm: &str| rows.iter().find(|r| r.m == m && r.size == size && r.arm == arm).unwrap();
            let (map, interval, random, control) = (get("map"), get("interval"), get("random"), get("control"));
            ratios.push_str(&format!("{}\t{}\t{}\t{}\t{}\t{}\t{:.6}\t{:.6}\t{:.6}\t{}\t{}\t{}\t{}\t{}\n",
                m, size, map.rows, interval.rows, random.rows, control.rows,
                map.rows / interval.rows, map.rows / random.rows, map.rows / control.rows,
                map.max_degree, interval.max_degree, random.max_degree, control.max_degree,
                map.recovered && interval.recovered && random.recovered && control.recovered));
        }
    }
    fs::write("planted_ratios.tsv", ratios).unwrap();

    let mut pairwise = String::from("m\tB\tarm1\tarm2\tmax_degree_equal\tfull_degree_sequence_equal\tfull_matrix_sequence_equal\trows1\trows2\trows_ratio_1_over_2\tzeros1\tzeros2\tpairs1\tpairs2\tmatrix_work1\tmatrix_work2\twall_ratio_1_over_2\trecovered1\trecovered2\tstatus1\tstatus2\n");
    for &m in &[2usize, 3usize] {
        for &size in &LADDER_B {
            for i in 0..ARMS.len() {
                for j in i + 1..ARMS.len() {
                    let a = rows.iter().find(|r| r.m == m && r.size == size && r.arm == ARMS[i]).unwrap();
                    let b = rows.iter().find(|r| r.m == m && r.size == size && r.arm == ARMS[j]).unwrap();
                    pairwise.push_str(&format!("{}\t{}\t{}\t{}\t{}\t{}\t{}\t{}\t{}\t{:.6}\t{}\t{}\t{}\t{}\t{}\t{}\t{:.6}\t{}\t{}\t{}\t{}\n",
                        m, size, a.arm, b.arm, a.max_degree == b.max_degree, a.degrees == b.degrees,
                        a.matrices == b.matrices, a.rows, b.rows, a.rows / b.rows,
                        a.zeros, b.zeros, a.pairs, b.pairs, a.work, b.work,
                        a.rust_wall / b.rust_wall, a.recovered, b.recovered, a.status, b.status));
                }
            }
        }
    }
    fs::write("planted_pairwise.tsv", pairwise).unwrap();
    println!("wrote planted_slopes.tsv, planted_ratios.tsv, and all-pairs planted_pairwise.tsv");
}
