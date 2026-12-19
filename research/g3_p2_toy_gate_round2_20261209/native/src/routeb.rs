//! Route B — Donagi-Livne §6 construction scaffolding (alg-geom/9712027).
//!
//! The frozen instance's section/series bridge (Route A theta) was
//! comprehensively rejected (session log 2026-12-11 ~00:50). Route B
//! realises the isogeny phi: J(C) -> Jac(X) (kernel K) via the
//! Donagi-Livne genus-3 construction instead of theta evaluation.
//!
//! §6 viability (resolved 2026-12-11 ~02:10): the g^1_4's f: C -> P1 with
//! alpha(f) = alpha are parametrised by Z_alpha = Theta_C cap (alpha +
//! Theta_C) subset Pic^2(C), nonempty for every alpha (Theta ample; for
//! hyperelliptic C the theta divisor is W_2, the Abel-Jacobi image of
//! C_(2)). For a size-4 even subset alpha = {a,b,c,d} the identity
//! e_a+e_b+e_c+e_d = [W_a+W_b] - [W_c+W_d] (2-torsion doubles to 0) gives
//! x = [W_a+W_b] in Z_alpha with Weierstrass fibres
//! f_x^{-1}(b1) = 2(W_a+W_b), f_x^{-1}(b2) = 2(W_c+W_d).
//!
//! EXPLICIT f_x (this module): with Delta = b2 - b1 any nonzero
//! non-one scalar and b1 free,
//!   f_x = b1 + (x-e_a)(x-e_b)/h(x),   h = x^2 + p x + q,
//!   p = [(1-Delta)(e_c+e_d)-(e_a+e_b)]/Delta,
//!   q = [e_a e_b-(1-Delta) e_c e_d]/Delta,
//! satisfies every fibre condition: the two bilinear matching equations
//! (A) (e_a+e_b)+Delta*p = (1-Delta)(e_c+e_d) and (B)
//! e_a e_b - Delta*q = (1-Delta) e_c e_d make N_2(x) = (x-e_a)(x-e_b) -
//! Delta h(x) = (1-Delta)(x-e_c)(x-e_d), i.e. f_x^{-1}(b2) = 2W_c+2W_d,
//! and condition (i) (f_x(W_c) = f_x(W_d)) is IMPLIED by (A),(B) (the
//! substitution Delta h(e_c) - (e_c-e_a)(e_c-e_b) collapses to the
//! identity e_c^2-(e_c)(e_a+e_b)+e_ae_b = 0 modulo (A),(B); same for d).
//! alpha(f_x) = [W_a+W_b-W_c-W_d] = alpha. f_x is defined over the field
//! of e_a..e_d (F_{47^7} for the frozen instance -- the roots form one
//! Frobenius orbit); the section-1 construction data then descends via the
//! study's Hilbert-90 machinery (the Frobenius 7-cycle permutes the
//! choices cyclically).
//!
//! Validity conditions checked by `fx_construction_valid`:
//!   (1) Delta != 0, 1;
//!   (2) h squarefree: disc(h) = p^2 - 4q != 0;
//!   (3) no root of h is a root of f (else poles collide with Weierstrass
//!       points and the pole degree drops);
//!   (4) the fibre identities (e_c-e_a)(e_c-e_b) = Delta h(e_c) and
//!       (e_d-e_a)(e_d-e_b) = Delta h(e_d) hold exactly.
//!
//! Slot -> x-coordinate convention (kernel.rs + roots.rs): es[j] =
//! 1/(orbit_roots[sigma[j]] - t_param) with sigma = compute_sigma_l0 and
//! es[5] = 0 = the point at infinity (sigma[5] = 7 -> us[7] = 0); slot j
//! != 5 has x-coordinate orbit_roots[sigma[j]].

use crate::ff::Field;
use crate::instance::C_F;
use crate::poly::{poly_eval, poly_gcd, poly_mod, poly_mul, poly_powmod_x, trim};
use crate::tower::{El, Tower, P};

/// The explicit compatible g^1_4 data for one alpha-decomposition.
#[derive(Clone, Debug)]
pub struct FxData {
    /// Weierstrass x-coordinates of the four slots of alpha (a,b,c,d).
    pub e_a: El,
    pub e_b: El,
    pub e_c: El,
    pub e_d: El,
    /// Delta = b2 - b1 (any nonzero scalar != 1 in the base field works).
    pub delta: El,
    /// h = x^2 + p x + q.
    pub p: El,
    pub q: El,
    /// The two branch values: f_x(W_a) = f_x(W_b) = b1,
    /// f_x(W_c) = f_x(W_d) = b2.
    pub b1: El,
    pub b2: El,
}

/// Construct f_x from the decomposition data. See the module docs for the
/// equations; `delta` must be nonzero and != 1, `b1` is free (target
/// translation).
pub fn fx_construct(
    t: &Tower,
    e_a: &El,
    e_b: &El,
    e_c: &El,
    e_d: &El,
    delta: &El,
    b1: &El,
) -> FxData {
    let one = t.one();
    let inv_d = t.inv(delta);
    let om_d = t.sub(&one, delta); // 1 - Delta
    let p = t.mul(
        &inv_d,
        &t.sub(&t.mul(&om_d, &t.add(e_c, e_d)), &t.add(e_a, e_b)),
    );
    let q = t.mul(
        &inv_d,
        &t.sub(&t.mul(e_a, e_b), &t.mul(&om_d, &t.mul(e_c, e_d))),
    );
    let b2 = t.add(b1, delta);
    FxData {
        e_a: e_a.clone(),
        e_b: e_b.clone(),
        e_c: e_c.clone(),
        e_d: e_d.clone(),
        delta: delta.clone(),
        p,
        q,
        b1: b1.clone(),
        b2,
    }
}

/// Evaluate h(x) = x^2 + p x + q.
pub fn fx_h(fx: &FxData, t: &Tower, x: &El) -> El {
    t.add(&t.add(&t.mul(x, x), &t.mul(&fx.p, x)), &fx.q)
}

/// Validity checks (1)-(4) of the module docs. `f_roots` = the 7 roots of
/// the septic (x-coordinates of the non-infinite Weierstrass points).
pub fn fx_construction_valid(t: &Tower, fx: &FxData, f_roots: &[El]) -> Vec<&'static str> {
    let mut problems: Vec<&'static str> = Vec::new();
    let one = t.one();
    let zero = t.zero();
    // (1) Delta != 0, 1.
    if fx.delta == zero {
        problems.push("delta == 0");
    }
    if fx.delta == one {
        problems.push("delta == 1 (N_2 degenerates)");
    }
    // (2) h squarefree: disc = p^2 - 4q != 0.
    let disc = t.sub(&t.mul(&fx.p, &fx.p), &t.mul(&t.from_u64(4), &fx.q));
    if t.is_zero(&disc) {
        problems.push("h not squarefree (disc == 0)");
    }
    // (3) no root of h is a root of f.
    for r in f_roots {
        if t.is_zero(&fx_h(fx, t, r)) {
            problems.push("a root of f is a root of h (pole/Weierstrass collision)");
            break;
        }
    }
    // (4) fibre identities.
    let hc = fx_h(fx, t, &fx.e_c);
    let lhs_c = t.mul(&t.sub(&fx.e_c, &fx.e_a), &t.sub(&fx.e_c, &fx.e_b));
    if lhs_c != t.mul(&fx.delta, &hc) {
        problems.push("fibre identity fails at e_c");
    }
    let hd = self::fx_h(fx, t, &fx.e_d);
    let lhs_d = t.mul(&t.sub(&fx.e_d, &fx.e_a), &t.sub(&fx.e_d, &fx.e_b));
    if lhs_d != t.mul(&fx.delta, &hd) {
        problems.push("fibre identity fails at e_d");
    }
    problems
}

