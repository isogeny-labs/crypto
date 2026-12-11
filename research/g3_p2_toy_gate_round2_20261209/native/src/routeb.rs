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
pub fn fx_construct(t: &Tower, e_a: &El, e_b: &El, e_c: &El, e_d: &El, delta: &El, b1: &El) -> FxData {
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
        assert!(problems.is_empty(), "f_x construction invalid: {:?}", problems);
        // Cross-check the fibre values directly: f_x(W_c) = b2.
        // f_x(W_c) - b1 = (e_c-e_a)(e_c-e_b)/h(e_c) = Delta (identity (4)).
        let ratio = t.mul(
            &t.mul(&t.sub(&fx.e_c, &fx.e_a), &t.sub(&fx.e_c, &fx.e_b)),
            &t.inv(&fx_h(&fx, &t, &fx.e_c)),
        );
        assert!(ratio == fx.delta, "f_x(W_c) - b1 != Delta");
        println!("  f_x(W_c) - b1 == Delta: OK");
    }
}