//! Genus-3 Mumford (reduced-divisor) arithmetic for the frozen round-2 curve
//! C: y^2 = f(x), f = x^7 + 16x^6 + 38x^5 + 29x^4 + 5x^3 + 21x^2 + 20x + 33
//! (odd-septic model, single ramified point at infinity), instantiated over
//! the base prime field F_47 and over the degree-4 extension F_{47^4}
//! (`ff::ExtField`, coefficients `El4`) needed for the T4 Weil-pairing gate.
//!
//! Port of `research/hecdlp_pure_ic_r5_g6_20261213/src/curve.rs` (Div6 /
//! HypCurve6, genus 6 over a prime field), genus bound 6 -> 3, re-based onto
//! `crate::poly` (little-endian `Vec<F::El>`, zero = `[zero]`) and
//! `crate::ff::Field`. Conventions carried over from the g6 source:
//!
//! - A divisor is the reduced Mumford pair (u, v): u monic, deg u <= g,
//!   deg v < deg u (or v = 0), and u | (f - v^2). The zero divisor is (1, 0).
//! - `add` is xgcd-based composition: coprime branch multiplies the u's and
//!   CRT-composes v; shared-factor branch runs the v-sum xgcd chain
//!   (d, c1, c2) = gcd(d1, v_sum), then the reduction loop
//!   `while deg u > g: u <- monic((f - v^2)/u), v <- (-v) mod u`.
//! - `neg` = (u, -v); `double` = add(a, a); `scalar_mul` = double-and-add.
//!
//! The arithmetic is generic over the coefficient field so the same code runs
//! over F_47 (control) and F_{47^4} (target); the test battery cross-checks
//! that F_47-rational computations embed coefficient-wise into F_{47^4}.
//!
//! Sources checked (KB): receipt in the 19:35 session-log entry (2026-12-18)
//! — hec_weil13 is 3-torsion-specific; the general-ell assembly is built in
//! this module's successor stages. g6 curve.rs fully read (porting source).

use crate::ff::{ExtField, Field, PrimeField};
use crate::instance::{C_F, P};
use crate::poly::{poly_add, poly_div_rem, poly_mod, poly_mul, poly_neg, poly_sub, poly_xgcd};

/// Mumford degree bound for the genus-3 Jacobian: deg u <= GENUS, deg v < deg u.
pub const GENUS: usize = 3;

/// True for the canonical zero polynomial `[zero]` (poly.rs convention).
fn poly_is_zero<F: Field>(f: &F, a: &[F::El]) -> bool {
    a.len() == 1 && f.is_zero(&a[0])
}

/// Make a trimmed polynomial monic (divide by its leading coefficient).
fn monic<F: Field>(f: &F, a: Vec<F::El>) -> Vec<F::El> {
    let inv = f.inv(a.last().unwrap());
    a.iter().map(|c| f.mul(c, &inv)).collect()
}

/// Reduced Mumford representative of a divisor class in J(C)(K), K the
/// coefficient field. `u` is monic with `deg u <= GENUS`; `v` has
/// `deg v < deg u` (or is zero); `u | (f - v^2)` for a valid pair.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct MumfordDiv<F: Field> {
    pub u: Vec<F::El>,
    pub v: Vec<F::El>,
}

/// Hyperelliptic curve C: y^2 = f(x) over the field `field`, with the frozen
/// monic septic curve polynomial `f` (degree 7) in the same coefficient type.
pub struct MumfordCurve<F: Field> {
    pub field: F,
    pub f: Vec<F::El>,
}

impl<F: Field> MumfordCurve<F> {
    /// The zero divisor class (1, 0).
    pub fn zero(&self) -> MumfordDiv<F> {
        MumfordDiv {
            u: vec![self.field.one()],
            v: vec![self.field.zero()],
        }
    }

    /// True for the zero divisor: constant u and zero v (g6 `is_zero`).
    pub fn is_zero(&self, d: &MumfordDiv<F>) -> bool {
        d.u.len() == 1 && poly_is_zero(&self.field, &d.v)
    }

    /// Divisor of an affine point (x, y) with y^2 = f(x): (x - x0, y).
    pub fn from_point(&self, x: &F::El, y: &F::El) -> MumfordDiv<F> {
        MumfordDiv {
            u: vec![self.field.neg(x), self.field.one()],
            v: vec![y.clone()],
        }
    }