/// f_x's branch structure. The fibre over k is the zero set of
/// N_k(x) = (x-e_a)(x-e_b) - k*h(x) (degree <= 2 in x; each non-Weierstrass
/// root contributes 2 points of C, a Weierstrass root e_i one point with
/// e=2). Branch values:
///   b1 (k=0): fibre 2W_a+2W_b (double branch point, verified);
///   b2 (k=Delta): fibre 2W_c+2W_d (double branch point, verified);
///   k_i = (e_i-e_a)(e_i-e_b)/h(e_i) for the three remaining finite
///     Weierstrass roots (simple branch values: 1 point e=2 + 2 points e=1);
///   k_inf = 1: N_1 has degree one (the x^2 terms cancel), so the infinite
///     Weierstrass point is the fourth simple ramification point;
///   k_d1, k_d2: disc_x(N_k) = 0 -- the quadratic
///     A k^2 + B k + C = 0 with A = p^2-4q (= disc(h) != 0),
///     B = 2(e_a+e_b)p + 4q + 4 e_a e_b, C = (e_a-e_b)^2
///     (each a "two-point" branch value: the double root r_d lifts to 2
///     points, each e=2; requires h(r_d) != 0).
/// Riemann-Hurwitz: 4 two-point values (b1, b2, k_d1, k_d2: Sigma=2 each)
/// + 4 one-point values (the remaining k_i: Sigma=1 each) = 12 = 2*3-2+...
/// consistent with deg f = 4 on genus 3.
#[derive(Clone, Debug)]
pub struct FxBranches {
    /// The k_i for the remaining finite roots (i not in {a,b,c,d}).
    pub k_weierstrass: Vec<El>,
    /// The value at the infinite Weierstrass point (always 1 for this model).
    pub k_infinity: El,
    /// k_d1, k_d2 (disc_x N_k = 0).
    pub k_double_root: [El; 2],
}

/// Compute f_x's branch values. `roots_f` contains the seven roots of the
/// septic (the x-coordinates of all non-infinite Weierstrass points).
pub fn fx_branches(t: &Tower, fx: &FxData, roots_f: &[El]) -> FxBranches {
    let h = |x: &El| fx_h(fx, t, x);
    // k_i for the Weierstrass roots NOT in {a,b,c,d}: N_k(e_i) = 0.
    let is_e = |x: &El, y: &El| x == y;
    let mut k_weier = Vec::new();
    for r in roots_f {
        let in_fibre = is_e(r, &fx.e_a) || is_e(r, &fx.e_b) || is_e(r, &fx.e_c) || is_e(r, &fx.e_d);
        if !in_fibre {
            // k = (r-e_a)(r-e_b)/h(r); h(r) != 0 by validity check (3).
            let hr = h(r);
            assert!(!t.is_zero(&hr), "h(e_i) == 0 for a non-fibre root");
            k_weier.push(t.mul(&t.mul(&t.sub(r, &fx.e_a), &t.sub(r, &fx.e_b)), &t.inv(&hr)));
        }
    }
    // disc_x N_k = 0: A k^2 + B k + C = 0.
    let four = t.from_u64(4);
    let a_coef = t.sub(&t.mul(&fx.p, &fx.p), &t.mul(&four, &fx.q)); // p^2-4q != 0
    let b_coef = {
        let s = t.add(&fx.e_a, &fx.e_b);
        t.add(
            &t.add(
                &t.mul(&t.from_u64(2), &t.mul(&s, &fx.p)),
                &t.mul(&four, &fx.q),
            ),
            &t.mul(&four, &t.mul(&fx.e_a, &fx.e_b)),
        )
    };
    let c_coef = t.mul(&t.sub(&fx.e_a, &fx.e_b), &t.sub(&fx.e_a, &fx.e_b));
    // solve A k^2 + B k + C = 0 over the tower: k = (-B +- sqrt(B^2-4AC))/(2A).
    let disc_q = t.sub(
        &t.mul(&b_coef, &b_coef),
        &t.mul(&four, &t.mul(&a_coef, &c_coef)),
    );
    let sqrt_disc = t
        .sqrt(&disc_q)
        .expect("branch quadratic discriminant is a square");
    let two_a = t.mul(&t.from_u64(2), &a_coef);
    let inv_2a = t.inv(&two_a);
    let neg_b = t.neg(&b_coef);
    let k1 = t.mul(&t.add(&neg_b, &sqrt_disc), &inv_2a);
    let k2 = t.mul(&t.sub(&neg_b, &sqrt_disc), &inv_2a);
    assert!(!t.is_zero(&a_coef), "A = 0 (h not squarefree)");
    assert!(k1 != k2, "the two double-root branch values coincide");
    FxBranches {
        k_weierstrass: k_weier,
        k_infinity: t.one(),
        k_double_root: [k1, k2],
    }
}

// ---------------------------------------------------------------- generic Z_alpha

const Q7: u64 = 506_623_120_463; // 47^7

fn poly_is_zero(t: &Tower, a: &[El]) -> bool {
    a.len() == 1 && t.is_zero(&a[0])
}

fn poly_add_t(t: &Tower, a: &[El], b: &[El]) -> Vec<El> {
    let n = a.len().max(b.len());
    let mut r = Vec::with_capacity(n);
    for i in 0..n {
        let ai = a.get(i).cloned().unwrap_or_else(|| t.zero());
        let bi = b.get(i).cloned().unwrap_or_else(|| t.zero());
        r.push(t.add(&ai, &bi));
    }
    trim(t, &mut r);
    r
}

fn poly_sub_t(t: &Tower, a: &[El], b: &[El]) -> Vec<El> {
    poly_add_t(t, a, &poly_scale(t, b, &t.neg(&t.one())))
}

fn poly_scale(t: &Tower, a: &[El], c: &El) -> Vec<El> {
    let mut r: Vec<El> = a.iter().map(|x| t.mul(x, c)).collect();
    trim(t, &mut r);
    r
}

fn poly_div_exact(t: &Tower, a: &[El], b: &[El]) -> Vec<El> {
    assert!(!poly_is_zero(t, b));
    if poly_is_zero(t, a) {
        return vec![t.zero()];
    }
    let mut rem = a.to_vec();
    trim(t, &mut rem);
    let db = b.len() - 1;
    let inv_lead = t.inv(b.last().unwrap());
    let mut q = vec![t.zero(); a.len().saturating_sub(db)];
    while rem.len() > db && !poly_is_zero(t, &rem) {
        let shift = rem.len() - 1 - db;
        let c = t.mul(rem.last().unwrap(), &inv_lead);
        q[shift] = c.clone();
        for i in 0..=db {
            rem[shift + i] = t.sub(&rem[shift + i], &t.mul(&c, &b[i]));
        }
        trim(t, &mut rem);
    }
    assert!(poly_is_zero(t, &rem), "polynomial division is not exact");
    trim(t, &mut q);
    q
}

fn poly_derivative(t: &Tower, a: &[El]) -> Vec<El> {
    if a.len() <= 1 {
        return vec![t.zero()];
    }
    let mut d: Vec<El> = a
        .iter()
        .enumerate()
        .skip(1)
        .map(|(i, c)| t.mul(c, &t.from_u64(i as u64)))
        .collect();
    trim(t, &mut d);
    d
}

fn poly_powmod(t: &Tower, a: &[El], mut e: u64, m: &[El]) -> Vec<El> {
    let mut r = vec![t.one()];
    let mut base = poly_mod(t, a, m);
    while e > 0 {
        if e & 1 == 1 {
            r = poly_mod(t, &poly_mul(t, &r, &base), m);
        }
        base = poly_mod(t, &poly_mul(t, &base, &base), m);
        e >>= 1;
    }
    r
}

/// Roots of a polynomial already known to split into distinct linear factors
/// over F_{47^7}. Quadratic factors use the quadratic formula; higher degrees
/// use deterministic Cantor-Zassenhaus shifts.
fn split_linear_roots(t: &Tower, f: &[El]) -> Vec<El> {
    match f.len() {
        0 | 1 => return Vec::new(),
        2 => {
            let inv = t.inv(&f[1]);
            return vec![t.neg(&t.mul(&f[0], &inv))];
        }
        3 => {
            // Monic-normalise, then solve x^2 + b x + c.
            let inv = t.inv(&f[2]);
            let b = t.mul(&f[1], &inv);
            let c = t.mul(&f[0], &inv);
            let disc = t.sub(&t.mul(&b, &b), &t.mul(&t.from_u64(4), &c));
            let s = t
                .sqrt(&disc)
                .expect("linear-factor quadratic has no square discriminant");
            let inv2 = t.inv(&t.from_u64(2));
            let nb = t.neg(&b);
            return vec![t.mul(&t.add(&nb, &s), &inv2), t.mul(&t.sub(&nb, &s), &inv2)];
        }
        _ => {}
    }
    for shift in 0..64u64 {
        let a = vec![t.from_u64(shift), t.one()];
        let r = poly_powmod(t, &a, (Q7 - 1) / 2, f);
        let h = poly_gcd(t, f, &poly_sub_t(t, &r, &[t.one()]));
        if h.len() > 1 && h.len() < f.len() {
            let other = poly_div_exact(t, f, &h);
            let mut roots = split_linear_roots(t, &h);
            roots.extend(split_linear_roots(t, &other));
            return roots;
        }
    }
    panic!("deterministic Cantor-Zassenhaus shifts did not split a linear-factor polynomial");
}

