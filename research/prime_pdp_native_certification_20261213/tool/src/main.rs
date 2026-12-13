//! Study runner for the native prime-field PDP certification study.
//! The encoder is the repository module, included by path so that this binary
//! and `crypto::cryptanalysis::pdp_cnf` are the same source.

#[path = "../../../../src/cryptanalysis/pdp_cnf.rs"]
mod pdp_cnf;

use pdp_cnf::{census, encode_cell, eval_field_op, Cell, Curve, GateOutcome, Mul, Reduce};
use std::collections::BTreeSet;
use std::env;
use std::fs;

fn parse_mul(s: &str) -> Mul {
    match s {
        "sb" => Mul::Schoolbook,
        "cs" => Mul::CarrySave,
        other => panic!("unknown multiplier {other}, want sb or cs"),
    }
}

fn parse_red(s: &str) -> Reduce {
    match s {
        "div" => Reduce::Div,
        "foldc" => Reduce::FoldC,
        other => panic!("unknown reducer {other}, want div or foldc"),
    }
}

fn affine_points(c: &Curve) -> Vec<(u64, u64)> {
    let mut v = Vec::new();
    for x in 0..c.p {
        for y in 0..c.p {
            if c.on_curve(x, y) {
                v.push((x, y));
            }
        }
    }
    v
}

