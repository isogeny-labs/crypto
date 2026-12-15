//! Reduce a run directory of the prime-field msolve cross-check
//! (`research/prime_field_msolve_crosscheck_20261214/`) to one JSON line per
//! msolve run.
//!
//! ```text
//! cargo run --release --example prime_msolve_crosscheck_reduce -- <run-dir> <out.jsonl> [figure.svg table.md]
//! ```
//!
//! For every log in `<run-dir>/msolve/` the line holds the input's SHA-256,
//! the exit status and wall time from `status.tsv`, and what the verbose log
//! reports: the largest degree step, the number of F4 rounds, the largest
//! matrix, the size of the Gröbner basis F4 computed (the first `size of
//! basis` in the log), whether msolve reports `No solution`, and the degree of
//! the ideal.
//!
//! The file msolve writes with `-o` is the lex basis after its change of
//! order, in one of two layouts, so it is never compared with a grevlex basis
//! by length. The reducer decodes either layout into points of the prime
//! field: for the polynomial layout by back-substitution, for the
//! coefficient-list layout (flag `1`, used from characteristic 2^15 on) by
//! taking each root `t` of the eliminating polynomial `w` and setting
//! `x_n = t`, `x_i = -v_i(t) / w'(t)`. That second reading is not trusted on
//! its own: every point is checked against the equations of the input file
//! itself, and the result of that check is part of the line
//! (`points_satisfy_equations`).
//!
//! For the systems of `fp/` and `fp_large/` the line also carries the
//! repository engine's own result (`f4_fp`: `inconsistent`, `basis_len`) from
//! the exporter's JSON lines, and whether msolve agrees with it: the unit
//! ideal against `inconsistent: true`, and otherwise an equal basis length.
//!
//! This is a reducer: it runs no solver. It reads logs, tries field elements
//! for one variable at a time over a prime field below 2^16, and evaluates
//! polynomials at the points it finds.

use serde_json::{json, Value};
use sha2::{Digest, Sha256};
use std::collections::BTreeMap;
use std::fs;
use std::path::{Path, PathBuf};

type Poly = Vec<(Vec<u32>, u64)>;

/// One term `c*v^e*...` of msolve's input and output grammar, read modulo
/// `p`; a leading `-` negates the term.
fn parse_term(term: &str, p: u64, vars: &[String]) -> Option<(Vec<u32>, u64)> {
    let (neg, body) = match term.strip_prefix('-') {
        Some(rest) => (true, rest),
        None => (false, term),
    };
    let mut exponents = vec![0u32; vars.len()];
    let mut coefficient = 1u64;
    for factor in body.split('*') {
        if let Some(i) = vars.iter().position(|v| v == factor) {
            exponents[i] += 1;
        } else if let Some((name, power)) = factor.split_once('^') {
            let i = vars.iter().position(|v| v == name)?;
            exponents[i] += power.parse::<u32>().ok()?;
        } else {
            coefficient = coefficient * factor.parse::<u64>().ok()? % p;
        }
    }
    if neg {
        coefficient = (p - coefficient) % p;
    }
    Some((exponents, coefficient))
}

fn parse_poly(text: &str, p: u64, vars: &[String]) -> Option<Poly> {
    text.split('+').map(|term| parse_term(term.trim(), p, vars)).collect()
}

/// A univariate polynomial given as `[degree, [c_0, ..., c_degree]]`.
fn parse_coefficient_list(list: &Value, variable: usize, n: usize, p: u64) -> Option<Poly> {
    let degree = list[0].as_u64()? as usize;
    let coefficients: Vec<u64> = list[1].as_array()?.iter().map(|c| c.as_u64().map(|c| c % p)).collect::<Option<Vec<_>>>()?;
    if coefficients.len() != degree + 1 {
        return None;
    }
    Some(
        coefficients
            .into_iter()
            .enumerate()
            .filter(|(_, c)| *c != 0)
            .map(|(e, c)| {
                let mut exponents = vec![0u32; n];
                exponents[variable] = e as u32;
                (exponents, c)
            })
            .collect(),
    )
}

