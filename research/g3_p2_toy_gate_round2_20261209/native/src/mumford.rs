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
use crate::instance::{C_F, EXPECTED_L, P};
use crate::torsion;
use crate::poly::{
    poly_add, poly_div_rem, poly_eval, poly_mod, poly_mul, poly_neg, poly_sub, poly_powmod_x,
    poly_scale, poly_xgcd, trim,
};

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

/// A function H(X, Y) = a(X) + b(X)·Y on C, stored as the coefficient pair
/// (a, b) (hec_weil13 `H`). For the odd-septic model the pole space of order
/// <= 9·infinity is spanned by {1, x, ..., x^4, y, x·y} (x has pole order 2
/// and y pole order 7 at the single ramified infinity), so the ansatz is
/// deg a <= 4 and deg b == 1: 7 unknowns, matched by the 9 coefficient rows
/// of the vanishing condition mod u^3.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct WeilFn<F: Field> {
    pub a: Vec<F::El>,
    pub b: Vec<F::El>,
}

/// hec_torsion13 `degree()` semantics: -1 for zero, else (trimmed length - 1).
/// poly.rs stores zero as the len-1 `[zero]`, whose raw length minus one is 0,
/// so every degree gate in the ported code goes through this helper.
fn deg_isize<F: Field>(f: &F, a: &[F::El]) -> isize {
    let mut t = a.to_vec();
    trim(f, &mut t);
    if t.len() == 1 && f.is_zero(&t[0]) {
        return -1;
    }
    t.len() as isize - 1
}

/// Zero-padded coefficient read (hec `Pol::coeff` is zero-padded too).
fn coeff_at<F: Field>(f: &F, a: &[F::El], i: usize) -> F::El {
    a.get(i).cloned().unwrap_or_else(|| f.zero())
}

/// hec_weil13 `pow`: repeated multiplication by `a`, starting from 1.
fn poly_pow<F: Field>(f: &F, a: &[F::El], n: usize) -> Vec<F::El> {
    (0..n).fold(vec![f.one()], |s, _| poly_mul(f, &s, a))
}

/// hec_weil13 `derivative`. Defensive deviation (documented in the 20:33
/// session-log entry): an empty derivative maps to `[zero]` before trimming,
/// so `poly_xgcd` never sees a both-zero pair and panics.
fn poly_deriv<F: Field>(f: &F, a: &[F::El]) -> Vec<F::El> {
    let mut d: Vec<F::El> = (1..a.len())
        .map(|i| f.mul(&f.from_u64(i as u64), &a[i]))
        .collect();
    if d.is_empty() {
        d.push(f.zero());
    }
    trim(f, &mut d);
    d
}

/// hec_weil13 `squarefree`: gcd(a, a') == 1. Defensive deviation: zero input
/// returns false (hec would panic in the monic scaling of xgcd on all-zero).
fn poly_squarefree<F: Field>(f: &F, a: &[F::El]) -> bool {
    if poly_is_zero(f, a) {
        return false;
    }
    let d = poly_deriv(f, a);
    let (g, _, _) = poly_xgcd(f, a, &d);
    g == vec![f.one()]
}

/// hec_weil13 `inverse`: s with a·s ≡ 1 mod m, via xgcd; None when gcd != 1.
fn poly_inverse_mod<F: Field>(f: &F, a: &[F::El], m: &[F::El]) -> Option<Vec<F::El>> {
    let (g, s, _) = poly_xgcd(f, a, m);
    (g == vec![f.one()]).then(|| poly_mod(f, &s, m))
}

/// hec_weil13 `nullvector` (RREF over columns): the unique-up-to-scaling
/// kernel vector of a cols-column matrix with a one-dimensional kernel.
/// Structure verbatim: `pivots.len() + 1 != cols` => None; free column gets
/// the one, pivot rows get -m[i][free], and the result is normalized by the
/// inverse of its first nonzero entry.
fn nullvector<F: Field>(f: &F, mut m: Vec<Vec<F::El>>) -> Option<Vec<F::El>> {
    let cols = m[0].len();
    let mut pivots = Vec::new();
    for j in 0..cols {
        let row = pivots.len();
        let Some(i) = (row..m.len()).find(|&i| !f.is_zero(&m[i][j])) else {
            continue;
        };
        m.swap(i, row);
        let inv = f.inv(&m[row][j]);
        for k in j..cols {
            m[row][k] = f.mul(&m[row][k], &inv);
        }
        for i in 0..m.len() {
            if i != row {
                let t = m[i][j].clone();
                for k in j..cols {
                    m[i][k] = f.sub(&m[i][k], &f.mul(&t, &m[row][k]));
                }
            }
        }
        pivots.push(j);
    }
    if pivots.len() + 1 != cols {
        return None;
    }
    let free = (0..cols).find(|j| !pivots.contains(j)).unwrap();
    let mut v = vec![f.zero(); cols];
    v[free] = f.one();
    for (i, &j) in pivots.iter().enumerate() {
        v[j] = f.neg(&m[i][free]);
    }
    let lead_el = v.iter().find(|x| !f.is_zero(x)).unwrap();
    let lead = f.inv(lead_el);
    for x in &mut v {
        *x = f.mul(x, &lead);
    }
    Some(v)
}

/// hec_weil13 `det`: Gaussian elimination with row-swap sign flips;
/// singular (no pivot in a column) => zero.
fn det<F: Field>(f: &F, mut a: Vec<Vec<F::El>>) -> F::El {
    let n = a.len();
    let mut out = f.one();
    for j in 0..n {
        let Some(i) = (j..n).find(|&i| !f.is_zero(&a[i][j])) else {
            return f.zero();
        };
        if i != j {
            a.swap(i, j);
            out = f.neg(&out);
        }
        let p = a[j][j].clone();
        out = f.mul(&out, &p);
        let inv = f.inv(&p);
        for i in j + 1..n {
            let t = f.mul(&a[i][j], &inv);
            for k in j + 1..n {
                a[i][k] = f.sub(&a[i][k], &f.mul(&t, &a[j][k]));
            }
        }
    }
    out
}

/// hec_weil13 `norm(a, u)` = N_{K[x]/(u)}(a mod u): the determinant of the
/// n x n multiplication-by-x matrix on K[x]/(u), n = deg u. Defensive
/// deviation: deg u < 0 (u zero) returns zero instead of hec's latent
/// `(deg as usize)` wraparound hang (never reached in hec's own battery).
fn norm<F: Field>(f: &F, a: &[F::El], u: &[F::El]) -> F::El {
    let n = deg_isize(f, u);
    if n < 0 {
        return f.zero();
    }
    let n = n as usize;
    let mut cols = Vec::new();
    let mut v = poly_mod(f, a, u);
    for _ in 0..n {
        cols.push(v.clone());
        v = poly_mod(f, &poly_mul(f, &[f.zero(), f.one()], &v), u);
    }
    det(
        f,
        (0..n)
            .map(|i| cols.iter().map(|v| coeff_at(f, v, i)).collect())
            .collect(),
    )
}

/// hec_weil13 `resultant`: Euclidean recursion with the leading-coefficient
/// power and the (-1)^(m*n) sign. Translations: zero-b guard via poly_is_zero;
/// u64 exponents (ff::pow takes u64; degrees here are <= 7). Defensive
/// deviation: zero first argument returns zero (hec would recurse into a
/// `degree()` of -1 cast as u128).
fn resultant<F: Field>(f: &F, a: &[F::El], b: &[F::El]) -> F::El {
    if poly_is_zero(f, b) {
        return f.zero();
    }
    if poly_is_zero(f, a) {
        // Defensive: hec would take `(-1) as u128` as the exponent here;
        // the battery never reaches this path (a = x.u is nonzero).
        return f.zero();
    }
    let db = deg_isize(f, b);
    if db == 0 {
        return f.pow(&coeff_at(f, b, 0), deg_isize(f, a) as u64);
    }
    let m = deg_isize(f, a);
    let n = db;
    let r = poly_mod(f, a, b);
    if poly_is_zero(f, &r) {
        return f.zero();
    }
    let mut v = f.mul(
        &f.pow(&coeff_at(f, b, db as usize), (m - deg_isize(f, &r)) as u64),
        &resultant(f, b, &r),
    );
    if m * n % 2 != 0 {
        v = f.neg(&v);
    }
    v
}

/// hec_weil13 `lift`: the half-integral square root w of the curve polynomial
/// f modulo u^3 for a triple-point divisor d = (u, v), deg u == 3, u
/// squarefree. Newton iteration `w <- (w + f·w⁻¹)·(1/2) mod u^3` twice, then
/// the exact verification w^2 - f ≡ 0 mod u^3. The char-p constant 1/2 is
/// derived per field as inv(2) (hec hardcodes base(64) = 1/2 mod 127; for
/// p = 47 it is 24, but the derivation is field-generic, never hardcoded).
fn lift<F: Field>(c: &MumfordCurve<F>, d: &MumfordDiv<F>) -> Option<Vec<F::El>> {
    let f = &c.field;
    if !c.is_valid_divisor(d) || deg_isize(f, &d.u) != 3 || !poly_squarefree(f, &d.u) {
        return None;
    }
    let half = f.inv(&f.from_u64(2));
    let m = poly_pow(f, &d.u, 3);
    let mut w = d.v.clone();
    for _ in 0..2 {
        let wi = poly_inverse_mod(f, &w, &m)?;
        w = poly_mod(
            f,
            &poly_scale(
                f,
                &poly_add(f, &w, &poly_mul(f, &c.f, &wi)),
                &half,
            ),
            &m,
        );
    }
    let chk = poly_mod(f, &poly_sub(f, &poly_mul(f, &w, &w), &c.f), &m);
    if !poly_is_zero(f, &chk) {
        return None;
    }
    Some(w)
}

