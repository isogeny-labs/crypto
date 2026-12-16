//! The repository's Gröbner engine on an exported msolve-input system.
//!
//! For the comparison `research/prime_field_engine_nine_systems_20261214/`:
//! PR #8314 ran msolve on the prime-field systems `examples/gb_cas_export.rs`
//! exports, and the repository had no engine result for nine `F_1019`
//! coordinate systems. This example produces that result. It is the path the
//! SAT cross-check of PR #8312 (`examples/prime_field_sat_cnf.rs`) used as its
//! reference, `crypto_lib::cryptanalysis::f4_fp::solve`, fed from the exported
//! `.ms` file instead of an in-memory system.
//!
//! The repository had no function that reads the msolve input format into
//! the engine, so this file carries the smallest reader for the grammar the
//! exporter writes ([`parse_msolve_input`]).
//!
//! ```text
//! prime_engine_nine_systems run <input.ms> <budget_s> [msolve_answers.json]
//! ```
//!
//! prints one JSON line: the input's SHA-256, the engine's verdict and
//! solutions, every solution checked against the parsed equations by an
//! evaluator that does not call the engine (`eval_independent`), the cost in
//! the engine's counted unit (`field_ops`), and, when the answer file of PR
//! #8314 is given, the comparison with msolve's recorded answer.
//!
//! `cargo test --release --example prime_engine_nine_systems` runs the
//! reader's checks.

use crypto_lib::cryptanalysis::{f4_fp, f4_fp::Ordering};
use sha2::{Digest, Sha256};
use std::collections::BTreeMap;
use std::time::Duration;

type Poly = Vec<(Vec<u32>, u64)>;

/// Degree bound of the F4 calls, fixed by the protocol before the run.
const MAX_DEGREE: u32 = 60;

// ── Reader ────────────────────────────────────────────────────────────────

/// Read one system in the msolve input format the exporter writes: a
/// variable list, the modulus, then the polynomials, separated by `,`.
/// Coefficients are reduced modulo the modulus; terms of one polynomial are
/// merged and sorted so the same text always gives the same polynomial.
pub fn parse_msolve_input(text: &str) -> Result<(u64, Vec<String>, Vec<Poly>), String> {
    let mut lines = text.lines().map(str::trim);
    let vars: Vec<String> = lines
        .next()
        .ok_or("empty input")?
        .trim_end_matches(',')
        .split(',')
        .map(|v| v.trim().to_owned())
        .collect();
    if vars.is_empty() || vars.iter().any(|v| v.is_empty()) {
        return Err("empty variable name".into());
    }
    let p: u64 = lines
        .next()
        .ok_or("no modulus line")?
        .parse()
        .map_err(|_| "modulus is not an integer")?;
    if p < 3 {
        return Err("modulus below 3".into());
    }
    let body = lines.collect::<Vec<_>>().join("\n");
    let body = body.trim().trim_end_matches(',');
    let polys = body
        .split(',')
        .map(|e| parse_msolve_poly(e.trim(), p, &vars))
        .collect::<Result<Vec<_>, _>>()?;
    if polys.is_empty() {
        return Err("no polynomial".into());
    }
    Ok((p, vars, polys))
}

/// One term of `c*x^e*y*z`, with an optional leading `-` or `+`.
fn parse_msolve_term(term: &str, p: u64, vars: &[String]) -> Result<(Vec<u32>, u64), String> {
    let term = term.trim();
    let (negative, body) = match term.strip_prefix('-') {
        Some(rest) => (true, rest),
        None => (false, term.strip_prefix('+').unwrap_or(term)),
    };
    let mut exponents = vec![0u32; vars.len()];
    let mut coefficient = 1u64;
    for factor in body.split('*') {
        let factor = factor.trim();
        if factor.is_empty() {
            return Err(format!("empty factor in term `{term}`"));
        }
        if let Some((name, power)) = factor.split_once('^') {
            let i = index_of(vars, name)?
                .ok_or_else(|| format!("constant with exponent in term `{term}`"))?;
            let power: u32 = power
                .trim()
                .parse()
                .map_err(|_| format!("bad exponent in term `{term}`"))?;
            exponents[i] = exponents[i]
                .checked_add(power)
                .ok_or_else(|| format!("exponent overflow in term `{term}`"))?;
        } else if let Some(i) = index_of(vars, factor)? {
            exponents[i] += 1;
        } else if factor.chars().all(|c| c.is_ascii_digit()) {
            coefficient = (coefficient as u128 * factor.parse::<u128>().unwrap() % p as u128) as u64;
        } else {
            return Err(format!("unknown symbol `{factor}` in term `{term}`"));
        }
    }
    if negative {
        coefficient = (p - coefficient) % p;
    }
    Ok((exponents, coefficient))
}

