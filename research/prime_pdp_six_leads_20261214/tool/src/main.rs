//! Runner for the six-lead wave on the prime-field PDP census and certification lane.
//! The encoder is `pdp_cnf.rs` beside this file, inherited from the Item C study.

mod pdp_cnf;

use pdp_cnf::{boundary_scan, census_fast, encode_cell, encode_cell_projective, Cell, Curve, Mul, Reduce};
use std::collections::BTreeSet;
use std::env;
use std::fs;

fn mul_of(s: &str) -> Mul {
    match s {
        "sb" => Mul::Schoolbook,
        "cs" => Mul::CarrySave,
        o => panic!("multiplier {o}: want sb or cs"),
    }
}
fn red_of(s: &str) -> Reduce {
    match s {
        "div" => Reduce::Div,
        "foldc" => Reduce::FoldC,
        o => panic!("reducer {o}: want div or foldc"),
    }
}
fn num(a: &[String], i: usize, what: &str) -> u64 {
    a.get(i).unwrap_or_else(|| panic!("missing {what}")).parse().expect(what)
}

/// Deterministic curve panel for a prime: the first `n` non-singular curves
/// `y^2 = x^3 + a x + b` with (a, b) walked by a fixed multiplier recurrence,
/// so the panel is reproducible from the prime and `n` alone.
fn curve_panel(p: u64, n: usize) -> Vec<Curve> {
    let mut out = Vec::new();
    let mut a = 1u64;
    let mut b = 1u64;
    while out.len() < n {
        let c = Curve { p, a: a % p, b: b % p };
        if c.nonsingular() {
            out.push(c);
        }
        // a fixed, prime-independent walk: a <- 3a + 1, b <- 5b + 2 (mod p)
        a = (a.wrapping_mul(3) + 1) % p;
        b = (b.wrapping_mul(5) + 2) % p;
        if a == 0 {
            a = 1;
        }
        if b == 0 {
            b = 1;
        }
    }
    out
}