/// All F_{47^7}-rational roots of a squarefree polynomial represented in the
/// degree-28 tower. The coefficients of the Route B residual lie in F_{47^7}.
pub(crate) fn linear_roots_fp7(t: &Tower, f: &[El]) -> Vec<El> {
    let xq = poly_powmod_x(t, Q7, f);
    let xq_minus_x = poly_sub_t(t, &xq, &[t.zero(), t.one()]);
    let g = poly_gcd(t, f, &xq_minus_x);
    if g.len() <= 1 {
        Vec::new()
    } else {
        split_linear_roots(t, &g)
    }
}

/// A noncanonical point of Z_alpha and its explicit g^1_4. With
/// A=prod_{i in alpha}(x-e_i), R_u=F/A-u^2 A=B C, the map
///   f_u = B(y+uA)/(C(y-uA)) = (y+uA)^2/(A C^2)
/// has divisor 2D1-2D2 with D1-D2=alpha. `b` and `c` are the exact
/// quadratic factors of the residual quartic `residual`.
#[derive(Clone, Debug)]
pub struct GenericFxData {
    pub u: El,
    pub a: Vec<El>,
    pub b: Vec<El>,
    pub c: Vec<El>,
    pub residual: Vec<El>,
    /// Monic degree-8 polynomial whose distinct roots are the simple branch
    /// values (the double fibres at 0 and infinity are excluded).
    pub branch_polynomial: Vec<El>,
}

/// The reduced fibre quartic Q_k=4 k u^2 A-(B-k C)^2.
pub fn generic_fx_fibre_q(t: &Tower, fx: &GenericFxData, k: &El) -> Vec<El> {
    let u2 = t.mul(&fx.u, &fx.u);
    let left = poly_scale(t, &fx.a, &t.mul(&t.from_u64(4), &t.mul(k, &u2)));
    let b_minus_kc = poly_sub_t(t, &fx.b, &poly_scale(t, &fx.c, k));
    poly_sub_t(t, &left, &poly_mul(t, &b_minus_kc, &b_minus_kc))
}

/// Evaluate f_u at a point where its reduced expression has nonzero
/// denominator (removable Weierstrass/residual points are excluded).
pub fn generic_fx_eval(t: &Tower, fx: &GenericFxData, x: &El, y: &El) -> El {
    let a = poly_eval(t, &fx.a, x);
    let b = poly_eval(t, &fx.b, x);
    let c = poly_eval(t, &fx.c, x);
    let ua = t.mul(&fx.u, &a);
    let num = t.mul(&b, &t.add(y, &ua));
    let den = t.mul(&c, &t.sub(y, &ua));
    t.mul(&num, &t.inv(&den))
}

/// Coefficients of Q_k in x, each represented as a polynomial in k.
pub(crate) fn generic_fx_q_coeffs(t: &Tower, fx: &GenericFxData) -> [Vec<El>; 5] {
    let q0x = poly_scale(t, &poly_mul(t, &fx.b, &fx.b), &t.neg(&t.one()));
    let q1x = poly_add_t(
        t,
        &poly_scale(t, &poly_mul(t, &fx.b, &fx.c), &t.from_u64(2)),
        &poly_scale(t, &fx.a, &t.mul(&t.from_u64(4), &t.mul(&fx.u, &fx.u))),
    );
    let q2x = poly_scale(t, &poly_mul(t, &fx.c, &fx.c), &t.neg(&t.one()));
    let coeff = |a: &[El], i: usize| a.get(i).cloned().unwrap_or_else(|| t.zero());
    let mut q: [Vec<El>; 5] = std::array::from_fn(|_| Vec::new());
    for (i, qi) in q.iter_mut().enumerate() {
        *qi = vec![coeff(&q0x, i), coeff(&q1x, i), coeff(&q2x, i)];
        trim(t, qi);
    }
    q
}

/// Disc_x(Q_k), a polynomial in the base coordinate k.
pub fn generic_fx_discriminant(t: &Tower, fx: &GenericFxData) -> Vec<El> {
    let q = generic_fx_q_coeffs(t, fx);
    let mut dq = Vec::with_capacity(4);
    for i in 1..5 {
        dq.push(poly_scale(t, &q[i], &t.from_u64(i as u64)));
    }
    let resultant = poly_resultant(t, &q, &dq);
    poly_div_exact(t, &resultant, &q[4])
}

/// Try one nonzero parameter. `e_alpha` contains the four finite Weierstrass
/// x-coordinates of alpha; `roots_f` contains all seven finite roots.
pub fn generic_fx_try_u(
    t: &Tower,
    e_alpha: &[El],
    roots_f: &[El],
    u: &El,
) -> Option<GenericFxData> {
    assert_eq!(e_alpha.len(), 4);
    assert_eq!(roots_f.len(), 7);
    if t.is_zero(u) {
        return None;
    }
    let f_poly: Vec<El> = C_F.iter().map(|&c| t.from_u64(c)).collect();
    let mut a = vec![t.one()];
    for e in e_alpha {
        a = poly_mul(t, &a, &[t.neg(e), t.one()]);
    }
    let u2 = t.mul(u, u);
    let h = poly_sub_t(t, &f_poly, &poly_scale(t, &poly_mul(t, &a, &a), &u2));
    if !poly_is_zero(t, &poly_mod(t, &h, &a)) {
        return None;
    }
    let residual = poly_div_exact(t, &h, &a);
    if residual.len() != 5 || poly_gcd(t, &residual, &f_poly).len() != 1 {
        return None;
    }
    if poly_gcd(t, &residual, &poly_derivative(t, &residual)).len() != 1 {
        return None;
    }
    let roots = linear_roots_fp7(t, &residual);
    if roots.len() < 2 {
        return None;
    }
    let b = poly_mul(
        t,
        &[t.neg(&roots[0]), t.one()],
        &[t.neg(&roots[1]), t.one()],
    );
    let c = poly_div_exact(t, &residual, &b);
    let fx = GenericFxData {
        u: u.clone(),
        a,
        b,
        c,
        residual,
        branch_polynomial: Vec::new(),
    };

    // Generic §6 type: Disc_x(Q_k) has a double root at the marked zero
    // fibre and eight distinct remaining roots. Degree 10 (two below the
    // generic upper bound 12) gives the matching double fibre at infinity.
    let discriminant = generic_fx_discriminant(t, &fx);
    if discriminant.len() != 11
        || !t.is_zero(&discriminant[0])
        || !t.is_zero(&discriminant[1])
        || t.is_zero(&discriminant[2])
    {
        return None;
    }
    let branch_polynomial = poly_div_exact(t, &discriminant, &[t.zero(), t.zero(), t.one()]);
    if branch_polynomial.len() != 9
        || poly_gcd(
            t,
            &branch_polynomial,
            &poly_derivative(t, &branch_polynomial),
        )
        .len()
            != 1
    {
        return None;
    }
    let lead_inv = t.inv(branch_polynomial.last().unwrap());
    let branch_polynomial = branch_polynomial
        .iter()
        .map(|c| t.mul(c, &lead_inv))
        .collect();
    Some(GenericFxData {
        branch_polynomial,
        ..fx
    })
}

/// Deterministically search the nonzero base-field parameters.
pub fn generic_fx_construct(t: &Tower, e_alpha: &[El], roots_f: &[El]) -> Option<GenericFxData> {
    (1..P).find_map(|n| generic_fx_try_u(t, e_alpha, roots_f, &t.from_u64(n)))
}

/// Fraction-free Bareiss determinant for a matrix of polynomials in k.
fn poly_determinant(t: &Tower, mut a: Vec<Vec<Vec<El>>>) -> Vec<El> {
    let n = a.len();
    assert!(n > 0 && a.iter().all(|row| row.len() == n));
    let mut previous = vec![t.one()];
    let mut sign = t.one();
    for k in 0..n - 1 {
        if poly_is_zero(t, &a[k][k]) {
            let pivot_row = (k + 1..n).find(|&i| !poly_is_zero(t, &a[i][k]));
            if let Some(i) = pivot_row {
                a.swap(k, i);
                sign = t.neg(&sign);
            } else {
                return vec![t.zero()];
            }
        }
        let pivot = a[k][k].clone();
        for i in k + 1..n {
            for j in k + 1..n {
                let num = poly_sub_t(
                    t,
                    &poly_mul(t, &a[i][j], &pivot),
                    &poly_mul(t, &a[i][k], &a[k][j]),
                );
                a[i][j] = if k == 0 {
                    num
                } else {
                    poly_div_exact(t, &num, &previous)
                };
            }
            a[i][k] = vec![t.zero()];
        }
        previous = pivot;
    }
    poly_scale(t, &a[n - 1][n - 1], &sign)
}

