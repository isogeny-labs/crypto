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

const ARM_NAMES: [&str; 4] = ["sign-sum", "net-verdict", "net-product", "split-match"];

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
    cls: &mut [ClassAcc; 4],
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
