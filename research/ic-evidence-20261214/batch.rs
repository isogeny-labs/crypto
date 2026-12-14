//! Read-only checks of the published operation counts. No curve arithmetic.
mod geometry;
mod panels;
use serde_json::Value;
use std::collections::{BTreeMap, BTreeSet};
use std::fs;
fn read(path: &str) -> Value {
    let file = std::path::Path::new(env!("CARGO_MANIFEST_DIR"))
        .join("..")
        .join(path);
    serde_json::from_slice(&fs::read(&file).unwrap_or_else(|e| panic!("{}: {e}", file.display())))
        .unwrap()
}
fn u(x: &Value) -> u64 {
    x.as_u64().unwrap()
}
fn num(x: &Value) -> f64 {
    x.as_f64().unwrap()
}
fn sum(x: &Value, names: &str) -> f64 {
    names.split_whitespace().map(|s| num(&x[s])).sum()
}

// Require a strict improvement on all four positively counted dimensions.
// For the last two coordinates, a zero comparator cost gives a weak inequality.
fn lower(a: &Value, b: &Value) -> f64 {
    assert!(u(&b[17]) == 0 && u(&b[18]) == 0);
    assert!(a[17].is_u64() && a[18].is_u64());
    (13..17)
        .map(|j| {
            let (x, y) = (u(&a[j]), u(&b[j]));
            assert!(x > y && y > 0);
            x as f64 / y as f64
        })
        .fold(f64::INFINITY, f64::min)
}
fn batch() {
    let data = read("mt_fieldops_v5_20261112/results/holdout/runs.json");
    assert_eq!(
        data["fields"],
        serde_json::json!([
            "arm", "pb", "T", "idx", "seed", "param", "k", "doff", "g", "n", "p", "targets", "ok",
            "I", "M", "S", "H", "L", "N"
        ])
    );
    let mut groups = BTreeMap::new();
    for r in data["rows"].as_array().unwrap() {
        assert_eq!(r[11], r[12]);
        assert_eq!(r[11], r[2]);
        groups
            .entry([1, 2, 3, 4].map(|j| u(&r[j])))
            .or_insert_with(Vec::new)
            .push(r);
    }
    assert_eq!(groups.len(), 198);
    for param in [0.7, 1.0, 1.4] {
        let mut bound = f64::INFINITY;
        for g in groups.values() {
            assert_eq!(g.len(), 17);
            let refs: Vec<_> = g
                .iter()
                .filter(|r| r[0] == "bsgs2" && num(&r[5]) == param)
                .collect();
            assert_eq!(refs.len(), 1);
            for name in ["ic5", "ic5ks", "ic5w", "ic5rw"] {
                let arms: Vec<_> = g.iter().filter(|r| r[0] == name).collect();
                assert_eq!(arms.len(), 1);
                assert_eq!((&arms[0][9], &arms[0][10]), (&refs[0][9], &refs[0][10]));
                bound = bound.min(lower(arms[0], refs[0]));
            }
        }
        println!("BSGS parameter {param} minimum ratio {bound:.8}");
    }
}
fn covers() {
    let root = "jv_sieve_line_vs_rho_20261103/results";
    for arm in ["P", "H", "U"] {
        let mut logs = [0.; 3];
        for p in [1009, 1511, 1823] {
            let cells = read(&format!("{root}/cover/{arm}_{p}.json"));
            let mut seeds = BTreeSet::new();
            for c in cells.as_array().unwrap() {
                let s = u(&c["seed"]);
                assert!((17..=24).contains(&s) && seeds.insert(s));
                assert!(
                    c["p"] == p
                        && c["solved"] == true
                        && c["correct"] == true
                        && c["exhausted"] == false
                        && c["rels_failed_verify"] == 0
                );
                let mul = num(&c["total_muls"]);
                let fb = if c["fb_line"].is_null() {
                    0.
                } else {
                    sum(&c["fb_line"], "adds lookups")
                };
                let native = sum(c, "sieve_adds sieve_lookups enum_adds") + fb + mul
                    - sum(c, "sieve_muls enum_muls");
                let folder = if (p, s) == (1823, 17) {
                    "rho_supp"
                } else {
                    "rho"
                };
                let runs = if p == 1823 { 1 } else { 2 };
                let mut reference = [0.; 3];
                for i in 0..runs {
                    let rows = read(&format!("{root}/{folder}/rhostrong_p{p}_s{s}_run{i}.json"));
                    assert_eq!(rows.as_array().unwrap().len(), 1);
                    let r = &rows[0];
                    assert!(r["p"] == p && r["seed"] == s && r["l"] == c["l"] && r["run"] == i);
                    assert!(r["correct"] == true && r["negation"] == true && r["capped"] == false);
                    let ops = sum(
                        &r["ops"],
                        "fp_adds canon_cmp hash dp_check scalar_ops table_ops cycle_cmp",
                    );
                    for (j, w) in [0., 0.1, 1.].iter().enumerate() {
                        reference[j] += (num(&r["muls_tuned"]) / 331. + w * ops) / f64::from(runs);
                    }
                }
                // The common subgroup-order normalization cancels within a matched seed.
                for (j, w) in [0., 0.1, 1.].iter().enumerate() {
                    let ratio = (mul / 331. + w * native) / reference[j];
                    assert!(ratio > 0. && ratio < 1.);
                    logs[j] += ratio.ln();
                }
            }
            assert_eq!(seeds.len(), 8);
        }
        println!("JV {arm} {:?}", logs.map(|v| (v / 24.).exp()));
    }
    let ghs = read("ic_gw_nrm_lz_20261115/analysis.json");
    let reference = read("ic_gw_bl_reuse_20261115/validation/VALIDATION.json");
    for w in ["0", "0.1", "1"] {
        let x = &ghs["gap_k22"];
        let rho = num(&reference["rho_reference"]["gae_band"][w]["rho"]);
        assert_eq!(rho, num(&x["rho"][w]));
        for arm in ["DL", "DL1"] {
            let key = format!("BOTH/{arm}/{w}");
            let ratio = num(&x["ic_mean_meq"][&key]) / rho;
            assert!((ratio * num(&x["rho_over_ic"][&key]) - 1.).abs() < 1e-9);
            println!("GHS {arm} w={w} {ratio:.8}");
        }
    }
}
fn main() {
    batch();
    covers();
    geometry::check();
    panels::checks();
}
#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn published() {
        main()
    }
    #[test]
    #[should_panic]
    fn guard_against_equal_counts() {
        let mut r = serde_json::json!([0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 0, 0]);
        let b = r.clone();
        r[13] = 2.into();
        lower(&r, &b);
    }
}