/// hec_weil13 `valid_h`: the three gates on H = a + b·Y for divisor d:
/// (1) deg a <= 4 and deg b == 1; (2) a^2 - f·b^2 is a nonzero constant
/// modulo u^3 (the pole/divisibility condition at infinity); (3) with w the
/// lifted square root, a + b·w ≡ 0 mod u^3 (H vanishes at the divisor).
fn valid_h<F: Field>(c: &MumfordCurve<F>, d: &MumfordDiv<F>, h: &WeilFn<F>) -> bool {
    let f = &c.field;
    let u3 = poly_pow(f, &d.u, 3);
    if deg_isize(f, &h.a) > 4 || deg_isize(f, &h.b) != 1 {
        return false;
    }
    let nrm = poly_sub(
        f,
        &poly_mul(f, &h.a, &h.a),
        &poly_mul(f, &c.f, &poly_mul(f, &h.b, &h.b)),
    );
    let (q, r) = poly_div_rem(f, &nrm, &u3);
    if !poly_is_zero(f, &r) || deg_isize(f, &q) != 0 || f.is_zero(&coeff_at(f, &q, 0)) {
        return false;
    }
    let Some(mut w) = lift(c, d) else {
        return false;
    };
    w = poly_mod(f, &poly_add(f, &h.a, &poly_mul(f, &h.b, &w)), &u3);
    poly_is_zero(f, &w)
}

/// hec_weil13 `construct`: the function H vanishing at the places of a
/// triple-point divisor d. Zero divisor => H = 1. Otherwise lift w, then
/// solve the 9-row x 7-column linear system {1, x, x^2, x^3, x^4, w,
/// (x·w) mod u^3} · (a, b) = 0 for its kernel vector; the unique-up-to-scale
/// kernel gives a = v[..5], b = v[5..]. The `valid_h` gate is re-run on the
/// result (hec's own final check).
fn construct<F: Field>(c: &MumfordCurve<F>, d: &MumfordDiv<F>) -> Option<WeilFn<F>> {
    let f = &c.field;
    if c.is_zero(d) {
        return Some(WeilFn {
            a: vec![f.one()],
            b: vec![f.zero()],
        });
    }
    let w = lift(c, d)?;
    let m = poly_pow(f, &d.u, 3);
    let mut cols: Vec<Vec<F::El>> = (0..5)
        .map(|i| {
            let mut cc = vec![f.zero(); i + 1];
            cc[i] = f.one();
            cc
        })
        .collect();
    cols.push(w.clone());
    cols.push(poly_mod(f, &poly_mul(f, &[f.zero(), f.one()], &w), &m));
    let matrix: Vec<Vec<F::El>> = (0..9)
        .map(|i| cols.iter().map(|p| coeff_at(f, p, i)).collect())
        .collect();
    let v = nullvector(f, matrix)?;
    let h = WeilFn {
        a: v[..5].to_vec(),
        b: v[5..].to_vec(),
    };
    valid_h(c, d, &h).then_some(h)
}

/// Newton (Hensel) lift of a square root of `f` modulo `u^ell`, generalizing the
/// stage-3 `lift` (fixed mod u^3). Starts from the canonical rep's `v`
/// (w^2 = f mod u^1) and doubles precision until 2^j >= ell, then reduces mod
/// u^ell and verifies w^2 - f = 0 there.
///
/// Gates (stage4iii_design.md "Gates before construction"): canonical rep
/// (`is_valid_divisor`) and gcd(f, u) = 1 via `poly_xgcd`. The second gate gives
/// the no-ramification fact its explicit check: f irreducible septic with 7 not
/// dividing 4 has no roots in F_{47^4}, so deg u <= 3 < 7 with f irreducible
/// forces gcd(f, u) = 1 and v(alpha) != 0 at every root alpha of u -- every
/// Newton step's inverse exists, NO case split (any p | gcd(v, u) would divide
/// f through p | v^2 = f mod u).
fn lift_ell<F: Field>(c: &MumfordCurve<F>, d: &MumfordDiv<F>, ell: usize) -> Option<Vec<F::El>> {
    let f = &c.field;
    if ell < 1 || !c.is_valid_divisor(d) {
        return None;
    }
    let (g, _, _) = poly_xgcd(f, &c.f, &d.u);
    if g != vec![f.one()] {
        return None;
    }
    let half = f.inv(&f.from_u64(2));
    let mut w = poly_mod(f, &d.v, &d.u); // w^2 = f mod u^1; w = v mod u throughout
    let mut prec = 1usize;
    while prec < ell {
        let mp = poly_pow(f, &d.u, 2 * prec);
        let wi = poly_inverse_mod(f, &w, &mp)?;
        w = poly_mod(
            f,
            &poly_scale(
                f,
                &poly_add(f, &w, &poly_mul(f, &c.f, &wi)),
                &half,
            ),
            &mp,
        );
        prec *= 2;
    }
    let m = poly_pow(f, &d.u, ell);
    let w = poly_mod(f, &w, &m);
    let chk = poly_mod(f, &poly_sub(f, &poly_mul(f, &w, &w), &c.f), &m);
    if !poly_is_zero(f, &chk) {
        return None;
    }
    Some(w)
}

/// Stage-4 general-ell g-construction (stage4iii_design.md): for a nonzero
/// reduced divisor `d` of degree `du = deg u >= 1` and `ell >= 2`, builds
/// g = A(x) + B(x)*y with LITERAL y (never W_ell), div(g) = ell*D_x - m*inf with
/// m = ell*du. If `normalize` is true (stage4iv_design.md B6, option (a)), the
/// result is divided through by the leading Laurent coefficient u_g(0) at
/// infinity so u_g(0) = 1 (parity rule: u_g(0) = a_{m/2} for m even,
/// b_{(m-7)/2} for m odd; the 2i-even vs 2i+7-odd split leaves no cancellation
/// case) -- the condition under which plain-norm evaluation is COMPLETE
/// (session-log 09:09:43Z supplement). `normalize = false` is the battery B6
/// negative control (plain Norm must fail e^ell = 1). Returns None on any gate
/// failure. The exact divisor is automatic: the kernel condition gives
/// zeros >= ell*D_x, the basis gives pole <= m*inf, and the degree-0 count
/// forces both to equalities (m*inf is the single ramified point).
fn construct_g_ell<F: Field>(
    c: &MumfordCurve<F>,
    d: &MumfordDiv<F>,
    ell: usize,
    normalize: bool,
) -> Option<WeilFn<F>> {
    let f = &c.field;
    if c.is_zero(d) {
        return Some(WeilFn {
            a: vec![f.one()],
            b: vec![f.zero()],
        });
    }
    if ell < 2 || !c.is_valid_divisor(d) {
        return None;
    }
    let du = deg_isize(f, &d.u);
    if du < 1 {
        return None;
    }
    let m = ell * du as usize;
    // dim L(m*inf) = m - 2 needs m >= 7 (design gate 3); the odd-m parity rule
    // also needs the y-column family nonempty. T4 targets give m >= 13.
    if m < 7 {
        return None;
    }
    // gcd(f, u) = 1 (design gate 2; explicit rejection).
    let (g, _, _) = poly_xgcd(f, &c.f, &d.u);
    if g != vec![f.one()] {
        return None;
    }
    // W_ell: Newton lift of sqrt(f) mod u^ell (reduced mod u^ell by lift_ell).
    let w = lift_ell(c, d, ell)?;
    let u_ell = poly_pow(f, &d.u, ell);
    // Basis of L(m*inf): {x^i : 2i <= m} u {y*x^i : 2i+7 <= m} (m-2 elements;
    // v_inf(x) = -2, v_inf(y) = -7). Columns are residues mod u^ell of each
    // basis element's contribution to A(x) + B(x)*W_ell(x).
    let nx = m / 2 + 1;
    let ny = (m - 7) / 2 + 1; // m >= 7 guard above => ny >= 1
    let mut cols: Vec<Vec<F::El>> = Vec::with_capacity(nx + ny);
    for i in 0..nx {
        cols.push(poly_powmod_x(f, i as u64, &u_ell));
    }
    for i in 0..ny {
        let t = poly_mul(f, &poly_powmod_x(f, i as u64, &u_ell), &w);
        cols.push(poly_mod(f, &t, &u_ell));
    }
    // m coefficient equations: A(x) + B(x)*W_ell(x) = 0 mod u^ell.
    let matrix: Vec<Vec<F::El>> = (0..m)
        .map(|i| cols.iter().map(|p| coeff_at(f, p, i)).collect())
        .collect();
    // nullvector: nullity == 1 gate (pivots.len() + 1 == cols) AND the
    // first-nonzero = 1 normalization, in one call (L291 contract).
    let v = nullvector(f, matrix)?;
    let mut a = v[..nx].to_vec();
    let mut b = v[nx..].to_vec();
    // Consistency gate: A^2 - f*B^2 = 0 mod u^ell (design "Post-solve").
    let nrm = poly_sub(
        f,
        &poly_mul(f, &a, &a),
        &poly_mul(f, &c.f, &poly_mul(f, &b, &b)),
    );
    let chk = poly_mod(f, &nrm, &u_ell);
    if !poly_is_zero(f, &chk) {
        return None;
    }
    // Infinity normalization (stage4iv_design.md B6): u_g(0) is the leading
    // Laurent coefficient at inf, nonzero by the exact-divisor degree argument
    // (pole order exactly m); checked defensively when normalizing, then g is
    // divided through by it (both A and B). `normalize = false` (battery B6
    // negative control) skips this step entirely.
    if normalize {
        let u0 = if m % 2 == 0 {
            coeff_at(f, &a, nx - 1)
        } else {
            coeff_at(f, &b, ny - 1)
        };
        if f.is_zero(&u0) {
            return None;
        }
        let inv_u0 = f.inv(&u0);
        a = poly_scale(f, &a, &inv_u0);
        b = poly_scale(f, &b, &inv_u0);
    }
    Some(WeilFn { a, b })
}

