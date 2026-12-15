//! Canonical embedding of the Route-B trigonal output C' (Donagi-Livne §6).
//!
//! Each candidate pairing produces a genus-3 curve C' as the degree-4 cover
//! `F(t,Z) = 0` over the tower `F_{47^28}` (routeb_canonical.rs
//! `TrigonalModel.equation`, cleared to a primitive polynomial). The cover
//! does NOT homogenize to a plane quartic (recon: bidegree [48,48,48,0,48],
//! commit 1c0308430f), so the compatible-pairing discriminator needs the
//! genus-3 CANONICAL EMBEDDING of the cover:
//!
//!   1. holomorphic differentials  ω = P(t,Z)·dt / F_Z,  F_Z = ∂F/∂Z,
//!      a 3-dimensional space of numerators P (vanishing conditions at the
//!      8 finite branch points and over t=∞ / Z=∞);
//!   2. the canonical map  [ω1:ω2:ω3] = [P1:P2:P3]  (the dt/F_Z factor cancels
//!      projectively);
//!   3. elimination of (t,Z) to the image plane quartic G(X0,X1,X2)=0.
//!
//! The image plane quartic is then handed to model.rs::descend (Hilbert-90) and
//! count.rs::count_quartic_fibre; the compatible pairing is the unique one
//! whose descended quartic matches the frozen [41,2267,103469] / #Jac=90523
//! (equivalently BuiltX.g).
//!
//! Status: scaffolding. The holomorphic-differential linear system is the open
//! piece (see the module tests). All arithmetic is exact in the tower.

use crate::ff::Field;
use crate::model::Poly;
use crate::poly::{poly_eval, poly_mul, trim};
use crate::routeb_canonical::TrigonalModel;
use crate::tower::{El, Tower};
use std::collections::BTreeMap;

/// F_Z = ∂F/∂Z for the cleared cover equation. With equation = [c_0..c_4]
/// (coefficients of 1,Z,Z²,Z³,Z⁴, each a polynomial in t) and c_3 ≡ 0:
///   F_Z = c_1 + 2 c_2 Z + 4 c_4 Z^3.
/// Returned as a polynomial in Z whose coefficients are polynomials in t
/// (little-endian in Z: index j = coefficient of Z^j).
pub fn cover_f_z(equation: &[Vec<El>; 5], t: &Tower) -> [Vec<El>; 4] {
    let two = t.from_u64(2);
    let four = t.from_u64(4);
    let mut fz: [Vec<El>; 4] = [Vec::new(), Vec::new(), Vec::new(), Vec::new()];
    // Z^0 coefficient: c_1
    fz[0] = equation[1].clone();
    // Z^1 coefficient: 2 c_2
    fz[1] = equation[2]
        .iter()
        .map(|c| t.mul(c, &two))
        .collect::<Vec<El>>();
    trim(t, &mut fz[1]);
    // Z^2 coefficient: 3 c_3 = 0
    fz[2] = vec![t.zero()];
    // Z^3 coefficient: 4 c_4
    fz[3] = equation[4]
        .iter()
        .map(|c| t.mul(c, &four))
        .collect::<Vec<El>>();
    trim(t, &mut fz[3]);
    fz
}

/// Evaluate the F_Z polynomial (coefficients fz[j] = Z-coefficient, each a
/// polynomial in t) at a point (tv, zv): returns the F_Z value in the tower.
pub fn f_z_eval(t: &Tower, fz: &[Vec<El>; 4], tv: &El, zv: &El) -> El {
    let mut acc = t.zero();
    for j in (0..4).rev() {
        let cj = poly_eval(t, &fz[j], tv);
        acc = t.add(&t.mul(&acc, zv), &cj);
    }
    acc
}

/// A bivariate polynomial in (t, Z): map from (deg_t, deg_Z) -> coefficient.
pub type BiPoly = BTreeMap<(usize, usize), El>;

/// Multiply two bivariate polynomials.
fn bipoly_mul(t: &Tower, a: &BiPoly, b: &BiPoly) -> BiPoly {
    let mut out: BiPoly = BTreeMap::new();
    for ((ta, za), ca) in a {
        for ((tb, zb), cb) in b {
            let key = (*ta + *tb, *za + *zb);
            let entry = out.entry(key).or_insert_with(|| t.zero());
            *entry = t.add(entry, &t.mul(ca, cb));
            if t.is_zero(entry) {
                out.remove(&key);
            }
        }
    }
    out
}