fn main() {
    let a: Vec<String> = env::args().collect();
    if a.len() < 2 {
        eprintln!("usage: pdp-native-cert <census|boundary|emit|targets> ...");
        std::process::exit(2);
    }
    match a[1].as_str() {
        "census" => {
            let (p, ca, cb, bound) = (
                a[2].parse::<u64>().expect("p"),
                a[3].parse::<u64>().expect("a"),
                a[4].parse::<u64>().expect("b"),
                a[5].parse::<u64>().expect("B"),
            );
            let curve = Curve { p, a: ca % p, b: cb % p };
            let fb = curve.factor_base(bound);
            let cen = census(&curve, bound);
            let pts = affine_points(&curve);
            let nd = pts.iter().filter(|q| !cen.contains(q)).count();
            println!(
                "{{\"p\":{p},\"a\":{},\"b\":{},\"B\":{bound},\"fb\":{},\"fb_x\":{},\"affine_points\":{},\"census_sums\":{},\"non_decomposable\":{nd}}}",
                curve.a,
                curve.b,
                fb.len(),
                fb.iter().map(|q| q.0).collect::<BTreeSet<_>>().len(),
                pts.len(),
                cen.len()
            );
        }
        "boundary" => {
            let (p, ca, cb) = (
                a[2].parse::<u64>().expect("p"),
                a[3].parse::<u64>().expect("a"),
                a[4].parse::<u64>().expect("b"),
            );
            let (bmin, bmax, step) = (
                a[5].parse::<u64>().expect("Bmin"),
                a[6].parse::<u64>().expect("Bmax"),
                a[7].parse::<u64>().expect("step"),
            );
            let curve = Curve { p, a: ca % p, b: cb % p };
            let pts = affine_points(&curve);
            let mut rows = Vec::new();
            let mut bound = bmin;
            while bound <= bmax {
                let fb = curve.factor_base(bound);
                let cen = census(&curve, bound);
                let nd: Vec<&(u64, u64)> = pts.iter().filter(|q| !cen.contains(q)).collect();
                rows.push(format!(
                    "{{\"B\":{bound},\"fb\":{},\"fb_x\":{},\"census_sums\":{},\"non_decomposable\":{},\"first_nd\":{}}}",
                    fb.len(),
                    fb.iter().map(|q| q.0).collect::<BTreeSet<_>>().len(),
                    cen.len(),
                    nd.len(),
                    match nd.first() {
                        Some(q) => format!("[{},{}]", q.0, q.1),
                        None => "null".into(),
                    }
                ));
                bound += step;
            }
            println!("{{\"p\":{p},\"affine_points\":{},\"rows\":[{}]}}", pts.len(), rows.join(","));
        }
        "targets" => {
            // the first n census-decomposable and n non-decomposable points, for P1
            let (p, ca, cb, bound, n) = (
                a[2].parse::<u64>().expect("p"),
                a[3].parse::<u64>().expect("a"),
                a[4].parse::<u64>().expect("b"),
                a[5].parse::<u64>().expect("B"),
                a[6].parse::<usize>().expect("n"),
            );
            let curve = Curve { p, a: ca % p, b: cb % p };
            let cen = census(&curve, bound);
            let pts = affine_points(&curve);
            let sat: Vec<&(u64, u64)> = pts.iter().filter(|q| cen.contains(q)).take(n).collect();
            let uns: Vec<&(u64, u64)> = pts.iter().filter(|q| !cen.contains(q)).take(n).collect();
            let fmt = |v: &Vec<&(u64, u64)>| {
                v.iter().map(|q| format!("[{},{}]", q.0, q.1)).collect::<Vec<_>>().join(",")
            };
            println!(
                "{{\"p\":{p},\"B\":{bound},\"census_sat\":[{}],\"census_unsat\":[{}]}}",
                fmt(&sat),
                fmt(&uns)
            );
        }
        "witness" => {
            // read a solver model and re-check the three points with exact arithmetic
            let varsf = &a[2];
            let modelf = &a[3];
            let v: String = fs::read_to_string(varsf).expect("vars");
            let m: String = fs::read_to_string(modelf).expect("model");
            let num = |k: &str, after: usize| -> u64 {
                let i = v.find(k).expect("key") + after;
                let t: String = v[i..].chars().take_while(|c| c.is_ascii_digit()).collect();
                t.parse().expect("num")
            };
            let p = num("\"p\":", 4);
            let bound = num("\"B\":", 4);
            let tgt: Vec<u64> = v[v.find("\"target\":[").expect("t") + 10..]
                .split(']')
                .next()
                .expect("tt")
                .split(',')
                .map(|x| x.trim().parse().expect("tnum"))
                .collect();
            // the model: every "v " line's literals
            let mut truth: std::collections::HashMap<i64, bool> = std::collections::HashMap::new();
            for line in m.lines() {
                if let Some(rest) = line.strip_prefix("v ") {
                    for tok in rest.split_whitespace() {
                        let l: i64 = tok.parse().unwrap_or(0);
                        if l != 0 {
                            truth.insert(l.abs(), l > 0);
                        }
                    }
                }
            }
            let words = |key: &str| -> Vec<Vec<i64>> {
                let start = v.find(key).expect("key") + key.len();
                let seg = &v[start..];
                let end = seg.find("]]").expect("end");
                seg[..end]
                    .split("],[")
                    .map(|g| {
                        g.trim_matches(|c| c == '[' || c == ']')
                            .split(',')
                            .map(|x| x.trim().parse::<i64>().expect("lit"))
                            .collect()
                    })
                    .collect()
            };
            let xs = words("\"x\":[[");
            let ys = words("\"y\":[[");
            let read = |w: &Vec<i64>| -> u64 {
                let mut acc = 0u64;
                for (i, l) in w.iter().enumerate() {
                    let b = *truth.get(&l.abs()).unwrap_or(&false);
                    let b = if *l > 0 { b } else { !b };
                    if b {
                        acc |= 1 << i;
                    }
                }
                acc
            };
            let curve = Curve { p, a: 3493 % p, b: 1541 % p };
            let pts: Vec<(u64, u64)> =
                (0..3).map(|i| (read(&xs[i]), read(&ys[i]))).collect();
            let fb = curve.factor_base(bound);
            let on_curve = pts.iter().all(|&q| curve.on_curve(q.0, q.1));
            let in_fb = pts.iter().all(|q| fb.contains(q));
            let ordered = pts[0].0 < pts[1].0 && pts[1].0 < pts[2].0;
            let mut sum = curve.add_points(Some(pts[0]), Some(pts[1]));
            sum = curve.add_points(sum, Some(pts[2]));
            let hits = sum == Some((tgt[0], tgt[1]));
            println!(
                "{{\"points\":[[{},{}],[{},{}],[{},{}]],\"on_curve\":{on_curve},\"in_factor_base\":{in_fb},\"strictly_ordered\":{ordered},\"sums_to_target\":{hits},\"sum\":{}}}",
                pts[0].0, pts[0].1, pts[1].0, pts[1].1, pts[2].0, pts[2].1,
                match sum { Some(q) => format!("[{},{}]", q.0, q.1), None => "null".into() }
            );
        }
        "fieldcheck" => {
            // exhaustive circuit value gate: every (a, b) in F_p for one op
            let p = a[2].parse::<u64>().expect("p");
            let (mul, red) = (parse_mul(&a[3]), parse_red(&a[4]));
            let op = &a[5];
            let mut bad = Vec::new();
            let mut conflicts = 0u64;
            let mut unsettled = 0u64;
            for x in 0..p {
                for y in 0..p {
                    let want = match op.as_str() {
                        "mul" => (x as u128 * y as u128 % p as u128) as u64,
                        "add" => (x + y) % p,
                        "sub" => (x + p - y) % p,
                        _ => panic!("op"),
                    };
                    match eval_field_op(p, mul, red, op, x, y) {
                        GateOutcome::Value(v) if v == want => {}
                        GateOutcome::Value(v) => {
                            if bad.len() < 8 {
                                bad.push(format!("[{x},{y},{v},{want}]"));
                            }
                        }
                        GateOutcome::Conflict => conflicts += 1,
                        GateOutcome::Unsettled => unsettled += 1,
                    }
                }
            }
            println!(
                "{{\"p\":{p},\"mul\":\"{}\",\"reduce\":\"{}\",\"op\":\"{op}\",\"pairs\":{},\"wrong\":{},\"conflicts\":{conflicts},\"unsettled\":{unsettled},\"first_wrong\":[{}]}}",
                a[3], a[4], p * p, bad.len(), bad.join(",")
            );
        }
        "emit" => {
            let (p, ca, cb, bound, qx, qy) = (
                a[2].parse::<u64>().expect("p"),
                a[3].parse::<u64>().expect("a"),
                a[4].parse::<u64>().expect("b"),
                a[5].parse::<u64>().expect("B"),
                a[6].parse::<u64>().expect("qx"),
                a[7].parse::<u64>().expect("qy"),
            );
            let (mul, red, out) = (parse_mul(&a[8]), parse_red(&a[9]), &a[10]);
            let curve = Curve { p, a: ca % p, b: cb % p };
            assert!(curve.on_curve(qx, qy), "target is not an affine point of the curve");
            let cell = Cell { curve, bound, target: (qx, qy), mul, reduce: red };
            let e = encode_cell(&cell);
            fs::write(out, e.cnf.to_dimacs()).expect("write cnf");
            let fmt_w = |w: &Vec<i32>| {
                w.iter().map(|l| l.to_string()).collect::<Vec<_>>().join(",")
            };
            let vars = format!(
                "{{\"p\":{p},\"B\":{bound},\"target\":[{qx},{qy}],\"x\":[[{}],[{}],[{}]],\"y\":[[{}],[{}],[{}]]}}",
                fmt_w(&e.summand_x[0]), fmt_w(&e.summand_x[1]), fmt_w(&e.summand_x[2]),
                fmt_w(&e.summand_y[0]), fmt_w(&e.summand_y[1]), fmt_w(&e.summand_y[2])
            );
            fs::write(format!("{out}.vars.json"), vars).expect("write vars");
            println!(
                "{{\"p\":{p},\"B\":{bound},\"target\":[{qx},{qy}],\"mul\":\"{}\",\"reduce\":\"{}\",\"vars\":{},\"clauses\":{},\"fb\":{},\"out\":\"{out}\"}}",
                a[8], a[9], e.nvars, e.nclauses, e.fb.len()
            );
        }
        other => {
            eprintln!("unknown subcommand {other}");
            std::process::exit(2);
        }
    }
}