/// Weil pairing e_ell(x, y) = (-1)^(deg u_x * deg u_y) * g_x(D_y) / g_y(D_x),
/// assembled by Weil
/// reciprocity (design stage-4(iv); scratchpad/stage4iv_design.md). Both g
/// functions come from `construct_g_ell` with normalize = true, so u_g(0) = 1
/// and the plain stage-3 `norm` evaluation of the ratio is complete; the tame
/// symbol at infinity then contributes the parity factor (-1)^(d_x * d_y),
/// d = deg u (diagnostics stage4_diag_b1 / stage4_diag_b3, 2026-12-18): the
/// plain ratio satisfies e_plain^ell = (-1)^(d_x d_y) uniformly (leading
/// Laurent coefficients are 1 after normalization, ell odd), so the factor
/// gives e_ell^ell = 1 exactly and restores bilinearity (deg u([k]x) is
/// constant = 3 across k = 1..ell-1, so the factor is uniform; the measured
/// B3 defect was c_k = (-1)^(k-1)). The zero divisor is exempt automatically:
/// deg u = 0 gives factor +1, preserving the zero-branch value 1. Returns
/// None on any construction failure or a zero
/// numerator/denominator norm (a collision: overlapping supports, or a
/// degenerate divisor); the caller regenerates y from the retry family. e(x,
/// x) is excluded by design (the kernel condition forces a 0/0 there), so
/// callers never pass dx == dy.
fn weil_pairing<F: Field>(
    c: &MumfordCurve<F>,
    dx: &MumfordDiv<F>,
    dy: &MumfordDiv<F>,
    ell: usize,
) -> Option<F::El> {
    let f = &c.field;
    let gx = construct_g_ell(c, dx, ell, true)?;
    let gy = construct_g_ell(c, dy, ell, true)?;
    // g_x(D_y) = N_{K[x]/(U_y)}(A_x + B_x * V_y); g_y(D_x) is the same with
    // x and y swapped. Literal polynomial evaluation, unreduced sum, no
    // root-splitting (eval-convention entry, 2026-12-18T07:58:46Z).
    let hx = poly_add(f, &gx.a, &poly_mul(f, &gx.b, &dy.v));
    let hy = poly_add(f, &gy.a, &poly_mul(f, &gy.b, &dx.v));
    let num = norm(f, &hx, &dy.u);
    let den = norm(f, &hy, &dx.u);
    // Exact norm-zero gate (design stage-4(iv), replacing the conservative
    // gcd gate): a zero norm means there is no value to report.
    if f.is_zero(&num) || f.is_zero(&den) {
        return None;
    }
    let e = f.mul(&num, &f.inv(&den));
    // Tame-symbol parity factor at infinity: e_plain^ell = (-1)^(d_x d_y)
    // (B1/B3 diagnostics, 2026-12-18). The zero divisor (deg u = 0) is
    // exempt automatically: the factor is +1 there.
    let flip = ((deg_isize(f, &dx.u) * deg_isize(f, &dy.u)) & 1) != 0;
    Some(if flip { f.neg(&e) } else { e })
}

/// hec_weil13 `evaluate`: eta_P(X) = r_2^3 · Norm_{K[x]/U}(a + b·V), where
/// U = x.u, V = x.v, r = ((x.v + p.v)·p.u⁻¹ mod x.u) is the reduction of the
/// divisor sum and r_2 = r.coeff(2). The zero divisor evaluates to 1.
/// NOTE: the cube exponent is the ell = 3 (3-torsion) recipe; stage 4
/// generalizes it to general-ell assembly.
fn evaluate<F: Field>(
    c: &MumfordCurve<F>,
    p: &MumfordDiv<F>,
    h: &WeilFn<F>,
    x: &MumfordDiv<F>,
) -> Option<F::El> {
    let f = &c.field;
    if c.is_zero(p) {
        return Some(f.one());
    }
    if !c.is_valid_divisor(x) || deg_isize(f, &x.u) != 3 || !poly_squarefree(f, &x.u) {
        return None;
    }
    let inv = poly_inverse_mod(f, &p.u, &x.u)?;
    let r = poly_mod(f, &poly_mul(f, &poly_add(f, &x.v, &p.v), &inv), &x.u);
    let hv = poly_add(f, &h.a, &poly_mul(f, &h.b, &x.v));
    Some(f.mul(&f.pow(&coeff_at(f, &r, 2), 3), &norm(f, &hv, &x.u)))
}

/// hec_weil13 `direct`: the independent product formula
/// eta_P(X) = (det N / det D)^3 · prod_i (a(x_i) + b(x_i)·y_i) over the three
/// affine places of X, with N = [1, x, (y + p.v(x))/p.u(x)] and D = [1, x, x^2]
/// (the 3-point Vandermonde-style system). Contract: `pts` has exactly 3
/// entries (the n/d arrays are 3 rows); p.u(x_i) = 0 or det D = 0 => None.
/// Same ell = 3 cube caveat as `evaluate`.
fn direct<F: Field>(
    c: &MumfordCurve<F>,
    p: &MumfordDiv<F>,
    h: &WeilFn<F>,
    pts: &[(F::El, F::El)],
) -> Option<F::El> {
    let f = &c.field;
    if c.is_zero(p) {
        return Some(f.one());
    }
    let mut n = vec![Vec::new(); 3];
    let mut d = vec![Vec::new(); 3];
    let mut product = f.one();
    for (x, y) in pts {
        let u = poly_eval(f, &p.u, x);
        if f.is_zero(&u) {
            return None;
        }
        n[0].push(f.one());
        n[1].push(x.clone());
        n[2].push(f.mul(&f.add(y, &poly_eval(f, &p.v, x)), &f.inv(&u)));
        d[0].push(f.one());
        d[1].push(x.clone());
        d[2].push(f.mul(x, x));
        product = f.mul(
            &product,
            &f.add(
                &poly_eval(f, &h.a, x),
                &f.mul(&poly_eval(f, &h.b, x), y),
            ),
        );
    }
    let den = det(f, d);
    if f.is_zero(&den) {
        return None;
    }
    Some(f.mul(
        &f.pow(&f.mul(&det(f, n), &f.inv(&den)), 3),
        &product,
    ))
}

/// hec_weil13 `frobh`: coefficient-wise Frobenius. The ff::Field trait has no
/// `frob`/`p()`, so p is passed explicitly as a u64 exponent: over a prime
/// field this is the identity (Fermat), over F_{47^4} it is the true
/// Frobenius x |-> x^47.
fn frobh<F: Field>(f: &F, h: &WeilFn<F>, p: u64) -> WeilFn<F> {
    let fr = |a: &[F::El]| -> Vec<F::El> { a.iter().map(|c| f.pow(c, p)).collect() };
    WeilFn {
        a: fr(&h.a),
        b: fr(&h.b),
    }
}

// ---------------------------------------------------------------------------
// Stage 4(i): torsion generation over F_{47^4}. The frozen usable-pair scan
// (torsion.rs `t4_usable_pairs_matches_frozen_result`) admits {(3,8),(7,6),
// (13,4),(13,8),(17,4),(17,8),(23,8)}; both k=4 targets sit inside the ff.rs
// degree-4 cap (El4). Recipe (session log 2026-12-18 07:38 entry): N4 =
// det(I - Phi^4) = #J(F_{47^4}); [N4]D0 = 0 always (Lagrange), so
// D1 = [N4/ell]D0 satisfies ell*D1 = 0; retry D0 until D1 != 0 => exact
// order ell.
// ---------------------------------------------------------------------------

/// #J(F_{47^4}) = det(I - Phi^4), exact in i128. The Phi^4 entries are small
/// on the frozen instance (|eigenvalue| = sqrt(47), so |entry| <= ~2.5e6),
/// making torsion.rs's i64 matrix path exact; both intermediate (Phi^2) and
/// final (Phi^4) entry bounds are asserted. The determinant goes through the
/// i128 Bareiss path because the value (~1.16e20) overflows i64. The test
/// `stage4_jacobian_order_ext4_cross_check` cross-checks this against the
/// root-of-unity identity below (two independent derivations).
pub fn jacobian_order_ext4_i128() -> i128 {
    let phi = torsion::frobenius_companion();
    let phi2 = torsion::mat_mul_exact(&phi, &phi);
    let phi4 = torsion::mat_mul_exact(&phi2, &phi2);
    let max_entry = |m: &[[i64; 6]; 6]| -> i128 {
        m.iter()
            .flat_map(|r| r.iter())
            .map(|&v| v.unsigned_abs() as i128)
            .max()
            .unwrap_or(0)
    };
    // i64 exactness guards: Phi^2 entries < 2^30 keep every product sum in
    // Phi^4 = Phi^2 * Phi^2 below 6 * 2^60 < 2^63.
    assert!(
        max_entry(&phi2) < 1i128 << 30,
        "Phi^2 entries left the i64-exact range"
    );
    assert!(
        max_entry(&phi4) < 1i128 << 40,
        "Phi^4 entries left the i64-exact range"
    );
    torsion::det_bareiss(&torsion::mat_sub_id(&phi4))
}

/// Root-of-unity cross-check for `jacobian_order_ext4_i128`, independent of
/// the matrix path: with f = the charpoly of Phi (degree 6, integer
/// coefficients), det(I - Phi^4) = prod over mu^4 = 1 of prod_i (1 - lambda_i
/// mu) = prod_mu mu^6 f(1/mu); mu^6 = 1 for mu^4 = 1, and the product
/// collapses to the real integer f(1) * f(-1) * |f(i)|^2. `l` is
/// `instance::EXPECTED_L` high-to-low (l[j] = coefficient of T^(6-j)), so
/// f(i) = (l6 - l4 + l2 - l0) + i*(l1 - l3 + l5).
pub fn jacobian_order_ext4_roots_of_unity() -> i128 {
    let f_at = |t: i128| -> i128 {
        let mut acc = 0i128;
        for j in 0..7 {
            acc = acc * t + EXPECTED_L[j];
        }
        acc
    };
    let re = EXPECTED_L[6] - EXPECTED_L[4] + EXPECTED_L[2] - EXPECTED_L[0];
    let im = EXPECTED_L[1] - EXPECTED_L[3] + EXPECTED_L[5];
    f_at(1) * f_at(-1) * (re * re + im * im)
}

