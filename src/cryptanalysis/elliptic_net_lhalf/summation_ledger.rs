// The arms are generic over `Field`; at `Fp` the `.clone()` calls that a
// non-`Copy` field needs trip `clippy::clone_on_copy`.
#![allow(clippy::clone_on_copy)]

//! Cost ledger for the summation-polynomial relation predicate (#8527).
//!
//! Question: as a relation generator for index calculus, does the elliptic-net
//! mode have a cost advantage? The mode's own note says the verdict costs
//! `2^(m-1)` determinants of size `m` "against as many additions for the sign
//! sums", but never measured it. This ledger measures it, in multiplications
//! and inversions of `F_p` counted by [`Counted`], plus the structural count of
//! group additions (or net-value calls), on identical tuples.
//!
//! Four arms decide the same predicate — "some sign vector gives
//! `sum_i v_i P_i = O`", i.e. `S_m(x) = 0` — on pre-lifted points with
//! pairwise distinct abscissae:
//!
//! - `sign-sum`: the sign sums by the group law, early exit at the first `O`
//!   (the oracle the mode's tests use);
//! - `net-verdict`: the mode's sign-class loop of [`net_value`] determinants,
//!   early exit at the first zero — the verdict of `relation` without its
//!   per-call lift;
//! - `net-product`: the full product of [`net_value`] over every sign class
//!   (no early exit) — the cost of `S_m` as a value through the mode;
//! - `split-match`: the classical meet-in-the-middle verdict: split the `m`
//!   points into groups of `a = ceil(m/2)` and `b = m - a`, enumerate the
//!   `2^(a-1)` and `2^(b-1)` partial-sum classes, and declare `S_m = 0` when
//!   an abscissa of one group equals an abscissa of the other
//!   (`x(R) = x(R')` iff `R' = +-R`). This is the classical zero-set test of
//!   `S_m` without evaluating the polynomial: `S_3 = (x1-x2)^2 (x3-r1)(x3-r2)`
//!   and `S_4 = Res_y(S_3(x1,x2,y), S_3(x3,x4,y))` factor that way.
//!
//! A fifth arm, `recurrence`, measures the Stange-recurrence evaluation route
//! of #8504 §4: every sign-class net value through Stange's identity
//! `W_t W_{c_i} = (x(R_v) - x(R_u)) W_u^2 W_v^2` over the `2^m`-subset-sum
//! lattice, with the sigma-normalization's closed-form seeds (`1` for every
//! weight-at-most-two indicator) as the `O(1)` pairings. It evaluates every
//! class, so it is the comparison for `net-product`, not for the early-exit
//! verdicts; its zero set is still controlled against the group law. The
//! recurrence route is the one the theta/sphere summation of the `L[1/2]`
//! preprint would use, so measuring it prices that route too.
//!
//! Lifts are excluded from every arm and measured once per abscissa as setup.
//! Verdicts are required to agree on every tuple before counts are compared;
//! every witness is re-checked by the group law, and the two early-exit arms
//! must exit at the same sign class. Tuples are a deterministic enumeration
//! over the fixtures (all ordered distinct tuples of the first five lifting
//! abscissae) plus planted satisfiable tuples from the fixed seed
//! [`LEDGER_SEED`]; there is no other random stream.
//!
//! Tests whose name contains `_ledger_` print cost tables and assert only
//! equality of outputs; the slow one is opt-in (`--ignored`).

use super::curve::{Curve, Point};
use super::field::{reset_ops, take_ops, Counted, Field, Fp, OpCounts};
use super::summation::{lift, net_value};

/// Fixed seed of the planted-tuple sampler.
const LEDGER_SEED: u64 = 0x5E66_1D01;

/// xorshift64; deterministic and dependency-free, as in `fast_tests`.
struct Rng(u64);

impl Rng {
    fn new(seed: u64) -> Self {
        Rng(seed | 1)
    }
    fn next(&mut self) -> u64 {
        let mut x = self.0;
        x ^= x << 13;
        x ^= x >> 7;
        x ^= x << 17;
        self.0 = x;
        x
    }
}

// ---------------------------------------------------------------------------
// Fixtures: the same short Weierstrass curves as the mode's tests.
// ---------------------------------------------------------------------------

struct Fixture {
    p: u64,
    a: i64,
    b: i64,
    c: Curve<Fp>,
    /// For each abscissa with a point: the abscissa and all its ordinates.
    lifting: Vec<(Fp, Vec<Fp>)>,
    /// Abscissae with no point.
    pointless: Vec<Fp>,
}

