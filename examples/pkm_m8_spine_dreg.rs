//! Solving degree of the **m = 8 symmetric `(3+1)+(3+1)` PKM spine**
//! (`BAL_S4x2_4plus4_RootSlope`).
//!
//! Branch 1 (`fb.shape.pkm-tower`, rank 1, binding) of the `ecdlp-ic`
//! decomposition has been blocked since round 1 on the `(8,3)` solving degree:
//! accept at `D(8,3) <= 9`, kill at `D(8,3) >= 10`. The **raw** tower
//! presentation of that cell is a 30-variable F4 needing 192-256 GB, far beyond
//! the lab's 120-128 GiB EKS pod ceiling (isogeny-labs/workspace#794). The
//! optimized spine runs the same arity far more cheaply: the published `(8,2)`
//! row is `D = 10` in `120 s` at `1.62 GiB` RSS, `24,565 x 36,261`
//! (`research/semaev_dreg_optimization_20261203/REPORT.md`).
//!
//! This runner measures a cell end to end and prints one JSON line.
//!
//! ```sh
//! # the published (8,2) control
//! cargo run --release --example pkm_m8_spine_dreg -- --m 8 --t 2 --budget-s 900
//! # the cell the subproblem is waiting on
//! cargo run --release --example pkm_m8_spine_dreg -- --m 8 --t 3 --budget-s 7200
//! ```
//!
//! `--planted` (default) measures the satisfiable system carrying a genuine
//! eight-point curve witness; `--unsat` measures a random target with no
//! planted decomposition. Both are reported with the witness check that the
//! spine equations actually vanish on the planted point tuple, so a wrong
//! system fails loudly instead of returning a plausible degree.

use std::time::{Duration, Instant};

use crypto_lib::cryptanalysis::f4_fp_tower::{f4_tower, TowerF4Options};
use crypto_lib::cryptanalysis::f4_fp_tower_rootslope::{
    build_pkm_r2_system, compute_planted_witness_vectors, kummer_coset, CurvePt, PkmTopology,
    RootSlopeCurve,
};

/// Plant `m` sign-bundled points whose abscissae lie in the Kummer coset and
/// whose spine intermediates are all affine and non-degenerate.
///
/// The checks are specific to the `(3+1)+(3+1)` spine: each side's `S_4`
/// output (`w_L`, `w_R`), each side's `S_3` output (`u_L`, `u_R`), and the
/// target `R` must be affine, `y_R != 0`, and `u_L != u_R` so the root line
/// through `-R` has a finite slope.
fn plant_spine_tuple(
    curve: &RootSlopeCurve,
    v_set: &std::collections::BTreeSet<u64>,
    m: usize,
) -> Option<(Vec<CurvePt>, CurvePt)> {
    let lifts: Vec<CurvePt> = v_set
        .iter()
        .filter_map(|&x| {
            curve
                .lifts(x)
                .into_iter()
                .find(|&pt| matches!(pt, CurvePt::Affine(_, y) if y != 0))
        })
        .collect();
    if lifts.is_empty() {
        return None;
    }
    for shift in 0..lifts.len() {
        for sign_mask in 0..(1u64 << m) {
            let pts: Vec<CurvePt> = (0..m)
                .map(|i| {
                    let base = lifts[(shift + i) % lifts.len()];
                    if ((sign_mask >> i) & 1) == 1 {
                        curve.neg(base)
                    } else {
                        base
                    }
                })
                .collect();
            // every leaf distinct as a point
            let mut uniq = pts.clone();
            uniq.sort();
            uniq.dedup();
            if uniq.len() != m {
                continue;
            }
            let wl = curve.add(curve.add(pts[0], pts[1]), pts[2]);
            let wr = curve.add(curve.add(pts[4], pts[5]), pts[6]);
            let ul = curve.add(wl, pts[3]);
            let ur = curve.add(wr, pts[7]);
            let r_pt = curve.sum(&pts);
            let (CurvePt::Affine(xl, _), CurvePt::Affine(xr_, _)) = (wl, wr) else {
                continue;
            };
            let _ = (xl, xr_);
            let (CurvePt::Affine(xul, _), CurvePt::Affine(xur, _)) = (ul, ur) else {
                continue;
            };
            if xul == xur {
                continue; // root line through -R would be vertical
            }
            let CurvePt::Affine(xr, yr) = r_pt else {
                continue;
            };
            if yr == 0 || pts.iter().any(|&pt| pt == r_pt || pt == curve.neg(r_pt)) {
                continue;
            }
            let _ = xr;
            return Some((pts, r_pt));
        }
    }
    None
}