/// An msolve input file: a variable line, the characteristic, then the
/// equations separated by `,\n`.
fn parse_input(text: &str) -> Option<(u64, Vec<String>, Vec<Poly>)> {
    let mut lines = text.lines();
    let vars: Vec<String> = lines.next()?.split(',').map(|v| v.trim().to_owned()).collect();
    let p = lines.next()?.trim().parse::<u64>().ok()?;
    let body = lines.collect::<Vec<_>>().join("\n");
    let equations = body
        .trim()
        .trim_end_matches(',')
        .split(",\n")
        .map(|e| parse_poly(e.trim(), p, &vars))
        .collect::<Option<Vec<_>>>()?;
    Some((p, vars, equations))
}

fn evaluate(poly: &Poly, point: &[u64], p: u64) -> u64 {
    let mut total = 0u128;
    for (exponents, coefficient) in poly {
        // reduce during exponentiation: x^81 is far beyond 128 bits
        let mut monomial = 1u128;
        for (e, x) in exponents.iter().zip(point) {
            monomial = monomial * u128::from(mod_pow(*x, u64::from(*e), p)) % u128::from(p);
        }
        total += u128::from(*coefficient) * monomial;
    }
    (total % u128::from(p)) as u64
}

fn degree_in(poly: &Poly, variable: usize) -> u32 {
    poly.iter().map(|(e, _)| e[variable]).max().unwrap_or(0)
}

/// `base^exponent` mod `p`, for the inverse of a unit in `F_p` (p prime).
fn mod_pow(base: u64, mut exponent: u64, p: u64) -> u64 {
    let mut result = 1u128;
    let mut b = u128::from(base);
    while exponent > 0 {
        if exponent & 1 == 1 {
            result = result * b % u128::from(p);
        }
        b = b * b % u128::from(p);
        exponent >>= 1;
    }
    result as u64
}

/// Roots of `poly` in its variable `f`, with every other variable fixed to
/// the values in `point`, by trying each field element.
fn roots_with_fixed(poly: &Poly, f: usize, point: &[u64], p: u64) -> Vec<u64> {
    let mut trial = point.to_vec();
    (0..p)
        .filter(|x| {
            trial[f] = *x;
            evaluate(poly, &trial, p) == 0
        })
        .collect()
}

/// All points of `F_p^n` that vanish on every polynomial of `basis`, or
/// `None` when some polynomial depends on a variable that no earlier
/// polynomial introduced together with another new one (so the
/// back-substitution does not apply).
fn points_of_basis(basis: &[Poly], n: usize, p: u64) -> Option<Vec<Vec<u64>>> {
    let mut points = vec![vec![0u64; n]];
    let mut introduced = vec![false; n];
    for poly in basis {
        let new: Vec<usize> = (0..n).filter(|i| !introduced[*i] && degree_in(poly, *i) > 0).collect();
        let mut next = Vec::new();
        for point in points {
            let mut trial = point.clone();
            match new.as_slice() {
                [] => {
                    if evaluate(poly, &point, p) == 0 {
                        next.push(point);
                    }
                }
                [f] => {
                    // linear in its new variable: x = -g(point) / b, without
                    // trying field elements; otherwise try every element
                    let linear = (degree_in(poly, *f) == 1)
                        .then(|| poly.iter().find(|(e, _)| e[*f] == 1 && e.iter().sum::<u32>() == 1))
                        .flatten()
                        .map(|(_, c)| *c);
                    if let Some(b) = linear.filter(|b| *b != 0) {
                        trial[*f] = 0;
                        let g = evaluate(poly, &trial, p);
                        trial[*f] = (p - g) * mod_pow(b, p - 2, p) % p;
                        if evaluate(poly, &trial, p) == 0 {
                            next.push(trial);
                        }
                    } else {
                        for root in roots_with_fixed(poly, *f, &point, p) {
                            let mut extended = point.clone();
                            extended[*f] = root;
                            next.push(extended);
                        }
                    }
                }
                _ => return None,
            }
        }
        for f in new {
            introduced[f] = true;
        }
        points = next;
    }
    Some(points)
}

/// What msolve wrote with `-o` for a system that is not the unit ideal.
enum Answer {
    /// `[0, [.., [elimination polynomial, x_1 = .., ..]]]`: polynomials in
    /// msolve's grammar, the elimination polynomial first.
    LexBasis { p: u64, polys: Vec<Poly> },
    /// `[1, [[d, elim], [d, e], [[[d, l_1]], ..]]]`: coefficient lists; the
    /// denominators `e` and each numerator `l_i` belong to one variable.
    CoefficientLists { p: u64, elim: Poly, denominator: Poly, numerators: Vec<(usize, Vec<Poly>)> },
}