fn fixtures() -> Vec<Fixture> {
    let mut out = Vec::new();
    for p in [47u64, 61, 71, 101] {
        for (a, b) in [(1i64, 2i64), (3, 5), (2, 7), (5, 1)] {
            let mk = |n: i64| Fp::new(p, (n as i128).rem_euclid(p as i128) as u64);
            if let Some(c) = Curve::new([mk(0), mk(0), mk(0), mk(a), mk(b)]) {
                out.push(Fixture {
                    p,
                    a,
                    b,
                    c,
                    lifting: Vec::new(),
                    pointless: Vec::new(),
                });
            }
        }
    }
    for f in out.iter_mut() {
        for x in 0..f.p {
            let x = Fp::new(f.p, x);
            match lift(&f.c, &x, &|z: &Fp| z.sqrt()) {
                Some((_, y1)) => {
                    let y2 = f.c.neg(&Some((x.clone(), y1.clone()))).expect("affine").1;
                    let mut ys = vec![y1];
                    if y2 != ys[0] {
                        ys.push(y2);
                    }
                    f.lifting.push((x, ys));
                }
                None => f.pointless.push(x),
            }
        }
    }
    out
}

fn counted_curve(curve: &Curve<Fp>) -> Curve<Counted<Fp>> {
    let zero = Counted(curve.a1.zero());
    Curve::new([
        zero.zero(),
        zero.zero(),
        zero.zero(),
        zero.of_i64(curve.a4.to_i64().unwrap()),
        zero.of_i64(curve.a6.to_i64().unwrap()),
    ])
    .unwrap()
}

fn counted(pt: &(Fp, Fp)) -> (Counted<Fp>, Counted<Fp>) {
    (Counted(pt.0.clone()), Counted(pt.1.clone()))
}

/// Points with `Z != 0`, one per abscissa, at most `n`.
fn base_points(f: &Fixture, n: usize) -> Vec<(Fp, Fp)> {
    f.lifting
        .iter()
        .filter(|(x, ys)| !f.c.zval(x, &ys[0]).is_zero())
        .take(n)
        .map(|(x, ys)| (x.clone(), ys[0].clone()))
        .collect()
}

// ---------------------------------------------------------------------------
// The arms. All take pre-lifted points with pairwise distinct abscissae.
// ---------------------------------------------------------------------------

/// The sign vector modulo overall sign: `v_0 = 1`, the other signs by `mask`.
/// Mirrors the mode's private `sign_classes`.
fn sign_classes(m: usize, mask: u64) -> Vec<i64> {
    (0..m)
        .map(|i| {
            if i == 0 || (mask >> (i - 1)) & 1 == 0 {
                1
            } else {
                -1
            }
        })
        .collect()
}

/// `Satisfiable` at sign-class `mask`, or `Unsat`. The class order is the
/// mode's, so early exits are comparable across arms.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
enum Verdict {
    Sat(u64),
    Unsat,
}

/// The group-law sum of the signed points, if it is `O`.
fn signed_sum<F: Field>(c: &Curve<F>, pts: &[(F, F)], v: &[i64]) -> Point<F> {
    // v_0 = +1 in the ledger's convention; start at P_0.
    let mut acc: Point<F> = Some(pts[0].clone());
    for i in 1..pts.len() {
        let signed = if v[i] == 1 {
            Some(pts[i].clone())
        } else {
            c.neg(&Some(pts[i].clone()))
        };
        acc = c.add(&acc, &signed);
    }
    acc
}

/// Arm A: the sign sums by the group law, early exit at the first `O`.
/// Returns the verdict and the number of group additions performed.
fn arm_sign_sum(c: &Curve<Counted<Fp>>, pts: &[(Counted<Fp>, Counted<Fp>)]) -> (Verdict, u64) {
    let m = pts.len();
    let mut adds = 0u64;
    for mask in 0..(1u64 << (m - 1)) {
        let v = sign_classes(m, mask);
        let acc = signed_sum(c, pts, &v);
        adds += (m - 1) as u64;
        if acc.is_none() {
            return (Verdict::Sat(mask), adds);
        }
    }
    (Verdict::Unsat, adds)
}

/// Arm B: the mode's determinant verdict, early exit at the first zero net
/// value. Returns the verdict and the number of `net_value` calls.
fn arm_net_verdict(c: &Curve<Counted<Fp>>, pts: &[(Counted<Fp>, Counted<Fp>)]) -> (Verdict, u64) {
    let m = pts.len();
    let mut calls = 0u64;
    for mask in 0..(1u64 << (m - 1)) {
        let v = sign_classes(m, mask);
        calls += 1;
        if net_value(c, pts, &v).is_some_and(|w| w.is_zero()) {
            return (Verdict::Sat(mask), calls);
        }
    }
    (Verdict::Unsat, calls)
}