/// Sylvester resultant of two polynomials in x; their coefficients are
/// polynomials in k.
fn poly_resultant(t: &Tower, q: &[Vec<El>], r: &[Vec<El>]) -> Vec<El> {
    let m = q.len() - 1;
    let n = r.len() - 1;
    let size = m + n;
    let qd: Vec<Vec<El>> = q.iter().rev().cloned().collect();
    let rd: Vec<Vec<El>> = r.iter().rev().cloned().collect();
    let mut matrix = vec![vec![vec![t.zero()]; size]; size];
    for i in 0..n {
        for j in 0..=m {
            matrix[i][i + j] = qd[j].clone();
        }
    }
    for i in 0..m {
        for j in 0..=n {
            matrix[n + i][i + j] = rd[j].clone();
        }
    }
    poly_determinant(t, matrix)
}

/// Reverse-trigonal pairing curve. `cubic` contains coefficients of
/// 1,Z,Z^2,Z^3, each a polynomial in k; its roots are the fibre pairings.
#[derive(Clone, Debug)]
pub struct TrigonalTData {
    pub cubic: [Vec<El>; 4],
    pub discriminant: Vec<El>,
}

/// Resolvent cubic of Q_k. If Q_k=q4*x^4+...+q0 and
/// Z=q4*(r1*r2+r3*r4), then
/// Z^3-q2 Z^2+(q3*q1-4*q0*q4)Z-(q3^2*q0+q1^2*q4-4*q2*q0*q4)=0.
pub fn trigonal_t_construct(t: &Tower, fx: &GenericFxData) -> TrigonalTData {
    let q = generic_fx_q_coeffs(t, fx);
    let r3 = vec![t.one()];
    let r2 = poly_scale(t, &q[2], &t.neg(&t.one()));
    let r1 = poly_sub_t(
        t,
        &poly_mul(t, &q[3], &q[1]),
        &poly_scale(t, &poly_mul(t, &q[0], &q[4]), &t.from_u64(4)),
    );
    let r0 = poly_scale(
        t,
        &poly_add_t(
            t,
            &poly_add_t(
                t,
                &poly_mul(t, &poly_mul(t, &q[3], &q[3]), &q[0]),
                &poly_mul(t, &poly_mul(t, &q[1], &q[1]), &q[4]),
            ),
            &poly_scale(
                t,
                &poly_mul(t, &poly_mul(t, &q[2], &q[0]), &q[4]),
                &t.neg(&t.from_u64(4)),
            ),
        ),
        &t.neg(&t.one()),
    );

    // Cubic discriminant: 18bcd-4b^3d+b^2c^2-4c^3-27d^2 (a=1).
    let bcd = poly_mul(t, &poly_mul(t, &r2, &r1), &r0);
    let b3d = poly_mul(t, &poly_mul(t, &poly_mul(t, &r2, &r2), &r2), &r0);
    let b2c2 = poly_mul(t, &poly_mul(t, &r2, &r2), &poly_mul(t, &r1, &r1));
    let c3 = poly_mul(t, &poly_mul(t, &r1, &r1), &r1);
    let d2 = poly_mul(t, &r0, &r0);
    let mut discriminant = poly_scale(t, &bcd, &t.from_u64(18));
    discriminant = poly_sub_t(t, &discriminant, &poly_scale(t, &b3d, &t.from_u64(4)));
    discriminant = poly_add_t(t, &discriminant, &b2c2);
    discriminant = poly_sub_t(t, &discriminant, &poly_scale(t, &c3, &t.from_u64(4)));
    discriminant = poly_sub_t(t, &discriminant, &poly_scale(t, &d2, &t.from_u64(27)));
    TrigonalTData {
        cubic: [r0, r1, r2, r3],
        discriminant,
    }
}

/// Exact interpolation at J=0,1,2,3. Each value and output entry is a
/// polynomial in k; the outer index is the J-degree.
fn shifted_adjoint_eliminant(
    t: &Tower,
    tt: &TrigonalTData,
    c: &El,
    d: &El,
    e: &El,
    s: i32,
    inverse: bool,
) -> [Vec<El>; 7] {
    let mut out: [Vec<El>; 7] = std::array::from_fn(|_| vec![t.zero()]);
    let mut kpow = vec![t.one()];
    for _ in 0..s {
        kpow = poly_mul(t, &kpow, &[t.zero(), t.one()]);
    }
    let a2 = poly_mul(t, &kpow, &kpow);
    let a3 = poly_mul(t, &a2, &kpow);
    let ell = vec![e.clone(), d.clone(), c.clone()];
    let ell2 = poly_mul(t, &ell, &ell);
    let ell3 = poly_mul(t, &ell2, &ell);
    let sign = if inverse { -1 } else { 1 };
    let u_index = |j: i32| (3 + sign * j) as usize;
    let mut add = |j: i32, poly: &Vec<El>, scale: &El| {
        let idx = u_index(j);
        out[idx] = poly_add_t(t, &out[idx], &poly_scale(t, poly, scale));
    };
    // Z=A*v+L, A=k^s, L=c*k^2+d*k+e.
    for (j, coeff) in tt.cubic.iter().enumerate() {
        match j {
            0 => add(0, coeff, &t.one()),
            1 => {
                add(1, &poly_mul(t, coeff, &kpow), &t.one());
                add(0, &poly_mul(t, coeff, &ell), &t.one());
            }
            2 => {
                add(2, &poly_mul(t, coeff, &a2), &t.one());
                add(
                    1,
                    &poly_mul(t, coeff, &poly_mul(t, &kpow, &ell)),
                    &t.from_u64(2),
                );
                add(0, &poly_mul(t, coeff, &ell2), &t.one());
            }
            3 => {
                add(3, &poly_mul(t, coeff, &a3), &t.one());
                add(
                    2,
                    &poly_mul(t, coeff, &poly_mul(t, &a2, &ell)),
                    &t.from_u64(3),
                );
                add(
                    1,
                    &poly_mul(t, coeff, &poly_mul(t, &kpow, &ell2)),
                    &t.from_u64(3),
                );
                add(0, &poly_mul(t, coeff, &ell3), &t.one());
            }
            _ => unreachable!(),
        }
    }
    let mut nonzero = out.iter().filter(|p| !poly_is_zero(t, p));
    let Some(first) = nonzero.next() else {
        return out;
    };
    let mut content = first.clone();
    for coeff in nonzero {
        content = poly_gcd(t, &content, coeff);
    }
    if content.len() > 1 {
        for coeff in out.iter_mut() {
            *coeff = poly_div_exact(t, coeff, &content);
        }
    }
    out
}

/// Hyperelliptic model of the genus-2 normalization of T. The relation is
/// a2(u)k^2+a1(u)k+a0(u)=0, and the canonical double cover has branch
/// polynomial a1^2-4*a0*a2 (squarefree sextic on the frozen instance).
#[derive(Clone, Debug)]
pub struct HyperellipticTData {
    pub a: [Vec<El>; 3],
    pub discriminant: Vec<El>,
    pub c0: El,
    pub cinf: El,
}

/// Construct the canonical adjoint ratio u=(Z-c0-cinf*k^2)/k and eliminate Z.
pub fn canonical_hyperelliptic_construct(
    t: &Tower,
    fx: &GenericFxData,
    tt: &TrigonalTData,
) -> HyperellipticTData {
    let r0: Vec<El> = tt
        .cubic
        .iter()
        .map(|c| poly_eval(t, c, &t.zero()))
        .collect();
    let g0 = poly_gcd(t, &r0, &poly_derivative(t, &r0));
    assert_eq!(g0.len(), 2);
    let c0 = t.neg(&t.mul(&g0[0], &t.inv(&g0[1])));
    let infinity_cubic = vec![
        tt.cubic[0].last().unwrap().clone(),
        tt.cubic[1].last().unwrap().clone(),
        tt.cubic[2].last().unwrap().clone(),
        t.one(),
    ];
    let gi = poly_gcd(t, &infinity_cubic, &poly_derivative(t, &infinity_cubic));
    assert_eq!(gi.len(), 2);
    let cinf = t.neg(&t.mul(&gi[0], &t.inv(&gi[1])));
    let elim = shifted_adjoint_eliminant(t, tt, &cinf, &t.zero(), &c0, 1, false);
    let mut a: [Vec<El>; 3] = std::array::from_fn(|_| Vec::new());
    for (i, ai) in a.iter_mut().enumerate() {
        *ai = elim
            .iter()
            .skip(3)
            .map(|p| p.get(i).cloned().unwrap_or_else(|| t.zero()))
            .collect();
        trim(t, ai);
    }
    let discriminant = poly_sub_t(
        t,
        &poly_mul(t, &a[1], &a[1]),
        &poly_scale(t, &poly_mul(t, &a[0], &a[2]), &t.from_u64(4)),
    );
    assert!(discriminant.len() == 6 || discriminant.len() == 7);
    assert_eq!(
        poly_gcd(t, &discriminant, &poly_derivative(t, &discriminant)).len(),
        1
    );
    HyperellipticTData {
        a,
        discriminant,
        c0,
        cinf,
    }
}