fn main() {
    let a: Vec<String> = env::args().collect();
    if a.len() < 2 {
        eprintln!("usage: pdp-six-leads <boundary|panel|census|targets|emit|symmetry> ...");
        std::process::exit(2);
    }
    match a[1].as_str() {
        // L1: the boundary for one curve
        "boundary" => {
            let (p, ca, cb, lo, hi) =
                (num(&a, 2, "p"), num(&a, 3, "a"), num(&a, 4, "b"), num(&a, 5, "lo"), num(&a, 6, "hi"));
            let c = Curve { p, a: ca % p, b: cb % p };
            assert!(c.nonsingular(), "singular curve");
            let (best, rows) = boundary_scan(&c, lo, hi);
            let rows: Vec<String> = rows
                .iter()
                .map(|(b, fb, nd)| format!("{{\"B\":{b},\"fb\":{fb},\"non_decomposable\":{nd}}}"))
                .collect();
            println!(
                "{{\"p\":{p},\"a\":{},\"b\":{},\"affine_points\":{},\"boundary_B\":{},\"rows\":[{}]}}",
                c.a,
                c.b,
                c.affine_points_fast().len(),
                match best { Some(v) => v.to_string(), None => "null".into() },
                rows.join(",")
            );
        }
        // L1: the boundary for a panel of curves at one prime
        "panel" => {
            let (p, n, lo, hi) = (num(&a, 2, "p"), num(&a, 3, "n") as usize, num(&a, 4, "lo"), num(&a, 5, "hi"));
            let mut rows = Vec::new();
            for c in curve_panel(p, n) {
                let (best, _) = boundary_scan(&c, lo, hi);
                let pts = c.affine_points_fast().len();
                rows.push(format!(
                    "{{\"a\":{},\"b\":{},\"affine_points\":{},\"boundary_B\":{}}}",
                    c.a, c.b, pts,
                    match best { Some(v) => v.to_string(), None => "null".into() }
                ));
                eprintln!("p={p} a={} b={} done", c.a, c.b);
            }
            println!("{{\"p\":{p},\"curves\":{n},\"lo\":{lo},\"hi\":{hi},\"rows\":[{}]}}", rows.join(","));
        }
        "census" => {
            let (p, ca, cb, bound) = (num(&a, 2, "p"), num(&a, 3, "a"), num(&a, 4, "b"), num(&a, 5, "B"));
            let c = Curve { p, a: ca % p, b: cb % p };
            let fb = c.factor_base_fast(bound);
            let cen = census_fast(&c, bound);
            let pts = c.affine_points_fast();
            let nd = pts.iter().filter(|q| !cen.contains(q)).count();
            println!(
                "{{\"p\":{p},\"a\":{},\"b\":{},\"B\":{bound},\"fb\":{},\"affine_points\":{},\"census_sums\":{},\"non_decomposable\":{nd}}}",
                c.a, c.b, fb.len(), pts.len(), cen.len()
            );
        }
        // L2: is non-decomposability closed under negating the target, exhaustively?
        "symmetry" => {
            let (p, ca, cb, lo, hi) =
                (num(&a, 2, "p"), num(&a, 3, "a"), num(&a, 4, "b"), num(&a, 5, "lo"), num(&a, 6, "hi"));
            let c = Curve { p, a: ca % p, b: cb % p };
            let pts: BTreeSet<(u64, u64)> = c.affine_points_fast().into_iter().collect();
            let mut rows = Vec::new();
            for b in lo..=hi {
                let cen = census_fast(&c, b);
                let nd: BTreeSet<(u64, u64)> =
                    pts.iter().filter(|q| !cen.contains(q)).copied().collect();
                // closure under (x, y) -> (x, p - y)
                let broken: Vec<(u64, u64)> = nd
                    .iter()
                    .filter(|&&(x, y)| !nd.contains(&(x, (p - y) % p)))
                    .copied()
                    .collect();
                let two_torsion = nd.iter().filter(|&&(_, y)| y == 0).count();
                // the census itself should be negation-stable too
                let cen_broken = cen
                    .iter()
                    .filter(|&&(x, y)| !cen.contains(&(x, (p - y) % p)))
                    .count();
                rows.push(format!(
                    "{{\"B\":{b},\"non_decomposable\":{},\"negation_closure_violations\":{},\"census_closure_violations\":{},\"self_negative_non_decomposable\":{},\"parity_even\":{}}}",
                    nd.len(), broken.len(), cen_broken, two_torsion,
                    (nd.len() - two_torsion) % 2 == 0
                ));
            }
            println!("{{\"p\":{p},\"a\":{},\"b\":{},\"rows\":[{}]}}", c.a, c.b, rows.join(","));
        }
        "targets" => {
            let (p, ca, cb, bound, n) =
                (num(&a, 2, "p"), num(&a, 3, "a"), num(&a, 4, "b"), num(&a, 5, "B"), num(&a, 6, "n") as usize);
            let c = Curve { p, a: ca % p, b: cb % p };
            let cen = census_fast(&c, bound);
            let pts = c.affine_points_fast();
            let f = |v: Vec<&(u64, u64)>| {
                v.iter().map(|q| format!("[{},{}]", q.0, q.1)).collect::<Vec<_>>().join(",")
            };
            println!(
                "{{\"p\":{p},\"B\":{bound},\"census_sat\":[{}],\"census_unsat\":[{}]}}",
                f(pts.iter().filter(|q| cen.contains(q)).take(n).collect()),
                f(pts.iter().filter(|q| !cen.contains(q)).take(n).collect())
            );
        }
        "emit" => {
            let (p, ca, cb, bound, qx, qy) = (
                num(&a, 2, "p"), num(&a, 3, "a"), num(&a, 4, "b"),
                num(&a, 5, "B"), num(&a, 6, "qx"), num(&a, 7, "qy"),
            );
            let (mul, red, out) = (mul_of(&a[8]), red_of(&a[9]), &a[10]);
            let projective = a.get(11).map(|s| s == "projective").unwrap_or(false);
            let c = Curve { p, a: ca % p, b: cb % p };
            assert!(c.on_curve(qx, qy), "target is not an affine point");
            let cell = Cell { curve: c, bound, target: (qx, qy), mul, reduce: red };
            let e = if projective { encode_cell_projective(&cell) } else { encode_cell(&cell) };
            fs::write(out, e.cnf.to_dimacs()).expect("write cnf");
            let w = |v: &Vec<i32>| v.iter().map(|l| l.to_string()).collect::<Vec<_>>().join(",");
            fs::write(
                format!("{out}.vars.json"),
                format!(
                    "{{\"p\":{p},\"a\":{},\"b\":{},\"B\":{bound},\"target\":[{qx},{qy}],\"x\":[[{}],[{}],[{}]],\"y\":[[{}],[{}],[{}]]}}",
                    c.a, c.b,
                    w(&e.summand_x[0]), w(&e.summand_x[1]), w(&e.summand_x[2]),
                    w(&e.summand_y[0]), w(&e.summand_y[1]), w(&e.summand_y[2])
                ),
            )
            .expect("write vars");
            println!(
                "{{\"p\":{p},\"B\":{bound},\"target\":[{qx},{qy}],\"mul\":\"{}\",\"reduce\":\"{}\",\"vars\":{},\"clauses\":{},\"fb\":{},\"out\":\"{out}\"}}",
                a[8], a[9], e.nvars, e.nclauses, e.fb.len()
            );
        }
        o => {
            eprintln!("unknown subcommand {o}");
            std::process::exit(2);
        }
    }
}