fn arg(name: &str, default: &str) -> String {
    let args: Vec<String> = std::env::args().collect();
    args.iter()
        .position(|a| a == name)
        .and_then(|i| args.get(i + 1).cloned())
        .unwrap_or_else(|| default.to_string())
}

fn flag(name: &str) -> bool {
    std::env::args().any(|a| a == name)
}

fn main() {
    let m: usize = arg("--m", "8").parse().expect("--m");
    let t: usize = arg("--t", "2").parse().expect("--t");
    let p: u64 = arg("--p", "12289").parse().expect("--p");
    let max_degree: u32 = arg("--max-degree", "16").parse().expect("--max-degree");
    let budget_s: u64 = arg("--budget-s", "900").parse().expect("--budget-s");
    let unsat = flag("--unsat");

    let topo = PkmTopology::BalS4x2_4Plus4RootSlope;
    assert!(topo.supports_m(m), "topology does not support m = {m}");

    let curve = RootSlopeCurve::new(p, p - 3, 5);
    assert!(curve.disc_ok(), "singular curve");

    // a coset shift whose Kummer coset lifts to curve points
    let (g, pts, r_pt) = (2..p)
        .find_map(|cand| {
            let v_set = kummer_coset(p, t, cand);
            let lifted = v_set
                .iter()
                .filter(|&&x| !curve.lifts(x).is_empty())
                .count();
            if lifted < 4 {
                return None;
            }
            plant_spine_tuple(&curve, &v_set, m).map(|(pts, r)| (cand, pts, r))
        })
        .expect("a Kummer coset carrying a plantable spine tuple");
    let v_set = kummer_coset(p, t, g);
    let CurvePt::Affine(xr, yr) = r_pt else {
        unreachable!()
    };

    let built = build_pkm_r2_system(topo, m, t, &curve, g, xr, yr);
    let (pvec, _) = compute_planted_witness_vectors(topo, &curve, t, g, &pts, r_pt, None)
        .expect("planted witness vectors");
    let witness_ok = built
        .polys
        .iter()
        .all(|f| built.ring.eval(f, &pvec) == 0);
    assert!(
        witness_ok,
        "the (3+1)+(3+1) spine does not vanish on its own planted witness"
    );

    // For the UNSAT arm, retarget to a point with no planted decomposition.
    let (sys, arm) = if unsat {
        let (x2, y2) = (0..p)
            .find_map(|x| {
                curve
                    .lifts(x)
                    .into_iter()
                    .find(|&q| matches!(q, CurvePt::Affine(_, yy) if yy != 0))
                    .filter(|&q| !v_set.contains(&x) && q != r_pt)
                    .map(|q| match q {
                        CurvePt::Affine(a, b) => (a, b),
                        CurvePt::Infinity => unreachable!(),
                    })
            })
            .expect("an off-coset target");
        (build_pkm_r2_system(topo, m, t, &curve, g, x2, y2), "unsat")
    } else {
        (built, "planted")
    };

    let opts = TowerF4Options {
        max_degree,
        deadline: Some(Instant::now() + Duration::from_secs(budget_s)),
        ..TowerF4Options::new(max_degree)
    };
    let t0 = Instant::now();
    let rep = f4_tower(&sys.polys, &sys.ring, &opts);
    let wall = t0.elapsed().as_secs_f64();

    println!(
        "{{\"topology\":\"{}\",\"m\":{},\"t\":{},\"p\":{},\"arm\":\"{}\",\
\"witness_vanishes\":{},\"n_free\":{},\"n_polys\":{},\
\"solving_degree_max\":{},\"degree_reached\":{},\"last_productive_degree\":{},\
\"max_rows\":{},\"max_cols\":{},\"max_cols_to_solution\":{},\"max_nnz\":{},\
\"max_dense_entries\":{},\"muladds\":{},\"inconsistent\":{},\"timed_out\":{},\
\"oversize\":{},\"f4_ms\":{:.1},\"wall_s\":{:.1}}}",
        topo.name(),
        m,
        t,
        p,
        arm,
        witness_ok,
        sys.ring.n_free,
        sys.polys.len(),
        rep.solving_degree_max,
        rep.degree_reached,
        rep.last_productive_degree,
        rep.max_rows,
        rep.max_cols,
        rep.max_cols_to_solution,
        rep.max_nnz,
        rep.max_dense_entries,
        rep.muladds,
        rep.inconsistent,
        rep.timed_out,
        rep.oversize,
        rep.ms,
        wall
    );
}