/// Fraction-free determinant for a matrix whose entries are polynomials in u.
fn upoly_determinant(t: &Tower, mut a: Vec<Vec<Vec<El>>>) -> Vec<El> {
    let n = a.len();
    assert!(n > 0 && a.iter().all(|row| row.len() == n));
    let mut previous = vec![t.one()];
    let mut sign = t.one();
    for k in 0..n - 1 {
        if poly_is_zero(t, &a[k][k]) {
            let pivot_row = (k + 1..n).find(|&i| !poly_is_zero(t, &a[i][k]));
            if let Some(i) = pivot_row {
                a.swap(k, i);
                sign = t.neg(&sign);
            } else {
                return vec![t.zero()];
            }
        }
        let pivot = a[k][k].clone();
        for i in k + 1..n {
            for j in k + 1..n {
                let num = poly_sub_t(
                    t,
                    &poly_mul(t, &a[i][j], &pivot),
                    &poly_mul(t, &a[i][k], &a[k][j]),
                );
                a[i][j] = if k == 0 {
                    num
                } else {
                    poly_div_exact(t, &num, &previous)
                };
            }
            a[i][k] = vec![t.zero()];
        }
        previous = pivot;
    }
    poly_scale(t, &a[n - 1][n - 1], &sign)
}

/// Resultant in k for two polynomials whose coefficients are polynomials in u.
pub(crate) fn upoly_resultant(t: &Tower, q: &[Vec<El>], r: &[Vec<El>]) -> Vec<El> {
    let m = q.len() - 1;
    let n = r.len() - 1;
    let size = m + n;
    let qd: Vec<Vec<El>> = q.iter().rev().cloned().collect();
    let rd: Vec<Vec<El>> = r.iter().rev().cloned().collect();
    let mut matrix = vec![vec![vec![t.zero()]; size]; size];
    for i in 0..n {
        for j in 0..=m {
            matrix[i][i + j] = qd[j].clone();
        }
    }
    for i in 0..m {
        for j in 0..=n {
            matrix[n + i][i + j] = rd[j].clone();
        }
    }
    upoly_determinant(t, matrix)
}

/// Raw symmetric functions of the two values of the pi-discriminant over a
/// hyperelliptic fibre. If delta_1,delta_2 are those values, then
/// `norm = a2^4*delta_1*delta_2` and `trace = a2^4*(delta_1+delta_2)`.
pub fn bigonal_trace_norm_raw(
    t: &Tower,
    fx: &GenericFxData,
    h: &HyperellipticTData,
) -> [Vec<El>; 3] {
    let q = generic_fx_q_coeffs(t, fx);
    let b = poly_mul(t, &q[0], &q[4]);
    let mut delta: Vec<Vec<El>> = (0..5)
        .map(|i| {
            let c = b.get(i).cloned().unwrap_or_else(|| t.zero());
            vec![t.mul(&t.from_u64(43), &c)]
        })
        .collect();
    let u = vec![t.zero(), t.one()];
    let u2 = poly_mul(t, &u, &u);
    delta[0] = poly_add_t(t, &delta[0], &vec![t.mul(&h.c0, &h.c0)]);
    delta[1] = poly_add_t(
        t,
        &delta[1],
        &poly_scale(t, &u, &t.mul(&t.from_u64(2), &h.c0)),
    );
    delta[2] = poly_add_t(
        t,
        &delta[2],
        &poly_add_t(t, &vec![t.mul(&t.from_u64(2), &t.mul(&h.c0, &h.cinf))], &u2),
    );
    delta[3] = poly_add_t(
        t,
        &delta[3],
        &poly_scale(t, &u, &t.mul(&t.from_u64(2), &h.cinf)),
    );
    delta[4] = poly_add_t(t, &delta[4], &vec![t.mul(&h.cinf, &h.cinf)]);
    let a = [h.a[0].clone(), h.a[1].clone(), h.a[2].clone()];
    let norm = upoly_resultant(t, &a, &delta);
    delta[0] = poly_sub_t(t, &delta[0], &vec![t.one()]);
    let norm_minus_one = upoly_resultant(t, &a, &delta);
    let mut a2_pow = vec![t.one()];
    for _ in 0..4 {
        a2_pow = poly_mul(t, &a2_pow, &h.a[2]);
    }
    let trace = poly_sub_t(t, &poly_add_t(t, &norm, &a2_pow), &norm_minus_one);
    [norm, trace, a2_pow]
}

/// Explicit bigonal output. On the frozen instance the normalized equations are
///   nu T':    z^2 = quotient_branch(u),
///   nu T~':   Y^2 = section_constant(u) + 2*section_linear(u)*z,
/// over nu T'. Their normalizations have genera 1 and 4 respectively.
#[derive(Clone, Debug)]
pub struct BigonalData {
    pub quotient_branch: Vec<El>,
    pub section_constant: Vec<El>,
    pub section_linear: Vec<El>,
    pub section_branch: Vec<El>,
    pub norm_square: Vec<El>,
    pub section_square: Vec<El>,
    pub norm_raw: Vec<El>,
    pub trace_raw: Vec<El>,
    pub denominator: Vec<El>,
}