/// Arm C: the full product of the net values over every sign class, no early
/// exit; zero exactly when `S_m` is. Returns whether the product vanishes and
/// the number of `net_value` calls.
fn arm_net_product(c: &Curve<Counted<Fp>>, pts: &[(Counted<Fp>, Counted<Fp>)]) -> (bool, u64) {
    let m = pts.len();
    let mut product = c.a1.one();
    let mut calls = 0u64;
    for mask in 0..(1u64 << (m - 1)) {
        let v = sign_classes(m, mask);
        calls += 1;
        product = product.mul(&net_value(c, pts, &v).expect("distinct abscissae"));
    }
    (product.is_zero(), calls)
}

/// Arm D: the classical meet-in-the-middle verdict. Splits the points into
/// groups of `a = ceil(m/2)` and `b = m - a`, enumerates the partial-sum
/// classes of each (the first sign of a group fixed to `+1`, the rest free),
/// and declares `S_m = 0` when a partial sum of one group meets a partial sum
/// of the other (`x(R) = x(R')` iff `R' = +-R`, and then the total sums to `O`
/// with the right group's signs flipped when `R = R'`, kept when `R = -R'`).
/// A class whose sum is `O` has no abscissa and cannot match; with distinct
/// abscissae that never happens for a group of size one or two, and for
/// larger groups the skip is the correct verdict anyway. Returns the verdict,
/// the group additions, the comparisons, and the reconstructed witness sign
/// vector of a match.
fn arm_split_match(
    c: &Curve<Counted<Fp>>,
    pts: &[(Counted<Fp>, Counted<Fp>)],
) -> (Verdict, u64, u64, Option<Vec<i64>>) {
    let m = pts.len();
    let a = m.div_ceil(2);
    let classes =
        |group: &[(Counted<Fp>, Counted<Fp>)]| -> (Vec<(Point<Counted<Fp>>, Vec<i64>)>, u64) {
            let k = group.len();
            let mut xs: Vec<(Point<Counted<Fp>>, Vec<i64>)> = Vec::new();
            let mut adds = 0u64;
            for mask in 0..(1u64 << k.saturating_sub(1)) {
                let v = sign_classes(k, mask);
                let acc = signed_sum(c, group, &v);
                adds += k.saturating_sub(1) as u64;
                if let Some(pt) = acc {
                    xs.push((Some(pt), v));
                }
            }
            (xs, adds)
        };
    let (xs_left, adds_left) = classes(&pts[..a]);
    let (xs_right, adds_right) = classes(&pts[a..]);
    let adds = adds_left + adds_right;
    let mut comparisons = 0u64;
    for (xl, pl) in &xs_left {
        for (xr, pr) in &xs_right {
            comparisons += 1;
            let (Some((lx, _)), Some((rx, _))) = (xl, xr) else {
                continue;
            };
            if lx != rx {
                continue;
            }
            // Same abscissa: the points are equal or opposite; resolve which.
            // opp = -R_R; the witness needs R_R' = -R_L, so:
            //   xl == opp (R_L = -R_R): keep the right pattern, R_R' = R_R = -R_L.
            //   xl == xr  (R_L =  R_R): flip the right pattern,  R_R' = -R_R = -R_L.
            let opp = xr.as_ref().and_then(|p| c.neg(&Some(p.clone())));
            let flip = if xl == &opp {
                false
            } else if xl == xr {
                true
            } else {
                continue; // neither: cannot happen for two roots of one quadratic.
            };
            let mut v = pl.clone();
            let right: Vec<i64> = if flip {
                pr.iter().map(|&s| -s).collect()
            } else {
                pr.clone()
            };
            v.extend_from_slice(&right);
            debug_assert_eq!(v.len(), m);
            debug_assert_eq!(v[0], 1);
            return (Verdict::Sat(0), adds, comparisons, Some(v));
        }
    }
    (Verdict::Unsat, adds, comparisons, None)
}

// ---------------------------------------------------------------------------
// Planted satisfiable tuples.
// ---------------------------------------------------------------------------

/// A tuple with a known witness: pick `m - 1` base points `Q_1..Q_{m-1}`, a
/// witness sign vector `w` (`w_0 = +1`), and set the last point to
/// `P_m = -w_m (w_1 Q_1 + ... + w_{m-1} Q_{m-1})`, so `sum_i w_i P_i = O`.
/// For `m = 2` every satisfiable tuple has equal abscissae, so none is
/// planted; the caller skips the planted class at `m = 2`.
fn plant_tuples(
    c: &Curve<Fp>,
    base: &[(Fp, Fp)],
    m: usize,
    rng: &mut Rng,
    count: usize,
) -> Vec<Vec<(Fp, Fp)>> {
    let mut out = Vec::new();
    let mut guard = 0usize;
    while out.len() < count && guard < 1000 {
        guard += 1;
        if base.len() < m {
            break;
        }
        // Choose m - 1 distinct base points (partial Fisher-Yates).
        let mut idx: Vec<usize> = (0..base.len()).collect();
        for t in 1..m - 1 {
            let j = t + (rng.next() as usize) % (idx.len() - t);
            idx.swap(t, j);
        }
        let qs: Vec<(Fp, Fp)> = idx[..m - 1].iter().map(|&i| base[i].clone()).collect();
        // A witness mask with w_0 = +1.
        let w = sign_classes(m, rng.next() >> 32);
        let s = signed_sum(c, &qs, &w[..m - 1].to_vec());
        let last = match s {
            None => continue, // the first m-1 points already sum to O
            Some(p) => p,
        };
        let p_m = if w[m - 1] == 1 {
            c.neg(&Some(last.clone())).expect("affine")
        } else {
            last.clone()
        };
        let x_m = p_m.0.clone();
        // Require pairwise distinct abscissae, as every arm assumes.
        if qs.iter().any(|q| q.0 == x_m) {
            continue;
        }
        let mut tuple: Vec<(Fp, Fp)> = qs;
        tuple.push(p_m);
        out.push(tuple);
    }
    out
}

