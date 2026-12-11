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
use crate::tower::{El, Tower};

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
}