/// An exact-order-`ell` point of J(F_{47^4}) from a start divisor D0, via
/// the ladder Q_j = [N4/ell^j] * D0 for j = 1..a, a = v_ell(N4). The first
/// nonzero rung has exact order ell: [ell] * Q_1 = [N4] * D0 = 0 (Lagrange),
/// and for j >= 2, [ell] * Q_j = Q_{j-1}, which is zero by the first-rung
/// choice, so [ell] * Q_j = 0 while Q_j != 0.
///
/// Why not the single scalar [N4/ell] * D0 (the previous recipe): it is
/// GLOBALLY VACUOUS for the frozen targets. The 13-Sylow of J(F_{47^4}) is
/// (Z/13)^2 (nullity(Phi^4 - I mod 13) = 2, a = v_13(N4) = 2), so
/// [N4/13] * D0 = 0 for EVERY D0; likewise for ell = 17 (a = 3, Sylow
/// (Z/289) x (Z/17)). Confirmed empirically by the 2026-12-18 suite run
/// (panic "no exact-order-13 point within 16 retries") and the scratch rank
/// scan. The old [m] * P0 retry family is structurally redundant on top of
/// that: [m] * ([N4/ell] * P0) stays in the cyclic group generated by P0,
/// so if one rung is zero all are. Returns None when every rung is zero
/// (D0's ell-primary component is trivial); the caller retries a fresh D0.
pub fn ell_torsion_point(
    c: &MumfordCurve<ExtField>,
    ell: u64,
    d0: &MumfordDiv<ExtField>,
) -> Option<MumfordDiv<ExtField>> {
    assert!(ell >= 2, "ell must be at least 2");
    let n4 = jacobian_order_ext4_i128();
    assert!(n4 > 0, "#J(F_{{47^4}}) must be positive");
    let ell128 = ell as i128;
    assert_eq!(n4 % ell128, 0, "ell must divide #J(F_{{47^4}})");
    // a = v_ell(N4): the number of ladder rungs.
    let mut a = 0u32;
    let mut pw = ell128;
    while n4 % pw == 0 {
        a += 1;
        pw *= ell128;
    }
    assert!(a >= 1, "ell divides N4 (checked above)");
    // Rung j uses the multiplier N4 / ell^j; j = 1..=a. For the frozen
    // targets (ell = 13, 17) every rung multiplier stays below 2^64; the
    // assert documents the u64 scalar_mul bound for other ell.
    let mut mult = n4 / ell128;
    for j in 1..=a {
        assert!(
            mult >= 1 && mult <= u64::MAX as i128,
            "rung {j}: N4/ell^{{j}} out of u64 range; scalar_mul needs an i128 path"
        );
        let qj = c.scalar_mul(mult as u64, d0);
        if !c.is_zero(&qj) {
            return Some(qj);
        }
        if j < a {
            mult /= ell128;
        }
    }
    None
}

mod tests {
    use super::*;
    use crate::ff::El4;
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

    /// hec_weil13 triple construction (PROTOCOL.md): given three affine
    /// places with distinct x-coordinates, the reduced divisor (u, v) with
    /// u = prod(x - x_i) monic and v interpolating y_i at the x_i (b_i =
    /// u / (x - x_i), v = sum b_i * y_i / b_i(x_i)). deg u == 3, u
    /// squarefree, v(x_i) = y_i => u | (f - v^2): a valid triple-point
    /// divisor, the input shape `lift`/`evaluate` require.
    fn triple_point_divisor<F: Field>(
        c: &MumfordCurve<F>,
        pts: &[(F::El, F::El)],
    ) -> MumfordDiv<F> {
        let f = &c.field;
        let mut u = vec![f.one()];
        for (x, _) in pts {
            u = poly_mul(f, &u, &vec![f.neg(x), f.one()]);
        }
        let mut v = vec![f.zero()];
        for (x, y) in pts {
            let lin = vec![f.neg(x), f.one()];
            let (b, r) = poly_div_rem(f, &u, &lin);
            assert!(
                poly_is_zero(f, &r),
                "triple construction: u / (x - x_i) must divide exactly"
            );
            let bx = poly_eval(f, &b, x);
            let coeff = f.mul(y, &f.inv(&bx));
            v = poly_add(f, &v, &poly_scale(f, &b, &coeff));
        }
        MumfordDiv { u, v }
    }