/// `Ok(None)` for the unit ideal (`[-1]:`), `Ok(Some(..))` for a basis in
/// either layout, `Err(())` for anything else.
fn parse_output(text: &str) -> Result<Option<Answer>, ()> {
    let trimmed = text.trim();
    if trimmed == "[-1]:" {
        return Ok(None);
    }
    let body = trimmed.strip_prefix("[0, [").ok_or(())?.strip_suffix("]:").ok_or(())?;
    let p = body.split(',').next().ok_or(())?.trim().parse::<u64>().map_err(|_| ())?;
    let names_start = body.find('[').ok_or(())?;
    let names_end = names_start + body[names_start..].find(']').ok_or(())?;
    // names are written with single quotes: `['u1', 'u2']`
    let names: Vec<String> = body[names_start + 1..names_end]
        .split(',')
        .map(|n| n.trim().trim_matches('\'').to_owned())
        .collect();
    let mut tail = body[names_end + 1..].trim_start_matches([',', '\n', ' ']);
    let n = names.len();
    if !tail.contains("],\n[1,") {
        // polynomial layout: `[0,1],\n[p1,\np2]]` (the last two brackets
        // close the list and the `[0, [...]]` pair)
        let (_, polys) = tail.split_once("],\n").ok_or(())?;
        let polys = polys.strip_prefix('[').and_then(|t| t.strip_suffix("]]")).ok_or(())?;
        let polys = polys.split(",\n").map(|t| parse_poly(t, p, &names)).collect::<Option<Vec<_>>>().ok_or(())?;
        return Ok(Some(Answer::LexBasis { p, polys }));
    }
    // coefficient-list layout: everything after the names is numeric JSON.
    // The closing brackets of the enclosing lists are part of the text; the
    // number that has to go is not fixed, so they are removed until the
    // remainder parses.
    let mut lists: Option<Vec<Value>> = None;
    for _ in 0..5 {
        if let Ok(parsed) = serde_json::from_str::<Vec<Value>>(&format!("[{tail}]")) {
            lists = Some(parsed);
            break;
        }
        tail = tail.trim_end().strip_suffix(']').ok_or(())?;
    }
    let lists = lists.ok_or(())?;
    let param = lists.get(1).ok_or(())?;
    if param[0].as_u64() != Some(1) {
        return Err(());
    }
    let parts = param[1].as_array().ok_or(())?;
    let elim = parse_coefficient_list(parts.first().ok_or(())?, n - 1, n, p).ok_or(())?;
    let denominator = parse_coefficient_list(parts.get(1).ok_or(())?, n - 1, n, p).ok_or(())?;
    // each numerator is a list of coefficient lists: a product of factors
    let numerators = parts.get(2).ok_or(())?.as_array().ok_or(())?.iter()
        .enumerate()
        .map(|(i, factors)| {
            factors.as_array()?.iter().map(|l| parse_coefficient_list(l, n - 1, n, p)).collect::<Option<Vec<_>>>().map(|f| (i, f))
        })
        .collect::<Option<Vec<_>>>().ok_or(())?;
    Ok(Some(Answer::CoefficientLists { p, elim, denominator, numerators }))
}

/// The prime-field points of an answer, by solving the lex basis or by
/// reading the coefficient lists; see the module documentation.
fn points_of(answer: &Answer, n: usize) -> Option<Vec<Vec<u64>>> {
    match answer {
        Answer::LexBasis { p, polys } => points_of_basis(polys, n, *p),
        Answer::CoefficientLists { p, elim, denominator, numerators } => {
            let mut points = Vec::new();
            for root in roots_with_fixed(elim, n - 1, &vec![0; n], *p) {
                let mut point = vec![0u64; n];
                point[n - 1] = root;
                let den = evaluate(denominator, &point, *p);
                if den == 0 {
                    continue;
                }
                for (i, factors) in numerators {
                    // x_i = -v_i(root) / w'(root); the sign and the last
                    // coordinate are fixed by the check against the input
                    // equations, not taken from the documentation
                    let product = factors.iter().fold(1u64, |acc, f| acc * evaluate(f, &point, *p) % *p);
                    point[*i] = (*p - product) * mod_pow(den, *p - 2, *p) % *p;
                }
                points.push(point);
            }
            Some(points)
        }
    }
}