fn index_of(vars: &[String], name: &str) -> Result<Option<usize>, String> {
    match vars.iter().position(|v| v == name) {
        Some(i) => Ok(Some(i)),
        None if name.chars().all(|c| c.is_ascii_digit()) => Ok(None),
        None => Err(format!("unknown variable `{name}`")),
    }
}

/// One polynomial: terms joined by `+` or `-` (the first term may start
/// with `-`).
fn parse_msolve_poly(text: &str, p: u64, vars: &[String]) -> Result<Poly, String> {
    if text.is_empty() {
        return Err("empty polynomial".into());
    }
    let mut terms = BTreeMap::new();
    let mut rest = text;
    loop {
        // A sign at the start belongs to the term that follows it; the next
        // separator is looked for after it.
        let start = usize::from(rest.starts_with(['+', '-']));
        let (term, tail) = match rest[start..].find(['+', '-']) {
            Some(i) => (&rest[..start + i], Some(&rest[start + i..])),
            None => (rest, None),
        };
        let (exponents, coefficient) = parse_msolve_term(term, p, vars)?;
        if coefficient != 0 {
            let entry = terms.entry(exponents).or_insert(0u64);
            *entry = (*entry + coefficient) % p;
        }
        match tail {
            // The sign stays on the next term for `parse_msolve_term`.
            Some(t) => rest = t,
            None => break,
        }
    }
    let poly: Poly = terms.into_iter().filter(|(_, c)| *c != 0).collect();
    if poly.is_empty() {
        // `0` as an equation: the zero polynomial, which the engine accepts.
        return Ok(vec![(vec![0; vars.len()], 0)]);
    }
    Ok(poly)
}

// ── Independent evaluation ────────────────────────────────────────────────

/// Evaluate one parsed polynomial at `x`, with this file's own arithmetic
/// (not the engine's `eval`). `p` is a prime below 2^32.
fn eval_independent(poly: &Poly, x: &[u64], p: u64) -> u64 {
    let mut total = 0u128;
    for (exponents, coefficient) in poly {
        let mut monomial = 1u128;
        for (e, v) in exponents.iter().zip(x) {
            monomial = monomial * pow_mod(*v, u64::from(*e), p) % u128::from(p);
        }
        total += u128::from(*coefficient) * monomial;
    }
    (total % u128::from(p)) as u64
}

fn pow_mod(base: u64, mut exponent: u64, p: u64) -> u128 {
    let mut result = 1u128;
    let mut b = u128::from(base % p);
    while exponent > 0 {
        if exponent & 1 == 1 {
            result = result * b % u128::from(p);
        }
        b = b * b % u128::from(p);
        exponent >>= 1;
    }
    result
}

// ── Run ───────────────────────────────────────────────────────────────────

fn sha256_hex(bytes: &[u8]) -> String {
    Sha256::digest(bytes).iter().map(|b| format!("{b:02x}")).collect()
}