    /// Validity of a reduced Mumford pair (g6 `is_valid_divisor`): u nonzero
    /// monic of degree <= GENUS, v zero or of degree < deg u, and
    /// u | (f - v^2).
    pub fn is_valid_divisor(&self, d: &MumfordDiv<F>) -> bool {
        if poly_is_zero(&self.field, &d.u) {
            return false;
        }
        let lc = d.u.last().unwrap();
        if !self.field.is_zero(&self.field.sub(lc, &self.field.one())) {
            return false;
        }
        if d.u.len() - 1 > GENUS {
            return false;
        }
        if !poly_is_zero(&self.field, &d.v) && d.v.len() - 1 >= d.u.len() - 1 {
            return false;
        }
        let v2 = poly_mul(&self.field, &d.v, &d.v);
        let rem = poly_mod(&self.field, &poly_sub(&self.field, &self.f, &v2), &d.u);
        poly_is_zero(&self.field, &rem)
    }

    /// Inverse of a divisor: (u, -v).
    pub fn neg(&self, d: &MumfordDiv<F>) -> MumfordDiv<F> {
        MumfordDiv {
            u: d.u.clone(),
            v: d.v.iter().map(|c| self.field.neg(c)).collect(),
        }
    }

    /// Group addition (g6 `add`, genus bound 6 -> 3).
    pub fn add(&self, a: &MumfordDiv<F>, b: &MumfordDiv<F>) -> MumfordDiv<F> {
        if self.is_zero(a) {
            return b.clone();
        }
        if self.is_zero(b) {
            return a.clone();
        }
        let (d1, e1, _e2) = poly_xgcd(&self.field, &a.u, &b.u);
        let (mut u, mut v) = if d1.len() == 1 {
            // Coprime supports: multiply the u's, CRT-compose v so that
            // v = a.v at a.u's roots and v = b.v at b.u's roots.
            let u_prod = poly_mul(&self.field, &a.u, &b.u);
            let diff_v = poly_sub(&self.field, &b.v, &a.v);
            let s = poly_mod(&self.field, &poly_mul(&self.field, &e1, &diff_v), &b.u);
            let v_comp = poly_mod(
                &self.field,
                &poly_add(&self.field, &a.v, &poly_mul(&self.field, &a.u, &s)),
                &u_prod,
            );
            (u_prod, v_comp)
        } else {
            // Shared factor d1 = gcd(a.u, b.u): v-sum xgcd chain.
            let v_sum = poly_add(&self.field, &a.v, &b.v);
            let (d, c1, c2) = poly_xgcd(&self.field, &d1, &v_sum);
            let (u1_div, _) = poly_div_rem(&self.field, &a.u, &d);
            let (u2_div, _) = poly_div_rem(&self.field, &b.u, &d);
            let u_comp = poly_mul(&self.field, &u1_div, &u2_div);
            let term1 = poly_mul(
                &self.field,
                &poly_mul(&self.field, &poly_mul(&self.field, &c1, &e1), &a.u),
                &poly_sub(&self.field, &b.v, &a.v),
            );
            let v1sq = poly_mul(&self.field, &a.v, &a.v);
            let (f_minus_v1sq, _) =
                poly_div_rem(&self.field, &poly_sub(&self.field, &self.f, &v1sq), &a.u);
            let term2 = poly_mul(&self.field, &poly_mul(&self.field, &c2, &f_minus_v1sq), &a.u);
            let (num_div, _) = poly_div_rem(&self.field, &poly_add(&self.field, &term1, &term2), &d);
            let v_comp = poly_mod(
                &self.field,
                &poly_add(&self.field, &a.v, &num_div),
                &u_comp,
            );
            (u_comp, v_comp)
        };

        // Reduction loop: re-reduce (u, v) until deg u <= GENUS. The
        // invariant u | (f - v^2) is preserved by each pass.
        while u.len() - 1 > GENUS {
            let v2 = poly_mul(&self.field, &v, &v);
            let (u_next, _) = poly_div_rem(&self.field, &poly_sub(&self.field, &self.f, &v2), &u);
            u = monic(&self.field, u_next);
            let nv = poly_neg(&self.field, &v);
            v = poly_mod(&self.field, &nv, &u);
        }
        u = monic(&self.field, u);
        v = poly_mod(&self.field, &v, &u);
        MumfordDiv { u, v }
    }

    /// Doubling: add(a, a).
    pub fn double(&self, a: &MumfordDiv<F>) -> MumfordDiv<F> {
        self.add(a, a)
    }