struct LogFacts {
    max_degree: u32,
    rounds: usize,
    basis_sizes: Vec<u64>,
    degree_of_ideal: Option<u64>,
    no_solution: bool,
    max_matrix: Option<String>,
}

fn read_log(text: &str) -> LogFacts {
    let mut max_degree = 0;
    let mut rounds = 0;
    let mut basis_sizes = Vec::new();
    let mut max_matrix = None;
    for line in text.lines() {
        let tokens: Vec<&str> = line.split_whitespace().collect();
        // a degree-step line: `deg  sel  pairs  rows x cols  density ...`
        if tokens.len() >= 6 && tokens[4] == "x" && tokens[0].parse::<u32>().is_ok() {
            max_degree = max_degree.max(tokens[0].parse::<u32>().unwrap());
            rounds += 1;
        }
        if let Some(size) = line.split_once("size of basis").and_then(|(_, rest)| rest.trim().split_whitespace().next()).and_then(|s| s.parse::<u64>().ok()) {
            basis_sizes.push(size);
        }
        if line.trim_start().starts_with("max. matrix data") {
            max_matrix = Some(tokens[3..6].join(" "));
        }
    }
    let degree_of_ideal = text.lines().find_map(|l| {
        l.split_once("degree of ideal").and_then(|(_, rest)| rest.trim().split_whitespace().next()).and_then(|s| s.parse::<u64>().ok())
    });
    LogFacts { max_degree, rounds, basis_sizes, degree_of_ideal, no_solution: text.contains("No solution"), max_matrix }
}

fn sha256(bytes: &[u8]) -> String {
    format!("{:x}", Sha256::digest(bytes))
}

fn json_lines(path: &Path) -> Vec<Value> {
    fs::read_to_string(path)
        .map(|t| t.lines().filter_map(|l| serde_json::from_str(l).ok()).collect())
        .unwrap_or_default()
}

/// A figure of the largest degree step per system, one bar per valid run,
/// written from the same records as the JSON lines.
fn write_svg(records: &[Value], path: &Path) {
    // grouped A, B, C, D; alphabetical order would interleave the two dense
    // groups, whose case names share their prefixes
    let mut rows: Vec<&Value> = records.iter().filter(|r| !r["void"].as_bool().unwrap_or(false)).collect();
    rows.sort_by(|a, b| (a["group"].as_str().unwrap_or(""), a["name"].as_str().unwrap_or("")).cmp(&(b["group"].as_str().unwrap_or(""), b["name"].as_str().unwrap_or(""))));
    let top = rows.iter().filter_map(|r| r["max_step_degree"].as_u64()).max().unwrap_or(1).max(4);
    let (left, width, row_height) = (330usize, 480usize, 24usize);
    let height = 64 + row_height * rows.len() + 4 * 22 + 20;
    let total_width = left + width + 90;
    let mut svg = format!(
        "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"{total_width}\" height=\"{height}\" viewBox=\"0 0 {total_width} {height}\" font-family=\"sans-serif\" font-size=\"13\">\n<rect width=\"100%\" height=\"100%\" fill=\"white\"/>\n"
    );
    svg += &format!("<text x=\"12\" y=\"24\" font-size=\"16\">msolve on the exported prime-field systems: largest degree step (one thread)</text>\n");
    svg += &format!("<text x=\"12\" y=\"44\" font-size=\"12\" fill=\"#444\">grey: no solution (unit ideal); blue: solutions; bar label: degree / F4 rounds / basis size. Author's own run, unverified.</text>\n");
    let mut last_group = String::new();
    let mut y = 64usize;
    for record in &rows {
        let group = record["group"].as_str().unwrap_or("");
        if group != last_group {
            last_group = group.to_owned();
            let title = match group {
                "A" => "A  coordinate systems (F_1019)",
                "B" => "B  dense random systems, standard cases",
                "C" => "C  dense random systems, large cases",
                "D" => "D  one m = 3 Semaev system (F_5701)",
                _ => group,
            };
            svg += &format!("<text x=\"12\" y=\"{y}\" font-size=\"12\" fill=\"#222\">{title}</text>\n");
            y += 22;
        }
        let name = record["name"].as_str().unwrap_or("");
        svg += &format!("<text x=\"{}\" y=\"{}\" text-anchor=\"end\">{name}</text>\n", left - 8, y + 4);
        let degree = record["max_step_degree"].as_u64().unwrap_or(0);
        let length = width as f64 * degree as f64 / top as f64;
        let fill = if record["unit_ideal"].as_bool().unwrap_or(false) { "#9a9a9a" } else { "#2f6fb5" };
        svg += &format!("<rect x=\"{left}\" y=\"{y}\" width=\"{length:.1}\" height=\"14\" fill=\"{fill}\"/>\n");
        svg += &format!(
            "<text x=\"{}\" y=\"{}\">{} / {} / {}</text>\n",
            left as f64 + length + 6.0,
            y + 12,
            degree,
            record["f4_rounds"],
            record["f4_basis_size"].as_u64().unwrap_or(0)
        );
        y += row_height;
    }
    svg += "</svg>\n";
    fs::write(path, svg).expect("write figure");
}