fn run(
    path: &str,
    budget_s: u64,
    answers: Option<&serde_json::Value>,
) -> Result<serde_json::Value, String> {
    let bytes = std::fs::read(path).map_err(|e| format!("read {path}: {e}"))?;
    let hash = sha256_hex(&bytes);
    let text = String::from_utf8(bytes).map_err(|_| "input is not UTF-8".to_owned())?;
    let (p, vars, polys) = parse_msolve_input(&text)?;
    let n = vars.len();
    let opts = f4_fp::F4Options::new(Ordering::Grevlex, MAX_DEGREE)
        .with_budget(Duration::from_secs(budget_s));
    let top = f4_fp::f4(&polys, n, p, &opts);
    let rep = f4_fp::solve(&polys, n, p, &opts);
    let (verdict, mut solutions) = match &rep.verdict {
        f4_fp::Verdict::Inconsistent => ("inconsistent", vec![]),
        f4_fp::Verdict::Solutions(v) => ("solutions", v.clone()),
        f4_fp::Verdict::Undetermined => ("undetermined", vec![]),
    };
    solutions.sort();
    let all_vanish = solutions
        .iter()
        .all(|x| polys.iter().all(|f| eval_independent(f, x, p) == 0));
    let name = std::path::Path::new(path)
        .file_stem()
        .map(|s| s.to_string_lossy().to_string())
        .unwrap_or_default();
    let mut record = serde_json::json!({
        "name": name,
        "input_sha256": hash,
        "engine": "f4_fp::solve",
        "modulus": p,
        "variables": n,
        "equations": polys.len(),
        "max_degree_bound": MAX_DEGREE,
        "budget_s": budget_s,
        "verdict": verdict,
        "solutions": solutions,
        "number_of_solutions": solutions.len(),
        "solutions_satisfy_equations": all_vanish,
        "timed_out": rep.timed_out,
        "field_ops": rep.field_ops,
        "f4_runs": rep.f4_runs,
        "solving_degree": rep.solving_degree,
        "degree_reached": rep.degree_reached,
        "max_rows": rep.max_rows,
        "max_cols": rep.max_cols,
        "candidates_rejected": rep.candidates_rejected,
        "engine_ms": rep.ms,
        "top_level": {
            "inconsistent": top.inconsistent,
            "basis_len": top.basis.len(),
            "solving_degree": top.solving_degree,
            "degree_reached": top.degree_reached,
            "max_rows": top.max_rows,
            "max_cols": top.max_cols,
            "field_ops": top.field_ops,
            "steps": top.steps,
            "timed_out": top.timed_out,
            "pairs_above_bound": top.pairs_above_bound,
        },
    });
    if let Some(answers) = answers {
        let msolve = answers
            .as_array()
            .and_then(|a| {
                a.iter()
                    .find(|r| r["input_sha256"].as_str() == Some(hash.as_str()))
            })
            .ok_or_else(|| format!("no msolve answer for input {hash}"))?;
        let msolve_solutions = if msolve["unit_ideal"].as_bool() == Some(true) {
            Some(0)
        } else {
            msolve["points_in_prime_field"].as_u64()
        };
        let ours = if rep.timed_out || verdict == "undetermined" {
            None
        } else {
            Some(solutions.len() as u64)
        };
        record["msolve"] = serde_json::json!({
            "unit_ideal": msolve["unit_ideal"],
            "points_in_prime_field": msolve["points_in_prime_field"],
            "points": msolve["points"],
            "run": msolve["run"],
        });
        record["agreement"] = match (ours, msolve_solutions) {
            (Some(a), Some(b)) if a == b => "agree".into(),
            (Some(_), Some(_)) => "disagree".into(),
            _ => "no engine answer".into(),
        };
    }
    Ok(record)
}