    /// Distinct-x affine places on the frozen curve over F_47, canonical
    /// y = min(y, P - y), ascending x — the hec_weil13 battery's place list
    /// shape (their run takes 16; 6 keeps the controls fast). The frozen
    /// septic has no F_47 roots (irreducible), so every place has y != 0.
    fn f47_places() -> Vec<(u64, u64)> {
        let pf = PrimeField::new(P);
        let mut out = Vec::new();
        for xv in 0..P {
            let x = pf.from_u64(xv);
            let fx = poly_eval(&pf, &C_F, &x);
            for yv in 0..P {
                let y = pf.from_u64(yv);
                if pf.mul(&y, &y) == fx {
                    out.push((xv, yv.min(P - yv)));
                    break;
                }
            }
            if out.len() == 6 {
                break;
            }
        }
        out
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

    // ---- Stage 3: WeilFn layer controls (hec_weil13 battery, adapted) ----

    #[test]
    fn weilfn_zero_divisor_constructs_unit() {
        let curve = MumfordCurve::round2_f47();
        let h = construct(&curve, &curve.zero()).expect("zero divisor must construct");
        assert_eq!(
            h,
            WeilFn {
                a: vec![curve.field.one()],
                b: vec![curve.field.zero()],
            }
        );
    }

    #[test]
    fn weilfn_construct_valid_h_on_f47_triples() {
        let curve = MumfordCurve::round2_f47();
        let pf = &curve.field;
        let places = f47_places();
        assert!(places.len() >= 3, "need at least 3 places, got {}", places.len());
        let pts: Vec<_> = places
            .iter()
            .take(6)
            .map(|&(x, y)| (pf.from_u64(x), pf.from_u64(y)))
            .collect();
        for i in 0..pts.len() {
            for j in i + 1..pts.len() {
                for k in j + 1..pts.len() {
                    let triple = [pts[i].clone(), pts[j].clone(), pts[k].clone()];
                    let d = triple_point_divisor(&curve, &triple);
                    assert!(curve.is_valid_divisor(&d));
                    assert_eq!(deg_isize(pf, &d.u), 3);
                    // #J(F_47) = 90523 is prime and 3 does not divide it, so
                    // J(F_47) has no 3-torsion and no nonzero triple-point
                    // divisor can support a valid H: construct must reject
                    // every generic triple (the zero-divisor unit case is
                    // covered by weilfn_zero_divisor_constructs_unit). The
                    // construct-success battery runs over F_{47^8} in stage 4.
                    assert!(
                        construct(&curve, &d).is_none(),
                        "no 3-torsion over F_47: construct must reject generic triples"
                    );
                }
            }
        }
    }

    #[test]
    fn weilfn_construct_rejects_deg_ne_3() {
        let (curve, divs) = f47_divisor_chain(&f47_points());
        let f = &curve.field;
        let mut rejected = 0;
        for d in &divs {
            if curve.is_zero(d) {
                // Chain D0 = P1 + P2 = P1 + (-P1) is the zero class: the zero
                // shortcut constructs the unit H = 1 (hec contract), covered
                // by weilfn_zero_divisor_constructs_unit.
                continue;
            }
            if deg_isize(f, &d.u) != 3 {
                assert!(
                    construct(&curve, d).is_none(),
                    "deg u != 3 divisor must not construct"
                );
                rejected += 1;
            }
        }
        assert!(rejected >= 1, "chain must contain a deg u != 3 divisor");
    }

    #[test]
    fn weilfn_evaluate_direct_gates_f47() {
        let curve = MumfordCurve::round2_f47();
        let pf = &curve.field;
        let places = f47_places();
        assert!(places.len() >= 6);
        let emb = |&(x, y): &(u64, u64)| (pf.from_u64(x), pf.from_u64(y));
        // Any WeilFn will do for the gate checks.
        let h = WeilFn {
            a: vec![pf.one()],
            b: vec![pf.zero(), pf.one()],
        };
        // Zero function divisor: evaluate and direct both return the unit 1
        // before any other gate (hec contract).
        let ev = evaluate(&curve, &curve.zero(), &h, &curve.zero()).expect("zero p => Some(1)");
        assert!(pf.is_zero(&pf.sub(&ev, &pf.one())));
        let dir = direct(&curve, &curve.zero(), &h, &[]).expect("zero p => Some(1)");
        assert!(pf.is_zero(&pf.sub(&dir, &pf.one())));
        // Nonzero function divisor over F_47 (no 3-torsion): construct rejects
        // every triple, so the evaluate-vs-direct identity cannot run here;
        // the gates below pin the None conditions instead. The full identity
        // lands in stage 4 over F_{47^8}.
        let func_pts = vec![emb(&places[0]), emb(&places[1]), emb(&places[2])];
        let p = triple_point_divisor(&curve, &func_pts);
        assert!(construct(&curve, &p).is_none());
        // Gate: deg u != 3 (a valid degree-1 target).
        let small = curve.from_point(&func_pts[0].0, &func_pts[0].1);
        assert!(curve.is_valid_divisor(&small));
        assert!(evaluate(&curve, &p, &h, &small).is_none());
        // Gate: invalid target (x - 1 does not divide f - 0^2: f(1) = 22 != 0).
        let x1 = pf.from_u64(1);
        let bad = MumfordDiv {
            u: vec![pf.neg(&x1), pf.one()],
            v: vec![pf.zero()],
        };
        assert!(!curve.is_valid_divisor(&bad));
        assert!(evaluate(&curve, &p, &h, &bad).is_none());
        // Gate: non-squarefree u. u = (x - x0)^2 (x - x1), v by CRT with the
        // Hensel lift of y0 at x0: f - v^2 == 0 mod (x - x0)^2 and at x1.
        let (x0v, y0v) = places
            .iter()
            .find(|&&(_, y)| y != 0)
            .copied()
            .expect("a place with y != 0");
        let (x1v, y1v) = places
            .iter()
            .filter(|&&(x, _)| x != x0v)
            .next()
            .copied()
            .expect("a second place");
        let x0 = pf.from_u64(x0v);
        let y0 = pf.from_u64(y0v);
        let x1p = pf.from_u64(x1v);
        let y1 = pf.from_u64(y1v);
        let df: Vec<_> = (1..C_F.len())
            .map(|i| pf.mul(&pf.from_u64(i as u64), &C_F[i]))
            .collect();
        let c = pf.mul(&poly_eval(pf, &df, &x0), &pf.inv(&pf.mul(&pf.from_u64(2), &y0)));
        // v = y0 + c (x - x0) + e (x - x0)^2 with v(x1) = y1.
        let dx = pf.sub(&x1p, &x0);
        let e = pf.mul(
            &pf.sub(&pf.sub(&y1, &y0), &pf.mul(&c, &dx)),
            &pf.inv(&pf.mul(&dx, &dx)),
        );
        let u_lin1 = vec![pf.neg(&x0), pf.one()];
        let u = poly_mul(
            pf,
            &poly_mul(pf, &u_lin1, &u_lin1),
            &vec![pf.neg(&x1p), pf.one()],
        );
        let v = vec![
            pf.add(
                &pf.sub(&y0, &pf.mul(&c, &x0)),
                &pf.mul(&e, &pf.mul(&x0, &x0)),
            ),
            pf.sub(&c, &pf.mul(&pf.from_u64(2), &pf.mul(&e, &x0))),
            e.clone(),
        ];
        let ns = MumfordDiv { u, v };
        assert!(curve.is_valid_divisor(&ns), "CRT/Hensel divisor must be valid");
        assert_eq!(deg_isize(pf, &ns.u), 3);
        assert!(!poly_squarefree(pf, &ns.u), "u must be non-squarefree");
        assert!(evaluate(&curve, &p, &h, &ns).is_none());
        // direct gate: p.u(x_i) = 0 at a place of p itself.
        assert!(direct(&curve, &p, &h, &func_pts).is_none());
    }

    #[test]
    fn weilfn_valid_h_degree_gates_f47() {
        let curve = MumfordCurve::round2_f47();
        let pf = &curve.field;
        let places = f47_places();
        let pts: Vec<_> = places
            .iter()
            .take(3)
            .map(|&(x, y)| (pf.from_u64(x), pf.from_u64(y)))
            .collect();
        let d = triple_point_divisor(&curve, &pts);
        // No valid H exists over F_47 at all (#J(F_47) = 90523 prime, no
        // 3-torsion), so the hec corruption control (bad.a += one breaks the
        // vanishing condition) has nothing to corrupt here; it lands in stage
        // 4 over F_{47^8}. The degree gates of valid_h run without construct.
        let h_deg_b_zero = WeilFn {
            a: vec![pf.one()],
            b: vec![pf.zero()],
        };
        assert!(!valid_h(&curve, &d, &h_deg_b_zero), "deg b != 1 must fail");
        let h_deg_a_big = WeilFn {
            a: vec![
                pf.zero(),
                pf.zero(),
                pf.zero(),
                pf.zero(),
                pf.zero(),
                pf.one(),
            ],
            b: vec![pf.zero(), pf.one()],
        };
        assert!(!valid_h(&curve, &d, &h_deg_a_big), "deg a > 4 must fail");
    }

    #[test]
    fn weilfn_norm_controls_f47() {
        let curve = MumfordCurve::round2_f47();
        let pf = &curve.field;
        let places = f47_places();
        assert!(places.len() >= 6);
        let emb = |&(x, y): &(u64, u64)| (pf.from_u64(x), pf.from_u64(y));
        let x_pts = vec![emb(&places[0]), emb(&places[1]), emb(&places[2])];
        let x = triple_point_divisor(&curve, &x_pts);
        // hec battery L429-431: norm(1, u) = 1, norm(u, u) = 0, norm(c, u) = c^3.
        assert_eq!(norm(pf, &vec![pf.one()], &x.u), pf.one());
        assert!(pf.is_zero(&norm(pf, &x.u, &x.u)));
        let seven = pf.from_u64(7);
        assert_eq!(norm(pf, &vec![seven.clone()], &x.u), pf.pow(&seven, 3));
        // hec battery L435: norm(hv, u) == resultant(u, hv mod u). For monic u
        // the identity holds for ARBITRARY hv (both sides are the product of hv
        // over the roots of u), so a hand-crafted h suffices: over F_47 no
        // divisor has a valid H to construct (no 3-torsion), and the
        // disjoint-divisor construction the hec battery uses cannot run here.
        let h: WeilFn<PrimeField> = WeilFn {
            a: vec![pf.one(), pf.one()],
            b: vec![pf.zero(), pf.one()],
        };
        let hv = poly_add(pf, &h.a, &poly_mul(pf, &h.b, &x.v));
        let hv_mod = poly_mod(pf, &hv, &x.u);
        assert_eq!(norm(pf, &hv, &x.u), resultant(pf, &x.u, &hv_mod));
    }

    #[test]
    fn weilfn_frobh_fixes_f47_rational_functions() {
        let curve = MumfordCurve::round2_f47();
        let pf = &curve.field;
        // Over F_47 no divisor has a valid H to construct (#J(F_47) = 90523 is
        // prime, no 3-torsion), but frobh is coefficient-wise and p-explicit:
        // over a prime field the coefficient-wise 47th power is the identity
        // (Fermat), so it fixes ANY WeilFn — the control needs no divisor.
        let h = WeilFn {
            a: vec![pf.from_u64(3), pf.from_u64(5)],
            b: vec![pf.from_u64(7), pf.from_u64(11)],
        };
        assert_eq!(frobh(pf, &h, P), h);
    }

    #[test]
    fn weilfn_ext4_gates_and_embed_rejection() {
        // Base change of the stage-3 layer to F_{47^4}: the divisor gates
        // and rejections carry over unchanged. The full construct-success
        // battery (3-torsion kernel divisors, evaluate/direct identity) is
        // stage 4.
        let curve = MumfordCurve::round2_ext4();
        let ef = &curve.field;
        let places = f47_places();
        assert!(places.len() >= 6);
        let emb = |&(x, y): &(u64, u64)| (ef.from_u64(x), ef.from_u64(y));
        let func_pts = vec![emb(&places[0]), emb(&places[1]), emb(&places[2])];
        let p = triple_point_divisor(&curve, &func_pts);
        assert!(curve.is_valid_divisor(&p));
        assert_eq!(deg_isize(ef, &p.u), 3);
        // Gate: deg u != 3 rejects regardless of field (lift gate).
        let small = curve.from_point(&func_pts[0].0, &func_pts[0].1);
        assert!(curve.is_valid_divisor(&small));
        assert!(
            construct(&curve, &small).is_none(),
            "deg u != 3 divisor must not construct"
        );
        // Zero divisor: construct returns the unit H (hec contract). Note
        // valid_h is NOT run on the zero divisor: it requires deg b == 1 and
        // a lift, which the zero shortcut skips (hec's own battery only
        // checks the unit form).
        let h0 = construct(&curve, &curve.zero()).expect("zero divisor must construct");
        assert_eq!(h0.a, vec![ef.one()]);
        assert_eq!(h0.b, vec![ef.zero()]);
        // Generic triple: construct succeeds exactly when the divisor class
        // is 3-torsion. The frozen usable set has (3,8) but not (3,4):
        // 3 | 47^4 - 1, so the exclusion means the 3-rank of J(F_{47^4})
        // is < 2 (torsion.rs scan). Compute the exact rank here and branch:
        // rank 0 gives an unconditional None; rank 1 leaves a generic triple
        // not guaranteed to be rejected, so only the constructive contract
        // Some => valid_h is asserted (which construct itself guarantees).
        let phi = crate::torsion::frobenius_companion();
        let minus = crate::torsion::mat_sub_id(&crate::torsion::mat_pow(&phi, 4));
        let r = crate::torsion::nullity_mod(&minus, 3);
        assert!(r <= 1, "frozen scan: 3-rank of J(F_47^4) must be < 2");
        match construct(&curve, &p) {
            None if r == 0 => {}
            Some(h) => assert!(valid_h(&curve, &p, &h)),
            None => {}
        }
    }

    // ---- Stage 4(i): torsion generation over F_{47^4} ----

    /// Two independent computations of #J(F_{47^4}) must agree: the matrix
    /// det(I - Phi^4) through the torsion.rs i64/i128 path, and the
    /// root-of-unity identity f(1) f(-1) |f(i)|^2 over the frozen charpoly.
    /// Then the structure facts the ladder fix rests on (scratch-verified
    /// 2026-12-18, now in-crate): 90523 is prime, so no ell in {13, 17}
    /// divides #J(F_47) -- F_47-rational points never carry the target
    /// torsion, and starts must live in F_{47^4} \ F_47. v_13(N4) = 2 and
    /// v_17(N4) = 3, matching the companion nullities nullity(Phi^4 - I
    /// mod ell) = 2 (Sylow (Z/13)^2, (Z/289) x (Z/17)); the ladder rungs
    /// j = 1..a are then the only route to exact-order-ell points.
    #[test]
    fn stage4_jacobian_order_ext4_cross_check() {
        let n4 = jacobian_order_ext4_i128();
        let alt = jacobian_order_ext4_roots_of_unity();
        assert_eq!(
            n4,
            alt,
            "matrix det and root-of-unity identity must agree"
        );
        // f(1) = sum of charpoly coefficients = #J(F_47).
        let f1: i128 = EXPECTED_L.iter().sum();
        assert_eq!(f1, crate::instance::EXPECTED_J_ORDER);

        // 90523 is prime (trial division; sqrt(90523) < 301).
        let j = crate::instance::EXPECTED_J_ORDER as i128;
        assert!(j > 1);
        let mut d = 2i128;
        while d * d <= j {
            assert_ne!(j % d, 0, "#J(F_47) must be prime");
            d += 1;
        }
        // Neither target prime divides #J(F_47): F_47-rational starts are
        // useless for the ladder (their order divides 90523).
        assert_ne!(j % 13, 0, "13 must not divide 90523");
        assert_ne!(j % 17, 0, "17 must not divide 90523");
        // v_13(N4) = 2, v_17(N4) = 3 exactly.
        assert_eq!(n4 % 169, 0, "13^2 must divide N4");
        assert_ne!(n4 % 2197, 0, "v_13(N4) = 2 exactly");
        assert_eq!(n4 % 4913, 0, "17^3 must divide N4");
        assert_ne!(n4 % 83521, 0, "v_17(N4) = 3 exactly");

        // Sylow structure via the companion matrix: rank-2 ell-torsion for
        // both targets, i.e. the 13-Sylow is (Z/13)^2 and the 17-Sylow is
        // (Z/289) x (Z/17) (rank 2 <= v_ell caps both from above).
        let phi = crate::torsion::frobenius_companion();
        let minus = crate::torsion::mat_sub_id(&crate::torsion::mat_pow(&phi, 4));
        assert_eq!(
            crate::torsion::nullity_mod(&minus, 13),
            2,
            "frozen: rank of J[13](F_47^4) is 2"
        );
        assert_eq!(
            crate::torsion::nullity_mod(&minus, 17),
            2,
            "frozen: rank of J[17](F_47^4) is 2"
        );
        // Usable-pair condition ell | 47^4 - 1 for the two T4 targets, the
        // k = 4 slice of the frozen scan torsion.rs asserts in full
        // ({(3,8),(7,6),(13,4),(13,8),(17,4),(17,8),(23,8)}).
        for &ell in &[13i64, 17i64] {
            assert_eq!(
                crate::torsion::pow_mod(P as i64, 4, ell),
                1,
                "usable pair (ell, 4) needs ell | 47^4 - 1"
            );
        }
    }

    /// Tonelli-Shanks square root over F_{47^4} (test-local: ff.rs is
    /// read_shared and carries no sqrt). q - 1 = 4879680 = 2^6 * 3 * 5 * 13
    /// * 17 * 23, so the 2-adic part is s = 6 and Q = 76245; the
    /// nonresidue is found by the Euler criterion. It MUST lie outside F_47:
    /// every a in F_47^* has a^(q-1) = a^(46 * 53040) = (a^46)^53040 = 1,
    /// so all embedded small integers are residues (the first version of
    /// this search over k = 2..64 failed exactly that way; 2026-12-18 suite
    /// run). Search z = [c0, c1, 0, 0] with c1 >= 2 instead. Loop invariant:
    /// with (m, c, t, r) the state, c^(2^m) = 1, r^2 = a * t and
    /// t^(2^(m-1)) = 1 (initially a^((q-1)/2) = 1; preserved because
    /// c^(2^(m-1)) = z^((q-1)/2) = -1 and t^(2^(m-1)) = -1 at the step,
    /// whose product is 1). So the least i with t^(2^i) = 1 always
    /// satisfies i < m; the assert below catches any drift.
    fn ts_sqrt(ext: &ExtField, a: &El4) -> Option<El4> {
        if ext.is_zero(a) {
            return Some(ext.zero());
        }
        let q = ext.order();
        let exp_half = (q - 1) / 2;
        let one = ext.one();
        if ext.pow(a, exp_half) != one {
            return None;
        }
        let mut s = 0u32;
        let mut big_q = q - 1;
        while big_q % 2 == 0 {
            big_q /= 2;
            s += 1;
        }
        let mut z = None;
        'zsearch: for c1 in 2..47u64 {
            for c0 in 0..47u64 {
                let zk = El4([c0, c1, 0, 0]);
                if ext.pow(&zk, exp_half) == ext.neg(&one) {
                    z = Some(zk);
                    break 'zsearch;
                }
            }
        }
        let z = z.expect("no nonresidue of the form [c0, c1, 0, 0] in F_{47^4}");
        let mut m = s;
        let mut c = ext.pow(&z, big_q);
        let mut t = ext.pow(a, big_q);
        let mut r = ext.pow(a, (big_q + 1) / 2);
        loop {
            if t == one {
                return Some(r);
            }
            let mut i = 1u32;
            let mut tt = ext.mul(&t, &t);
            while i < m && tt != one {
                tt = ext.mul(&tt, &tt);
                i += 1;
            }
            assert!(
                i < m,
                "TS invariant broken: expected t^(2^i) = 1 with i < m"
            );
            let b = ext.pow(&c, 1u64 << (m - i - 1));
            m = i;
            c = ext.mul(&b, &b);
            t = ext.mul(&t, &c);
            r = ext.mul(&r, &b);
        }
    }