/// The table of the report, one row per valid run, written from the same
/// records as the JSON lines and the figure. Group A has no repository
/// engine record; its row names the fixture's designed outcome instead and
/// says so.
fn write_markdown(records: &[Value], path: &Path) {
    let mut rows: Vec<&Value> = records.iter().filter(|r| !r["void"].as_bool().unwrap_or(false)).collect();
    rows.sort_by(|a, b| (a["group"].as_str().unwrap_or(""), a["name"].as_str().unwrap_or("")).cmp(&(b["group"].as_str().unwrap_or(""), b["name"].as_str().unwrap_or(""))));
    let mut text = String::from(
        "| System | Field; variables x equations | Finished | Largest degree step (F4 rounds) | Basis F4 computed | msolve's answer | Agreement with the repository's record |\n\
         |:--|:--|:--|:--|:--|:--|:--|\n",
    );
    for r in &rows {
        let unit = r["unit_ideal"].as_bool().unwrap_or(false);
        let answer = if unit {
            "no solution (unit ideal, `[-1]`)".to_owned()
        } else {
            let points = r["points_in_prime_field"].as_u64();
            let degree = r["degree_of_ideal"].as_u64().unwrap_or(0);
            match points {
                Some(0) => format!("0 solutions in the prime field (degree of ideal {degree} over the algebraic closure)"),
                Some(n) if r["points_satisfy_equations"] == Value::Bool(true) => format!("{n} solutions in the prime field (degree of ideal {degree}); every one satisfies the input equations"),
                Some(n) => format!("{n} points read from msolve's output; they do **not** satisfy the input equations"),
                None => "a non-trivial basis; the solutions were not read".to_owned(),
            }
        };
        let agreement = match r["agreement"].as_str().unwrap_or("") {
            "agrees" => {
                let ours = &r["ours_f4_fp"];
                if ours["inconsistent"] == Value::Bool(true) {
                    "agrees: `f4_fp` records `inconsistent: true`".to_owned()
                } else {
                    format!("agrees: `f4_fp` records a basis of the same length ({})", ours["basis_len"])
                }
            }
            "differs" => "**differs** from the `f4_fp` record".to_owned(),
            _ if r["group"] == "A" => format!(
                "no repository engine record. Designed outcome of the fixture: `{}` (a property of the input, not an engine result)",
                r["fixture_expected_outcome"].as_str().unwrap_or("")
            ),
            other => other.to_owned(),
        };
        let step = match r["max_step_degree"].as_u64() {
            Some(degree) => format!("{degree} ({})", r["f4_rounds"]),
            None => String::new(),
        };
        let basis = r["f4_basis_size"].as_u64().map(|b| b.to_string()).unwrap_or_default();
        text += &format!(
            "| `{}` | F_{}; {} x {} | {} | {} | {} | {} | {} |\n",
            r["name"].as_str().unwrap_or(""),
            r["modulus"].as_u64().unwrap_or(0),
            r["variables"].as_u64().unwrap_or(0),
            r["equations"].as_u64().unwrap_or(0),
            if r["finished"] == Value::Bool(true) { "yes" } else { "**no**" },
            step,
            basis,
            answer,
            agreement,
        );
    }
    fs::write(path, text).expect("write table");
}