/// Reduce a bivariate polynomial modulo the cover equation F(t,Z) (treating Z
/// as degree 4: Z^4 = -(c_3 Z^3 + c_2 Z^2 + c_1 Z + c_0)/c_4). This is a
/// placeholder helper for keeping numerators in a canonical Z-degree <= 3 form;
/// the leading coefficient c_4 must be invertible at the evaluation point.
#[allow(dead_code)]
fn bipoly_reduce_mod_f(t: &Tower, p: &BiPoly, equation: &[Vec<El>; 5]) -> BiPoly {
    let _ = (p, equation, t);
    BTreeMap::new()
}

/// Evaluate a bivariate polynomial at a point (tv, zv).
pub fn bipoly_eval(t: &Tower, p: &BiPoly, tv: &El, zv: &El) -> El {
    let mut acc = t.zero();
    for ((dt, dz), c) in p {
        let term = t.mul(c, &t.mul(&poly_eval(t, &t_pow_x(t, *dt), tv), &poly_eval(t, &t_pow_x(t, *dz), zv)));
        acc = t.add(&acc, &term);
    }
    acc
}

/// Helper: the monomial x^n as a polynomial in x (for bipoly_eval via poly_eval).
fn t_pow_x(t: &Tower, n: usize) -> Vec<El> {
    let mut v = vec![t.zero(); n + 1];
    v[n] = t.one();
    v
}

/// The holomorphic-differential numerators for one candidate cover. Returns the
/// 3-dimensional space of bivariate P(t,Z) such that ω = P·dt/F_Z is holomorphic,
/// as a list of 3 basis numerators (each a BiPoly). OPEN: the vanishing
/// conditions at the branch points and at infinity are not yet imposed.
#[allow(dead_code)]
pub fn holomorphic_numerators(
    t: &Tower,
    equation: &[Vec<El>; 5],
    _trig: &TrigonalModel,
) -> Vec<BiPoly> {
    let _ = (t, equation);
    Vec::new()
}

/// Convert a plane quartic given in the tower (exponent triples -> coefficients)
/// into the model.rs Poly type. (model::Poly is pub, so this is an identity in
/// disguise; kept for clarity at the call site.)
pub fn to_poly(g: BTreeMap<(usize, usize, usize), El>) -> Poly {
    g
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn f_z_matches_partial_derivative() {
        // F_Z = c_1 + 2 c_2 Z + 4 c_4 Z^3 (c_3 == 0). Sanity-check the slot
        // layout on a tiny synthetic equation over a fresh tower.
        let t = Tower::new();
        let one = t.one();
        let two = t.from_u64(2);
        let three = t.from_u64(3);
        // equation: c_0 = 1, c_1 = 2, c_2 = 3, c_3 = 0, c_4 = 1 (constant polys).
        let equation: [Vec<El>; 5] = [
            vec![one.clone()],
            vec![two.clone()],
            vec![three.clone()],
            vec![t.zero()],
            vec![one.clone()],
        ];
        let fz = cover_f_z(&equation, &t);
        // fz[0] = c_1 = 2, fz[1] = 2 c_2 = 6, fz[2] = 0, fz[3] = 4 c_4 = 4.
        assert_eq!(poly_eval(&t, &fz[0], &one), two);
        assert_eq!(poly_eval(&t, &fz[1], &one), t.mul(&two, &three));
        assert!(t.is_zero(&poly_eval(&t, &fz[2], &one)));
        assert_eq!(poly_eval(&t, &fz[3], &one), t.mul(&t.from_u64(4), &one));
    }

    #[test]
    fn bipoly_eval_matches_monomial_expansion() {
        // P(t,Z) = 2*t*Z^2 + 3 evaluated at (t,z) = (2,3) is 2*2*9 + 3 = 39.
        // Exercises t_pow_x (the monomial builder) through bipoly_eval.
        let t = Tower::new();
        let mut p: BiPoly = BTreeMap::new();
        p.insert((1, 2), t.from_u64(2));
        p.insert((0, 0), t.from_u64(3));
        let tv = t.from_u64(2);
        let zv = t.from_u64(3);
        let got = bipoly_eval(&t, &p, &tv, &zv);
        let want = t.add(&t.mul(&t.from_u64(2), &t.mul(&tv, &t.mul(&zv, &zv))), &t.from_u64(3));
        assert_eq!(got, want);
        // Monomial x^n builder: poly_eval(t_pow_x(n), x0) == x0^n.
        let x0 = t.from_u64(5);
        for n in 0..6usize {
            assert_eq!(poly_eval(&t, &t_pow_x(&t, n), &x0), t.pow(&x0, n as u64));
        }
    }
}