// ---------------------------------------------------------------------------
// Measurement.
// ---------------------------------------------------------------------------

#[derive(Default, Clone, Copy)]
struct ArmAcc {
    mul: u64,
    inv: u64,
    structural: u64,
    /// Sum of the early-exit class positions of satisfiable tuples.
    exit_positions: u64,
}

impl ArmAcc {
    fn add_ops(&mut self, ops: &OpCounts, structural: u64) {
        self.mul += ops.mul;
        self.inv += ops.inv;
        self.structural += structural;
    }
    fn weighted(&self) -> f64 {
        self.mul as f64 + 20.0 * self.inv as f64
    }
}

/// Tuples and satisfiable counts per arm, split by verdict class.
#[derive(Default)]
struct ClassAcc {
    unsat: (u64, ArmAcc),
    sat: (u64, ArmAcc),
}

const ARM_NAMES: [&str; 5] = [
    "sign-sum",
    "net-verdict",
    "net-product",
    "split-match",
    "recurrence",
];

fn ledger_header() {
    println!();
    println!(
        "| curve | m | arm | class | tuples | mul | inv | adds/calls | mul + 20 inv | per tuple |"
    );
    println!("|:--|:--|:--|:--|--:|--:|--:|--:|--:|--:|");
}

fn ledger_row(curve: &str, m: usize, arm: &str, class: &str, n: u64, acc: &ArmAcc) {
    let per = if n > 0 {
        acc.weighted() / n as f64
    } else {
        0.0
    };
    println!(
        "| {curve} | {m} | {arm} | {class} | {n} | {} | {} | {} | {:.0} | {:.1} |",
        acc.mul,
        acc.inv,
        acc.structural,
        acc.weighted(),
        per
    );
}