fn main() {
    let args: Vec<String> = std::env::args().collect();
    if !(args.len() == 3 || args.len() == 5) {
        eprintln!("usage: prime_msolve_crosscheck_reduce <run-dir> <out.jsonl> [figure.svg table.md]");
        std::process::exit(2);
    }
    let run = Path::new(&args[1]);

    // the repository engine's own result, per dense case
    let mut ours: BTreeMap<String, Value> = BTreeMap::new();
    for file in ["fp_export.jsonl", "fp_large_export.jsonl"] {
        for line in json_lines(&run.join(file)) {
            ours.insert(line["case"].as_str().unwrap_or("").to_owned(), line);
        }
    }
    let manifest: Value = fs::read_to_string(run.join("coordinate/manifest.json"))
        .ok()
        .and_then(|t| serde_json::from_str(&t).ok())
        .unwrap_or(Value::Null);

    // input path and group, per system name
    let mut inputs: BTreeMap<String, (&str, PathBuf)> = BTreeMap::new();
    for (group, dir) in [("A", "coordinate"), ("B", "fp"), ("C", "fp_large"), ("D", "inputs")] {
        if let Ok(entries) = fs::read_dir(run.join(dir)) {
            for entry in entries.flatten() {
                let path = entry.path();
                if path.extension().is_some_and(|e| e == "ms") {
                    inputs.insert(path.file_stem().unwrap().to_string_lossy().into_owned(), (group, path));
                }
            }
        }
    }

    // status.tsv rows, per system name, in the order they were appended
    let mut status: BTreeMap<String, Vec<(String, String)>> = BTreeMap::new();
    if let Ok(text) = fs::read_to_string(run.join("msolve/status.tsv")) {
        for line in text.lines() {
            let parts: Vec<&str> = line.split('\t').collect();
            if parts.len() == 3 {
                status.entry(parts[0].to_owned()).or_default().push((parts[1].to_owned(), parts[2].to_owned()));
            }
        }
    }

    let mut logs: Vec<PathBuf> = fs::read_dir(run.join("msolve"))
        .map(|r| r.flatten().map(|e| e.path()).filter(|p| p.extension().is_some_and(|e| e == "log")).collect())
        .unwrap_or_default();
    logs.sort();

    let mut records = Vec::new();
    for (position, log) in logs.iter().enumerate() {
        let stem = log.file_stem().unwrap().to_string_lossy().into_owned();
        let (name, suffix) = stem.split_once(".msolve_").map(|(n, s)| (n.to_owned(), format!("msolve_{s}"))).unwrap_or_else(|| (stem.clone(), String::new()));
        let text = fs::read_to_string(log).unwrap_or_default();
        let void = text.contains("Input file not found");
        let facts = read_log(&text);
        let output = fs::read_to_string(log.with_extension("out")).ok();
        let answer = output.as_deref().and_then(|t| parse_output(t).ok().flatten());
        let unit = output.as_deref().is_some_and(|t| t.trim() == "[-1]:") || facts.no_solution;

        // the n-th log of a system (by name) is its n-th status row
        let index = logs[..position].iter().filter(|l| l.file_stem().unwrap().to_string_lossy().starts_with(&format!("{name}.msolve_"))).count();
        let row = status.get(&name).and_then(|rows| rows.get(index));

        let (group, input_sha, input) = match inputs.get(&name) {
            Some((group, path)) => {
                let bytes = fs::read(path).unwrap_or_default();
                (*group, sha256(&bytes), String::from_utf8(bytes).ok().and_then(|t| parse_input(&t)))
            }
            None => ("?", String::new(), None),
        };
        let mut record = json!({
            "group": group,
            "name": name,
            "run": suffix,
            "input_sha256": input_sha,
            "modulus": input.as_ref().map(|(p, _, _)| *p),
            "variables": input.as_ref().map(|(_, v, _)| v.len()),
            "equations": input.as_ref().map(|(_, _, e)| e.len()),
            "exit_status": row.map(|r| r.0.clone()),
            "finished": row.is_some_and(|r| r.0 == "0"),
            "wall_s": row.map(|r| r.1.clone()),
            "void": void,
            "max_step_degree": if facts.rounds == 0 { Value::Null } else { json!(facts.max_degree) },
            "f4_rounds": facts.rounds,
            "f4_basis_size": facts.basis_sizes.first().copied(),
            "degree_of_ideal": facts.degree_of_ideal,
            "no_solution": facts.no_solution,
            "max_matrix": facts.max_matrix,
            "unit_ideal": unit,
            "output_layout": match &answer { Some(Answer::LexBasis { .. }) => json!("polynomials"), Some(Answer::CoefficientLists { .. }) => json!("coefficient lists"), None => Value::Null },
        });

        if let (Some(answer), Some((p, _, equations))) = (&answer, &input) {            let n = equations.iter().flat_map(|e| e.iter().map(|(exponents, _)| exponents.len())).max().unwrap_or(0);
            if let Some(points) = points_of(answer, n) {
                record["points_in_prime_field"] = json!(points.len());
                record["points_equal_degree_of_ideal"] = json!(Some(points.len() as u64) == facts.degree_of_ideal);
                // null when there is no point to check
                record["points_satisfy_equations"] = if points.is_empty() { Value::Null } else { json!(points.iter().all(|pt| equations.iter().all(|e| evaluate(e, pt, *p) == 0))) };
                record["points"] = json!(points);
            }
        }

        match (group, ours.get(&name)) {
            (_, Some(ours)) => {
                let inconsistent = ours["inconsistent"].as_bool().unwrap_or(false);
                let basis_len = ours["basis_len"].as_u64().unwrap_or(0);
                let agrees = if inconsistent { unit } else { !unit && facts.basis_sizes.first() == Some(&basis_len) };
                record["ours_f4_fp"] = json!({"inconsistent": inconsistent, "basis_len": basis_len, "basis_fp": ours["basis_fp"]});
                record["agreement"] = json!(if agrees { "agrees" } else { "differs" });
            }
            ("A", None) => {
                let expected = manifest["systems"].as_array().and_then(|s| s.iter().find(|s| s["name"] == name)).map(|s| s["expected_outcome"].as_str().unwrap_or("").to_owned());
                record["fixture_expected_outcome"] = json!(expected);
                record["agreement"] = json!("no repository engine record");
            }
            _ => {}
        }
        records.push(record);
    }
    fs::write(&args[2], records.iter().map(|r| format!("{r}\n")).collect::<String>()).expect("write output");
    if let Some(figure) = args.get(3) {
        write_svg(&records, Path::new(figure));
    }
    if let Some(table) = args.get(4) {
        write_markdown(&records, Path::new(table));
    }
    eprintln!("{} runs reduced", records.len());
}