    /// Exact-order-ell torsion generation for both frozen k=4 targets. The
    /// previous recipe (single scalar [N4/ell]D0 over F_47-rational starts)
    /// is vacuous twice over: [N4/13]D0 = 0 for EVERY D0 because the
    /// 13-Sylow is (Z/13)^2 (a = v_13(N4) = 2), and F_47-rational points
    /// have order dividing 90523 (prime), with 90523 * 13^2 | N4, so even
    /// the ladder kills them. The 2026-12-18 suite run confirmed the panic
    /// "no exact-order-13 point within 16 retries" (session log 13:35:00Z).
    ///
    /// Fix: the ladder Q_j = [N4/ell^j]D0 over NON-F_47 starts. Starts are
    /// enumerated deterministically: x = [c0, c1, 0, 0] with c1 in 1..47
    /// (pins x outside F_47 = {[c,0,0,0]}), c0 in 0..47; y is a
    /// Tonelli-Shanks sqrt of f(x) over F_{47^4} (nonresidues skipped).
    /// Expected number of valid starts before a hit is ~2 per ell (each
    /// valid start fails with probability ~1/169 for ell = 13, ~1/4913 for
    /// ell = 17); the enumeration is bounded by 46 * 47 = 2162 x-values
    /// with an explicit assertion. Asserts ell*D1 = 0, D1 != 0, and exact
    /// order ell (all lower multiples nonzero — direct check of the
    /// scalar_mul path).
    #[test]
    fn stage4_ell_torsion_points_ext4() {
        let curve = MumfordCurve::round2_ext4();
        let ext = &curve.field;
        // found[slot] = (ell, D1) for ell in {13, 17}; slot 0/1.
        let mut found: [Option<(u64, MumfordDiv<ExtField>)>; 2] = [None, None];
        let mut valid_starts = 0usize;
        'starts: for c1 in 1..47u64 {
            for c0 in 0..47u64 {
                let x = El4([c0, c1, 0, 0]);
                let fx = poly_eval(ext, &curve.f, &x);
                let Some(y) = ts_sqrt(ext, &fx) else {
                    continue;
                };
                let d0 = curve.from_point(&x, &y);
                assert!(curve.is_valid_divisor(&d0));
                valid_starts += 1;
                for (slot, ell) in [0usize, 1].into_iter().zip([13u64, 17u64]) {
                    if found[slot].is_some() {
                        continue;
                    }
                    if let Some(d1) = ell_torsion_point(&curve, ell, &d0) {
                        found[slot] = Some((ell, d1));
                        if found.iter().all(|f| f.is_some()) {
                            break 'starts;
                        }
                    }
                }
            }
        }
        assert!(
            found.iter().all(|f| f.is_some()),
            "no exact-order-13/17 point within {valid_starts} valid starts"
        );
        for (slot, ell) in [0usize, 1].into_iter().zip([13u64, 17u64]) {
            let (_e, d1) = found[slot].as_ref().expect("found above");
            assert!(!curve.is_zero(d1), "D1 must be nonzero");
            assert!(
                curve.is_zero(&curve.scalar_mul(ell, d1)),
                "ell*D1 must be zero"
            );
            for m in 1..ell {
                assert!(
                    !curve.is_zero(&curve.scalar_mul(m, d1)),
                    "order must be exactly {ell}"
                );
            }
        }
    }

    /// Deterministic search for an exact-order-ell point of J(F_{47^4}) over
    /// non-F_47 starts: x = [c0, c1, 0, 0] with c1 in 1..47 (pins x outside
    /// F_47 = {[c,0,0,0]}), c0 in 0..47; y a Tonelli-Shanks sqrt of f(x)
    /// (nonresidues skipped). Bounded: 46*47 = 2162 x-values. Shared by the
    /// stage-4(iii) smoke test and the support-rationality probe; the torsion
    /// generation test runs its own enumeration so it can cross-check both
    /// targets in one pass.
    fn find_torsion_ext4(ell: u64) -> Option<MumfordDiv<ExtField>> {
        let curve = MumfordCurve::round2_ext4();
        let ext = &curve.field;
        for c1 in 1..47u64 {
            for c0 in 0..47u64 {
                let x = El4([c0, c1, 0, 0]);
                let fx = poly_eval(ext, &curve.f, &x);
                let Some(y) = ts_sqrt(ext, &fx) else {
                    continue;
                };
                let d0 = curve.from_point(&x, &y);
                if let Some(d1) = ell_torsion_point(&curve, ell, &d0) {
                    return Some(d1);
                }
            }
        }
        None
    }

    /// Deterministic search for an exact-order-ell point y of J(F_{47^4}) that
    /// is INDEPENDENT of a fixed point x (y not in <x>), from the same
    /// non-F_47 start enumeration as `find_torsion_ext4`. Needed because the
    /// 13-Sylow is (Z/13)^2: a single ladder start can land in <x>, and the
    /// Weil pairing battery needs a non-degenerate pair. The dependence test
    /// is class equality, `is_zero(add([k]x, -d1))` for k in 0..ell: `add`
    /// fully reduces (monic, deg v < deg u, deg u <= GENUS, u | f - v^2), the
    /// zero class has the unique representative (1, 0), and `scalar_mul`
    /// outputs canonical reduced representatives (f irreducible over F_{47^4},
    /// deg u <= 3), so the test is representation-independent. `skip` drops
    /// the first `skip` independent candidates (collision / accidental-equality
    /// regeneration); P(dependent | nonzero) = 12/168 = 1/14 for ell = 13, so
    /// a valid y is found in ~1-2 starts.
    fn find_independent_torsion_ext4(
        ell: u64,
        x: &MumfordDiv<ExtField>,
        skip: u32,
    ) -> Option<MumfordDiv<ExtField>> {
        let curve = MumfordCurve::round2_ext4();
        let ext = &curve.field;
        let mut found = 0u32;
        for c1 in 1..47u64 {
            for c0 in 0..47u64 {
                let xval = El4([c0, c1, 0, 0]);
                let fx = poly_eval(ext, &curve.f, &xval);
                let Some(y) = ts_sqrt(ext, &fx) else {
                    continue;
                };
                let d0 = curve.from_point(&xval, &y);
                let Some(d1) = ell_torsion_point(&curve, ell, &d0) else {
                    continue;
                };
                // d1 in <x> iff [k]x = d1 for some k in 0..ell.
                let dependent = (0..ell).any(|k| {
                    let kx = curve.scalar_mul(k, x);
                    curve.is_zero(&curve.add(&kx, &curve.neg(&d1)))
                });
                if dependent {
                    continue;
                }
                if found < skip {
                    found += 1;
                    continue;
                }
                return Some(d1);
            }
        }
        None
    }

    /// Smoke test for stage 4(iii): gates + normalization only; the evaluation
    /// identity g_x(D_y)/g_y(D_x) and the full battery land in stage 4(iv).
    /// Torsion input uses the non-F_47 ladder route (the F_47-rational family
    /// is vacuous: order | 90523, prime; see stage4_ell_torsion_points_ext4).
    #[test]
    fn stage4iii_construct_g_ell_smoke_ext4() {
        let curve = MumfordCurve::round2_ext4();
        // 13-torsion point (primary T4 target; ell | N4 asserted inside).
        let d = find_torsion_ext4(13)
            .expect("13-torsion point within the bounded start enumeration");
        assert!(curve.is_valid_divisor(&d));
        assert!(!curve.is_zero(&d));
        let g =
            construct_g_ell(&curve, &d, 13, true).expect("g-construction passes all gates");
        let du = deg_isize(&curve.field, &d.u) as usize;
        assert!(du >= 1 && du <= GENUS);
        let m = 13 * du;
        // Pole bounds of the emitted basis: 2*deg a <= m, 2*deg b + 7 <= m.
        assert!(deg_isize(&curve.field, &g.a) <= m as isize / 2);
        assert!(deg_isize(&curve.field, &g.b) <= (m as isize - 7) / 2);
        // u_g(0) = 1 normalization (parity rule; the full-divisor degree argument
        // guarantees nonzero, and the constructor divides it out).
        let u0 = if m % 2 == 0 {
            coeff_at(&curve.field, &g.a, m / 2)
        } else {
            coeff_at(&curve.field, &g.b, (m - 7) / 2)
        };
        assert!(
            curve.field.is_zero(&curve.field.sub(&u0, &curve.field.one())),
            "u_g(0) must be 1 after normalization"
        );
        // Zero-divisor branch mirrors stage-3 `construct`: unit function.
        let h0 = construct_g_ell(&curve, &curve.zero(), 13, true).expect("zero divisor => unit");
        assert!(poly_is_zero(&curve.field, &h0.b));
        assert_eq!(h0.a, vec![curve.field.one()]);
    }

    /// Stage-4 support-rationality probe. For a generated exact-order-ell
    /// torsion point D1 over F_{47^4} (ladder route over non-F_47 starts --
    /// see stage4_ell_torsion_points_ext4), read its canonical Mumford rep
    /// (U, V) and probe two facts the evaluation design relies on:
    ///   (a) splitting of U over F_{47^4}: deg gcd(U, x^q - x mod U), with
    ///       q = 47^4, is the number of F_{47^4}-rational roots of U; it
    ///       equals deg U iff U is a product of distinct linear factors.
    ///       The norm-based evaluation route does NOT depend on the outcome;
    ///       the result is recorded empirically before any evaluation code.
    ///   (b) Frobenius stability under sigma(c) = c^47 coefficient-wise. The
    ///       canonical rep of a nonzero ell-torsion class is NEVER literally
    ///       sigma-fixed: J(F_47) has prime order 90523 and ell in {13, 17}
    ///       does not divide it, so the class lies outside J(F_47) =
    ///       J(F_{47^4})^sigma, and canonical Mumford reps are unique.
    ///       Whether U alone is sigma-fixed is RECORDED, not assumed: a root
    ///       orbit of size 2 (a quadratic factor over F_47) is compatible
    ///       with U^sigma = U while V^sigma != V.
    #[test]
    fn stage4_support_rationality_probe_ext4() {
        let curve = MumfordCurve::round2_ext4();
        let ext = &curve.field;
        let q: u64 = 47u64.pow(4);
        for &ell in &[13u64, 17u64] {
            let d1 = find_torsion_ext4(ell)
                .unwrap_or_else(|| panic!("no exact-order-{ell} point within the bounded start enumeration"));
            let u = &d1.u;
            let v = &d1.v;
            let deg_u = deg_isize(ext, u);

            // (a) number of F_{47^4}-rational roots of U: gcd with x^q - x.
            let xq = crate::poly::poly_powmod_x(ext, q, u);
            let xq_minus_x = poly_sub(ext, &xq, &[ext.zero(), ext.one()]);
            // poly_xgcd returns (g, s, t) with g monic and s*a + t*b = g.
            let (g, _s, _t) = poly_xgcd(ext, u, &xq_minus_x);
            let n_roots = deg_isize(ext, &g);

            // (b) Frobenius action on the canonical rep.
            let u_sig: Vec<_> = u.iter().map(|c| ext.pow(c, 47)).collect();
            let v_sig: Vec<_> = v.iter().map(|c| ext.pow(c, 47)).collect();
            let u_fixed = u_sig == *u;
            let rep_fixed = u_fixed && v_sig == *v;

            println!(
                "stage4_probe ell={ell}: deg U = {deg_u}, F_q-rational roots of U = {n_roots}, U^sigma == U: {u_fixed}, (U,V)^sigma == (U,V): {rep_fixed}"
            );

            // Sound assertions only: root count in range, rep not sigma-fixed.
            assert!(
                n_roots >= 0 && (n_roots as usize) <= deg_u.max(0) as usize,
                "root count must lie in [0, deg U]"
            );
            assert!(
                !rep_fixed,
                "canonical rep of a nonzero ell-torsion class must not be sigma-fixed"
            );
        }
    }

    /// Stage-4(iv) Weil-pairing battery (design pinned in the 2026-12-18
    /// T13:09:00Z session-log entry and scratchpad/stage4iv_design.md).
    /// ell = 13 primary; x, y are independent exact-order-ell points of
    /// J(F_{47^4}); e = weil_pairing. e(x,x) is excluded throughout (the
    /// kernel condition forces 0/0). Collisions (weil_pairing None: a zero
    /// norm from overlapping supports) are recorded via eprintln and skipped
    /// per the design.
    ///
    /// B1  e^ell = 1 (Weil reciprocity; the u_g(0) = 1 normalization makes
    ///     the plain-norm evaluation complete).
    /// B2  e(x,y) * e(y,x) = 1 (antisymmetry; odd ell => e(y,x) = e(x,y)^-1).
    /// B3  e([k]x, y) = e^k for k = 0..ell-1 (bilinearity in the first
    ///     argument; k = 0 via the zero-divisor unit branch).
    /// B4  non-degeneracy: y independent of x (dependence witness) and
    ///     e(x,y) != 1.
    /// B5  e([m]x, y) = e^m for m = 2, 3.
    /// B6  NEGATIVE CONTROL: normalize = false (no u_g(0) division) must FAIL
    ///     e^ell = 1, proving the infinity correction is genuinely needed. Own
    ///     y-regeneration loop (<= 8 tries); never mutates the main dy.
    /// B7  (Frobenius behavior of the value) optional, not gated.
    #[test]
    fn stage4iv_weil_pairing_battery_ext4() {
        const ELL: u64 = 13;
        const ELL_US: usize = 13;
        let curve = MumfordCurve::round2_ext4();
        let ext = &curve.field;

        // x = first exact-order-ell point; y = an independent one with a
        // non-colliding pairing (regenerate on collision).
        let dx = find_torsion_ext4(ELL)
            .unwrap_or_else(|| panic!("no exact-order-{ELL} point within the bounded start enumeration"));
        let mut skip = 0u32;
        let (dy, e) = loop {
            let dyc = find_independent_torsion_ext4(ELL, &dx, skip)
                .unwrap_or_else(|| panic!("no independent exact-order-{ELL} point found"));
            if let Some(v) = weil_pairing(&curve, &dx, &dyc, ELL_US) {
                break (dyc, v);
            }
            eprintln!("stage4iv battery: main collision at skip={skip}, regenerating y");
            skip += 1;
            assert!(skip <= 8, "more than 8 main collisions");
        };

        // B1: e^ell = 1.
        assert_eq!(ext.pow(&e, ELL), ext.one(), "B1: e^ell must be 1");

        // B2: e(x,y) * e(y,x) = 1.
        let e_rev = weil_pairing(&curve, &dy, &dx, ELL_US)
            .unwrap_or_else(|| panic!("weil_pairing None for the reversed pair"));
        assert_eq!(ext.mul(&e, &e_rev), ext.one(), "B2: e(x,y)*e(y,x) must be 1");

        // B3: e([k]x, y) = e^k for k = 0..ell-1.
        for k in 0..ELL_US {
            let kx = curve.scalar_mul(k as u64, &dx);
            let ek = match weil_pairing(&curve, &kx, &dy, ELL_US) {
                Some(v) => v,
                None => {
                    eprintln!("stage4iv battery: B3 k={k} collision, skipped");
                    continue;
                }
            };
            assert_eq!(ek, ext.pow(&e, k as u64), "B3: e([k]x,y) must equal e^k (k={k})");
        }

        // B4: non-degeneracy.
        let dependent = (0..ELL_US).any(|k| {
            let kx = curve.scalar_mul(k as u64, &dx);
            curve.is_zero(&curve.add(&kx, &curve.neg(&dy)))
        });
        assert!(!dependent, "B4: y must be independent of x");
        assert_ne!(e, ext.one(), "B4: e(x,y) must not be 1");

        // B5: e([m]x, y) = e^m for m = 2, 3.
        for &m in &[2u64, 3u64] {
            let mx = curve.scalar_mul(m, &dx);
            let em = match weil_pairing(&curve, &mx, &dy, ELL_US) {
                Some(v) => v,
                None => {
                    eprintln!("stage4iv battery: B5 m={m} collision, skipped");
                    continue;
                }
            };
            assert_eq!(em, ext.pow(&e, m), "B5: e([m]x,y) must equal e^m (m={m})");
        }

        // B6: NEGATIVE CONTROL (normalize = false): the plain-norm ratio must
        // NOT satisfy e^ell = 1 (the infinity correction is genuinely needed).
        {
            let mut ctrl_dy = dy.clone();
            let mut ctrl_skip = 0u32;
            let mut passed = false;
            for _ in 0..8u32 {
                let gx = construct_g_ell(&curve, &dx, ELL_US, false)
                    .expect("B6: construct_g_ell(dx) failed");
                let gy = construct_g_ell(&curve, &ctrl_dy, ELL_US, false)
                    .expect("B6: construct_g_ell(ctrl_dy) failed");
                let hx = poly_add(ext, &gx.a, &poly_mul(ext, &gx.b, &ctrl_dy.v));
                let hy = poly_add(ext, &gy.a, &poly_mul(ext, &gy.b, &dx.v));
                let num = norm(ext, &hx, &ctrl_dy.u);
                let den = norm(ext, &hy, &dx.u);
                if ext.is_zero(&num) || ext.is_zero(&den) {
                    eprintln!("stage4iv battery: B6 collision, regenerating control y");
                    ctrl_skip += 1;
                    ctrl_dy = find_independent_torsion_ext4(ELL, &dx, ctrl_skip)
                        .expect("B6: no independent y for control");
                    continue;
                }
                let e_plain = ext.mul(&num, &ext.inv(&den));
                if ext.pow(&e_plain, ELL) == ext.one() {
                    eprintln!("stage4iv battery: B6 plain ratio passed accidentally, regenerating");
                    ctrl_skip += 1;
                    ctrl_dy = find_independent_torsion_ext4(ELL, &dx, ctrl_skip)
                        .expect("B6: no independent y for control");
                    continue;
                }
                passed = true;
                break;
            }
            assert!(passed, "B6: plain ratio never failed e^ell = 1 in 8 tries");
        }
    }

    /// B1 diagnostic (first battery run failed with e^13 = -1 exactly,
    /// El4([46,0,0,0])): pins the analytic reciprocity diagnosis natively.
    /// Checks: (1) deg u_x, deg u_y; (2) parity-rule u_g(0) of the UNNORMALIZED
    /// g (nonzero) and = 1 after normalization; (3) g_x vanishes at D_x;
    /// (4) kernel condition A_x + B_x*W_ell = 0 mod u_x^ell; (5) the plain
    /// normalized ratio satisfies the tame-symbol law e_plain^ell =
    /// (-1)^{d_x d_y} (inline), and weil_pairing returns the corrected value
    /// e = (-1)^{d_x d_y} * e_plain with e^ell = 1; (6) scan of independent
    /// pairs: every corrected value is a primitive ell-th root.
    #[test]
    fn stage4_diag_b1() {
        const ELL: u64 = 13;
        const ELL_US: usize = 13;
        let curve = MumfordCurve::round2_ext4();
        let ext = &curve.field;

        let dx = find_torsion_ext4(ELL).expect("no exact-order-13 point");
        let du_x = deg_isize(ext, &dx.u);
        let dy0 = find_independent_torsion_ext4(ELL, &dx, 0).expect("no independent point");
        let du_y = deg_isize(ext, &dy0.u);
        println!("deg u_x = {du_x}, deg u_y = {du_y}");
        assert!(du_x >= 1 && du_y >= 1, "nonzero torsion divisors need deg u >= 1");

        // (2) parity-rule u_g(0) of the unnormalized g, then the normalized one.
        let parity_u0 = |g: &WeilFn<ExtField>, m: usize| -> El4 {
            let nx = m / 2 + 1;
            let ny = (m - 7) / 2 + 1;
            if m % 2 == 0 {
                coeff_at(ext, &g.a, nx - 1)
            } else {
                coeff_at(ext, &g.b, ny - 1)
            }
        };
        let m_x = ELL_US * du_x as usize;
        let m_y = ELL_US * du_y as usize;
        let gx = construct_g_ell(&curve, &dx, ELL_US, false).expect("g_x construction failed");
        let gy = construct_g_ell(&curve, &dy0, ELL_US, false).expect("g_y construction failed");
        let u0_x = parity_u0(&gx, m_x);
        let u0_y = parity_u0(&gy, m_y);
        println!("u_g(0) unnormalized: x = {u0_x:?}, y = {u0_y:?}");
        let gxn = construct_g_ell(&curve, &dx, ELL_US, true).expect("g_x normalized failed");
        let u0_xn = parity_u0(&gxn, m_x);
        println!("u_g(0) normalized: x = {u0_xn:?} (must be 1)");
        assert!(!ext.is_zero(&u0_x) && !ext.is_zero(&u0_y), "parity-rule u_g(0) must be nonzero");
        assert_eq!(u0_xn, ext.one(), "normalized u_g(0) must be 1");

        // (3) g_x vanishes at D_x: u_x | (A_x + B_x*V_x).
        let hx = poly_add(ext, &gx.a, &poly_mul(ext, &gx.b, &dx.v));
        let vanishes = poly_is_zero(ext, &poly_mod(ext, &hx, &dx.u));
        println!("g_x vanishes at D_x (u_x | A_x + B_x*V_x): {vanishes}");
        assert!(vanishes, "g_x must vanish at D_x");

        // (4) kernel condition A_x + B_x*W_ell = 0 mod u_x^ell.
        let w = lift_ell(&curve, &dx, ELL_US).expect("lift_ell(dx) failed");
        let u_ell = poly_pow(ext, &dx.u, ELL_US);
        let ker = poly_mod(ext, &poly_add(ext, &gx.a, &poly_mul(ext, &gx.b, &w)), &u_ell);
        let kernel_ok = poly_is_zero(ext, &ker);
        println!("kernel condition mod u_x^ell: {kernel_ok}");
        assert!(kernel_ok, "kernel condition A + B*W_ell = 0 mod u^ell must hold");

        // (5) Tame-symbol law for the plain normalized ratio (inline,
        // normalize = true): e_plain^ell = (-1)^{d_x d_y}. Leading Laurent
        // coefficient of y at inf is +1, so parity-rule normalization IS the
        // true normalization; m = ell*d is odd here.
        let gx_n = construct_g_ell(&curve, &dx, ELL_US, true).expect("normalized g_x failed");
        let gy_n = construct_g_ell(&curve, &dy0, ELL_US, true).expect("normalized g_y failed");
        let hx_n = poly_add(ext, &gx_n.a, &poly_mul(ext, &gx_n.b, &dy0.v));
        let hy_n = poly_add(ext, &gy_n.a, &poly_mul(ext, &gy_n.b, &dx.v));
        let num_n = norm(ext, &hx_n, &dy0.u);
        let den_n = norm(ext, &hy_n, &dx.u);
        assert!(!ext.is_zero(&num_n) && !ext.is_zero(&den_n), "norms must be nonzero");
        let e_plain = ext.mul(&num_n, &ext.inv(&den_n));
        let e_plain13 = ext.pow(&e_plain, ELL);
        let neg1 = ext.neg(&ext.one());
        let parity = if (du_x * du_y) % 2 == 0 { ext.one() } else { neg1 };
        println!("e_plain = {e_plain:?}, e_plain^13 = {e_plain13:?}, prediction (-1)^{{d_x d_y}} = {parity:?}");
        assert_eq!(e_plain13, parity, "plain ratio^ell must equal the reciprocity prediction (-1)^{{d_x d_y}}");
        // Post-fix invariant: weil_pairing returns the corrected pairing
        // e = (-1)^{d_x d_y} * e_plain, with e^ell = 1 exactly.
        let e = weil_pairing(&curve, &dx, &dy0, ELL_US).expect("weil_pairing(dx,dy0) failed");
        let e13 = ext.pow(&e, ELL);
        let corrected = if (du_x * du_y) % 2 == 0 { e_plain } else { ext.neg(&e_plain) };
        println!("e_ell = {e:?}, e_ell^13 = {e13:?}");
        assert_eq!(e, corrected, "weil_pairing must equal (-1)^{{d_x d_y}} * e_plain");
        assert_eq!(e13, ext.one(), "corrected e^ell must be 1");

        // (6) scan: post-fix, every corrected value across independent pairs
        // must be a primitive ell-th root (e^ell = 1 and e != 1).
        let mut n_prim = 0usize;
        let mut n_neg1 = 0usize;
        let mut n_other = 0usize;
        let mut n_found = 0usize;
        for skip in 0..8u32 {
            let Some(dyc) = find_independent_torsion_ext4(ELL, &dx, skip) else {
                println!("skip={skip}: no independent y");
                continue;
            };
            match weil_pairing(&curve, &dx, &dyc, ELL_US) {
                None => println!("skip={skip}: collision"),
                Some(ev) => {
                    n_found += 1;
                    let ev13 = ext.pow(&ev, ELL);
                    if ev13 == ext.one() && ev != ext.one() {
                        n_prim += 1;
                    } else if ev == neg1 {
                        n_neg1 += 1;
                    } else {
                        n_other += 1;
                    }
                    println!("skip={skip}: e = {ev:?}, e^13 = {ev13:?}");
                }
            }
        }
        println!("scan outcome: primitive-13th = {n_prim}, exactly -1 = {n_neg1}, other = {n_other}");
        assert!(n_found > 0, "scan must find at least one independent pair");
        assert_eq!(n_prim, n_found, "post-fix: every corrected pairing value must be a primitive ell-th root");
    }

    /// B3 diagnostic: measure the defect structure c_k = e([k]x, y) / e(x,y)^k
    /// for k = 0..ell-1, the degree parity of deg u([k]x), and the B2
    /// anti-symmetry product e(x,y)*e(y,x). Pre-fix purpose: pick the
    /// structural fix for B1 from the c_k pattern (session-log 2026-12-18T15:10Z
    /// and 2026-12-18T15:18Z). The measured pattern c_k = (-1)^(k-1) with
    /// deg u([k]x) constant = 3 selected the tame-symbol parity factor
    /// (-1)^{deg u_x * deg u_y}, which landed in weil_pairing. Post-fix this
    /// test verifies c_k == 1 for all k and the B2 product == 1.
    #[test]
    fn stage4_diag_b3() {
        const ELL: u64 = 13;
        const ELL_US: usize = 13;
        let curve = MumfordCurve::round2_ext4();
        let ext = &curve.field;

        let dx = find_torsion_ext4(ELL).expect("no exact-order-13 point");

        // Find a non-colliding independent y (same regeneration as the battery).
        let mut skip = 0u32;
        let (dy, e1) = loop {
            let dyc = find_independent_torsion_ext4(ELL, &dx, skip)
                .unwrap_or_else(|| panic!("no independent exact-order-{ELL} point"));
            if let Some(v) = weil_pairing(&curve, &dx, &dyc, ELL_US) {
                break (dyc, v);
            }
            eprintln!("B3 diag: collision at skip={skip}, regenerating y");
            skip += 1;
            assert!(skip <= 8, "more than 8 collisions");
        };
        println!("B3 diag: e1 = e(x,y) = {e1:?}, e1^13 = {:?}", ext.pow(&e1, ELL));

        // B2 anti-symmetry: e(x,y) * e(y,x) must be 1 (literal reciprocal of
        // the same g functions, so the product is exactly 1 when both exist).
        match weil_pairing(&curve, &dy, &dx, ELL_US) {
            Some(e2) => {
                let prod = ext.mul(&e1, &e2);
                println!("B2: e(y,x) = {e2:?}, e(x,y)*e(y,x) = {prod:?} (must be 1)");
                assert_eq!(prod, ext.one(), "B2: e(x,y)*e(y,x) must be 1");
            }
            None => println!("B2: e(y,x) collision (None)"),
        }

        // B3 defect structure: c_k = e([k]x, y) / e(x,y)^k for k = 0..ell-1.
        println!("B3 defect structure (k, deg u([k]x), e_k == e1^k, c_k):");
        for k in 0..ELL_US {
            let dxk = curve.scalar_mul(k as u64, &dx);
            let du = deg_isize(ext, &dxk.u);
            let ek = match weil_pairing(&curve, &dxk, &dy, ELL_US) {
                Some(v) => v,
                None => {
                    println!("  k={k:2} deg={du} collision (None)");
                    continue;
                }
            };
            let e1k = ext.pow(&e1, k as u64);
            let matches = ek == e1k;
            let ck = ext.mul(&ek, &ext.inv(&e1k));
            println!("  k={k:2} deg={du} eq={matches} c_k={ck:?}");
        }
    }
}