/// One tuple through all four arms, with the agreement controls.
fn measure_one(
    cc: &Curve<Counted<Fp>>,
    f: &Fixture,
    pts: &[(Counted<Fp>, Counted<Fp>)],
    cls: &mut [ClassAcc; 5],
) {
    let m = pts.len();
    let sat: bool;
    let va: Verdict;

    // Classify with the group law (uncounted; arm A is the oracle).
    {
        let pts_fp: Vec<(Fp, Fp)> = pts
            .iter()
            .map(|p| (p.0 .0.clone(), p.1 .0.clone()))
            .collect();
        let c_fp = &f.c;
        let mut verdict = Verdict::Unsat;
        for mask in 0..(1u64 << (m - 1)) {
            let v = sign_classes(m, mask);
            if signed_sum(c_fp, &pts_fp, &v).is_none() {
                verdict = Verdict::Sat(mask);
                break;
            }
        }
        va = verdict;
        sat = matches!(va, Verdict::Sat(_));
    }

    // Arm A: sign-sum (counted).
    reset_ops();
    let (va2, adds_a) = arm_sign_sum(cc, pts);
    let slot_a = if sat {
        &mut cls[0].sat
    } else {
        &mut cls[0].unsat
    };
    slot_a.0 += 1;
    slot_a.1.add_ops(&take_ops(), adds_a);
    if let Verdict::Sat(mask) = va2 {
        slot_a.1.exit_positions += mask;
    }
    assert_eq!(va2, va, "sign-sum disagrees with the classification");

    // Arm B: net verdict (counted).
    reset_ops();
    let (vb, calls_b) = arm_net_verdict(cc, pts);
    let slot_b = if sat {
        &mut cls[1].sat
    } else {
        &mut cls[1].unsat
    };
    slot_b.0 += 1;
    slot_b.1.add_ops(&take_ops(), calls_b);
    if let Verdict::Sat(mask) = vb {
        slot_b.1.exit_positions += mask;
    }
    // The two early-exit arms iterate the same class order with the same
    // criterion: the first satisfiable class must be the same.
    assert_eq!(vb, va, "net verdict disagrees with the group law");

    // Arm C: net product (counted).
    reset_ops();
    let (zc, calls_c) = arm_net_product(cc, pts);
    let slot_c = if sat {
        &mut cls[2].sat
    } else {
        &mut cls[2].unsat
    };
    slot_c.0 += 1;
    slot_c.1.add_ops(&take_ops(), calls_c);
    assert_eq!(
        zc, sat,
        "net product vanishing disagrees with the group law"
    );

    // Arm D: split-match (counted).
    reset_ops();
    let (vd, adds_d, cmp_d, witness) = arm_split_match(cc, pts);
    let slot_d = if sat {
        &mut cls[3].sat
    } else {
        &mut cls[3].unsat
    };
    slot_d.0 += 1;
    slot_d.1.add_ops(&take_ops(), adds_d + cmp_d);
    assert_eq!(
        matches!(vd, Verdict::Sat(_)),
        sat,
        "split-match disagrees with the group law"
    );
    if let Some(v) = witness {
        // The reconstructed witness must really sum to O.
        reset_ops();
        assert!(
            signed_sum(cc, pts, &v).is_none(),
            "split-match witness does not sum to O: {v:?}"
        );
        let _ = take_ops();
    }

    // Arm E: recurrence net-value evaluation (counted). It evaluates every
    // class, so it is the comparison for arm C (the determinant product),
    // not for the early-exit verdicts. Its values are controlled against the
    // determinants by summation_ledger_recurrence_matches_determinants.
    reset_ops();
    let (values_e, adds_e, _fallbacks) = arm_recurrence_values(cc, pts);
    let slot_e = if sat {
        &mut cls[4].sat
    } else {
        &mut cls[4].unsat
    };
    slot_e.0 += 1;
    slot_e.1.add_ops(&take_ops(), adds_e);
    assert!(
        values_e.iter().any(|w| w.is_zero()) == sat,
        "recurrence zero set disagrees with the group law"
    );

    // Arm A's witness, re-checked independently of the accumulation.
    if let Verdict::Sat(mask) = va {
        let v = sign_classes(m, mask);
        reset_ops();
        let pts_fp: Vec<(Fp, Fp)> = pts
            .iter()
            .map(|p| (p.0 .0.clone(), p.1 .0.clone()))
            .collect();
        assert!(
            signed_sum(&f.c, &pts_fp, &v).is_none(),
            "group-law witness does not sum to O: {v:?}"
        );
        let _ = take_ops();
    }
}

fn run_ledger(curves: usize, cap_unsat: Option<usize>) -> (u64, u64) {
    let mut rng = Rng::new(LEDGER_SEED);
    let mut total_tuples = 0u64;
    let mut total_sat = 0u64;
    ledger_header();
    for f in fixtures().into_iter().take(curves) {
        let cc = counted_curve(&f.c);
        let base = base_points(&f, 5);
        let base_c: Vec<(Counted<Fp>, Counted<Fp>)> = base.iter().map(counted).collect();
        for m in 2..=5usize {
            let mut cls = std::array::from_fn(|_| ClassAcc::default());
            // Every ordered tuple of distinct base points.
            let mut tuples: Vec<Vec<(Counted<Fp>, Counted<Fp>)>> = Vec::new();
            let mut idx = vec![0usize; m];
            loop {
                let distinct = idx.iter().enumerate().all(|(k, &i)| !idx[..k].contains(&i));
                if distinct {
                    tuples.push(idx.iter().map(|&i| base_c[i].clone()).collect());
                }
                // Odometer over [0, base.len())^m.
                let mut k = 0;
                loop {
                    if k == m {
                        break;
                    }
                    idx[k] += 1;
                    if idx[k] < base_c.len() {
                        break;
                    }
                    idx[k] = 0;
                    k += 1;
                }
                if k == m {
                    break;
                }
            }
            if let Some(cap) = cap_unsat {
                tuples.truncate(cap);
            }
            // Planted satisfiable tuples (m >= 3 only: at m = 2 every
            // satisfiable tuple has equal abscissae).
            if m >= 3 {
                for t in plant_tuples(&f.c, &base, m, &mut rng, 8) {
                    tuples.push(t.iter().map(counted).collect());
                    total_sat += 1;
                }
            }
            for pts in &tuples {
                measure_one(&cc, &f, pts, &mut cls);
                total_tuples += 1;
            }
            for (i, a) in cls.iter().enumerate() {
                if a.unsat.0 > 0 {
                    ledger_row(
                        &format!("F{}({},{})", f.p, f.a, f.b),
                        m,
                        ARM_NAMES[i],
                        "unsat",
                        a.unsat.0,
                        &a.unsat.1,
                    );
                }
                if a.sat.0 > 0 {
                    ledger_row(
                        &format!("F{}({},{})", f.p, f.a, f.b),
                        m,
                        ARM_NAMES[i],
                        "sat",
                        a.sat.0,
                        &a.sat.1,
                    );
                }
            }
            if m == 2 {
                println!(
                    "| F{}({},{}) | 2 | note | with distinct abscissae S_2 = x_1 - x_2 never vanishes; no satisfiable tuple exists",
                    f.p, f.a, f.b
                );
            }
        }
    }
    (total_tuples, total_sat)
}