#[cfg(test)]
mod tests {
    use super::*;

    const LOG: &str = "deg     sel   pairs        mat\n 28       3       3     124 x 1325        3.82%\n 27       6       8     127 x 1498        5.39%\nsize of basis                     2\n#terms in basis                   6\nmax. matrix data                  679 x 3055 (16.306%)\ndegree of ideal                   2\nsize of basis                     2\n";

    #[test]
    fn log_facts_read_the_first_basis_size_as_the_f4_basis() {
        let facts = read_log(LOG);
        assert_eq!((facts.max_degree, facts.rounds), (28, 2));
        assert_eq!(facts.basis_sizes, vec![2, 2]);
        assert_eq!(facts.degree_of_ideal, Some(2));
        assert_eq!(facts.max_matrix.as_deref(), Some("679 x 3055"));
        assert!(!facts.no_solution);
    }

    #[test]
    fn unit_ideal_output_is_recognised_and_garbage_is_rejected() {
        assert!(matches!(parse_output("[-1]:\n"), Ok(None)));
        assert!(parse_output("garbage").is_err());
    }

    const MONTGOMERY: &str = "[0, [1019, \n2, \n2, \n['u1', 'u2'],\n[0,1],\n[1*u2^2+825*u2^1+907,\n1*u1^1+1*u2^1+825]]]:\n";

