//! Drive the prime-field PDP certification chain from this repository.
//!
//! Subcommands:
//!   census  <p> <a> <b> <B>                 exact 3-sum census over the factor base
//!   emit    <p> <a> <b> <B> <qx> <qy> <mul> <red> <out.cnf>   emit the cell's CNF
//!   boundary <p> <a> <b> <Bmin> <Bmax> <step>  census coverage per factor-base width
//!
//! `mul` is `sb` or `cs`; `red` is `div` or `foldc`.

use std::env;
use std::fs;

use crypto_lib::cryptanalysis::pdp_cnf::{census, encode_cell, Cell, Curve, Mul, Reduce};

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

fn main() {
    let args: Vec<String> = env::args().collect();
    if args.len() < 2 {
        eprintln!("usage: pdp_certify <census|emit|boundary> ...");
        std::process::exit(2);
    }
    match args[1].as_str() {
        "census" => {
            let p: u64 = args[2].parse().expect("p");
            let a: u64 = args[3].parse().expect("a");
            let b: u64 = args[4].parse().expect("b");
            let bound: u64 = args[5].parse().expect("B");
            let curve = Curve { p, a: a % p, b: b % p };
            let fb = curve.factor_base(bound);
            let cen = census(&curve, bound);
            let group: Vec<(u64, u64)> = (0..p)
                .flat_map(|x| (0..p).map(move |y| (x, y)))
                .filter(|&(x, y)| curve.on_curve(x, y))
                .collect();
            let nondecomposable = group.iter().filter(|pt| !cen.contains(pt)).count();
            println!(
                "{{\"p\":{},\"a\":{},\"b\":{},\"B\":{},\"fb\":{},\"fb_x\":{},\"affine_points\":{},\"census_sums\":{},\"non_decomposable\":{}}}",
                p,
                curve.a,
                curve.b,
                bound,
                fb.len(),
                fb.iter().map(|q| q.0).collect::<std::collections::BTreeSet<_>>().len(),
                group.len(),
                cen.len(),
                nondecomposable
            );
        }
        "boundary" => {
            let p: u64 = args[2].parse().expect("p");
            let a: u64 = args[3].parse().expect("a");
            let b: u64 = args[4].parse().expect("b");
            let bmin: u64 = args[5].parse().expect("Bmin");
            let bmax: u64 = args[6].parse().expect("Bmax");
            let step: u64 = args[7].parse().expect("step");
            let curve = Curve { p, a: a % p, b: b % p };
            let group: Vec<(u64, u64)> = (0..p)
                .flat_map(|x| (0..p).map(move |y| (x, y)))
                .filter(|&(x, y)| curve.on_curve(x, y))
                .collect();
            println!("[");
            let mut first = true;
            let mut bound = bmin;
            while bound <= bmax {
                let fb = curve.factor_base(bound);
                let cen = census(&curve, bound);
                let nd: Vec<&(u64, u64)> = group.iter().filter(|pt| !cen.contains(pt)).collect();
                if !first {
                    println!(",");
                }
                first = false;
                print!(
                    "{{\"B\":{},\"fb\":{},\"census_sums\":{},\"non_decomposable\":{},\"example\":{}}}",
                    bound,
                    fb.len(),
                    cen.len(),
                    nd.len(),
                    match nd.first() {
                        Some(q) => format!("[{},{}]", q.0, q.1),
                        None => "null".to_string(),
                    }
                );
                bound += step;
            }
            println!("\n]");
        }
        "emit" => {
            let p: u64 = args[2].parse().expect("p");
            let a: u64 = args[3].parse().expect("a");
            let b: u64 = args[4].parse().expect("b");
            let bound: u64 = args[5].parse().expect("B");
            let qx: u64 = args[6].parse().expect("qx");
            let qy: u64 = args[7].parse().expect("qy");
            let mul = parse_mul(&args[8]);
            let red = parse_red(&args[9]);
            let out = &args[10];
            let curve = Curve { p, a: a % p, b: b % p };
            assert!(curve.on_curve(qx, qy), "target is not on the curve");
            let cell = Cell { curve, bound, target: (qx, qy), mul, reduce: red };
            let e = encode_cell(&cell);
            fs::write(out, e.cnf.to_dimacs()).expect("write cnf");
            println!(
                "{{\"p\":{},\"B\":{},\"target\":[{},{}],\"mul\":\"{}\",\"reduce\":\"{}\",\"vars\":{},\"clauses\":{},\"fb\":{},\"out\":\"{}\"}}",
                p, bound, qx, qy, args[8], args[9], e.nvars, e.nclauses, e.fb.len(), out
            );
        }
        other => {
            eprintln!("unknown subcommand {other}");
            std::process::exit(2);
        }
    }
}