#[test]
fn summation_ledger_smoke() {
    // Two curves, small tuples: the same agreements the full ledger asserts.
    let (tuples, _sat) = run_ledger(2, Some(6));
    println!("smoke: {tuples} tuples decided by four agreeing arms");
    assert!(
        tuples >= 2 * (6 + 6 + 6 + 6 + 16),
        "smoke ran too few tuples"
    );
}

#[test]
#[ignore]
fn summation_ledger_full() {
    // The research ledger: every fixture curve, every ordered distinct tuple
    // of the first five lifting abscissae, m = 2..5, plus planted witnesses.
    let (tuples, sat) = run_ledger(fixtures().len(), None);
    println!("full: {tuples} tuples, {sat} planted satisfiable");
    assert!(tuples > 1000);
}

/// The lift setup, measured once per abscissa: a Tonelli-Shanks square root
/// and the lift of [`summation`]. Excluded from every arm; reported here so
/// the setup is on the record.
#[test]
#[ignore]
fn summation_ledger_lift_setup() {
    let f = &fixtures()[0];
    let cc = counted_curve(&f.c);
    let base = base_points(f, 5);
    let mut mul = 0u64;
    let mut inv = 0u64;
    for (x, _) in &base {
        let xc = Counted(x.clone());
        reset_ops();
        let _pt = lift(&cc, &xc, &|z: &Counted<Fp>| z.0.sqrt().map(Counted)).expect("lifting");
        let ops = take_ops();
        mul += ops.mul;
        inv += ops.inv;
    }
    println!(
        "lift setup: mul {mul}, inv {inv} over {} abscissae (F{} fixture)",
        base.len(),
        f.p
    );
}

/// Empirical verification of Stange's recurrence identity and the small-index
/// net values, in the mode's normalization, against `net_value` and the group
/// law. This is the foundation of the recurrence evaluation arm: it checks
/// which indices are closed-form and that the identity holds as the #8504
/// note states it.
#[test]
fn summation_ledger_recurrence_identities() {
    let f = &fixtures()[0];
    let c = &f.c;
    let base = base_points(f, 3);
    let (x1, y1) = &base[0];
    let (x2, y2) = &base[1];
    let (x3, y3) = &base[2];

    // Small-index values on the rank-2 net (P1, P2).
    let pts2 = [(x1.clone(), y1.clone()), (x2.clone(), y2.clone())];
    println!("rank-2 net values (F{}, a={}, b={}):", f.p, f.a, f.b);
    println!("  W_(1,0)  = {:?}", net_value(c, &pts2, &[1, 0]));
    println!("  W_(0,1)  = {:?}", net_value(c, &pts2, &[0, 1]));
    println!("  W_(1,1)  = {:?}", net_value(c, &pts2, &[1, 1]));
    println!("  W_(1,-1) = {:?}", net_value(c, &pts2, &[1, -1]));
    println!("  x1 - x2  = {:?}", x1.sub(x2));
    println!("  x2 - x1  = {:?}", x2.sub(x1));

    // Rank-3 sign classes and weight-indicators.
    let pts3 = [
        (x1.clone(), y1.clone()),
        (x2.clone(), y2.clone()),
        (x3.clone(), y3.clone()),
    ];
    let w = |v: &[i64]| net_value(c, &pts3, v).expect("net value");
    println!("rank-3 net values:");
    for v in [
        [1i64, 1, 1],
        [1, 1, -1],
        [1, -1, 1],
        [1, -1, -1],
        [1, 1, 0],
        [1, 0, 1],
        [0, 1, 1],
        [1, 0, 0],
        [0, 1, 0],
        [0, 0, 1],
    ] {
        println!("  W_{:?} = {:?}", v, w(&v));
    }

    // Stange's identity: W_{u+v} W_{u-v} = (x(R_v) - x(R_u)) W_u^2 W_v^2,
    // with R_u = sum u_i P_i by the group law. Three pairings of the
    // all-ones transversal with the sign classes, as in the #8504 note.
    let r = |u: &[i64]| -> (Fp, Fp) {
        let mut acc: Point<Fp> = None;
        for (i, &k) in u.iter().enumerate() {
            if k != 0 {
                let p = c.mul(k, &Some(base[i].clone()));
                acc = c.add(&acc, &p);
            }
        }
        acc.expect("affine for these indices")
    };
    let check = |name: &str, u: [i64; 3], v: [i64; 3]| {
        let uv: Vec<i64> = u.iter().zip(v).map(|(a, b)| a + b).collect();
        let umv: Vec<i64> = u.iter().zip(v).map(|(a, b)| a - b).collect();
        let lhs = w(&uv).mul(&w(&umv));
        let ru = r(&u);
        let rv = r(&v);
        let rhs = rv.0.sub(&ru.0).mul(&w(&u).square()).mul(&w(&v).square());
        println!("  {name}: W_{uv:?}*W_{umv:?} = {lhs:?}   (x(R_v)-x(R_u))*W_u^2*W_v^2 = {rhs:?}");
        assert_eq!(lhs, rhs, "Stange identity {name}");
    };
    println!("Stange identities:");
    check("u=(1,1,0) v=(0,0,1)", [1, 1, 0], [0, 0, 1]);
    check("u=(1,0,0) v=(0,1,1)", [1, 0, 0], [0, 1, 1]);
    check("u=(1,0,1) v=(0,1,0)", [1, 0, 1], [0, 1, 0]);
}