    /// Scalar multiplication by double-and-add (g6 `scalar_mul`).
    pub fn scalar_mul(&self, k: u64, a: &MumfordDiv<F>) -> MumfordDiv<F> {
        let mut acc = self.zero();
        let mut cur = a.clone();
        let mut k = k;
        while k > 0 {
            if k & 1 == 1 {
                acc = self.add(&acc, &cur);
            }
            k >>= 1;
            if k > 0 {
                cur = self.double(&cur);
            }
        }
        acc
    }
}

impl MumfordCurve<ExtField> {
    /// The frozen round-2 instance over F_{47^4}: `instance::C_F` base-changed
    /// by coefficient embedding c |-> (c, 0, 0, 0).
    pub fn round2_ext4() -> Self {
        let field = ExtField::new(&PrimeField::new(P), 4);
        let f: Vec<_> = C_F.iter().map(|&c| field.from_u64(c)).collect();
        Self { field, f }
    }
}

impl MumfordCurve<PrimeField> {
    /// The frozen round-2 instance over F_47 itself (control field for the
    /// base-change cross-check tests).
    pub fn round2_f47() -> Self {
        let field = PrimeField::new(P);
        let f: Vec<_> = C_F.iter().map(|&c| field.from_u64(c)).collect();
        Self { field, f }
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::poly::poly_eval;

    /// Affine points (x, y) on the frozen curve C over F_47, both square-root
    /// branches included (47 x-values x 47 y-values = 2209 checks).
    fn f47_points() -> Vec<(u64, u64)> {
        let pf = PrimeField::new(P);
        let mut pts = Vec::new();
        for xv in 0..P {
            let x = pf.from_u64(xv);
            let fx = poly_eval(&pf, &C_F, &x);
            for yv in 0..P {
                let y = pf.from_u64(yv);
                if pf.mul(&y, &y) == fx {
                    pts.push((xv, yv));
                }
            }
        }
        pts
    }

    /// A deterministic chain of divisors over F_47 built from real curve
    /// points: D0 = P1 + P2, D1 = 3*P1, D2 = D0 - P2, D3 = 5*P1 + 2*P2.
    fn f47_divisor_chain(pts: &[(u64, u64)]) -> (MumfordCurve<PrimeField>, Vec<MumfordDiv<PrimeField>>) {
        let curve = MumfordCurve::round2_f47();
        let pf = &curve.field;
        let d = |i: usize| curve.from_point(&pf.from_u64(pts[i].0), &pf.from_u64(pts[i].1));
        let (p1, p2) = (d(0), d(1));
        let d0 = curve.add(&p1, &p2);
        let d1 = curve.scalar_mul(3, &p1);
        let d2 = curve.add(&d0, &curve.neg(&p2));
        let d3 = curve.add(
            &curve.scalar_mul(5, &p1),
            &curve.scalar_mul(2, &p2),
        );
        (curve, vec![d0, d1, d2, d3])
    }

    /// Embed an F_47 divisor into F_{47^4} coefficient-wise (c |-> (c,0,0,0)).
    fn embed_div(ext: &ExtField, d: &MumfordDiv<PrimeField>) -> MumfordDiv<ExtField> {
        let emb = |c: &u64| ext.from_u64(*c);
        MumfordDiv {
            u: d.u.iter().map(emb).collect(),
            v: d.v.iter().map(emb).collect(),
        }
    }

    #[test]
    fn ext4_modulus_is_frozen() {
        let field = ExtField::new(&PrimeField::new(P), 4);
        // z^4 + z + 5 in the [u64; 5] convention: [c0, c1, c2, c3, leading 1]
        assert_eq!(field.modulus(), &[5, 1, 0, 0, 1]);
        assert_eq!(field.order(), 47u64.pow(4));
    }

    #[test]
    fn round2_curves_carry_frozen_coeffs() {
        let f47 = MumfordCurve::round2_f47();
        assert_eq!(f47.f, C_F.to_vec());
        let ext = MumfordCurve::round2_ext4();
        for (i, &c) in C_F.iter().enumerate() {
            assert_eq!(ext.f[i], ext.field.from_u64(c));
        }
    }

    #[test]
    fn from_point_is_valid_and_zero_is_identity_f47() {
        let (curve, _) = f47_divisor_chain(&f47_points());
        let pts = f47_points();
        for &(xv, yv) in &pts {
            let d = curve.from_point(&curve.field.from_u64(xv), &curve.field.from_u64(yv));
            assert!(curve.is_valid_divisor(&d), "point ({xv},{yv}) gave invalid divisor");
        }
        let z = curve.zero();
        assert!(curve.is_zero(&z));
        assert!(curve.is_valid_divisor(&z));
        let d0 = curve.from_point(&curve.field.from_u64(pts[0].0), &curve.field.from_u64(pts[0].1));
        assert_eq!(curve.add(&z, &d0), d0);
        assert_eq!(curve.add(&d0, &z), d0);
    }

    #[test]
    fn group_laws_f47() {
        let (curve, divs) = f47_divisor_chain(&f47_points());
        let (a, b, c) = (&divs[0], &divs[1], &divs[2]);
        // validity of every chain element
        for d in &divs {
            assert!(curve.is_valid_divisor(d));
        }
        // neg is inverse
        let s = curve.add(a, &curve.neg(a));
        assert!(curve.is_zero(&s), "a + (-a) != 0: u={:?} v={:?}", s.u, s.v);
        // double = add(a, a)
        assert_eq!(curve.double(a), curve.add(a, a));
        // commutativity
        assert_eq!(curve.add(a, b), curve.add(b, a));
        // associativity spot-check
        assert_eq!(curve.add(&curve.add(a, b), c), curve.add(a, &curve.add(b, c)));
        // scalar_mul vs repeated add
        assert_eq!(curve.scalar_mul(3, a), curve.add(a, &curve.add(a, a)));
        assert_eq!(curve.scalar_mul(5, a), curve.add(&curve.scalar_mul(4, a), a));
        // [0] = identity
        assert!(curve.is_zero(&curve.scalar_mul(0, a)));
        // [k+l] = [k] + [l]
        assert_eq!(curve.scalar_mul(7, a), curve.add(&curve.scalar_mul(3, a), &curve.scalar_mul(4, a)));
    }

    #[test]
    fn base_change_consistency_f47_to_ext4() {
        let pts = f47_points();
        let (_curve47, divs) = f47_divisor_chain(&pts);
        let ext = MumfordCurve::round2_ext4();
        // embedded chain must be valid over F_{47^4} and equal coefficient-wise
        let emb_divs: Vec<MumfordDiv<ExtField>> = divs.iter().map(|d| embed_div(&ext.field, d)).collect();
        for d in &emb_divs {
            assert!(ext.is_valid_divisor(d), "embedded chain divisor invalid over F_47^4");
        }
        // recompute the same operations over F_{47^4} and compare
        let d = |i: usize| {
            ext.from_point(
                &ext.field.from_u64(pts[i].0),
                &ext.field.from_u64(pts[i].1),
            )
        };
        let (p1, p2) = (d(0), d(1));
        let e0 = ext.add(&p1, &p2);
        let e1 = ext.scalar_mul(3, &p1);
        let e2 = ext.add(&e0, &ext.neg(&p2));
        let e3 = ext.add(&ext.scalar_mul(5, &p1), &ext.scalar_mul(2, &p2));
        assert_eq!(e0, emb_divs[0], "P1+P2 mismatch under base change");
        assert_eq!(e1, emb_divs[1], "3*P1 mismatch under base change");
        assert_eq!(e2, emb_divs[2], "D0-P2 mismatch under base change");
        assert_eq!(e3, emb_divs[3], "5P1+2P2 mismatch under base change");
        // group laws over the extension field too
        assert!(ext.is_zero(&ext.add(&e0, &ext.neg(&e0))));
        assert_eq!(ext.double(&e1), ext.add(&e1, &e1));
        assert_eq!(ext.add(&e1, &e3), ext.add(&e3, &e1));
    }

    #[test]
    fn validity_rejects_bad_pairs() {
        let curve = MumfordCurve::round2_f47();
        let pf = &curve.field;
        let z = curve.zero();
        // deg u > 3 rejected
        let big = MumfordDiv {
            u: vec![pf.zero(), pf.zero(), pf.zero(), pf.zero(), pf.one()],
            v: vec![pf.zero()],
        };
        assert!(!curve.is_valid_divisor(&big));
        // non-monic u rejected
        let nm = MumfordDiv {
            u: vec![pf.neg(&pf.from_u64(2)), pf.one()],
            v: vec![pf.zero()],
        };
        assert!(!curve.is_valid_divisor(&nm));
        // deg v >= deg u rejected
        let dv = MumfordDiv {
            u: vec![pf.neg(&pf.from_u64(1)), pf.one()],
            v: vec![pf.one(), pf.one()],
        };
        assert!(!curve.is_valid_divisor(&dv));
        // u | (f - v^2) failing: random v not a square root of f mod u
        let bad = MumfordDiv {
            u: vec![pf.neg(&pf.from_u64(3)), pf.one()],
            v: vec![pf.from_u64(5)],
        };
        assert!(!curve.is_valid_divisor(&bad));
        assert!(curve.is_valid_divisor(&z));
    }
}