    #[test]
    fn polynomial_layout_gives_the_field_points_that_solve_the_system() {
        let Answer::LexBasis { p, polys } = parse_output(MONTGOMERY).unwrap().unwrap() else { panic!() };
        let points = points_of_basis(&polys, 2, p).unwrap();
        assert_eq!(points.len(), 2);
        // the third equation of montgomery-u-semaev.ms
        let f3: Poly = serde_json::from_value(json!([[[2,2],1],[[2,1],167],[[1,2],167],[[2,0],94],[[1,1],461],[[0,2],94],[[1,0],167],[[0,1],167],[[0,0],1]])).unwrap();
        for point in &points {
            assert_eq!(evaluate(&polys[0], point, p), 0);
            assert_eq!(evaluate(&polys[1], point, p), 0);
            assert_eq!(evaluate(&f3, point, p), 0);
        }
    }

    #[test]
    fn input_files_are_parsed_into_equations() {
        let (p, vars, equations) = parse_input("u1,u2\n1019\nu1^2+825*u1+907,\nu2^2+825*u2+907,\nu1^2*u2^2+1\n").unwrap();
        assert_eq!((p, vars.len(), equations.len()), (1019, 2, 3));
        assert_eq!(evaluate(&equations[2], &[1, 1], p), 2);
    }

    #[test]
    fn coefficient_lists_give_x_n_equal_the_root_and_the_other_variables_by_the_negated_numerator() {
        // over F_7: x2 = t with t^2 - 1 = 0, x1 = -(2 t + 1)
        let output = "[0, [7, \n2, \n2, \n['x1', 'x2'],\n[0, 1],\n[1,\n[[2,\n[6, 0, 1]],\n[0,\n[1]],\n[\n[[1,\n[1, 2]]]\n]]]]]:\n";
        let Answer::CoefficientLists { .. } = parse_output(output).unwrap().unwrap() else { panic!() };
        let mut points = points_of(&parse_output(output).unwrap().unwrap(), 2).unwrap();
        points.sort();
        assert_eq!(points, vec![vec![1, 6], vec![4, 1]]);
    }

    #[test]
    fn a_basis_introducing_two_variables_at_once_is_not_solved() {
        let vars = ["x".to_owned(), "y".to_owned()];
        // x and y are both new in the first polynomial
        let xy = parse_poly("1*x^1+1*y^1", 7, &vars).unwrap();
        assert_eq!(points_of_basis(&[xy.clone()], 2, 7), None);
        // x is new while y is not introduced yet: rejected, since fixing x
        // first could miss solutions
        let y3 = parse_poly("1*y^1+3", 7, &vars).unwrap();
        assert_eq!(points_of_basis(&[xy.clone(), y3.clone()], 2, 7), None);
        // y is introduced first (y + 3), then x (x + y)
        assert_eq!(points_of_basis(&[y3, xy], 2, 7), Some(vec![vec![3, 4]]));
    }

    #[test]
    fn evaluate_reduces_during_exponentiation() {
        // x^81 = x^21 on all of F_31 (x^30 = 1 for x != 0); 13^81 does not fit
        // in 128 bits, so an unreduced power would give a wrong answer
        let vars = ["x".to_owned()];
        let poly = parse_poly("1*x^81+-1*x^21", 31, &vars).unwrap();
        for x in 0..31 {
            assert_eq!(evaluate(&poly, &[x], 31), 0, "x = {x}");
        }
        assert_eq!(mod_pow(13, 81, 31), mod_pow(13, 21, 31));
    }

    #[test]
    fn negative_terms_and_powers_are_parsed_modulo_p() {
        let vars = ["x".to_owned(), "y".to_owned()];
        let poly = parse_poly("-1*x^2+3*y^1+7", 5, &vars).unwrap();
        assert_eq!(poly, vec![(vec![2, 0], 4), (vec![0, 1], 3), (vec![0, 0], 2)]);
        assert_eq!(evaluate(&poly, &[1, 1], 5), (4 + 3 + 2) % 5);
    }

    #[test]
    fn mod_pow_gives_powers_and_inverses_in_the_prime_field() {
        assert_eq!(mod_pow(3, 5, 7), 5); // 3^5 = 243 = 5 mod 7
        assert_eq!(3 * mod_pow(3, 5, 7) % 7, 1); // 3^(p-2) is the inverse of 3
    }
}