/// Arm E: recurrence net-value evaluation, the route of #8504 §4 ("nets
/// evaluate `S_m` at given points in `O(m)` field operations through the
/// recurrence"). For every sign class it computes the net value through
/// Stange's identity, given the subset-sum lattice:
///
/// ```text
/// W_t * W_{c_i} = (x(R_v) - x(R_u)) * W_u^2 * W_v^2
/// ```
///
/// where `t` is the all-plus transversal, `u_i`/`v_i` are the plus/minus
/// position indicators of class `c_i` (so `u_i + v_i = t` and `u_i - v_i = c_i`),
/// `R_u`/`R_v` are the subset sums of the base points (a dynamic program over
/// all `2^m` subsets, one group addition each), and `W_u`/`W_v` are the
/// small-index net values via [`net_value`] — closed-form `1` for weight at
/// most two in this normalization, a small determinant otherwise. A degenerate
/// pairing (`R_u = O` or `R_v = O`, where `x(R)` is a pole) falls back to
/// `net_value` for that class. Returns the per-class values in the mode's
/// class order (`mask = 0` is the transversal), the group additions, and the
/// fallback count.
fn arm_recurrence_values(
    c: &Curve<Counted<Fp>>,
    pts: &[(Counted<Fp>, Counted<Fp>)],
) -> (Vec<Counted<Fp>>, u64, u64) {
    let m = pts.len();
    // 1. Subset-sum lattice: sums[a] is the sum of the base points in the
    //    subset a, built by adding the lowest set bit. None is the identity.
    let mut sums: Vec<Point<Counted<Fp>>> = vec![None; 1usize << m];
    let mut adds = 0u64;
    for a in 1..(1usize << m) {
        let bit = a.trailing_zeros();
        let prev = sums[a & !(1usize << bit)].clone();
        sums[a] = c.add(&prev, &Some(pts[bit as usize].clone()));
        adds += 1;
    }
    // 2. The transversal: one m x m determinant.
    let all_plus: Vec<i64> = vec![1; m];
    let w_t = net_value(c, pts, &all_plus).expect("transversal net value");
    if w_t.is_zero() {
        // The all-plus class sums to O: the identity is indeterminate (it
        // reads 0 = K_i for every i, since x(R_v) = x(R_u) throughout). Fall
        // back to the direct determinants for every class.
        let values: Vec<Counted<Fp>> = (0..(1u64 << (m - 1)))
            .map(|mask| net_value(c, pts, &sign_classes(m, mask)).expect("net value"))
            .collect();
        let fallbacks = 1u64 << (m - 1);
        return (values, adds, fallbacks);
    }
    // 3. Every class through the identity.
    let mut values: Vec<Counted<Fp>> = Vec::with_capacity(1usize << (m - 1));
    let mut fallbacks = 0u64;
    for mask in 0..(1u64 << (m - 1)) {
        if mask == 0 {
            values.push(w_t.clone());
            continue;
        }
        let cls = sign_classes(m, mask);
        let u: usize = cls
            .iter()
            .enumerate()
            .filter(|&(_, &s)| s == 1)
            .map(|(i, _)| 1usize << i)
            .sum();
        let v = ((1usize << m) - 1) & !u;
        let indicator =
            |bits: usize| -> Vec<i64> { (0..m).map(|i| ((bits >> i) & 1) as i64).collect() };
        // The sigma-normalization makes every weight-at-most-two indicator
        // closed-form 1 (checked across the fixtures by
        // summation_ledger_closed_form_seeds); only weight >= 3 needs a
        // determinant. That closed form is the O(1) the recurrence route is
        // credited with in #8504 §4.
        let wu = if u.count_ones() <= 2 {
            c.a1.one()
        } else {
            net_value(c, pts, &indicator(u)).expect("net value")
        };
        let wv = if v.count_ones() <= 2 {
            c.a1.one()
        } else {
            net_value(c, pts, &indicator(v)).expect("net value")
        };
        match (&sums[u], &sums[v]) {
            (Some((xru, _)), Some((xrv, _))) => {
                let k = xrv.sub(xru).mul(&wu.square()).mul(&wv.square());
                values.push(k.div(&w_t));
            }
            _ => {
                fallbacks += 1;
                values.push(net_value(c, pts, &cls).expect("fallback net value"));
            }
        }
    }
    (values, adds, fallbacks)
}