/// Construct and certify the bigonal trace/norm model. The raw invariants are
/// N=norm/a2^4 and S=trace/a2^4. Here norm=H^2*B and
/// trace^2-4*a2^4*norm=W^2*D. Thus z=(a2^2/H)*z_old gives z^2=B, while
/// Y=a2^2*y_old gives Y^2=trace+2*a2^2*H*z. The remaining gcd and degree
/// assertions prove that the second cover has no extra ramification at a2=0,
/// at infinity, or at simultaneous zeros of its two quadratic factors.
pub fn bigonal_construct(t: &Tower, fx: &GenericFxData, h: &HyperellipticTData) -> BigonalData {
    let [norm_raw, trace_raw, denominator] = bigonal_trace_norm_raw(t, fx, h);
    let norm_square = poly_gcd(t, &norm_raw, &poly_derivative(t, &norm_raw));
    assert_eq!(
        norm_square.len(),
        5,
        "unexpected bigonal norm square degree"
    );
    let h_squared = poly_mul(t, &norm_square, &norm_square);
    let quotient_branch = poly_div_exact(t, &norm_raw, &h_squared);
    assert_eq!(quotient_branch.len(), 5, "nu T' branch is not quartic");
    assert_eq!(
        poly_gcd(t, &quotient_branch, &poly_derivative(t, &quotient_branch),).len(),
        1,
        "nu T' branch is not squarefree"
    );
    let a2_squared = poly_mul(t, &h.a[2], &h.a[2]);
    let section_linear = poly_mul(t, &a2_squared, &norm_square);

    let ramification = poly_sub_t(
        t,
        &poly_mul(t, &trace_raw, &trace_raw),
        &poly_scale(t, &poly_mul(t, &denominator, &norm_raw), &t.from_u64(4)),
    );
    let section_square = poly_gcd(t, &ramification, &poly_derivative(t, &ramification));
    assert_eq!(
        section_square.len(),
        10,
        "unexpected bigonal section square degree"
    );
    let w_squared = poly_mul(t, &section_square, &section_square);
    let section_branch = poly_div_exact(t, &ramification, &w_squared);
    assert_eq!(section_branch.len(), 7, "nu T~' branch is not sextic");
    assert_eq!(
        poly_gcd(t, &section_branch, &poly_derivative(t, &section_branch)).len(),
        1,
        "nu T~' branch is not squarefree"
    );
    let scale_index = h.discriminant.iter().position(|c| !t.is_zero(c)).unwrap();
    let branch_scale = t.mul(
        &section_branch[scale_index],
        &t.inv(&h.discriminant[scale_index]),
    );
    assert!(
        poly_is_zero(
            t,
            &poly_sub_t(
                t,
                &section_branch,
                &poly_scale(t, &h.discriminant, &branch_scale),
            ),
        ),
        "bigonal section branch differs from the hyperelliptic discriminant"
    );

    // At a2=0 both trace and B have simple zeros. These are branch points of
    // nu T', so u has a zero of order two in the local coordinate z. The
    // section right-hand side therefore has an even zero of order two there,
    // not an additional ramification point. At infinity deg(trace)=12
    // dominates deg(section_linear*z)=8+2, giving an even pole of order 12.
    let trace_over_a2 = poly_div_exact(t, &trace_raw, &h.a[2]);
    let branch_over_a2 = poly_div_exact(t, &quotient_branch, &h.a[2]);
    assert_eq!(poly_gcd(t, &trace_over_a2, &h.a[2]).len(), 1);
    assert_eq!(poly_gcd(t, &branch_over_a2, &h.a[2]).len(), 1);
    assert_eq!(trace_raw.len(), 13);
    assert_eq!(section_linear.len(), 9);
    // At each root of D, exactly one of Y^2=trace +/- 2*linear*z vanishes.
    // The first gcd excludes a simultaneous zero; the second makes u a local
    // coordinate on nu T'. Since D occurs to power one in the product of the
    // two factors, each of the six resulting ramification points is simple.
    assert_eq!(poly_gcd(t, &trace_raw, &section_branch).len(), 1);
    assert_eq!(poly_gcd(t, &quotient_branch, &section_branch).len(), 1);

    BigonalData {
        quotient_branch,
        section_constant: trace_raw.clone(),
        section_linear,
        section_branch,
        norm_square,
        section_square,
        norm_raw,
        trace_raw,
        denominator,
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::kernel::compute_sigma_l0;
    use crate::roots::orbit_roots;

    /// Diagnostic (ignored): construct f_x for alpha = [0,1,2,4] (slots;
    /// D1 = W0+W1, D2 = W2+W4) with Delta = 2, b1 = 0 on the frozen
    /// instance, and run the validity checks. Slot -> x-coordinate:
    /// slot j != 5 has x = orbit_roots[sigma[j]]; sigma =
    /// compute_sigma_l0() = [0,1,2,3,6,7,5,4], so slots 0,1,2,4 ->
    /// orbit[0], orbit[1], orbit[2], orbit[6].
    #[test]
    #[ignore]
    fn fx_construction_diagnostic() {
        let t = Tower::new();
        let orbit = orbit_roots(&t);
        assert_eq!(orbit.len(), 7);
        let sigma = compute_sigma_l0();
        // slots 0,1,2,4 (alpha = [0,1,2,4], all != 5): x-coordinates.
        let slot_x = |j: usize| orbit[sigma[j]].clone();
        let e_a = slot_x(0);
        let e_b = slot_x(1);
        let e_c = slot_x(2);
        let e_d = slot_x(4);
        let delta = t.from_u64(2);
        let b1 = t.zero();
        let fx = fx_construct(&t, &e_a, &e_b, &e_c, &e_d, &delta, &b1);
        let problems = fx_construction_valid(&t, &fx, &orbit);
        println!("f_x (alpha=[0,1,2,4], Delta=2, b1=0):");
        println!("  p = {:?}, q = {:?}", &fx.p[..4], &fx.q[..4]);
        println!("  validity problems: {:?}", problems);
        assert!(
            problems.is_empty(),
            "f_x construction invalid: {:?}",
            problems
        );
        // Cross-check the fibre values directly: f_x(W_c) = b2.
        // f_x(W_c) - b1 = (e_c-e_a)(e_c-e_b)/h(e_c) = Delta (identity (4)).
        let ratio = t.mul(
            &t.mul(&t.sub(&fx.e_c, &fx.e_a), &t.sub(&fx.e_c, &fx.e_b)),
            &t.inv(&fx_h(&fx, &t, &fx.e_c)),
        );
        assert!(ratio == fx.delta, "f_x(W_c) - b1 != Delta");
        println!("  f_x(W_c) - b1 == Delta: OK");
    }

    /// f_x's complete branch structure on the frozen instance. The four
    /// double branch values are b1, b2, k_d1, k_d2 (two e=2 points each);
    /// the four simple ones are the three remaining finite Weierstrass
    /// values and k_inf=1 (one e=2 point each).
    #[test]
    fn fx_branch_structure_diagnostic() {
        let t = Tower::new();
        let orbit = orbit_roots(&t);
        let sigma = compute_sigma_l0();
        let slot_x = |j: usize| orbit[sigma[j]].clone();
        let (e_a, e_b, e_c, e_d) = (slot_x(0), slot_x(1), slot_x(2), slot_x(4));
        let delta = t.from_u64(2);
        let fx = fx_construct(&t, &e_a, &e_b, &e_c, &e_d, &delta, &t.zero());
        assert!(fx_construction_valid(&t, &fx, &orbit).is_empty());
        let br = fx_branches(&t, &fx, &orbit);
        assert_eq!(br.k_weierstrass.len(), 3);
        assert_eq!(br.k_infinity, t.one());

        // All eight branch values are distinct: four double and four simple.
        let mut all = vec![fx.b1.clone(), fx.b2.clone()];
        all.extend(br.k_weierstrass.iter().cloned());
        all.push(br.k_infinity.clone());
        all.extend(br.k_double_root.iter().cloned());
        assert_eq!(all.len(), 8);
        let mut sorted = all;
        sorted.sort();
        sorted.dedup();
        assert_eq!(sorted.len(), 8, "branch values are not distinct");

        // Each remaining finite Weierstrass root satisfies N_k(e_i)=0.
        for r in &orbit {
            if r == &fx.e_a || r == &fx.e_b || r == &fx.e_c || r == &fx.e_d {
                continue;
            }
            let hr = fx_h(&fx, &t, r);
            let numerator = t.mul(&t.sub(r, &fx.e_a), &t.sub(r, &fx.e_b));
            let k = t.mul(&numerator, &t.inv(&hr));
            assert!(br.k_weierstrass.contains(&k));
            let nk = t.sub(&numerator, &t.mul(&k, &hr));
            assert!(t.is_zero(&nk), "N_k(e_i) != 0");
        }

        // At k=1 the quadratic term of N_k cancels. A nonzero linear
        // coefficient gives one finite non-Weierstrass root (two points on
        // C) and one ramification point at infinity (e=2).
        let s = t.add(&fx.e_a, &fx.e_b);
        let u = t.mul(&fx.e_a, &fx.e_b);
        let inf_linear = t.neg(&t.add(&s, &fx.p));
        assert!(!t.is_zero(&inf_linear), "N_1 is not linear");
        let inf_root = t.mul(&t.sub(&u, &fx.q), &t.inv(&t.add(&s, &fx.p)));
        assert!(!orbit.contains(&inf_root));
        assert!(!t.is_zero(&fx_h(&fx, &t, &inf_root)));

        // At k_d1,k_d2 check not only disc(N_k)=0 but the actual double
        // root r=lin/(2(1-k)): it is not a pole or a Weierstrass root, so
        // its two hyperelliptic lifts are both ramification points (e=2).
        for kd in &br.k_double_root {
            let lin = t.add(&s, &t.mul(kd, &fx.p));
            let const_ = t.sub(&u, &t.mul(kd, &fx.q));
            let one_m_k = t.sub(&t.one(), kd);
            let disc = t.sub(
                &t.mul(&lin, &lin),
                &t.mul(&t.from_u64(4), &t.mul(&one_m_k, &const_)),
            );
            assert!(t.is_zero(&disc), "disc_x N_k != 0");
            let r = t.mul(&lin, &t.inv(&t.mul(&t.from_u64(2), &one_m_k)));
            let nr = t.sub(
                &t.sub(&t.mul(&one_m_k, &t.mul(&r, &r)), &t.mul(&lin, &r)),
                &t.neg(&const_),
            );
            assert!(t.is_zero(&nr), "N_k(r) != 0 at the double root");
            assert!(!orbit.contains(&r));
            assert!(!t.is_zero(&fx_h(&fx, &t, &r)));
        }

        // Riemann-Hurwitz: sum(e_P-1) = 2g(C)-2 + 2 deg(f) = 4+8 = 12.
        let ramification = 2 * (2 + br.k_double_root.len()) + br.k_weierstrass.len() + 1;
        assert_eq!(ramification, 12);
        println!("f_x branch structure: 8 distinct values; 4 double + 4 simple; RH total 12");
    }

    /// Construct a noncanonical Z_alpha point and certify the generic §6
    /// branch type: exactly two double fibres and eight simple values given
    /// by the squarefree degree-8 fibre-discriminant cofactor.
    #[test]
    fn generic_fx_construction_diagnostic() {
        let t = Tower::new();
        let orbit = orbit_roots(&t);
        let sigma = compute_sigma_l0();
        let slot_x = |j: usize| orbit[sigma[j]].clone();
        let e_alpha = vec![slot_x(0), slot_x(1), slot_x(2), slot_x(4)];
        let fx = generic_fx_construct(&t, &e_alpha, &orbit)
            .expect("no generic base-field u produced a split residual");
        println!(
            "generic f_u: u[0] = {}, simple branch polynomial degree = 8",
            fx.u[0]
        );

        let f_poly: Vec<El> = C_F.iter().map(|&c| t.from_u64(c)).collect();
        let u2 = t.mul(&fx.u, &fx.u);
        let h = poly_sub_t(
            &t,
            &f_poly,
            &poly_scale(&t, &poly_mul(&t, &fx.a, &fx.a), &u2),
        );
        assert_eq!(h, poly_mul(&t, &fx.a, &fx.residual));
        assert_eq!(fx.residual, poly_mul(&t, &fx.b, &fx.c));

        // Q_0=-B^2 is the marked double zero fibre. Away from k=1/u^2,
        // Q_k is quartic with leading coefficient -(1-k u^2)^2.
        let q0 = generic_fx_fibre_q(&t, &fx, &t.zero());
        assert_eq!(
            q0,
            poly_scale(&t, &poly_mul(&t, &fx.b, &fx.b), &t.neg(&t.one()))
        );
        for n in [1u64, 2, 3, 5, 7] {
            let k = t.from_u64(n);
            if k == t.inv(&u2) {
                continue;
            }
            let q = generic_fx_fibre_q(&t, &fx, &k);
            assert_eq!(q.len(), 5);
            let one_minus = t.sub(&t.one(), &t.mul(&k, &u2));
            assert_eq!(q[4], t.neg(&t.mul(&one_minus, &one_minus)));
        }
        let dq = generic_fx_discriminant(&t, &fx);
        assert_eq!(dq.len(), 11);
        let scaled_branch = poly_scale(
            &t,
            &poly_mul(&t, &fx.branch_polynomial, &[t.zero(), t.zero(), t.one()]),
            &dq[10],
        );
        assert_eq!(dq, scaled_branch);
        let branch_roots = linear_roots_fp7(&t, &fx.branch_polynomial);
        println!(
            "generic f_u: {} of 8 simple branch values are in F_47^7",
            branch_roots.len()
        );
        for k in branch_roots {
            let q = generic_fx_fibre_q(&t, &fx, &k);
            let collision = poly_gcd(&t, &q, &poly_derivative(&t, &q));
            assert_eq!(
                collision.len(),
                2,
                "simple branch value must have exactly one double root"
            );
        }

        // The two B-roots give the residual points; their hyperelliptic
        // involutions are the two double zeros of f_u.
        for r in split_linear_roots(&t, &fx.b) {
            let ar = poly_eval(&t, &fx.a, &r);
            let y = t.neg(&t.mul(&fx.u, &ar));
            assert!(t.is_zero(&generic_fx_eval(&t, &fx, &r, &y)));
        }

        // Cross-check the reduced and squared evaluation forms at generic
        // base-field points of C.
        let mut checked = 0;
        for n in 0..P {
            let x = t.from_u64(n);
            let fv = poly_eval(&t, &f_poly, &x);
            let Some(y) = t.sqrt(&fv) else { continue };
            let a = poly_eval(&t, &fx.a, &x);
            let c = poly_eval(&t, &fx.c, &x);
            let ua = t.mul(&fx.u, &a);
            let den1 = t.mul(&c, &t.sub(&y, &ua));
            let den2 = t.mul(&a, &t.mul(&c, &c));
            if t.is_zero(&den1) || t.is_zero(&den2) {
                continue;
            }
            let v1 = generic_fx_eval(&t, &fx, &x, &y);
            let v2 = t.mul(&t.mul(&t.add(&y, &ua), &t.add(&y, &ua)), &t.inv(&den2));
            assert_eq!(v1, v2);
            checked += 1;
            if checked == 3 {
                break;
            }
        }
        assert_eq!(checked, 3);
        println!("generic f_u: exact residual, fibre, zero, and evaluation identities OK");
    }

    /// The reverse-trigonal resolvent cubic: check its pairing roots on a
    /// split fibre and its discriminant's complete branch/singularity pattern.
    #[test]
    fn trigonal_t_resolvent_diagnostic() {
        let t = Tower::new();
        let orbit = orbit_roots(&t);
        let sigma = compute_sigma_l0();
        let slot_x = |j: usize| orbit[sigma[j]].clone();
        let e_alpha = vec![slot_x(0), slot_x(1), slot_x(2), slot_x(4)];
        let fx = generic_fx_construct(&t, &e_alpha, &orbit).unwrap();
        let tt = trigonal_t_construct(&t, &fx);
        assert_eq!(tt.cubic[3], vec![t.one()]);

        // On a split fibre Q_k(x)=q4*prod(x-r_i), each of the three
        // pairings gives a root Z=q4*(r_i*r_j+r_k*r_l) of the cubic.
        let mut split_checked = false;
        for n in 1..P {
            let k = t.from_u64(n);
            let q = generic_fx_fibre_q(&t, &fx, &k);
            if q.len() != 5 {
                continue;
            }
            let roots = linear_roots_fp7(&t, &q);
            if roots.len() != 4 {
                continue;
            }
            let d_poly = poly_sub_t(&t, &fx.b, &poly_scale(&t, &fx.c, &k));
            let n_poly = poly_scale(
                &t,
                &poly_mul(
                    &t,
                    &fx.a,
                    &poly_add_t(&t, &fx.b, &poly_scale(&t, &fx.c, &k)),
                ),
                &t.neg(&fx.u),
            );
            let f_poly: Vec<El> = C_F.iter().map(|&c| t.from_u64(c)).collect();
            for x in &roots {
                let y = t.mul(
                    &poly_eval(&t, &n_poly, x),
                    &t.inv(&poly_eval(&t, &d_poly, x)),
                );
                assert_eq!(t.mul(&y, &y), poly_eval(&t, &f_poly, x));
                assert_eq!(generic_fx_eval(&t, &fx, x, &y), k);
            }
            for (i, j, l, m) in [(0usize, 1usize, 2usize, 3usize), (0, 2, 1, 3), (0, 3, 1, 2)] {
                let pair1 = t.mul(&roots[i], &roots[j]);
                let pair2 = t.mul(&roots[l], &roots[m]);
                let z = t.mul(&q[4], &t.add(&pair1, &pair2));
                let mut value = t.zero();
                for coeff in tt.cubic.iter().rev() {
                    value = t.add(&t.mul(&value, &z), &poly_eval(&t, coeff, &k));
                }
                assert!(
                    t.is_zero(&value),
                    "resolvent does not contain a pairing root"
                );
            }
            split_checked = true;
            break;
        }
        assert!(split_checked, "no base-field fibre split into four roots");

        // The resolvent and fibre discriminants must agree up to a nonzero
        // scalar. Both have eight simple roots and a double root at zero;
        // degree 10 gives the matching double root at infinity.
        let dq = generic_fx_discriminant(&t, &fx);
        assert_eq!(tt.discriminant.len(), dq.len());
        let scale_index = dq.iter().position(|c| !t.is_zero(c)).unwrap();
        let scale = t.mul(&tt.discriminant[scale_index], &t.inv(&dq[scale_index]));
        assert_eq!(tt.discriminant, poly_scale(&t, &dq, &scale));
        let expected = poly_mul(&t, &fx.branch_polynomial, &[t.zero(), t.zero(), t.one()]);
        assert_eq!(dq.len(), 11);
        assert_eq!(dq, poly_scale(&t, &expected, &dq[10]));
        for k in linear_roots_fp7(&t, &fx.branch_polynomial) {
            assert!(t.is_zero(&poly_eval(&t, &tt.discriminant, &k)));
            assert!(!t.is_zero(&poly_eval(&t, &poly_derivative(&t, &tt.discriminant), &k)));
        }
        let d0 = poly_eval(&t, &tt.discriminant, &t.zero());
        let d1 = poly_eval(&t, &poly_derivative(&t, &tt.discriminant), &t.zero());
        let d2 = poly_eval(
            &t,
            &poly_derivative(&t, &poly_derivative(&t, &tt.discriminant)),
            &t.zero(),
        );
        assert!(t.is_zero(&d0) && t.is_zero(&d1) && !t.is_zero(&d2));
        println!("trigonal T: 3 pairing roots checked; disc = k^2 * prod_8(k-k_i), degree 10");
    }

    /// Canonical adjoint basis ratio and its squarefree sextic hyperelliptic
    /// branch polynomial.
    #[test]
    fn canonical_adjoint_hyperelliptic_diagnostic() {
        let t = Tower::new();
        let orbit = orbit_roots(&t);
        let sigma = compute_sigma_l0();
        let slot_x = |j: usize| orbit[sigma[j]].clone();
        let e_alpha = vec![slot_x(0), slot_x(1), slot_x(2), slot_x(4)];
        let fx = generic_fx_construct(&t, &e_alpha, &orbit).unwrap();
        let tt = trigonal_t_construct(&t, &fx);
        let h = canonical_hyperelliptic_construct(&t, &fx, &tt);
        assert!(h.a[2].iter().any(|c| !t.is_zero(c)));
        println!(
            "canonical adjoint hyperelliptic: discriminant degree {}",
            h.discriminant.len() - 1
        );
        let roots = linear_roots_fp7(&t, &h.discriminant);
        assert_eq!(roots.len(), 6);
        println!(
            "canonical adjoint hyperelliptic: {} branch values in F_47^7",
            roots.len()
        );
    }

    /// Inspect the raw bigonal trace/norm before choosing a normalized model.
    #[test]
    #[ignore]
    fn bigonal_trace_norm_diagnostic() {
        let t = Tower::new();
        let orbit = orbit_roots(&t);
        let sigma = compute_sigma_l0();
        let slot_x = |j: usize| orbit[sigma[j]].clone();
        let e_alpha = vec![slot_x(0), slot_x(1), slot_x(2), slot_x(4)];
        let fx = generic_fx_construct(&t, &e_alpha, &orbit).unwrap();
        let tt = trigonal_t_construct(&t, &fx);
        let h = canonical_hyperelliptic_construct(&t, &fx, &tt);
        let [norm, trace, denominator] = bigonal_trace_norm_raw(&t, &fx, &h);
        println!(
            "bigonal raw degrees: a={}/{}/{}, norm={}, trace={}, denominator={}",
            h.a[0].len() - 1,
            h.a[1].len() - 1,
            h.a[2].len() - 1,
            norm.len() - 1,
            trace.len() - 1,
            denominator.len() - 1
        );
        let repeated = poly_gcd(&t, &norm, &poly_derivative(&t, &norm));
        println!(
            "bigonal norm: repeated-factor degree {}, gcd(norm,a2) degree {}",
            repeated.len() - 1,
            poly_gcd(&t, &norm, &h.a[2]).len() - 1
        );
        let norm_roots = linear_roots_fp7(&t, &norm);
        println!("bigonal norm: {} distinct rational roots", norm_roots.len());
        for (i, root) in norm_roots.iter().enumerate() {
            let factor = [t.neg(root), t.one()];
            let mut rest = norm.clone();
            let mut multiplicity = 0;
            while poly_is_zero(&t, &poly_mod(&t, &rest, &factor)) {
                rest = poly_div_exact(&t, &rest, &factor);
                multiplicity += 1;
            }
            println!(
                "bigonal norm root {i}: multiplicity {multiplicity}, prefix {:?}",
                &root[..2]
            );
        }
        let h_squared = poly_mul(&t, &repeated, &repeated);
        let branch = poly_div_exact(&t, &norm, &h_squared);
        println!(
            "bigonal normalized quotient: branch degree {}, squarefree gcd degree {}",
            branch.len() - 1,
            poly_gcd(&t, &branch, &poly_derivative(&t, &branch)).len() - 1
        );
        let ramification = poly_sub_t(
            &t,
            &poly_mul(&t, &trace, &trace),
            &poly_scale(&t, &poly_mul(&t, &denominator, &norm), &t.from_u64(4)),
        );
        let w = poly_gcd(&t, &ramification, &poly_derivative(&t, &ramification));
        println!(
            "bigonal section discriminant: degree {}, repeated-factor degree {}",
            ramification.len() - 1,
            w.len() - 1
        );
        let w_squared = poly_mul(&t, &w, &w);
        let section_branch = poly_div_exact(&t, &ramification, &w_squared);
        let scale_index = h.discriminant.iter().position(|c| !t.is_zero(c)).unwrap();
        let branch_scale = t.mul(
            &section_branch[scale_index],
            &t.inv(&h.discriminant[scale_index]),
        );
        println!(
            "bigonal section branch cofactor: degree {}, hyperelliptic disc up to scalar: {}",
            section_branch.len() - 1,
            poly_is_zero(
                &t,
                &poly_sub_t(
                    &t,
                    &section_branch,
                    &poly_scale(&t, &h.discriminant, &branch_scale),
                )
            )
        );
        let q = generic_fx_q_coeffs(&t, &fx);
        let b = poly_mul(&t, &q[0], &q[4]);
        let mut checked = 0;
        for n in 1..P {
            let u = t.from_u64(n);
            let a2u = poly_eval(&t, &h.a[2], &u);
            if t.is_zero(&a2u) {
                continue;
            }
            let ak: Vec<El> = h.a.iter().map(|c| poly_eval(&t, c, &u)).collect();
            let roots = linear_roots_fp7(&t, &ak);
            if roots.len() != 2 {
                continue;
            }
            let deltas: Vec<El> = roots
                .iter()
                .map(|k| {
                    let z = t.add(&t.add(&h.c0, &t.mul(&h.cinf, &t.mul(k, k))), &t.mul(&u, k));
                    t.sub(
                        &t.mul(&z, &z),
                        &t.mul(&t.from_u64(4), &poly_eval(&t, &b, k)),
                    )
                })
                .collect();
            let den = t.pow(&a2u, 4);
            let actual_norm = t.mul(&poly_eval(&t, &norm, &u), &t.inv(&den));
            let actual_trace = t.mul(&poly_eval(&t, &trace, &u), &t.inv(&den));
            assert_eq!(actual_norm, t.mul(&deltas[0], &deltas[1]));
            assert_eq!(actual_trace, t.add(&deltas[0], &deltas[1]));
            checked += 1;
            if checked == 8 {
                break;
            }
        }
        assert_eq!(checked, 8);
        println!("bigonal raw trace/norm: {checked} split fibres checked");
    }

    /// Certified bigonal output: an elliptic quotient and a genus-4 section
    /// curve, with explicit equations and exactly six simple branch points.
    #[test]
    fn bigonal_genus_diagnostic() {
        let t = Tower::new();
        let orbit = orbit_roots(&t);
        let sigma = compute_sigma_l0();
        let slot_x = |j: usize| orbit[sigma[j]].clone();
        let e_alpha = vec![slot_x(0), slot_x(1), slot_x(2), slot_x(4)];
        let fx = generic_fx_construct(&t, &e_alpha, &orbit).unwrap();
        let tt = trigonal_t_construct(&t, &fx);
        let h = canonical_hyperelliptic_construct(&t, &fx, &tt);
        let b = bigonal_construct(&t, &fx, &h);
        assert_eq!(linear_roots_fp7(&t, &b.quotient_branch).len(), 4);
        assert_eq!(linear_roots_fp7(&t, &b.section_branch).len(), 6);
        for u in linear_roots_fp7(&t, &b.section_branch) {
            let z = t
                .sqrt(&poly_eval(&t, &b.quotient_branch, &u))
                .expect("section branch point is not on the quotient model");
            let constant = poly_eval(&t, &b.section_constant, &u);
            let linear = poly_eval(&t, &b.section_linear, &u);
            let evaluate = |z: &El| t.add(&constant, &t.mul(&t.from_u64(2), &t.mul(&linear, z)));
            let plus_zero = t.is_zero(&evaluate(&z));
            let minus_zero = t.is_zero(&evaluate(&t.neg(&z)));
            assert_ne!(
                plus_zero, minus_zero,
                "not exactly one section branch point"
            );
        }
        let reconstructed_norm = poly_mul(
            &t,
            &poly_mul(&t, &b.norm_square, &b.norm_square),
            &b.quotient_branch,
        );
        assert_eq!(reconstructed_norm, b.norm_raw);
        let reconstructed_ramification = poly_mul(
            &t,
            &poly_mul(&t, &b.section_square, &b.section_square),
            &b.section_branch,
        );
        let ramification = poly_sub_t(
            &t,
            &poly_mul(&t, &b.trace_raw, &b.trace_raw),
            &poly_scale(
                &t,
                &poly_mul(&t, &b.denominator, &b.norm_raw),
                &t.from_u64(4),
            ),
        );
        assert_eq!(reconstructed_ramification, ramification);
        println!("bigonal nu T': squarefree quartic, genus 1");
        println!("bigonal nu T~': six simple ramification points, genus 4");
    }
}
