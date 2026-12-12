// Deterministic std-only summarizer for the raw specialj JSONL records.
use std::fmt::Write as _;
use std::fs;

fn field<'a>(line: &'a str, key: &str) -> Option<&'a str> {
    let needle = format!("\"{}\":", key);
    let start = line.find(&needle)? + needle.len();
    let s = &line[start..];
    if s.starts_with('"') {
        let s = &s[1..];
        let end = s.find('"')?;
        Some(&s[..end])
    } else {
        let end = s.find([',', '}']).unwrap_or(s.len());
        Some(&s[..end])
    }
}
fn num(line: &str, key: &str) -> u128 { field(line, key).and_then(|s| s.parse().ok()).unwrap_or(0) }
fn text(line: &str, key: &str) -> String { field(line, key).unwrap_or("NA").to_string() }

fn main() {
    let root = "/home/adamburan/work/torsion_ic_20261210/specialj";
    let data = fs::read_to_string(format!("{}/results.jsonl", root)).unwrap();
    let mut rows: Vec<&str> = data.lines().filter(|l| !l.trim().is_empty()).collect();
    rows.sort_by_key(|l| text(l, "name"));
    let mut csv = String::from("name,size,p,m,base_degree,base_kind,arm,support,status,max_step_degree,max_matrix_rows,max_matrix_cols,max_matrix_cells,max_matrix_degree,work_rows_times_cols,rows_reduced,zero_reductions,pairs_reduced,harness_seconds,wall_time,max_rss_kb,basis_len,basis_terms\n");
    let mut md = String::from("| cell | base | arm | support | status | max F4 degree | largest matrix (degree) | work sum(r*c) | rows reduced | zero red. | seconds | max RSS KiB | basis |\n|---|---|---|---:|---|---:|---|---:|---:|---:|---:|---:|---:|\n");
    for &line in &rows {
        let matrices = line.split("\"matrices\":[").nth(1).and_then(|s| s.split(']').next()).unwrap_or("");
        let mut max_cells = 0u128;
        let mut max_rows = 0u128;
        let mut max_cols = 0u128;
        let mut max_degree = String::from("NA");
        for obj in matrices.split('{').skip(1) {
            let r = num(obj, "rows");
            let c = num(obj, "cols");
            if r * c >= max_cells {
                max_cells = r * c;
                max_rows = r;
                max_cols = c;
                max_degree = text(obj, "degree");
            }
        }
        let name = text(line, "name");
        let values = [
            text(line, "size"), text(line, "p"), text(line, "m"), text(line, "base_degree"),
            text(line, "base_kind"), text(line, "arm"), text(line, "support"), text(line, "status"),
            text(line, "max_step_degree"), max_rows.to_string(), max_cols.to_string(), max_cells.to_string(),
            max_degree.clone(), text(line, "work_rows_times_cols"), text(line, "rows_reduced"),
            text(line, "zero_reductions"), text(line, "pairs_reduced"), text(line, "harness_elapsed_seconds"),
            text(line, "wall_time"), text(line, "max_rss_kb"), text(line, "basis_len"), text(line, "basis_terms"),
        ];
        writeln!(csv, "{},{}", name, values.join(",")).unwrap();
        writeln!(md, "| {} | {} B={} | {} | {} | {} | {} | {} x {} (deg {}) | {} | {} | {} | {} | {} | {} x {} |",
            name, text(line, "base_kind"), text(line, "base_degree"), text(line, "arm"), text(line, "support"),
            text(line, "status"), text(line, "max_step_degree"), max_rows, max_cols, max_degree,
            text(line, "work_rows_times_cols"), text(line, "rows_reduced"), text(line, "zero_reductions"),
            text(line, "harness_elapsed_seconds"), text(line, "max_rss_kb"), text(line, "basis_len"), text(line, "basis_terms")).unwrap();
    }
    fs::write(format!("{}/summary.csv", root), csv).unwrap();
    fs::write(format!("{}/summary.md", root), md).unwrap();
    let mut groups: std::collections::BTreeMap<(String, String, String), Vec<&str>> = std::collections::BTreeMap::new();
    for &line in &rows {
        let kind = text(line, "base_kind");
        if kind == "interval" || kind == "repfold" || kind == "planted_repfold" {
            groups.entry((text(line, "size"), text(line, "m"), kind)).or_default().push(line);
        }
    }
    let mut checks = String::new();
    for ((size, m, kind), lines) in groups {
        let signature = |line: &str| {
            let matrices = line.split("\"matrices\":").nth(1).and_then(|s| s.split(",\"input\":").next()).unwrap_or("");
            format!("degree={} support={} work={} rows_reduced={} zero={} pairs={} matrices={}",
                text(line, "max_step_degree"), text(line, "support"), text(line, "work_rows_times_cols"),
                text(line, "rows_reduced"), text(line, "zero_reductions"), text(line, "pairs_reduced"), matrices)
        };
        let expected = signature(lines[0]);
        let equal = lines.iter().all(|&line| signature(line) == expected);
        writeln!(checks, "[matched-check] size={} m={} base={} cells={} complete_degree_support_work_reduction_and_matrix_sequences_equal={}",
            size, m, kind, lines.len(), equal).unwrap();
    }
    fs::write(format!("{}/matched_checks.txt", root), checks).unwrap();
    println!("summarized {} cells", rows.len());
}