/// The recurrence evaluation must return exactly the determinant values: the
/// control for arm E, and the decision it implies must match the group law.
#[test]
fn summation_ledger_recurrence_matches_determinants() {
    let mut checked = 0u64;
    let mut fallbacks_total = 0u64;
    for f in fixtures().iter().take(4) {
        let cc = counted_curve(&f.c);
        let base = base_points(f, 5);
        let base_c: Vec<(Counted<Fp>, Counted<Fp>)> = base.iter().map(counted).collect();
        for m in 2..=5usize {
            let mut idx = vec![0usize; m];
            loop {
                let distinct = idx.iter().enumerate().all(|(k, &i)| !idx[..k].contains(&i));
                if distinct {
                    let pts: Vec<(Counted<Fp>, Counted<Fp>)> =
                        idx.iter().map(|&i| base_c[i].clone()).collect();
                    let (values, _adds, fallbacks) = arm_recurrence_values(&cc, &pts);
                    fallbacks_total += fallbacks;
                    // The values must equal the direct determinants, class by
                    // class, and the zero set must equal the group law.
                    let mut any_zero = false;
                    for mask in 0..(1u64 << (m - 1)) {
                        let cls = sign_classes(m, mask);
                        let direct = net_value(&cc, &pts, &cls).expect("net value");
                        assert_eq!(
                            values[mask as usize], direct,
                            "recurrence value disagrees with the determinant: p={} m={} mask={}",
                            f.p, m, mask
                        );
                        if direct.is_zero() {
                            any_zero = true;
                        }
                        // The group law is the oracle for the zero set.
                        let pts_fp: Vec<(Fp, Fp)> = pts
                            .iter()
                            .map(|p| (p.0 .0.clone(), p.1 .0.clone()))
                            .collect();
                        let gs = signed_sum(&f.c, &pts_fp, &cls);
                        assert_eq!(
                            direct.is_zero(),
                            gs.is_none(),
                            "determinant zero set disagrees with the group law: p={} m={}",
                            f.p,
                            m
                        );
                    }
                    let _ = any_zero;
                    checked += 1;
                }
                let mut k = 0;
                loop {
                    if k == m {
                        break;
                    }
                    idx[k] += 1;
                    if idx[k] < base_c.len() {
                        break;
                    }
                    idx[k] = 0;
                    k += 1;
                }
                if k == m {
                    break;
                }
            }
        }
    }
    println!(
        "recurrence evaluation checked against the determinants on {checked} tuples ({fallbacks_total} degenerate fallbacks)"
    );
    assert!(checked > 100);
}

/// The sigma-normalization's closed-form seeds: every non-negative indicator
/// of weight at most two is exactly 1, on every fixture curve. This is what
/// the recurrence route's O(1) pairings rely on; checked here so the shortcut
/// in `arm_recurrence_values` cannot silently go wrong.
#[test]
fn summation_ledger_closed_form_seeds() {
    let mut checked = 0u64;
    for f in fixtures() {
        let base = base_points(&f, 3);
        if base.len() < 3 {
            continue;
        }
        // Rank 2 on the first two points.
        let pts2 = [
            (base[0].0.clone(), base[0].1.clone()),
            (base[1].0.clone(), base[1].1.clone()),
        ];
        for v in [[1i64, 0], [0, 1], [1, 1]] {
            let w = net_value(&f.c, &pts2, &v).expect("net value");
            assert_eq!(
                w,
                f.c.a1.one(),
                "closed-form seed failed: p={} v={:?}",
                f.p,
                v
            );
            checked += 1;
        }
        // Rank 3 on the first three points.
        let pts3 = [
            (base[0].0.clone(), base[0].1.clone()),
            (base[1].0.clone(), base[1].1.clone()),
            (base[2].0.clone(), base[2].1.clone()),
        ];
        for v in [
            [1i64, 0, 0],
            [0, 1, 0],
            [0, 0, 1],
            [1, 1, 0],
            [1, 0, 1],
            [0, 1, 1],
        ] {
            let w = net_value(&f.c, &pts3, &v).expect("net value");
            assert_eq!(
                w,
                f.c.a1.one(),
                "closed-form seed failed: p={} v={:?}",
                f.p,
                v
            );
            checked += 1;
        }
    }
    println!("closed-form seeds (weight <= 2 indicators = 1) checked {checked} times");
    assert!(checked >= 16 * 9);
}