fn main() {
    let args: Vec<String> = std::env::args().collect();
    let usage = "usage: prime_engine_nine_systems run <input.ms> <budget_s> [msolve_answers.json]";
    if args.len() < 4 || args[1] != "run" || args.len() > 5 {
        eprintln!("{usage}");
        std::process::exit(2);
    }
    let budget: u64 = args[3].parse().expect(usage);
    let answers = args.get(4).map(|path| {
        let text = std::fs::read_to_string(path).expect("read answers");
        let rows: Vec<serde_json::Value> = text
            .lines()
            .filter(|l| !l.trim().is_empty())
            .map(|l| serde_json::from_str(l).expect("answers are JSON lines"))
            .collect();
        serde_json::Value::Array(rows)
    });
    match run(&args[2], budget, answers.as_ref()) {
        Ok(record) => println!("{record}"),
        Err(e) => {
            eprintln!("error: {e}");
            std::process::exit(1);
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    const P: u64 = 1019;

    fn sys(text: &str) -> (u64, Vec<String>, Vec<Poly>) {
        parse_msolve_input(text).expect("parse")
    }

    #[test]
    fn reads_the_exporter_grammar() {
        let (p, vars, polys) = sys("u1,u2\n1019\nu1^2+825*u1+907,\nu2-u1\n");
        assert_eq!(p, P);
        assert_eq!(vars, ["u1", "u2"]);
        assert_eq!(polys.len(), 2);
        // Terms are kept sorted by exponent vector, so look them up.
        assert!(polys[0].contains(&(vec![2, 0], 1)));
        assert!(polys[0].contains(&(vec![1, 0], 825)));
        assert!(polys[0].contains(&(vec![0, 0], 907)));
        assert_eq!(polys[1], vec![(vec![0, 1], 1), (vec![1, 0], P - 1)]);
    }

    #[test]
    fn handles_signs_powers_products_and_large_coefficients() {
        let (_, _, polys) = sys("x,y\n1019\n-x^3*y^2+5*x*y-3+2*2039,\n100000000000*x\n");
        // `-3` and `2*2039` are both constant terms and are summed into one.
        assert_eq!(polys[0].len(), 3);
        let get = |e: &[u32]| {
            polys[0]
                .iter()
                .find(|(x, _)| x.as_slice() == e)
                .map(|(_, c)| *c)
        };
        assert_eq!(get(&[3, 2]), Some(P - 1));
        assert_eq!(get(&[1, 1]), Some(5));
        assert_eq!(get(&[0, 0]), Some(P - 1)); // -3 + 2*2039 = 4075 = 4*1019 - 1
        assert_eq!(polys[1], vec![(vec![1, 0], 1_000_00000_000 % P)]);
    }

    #[test]
    fn constant_only_polynomial_and_zero_coefficient() {
        let (_, _, polys) = sys("x\n1019\n1019,\n7\n");
        assert_eq!(polys[0], vec![(vec![0], 0)]);
        assert_eq!(polys[1], vec![(vec![0], 7)]);
    }

    #[test]
    fn rejects_malformed_input() {
        assert!(parse_msolve_input("").is_err());
        assert!(parse_msolve_input("x,y\n1019\nx+z,\n").is_err());
        assert!(parse_msolve_input("x,y\n1019\nx^,\n").is_err());
        assert!(parse_msolve_input("x,y\nx\n").is_err());
        assert!(parse_msolve_input("x,y\n1019\nx+-y\n").is_err());
    }

    #[test]
    fn independent_evaluator_matches_brute_force_arithmetic() {
        // (x + y)^2 - x^2 - 2xy - y^2 = 0, and x^2 + 825x + 907 at x = 134.
        let (p, _, polys) = sys("x,y\n1019\nx^2+2*x*y+y^2-x^2-2*x*y-y^2,\nx^2+825*x+907\n");
        for x in [0u64, 1, 134, 1018] {
            for y in [0u64, 7, 60, 1018] {
                assert_eq!(eval_independent(&polys[0], &[x, y], p), 0);
            }
        }
        let f = &polys[1];
        assert_eq!(eval_independent(f, &[0, 0], p), 907);
        assert_ne!(eval_independent(f, &[1, 0], p), 0);
        assert_eq!(
            eval_independent(f, &[134, 0], p),
            f4_fp::eval(f, &[134, 0], p)
        );
        assert_eq!(eval_independent(f, &[60, 0], p), 0);
    }

    #[test]
    fn engine_agrees_with_direct_substitution_on_a_planted_system() {
        let (p, _, polys) = sys("u1,u2\n1019\nu1^2+825*u1+907,\nu2^2+825*u2+907,\nu1*u2-134*60\n");
        let opts = f4_fp::F4Options::new(Ordering::Grevlex, 20);
        let rep = f4_fp::solve(&polys, 2, p, &opts);
        let f4_fp::Verdict::Solutions(sols) = rep.verdict else {
            panic!("expected solutions");
        };
        for s in &sols {
            assert!(polys.iter().all(|f| eval_independent(f, s, p) == 0));
        }
    }
}
