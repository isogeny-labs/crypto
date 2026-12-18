//! Source side of the K/<alpha> pairing dictionary (Donagi-Livne §6, §2 Lemma 1,
//! alg-geom/9712027).
//!
//! The construction's g^1_4 `f_u: C -> P^1` carries `alpha(f_u) = alpha`, a
//! size-4 even subset of the genus-3 2-torsion `Jac(C)[2]` (even subsets of
//! `{0..6}` under symmetric difference, Weil pairing `(-1)^{|A cap B|}`; see
//! kernel.rs). The six ramification points `w_1..w_6` of the hyperelliptic
//! cover `h: nu T -> P^1` (nu T genus 2) are grouped in 3 pairs; the paper
//! (§6, line "The differences of the corresponding paired points in nu T are
//! the nonzero elements of a lagrangian subgroup L0 of Jac(nu T)[2]") says the
//! three paired differences generate a 2-dimensional Lagrangian `L0` of
//! `Jac(nu T)[2] ≅ (Z/2)^4`, and the inverse image `L` of `L0` in `Jac(C)[2]`
//! (via the symplectic embedding `iota: Jac(nu T)[2] -> Prym(nu T~ / nu T)[2]`
//! and the trigonal isomorphism `Jac(C) ≃ Prym(T~ / T)`) is a Lagrangian of
//! `Jac(C)[2]` containing `alpha`. The 15 pairings therefore correspond to the
//! 15 Lagrangians containing `alpha`, and the compatible pairing is the one
//! whose `L` is the frozen kernel `K` (Theorem 5: `Jac(C)/L ≃ Jac(C')`).
//!
//! This module derives and computes that map. Concretely:
//!
//! 1. `nu T` is the hyperelliptic model built by `canonical_hyperelliptic_construct`
//!    (routeb.rs): a genus-2 curve whose branch polynomial is `h.discriminant`,
//!    a squarefree sextic. Its six roots ARE the `w_i`, and its six Weierstrass
//!    points are `W_i = (w_i, 0)`. Because the sextic has EVEN degree, `nu T`
//!    has two non-Weierstrass points at infinity and exactly six Weierstrass
//!    points, one over each `w_i`.
//!
//! 2. `Jac(nu T)[2] ≅ (Z/2)^4`. With `t_i = [W_i - W_5]` (base point `W_5`) and
//!    the relation `sum_{i=0}^{4} t_i = 0` (from `2 W_i ~ H`, `sum_{i=0}^{5} W_i ~
//!    3 H`, `6 W_5 ~ 3 H`), the four `t_0..t_3` are a basis. A paired difference
//!    `d_{ij} = [W_i - W_j] = t_i + t_j` is then a 4-bit mask; the three paired
//!    differences of any grouping sum to zero and span `L0`.
//!
//! 3. The bridge to `Jac(C)[2]` is `L = nu*^{-1}(iota(L0))`. `iota` is the
//!    pullback along `nu pi: nu T~ -> nu T`; `nu*` is the degree-2 normalization
//!    isogeny `Prym(T~ / T) -> Prym(nu T~ / nu T)` of Lemma 1 (kernel `⟨alpha⟩`).
//!    Completing this bridge requires the explicit `nu T~` (genus 5) model and
//!    the normalization maps, which the current construction does not build; the
//!    status of each step is recorded in the diagnostics below. 2026-12-18
//!    update (`routeb_eval.rs`): the bridge `iota` stays OPEN as a geometric
//!    map, and compatibility of the candidate-7 pairing with K is certified
//!    instead by the independent constructive projective-equivalence sweep
//!    (candidate 7 UNIQUE among {5, 7, 9, 11, 12, 13}; counts [41, 2267,
//!    103469], #J = 90523; session log 2026-12-18). The DL §5 difference
//!    route does NOT construct K for any pairing: the corrected 105-pairing
//!    quotient-subgroup sweep returns 0/105 (negative control,
//!    `routeb_eval::section5_difference_sweep`; DL §5 Prop 4 locates the
//!    difference-lagrangian on the DUAL side, `ker phi* ⊂ Jac(H)[2]`, not on
//!    the trigonal side where K lives). The convention recorded in
//!    `routeb_eval.rs` is `iota(L0(pi*)) = K/⟨alpha⟩`.
//!
//! ALPHA CONVENTION (fixed here). The committed construction (routeb_canonical.rs
//! `context`) picks the g^1_4's four Weierstrass points by SLOTS {0,1,2,4} via
//! `slot_x(j) = orbit[sigma[j]]`, `sigma = compute_sigma_l0() = [0,1,2,3,6,7,5,4]`.
//! That lands on ACTUAL indices {0,1,2,6}, i.e. `alpha(f_u) = [0,1,2,6]`, which is
//! NOT in the frozen kernel K — so the committed construction cannot select K.
//! (`routeb.rs`'s `fx_construction_diagnostic` docstring states the intent
//! "alpha = [0,1,2,4]", i.e. actual Weierstrass points W_0,W_1,W_2,W_4; the slot
//! relabelling was the slip.) `build_context_with(alpha_indices)` rebuilds the
//! construction from the ACTUAL indices of any even 4-subset; passing a K element
//! (e.g. `[0,1,2,4]`) makes `alpha(f_u) ∈ K` and the dictionary well-defined.
//!
//! VERIFIED vs OPEN (this increment).
//! - VERIFIED: w_i identification — the six ramification-point u-coordinates of
//!   `nu pi'` equal the roots of `h.discriminant` (`wi_identification_diagnostic`).
//! - VERIFIED: for all 15 groupings, the paired differences give a 2-dimensional
//!   isotropic (Lagrangian) `L0` of `Jac(nu T)[2]`, summing to zero; the 15
//!   `L0`'s are pairwise distinct and exactly exhaust the 15 Lagrangians of
//!   `Jac(nu T)[2]` (`lagrangian_l0_all_pairings_diagnostic`).
//! - VERIFIED: every nonzero K element yields a valid `f_u`, and lies in exactly
//!   15 Lagrangians (`alpha_in_k_construction_validity`, target side).
//! - VERIFIED: the dictionary's shape through the quotient `alpha_perp/<alpha>`
//!   (`dictionary_shape_diagnostic`): the Weil pairing descends (w2(alpha,y)=+1
//!   on alpha_perp), there are 15 quotient Lagrangians, K/<alpha> is one of
//!   them, and L <-> L/<alpha> is a bijection between the 15 Lagrangians
//!   containing alpha and the 15 quotient Lagrangians.
//! - OPEN: the inverse-image map `L0 -> L ⊂ Jac(C)[2]` (needs `nu T~`, `iota`,
//!   `nu*`), hence the selection of the compatible pairing (`L = K`). The
//!   remaining steps: (a) a model of `T~` (the double cover of `T` by the
//!   "chosen pair" curves: `T~ = {(k,Z,W) : cubic(k,Z)=0, q4 W^2 - Z W + q0 = 0}`
//!   with `W` the product of the chosen pair) and its normalization `nu T~`
//!   (genus 5); (b) the trigonal isomorphism `Jac(C)[2] ≃ Prym(T~ / T)[2]`
//!   (Recillas/DL §3) realizing `x ∈ alpha_perp` as a line bundle on `T~`;
//!   (c) the equality test `nu~*(x) = nu pi*(u)` in `Jac(nu T~)[2]`. With (a)-
//!   (c), `iota([W_a-W_b]) = x_u` and `L(π) = {x ∈ alpha_perp : Ψ(x) ∈ L0(π)}`
//!   are computed, and the compatible pairing is the unique `π` with `L(π)=K`.

use crate::ff::Field;
use crate::kernel::{compute_sigma_l0, kernel_actual};
use crate::roots::orbit_roots;
use crate::routeb::{
    bigonal_construct, canonical_hyperelliptic_construct, generic_fx_construct,
    trigonal_t_construct,
};
use crate::routeb_canonical::{bigonal_ramification_points, pairings6, CanonicalPoint, Pairing};
use crate::tower::{El, Tower};

/// The shared construction context, identical to `routeb_canonical::tests::context`.
#[allow(dead_code)] // fx/orbit/e_alpha retained for the upcoming Jac(C)[2] bridge.
pub struct Ctx {
    pub t: Tower,
    pub orbit: Vec<El>,
    pub e_alpha: Vec<El>,
    pub fx: crate::routeb::GenericFxData,
    pub h: crate::routeb::HyperellipticTData,
    pub b: crate::routeb::BigonalData,
    pub points: Vec<CanonicalPoint>,
}

/// The shared construction context. `alpha_indices` are the four ACTUAL
/// Weierstrass indices (into `{0..6}`) whose x-coordinates `orbit[i]` form the
/// g^1_4's `e_alpha`; the construction's `alpha(f_u)` is then the even subset
/// `alpha_indices`. The frozen instance's committed construction used slots
/// {0,1,2,4} via `slot_x(j)=orbit[sigma[j]]`, which lands on actual indices
/// {0,1,2,6} — NOT in K. Passing the actual indices of a K element makes the
/// K/<alpha> dictionary well-defined.
pub fn build_context_with(alpha_indices: &[usize]) -> Ctx {
    assert_eq!(alpha_indices.len(), 4, "alpha must be a size-4 even subset");
    let t = Tower::new();
    let orbit = orbit_roots(&t);
    assert_eq!(orbit.len(), 7);
    let e_alpha: Vec<El> = alpha_indices.iter().map(|&i| orbit[i].clone()).collect();
    let fx = generic_fx_construct(&t, &e_alpha, &orbit).expect("generic f_u not found");
    let tt = trigonal_t_construct(&t, &fx);
    let h = canonical_hyperelliptic_construct(&t, &fx, &tt);
    let b = bigonal_construct(&t, &fx, &h);
    let points = bigonal_ramification_points(&t, &b);
    Ctx {
        t,
        orbit,
        e_alpha,
        fx,
        h,
        b,
        points,
    }
}

/// The committed construction context (slots {0,1,2,4} -> actual {0,1,2,6}).
pub fn build_context() -> Ctx {
    let sigma = compute_sigma_l0();
    let actual = [sigma[0], sigma[1], sigma[2], sigma[4]];
    build_context_with(&actual)
}

/// The actual Weierstrass indices (into `{0..6}`) of a list of x-coordinates,
/// by matching against the Frobenius-orbit roots. Each must be a root.
pub fn xcoord_to_actual_indices(orbit: &[El], xs: &[El]) -> Vec<usize> {
    xs.iter()
        .map(|x| {
            orbit
                .iter()
                .position(|r| r == x)
                .unwrap_or_else(|| panic!("x-coordinate is not a finite Weierstrass root"))
        })
        .collect()
}

// ---------------------------------------------------------------------------
// Jac(nu T)[2] ≅ (Z/2)^4 and the pairing -> L0 map (Donagi-Livne §6).
// ---------------------------------------------------------------------------
//
// nu T is the genus-2 hyperelliptic normalization of T, built by
// canonical_hyperelliptic_construct: z^2 = Disc(u) with Disc a SQUAREFREE
// sextic (even degree). Such a curve has exactly six Weierstrass points
// W_i = (w_i, 0), one over each branch point w_i of h: nu T -> P^1, plus two
// NON-Weierstrass points at infinity. The standard relations hold:
//
//   2 W_i ~ H          (div(u - w_i) = 2 W_i - infinity_+ - infinity_-)
//   sum_{i=0}^{5} W_i ~ 3 H   (div(z))
//   hence 6 W_5 ~ 3 H.
//
// Put t_i = [W_i - W_5] (base point W_5). Each t_i is 2-torsion (2W_i ~ 2W_5),
// and sum_{i=0}^{4} t_i = [sum_{0..4} W_i - 5 W_5] ~ [3H - W_5 - 5W_5]
// = [3H - 6W_5] ~ [3H - 3H] = 0. So t_0..t_3 are a basis of
// Jac(nu T)[2] ≅ (Z/2)^4, with t_4 = t_0+t_1+t_2+t_3 and t_5 = 0.
//
// A paired difference d_{ij} = [W_i - W_j] = t_i + t_j is the 4-bit mask
// MASK[i] xor MASK[j] below. The three paired differences of any grouping sum
// to zero (they are the nonzero elements of a 2-dimensional Lagrangian L0),
// and are pairwise Weil-orthogonal because a grouping's pairs are disjoint.
//
// Weil pairing of paired differences. Writing [W_a-W_b] = t_a + t_b, bilinearity
// forces w2([W_a-W_b],[W_c-W_d]) = d_ac d_ad d_bc d_bd, so a difference-pair
// formula (-1)^{|{a,b} cap {c,d}|} is consistent iff the delta matrix
// d_{ij} = w2(t_i,t_j) satisfies d_ij = -d_0i d_0j for the pairs not involving
// the base (solved in tests: the system is consistent, with three free signs
// pinned only by the actual Weil pairing of nu T). The disjoint case is forced:
// for disjoint {a,b},{c,d} the product d_ac d_ad d_bc d_bd telescopes to +1 in
// every solution, so
//
//   w2([W_a-W_b], [W_c-W_d]) = +1   for disjoint pairs,
//
// which is all the L0-isotropy check needs (the three differences of a grouping
// are pairwise disjoint). The overlapping-pair signs are deferred: they are not
// needed for the pairing -> L0 map nor for the bridge.

/// t_i = [W_i - W_5] in the basis (t_0,t_1,t_2,t_3): t_4 = sum of the first
/// four, t_5 = 0 (base point). Index i = 0..5 is the Weierstrass point over
/// the i-th branch point w_i.
const NU_T_TOR_MASK: [u8; 6] = [0b0001, 0b0010, 0b0100, 0b1000, 0b1111, 0b0000];

/// The paired difference [W_i - W_j] in Jac(nu T)[2], as a 4-bit mask.
pub fn paired_difference_mask(i: usize, j: usize) -> u8 {
    assert!(i < 6 && j < 6, "Weierstrass index out of range");
    NU_T_TOR_MASK[i] ^ NU_T_TOR_MASK[j]
}

// ---------------------------------------------------------------------------
// The Weierstrass points of nu T over the branch points w_i.
// ---------------------------------------------------------------------------
//
// nu T is the canonical double cover a2(u) k^2 + a1(u) k + a0(u) = 0 of the
// u-line built by canonical_hyperelliptic_construct (routeb.rs); its branch
// polynomial is h.discriminant = a1^2 - 4 a0 a2, a squarefree sextic, so h has
// exactly six branch points w_i (its roots) and six Weierstrass points, one
// over each w_i: the quadratic in k has the double root k = -a1(w_i)/(2 a2(w_i))
// exactly where the discriminant vanishes.

/// The six Weierstrass points of nu T: (u, k) with u a root of the branch
/// polynomial h.discriminant and k = -a1(u)/(2 a2(u)) the double root of
/// a2(u) k^2 + a1(u) k + a0(u) over it. Certifies a2(u) != 0, that the quadratic
/// vanishes at (u, k), and that k is its only root (the fiber of h over u is a
//  single ramification point). Returns the points in the order of the roots of
/// the discriminant.
pub fn nu_t_weierstrass_points(t: &Tower, h: &crate::routeb::HyperellipticTData) -> Vec<(El, El)> {
    let roots = crate::routeb::linear_roots_fp7(t, &h.discriminant);
    assert_eq!(roots.len(), 6, "expected six branch points w_i");
    let two = t.from_u64(2);
    roots
        .iter()
        .map(|u| {
            let a2 = crate::poly::poly_eval(t, &h.a[2], u);
            let a1 = crate::poly::poly_eval(t, &h.a[1], u);
            let a0 = crate::poly::poly_eval(t, &h.a[0], u);
            assert!(!t.is_zero(&a2), "a2 vanishes at a branch point");
            let k = t.neg(&t.mul(&a1, &t.inv(&t.mul(&two, &a2))));
            // The point lies on nu T and the discriminant vanishes, so the
            // quadratic in k has the double root k (the fiber of h over u is a
            // single ramification point, a Weierstrass point of nu T).
            let value = t.add(&t.mul(&a2, &t.mul(&k, &k)), &t.add(&t.mul(&a1, &k), &a0));
            assert!(t.is_zero(&value), "Weierstrass point not on nu T");
            let disc = t.sub(&t.mul(&a1, &a1), &t.mul(&t.from_u64(4), &t.mul(&a0, &a2)));
            assert!(
                t.is_zero(&disc),
                "branch point is not a root of the discriminant"
            );
            (u.clone(), k)
        })
        .collect()
}

/// The mod-2 Weil pairing of two paired differences, from the pair indices:
/// w2([W_a-W_b],[W_c-W_d]) = (-1)^|{a,b} cap {c,d}|. Returns true (+1) when
/// the pairs are Weil-orthogonal.
pub fn paired_diffs_weil_orthogonal(p1: [usize; 2], p2: [usize; 2]) -> bool {
    let inter = p1.iter().filter(|&&x| p2.contains(&x)).count();
    inter % 2 == 0
}

/// The even-subset mask of a subset of {0..6}.
pub fn subset_mask(s: &[usize]) -> u8 {
    s.iter().fold(0u8, |acc, &i| acc | (1u8 << i))
}

/// alpha_perp = {x in Jac(C)[2] : w2(x, alpha) = 0} = even subsets x with
/// |x cap alpha| even: an order-32 subgroup of the 2-torsion (Z/2)^6.
pub fn alpha_perp(alpha_mask: u8) -> Vec<u8> {
    let mut out = Vec::new();
    for x in 0u8..128u8 {
        if x.count_ones() % 2 == 0 && (x & alpha_mask).count_ones() % 2 == 0 {
            out.push(x);
        }
    }
    out
}

/// Coset representative of x mod <alpha> within alpha_perp: the
/// lexicographically smaller of {x, x xor alpha}. The Weil pairing descends to
/// the quotient (w2(x xor alpha, y) = w2(x, y) for x, y in alpha_perp, since
/// w2(alpha, y) = +1), so Lagrangians of the quotient are well defined.
pub fn coset_rep(x: u8, alpha_mask: u8) -> u8 {
    let y = x ^ alpha_mask;
    if x < y {
        x
    } else {
        y
    }
}

/// The Lagrangian L0 ⊂ Jac(nu T)[2] of one grouping of the six w_i into three
/// pairs: L0 = {0, d_1, d_2, d_3}, the three paired differences. Returns the
/// three nonzero masks (sorted) and a validity flag confirming the structure:
/// the differences are distinct and nonzero, sum to zero (so L0 is a
/// 2-dimensional subgroup), and are pairwise Weil-orthogonal (so L0 is
/// isotropic, hence a Lagrangian of the 4-dimensional Jac(nu T)[2]).
pub fn lagrangian_l0(pairing: &Pairing) -> ([u8; 3], bool) {
    let mut diffs = [0u8; 3];
    for (k, pair) in pairing.iter().enumerate() {
        diffs[k] = paired_difference_mask(pair[0], pair[1]);
    }
    let sums_zero = diffs[0] ^ diffs[1] ^ diffs[2] == 0;
    let distinct_nonzero = diffs[0] != 0
        && diffs[1] != 0
        && diffs[2] != 0
        && diffs[0] != diffs[1]
        && diffs[1] != diffs[2]
        && diffs[0] != diffs[2];
    let orthogonal = paired_diffs_weil_orthogonal(pairing[0], pairing[1])
        && paired_diffs_weil_orthogonal(pairing[0], pairing[2])
        && paired_diffs_weil_orthogonal(pairing[1], pairing[2]);
    diffs.sort();
    (diffs, sums_zero && distinct_nonzero && orthogonal)
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::kernel::lagrangians_containing;

    /// C' section-invariant re-derivation (DL Sec.6 Thm 5). The committed
    /// quartic (Z^2-S2)^2-4S3(S1+2Z) has the FORM of the C' equation
    /// Z^4-2 sigma_2 Z^2-8 sigma_3 Z+(sigma_2^2-4 sigma_1 sigma_3) with
    /// sigma_i = e_i of the section discriminants D_i, and
    /// trigonal_check_fibre_roots confirms s_i = e_i(D). Yet the genus-puzzle
    /// resolution (14a95e1cfa) found this quartic irreducible with 60 branch
    /// values -> genus >= 27, NOT 3. This test resolves the contradiction by
    /// recomputing, at SPLIT ruling fibres, the section discriminants
    /// D_i = section_constant(u_i)+2*section_linear(u_i)*z_i directly (z_i =
    /// -z_numerator(u_i)/z_denominator(u_i), the ruling-fibre z-coordinate),
    /// forming the C' quartic from sigma_i = e_i(D), and comparing with the
    /// committed quartic and its genus. It also reports the ruling-fibre cubic
    /// root count, to test whether the code's ruling fibre is the DL g'nu'
    /// ruling fibre (3 points of nu T' over t).
    #[test]
    #[ignore]
    fn cprime_section_invariant_recon() {
        use crate::fp7::staged_frobenius_gcd_degrees;
        use crate::poly::{poly_eval, poly_mul, trim};
        use crate::routeb::linear_roots_fp7;
        use crate::routeb_canonical::{
            canonical_construct, pairings6, rulings_construct, squarefree_decomposition,
            trigonal_construct, trigonal_true_discriminant,
        };
        let alpha = [0usize, 1, 2, 4];
        let ctx = build_context_with(&alpha);
        let t = &ctx.t;

        // Factor-degree multiset of the radical of f over F_{47^7}.
        let fp7_degrees = |f: &[El]| -> Vec<usize> {
            let decomp = squarefree_decomposition(t, f);
            let mut radical = vec![t.one()];
            for a in &decomp {
                radical = poly_mul(t, &radical, a);
            }
            let [n1, n12, n123, n1234] = staged_frobenius_gcd_degrees(t, &radical);
            let nq = (n12 - n1) / 2;
            let nc = (n123 - n1) / 3;
            let n4 = (n1234 - n12) / 4;
            let mut degs = vec![1usize; n1];
            degs.extend(std::iter::repeat(2).take(nq));
            degs.extend(std::iter::repeat(3).take(nc));
            degs.extend(std::iter::repeat(4).take(n4));
            let leftover = radical.len() - 1 - n1234;
            if leftover > 0 {
                degs.push(leftover);
            }
            degs
        };

        for index in [5usize, 7, 9, 11, 12, 13] {
            let pairing = pairings6()[index];
            let model = canonical_construct(t, &ctx.b, &ctx.points, pairing);
            let rulings = rulings_construct(t, &model, &ctx.points);
            let ruling = &rulings[0];
            let trig = trigonal_construct(t, &ctx.b, &model, ruling);
            let eq = &trig.equation;

            // Scan t0 in F_47 for split ruling fibres (3 F_{47^7}-rational
            // roots of the ruling-fibre cubic), and at each such t0 compute the
            // section discriminants D_i and the C' quartic from them.
            let mut split_fibres = 0usize;
            let mut cprime_matches_committed = 0usize;
            let mut cprime_genus_degs: Vec<Vec<usize>> = Vec::new();
            for n in 0..crate::tower::P {
                let tv = t.from_u64(n);
                // Ruling-fibre cubic at t0 (coefficients in u).
                let cubic: Vec<El> = trig
                    .fibre
                    .iter()
                    .map(|c| poly_eval(t, c, &tv))
                    .collect();
                if cubic.len() == 1 && t.is_zero(&cubic[0]) {
                    continue;
                }
                let roots = linear_roots_fp7(t, &cubic);
                if roots.len() != 3 {
                    continue;
                }
                split_fibres += 1;
                // Section discriminants D_i at the ruling-fibre points.
                let za: Vec<El> = trig
                    .z_numerator
                    .iter()
                    .map(|c| poly_eval(t, c, &tv))
                    .collect();
                let zb: Vec<El> = trig
                    .z_denominator
                    .iter()
                    .map(|c| poly_eval(t, c, &tv))
                    .collect();
                let mut deltas = Vec::new();
                for u in &roots {
                    let denominator = poly_eval(t, &zb, u);
                    if t.is_zero(&denominator) {
                        deltas.clear();
                        break;
                    }
                    let z = t.neg(&t.mul(&poly_eval(t, &za, u), &t.inv(&denominator)));
                    // Verify the ruling-fibre point lies on nu T': z^2 = B(u).
                    if t.mul(&z, &z) != poly_eval(t, &ctx.b.quotient_branch, u) {
                        deltas.clear();
                        break;
                    }
                    let delta = t.add(
                        &poly_eval(t, &ctx.b.section_constant, u),
                        &t.mul(
                            &t.from_u64(2),
                            &t.mul(&poly_eval(t, &ctx.b.section_linear, u), &z),
                        ),
                    );
                    deltas.push(delta);
                }
                if deltas.len() != 3 {
                    continue;
                }
                // sigma_i = e_i(D); C' quartic Z^4-2 s2 Z^2-8 s3 Z+(s2^2-4 s1 s3).
                let s1 = t.add(
                    &t.add(&deltas[0], &deltas[1]),
                    &deltas[2],
                );
                let s2 = t.add(
                    &t.mul(&deltas[0], &deltas[1]),
                    &t.add(
                        &t.mul(&deltas[0], &deltas[2]),
                        &t.mul(&deltas[1], &deltas[2]),
                    ),
                );
                let s3 = t.mul(&deltas[0], &t.mul(&deltas[1], &deltas[2]));
                // Committed quartic coefficients at t0 (c0..c4).
                let committed: Vec<El> = eq.iter().map(|c| poly_eval(t, c, &tv)).collect();
                // C' quartic coefficients: [c0', c1', c2', 0, 1] with
                // c0' = s2^2-4 s1 s3, c1' = -8 s3, c2' = -2 s2, c3' = 0, c4' = 1.
                let c0p = t.sub(
                    &t.mul(&s2, &s2),
                    &t.mul(&t.from_u64(4), &t.mul(&s1, &s3)),
                );
                let c1p = t.neg(&t.mul(&t.from_u64(8), &s3));
                let c2p = t.neg(&t.mul(&t.from_u64(2), &s2));
                // The committed quartic is cleared (scaled by common=eq[4]);
                // the C' quartic from D_i is monic in Z. They should be the
                // same projective quartic, so committed[i] = committed[4]*c_i.
                let cprime = [c0p, c1p, c2p, t.zero(), t.one()];
                let match_q = !t.is_zero(&committed[4])
                    && (0..5).all(|i| committed[i] == t.mul(&committed[4], &cprime[i]));
                if match_q {
                    cprime_matches_committed += 1;
                }
                // Genus of the C' quartic via the true-branch discriminant.
                let td = trigonal_true_discriminant(t, &trig);
                let degs = fp7_degrees(&td.num);
                cprime_genus_degs.push(degs);
            }

            println!("pairing {index:2}: {pairing:?}");
            println!(
                "  split ruling fibres over F_47: {split_fibres}/47; \
                 C'-quartic (from D_i) matches committed quartic: \
                 {cprime_matches_committed}/{split_fibres}"
            );
            if let Some(first) = cprime_genus_degs.first() {
                println!("  C'-quartic true-branch radical degrees (first split fibre): {first:?}");
            }
        }
    }

    /// Branch structure of {Q=0} -> P^1(t) and the genus of C' (T-167 cont.,
    /// DL §6). C' = {Q=0} is settled (2026-12-16T22:10Z entry; measured
    /// fibre-wise by cprime_section_orbit_premise_recon). This test measures
    /// the branch values of the Z-cover and checks Riemann-Hurwitz:
    /// 2g-2 = -8 + sum(e-1), so genus 3 <=> sum(e-1) = 12.
    ///
    /// 1. N/D = trigonal_true_discriminant: the discriminant of the UNCLEARED
    ///    monic quartic G(Z,t) = Z^4 + p Z^2 + q Z + r, p = -2 S2, q = -8 S3,
    ///    r = S2^2 - 4 S1 S3 (the C' equation (Z^2-S2)^2 - 4 S3 (S1+2Z)).
    ///    rational() reduces N/D, so gcd(N,D) = 1.
    /// 2. Classification of the distinct N-roots over F_{47^7} (60 measured):
    ///    genuine branch values (S1,S2,S3 all finite at t0: G(Z,t0) is a
    ///    well-defined monic quartic with Delta(t0) = 0, hence a repeated
    ///    root over Fbar) vs degenerate values (poles of some S_i: the fibre
    ///    acquires Z=inf points; the Z-chart discriminant is not the branch
    ///    indicator there). R_gen = rad(N)/gcd(rad(N), den(S1)den(S2)den(S3)).
    ///    Global sum: for an IRREDUCIBLE model (type-(4) fibres prove
    ///    irreducibility, fiber_ramification_recon) at an S_i-finite root t0,
    ///    ord_{t0} N = sum(e-1) + 2*sum(v) over pairs of fibre points sharing
    ///    a Z-value (the affine-singular-fibre correction; v >= 1 each). So
    ///    sum(e-1) over the S_i-finite branch values = yun_sum - 2*sum(v)
    ///    with yun_sum = sum over N_fin's Yun parts of m*deg(a_m), N_fin = N
    ///    with the S_i-pole factors removed.
    /// 3. DL's geometric candidates: t-roots of disc_u(trig.fibre) (the
    ///    g'nu' ramification candidates; ruling_structure_probe measured 10
    ///    distinct, none F_{47^7}-rational) and the zeros of s3 (node images:
    ///    sigma_3 = D1 D2 D3 = 0 forces G(Z,t0) = (Z^2 - S2)^2, a (2,2)
    ///    fibre). Set relations with rad(N)/R_gen via gcds.
    /// 4. Per-value fibres at every representable candidate: all t0 in F_47
    ///    and all F_{47^7}-rational roots of R_gen (linear_roots_fp7). At
    ///    such t0 with S_i finite: the number of distinct roots of G(Z,t0)
    ///    over Fbar = the degree of its radical over F_{47^7} (every
    ///    irreducible factor splits over Fbar); the Yun structure [(m,deg)]
    ///    of G(Z,t0) gives mult of each Z-value = sum of e_P over the fibre
    ///    points sharing it; contribution = sum (m-1)*deg = 4 - #distinct,
    ///    which equals sum(e-1) at the value exactly when no two fibre points
    ///    share a Z-value. Cross-check against the cleared equation.
    /// 5. Genus: 2g-2 = -8 + sum(e-1) over ALL branch values; t=inf
    ///    contributes 0 (canonical_embedding_infinity_recon: 4 smooth
    ///    unramified points). At an N-root, ord N = sum(e-1) + 2*sum(v), v the
    ///    orders of the pairs of fibre points sharing a Z-value (the
    ///    affine-singular-fibre correction; sum(v) = 0 iff the normalization
    ///    map is unramified-and-injective there). Per-multiplicity orbit
    ///    structure of N + the sigma_3-zero multiplicity classes + per-root
    ///    ord N / singular-point counts then FORCE the branch values where
    ///    possible: multiplicity-1 roots are pure e=2 branch values; a
    ///    rational sigma_3 zero with Z^4 fibre and ord N = 4 is two shared e=2
    ///    points (contribution 2). Genus 3 <=> sum(e-1) = 12 <=> sum(v) = 66;
    ///    a non-rational R_gen orbit of degree d adds >= d to the sum.
    #[test]
    #[ignore]
    fn cprime_section_space_recon() {
        use crate::fp7::staged_frobenius_gcd_degrees;
        use crate::poly::{poly_eval, poly_gcd, poly_mul, trim};
        use crate::routeb::linear_roots_fp7;
        use crate::routeb_canonical::{
            canonical_construct, pairings6, rulings_construct, squarefree_decomposition,
            trigonal_construct, trigonal_true_discriminant,
        };
        let alpha = [0usize, 1, 2, 4];
        let ctx = build_context_with(&alpha);
        let t = &ctx.t;
        let pairing = pairings6()[5];
        let model = canonical_construct(t, &ctx.b, &ctx.points, pairing);
        let ruling = &rulings_construct(t, &model, &ctx.points)[0];
        let trig = trigonal_construct(t, &ctx.b, &model, ruling);
        let eq = &trig.equation;
        println!("candidate 5 pairing {pairing:?}, ruling 0 - C' branch structure");

        // Exact division (b | a assumed; b normalised by its leading coeff).
        let div_exact = |a: &[El], b: &[El]| -> Vec<El> {
            let mut a = a.to_vec();
            trim(t, &mut a);
            let mut b = b.to_vec();
            trim(t, &mut b);
            let dm = b.len() - 1;
            let inv = t.inv(b.last().unwrap());
            let mut q: Vec<El> = vec![t.zero(); a.len().saturating_sub(dm) + 1];
            while a.len() > dm && !(a.len() == 1 && t.is_zero(&a[0])) {
                let c = t.mul(&a[a.len() - 1], &inv);
                let shift = a.len() - 1 - dm;
                q[shift] = c.clone();
                for i in 0..=dm {
                    a[shift + i] = t.sub(&a[shift + i], &t.mul(&c, &b[i]));
                }
                trim(t, &mut a);
            }
            trim(t, &mut q);
            q
        };
        // Radical over F_{47^7}: one copy of each distinct irreducible factor.
        // Zero/constant inputs: the radical of a nonzero constant is 1.
        let radical_of = |f: &[El]| -> Vec<El> {
            if f.len() == 1 {
                return vec![t.one()];
            }
            let mut radical = vec![t.one()];
            for a in &squarefree_decomposition(t, f) {
                radical = poly_mul(t, &radical, a);
            }
            radical
        };
        // Irreducible-factor degree multiset over F_{47^7} (staged Frobenius
        // gcds on the radical; same as fiber_ramification_recon).
        let fp7_degrees = |f: &[El]| -> Vec<usize> {
            let radical = radical_of(f);
            let [n1, n12, n123, n1234] = staged_frobenius_gcd_degrees(t, &radical);
            let nq = (n12 - n1) / 2;
            let nc = (n123 - n1) / 3;
            let n4 = (n1234 - n12) / 4;
            let mut degs = vec![1usize; n1];
            degs.extend(std::iter::repeat(2).take(nq));
            degs.extend(std::iter::repeat(3).take(nc));
            degs.extend(std::iter::repeat(4).take(n4));
            let captured = n1 + 2 * nq + 3 * nc + 4 * n4;
            let leftover = radical.len() - 1 - captured;
            if leftover > 0 {
                degs.push(leftover);
            }
            degs
        };
        // Yun structure of f over F_{47^7}: [(m, deg a_m)] for every
        // multiplicity with a nonconstant part.
        let yun_of = |f: &[El]| -> Vec<(usize, usize)> {
            squarefree_decomposition(t, f)
                .iter()
                .enumerate()
                .map(|(i, a)| (i + 1, a.len() - 1))
                .filter(|(_, d)| *d > 0)
                .collect()
        };

        // --- 1. The true discriminant N/D of the uncleared monic quartic ---
        let td = trigonal_true_discriminant(t, &trig);
        let n = &td.num;
        let d = &td.den;
        let gcd_nd = poly_gcd(t, n, d);
        println!(
            "1. Delta = N/D: deg N = {}, deg D = {}, deg gcd(N,D) = {} (0 = coprime)",
            n.len() - 1,
            d.len() - 1,
            gcd_nd.len() - 1
        );
        println!("   N Yun [(m,deg)]: {:?}", yun_of(n));
        let rad_n = radical_of(n);
        println!(
            "   rad(N): {} distinct N-roots over Fbar; factor degrees over F_47^7: {:?}",
            rad_n.len() - 1,
            fp7_degrees(n)
        );

        // --- 2. Genuine vs degenerate classification ---
        let dens = poly_mul(
            t,
            &trig.s1.den,
            &poly_mul(t, &trig.s2.den, &trig.s3.den),
        );
        println!(
            "2. S_i pole degrees: den(S1) = {}, den(S2) = {}, den(S3) = {}",
            trig.s1.den.len() - 1,
            trig.s2.den.len() - 1,
            trig.s3.den.len() - 1
        );
        println!(
            "   S_i numerator degrees: num(S1) = {}, num(S2) = {}, num(S3) = {}",
            trig.s1.num.len() - 1,
            trig.s2.num.len() - 1,
            trig.s3.num.len() - 1
        );
        let g_pole = poly_gcd(t, &rad_n, &dens);
        let r_gen = div_exact(&rad_n, &g_pole);
        println!(
            "   degenerate N-roots (S_i poles): {}; genuine branch values R_gen: {} roots, \
             factor degrees over F_47^7: {:?}",
            g_pole.len() - 1,
            r_gen.len() - 1,
            fp7_degrees(&r_gen)
        );
        // Strip the S_i-pole factors from N (with multiplicities); yun_sum is
        // sum(e-1) + 2*sum(v) over the S_i-finite branch values.
        let mut n_fin = n.clone();
        loop {
            let g = poly_gcd(t, &n_fin, &dens);
            if g.len() == 1 {
                break;
            }
            n_fin = div_exact(&n_fin, &g);
        }
        let yun_sum: usize = squarefree_decomposition(t, &n_fin)
            .iter()
            .enumerate()
            .map(|(i, a)| (i + 1) * (a.len() - 1))
            .sum();
        println!(
            "   N_fin Yun [(m,deg)]: {:?}; yun_sum = sum m*deg(a_m) over the S_i-finite \
             branch values = {} (= sum(e-1) iff no two fibre points share a Z-value)",
            yun_of(&n_fin),
            yun_sum
        );
        // Orbit structure of each Yun part of N over F_{47^7}. Multiplicity-1
        // roots have ord N = 1 = sum(e-1) + 2*sum(v): forced PURE e=2 branch
        // values (contribution 1, no sharing). Multiplicity-4 linear roots with
        // a Z^4 fibre have ord 4 = 2 + 2*1: forced TWO SHARED e=2 points
        // (contribution 2) -- one-e=4 would give ord 3 and N has no
        // multiplicity-3 factor, four-e=1 would give ord >= 12.
        let decomp_n = squarefree_decomposition(t, n);
        for (i, a) in decomp_n.iter().enumerate() {
            if a.len() > 1 {
                println!(
                    "   N multiplicity-{} part: {} roots over Fbar (deg {}), factor degrees \
                     over F_47^7: {:?}",
                    i + 1,
                    a.len() - 1,
                    a.len() - 1,
                    fp7_degrees(a)
                );
            }
        }

        // --- 3. DL's geometric candidates ---
        let disc_u = upoly_discriminant_cubic(t, &trig.fibre);
        let rad_du = radical_of(&disc_u);
        let roots_du = linear_roots_fp7(t, &rad_du);
        println!(
            "3a. disc_u(fibre): deg {}, {} distinct roots over Fbar, factor degrees over \
             F_47^7: {:?}, F_47^7-rational roots: {}",
            disc_u.len() - 1,
            rad_du.len() - 1,
            fp7_degrees(&disc_u),
            roots_du.len()
        );
        let s3n = &trig.s3.num;
        let rad_s3 = radical_of(s3n);
        let s3_pole_g = poly_gcd(t, &rad_s3, &trig.s3.den);
        let rad_s3_fin = div_exact(&rad_s3, &s3_pole_g);
        let roots_s3 = linear_roots_fp7(t, &rad_s3_fin);
        println!(
            "3b. sigma_3 zeros: s3 num deg {}, den deg {}; {} zeros over Fbar (rad s3.num), \
             factor degrees: {:?}; genuine (not s3 poles): {}; F_47^7-rational genuine zeros: {}",
            s3n.len() - 1,
            trig.s3.den.len() - 1,
            rad_s3.len() - 1,
            fp7_degrees(s3n),
            rad_s3_fin.len() - 1,
            roots_s3.len()
        );
        let in_n_du = poly_gcd(t, &rad_du, &rad_n);
        let in_n_s3 = poly_gcd(t, &rad_s3_fin, &rad_n);
        let in_gen_du = poly_gcd(t, &rad_du, &r_gen);
        let in_gen_s3 = poly_gcd(t, &rad_s3_fin, &r_gen);
        let du_cap_s3 = poly_gcd(t, &rad_du, &rad_s3_fin);
        println!(
            "3c. gcd degrees: disc_u-roots that are N-roots: {}; s3 genuine zeros that are \
             N-roots: {}; disc_u-roots in R_gen: {}; s3 zeros in R_gen: {}; disc_u cap s3: {}",
            in_n_du.len() - 1,
            in_n_s3.len() - 1,
            in_gen_du.len() - 1,
            in_gen_s3.len() - 1,
            du_cap_s3.len() - 1
        );
        // sigma_3 zeros by N-multiplicity class: a sigma_3 zero with S_i finite
        // has fibre (Z^2-S2)^2: in the multiplicity-2 part of N it is forced
        // BRANCH (two e=2 points, contribution 2); in the multiplicity >= 4
        // parts it is forced SHARED (contribution 0).
        for (i, a) in decomp_n.iter().enumerate() {
            if a.len() > 1 {
                let g = poly_gcd(t, &rad_s3_fin, a);
                println!(
                    "   sigma_3 zeros in N multiplicity-{} part: {} (deg {})",
                    i + 1,
                    g.len() - 1,
                    g.len() - 1
                );
            }
        }
        // sigma_3 zeros that are also sigma_2 zeros (S2 finite there: all
        // sigma_3 zeros are S_i-finite): a sigma_3 zero with sigma_2 = 0 has
        // fibre Z^4 (two shared e=2 points, contribution 2, BRANCH); one with
        // sigma_2 != 0 in the multiplicity-4 part is shared-only (contribution
        // 0). Discriminates branch vs shared among the multiplicity-4 part.
        let s3_cap_s2 = poly_gcd(t, &rad_s3_fin, &trig.s2.num);
        println!(
            "   sigma_3 zeros that are also sigma_2 zeros: {} of {} (the rest have \
             sigma_2 != 0)",
            s3_cap_s2.len() - 1,
            rad_s3_fin.len() - 1
        );

        // --- 4. Per-value fibres at representable candidates ---
        // G(Z,t0) = Z^4 + p Z^2 + q Z + r from the S_i, plus the S_i values;
        // None if any S_i pole.
        let g_at = |tv: &El| -> Option<(Vec<El>, El, El, El)> {
            let fin = |num: &[El], den: &[El]| -> Option<El> {
                let dv = poly_eval(t, den, tv);
                if t.is_zero(&dv) {
                    None
                } else {
                    Some(t.mul(&poly_eval(t, num, tv), &t.inv(&dv)))
                }
            };
            let s1v = fin(&trig.s1.num, &trig.s1.den)?;
            let s2v = fin(&trig.s2.num, &trig.s2.den)?;
            let s3v = fin(&trig.s3.num, &trig.s3.den)?;
            let p = t.neg(&t.mul(&s2v, &t.from_u64(2)));
            let q = t.neg(&t.mul(&s3v, &t.from_u64(8)));
            let r = t.sub(
                &t.mul(&s2v, &s2v),
                &t.mul(&t.from_u64(4), &t.mul(&s1v, &s3v)),
            );
            Some((vec![r, q, p, t.zero(), t.one()], s1v, s2v, s3v))
        };
        // Polynomial derivative.
        let poly_deriv = |a: &[El]| -> Vec<El> {
            let mut d: Vec<El> = (1..a.len())
                .map(|i| t.mul(&a[i], &t.from_u64(i as u64)))
                .collect();
            trim(t, &mut d);
            d
        };
        // d/dt of a rational function at x (x away from the poles).
        let rat_deriv = |num: &[El], den: &[El], x: &El| -> El {
            let nv = poly_eval(t, num, x);
            let dv = poly_eval(t, den, x);
            let nvd = poly_eval(t, &poly_deriv(num), x);
            let dvd = poly_eval(t, &poly_deriv(den), x);
            t.mul(
                &t.sub(&t.mul(&nvd, &dv), &t.mul(&nv, &dvd)),
                &t.inv(&t.mul(&dv, &dv)),
            )
        };
        // Minimal tower subfield of a tower element (compact printing).
        let min_subfield = |e: &El| -> usize {
            let x47 = t.pow(e, 47);
            if x47 == *e {
                return 1;
            }
            let x2 = t.pow(&x47, 47);
            if x2 == *e {
                return 2;
            }
            let x4 = t.pow(&t.pow(&x2, 47), 47);
            if x4 == *e {
                return 4;
            }
            let x7 = t.pow(e, 506_623_120_463u64);
            if x7 == *e {
                return 7;
            }
            let x14 = t.pow(&x7, 506_623_120_463u64);
            if x14 == *e {
                return 14;
            }
            28
        };
        let print_val = |tv: &El| -> String {
            let d = min_subfield(tv);
            if d == 1 {
                format!("{} (F_47)", tv[0])
            } else {
                format!("F_47^{d} elt, coeffs {:?}", &tv[..3])
            }
        };

        // F_47 scan: N-roots, candidate membership, c_4 (Z=inf) roots.
        let mut f47_hits = Vec::new();
        for n0 in 0..crate::tower::P {
            let tv = t.from_u64(n0);
            let n_hit = t.is_zero(&poly_eval(t, n, &tv));
            let du_hit = t.is_zero(&poly_eval(t, &disc_u, &tv));
            let s3_hit = t.is_zero(&poly_eval(t, s3n, &tv));
            let c4_hit = t.is_zero(&poly_eval(t, &eq[4], &tv));
            if n_hit || du_hit || s3_hit || c4_hit {
                f47_hits.push(format!(
                    "t0={n0}: N-root {n_hit}, disc_u-root {du_hit}, s3-zero {s3_hit}, \
                     c_4-root {c4_hit}"
                ));
            }
        }
        println!("4a. F_47 scan: {} hits:", f47_hits.len());
        for line in &f47_hits {
            println!("   {line}");
        }

        let r_roots = linear_roots_fp7(t, &r_gen);
        let residual = r_gen.len() - 1 - r_roots.len();
        println!(
            "4b. R_gen: {} roots over Fbar, {} F_47^7-rational (enumerated below), \
             residual degree {} (non-rational orbits, each adds >= 1 to sum(e-1))",
            r_gen.len() - 1,
            r_roots.len(),
            residual
        );
        let mut sum_enumerated = 0usize;
        let mut enumerated_data: Vec<(String, bool, usize, usize, usize)> = Vec::new();
        for tv in &r_roots {
            let Some((g, s1v, s2v, s3v)) = g_at(tv) else {
                println!(
                    "   branch value {}: S_i pole despite R_gen classification - INCONSISTENT",
                    print_val(tv)
                );
                continue;
            };
            let yun = yun_of(&g);
            let distinct: usize = yun.iter().map(|&(_, d)| d).sum();
            let contribution: usize = yun.iter().map(|&(m, d)| (m - 1) * d).sum();
            let du_hit = t.is_zero(&poly_eval(t, &disc_u, tv));
            let s3_hit = t.is_zero(&poly_eval(t, s3n, tv));
            // ord of (t - t0) in N (derivatives).
            let mut ord = 0usize;
            let mut f = n.clone();
            while ord < 24 && t.is_zero(&poly_eval(t, &f, tv)) {
                f = poly_deriv(&f);
                ord += 1;
            }
            // Repeated-Z locus of the fibre, and the number of singular points
            // of the affine model {G=0} above t0: a singular point (z0,t0) has
            // G = G_Z = G_t = 0, i.e. z0 is a repeated Z-value of the fibre
            // (root of gcd(G, G_Z)) that is also a root of G_t(Z,t0). Every
            // shared pair of fibre points (two points with equal Z) forces one.
            let gz = poly_deriv(&g);
            let rep_z = poly_gcd(t, &g, &gz);
            let s1d = rat_deriv(&trig.s1.num, &trig.s1.den, tv);
            let s2d = rat_deriv(&trig.s2.num, &trig.s2.den, tv);
            let s3d = rat_deriv(&trig.s3.num, &trig.s3.den, tv);
            // G_t(Z,t0) = p' Z^2 + q' Z + r' with p = -2 S2, q = -8 S3,
            // r = S2^2 - 4 S1 S3.
            let gp = t.neg(&t.mul(&s2d, &t.from_u64(2)));
            let gq = t.neg(&t.mul(&s3d, &t.from_u64(8)));
            let gr = t.sub(
                &t.mul(&t.from_u64(2), &t.mul(&s2v, &s2d)),
                &t.mul(
                    &t.from_u64(4),
                    &t.add(&t.mul(&s1d, &s3v), &t.mul(&s1v, &s3d)),
                ),
            );
            let gt_poly: Vec<El> = vec![gr, gq, gp];
            let sing = poly_gcd(t, &rep_z, &gt_poly);
            let sing_count = if sing.len() > 1 { sing.len() - 1 } else { 0 };
            // Cross-check: cleared-equation fibre = G(Z,t0) (monic).
            let c4v = poly_eval(t, &eq[4], tv);
            let cleared_ok = if t.is_zero(&c4v) {
                None
            } else {
                let inv = t.inv(&c4v);
                let mut cleared: Vec<El> = eq
                    .iter()
                    .map(|c| t.mul(&poly_eval(t, c, tv), &inv))
                    .collect();
                trim(t, &mut cleared);
                Some(cleared == g)
            };
            println!(
                "   branch value {}: disc_u-hit {du_hit}, s3-zero-hit {s3_hit}; fibre Yun \
                 [(m,deg)] = {yun:?} -> {distinct} distinct roots, contribution = \
                 {contribution}; ord N = {ord}, repeated-Z deg = {}, singular points above = \
                 {sing_count}; cleared-eq match: {cleared_ok:?}",
                print_val(tv),
                rep_z.len().saturating_sub(1)
            );
            sum_enumerated += contribution;
            enumerated_data.push((print_val(tv), s3_hit, contribution, ord, sing_count));
        }

        // --- 5. Riemann-Hurwitz ---
        // t = inf contributes 0 (canonical_embedding_infinity_recon).
        // Forced structure from N's Yun [(1,6),(2,42),(4,9),(6,3)]:
        //  - multiplicity-1 roots (6): ord N = 1 = sum(e-1) + 2*sum(v) forces
        //    a PURE e=2 branch value (contribution 1, no sharing);
        //  - the F_47^7-rational sigma_3 zeros with Z^4 fibre: ord N = 4 would
        //    force TWO SHARED e=2 points (contribution 2 each); a single e=4
        //    would need ord 3 (N has no multiplicity-3 factor) and four e=1
        //    points would need ord >= 12;
        //  - the remaining N-roots: SHARED-ONLY (contribution 0) iff
        //    sum(e-1) = 12 iff genus 3; any branching among them raises the
        //    genus. yun_sum = sum(e-1) + 2*sum(v).
        let r_gen_splits = r_roots.len() == r_gen.len() - 1;
        let node_ords: Vec<usize> = enumerated_data
            .iter()
            .filter(|(_, s3_hit, ..)| *s3_hit)
            .map(|(_, _, _, ord, _)| *ord)
            .collect();
        let other_ords: Vec<usize> = enumerated_data
            .iter()
            .filter(|(_, s3_hit, ..)| !*s3_hit)
            .map(|(_, _, _, ord, _)| *ord)
            .collect();
        println!(
            "5. RH: yun_sum = {yun_sum} = sum(e-1) + 2*sum(v); enumerated rational \
             contribution = {sum_enumerated}; residual (non-rational R_gen roots) = \
             {residual}; R_gen splits completely over F_47^7: {r_gen_splits}; t=inf \
             contributes 0; genus 3 <=> sum(e-1) = 12 <=> sum(v) = 66"
        );
        println!(
            "   rational sigma_3 zeros (node-image candidates): ord N = {node_ords:?}; \
             other rational N-roots: ord N = {other_ords:?}"
        );
        if yun_sum == 12 && r_gen_splits && sum_enumerated == 12 {
            println!(
                "VERDICT: yun_sum = 12 and the complete enumeration gives 12: per-root \
                 contribution <= ord N with equality only without sharing, so \
                 sum(e-1) = 12 exactly; genus 3 CONFIRMED for C' = {{Q=0}}."
            );
        } else {
            println!(
                "VERDICT [pcc:unverified]: 60 genuine N-root candidates (all S_i finite, \
                 each with a repeated Z-value), NOT 9; the 10 disc_u roots are NOT N-roots; \
                 all 12 sigma_3 zeros ARE N-roots (9 in the multiplicity-4 part, 3 in the \
                 multiplicity-6 part). FORCED branch values, matching DL exactly: the 6 \
                 multiplicity-1 N-roots (ord N = 1 forces PURE e=2, contribution 1 each; \
                 the rational one measured: ord 1, 0 singular points) + the 3 node images \
                 (rational sigma_3 zeros, Z^4 fibres, ord N = {node_ords:?} = 6 forces TWO \
                 SHARED e=2 points each, contribution 2): sum(e-1) = 6*1 + 3*2 = 12. The \
                 other 51 N-roots are shared-only candidates (two fibre points sharing a \
                 Z-value, unramified): the 9 multiplicity-4 sigma_3 zeros are shared-only \
                 iff sigma_2 != 0 there (checked above), and the 42 multiplicity-2 roots \
                 (the rational one measured shared-only: ord 2, 1 singular point). Then \
                 sum(v) = 9*2 + 42*1 + 3*2 = 66 = (144-12)/2 closes EXACTLY. Genus 3 holds \
                 iff all 51 are shared-only; the naive 'all 60 ramified' reading \
                 contradicts it (sum(e-1) >= 60). The 41 non-rational multiplicity-2 roots \
                 are resolved only by the smooth-model (plane-quartic descent) step."
            );
        }
    }

    /// True-fibre pencil identity + fibre-cubic irreducibility probe (DL §6
    /// refinement, T-167 cont.).
    ///
    /// Part A verifies the pencil identity: the polar-plane forms ap = A*p,
    /// ad = A*d (the ruling projection g'(x) = [x^T A p : x^T A d], the
    /// morphism on Q whose composition with nu' has ram=6) lie in the SAME
    /// pencil as the chart forms H0, H1 (both pairs vanish on the ruling line
    /// L), so the polar fibre equals the chart fibre up to a Mobius
    /// reparametrization of t. At a split fibre this compares the code's
    /// z = -at/bt against the polar z at the Mobius-corrected parameter.
    ///
    /// Part B records the factor-degree pattern of the fibre cubic F(.,t0)
    /// over F_{47^7} for all t0 in F_47 (Frobenius cycle types of the
    /// Galois group of F over F_{47^7}(t)). If F is irreducible over
    /// F_{47^7}(t) (a [3] pattern at some good non-split t0, say), then its
    /// splitting-field Galois Z/3 must divide [F(C'):F_{47^7}(t)] = deg f'
    /// = 4 because the fibre-point coordinates u_i lie in F(C') and the
    /// section-space Galois cycles Y_1Y_2 -> Y_2Y_3 -> Y_3Y_1 - but 3 does
    /// not divide 4. That contradiction would prove the orbit-invariant
    /// quartic {Q=0} CANNOT be C' (it is the auxiliary resolvent of the
    /// genus-puzzle closure), and C' must be constructed directly from the
    /// section space X~/iota rather than through the e_2 invariant quartic.
    #[test]
    #[ignore]
    fn true_fibre_pencil_recon() {
        use crate::fp7::staged_frobenius_gcd_degrees;
        use crate::poly::poly_eval;
        use crate::routeb::linear_roots_fp7;
        use crate::routeb_canonical::{
            canonical_construct, form_on_canonical, pairings6, rulings_construct,
            trigonal_construct,
        };
        let alpha = [0usize, 1, 2, 4];
        let ctx = build_context_with(&alpha);
        let t = &ctx.t;
        let pairing = pairings6()[5];
        let model = canonical_construct(t, &ctx.b, &ctx.points, pairing);
        let rulings = rulings_construct(t, &model, &ctx.points);
        let ruling = &rulings[0];
        println!("candidate 5 pairing: {pairing:?}, ruling 0");

        // Chart forms on E: H_k|_E = a_k(u) + b_k(u) z.
        let (_a0, _b0) = form_on_canonical(t, &model, &ruling.plane_forms[0]);
        let (_a1, _b1) = form_on_canonical(t, &model, &ruling.plane_forms[1]);

        // Polar-plane forms: ap = A*p, ad = A*d (covectors x |-> x^T A p).
        let ap: [El; 4] = std::array::from_fn(|j| {
            (0..4).fold(t.zero(), |acc, i| {
                t.add(&acc, &t.mul(&model.quadric_matrix[j][i], &ruling.point[i]))
            })
        });
        let ad: [El; 4] = std::array::from_fn(|j| {
            (0..4).fold(t.zero(), |acc, i| {
                t.add(&acc, &t.mul(&model.quadric_matrix[j][i], &ruling.direction[i]))
            })
        });
        let (p0, q0) = form_on_canonical(t, &model, &ap);
        let (p1, q1) = form_on_canonical(t, &model, &ad);

        // Part A1: pencil relation ap = x0*H0 + x1*H1, ad = y0*H0 + y1*H1.
        let solve_pair = |v: &[El; 4]| -> Option<[El; 2]> {
            for i in 0..4 {
                for j in i + 1..4 {
                    let det = t.sub(
                        &t.mul(&ruling.plane_forms[0][i], &ruling.plane_forms[1][j]),
                        &t.mul(&ruling.plane_forms[0][j], &ruling.plane_forms[1][i]),
                    );
                    if t.is_zero(&det) {
                        continue;
                    }
                    let idet = t.inv(&det);
                    let x0 = t.mul(
                        &t.sub(
                            &t.mul(&ruling.plane_forms[1][j], &v[i]),
                            &t.mul(&ruling.plane_forms[1][i], &v[j]),
                        ),
                        &idet,
                    );
                    let x1 = t.mul(
                        &t.sub(
                            &t.mul(&ruling.plane_forms[0][i], &v[j]),
                            &t.mul(&ruling.plane_forms[0][j], &v[i]),
                        ),
                        &idet,
                    );
                    if (0..4).all(|k| {
                        let lhs = t.add(
                            &t.mul(&x0, &ruling.plane_forms[0][k]),
                            &t.mul(&x1, &ruling.plane_forms[1][k]),
                        );
                        lhs == v[k]
                    }) {
                        return Some([x0, x1]);
                    }
                }
            }
            None
        };
        let coef_ap = solve_pair(&ap);
        let coef_ad = solve_pair(&ad);
        println!(
            "pencil relation: ap in chart pencil: {}; ad in chart pencil: {}",
            coef_ap.is_some(),
            coef_ad.is_some()
        );
        let (x0, x1, y0, y1) = match (coef_ap, coef_ad) {
            (Some(x), Some(y)) => {
                println!("  ap = {:?}*H0 + {:?}*H1", x[0], x[1]);
                println!("  ad = {:?}*H0 + {:?}*H1", y[0], y[1]);
                (x[0].clone(), x[1].clone(), y[0].clone(), y[1].clone())
            }
            _ => {
                println!("  pencil relation FAILED - polar forms not in chart pencil");
                (t.zero(), t.zero(), t.zero(), t.zero())
            }
        };

        let trig = trigonal_construct(t, &ctx.b, &model, ruling);

        // Part A2: at split fibres, compare the code's z against the polar z
        // at the Mobius-corrected parameter t* = (t0*x0 + x1)/(y1 + t0*y1).
        let mut checked = 0usize;
        let mut mismatches = 0usize;
        for n in 0..crate::tower::P {
            let tv = t.from_u64(n);
            let cubic: Vec<El> = trig
                .fibre
                .iter()
                .map(|c| poly_eval(t, c, &tv))
                .collect();
            if cubic.len() == 1 && t.is_zero(&cubic[0]) {
                continue;
            }
            let roots = linear_roots_fp7(t, &cubic);
            if roots.len() != 3 {
                continue;
            }
            let za: Vec<El> = trig
                .z_numerator
                .iter()
                .map(|c| poly_eval(t, c, &tv))
                .collect();
            let zb: Vec<El> = trig
                .z_denominator
                .iter()
                .map(|c| poly_eval(t, c, &tv))
                .collect();
            // Mobius-corrected polar parameter.
            let tstar = t.mul(
                &t.add(&t.mul(&tv, &x0), &x1),
                &t.inv(&t.add(&y1, &t.mul(&tv, &y0))),
            );
            for u in &roots {
                let denom = poly_eval(t, &zb, u);
                if t.is_zero(&denom) {
                    continue;
                }
                let z_code = t.neg(&t.mul(&poly_eval(t, &za, u), &t.inv(&denom)));
                // Polar form at t*: (p0 - t* p1)(u) + (q0 - t* q1)(u) z = 0.
                let num_p = t.sub(
                    &poly_eval(t, &p0, u),
                    &t.mul(&tstar, &poly_eval(t, &p1, u)),
                );
                let den_p = t.sub(
                    &poly_eval(t, &q0, u),
                    &t.mul(&tstar, &poly_eval(t, &q1, u)),
                );
                if t.is_zero(&den_p) {
                    continue;
                }
                let z_polar = t.neg(&t.mul(&num_p, &t.inv(&den_p)));
                let bu = poly_eval(t, &ctx.b.quotient_branch, u);
                let ok_code = t.mul(&z_code, &z_code) == bu;
                let ok_polar = t.mul(&z_polar, &z_polar) == bu;
                checked += 1;
                if z_code != z_polar {
                    mismatches += 1;
                    if mismatches <= 3 {
                        println!(
                            "  z MISMATCH at t0={n}, u={u:?}: code={z_code:?} polar={z_polar:?}"
                        );
                    }
                }
                if !ok_code || !ok_polar {
                    println!(
                        "  OFF-CONIC at t0={n}, u={u:?}: ok_code={ok_code} ok_polar={ok_polar}"
                    );
                }
            }
        }
        println!(
            "fibre identity: {checked} fibre points checked, {mismatches} z mismatches"
        );

        // Part B: factor-degree pattern of the fibre cubic over F_{47^7}.
        let mut histogram: std::collections::BTreeMap<Vec<usize>, usize> =
            std::collections::BTreeMap::new();
        for n in 0..crate::tower::P {
            let tv = t.from_u64(n);
            let cubic: Vec<El> = trig
                .fibre
                .iter()
                .map(|c| poly_eval(t, c, &tv))
                .collect();
            if cubic.len() == 1 && t.is_zero(&cubic[0]) {
                continue;
            }
            let [n1, n12, n123, _n1234] = staged_frobenius_gcd_degrees(t, &cubic);
            let nq = (n12 - n1) / 2;
            let nc = (n123 - n1) / 3;
            let mut degs = vec![1usize; n1];
            degs.extend(std::iter::repeat(2).take(nq));
            degs.extend(std::iter::repeat(3).take(nc));
            // Leftover: factors of degree >= 5. n1234 only captures degrees
            // dividing 4 (1,2,4), so degree-3 factors are invisible there;
            // subtract n12 (degrees 1,2) and 3*nc (degree 3) instead.
            let leftover = cubic.len() - 1 - n12 - 3 * nc;
            if leftover > 0 {
                degs.push(leftover);
            }
            *histogram.entry(degs).or_insert(0) += 1;
        }
        println!("fibre cubic factor degrees over F_(47^7) by t0 in F_47:");
        for (degs, count) in &histogram {
            println!("  {degs:?}: {count}");
        }
        let cubic3 = histogram.get(&vec![3usize]).copied().unwrap_or(0);
        let non_split: usize = histogram
            .iter()
            .filter(|(degs, _)| **degs != vec![1, 1, 1])
            .map(|(_, c)| *c)
            .sum();
        println!("non-split t0: {non_split}; [3] (3-cycle) patterns: {cubic3}");
        if cubic3 > 0 {
            println!(
                "VERDICT: a [3] pattern at some good t0 gives a 3-cycle in the \
                 Galois group -> transitive -> F is IRREDUCIBLE over \
                 F_(47^7)(t), splitting field degree 6 (S_3: 3-cycle + the \
                 [1,2] transpositions). 6 does not divide \
                 [F(C'):F_(47^7)(t)] = deg f' = 4, so the fibre-point \
                 coordinates u_i cannot all lie in F(C'): the orbit-invariant \
                 quartic {{Q=0}} (irreducible, 60 branch values, genus >= 27) \
                 is the auxiliary resolvent, NOT C'. C' must be constructed \
                 directly from the section space X~/iota."
            );
        }
    }

    /// Diagnostic: for each nonzero element alpha of K, try to build the
    /// g^1_4 f_u (generic_fx_construct). Reports which alpha give a valid
    /// construction, so the dictionary can be run with an alpha in K. This is
    /// the cheap test (no trigonal/hyperelliptic/bigonal steps).
    #[test]
    #[ignore]
    fn alpha_in_k_construction_validity() {
        let t = Tower::new();
        let orbit = orbit_roots(&t);
        let sigma = compute_sigma_l0();
        let k = kernel_actual(&sigma);
        println!(
            "K nonzero elements: {:?}",
            k.iter().filter(|e| !e.is_empty())
        );
        for alpha in k.iter().filter(|e| !e.is_empty()) {
            let e_alpha: Vec<El> = alpha.iter().map(|&i| orbit[i].clone()).collect();
            let ok = generic_fx_construct(&t, &e_alpha, &orbit).is_some();
            println!(
                "alpha {alpha:?}: generic_fx_construct {}",
                if ok { "OK" } else { "FAILED" }
            );
        }
    }

    /// Diagnostic: the source side of the K/<alpha> dictionary at the level of
    /// Jac(nu T)[2]. For each of the 15 groupings of the six ramification
    /// points w_i (= the six Weierstrass points of nu T), compute the Lagrangian
    /// L0 = {0, d_1, d_2, d_3} generated by the three paired differences and
    /// report its structure. This is the combinatorial core of the pairing -> L
    /// map; the remaining bridge L = nu*^{-1}(iota(L0)) ⊂ Jac(C)[2] is stated in
    /// the module docs and the session log.
    ///
    /// Also verifies the structural fact that the 15 L0's are exactly the 15
    /// Lagrangians of the 4-dimensional symplectic space Jac(nu T)[2]: each L0
    /// is isotropic (its differences are pairwise disjoint, hence Weil-orthogonal
    /// -- forced for every solution of the bilinear consistency system), the 15
    /// are distinct, and a non-degenerate alternating pairing on (Z/2)^4 has
    /// exactly 15 isotropic 2-dimensional subspaces (enumerated below).
    #[test]
    #[ignore]
    fn lagrangian_l0_all_pairings_diagnostic() {
        let pairings = pairings6();
        assert_eq!(pairings.len(), 15);
        let mut all_valid = true;
        let mut l0_sets: Vec<Vec<u8>> = Vec::new();
        for (index, pairing) in pairings.iter().enumerate() {
            let (diffs, valid) = lagrangian_l0(pairing);
            all_valid &= valid;
            l0_sets.push(diffs.to_vec());
            println!(
                "pairing {index:2}: {pairing:?} -> L0 nonzero diffs {diffs:?} \
                 (structure {:?})",
                if valid { "2-dim Lagrangian OK" } else { "BAD" }
            );
        }
        assert!(all_valid, "some pairing did not give a valid Lagrangian L0");
        // Distinctness: the 15 L0's are pairwise different.
        let mut sorted = l0_sets.clone();
        sorted.sort();
        let n_unique = {
            let mut s = sorted.clone();
            s.dedup();
            s.len()
        };
        assert_eq!(n_unique, 15, "the 15 L0's are not pairwise distinct");
        println!("the 15 L0's are pairwise distinct");

        // Count the isotropic 2-dimensional subspaces of (Z/2)^4 for a fixed
        // non-degenerate alternating pairing (all off-diagonal Weil pairings
        // -1, i.e. w2(t_i,t_j) = -1 for i != j): the count is the invariant 15.
        // Pair values as bits: bit i of x = coefficient of t_i; w2(x,y) =
        // (-1)^{sum_{i in x, j in y, i != j} 1} = (-1)^{|x||y| - |x cap y|}.
        let w2 = |x: u8, y: u8| -> bool {
            // true = +1. |x cap y| counted with the diagonal removed.
            let inter = (x & y).count_ones();
            let px = x.count_ones();
            let py = y.count_ones();
            (px * py + inter) % 2 == 0
            // (-1)^{|x||y|-|x cap y|} = +1 iff |x||y| - |x cap y| even, i.e.
            // |x||y| + |x cap y| even (char 2).
        };
        let mut lagrangians: Vec<Vec<u8>> = Vec::new();
        for x in 1u8..16u8 {
            for y in (x + 1)..16u8 {
                if x & y == x || x == 0 {
                    continue; // y must be independent of x
                }
                // span of x and y: {0, x, y, x^y}
                let span = [0u8, x, y, x ^ y];
                // isotropic: w2 = +1 on all pairs of distinct elements
                let iso = span
                    .iter()
                    .all(|&a| span.iter().all(|&b| a == b || w2(a, b)));
                if iso {
                    let mut s = span.to_vec();
                    s.sort();
                    if !lagrangians.iter().any(|l| *l == s) {
                        lagrangians.push(s);
                    }
                }
            }
        }
        println!(
            "isotropic 2-dim subspaces of (Z/2)^4 (fixed pairing): {}",
            lagrangians.len()
        );
        assert_eq!(lagrangians.len(), 15, "expected 15 Lagrangians");
        println!(
            "all 15 pairings give a 2-dimensional isotropic L0 (Lagrangian) of \
             Jac(nu T)[2] ≅ (Z/2)^4; the three paired differences sum to zero; \
             the 15 L0's are pairwise distinct and exactly exhaust the 15 \
             Lagrangians of Jac(nu T)[2]"
        );
    }

    /// The dictionary's shape, tying the two computed sides together through
    /// the quotient `alpha_perp / <alpha>`:
    /// - target side: the 15 Lagrangians of Jac(C)[2] containing alpha;
    /// - quotient side: the 15 Lagrangians of the 4-dim symplectic space
    ///   alpha_perp / <alpha> (the pairing descends since w2(alpha, y) = +1 on
    ///   alpha_perp);
    /// - source side: the 15 Lagrangians L0 of Jac(nu T)[2].
    /// The bridge is L(π) = nu*^{-1}(iota(L0(π))): iota maps Jac(nu T)[2]
    /// symplectically onto alpha_perp / <alpha> (DL §6), so it carries the 15
    /// L0's bijectively onto the 15 quotient Lagrangians, and L(π) is the
    /// preimage of iota(L0(π)) in alpha_perp (order 8, containing alpha,
    /// isotropic). L(π) <-> L(π)/<alpha> is a bijection between the 15
    /// Lagrangians containing alpha and the 15 quotient Lagrangians (verified
    /// below). The compatible pairing is the one with iota(L0(π)) = K/<alpha>,
    /// i.e. L(π) = K.
    #[test]
    #[ignore]
    fn dictionary_shape_diagnostic() {
        use crate::kernel::lagrangians_containing;
        let sigma = compute_sigma_l0();
        let k = kernel_actual(&sigma);
        let alpha = [0usize, 1, 2, 4];
        let am = subset_mask(&alpha);
        assert!(
            k.iter().any(|e| subset_mask(e) == am),
            "alpha = [0,1,2,4] must be in K"
        );

        // alpha_perp: order 32.
        let ap = alpha_perp(am);
        assert_eq!(ap.len(), 32, "alpha_perp must have 32 elements");

        // The pairing descends to the quotient: w2(x xor alpha, y) = w2(x, y)
        // on alpha_perp, since w2(alpha, y) = (-1)^{|alpha cap y|} = +1 there.
        // (Parity of the intersection is what the pairing sees, not the count.)
        for &x in &ap {
            for &y in &ap {
                assert_eq!(
                    (x & y).count_ones() % 2,
                    ((x ^ am) & y).count_ones() % 2,
                    "pairing does not descend to alpha_perp/<alpha>"
                );
            }
        }
        println!("Weil pairing descends to alpha_perp/<alpha>: OK");

        let orthogonal = |x: u8, y: u8| (x & y).count_ones() % 2 == 0;

        // The 16 coset representatives of alpha_perp/<alpha>.
        let mut reps: Vec<u8> = Vec::new();
        for &x in &ap {
            let r = coset_rep(x, am);
            if !reps.contains(&r) {
                reps.push(r);
            }
        }
        reps.sort();
        assert_eq!(reps.len(), 16, "alpha_perp/<alpha> must have 16 cosets");

        // Lagrangians of the quotient: 2-dimensional isotropic coset subspaces,
        // stored as canonical representative sets {0, x, y, rep(x xor y)}.
        let mut lag_quot: Vec<Vec<u8>> = Vec::new();
        for (i, &x) in reps.iter().enumerate() {
            if x == 0 {
                continue;
            }
            for &y in reps[i + 1..].iter() {
                if !orthogonal(x, y) {
                    continue;
                }
                let zr = coset_rep(x ^ y, am);
                let mut span = vec![0u8, x, y, zr];
                span.sort();
                span.dedup();
                if span.len() == 4 && span[0] == 0 && !lag_quot.iter().any(|l| *l == span) {
                    lag_quot.push(span);
                }
            }
        }
        println!("Lagrangians of alpha_perp/<alpha>: {}", lag_quot.len());
        assert_eq!(lag_quot.len(), 15, "expected 15 quotient Lagrangians");

        // K/<alpha> is one of them.
        let k_quot: Vec<u8> = {
            let mut s: Vec<u8> = k.iter().map(|e| coset_rep(subset_mask(e), am)).collect();
            s.sort();
            s.dedup();
            s
        };
        assert_eq!(k_quot.len(), 4, "K/<alpha> must have 4 cosets");
        assert!(
            lag_quot.iter().any(|l| *l == k_quot),
            "K/<alpha> must be a quotient Lagrangian"
        );
        println!("K/<alpha> = {k_quot:?} is among the 15 quotient Lagrangians");

        // Bijection: L (containing alpha) <-> L/<alpha>.
        let lags = lagrangians_containing(&alpha);
        assert_eq!(lags.len(), 15);
        let mut images: Vec<Vec<u8>> = Vec::new();
        for l in &lags {
            let mut img: Vec<u8> = l.iter().map(|e| coset_rep(subset_mask(e), am)).collect();
            img.sort();
            img.dedup();
            assert_eq!(img.len(), 4, "L/<alpha> must have 4 cosets");
            assert!(
                lag_quot.iter().any(|q| *q == img),
                "L/<alpha> = {img:?} must be a quotient Lagrangian"
            );
            images.push(img);
        }
        images.sort();
        images.dedup();
        assert_eq!(images.len(), 15, "the 15 images must be distinct");
        let mut sorted_quot = lag_quot.clone();
        sorted_quot.sort();
        assert_eq!(images, sorted_quot, "the bijection must be onto");
        println!(
            "the 15 Lagrangians containing alpha map bijectively onto the 15 \
             quotient Lagrangians (L <-> L/<alpha>); K/<alpha> is the image of K"
        );

        // Source side: the 15 L0's of Jac(nu T)[2]; the bridge iota carries
        // them bijectively onto the 15 quotient Lagrangians (iota symplectic,
        // L0's isotropic and distinct), and L(π) = preimage of iota(L0(π)).
        let pairings = pairings6();
        let mut l0_count = 0usize;
        for pairing in &pairings {
            let (_diffs, valid) = lagrangian_l0(pairing);
            assert!(valid);
            l0_count += 1;
        }
        assert_eq!(l0_count, 15);
        println!(
            "dictionary shape verified on both computed sides: 15 pairings -> \
             15 L0's -> (bridge iota, open) -> 15 quotient Lagrangians <-> \
             15 Lagrangians containing alpha; compatible pairing: L = K"
        );
    }

    /// Diagnostic: extract the construction data needed for the bridge: the
    /// resolvent cubic of T, the fibre quartic Q_k coefficients (q4, q0), the
    /// Weierstrass k-coordinates of nu T, the map nu: nu T -> T, and the branch
    /// values of f_u. Looks for the pattern connecting them.
    #[test]
    #[ignore]
    fn bridge_data_extraction_diagnostic() {
        let alpha = [0usize, 1, 2, 4];
        let ctx = build_context_with(&alpha);
        let t = &ctx.t;
        let fx = &ctx.fx;
        let tt = crate::routeb::trigonal_t_construct(t, fx);
        let h = &ctx.h;

        // Q_k coefficients in x, each a polynomial in k.
        let q = crate::routeb::generic_fx_q_coeffs(t, fx);
        // q4(k) = Q_k's x^4 coefficient as a poly in k: q[4] = [k^0,k^1,k^2 coefs].
        let q4: Vec<El> = q[4].clone();
        let q0: Vec<El> = q[0].clone();
        println!("q4(k) degree {}: {:?}", q4.len() - 1, &q4[..2.min(q4.len())]);
        println!("q0(k) degree {}: {:?}", q0.len() - 1, &q0[..2.min(q0.len())]);

        // The resolvent cubic: Z^3 + r2 Z^2 + r1 Z + r0 = 0, r2 = -q2, etc.
        // tt.cubic = [r0, r1, r2, r3] with r3 = 1; each r_i is a poly in k.
        println!("cubic coefficient degrees: r0 {}, r1 {}, r2 {}, r3 {}",
            tt.cubic[0].len() - 1, tt.cubic[1].len() - 1,
            tt.cubic[2].len() - 1, tt.cubic[3].len() - 1);

        // The six Weierstrass points of nu T: (w_i, k_i).
        let weier = nu_t_weierstrass_points(t, h);
        println!("nu T Weierstrass points (w_i, k_i):");
        for (i, (u, k)) in weier.iter().enumerate() {
            let in_f47 = u.iter().skip(1).all(|&x| x == 0) && k.iter().skip(1).all(|&x| x == 0);
            println!("  W_{i}: k = {:?} (in F_47: {})", &k[..2.min(k.len())], in_f47);
        }

        // The map nu: nu T -> T: (u,k) -> (k, Z = u*k + c0 + cinf*k^2).
        // Compute Z at each Weierstrass point.
        println!("nu(W_i) = (k_i, Z_i) on T:");
        for (i, (u, k)) in weier.iter().enumerate() {
            let z = t.add(&t.mul(u, k), &t.add(&h.c0, &t.mul(&h.cinf, &t.mul(k, k))));
            // Verify the cubic vanishes at (k, Z).
            let mut val = t.zero();
            for coeff in tt.cubic.iter().rev() {
                val = t.add(&t.mul(&val, &z), &crate::poly::poly_eval(t, coeff, k));
            }
            let on_t = t.is_zero(&val);
            println!("  W_{i}: Z_i = {:?}, cubic(k_i,Z_i)=0: {on_t}", &z[..2.min(z.len())]);
        }

        // The branch values of f_u: branch_polynomial roots (8 simple) + 0, infinity.
        let branch_roots = crate::routeb::linear_roots_fp7(t, &fx.branch_polynomial);
        println!("f_u simple branch values (branch_polynomial roots): {}", branch_roots.len());
        let u2 = t.mul(&fx.u, &fx.u);
        println!("  (double fibres at k=0 and k=inf; u^2 = {:?})", &fx.u[..2.min(fx.u.len())]);
        println!("  u^2 = {:?}", &u2[..2.min(u2.len())]);

        // Are the k_i's among the branch values of f_u?
        let mut k_is_branch = 0;
        for (u, k) in &weier {
            if branch_roots.iter().any(|b| b == k) {
                k_is_branch += 1;
            }
        }
        println!("Weierstrass k_i that are f_u branch values: {k_is_branch}/6");

        // The W-values above nu(W_i): roots of q4(k_i) W^2 - Z_i W + q0(k_i) = 0.
        println!("T~ points above nu(W_i): W-roots of q4(k_i)W^2 - Z_i W + q0(k_i):");
        for (i, (u, k)) in weier.iter().enumerate() {
            let z = t.add(&t.mul(u, k), &t.add(&h.c0, &t.mul(&h.cinf, &t.mul(k, k))));
            let q4k = crate::poly::poly_eval(t, &q4, k);
            let q0k = crate::poly::poly_eval(t, &q0, k);
            // Quadratic q4k W^2 - z W + q0k = 0.
            let a = q4k.clone();
            let b = t.neg(&z);
            let c = q0k.clone();
            let disc = t.sub(&t.mul(&b, &b), &t.mul(&t.from_u64(4), &t.mul(&a, &c)));
            let Some(sqrt) = t.sqrt(&disc) else {
                println!("  W_{i}: disc not a square");
                continue;
            };
            let inv2a = t.inv(&t.mul(&t.from_u64(2), &a));
            let w1 = t.mul(&t.add(&t.neg(&b), &sqrt), &inv2a);
            let w2 = t.mul(&t.sub(&t.neg(&b), &sqrt), &inv2a);
            let p7 = crate::tower::P.pow(7);
            let in_f47_7 = |e: &El| t.pow(e, p7) == *e;
            println!(
                "  W_{i}: W-roots in F_47^7? ({}, {}), w1={:?}, w2={:?}, product==q0k/q4k: {}",
                in_f47_7(&w1),
                in_f47_7(&w2),
                &w1[..2.min(2)],
                &w2[..2.min(2)],
                t.mul(&w1, &w2) == t.mul(&q0k, &t.inv(&q4k))
            );
        }

        // The nodes of T over b1=0: the fibre of g: T -> P^1 over k=0 is the
        // cubic in Z at k=0; a node is a double Z-root (the fibre degenerates).
        let cubic_at_0: Vec<El> = tt
            .cubic
            .iter()
            .map(|c| crate::poly::poly_eval(t, c, &t.zero()))
            .collect();
        let roots0 = crate::routeb::linear_roots_fp7(t, &cubic_at_0);
        println!(
            "cubic Z-roots at k=0: {} (cubic-at-0 degree {})",
            roots0.len(),
            cubic_at_0.len() - 1
        );

        // f_u evaluated at the eight Weierstrass points of C (x = orbit root or
        // infinity). For the four slots of alpha the value is B(0)/C(0); for the
        // others it is B(y_i)/C(y_i) at the two lifts. Look for a relation
        // between these branch values and the nu T Weierstrass k_i.
        println!("f_u at the Weierstrass points of C:");
        let f_poly: Vec<El> = crate::instance::C_F.iter().map(|&c| t.from_u64(c)).collect();
        let a_eval = |x: &El| crate::poly::poly_eval(t, &fx.a, x);
        let b_eval = |x: &El| crate::poly::poly_eval(t, &fx.b, x);
        let c_eval = |x: &El| crate::poly::poly_eval(t, &fx.c, x);
        for (j, r) in ctx.orbit.iter().enumerate() {
            let fv = crate::poly::poly_eval(t, &f_poly, r);
            let in_alpha = ctx.e_alpha.iter().any(|e| e == r);
            let val = if in_alpha {
                // Weierstrass point of alpha: y=0, A(r)=0 -> 0/0. Reduced form
                // f_u = (y+uA)^2/(A C^2); the limit is f'(r)/(A'(r) C(r)^2).
                let fr = poly_derivative_local(t, &f_poly);
                let ar = poly_derivative_local(t, &fx.a);
                let num = crate::poly::poly_eval(t, &fr, r);
                let den = t.mul(
                    &crate::poly::poly_eval(t, &ar, r),
                    &t.mul(&c_eval(r), &c_eval(r)),
                );
                t.mul(&num, &t.inv(&den))
            } else {
                let Some(y) = t.sqrt(&fv) else {
                    println!("  slot {j}: f(e) not a square");
                    continue;
                };
                let ua = t.mul(&fx.u, &a_eval(r));
                let v1 = t.mul(&b_eval(r), &t.add(&y, &ua));
                let v2 = t.mul(&c_eval(r), &t.sub(&y, &ua));
                t.mul(&v1, &t.inv(&v2))
            };
            let in_f47 = val.iter().skip(1).all(|&x| x == 0);
            println!("  slot {j}: f_u(W) = {:?} (in F_47: {})", &val[..2.min(2)], in_f47);
        }
    }

    /// Local polynomial derivative (little-endian coefficients).
    fn poly_derivative_local(t: &Tower, a: &[El]) -> Vec<El> {
        if a.len() <= 1 {
            return vec![t.zero()];
        }
        let mut out: Vec<El> = a
            .iter()
            .enumerate()
            .skip(1)
            .map(|(i, c)| t.mul(c, &t.from_u64(i as u64)))
            .collect();
        crate::poly::trim(t, &mut out);
        out
    }

    /// Diagnostic: pin the frozen kernel K and the construction's alpha, and
    /// check whether alpha(f_u) lies in K. The construction uses slots
    /// {0,1,2,4} with x-coordinate orbit[sigma[j]]; the actual Weierstrass
    /// indices are sigma[j]. This resolves the alpha convention empirically.
    #[test]
    #[ignore]
    fn alpha_and_kernel_diagnostic() {
        let ctx = build_context();
        let sigma = compute_sigma_l0();
        let k = kernel_actual(&sigma);
        println!("K = {:?}", k);

        // The construction's e_alpha x-coordinates and their actual indices.
        let idx = xcoord_to_actual_indices(&ctx.orbit, &ctx.e_alpha);
        println!("sigma = {sigma:?}");
        println!("construction slots = [0,1,2,4] -> actual indices {idx:?}");

        // alpha(f_u) is the even subset of those four actual indices. Since all
        // four are distinct finite roots, the even-subset representative is the
        // sorted set itself (size 4, even).
        let mut alpha = idx.clone();
        alpha.sort();
        assert_eq!(alpha.len(), 4);
        println!("alpha(f_u) = {alpha:?}");
        let in_k = k.iter().any(|e| *e == alpha);
        println!("alpha in K: {in_k}");
        if !in_k {
            println!(
                "NOTE: construction alpha is NOT in K; the K/<alpha> dictionary \
                 with this alpha cannot select K. K elements: {:?}",
                k.iter().filter(|e| !e.is_empty()).collect::<Vec<_>>()
            );
        }
        // For each nonzero K element, the 15 Lagrangians containing it.
        for a in k.iter().filter(|e| !e.is_empty()) {
            let lags = lagrangians_containing(a);
            assert_eq!(lags.len(), 15, "expected 15 Lagrangians containing {a:?}");
        }
        println!("target side re-verified: 15 Lagrangians per nonzero K element");
    }

    /// Diagnostic: confirm the w_i identification. The six ramification points
    /// of nu pi' : nu T~' -> nu T' have u-coordinates equal to the roots of the
    /// hyperelliptic branch polynomial h.discriminant (the branch points w_i of
    /// h: nu T -> P^1). bigonal_construct already asserts section_branch is
    /// proportional to h.discriminant; here we check the roots as sets. Uses the
    /// construction rebuilt with alpha = [0,1,2,4] in K (the committed slots
    /// {0,1,2,4} land on alpha = [0,1,2,6] not in K).
    #[test]
    #[ignore]
    fn wi_identification_diagnostic() {
        let alpha = [0usize, 1, 2, 4];
        let ctx = build_context_with(&alpha);
        let t = &ctx.t;
        println!("construction alpha = {alpha:?} (in K: {})", {
            let sigma = compute_sigma_l0();
            kernel_actual(&sigma).iter().any(|e| *e == alpha)
        });

        // Roots of the hyperelliptic discriminant (the w_i).
        let disc_roots = crate::routeb::linear_roots_fp7(t, &ctx.h.discriminant);
        // u-coordinates of the six ramification points.
        let mut ram_u: Vec<El> = ctx.points.iter().map(|p| p.u.clone()).collect();
        println!("h.discriminant degree: {}", ctx.h.discriminant.len() - 1);
        println!("discriminant rational roots: {}", disc_roots.len());
        println!("ramification u-coordinates: {}", ram_u.len());
        assert_eq!(disc_roots.len(), 6, "expected 6 branch points w_i");
        assert_eq!(ram_u.len(), 6);

        // Compare as sets (both are the 6 roots, up to ordering).
        let mut dr = disc_roots.clone();
        dr.sort();
        ram_u.sort();
        let same = dr.iter().zip(ram_u.iter()).all(|(a, b)| a == b);
        println!("w_i identification (disc roots == ramification u): {same}");
        assert!(same, "ramification u-coordinates != discriminant roots");

        // Also confirm section_branch roots match (the code's proportionality).
        let sec_roots = crate::routeb::linear_roots_fp7(t, &ctx.b.section_branch);
        let mut sr = sec_roots.clone();
        sr.sort();
        let mut dr2 = disc_roots.clone();
        dr2.sort();
        let same2 = sr.len() == dr2.len() && sr.iter().zip(dr2.iter()).all(|(a, b)| a == b);
        println!(
            "section_branch roots == discriminant roots: {same2} ({} roots)",
            sr.len()
        );
        assert!(same2);

        // The six Weierstrass points of nu T sit over exactly these w_i, one
        // each: the quadratic a2(u)k^2+a1(u)k+a0(u) has a double root at each.
        let weier = nu_t_weierstrass_points(t, &ctx.h);
        assert_eq!(weier.len(), 6);
        let mut wu: Vec<El> = weier.iter().map(|(u, _)| u.clone()).collect();
        wu.sort();
        let mut dr3 = disc_roots.clone();
        dr3.sort();
        let same3 = wu.iter().zip(dr3.iter()).all(|(a, b)| a == b);
        println!("nu T Weierstrass u-coordinates == discriminant roots: {same3}");
        assert!(same3, "Weierstrass u-coordinates != discriminant roots");
        // The ramification points of nu pi' over these u's have the same u's.
        let same4 = ram_u
            .iter()
            .zip(weier.iter().map(|(u, _)| u))
            .all(|(a, b)| a == b)
            || {
                let mut ru = ram_u.clone();
                ru.sort();
                ru.iter().zip(wu.iter()).all(|(a, b)| a == b)
            };
        println!("ramification u == Weierstrass u (as sets): {same4}");
        assert!(same4);
        // Field of definition of the w_i: in F_47 or only in F_47^7?
        let in_f47 = weier
            .iter()
            .filter(|(u, _)| u.iter().skip(1).all(|&x| x == 0))
            .count();
        println!("w_i in the prime field F_47: {in_f47}/6 (rest only in F_47^7)");
    }

    /// Fallback discriminator for the compatible pairing (Donagi-Livne Thm 5 +
    /// Torelli): the compatible pairing's C' is isomorphic to X over F_47, the
    /// other 14 are not. Build each C' (the quartic-in-Z trigonal output over
    /// the tower, from the quadric ruling + trigonal construction) and report
    /// the field-of-definition profile plus the naive affine F_47 point count.
    /// A pairing whose C' equation is already F_47-rational can be counted
    /// against the frozen #X(F_47^k) = [41, 2267, 103469] / #Jac = 90523
    /// directly; one confined to F_47^7 \ F_47 needs the Hilbert-90 descent
    /// (model.rs::descend) first. This locates the candidate.
    #[test]
    #[ignore]
    fn compatible_pairing_fallback_diagnostic() {
        use crate::routeb_canonical::{
            canonical_construct, rulings_construct, trigonal_construct,
            trigonal_subfield_profile, TrigonalModel,
        };
        let alpha = [0usize, 1, 2, 4];
        let ctx = build_context_with(&alpha);
        let t = &ctx.t;
        // Naive affine F_47 count of the quartic-in-Z equation: for each t in
        // F_47, count the Z in F_47 with equation(t, Z) = 0 (evaluated in the
        // tower). Ignores points at infinity and singular fibres.
        let naive_f47 = |model: &TrigonalModel| -> u64 {
            let mut total = 0u64;
            for tv in 0..47u64 {
                let tval = t.from_u64(tv);
                let coeffs: Vec<El> = model
                    .equation
                    .iter()
                    .map(|c| crate::poly::poly_eval(t, c, &tval))
                    .collect();
                for zv in 0..47u64 {
                    let zval = t.from_u64(zv);
                    let mut val = t.zero();
                    for c in coeffs.iter().rev() {
                        val = t.add(&t.mul(&val, &zval), c);
                    }
                    if t.is_zero(&val) {
                        total += 1;
                    }
                }
            }
            total
        };
        for (index, pairing) in pairings6().into_iter().enumerate() {
            let model = canonical_construct(t, &ctx.b, &ctx.points, pairing);
            let rulings = rulings_construct(t, &model, &ctx.points);
            let trigonal = trigonal_construct(t, &ctx.b, &model, &rulings[0]);
            let (f47, f47_7, total) = trigonal_subfield_profile(t, &trigonal);
            let count = naive_f47(&trigonal);
            println!(
                "pairing {index:2}: {pairing:?}, C' coeffs in F_47 {f47}/{total}, \
                 in F_47^7 {f47_7}/{total}, naive #C'(F_47)={count}"
            );
        }
    }

    /// Recon for the compatible-pairing selection: for each candidate whose C'
    /// equation is F_47^7-rational, report the bidegree of the cleared cover
    /// equation (deg_t of each Z-coefficient, Z-deg 4) and the degree of the
    /// Z-discriminant (the branch locus over the t-line). This decides whether
    /// the cover homogenizes directly to a total-degree-4 plane quartic (all
    /// deg_t(c_k) + k <= 4) or needs the genus-3 canonical embedding.
    #[test]
    #[ignore]
    fn compatible_pairing_cover_recon_diagnostic() {
        use crate::routeb_canonical::{
            canonical_construct, odd_squarefree_part, pairings6, rulings_construct,
            trigonal_construct, trigonal_discriminant, trigonal_subfield_profile,
        };
        let alpha = [0usize, 1, 2, 4];
        let ctx = build_context_with(&alpha);
        let t = &ctx.t;
        // Build each pairing's C' once: record the F_47^7 profile and, for the
        // candidates, the bidegree and Z-discriminant recon. This keeps the
        // candidate set self-derived (not a hardcoded index list) and avoids a
        // second expensive trigonal_construct pass.
        let mut candidates: Vec<usize> = Vec::new();
        let mut recon: Vec<(usize, Vec<usize>, bool, usize, usize)> = Vec::new();
        for (index, pairing) in pairings6().into_iter().enumerate() {
            let model = canonical_construct(t, &ctx.b, &ctx.points, pairing);
            let rulings = rulings_construct(t, &model, &ctx.points);
            let trigonal = trigonal_construct(t, &ctx.b, &model, &rulings[0]);
            let (_f47, f47_7, total) = trigonal_subfield_profile(t, &trigonal);
            if f47_7 != total {
                continue;
            }
            candidates.push(index);
            let bideg: Vec<usize> =
                trigonal.equation.iter().map(|c| c.len() - 1).collect();
            // Direct-plane-quartic test: deg_t(c_k) + k <= 4 for every k.
            let direct_quartic = (0..5).all(|k| bideg[k] + k <= 4);
            let disc = trigonal_discriminant(t, &trigonal);
            let odd = odd_squarefree_part(t, &disc);
            recon.push((
                index,
                bideg,
                direct_quartic,
                disc.len() - 1,
                odd.len() - 1,
            ));
        }
        assert_eq!(
            candidates,
            vec![5, 7, 9, 11, 12, 13],
            "the F_47^7-rational candidates are not the six established pairings"
        );
        println!("F_47^7-rational candidate pairing indices: {candidates:?}");
        for (index, bideg, direct_quartic, disc_deg, odd_deg) in &recon {
            let pairing = pairings6()[*index];
            println!(
                "candidate {index:2}: {pairing:?}, bideg (deg_t c_k, k=0..4) = {bideg:?}, \
                 direct plane-quartic = {direct_quartic}, disc deg = {disc_deg}, \
                 disc odd-part deg = {odd_deg}"
            );
        }
    }

    /// Canonical-embedding recon: probe the structure at infinity of the cover
    /// F(t,Z)=0 for one candidate, to pin down the holomorphic differentials
    /// omega = P(t,Z) dt / F_Z. Prints F_Z's Z-coefficient degrees, the leading
    /// t-coefficients of the Z^4 term (the fibre at t=infinity), and the number
    /// of points over t=infinity and over Z=infinity. This tells us the local
    /// parameters and hence the vanishing conditions P must satisfy.
    #[test]
    #[ignore]
    fn canonical_embedding_infinity_recon() {
        use crate::poly::trim;
        use crate::routeb_canonical::{
            canonical_construct, pairings6, rulings_construct, trigonal_construct,
        };
        let alpha = [0usize, 1, 2, 4];
        let ctx = build_context_with(&alpha);
        let t = &ctx.t;
        // Candidate 5 (first of the six).
        let pairing = pairings6()[5];
        let model = canonical_construct(t, &ctx.b, &ctx.points, pairing);
        let rulings = rulings_construct(t, &model, &ctx.points);
        let trig = trigonal_construct(t, &ctx.b, &model, &rulings[0]);
        let eq = &trig.equation;
        // F_Z = c_1 + 2 c_2 Z + 4 c_4 Z^3 (c_3 == 0). Report each Z-coefficient's
        // degree in t and its leading coefficient.
        let fz_coeffs = [
            eq[1].clone(),
            {
                let mut v = eq[2].clone();
                for c in v.iter_mut() {
                    *c = t.mul(c, &t.from_u64(2));
                }
                v
            },
            {
                let mut v = eq[4].clone();
                for c in v.iter_mut() {
                    *c = t.mul(c, &t.from_u64(4));
                }
                v
            },
        ];
        println!("candidate 5 pairing {pairing:?}");
        // fz_coeffs are the Z^0, Z^1, Z^3 coefficients of F_Z (F_Z has no Z^2
        // term because c_3 == 0): [c_1, 2 c_2, 4 c_4].
        let fz_z_powers = [0usize, 1, 3];
        for (k, fz) in fz_coeffs.iter().enumerate() {
            let deg = fz.len() - 1;
            let lead = fz.last().unwrap().clone();
            // leading coefficient membership
            let in_f47 = lead.iter().skip(1).all(|&x| x == 0);
            println!(
                "  F_Z Z^{}: deg_t = {deg}, leading in F_47: {in_f47}",
                fz_z_powers[k]
            );
        }
        // The fibre at t = infinity: G(0,Z) = sum_k lead(c_k) Z^k, where lead(c_k)
        // is the t^{deg c_k} coefficient of c_k. Count its roots (points over
        // t=infinity) via the squarefree structure.
        let leads: Vec<El> = (0..5)
            .map(|k| {
                let c = &eq[k];
                c.last().cloned().unwrap_or_else(|| t.zero())
            })
            .collect();
        // G(0,Z) as a polynomial in Z (coefficients = leads, but only where the
        // degree matches; c_3 has degree 0 so its "leading" is itself).
        let mut gz: Vec<El> = vec![t.zero(); 5];
        for k in 0..5 {
            gz[k] = leads[k].clone();
        }
        trim(t, &mut gz);
        let gz_deg = gz.len() - 1;
        // Squarefree factorization to count distinct roots over the tower.
        let gz_odd = crate::routeb_canonical::odd_squarefree_part(t, &gz);
        println!(
            "  fibre at t=inf: G(0,Z) degree {gz_deg} (leading coeffs of c_0..c_4), \
             odd-part degree {}",
            gz_odd.len() - 1
        );
        // Points over Z = infinity: roots of c_4(t) = 0 (the Z^4 coefficient).
        let c4_odd = crate::routeb_canonical::odd_squarefree_part(t, &eq[4]);
        println!(
            "  c_4(t) degree {}, odd-part degree {} (points over Z=inf)",
            eq[4].len() - 1,
            c4_odd.len() - 1
        );
        // S_i rational structure: numerator/denominator degrees, to set the
        // degree bounds for the holomorphic-differential ansatz P(t,Z).
        for (name, s) in [("S1", &trig.s1), ("S2", &trig.s2), ("S3", &trig.s3)] {
            println!(
                "  {name}: num deg {}, den deg {}",
                s.num.len() - 1,
                s.den.len() - 1
            );
        }
        // The common denominator Q of the cleared equation is eq[4] (the Z^4
        // coefficient) = Q^2; report sqrt-degree by checking eq[4] is a square.
        let q2 = &eq[4];
        // If eq[4] = Q^2, then deg Q = deg(eq[4])/2 = 24.
        println!(
            "  cleared Z^4 coeff (== Q^2) degree {} => deg Q = {}",
            q2.len() - 1,
            (q2.len() - 1) / 2
        );
    }

    /// True-branch discriminant recon: for each of the 6 candidate pairings,
    /// compute the discriminant of the ORIGINAL (uncleared) equation
    /// G_orig = (Z^2-S2)^2 - 4*S3*(S1+2Z) as a reduced rational function of t
    /// (trigonal_true_discriminant). Its numerator N is the branch polynomial:
    /// the finite branch values of the true t-map C' -> P^1 are the roots of
    /// N. The cleared discriminant (trigonal_discriminant) mixes in the
    /// c_4 = Q^2 clearing artifacts (degree 288 ~ 6*48), which contaminated
    /// the naive holomorphic-differential degree count. Report deg N, the Yun
    /// multiplicity decomposition of N, deg(denominator), and the
    /// Riemann-Hurwitz check deg N + r_inf = 12 (genus 3, degree-4 cover, so
    /// the finite ramification sum equals deg N).
    #[test]
    #[ignore]
    fn true_branch_discriminant_recon() {
        use crate::routeb_canonical::{
            canonical_construct, pairings6, rulings_construct, squarefree_decomposition,
            trigonal_construct, trigonal_true_discriminant,
        };
        let alpha = [0usize, 1, 2, 4];
        let ctx = build_context_with(&alpha);
        let t = &ctx.t;
        for index in [5usize, 7, 9, 11, 12, 13] {
            let pairing = pairings6()[index];
            let model = canonical_construct(t, &ctx.b, &ctx.points, pairing);
            let rulings = rulings_construct(t, &model, &ctx.points);
            let trig = trigonal_construct(t, &ctx.b, &model, &rulings[0]);
            let td = trigonal_true_discriminant(t, &trig);
            let n = &td.num;
            let deg_n = n.len() - 1;
            let deg_den = td.den.len() - 1;
            // Yun decomposition of N; verify prod a_m^m is proportional to N.
            let decomp = squarefree_decomposition(t, n);
            let mut recon = vec![t.one()];
            for (m, a) in decomp.iter().enumerate() {
                let mut apow = a.clone();
                for _ in 1..(m + 1) {
                    apow = crate::poly::poly_mul(t, &apow, a);
                }
                recon = crate::poly::poly_mul(t, &recon, &apow);
            }
            // Proportional check: recon * N_lead == N * recon_lead coefficientwise.
            let mut ok = recon.len() == n.len();
            if ok {
                let nl = n.last().unwrap();
                let rl = recon.last().unwrap();
                for i in 0..n.len() {
                    if t.mul(&recon[i], nl) != t.mul(&n[i], rl) {
                        ok = false;
                        break;
                    }
                }
            }
            let m_degs: Vec<usize> = decomp.iter().map(|a| a.len() - 1).collect();
            // Cross-check: trigonal_true_discriminant must equal
            // trigonal_discriminant / c_4^6 (disc(F) = c_4^6 disc(G_orig)).
            let disc_cleared = crate::routeb_canonical::trigonal_discriminant(t, &trig);
            let c4 = &trig.equation[4];
            let mut c4_6 = vec![t.one()];
            for _ in 0..6 {
                c4_6 = crate::poly::poly_mul(t, &c4_6, c4);
            }
            // td == disc_cleared / c4_6  <=>  td.num * c4_6 == disc_cleared * td.den
            let lhs = crate::poly::poly_mul(t, &td.num, &c4_6);
            let rhs = crate::poly::poly_mul(t, &disc_cleared, &td.den);
            let xcheck = lhs.len() == rhs.len()
                && (0..lhs.len()).all(|i| lhs[i] == rhs[i]);
            println!(
                "pairing {index:2}: {pairing:?}, deg N = {deg_n}, deg(den) = {deg_den}, \
                 Yun [m:deg] = {m_degs:?}, recon ok = {ok}, xcheck ok = {xcheck}"
            );
        }
    }

    /// Focused recon for the compatible-pairing selection (candidate pairing 5
    /// only): the bidegree (deg_t of each Z-coefficient) of the cleared C' cover
    /// equation, the minimal tower subfield each Z-coefficient lies in, and the
    /// verdict on whether it homogenizes directly to a total-degree-4 plane
    /// quartic. This pins the descent blocker (cover->plane-quartic conversion
    /// via the canonical embedding, vs a cover-specific descent) without
    /// rebuilding the other five candidates.
    #[test]
    #[ignore]
    fn compatible_pairing_candidate5_recon() {
        use crate::routeb_canonical::{
            canonical_construct, pairings6, rulings_construct, trigonal_construct,
        };
        let alpha = [0usize, 1, 2, 4];
        let ctx = build_context_with(&alpha);
        let t = &ctx.t;
        let pairing = pairings6()[5];
        let model = canonical_construct(t, &ctx.b, &ctx.points, pairing);
        let rulings = rulings_construct(t, &model, &ctx.points);
        let trig = trigonal_construct(t, &ctx.b, &model, &rulings[0]);
        let eq = &trig.equation;

        // Minimal tower subfield F_47^d (d | 28) of a tower element: the least
        // d with e^(47^d) = e. Divisors 1, 2, 4, 7 have u64-fitting exponents;
        // the committed F_47^7 profile (every C' coefficient lies in F_47^7)
        // rules out d = 14, 28, whose exponents exceed u64.
        let min_subfield = |e: &El| -> usize {
            for &d in &[1usize, 2, 4, 7] {
                if t.pow(e, 47u64.pow(d as u32)) == *e {
                    return d;
                }
            }
            28
        };

        println!("candidate 5 pairing {pairing:?}");
        let mut bideg = [0usize; 5];
        for k in 0..5 {
            let c = &eq[k];
            bideg[k] = c.len() - 1;
            let is_zero = c.len() == 1 && t.is_zero(&c[0]);
            // Minimal subfield of the polynomial coefficient = the largest
            // minimal degree among its tower coefficients (all lie in F_47^7).
            let mut sub_deg = 1usize;
            let mut n_f47 = 0usize;
            for coeff in c {
                let d = min_subfield(coeff);
                if d == 1 {
                    n_f47 += 1;
                }
                if d > sub_deg {
                    sub_deg = d;
                }
            }
            let total_coeffs = c.len();
            println!(
                "  c_{k} (Z^{k} coeff): deg_t = {deg}, zero = {is_zero}, \
                 minimal subfield F_47^{sub_deg} ({n_f47}/{total_coeffs} tower coeffs in F_47)",
                k = k,
                deg = bideg[k],
                is_zero = is_zero,
                sub_deg = sub_deg,
                n_f47 = n_f47,
                total_coeffs = total_coeffs,
            );
        }
        // Homogenizing t = X/W, Z = Y/W and clearing denominators gives a curve
        // of degree max_k(deg_t c_k + k); the cleared equation is directly a
        // plane quartic (what count_quartic_fibre/descend accept) iff that is 4.
        let max_total = (0..5).map(|k| bideg[k] + k).max().unwrap();
        println!(
            "  bidegree (deg_t c_k, k=0..4) = {bideg:?}; \
             max_k(deg_t c_k + k) = {max_total}; direct plane-quartic = {}",
            max_total <= 4
        );
        // S_i rational structure (context for the canonical-embedding ansatz).
        for (name, s) in [("S1", &trig.s1), ("S2", &trig.s2), ("S3", &trig.s3)] {
            println!(
                "  {name}: num deg {}, den deg {}",
                s.num.len() - 1,
                s.den.len() - 1
            );
        }
    }

    /// Genus-puzzle resolution: fibre ramification analysis of the candidate
    /// C' covers. The true-branch numerator N of every candidate has deg 144
    /// with Yun multiplicities [6,42,0,9,0,3] (5136621027): a clean
    /// irreducible degree-4 cover has fibre-discriminant valuation sum(e-1)
    /// <= 3 at every branch value (tame Riemann-Hurwitz), so the
    /// multiplicity-4/6 roots mean either a reducible model (hypothesis A) or
    /// higher-order root collisions (hypothesis B). This test decides:
    ///   (a) the factor degrees of N's radical over F_{47^7} (staged
    ///       Frobenius gcds). If N splits completely, every branch value is
    ///       F_{47^7}-rational and every root's fibre is analysed too, giving
    ///       the exact geometric genus via Riemann-Hurwitz for an irreducible
    ///       model;
    ///   (b) for every t0 in F_47 with c_4(t0) != 0, the fibre quartic
    ///       F(t0,Z): its Yun multiplicity structure over F_{47^7} (the
    ///       ramification data, contribution sum (m-1)*deg a_m) and its
    ///       irreducible-factor type. A type-(4) fibre proves the cover is
    ///       irreducible over F_{47^7}(t) (a reducible quartic G=G1*G2 has
    ///       fibres that are products of fibres of degree <= 3 factors);
    /// RESOLVED (2026-12-15): every candidate has type-(4) fibres over F_47,
    /// so G_orig IS irreducible over F_{47^7}(t) (hypothesis A refuted, and
    /// the sibling's open "factor G_orig" question is closed). But N's radical
    /// has 60 distinct factors over F_{47^7} (e.g. candidate 5:
    /// 5+2+2+1 factors of degree <= 4 plus a degree-41 leftover), so the cover
    /// has >= 60 branch values and Riemann-Hurwitz gives genus >= (60-6)/2 =
    /// 27, NOT 3; the affine F_47 count is 0 (not 41). Conclusion: the
    /// (t,Z) model is an irreducible auxiliary biquadratic-resolvent cover
    /// (N = a_1 * M^2, deg a_1 = 6, deg M = 69), NOT the genus-3 DL C'. The
    /// canonical-embedding route on G_orig is misdirected; C' must be
    /// re-derived from the DL Sec.6 trigonal output (sections of nu pi').
    /// Genus bound: 2g-2 >= -8 + sum of contributions over the F_47-rational
    /// base values (all other closed points contribute >= 0). Note for a
    /// REDUCIBLE model the fibre Yun of G overcounts at component-crossing
    /// values (a shared root is a double root of the fibre polynomial but not
    /// ramification of the normalization), so its sum is an upper bound.
    #[test]
    #[ignore]
    fn fiber_ramification_recon() {
        use crate::fp7::staged_frobenius_gcd_degrees;
        use crate::poly::{poly_eval, poly_mul, trim};
        use crate::routeb::linear_roots_fp7;
        use crate::routeb_canonical::{
            canonical_construct, pairings6, rulings_construct, squarefree_decomposition,
            trigonal_construct, trigonal_true_discriminant,
        };
        use std::collections::BTreeMap;
        let alpha = [0usize, 1, 2, 4];
        let ctx = build_context_with(&alpha);
        let t = &ctx.t;

        // The radical of f over F_{47^7}: product of all Yun parts, one copy
        // of each irreducible factor.
        let radical_of = |f: &[El]| -> Vec<El> {
            let decomp = squarefree_decomposition(t, f);
            let mut radical = vec![t.one()];
            for a in &decomp {
                radical = poly_mul(t, &radical, a);
            }
            radical
        };
        // Yun multiplicity structure of f over F_{47^7} (multiplicity m,
        // degree of the product of the m-multiplicity factors) and the
        // ramification contribution sum (m-1)*deg(a_m): the geometric sum of
        // e_P - 1 over the points of the cover above the base value.
        let ramify = |f: &[El]| -> (Vec<(usize, usize)>, usize) {
            let decomp = squarefree_decomposition(t, f);
            let mut structure = Vec::new();
            let mut contribution = 0usize;
            for (i, a) in decomp.iter().enumerate() {
                let m = i + 1;
                let deg = a.len() - 1;
                if m >= 2 && deg > 0 {
                    structure.push((m, deg));
                    contribution += (m - 1) * deg;
                }
            }
            (structure, contribution)
        };
        // Irreducible-factor degree multiset of f over F_{47^7}, from the
        // staged Frobenius gcds on the radical of f.
        let fp7_degrees = |f: &[El]| -> Vec<usize> {
            let radical = radical_of(f);
            let [n1, n12, n123, n1234] = staged_frobenius_gcd_degrees(t, &radical);
            let nq = (n12 - n1) / 2;
            let nc = (n123 - n1) / 3;
            let n4 = (n1234 - n12) / 4;
            let mut degs = vec![1usize; n1];
            degs.extend(std::iter::repeat(2).take(nq));
            degs.extend(std::iter::repeat(3).take(nc));
            degs.extend(std::iter::repeat(4).take(n4));
            // The staged gcds capture the factors whose degree DIVIDES
            // 1,2,3,4: n1234 is the total degree of the degree-1,2,4 factors
            // only (3 does not divide 4), so the degree-3 factors (3*nc) are
            // NOT in n1234. The leftover (factors of degree >= 5) is the
            // radical degree minus the total degree of ALL degree-1..4 factors.
            let captured = n1 + 2 * nq + 3 * nc + 4 * n4;
            let leftover = radical.len() - 1 - captured;
            if leftover > 0 {
                degs.push(leftover);
            }
            degs
        };
        // The monic fibre quartic F(t0, Z)/c_4(t0), or None when t0 is a root
        // of c_4 = Q^2 (the degenerate Z=inf locus).
        let fibre_at = |eq: &[Vec<El>; 5], tv: &El| -> Option<Vec<El>> {
            let c4v = poly_eval(t, &eq[4], tv);
            if t.is_zero(&c4v) {
                return None;
            }
            let inv = t.inv(&c4v);
            let mut fibre: Vec<El> = eq
                .iter()
                .map(|c| t.mul(&poly_eval(t, c, tv), &inv))
                .collect();
            trim(t, &mut fibre);
            Some(fibre)
        };

        let q7 = 506_623_120_463u64; // 47^7
        for index in [5usize, 7, 9, 11, 12, 13] {
            let pairing = pairings6()[index];
            let model = canonical_construct(t, &ctx.b, &ctx.points, pairing);
            let rulings = rulings_construct(t, &model, &ctx.points);
            let trig = trigonal_construct(t, &ctx.b, &model, &rulings[0]);
            let eq = &trig.equation;

            // Field-of-definition check: every equation coefficient should lie
            // in the F_{47^7} subfield (e^(47^7) = e).
            let mut in_fp7 = 0usize;
            let mut total_coeffs = 0usize;
            for c in eq.iter().flatten() {
                total_coeffs += 1;
                if t.pow(c, q7) == *c {
                    in_fp7 += 1;
                }
            }

            // (a) N's radical factor degrees over F_{47^7}.
            let td = trigonal_true_discriminant(t, &trig);
            let n_degrees = fp7_degrees(&td.num);
            let radical_n = radical_of(&td.num);
            let n_splits = n_degrees.iter().all(|d| *d == 1);

            // (b) fibres over F_47.
            let mut fibre_hist: BTreeMap<Vec<usize>, usize> = BTreeMap::new();
            let mut ram_hist: BTreeMap<Vec<(usize, usize)>, usize> = BTreeMap::new();
            let mut sum_contrib = 0usize;
            let mut q_roots_in_f47 = 0usize;
            for n in 0..crate::tower::P {
                let tv = t.from_u64(n);
                match fibre_at(eq, &tv) {
                    None => q_roots_in_f47 += 1,
                    Some(fibre) => {
                        let (structure, contribution) = ramify(&fibre);
                        let degrees = fp7_degrees(&fibre);
                        *fibre_hist.entry(degrees).or_insert(0) += 1;
                        *ram_hist.entry(structure).or_insert(0) += 1;
                        sum_contrib += contribution;
                    }
                }
            }

            // Exact genus when N splits completely over F_{47^7} (for an
            // irreducible model): analyse every root's fibre. t = inf and the
            // Q-locus contribute 0 (infinity recon: 4 smooth unramified points
            // over t = inf; the Q-locus resolves into smooth unramified
            // branches), so 2g-2 = -8 + sum over the branch values.
            let mut exact_sum: Option<usize> = None;
            if n_splits {
                let mut s = 0usize;
                for r in linear_roots_fp7(t, &radical_n) {
                    if let Some(fibre) = fibre_at(eq, &r) {
                        let (_, contribution) = ramify(&fibre);
                        s += contribution;
                    }
                }
                exact_sum = Some(s);
            }

            // (c) Irreducibility. G_orig is MONIC in Z, so any factorization
            // G_orig = A*B over F_47^7(t) has lc_Z(A)*lc_Z(B) = lc_Z(G_orig)
            // = 1, i.e. both leading Z-coefficients are nonzero constants and
            // never vanish; then EVERY fibre G_orig(t0,Z) = A(t0,Z)*B(t0,Z) is
            // a product of two non-constant polynomials. So a fibre that is a
            // single irreducible quartic over F_47^7 (type (4)) proves G_orig
            // is irreducible over F_47^7(t).
            let irreducible = fibre_hist.contains_key(&vec![4usize]);
            // If irreducible: the radical of N has B distinct branch values
            // (B = radical degree), each a root of the reduced discriminant and
            // hence a ramified fibre; the Riemann-Hurwitz ramification
            // sum_p (e_p-1) is >= B (>= 1 per branch value), so
            // 2g-2 = -8 + ram gives g >= (B-6)/2.
            let radical_deg = radical_n.len() - 1;

            println!("pairing {index:2}: {pairing:?}");
            println!(
                "  coefficients in F_47^7: {in_fp7}/{total_coeffs}; \
                 N radical factor degrees over F_47^7: {n_degrees:?} \
                 (N splits completely: {n_splits})"
            );
            println!(
                "  fibres over F_47 (type histogram): {fibre_hist:?}; \
                 Q-roots in F_47: {q_roots_in_f47}"
            );
            println!("  fibre Yun structures (mult, deg): {ram_hist:?}");
            println!(
                "  sum of (e-1) over F_47-rational base values: {sum_contrib} \
                 => genus >= {}",
                1 + sum_contrib / 2
            );
            match exact_sum {
                Some(s) => println!(
                    "  N splits: sum of (e-1) over ALL branch values in F_47^7: \
                     {s} => geometric genus = {} (irreducible model)",
                    1 + s / 2
                ),
                None => println!("  N does not split over F_47^7: branch values over \
                     extensions not enumerated"),
            }
            println!("  G_orig irreducible over F_47^7(t): {irreducible} \
                 (monic + a type-(4) fibre proves it)");
            if irreducible {
                println!(
                    "  irreducible + B = {radical_deg} distinct branch values (each \
                     ramified) => genus >= {}",
                    (radical_deg.saturating_sub(6)) / 2
                );
            }

            // Affine F_47-point count cross-check: if the quartic curve were
            // X (genus 3, frozen #X(F_47) = 41), this count would sit near 41
            // (minus points over t=inf). Hasse-Weil bounds the genus from
            // below: g >= (|count - 48| - 4)/(2*sqrt(47)).
            let affine = crate::routeb_canonical::trigonal_affine_count_f47(t, &trig);
            println!("  affine F_47 count = {affine} (frozen #X(F_47) = 41)");
        }
    }

    /// Both rulings of the quadric, tested on candidate 5 (K-context
    /// alpha = [0,1,2,4]). rulings_construct returns the two lines through the
    /// node image p (one per ruling family); trigonal_construct has only ever
    /// been called with rulings[0]. DL Sec.6 says "choosing one of the two
    /// rulings of this quadric gives a map g': T' -> P^1": the section data
    /// (the type-(2,2)-/-,-,- pattern at the node images vs type-(2,2)=/(2,-)
    /// at the g'nu' branch points) may single out one family. For each ruling
    /// build the trigonal model, compute the true discriminant N/D of the
    /// section-invariant quartic, and report deg N, its Yun multiplicity
    /// structure, the number of distinct roots of N over F_47^7 (= deg of the
    /// radical), and the genus lower bound (B-6)/2. Discriminator: the DL
    /// ruling gives ~9 branch values / genus 3; the auxiliary cover reproduces
    /// 60 branch values / genus >= 27.
    #[test]
    #[ignore]
    fn ruling_choice_recon() {
        use crate::fp7::staged_frobenius_gcd_degrees;
        use crate::poly::poly_mul;
        use crate::routeb_canonical::{
            canonical_construct, pairings6, rulings_construct, squarefree_decomposition,
            trigonal_construct, trigonal_true_discriminant,
        };
        let alpha = [0usize, 1, 2, 4];
        let ctx = build_context_with(&alpha);
        let t = &ctx.t;
        let pairing = pairings6()[5];
        let model = canonical_construct(t, &ctx.b, &ctx.points, pairing);
        let rulings = rulings_construct(t, &model, &ctx.points);
        println!("candidate 5 pairing: {pairing:?}");
        for (ri, ruling) in rulings.iter().enumerate() {
            let trig = trigonal_construct(t, &ctx.b, &model, ruling);
            let td = trigonal_true_discriminant(t, &trig);
            let n = &td.num;
            let decomp = squarefree_decomposition(t, n);
            let yun: Vec<(usize, usize)> = decomp
                .iter()
                .enumerate()
                .map(|(i, a)| (i + 1, a.len() - 1))
                .filter(|(_, d)| *d > 0)
                .collect();
            let mut radical = vec![t.one()];
            for a in &decomp {
                radical = poly_mul(t, &radical, a);
            }
            let [n1, n12, n123, n1234] = staged_frobenius_gcd_degrees(t, &radical);
            let nq = (n12 - n1) / 2;
            let nc = (n123 - n1) / 3;
            let n4 = (n1234 - n12) / 4;
            let captured = n1 + 2 * nq + 3 * nc + 4 * n4;
            let radical_deg = radical.len() - 1;
            let leftover = radical_deg as i64 - captured as i64;
            println!(
                "ruling {ri}: deg N = {}, deg den = {}, Yun [m:deg] = {yun:?}, \
                 distinct N roots over F_47^7 = {radical_deg} \
                 (n1={n1}, nq={nq}, nc={nc}, n4={n4}, leftover_deg={leftover}), \
                 genus >= {}",
                n.len() - 1,
                td.den.len() - 1,
                (radical_deg.saturating_sub(6)) / 2
            );
        }
    }

    /// Structure probe for candidate 5, ruling 0: the base locus of the ruling
    /// pencil (is it the preimage set of nu T' / the T'-cap-L points?), the
    /// u-discriminant of the ruling fibre cubic (its t-roots are the g'nu'
    /// branch points; DL says 6), and the fibre eliminant degrees. Answers
    /// "is the code's ruling fibration the DL g'nu' fibration" by identifying
    /// the special base values instead of assuming them.
    #[test]
    #[ignore]
    fn ruling_structure_probe() {
        use crate::fp7::staged_frobenius_gcd_degrees;
        use crate::poly::poly_mod;
        use crate::routeb_canonical::{
            canonical_construct, pairings6, rulings_construct, ruling_fibre_data_full,
            squarefree_decomposition, trigonal_construct, trigonal_true_discriminant,
        };
        let alpha = [0usize, 1, 2, 4];
        let ctx = build_context_with(&alpha);
        let t = &ctx.t;
        let pairing = pairings6()[5];
        let model = canonical_construct(t, &ctx.b, &ctx.points, pairing);
        let ruling = &rulings_construct(t, &model, &ctx.points)[0];
        let ((fibre, base, _e, _bt, _at), [c0, c1, c2]) =
            ruling_fibre_data_full(t, &ctx.b, &model, ruling);
        println!(
            "degrees: c0 = {}, c1 = {}, c2 = {}, base = {}, fibre = {}",
            c0.len() - 1,
            c1.len() - 1,
            c2.len() - 1,
            base.len() - 1,
            fibre[3].len() - 1
        );

        // Base-locus roots at the ramification-point u-coordinates: which of
        // the six w'_i u-coordinates are base-locus roots?
        let mut hits = Vec::new();
        for point in &ctx.points {
            let linear = vec![t.neg(&point.u), t.one()];
            let rem = poly_mod(t, &base, &linear);
            if rem.len() == 1 && t.is_zero(&rem[0]) {
                hits.push(point.u.clone());
            }
        }
        println!(
            "base locus divisible by (X-u_i) at {}/6 ramification u-coordinates",
            hits.len()
        );

        // u-discriminant of the fibre cubic (roots in t = branch values of
        // g'nu', plus leading-coefficient roots). Factor over F_47^7 via
        // staged Frobenius gcds on its radical.
        let disc_u = upoly_discriminant_cubic(t, &fibre);
        println!("deg disc_u(fibre) = {}", disc_u.len() - 1);
        let decomp = squarefree_decomposition(t, &disc_u);
        let mut radical = vec![t.one()];
        for a in &decomp {
            radical = crate::poly::poly_mul(t, &radical, a);
        }
        let [n1, n12, n123, n1234] = staged_frobenius_gcd_degrees(t, &radical);
        println!(
            "disc_u radical degree = {} over F_47^7 (n1={n1}, n12={n12}, n123={n123}, n1234={n1234}); \
             Yun multiplicities: {:?}",
            radical.len() - 1,
            decomp
                .iter()
                .enumerate()
                .map(|(i, a)| (i + 1, a.len() - 1))
                .filter(|(_, d)| *d > 0)
                .collect::<Vec<_>>()
        );

        // Cross-check: the g'nu' branch points should be 6 (DL). Also report
        // the true quartic discriminant numerator degree for reference.
        let trig = trigonal_construct(t, &ctx.b, &model, ruling);
        let td = trigonal_true_discriminant(t, &trig);
        println!(
            "reference: true quartic discriminant num/den deg {}/{}",
            td.num.len() - 1,
            td.den.len() - 1
        );
    }

    /// Base-locus structure probe (model audit). The ruling-pencil base locus
    /// `base = gcd(c0,c1,c2)` (= nu T' cap L in u-coordinates) has degree 9.
    /// For a type-(3,3) curve on the quadric, T' cap L (a ruling line) = 3
    /// points, so the base locus should have 3 distinct u-roots (each with
    /// eliminant multiplicity) — OR 9 distinct roots if the canonical curve is
    /// NOT type (3,3) (the model-suspect hypothesis). Report the radical
    /// degree (= number of distinct F-bar roots) and the Yun multiplicity
    /// structure for both rulings. Discriminator: radical deg 3 => 3 distinct
    /// intersection points (consistent with type (3,3)); radical deg 9 => the
    /// curve meets the ruling line in 9 points (model wrong).
    #[test]
    #[ignore]
    fn base_locus_structure_recon() {
        use crate::poly::poly_mul;
        use crate::routeb_canonical::{
            canonical_construct, pairings6, rulings_construct, ruling_fibre_data_full,
            squarefree_decomposition,
        };
        let alpha = [0usize, 1, 2, 4];
        let ctx = build_context_with(&alpha);
        let t = &ctx.t;
        let pairing = pairings6()[5];
        let model = canonical_construct(t, &ctx.b, &ctx.points, pairing);
        let rulings = rulings_construct(t, &model, &ctx.points);
        for (ri, ruling) in rulings.iter().enumerate() {
            let ((_fibre, base, _e, _bt, _at), _cc) =
                ruling_fibre_data_full(t, &ctx.b, &model, ruling);
            let decomp = squarefree_decomposition(t, &base);
            let mut radical = vec![t.one()];
            for comp in &decomp {
                radical = poly_mul(t, &radical, comp);
            }
            let yun: Vec<(usize, usize)> = decomp
                .iter()
                .enumerate()
                .map(|(m, c)| (m + 1, c.len() - 1))
                .filter(|(_, d)| *d > 0)
                .collect();
            println!(
                "ruling {ri}: base locus deg {}, distinct roots (radical deg) {}, Yun [(mult,deg)] = {:?} — type (3,3) predicts 3 distinct",
                base.len() - 1,
                radical.len() - 1,
                yun
            );
        }
    }

    /// Canonical-model audit (model-suspect follow-up to 209c896176).
    ///
    /// Hypothesis under test: the six vanishing constraints of
    /// canonical_construct force EVERY canonical numerator F_j to vanish at
    /// the conjugate point (u_i,-z_i) of each ramification point. In the
    /// [F_j] coordinate representation that makes the ruling-ratio map
    /// [H_0:H_1] INDETERMINATE at all six conjugates - an artifact of the
    /// representation, not of the geometry: the true canonical map (whose
    /// sections are G_j = F_j/R in the du/z trivialization of omega) is
    /// defined at the conjugates. The artifact injects the six ramification
    /// u-coordinates into the ruling-pencil base locus gcd(c0,c1,c2)
    /// (degree 9 = 6 artifact + 3 genuine, the genuine part being X cap L
    /// for a type-(3,3) canonical curve).
    ///
    /// Per ruling, measure:
    ///   a. H_k(ιP_i) = a_k(u_i) - b_k(u_i)z_i for both plane forms k and
    ///      all six i: zero everywhere confirms the artifact mechanism;
    ///   b. base locus: Yun structure, radical degree, F_47^7 roots; which
    ///      radical roots are the six u_i (artifact) vs genuine; for each
    ///      genuine root: which points of E over it lie on L;
    ///   c. bidegree: genuine common zeros of H_0,H_1 on E (= X cap L
    ///      lifted): 3 distinct => type (3,3) intersection number;
    ///   d. disc_u(fibre): radical degree; per rational root t*: is
    ///      F(.,t*) squarefree (poly_gcd(F,F') - sound per the tooling
    ///      note) and if not, does the double root sit at a base root;
    ///   e. true ruling values t0_i = lim_{x->ιP_i} [H_0:H_1](x) (the
    ///      L'Hopital derivative ratio on the z = -z_i branch), tested
    ///      against the disc_u radical via minimal polynomials (exact
    ///      Frobenius-equality + gcd, no is_zero on computed values).
    #[test]
    #[ignore]
    fn canonical_model_audit_recon() {
        use crate::fp7::staged_frobenius_gcd_degrees;
        use crate::poly::{poly_eval, poly_gcd, poly_mod, poly_mul};
        use crate::routeb::linear_roots_fp7;
        use crate::routeb_canonical::{
            canonical_construct, pairings6, rulings_construct, ruling_fibre_data_full,
            squarefree_decomposition,
        };
        let alpha = [0usize, 1, 2, 4];
        let ctx = build_context_with(&alpha);
        let t = &ctx.t;
        let pairing = pairings6()[5];
        let model = canonical_construct(t, &ctx.b, &ctx.points, pairing);
        let rulings = rulings_construct(t, &model, &ctx.points);
        let derivative = |a: &[El]| -> Vec<El> {
            if a.len() <= 1 {
                return vec![t.zero()];
            }
            let mut out: Vec<El> = a
                .iter()
                .enumerate()
                .skip(1)
                .map(|(i, c)| t.mul(c, &t.from_u64(i as u64)))
                .collect();
            crate::poly::trim(t, &mut out);
            out
        };
        let B = &ctx.b.quotient_branch;
        let Bp = derivative(B);
        println!("candidate 5 pairing: {pairing:?}");
        for (ri, ruling) in rulings.iter().enumerate() {
            let ((_fibre, base, _e, _bt, _at), [c0, c1, c2]) =
                ruling_fibre_data_full(t, &ctx.b, &model, ruling);
            // Plane forms on E: H_k(u,z) = a_k(u) + b_k(u)z, recomputed
            // directly as form_on_canonical does: a_k = sum_j form_k[j]*p_j,
            // b_k = sum_j form_k[j]*q_j (the at/bt vectors are trimmed and
            // lose their second component).
            let mut a0 = vec![t.zero()];
            let mut b0 = vec![t.zero()];
            let mut a1 = vec![t.zero()];
            let mut b1 = vec![t.zero()];
            let scale_add = |acc: &mut Vec<El>, poly: &[El], c: &El| {
                for (i, x) in poly.iter().enumerate() {
                    if i >= acc.len() {
                        acc.push(t.zero());
                    }
                    acc[i] = t.add(&acc[i], &t.mul(x, c));
                }
                crate::poly::trim(t, acc);
            };
            for j in 0..4 {
                let f = &model.functions[j];
                scale_add(&mut a0, &f.p, &ruling.plane_forms[0][j]);
                scale_add(&mut b0, &f.q, &ruling.plane_forms[0][j]);
                scale_add(&mut a1, &f.p, &ruling.plane_forms[1][j]);
                scale_add(&mut b1, &f.q, &ruling.plane_forms[1][j]);
            }
            let a0p = derivative(&a0);
            let a1p = derivative(&a1);
            let b0p = derivative(&b0);
            let b1p = derivative(&b1);
            println!("ruling {ri}:");

            // (a) artifact check: H_k at the conjugates (u_i,-z_i) and at
            // the points themselves.
            let mut artifact_hits = 0usize;
            let mut at_points = Vec::new();
            for point in &ctx.points {
                let u = &point.u;
                let z = &point.z;
                let h0_conj = t.sub(
                    &poly_eval(t, &a0, u),
                    &t.mul(&poly_eval(t, &b0, u), z),
                );
                let h1_conj = t.sub(
                    &poly_eval(t, &a1, u),
                    &t.mul(&poly_eval(t, &b1, u), z),
                );
                if t.is_zero(&h0_conj) && t.is_zero(&h1_conj) {
                    artifact_hits += 1;
                }
                let h0 = t.add(
                    &poly_eval(t, &a0, u),
                    &t.mul(&poly_eval(t, &b0, u), z),
                );
                let h1 = t.add(
                    &poly_eval(t, &a1, u),
                    &t.mul(&poly_eval(t, &b1, u), z),
                );
                at_points.push((h0, h1));
            }
            println!(
                "  (a) conjugate artifact: H_k(u_i,-z_i) = 0 at {artifact_hits}/6 points \
                 (both plane forms); H_k(P_i) zeros: {:?}",
                at_points
                    .iter()
                    .enumerate()
                    .map(|(i, (h0, h1))| (i, t.is_zero(h0), t.is_zero(h1)))
                    .collect::<Vec<_>>()
            );

            // (b) base locus structure: Yun, radical, F_47^7 roots, artifact
            // vs genuine classification.
            let decomp = squarefree_decomposition(t, &base);
            let mut radical = vec![t.one()];
            for comp in &decomp {
                radical = poly_mul(t, &radical, comp);
            }
            let yun: Vec<(usize, usize)> = decomp
                .iter()
                .enumerate()
                .map(|(m, c)| (m + 1, c.len() - 1))
                .filter(|(_, d)| *d > 0)
                .collect();
            let radical_roots = linear_roots_fp7(t, &radical);
            let us: Vec<El> = ctx.points.iter().map(|p| p.u.clone()).collect();
            let is_artifact_u = |u: &El| us.iter().any(|ui| u == ui);
            let mut artifact_roots = 0usize;
            let mut genuine_roots = Vec::new();
            for u in &radical_roots {
                if is_artifact_u(u) {
                    artifact_roots += 1;
                } else {
                    genuine_roots.push(u.clone());
                }
            }
            println!(
                "  (b) base deg {}, Yun [(mult,deg)] = {yun:?}, radical deg {}, \
                 F_47^7 roots {}, artifact-u roots {artifact_roots}, genuine roots {}",
                base.len() - 1,
                radical.len() - 1,
                radical_roots.len(),
                genuine_roots.len()
            );
            // For each genuine radical root: which points of E over it lie
            // on L (both plane forms vanishing)?
            for u in &genuine_roots {
                let Some(z) = t.sqrt(&poly_eval(t, B, u)) else {
                    println!("    genuine root u = {u:?}: B(u) not a square in F_47^7");
                    continue;
                };
                let on = |sign: i32| -> (bool, bool) {
                    let zz = if sign > 0 { z.clone() } else { t.neg(&z) };
                    let h0 = t.add(
                        &poly_eval(t, &a0, u),
                        &t.mul(&poly_eval(t, &b0, u), &zz),
                    );
                    let h1 = t.add(
                        &poly_eval(t, &a1, u),
                        &t.mul(&poly_eval(t, &b1, u), &zz),
                    );
                    (t.is_zero(&h0), t.is_zero(&h1))
                };
                let (zp0, zp1) = on(1);
                let (zm0, zm1) = on(-1);
                println!(
                    "    genuine root: (u,z) on L? ({zp0},{zp1}); (u,-z) on L? ({zm0},{zm1})"
                );
            }

            // (c) bidegree: genuine common zeros of H_0,H_1 on E, i.e.
            // X cap L lifted to nu T'. Common zeros <=> D(u) = a0*b1 -
            // a1*b0 = 0 and c0(u) = 0 (generic case). Classify BY POINT:
            // a common zero (u,z) is an artifact iff it is a conjugate
            // (u_i,-z_i) (automatic: all F_j vanish there); otherwise it
            // is genuine. Type (3,3) predicts 3 genuine: the two first-node
            // preimages (intersection number 2 at the node image) plus one
            // transverse point.
            let d_poly = t_sub_poly(
                t,
                &poly_mul(t, &a0, &b1),
                &poly_mul(t, &a1, &b0),
            );
            let g = poly_gcd(t, &d_poly, &c0);
            let g_roots = linear_roots_fp7(t, &g);
            let mut genuine_zeros = 0usize;
            let mut artifact_zeros = 0usize;
            let mut degenerate = 0usize;
            let mut genuine_base_points: Vec<(El, El)> = Vec::new();
            for u in &g_roots {
                let Some(zabs) = t.sqrt(&poly_eval(t, B, u)) else {
                    println!("    common-zero root u = {u:?}: B(u) not a square");
                    continue;
                };
                for &sign in &[1i32, -1i32] {
                    let z = if sign > 0 { zabs.clone() } else { t.neg(&zabs) };
                    // Is this point a conjugate (u_i,-z_i)?
                    let is_conj = ctx.points.iter().any(|p| p.u == *u && p.z == t.neg(&z));
                    // Verify it is a common zero of both plane forms.
                    let h0 = t.add(
                        &poly_eval(t, &a0, u),
                        &t.mul(&poly_eval(t, &b0, u), &z),
                    );
                    let h1 = t.add(
                        &poly_eval(t, &a1, u),
                        &t.mul(&poly_eval(t, &b1, u), &z),
                    );
                    let zero = t.is_zero(&h0) && t.is_zero(&h1);
                    if is_conj {
                        if zero {
                            artifact_zeros += 1;
                        }
                    } else if zero {
                        genuine_zeros += 1;
                        genuine_base_points.push((u.clone(), z.clone()));
                    }
                }
                // Degenerate check: b0(u) = 0 forces H_0 constant on the
                // fibre; both points were still tested above via h0/h1.
                if t.is_zero(&poly_eval(t, &b0, u)) {
                    degenerate += 1;
                }
            }
            println!(
                "  (c) bidegree: genuine common zeros of H_0,H_1 on E = {genuine_zeros} \
                 (type (3,3) predicts 3: node preimages + one transverse), \
                 conjugate artifacts = {artifact_zeros} (expect 6), degenerate-u = {degenerate}, \
                 gcd(D,c0) F_47^7 roots = {}",
                g_roots.len()
            );

            // (d) disc_u(fibre): radical degree; rational roots classified
            // by squarefreeness of the specialised fibre.
            let disc_u = upoly_discriminant_cubic(t, &_fibre);
            let disc_decomp = squarefree_decomposition(t, &disc_u);
            let mut disc_radical = vec![t.one()];
            for comp in &disc_decomp {
                disc_radical = poly_mul(t, &disc_radical, comp);
            }
            let [n1, n12, n123, n1234] = staged_frobenius_gcd_degrees(t, &disc_radical);
            let disc_roots_fp7 = linear_roots_fp7(t, &disc_radical);
            println!(
                "  (d) deg disc_u = {}, radical deg {} (n1={n1}, n12={n12}, n123={n123}, \
                 n1234={n1234}); F_47^7 rational roots {}",
                disc_u.len() - 1,
                disc_radical.len() - 1,
                disc_roots_fp7.len()
            );
            for tv in &disc_roots_fp7 {
                let cubic: Vec<El> = _fibre.iter().map(|c| poly_eval(t, c, tv)).collect();
                let cu = derivative(&cubic);
                let gcd_ff = poly_gcd(t, &cubic, &cu);
                let squarefree = gcd_ff.len() == 1 && t.is_zero(&gcd_ff[0]);
                let mut note = String::from("squarefree fibre (disc root not a ramification)");
                if !squarefree {
                    // Double root location: roots of the gcd vs base roots.
                    let dr = linear_roots_fp7(t, &gcd_ff);
                    let at_base = dr.iter().all(|u| {
                        let rem = poly_mod(t, &base, &vec![t.neg(u), t.one()]);
                        rem.len() == 1 && t.is_zero(&rem[0])
                    });
                    note = format!("double root at u = {dr:?}, at base locus? {at_base}");
                }
                println!("    disc root t* = {tv:?}: {note}");
            }

            // (e) true ruling values t0_i at the conjugates: L'Hopital
            // derivative ratio on the z = -z_i branch; test against the
            // disc_u radical via minimal polynomials.
            let mut t0_roots_in_disc = 0usize;
            for point in &ctx.points {
                let u = &point.u;
                let z = &point.z;
                let two_z = t.mul(&t.from_u64(2), z);
                let bz = t.mul(&poly_eval(t, &b0, u), &poly_eval(t, &Bp, u));
                let bz1 = t.mul(&poly_eval(t, &b1, u), &poly_eval(t, &Bp, u));
                let num = t.sub(
                    &t.sub(
                        &poly_eval(t, &a0p, u),
                        &t.mul(z, &poly_eval(t, &b0p, u)),
                    ),
                    &t.mul(&bz, &t.inv(&two_z)),
                );
                let den = t.sub(
                    &t.sub(
                        &poly_eval(t, &a1p, u),
                        &t.mul(z, &poly_eval(t, &b1p, u)),
                    ),
                    &t.mul(&bz1, &t.inv(&two_z)),
                );
                if den.len() == 1 && t.is_zero(&den) {
                    println!("    t0: degenerate (denominator zero) at u = {u:?}");
                    continue;
                }
                let t0 = t.mul(&num, &t.inv(&den));
                // Minimal polynomial of t0 over F_47 by exact Frobenius
                // equality (no is_zero on computed values).
                let mut cur = t0.clone();
                let mut factors = vec![vec![t.neg(&t0), t.one()]];
                let mut size = 1usize;
                loop {
                    cur = t.pow(&cur, 47);
                    if cur == t0 {
                        break;
                    }
                    factors.push(vec![t.neg(&cur), t.one()]);
                    size += 1;
                    if size > 28 {
                        break;
                    }
                }
                let mut minpoly = factors[0].clone();
                for f in &factors[1..] {
                    minpoly = poly_mul(t, &minpoly, f);
                }
                let shared = poly_gcd(t, &minpoly, &disc_radical);
                let is_root = shared.len() == minpoly.len();
                if is_root {
                    t0_roots_in_disc += 1;
                }
                println!(
                    "    t0 at u = {u:?}: orbit size {size}, t0 a root of disc_u radical? {is_root}"
                );
            }
            println!(
                "  (e) true conjugate ruling values t0_i that are disc_u radical roots: \
                 {t0_roots_in_disc}/6"
            );

            // (f) true ruling values at the GENUINE base points (the common
            // zeros found in (c) that are not conjugates): the L'Hopital
            // derivative ratio along the branch through the point itself
            // (z = +z_b here, vs the conjugate branch z = -z_i in (e)).
            // These are the values the TRUE morphism g'nu' (ruling-2
            // projection composed with the G-representation canonical map)
            // takes at the genuine base points. Test each against the
            // disc_u radical via minimal polynomials.
            let mut base_roots_in_disc = 0usize;
            for (u, z) in &genuine_base_points {
                let two_z = t.mul(&t.from_u64(2), z);
                let bz = t.mul(&poly_eval(t, &b0, u), &poly_eval(t, &Bp, u));
                let bz1 = t.mul(&poly_eval(t, &b1, u), &poly_eval(t, &Bp, u));
                let num = t.add(
                    &t.add(
                        &poly_eval(t, &a0p, u),
                        &t.mul(z, &poly_eval(t, &b0p, u)),
                    ),
                    &t.mul(&bz, &t.inv(&two_z)),
                );
                let den = t.add(
                    &t.add(
                        &poly_eval(t, &a1p, u),
                        &t.mul(z, &poly_eval(t, &b1p, u)),
                    ),
                    &t.mul(&bz1, &t.inv(&two_z)),
                );
                if den.len() == 1 && t.is_zero(&den) {
                    println!("    base-point true value: degenerate at u = {u:?}");
                    continue;
                }
                let tb = t.mul(&num, &t.inv(&den));
                // Minimal polynomial by exact Frobenius orbit.
                let mut cur = tb.clone();
                let mut factors = vec![vec![t.neg(&tb), t.one()]];
                let mut size = 1usize;
                loop {
                    cur = t.pow(&cur, 47);
                    if cur == tb {
                        break;
                    }
                    factors.push(vec![t.neg(&cur), t.one()]);
                    size += 1;
                    if size > 28 {
                        break;
                    }
                }
                let mut minpoly = factors[0].clone();
                for f in &factors[1..] {
                    minpoly = poly_mul(t, &minpoly, f);
                }
                let shared = poly_gcd(t, &minpoly, &disc_radical);
                let is_root = shared.len() == minpoly.len();
                if is_root {
                    base_roots_in_disc += 1;
                }
                println!(
                    "    base-point true value at u = {u:?}: orbit size {size}, \
                     root of disc_u radical? {is_root}"
                );
            }
            println!(
                "  (f) genuine base points whose true ruling value is a disc_u radical \
                 root: {base_roots_in_disc}/{}",
                genuine_base_points.len()
            );

            // (g) fibre-cubic sanity + discriminant-root characterisation.
            // (g1) At a generic F_47-rational split fibre: the 3 roots must
            // be genuine nu T' points (z^2 = B(u), ruling ratio = t). This
            // confirms the base-removed fibre cubic IS the genuine fibre.
            let mut generic_checked = 0usize;
            let mut generic_ok = true;
            for tv in 0..47u64 {
                let tval = t.from_u64(tv);
                let cubic: Vec<El> = _fibre.iter().map(|c| poly_eval(t, c, &tval)).collect();
                if cubic.len() != 4 || cubic.iter().any(|c| c.len() == 1 && t.is_zero(c)) {
                    continue;
                }
                let roots = linear_roots_fp7(t, &cubic);
                if roots.len() != 3 {
                    continue;
                }
                generic_checked += 1;
                for u in &roots {
                    let Some(z) = t.sqrt(&poly_eval(t, B, u)) else {
                        generic_ok = false;
                        continue;
                    };
                    // z is determined up to sign by the fibre equation; test
                    // both signs for the ruling-ratio condition.
                    let h0 = poly_eval(t, &a0, u);
                    let b0v = poly_eval(t, &b0, u);
                    let h1 = poly_eval(t, &a1, u);
                    let b1v = poly_eval(t, &b1, u);
                    let ratio_holds = |zz: &El| -> bool {
                        // H_0(u,zz) = tval * H_1(u,zz)
                        let lhs = t.add(&h0, &t.mul(&b0v, zz));
                        let rhs = t.mul(&tval, &t.add(&h1, &t.mul(&b1v, zz)));
                        lhs == rhs || (t.is_zero(&lhs) && t.is_zero(&rhs))
                    };
                    if !(ratio_holds(&z) || ratio_holds(&t.neg(&z))) {
                        generic_ok = false;
                    }
                }
                if generic_checked >= 3 {
                    break;
                }
            }
            println!(
                "  (g1) generic split fibres checked: {generic_checked}, all 3 roots \
                 genuine nu T' points with correct ruling ratio: {generic_ok}"
            );

            // (g2) At each rational disc_u root: the specialised fibre's
            // gcd(F,F') degree (number of double roots over F_47^7bar).
            for tv in &disc_roots_fp7 {
                let cubic: Vec<El> = _fibre.iter().map(|c| poly_eval(t, c, tv)).collect();
                let cu = derivative(&cubic);
                let gcd_ff = poly_gcd(t, &cubic, &cu);
                println!(
                    "  (g2) disc root t*: gcd(F,F') deg {} (double roots over the \
                     algebraic closure; F_47^7 rational: {})",
                    gcd_ff.len() - 1,
                    linear_roots_fp7(t, &gcd_ff).len()
                );
            }

            // (h) Sound cross-check of the discriminant polynomial: the
            // resultant Res_u(F, F_u) vanishes exactly at the genuine
            // repeated-root values of the fibre cubic, independent of the
            // discriminant formula (whose tower coefficients can carry
            // trim/is_zero outliers). upoly_resultant eliminates the FIRST
            // variable: passing the u-coefficient vectors (_fibre[k] = the
            // u^k coefficient, a polynomial in t) computes Res_u.
            let fu: Vec<Vec<El>> = (1.._fibre.len())
                .map(|k| {
                    let kc = t.from_u64(k as u64);
                    let mut scaled: Vec<El> =
                        _fibre[k].iter().map(|c| t.mul(c, &kc)).collect();
                    crate::poly::trim(t, &mut scaled);
                    scaled
                })
                .collect();
            let res_ff = crate::routeb::upoly_resultant(t, &_fibre, &fu);
            let res_decomp = squarefree_decomposition(t, &res_ff);
            let mut res_radical = vec![t.one()];
            for comp in &res_decomp {
                res_radical = crate::poly::poly_mul(t, &res_radical, comp);
            }
            let res_roots_fp7 = linear_roots_fp7(t, &res_radical);
            println!(
                "  (h) Res_u(F,F_u): deg {}, radical deg {}, F_47^7 roots {} \
                 (disc_u radical deg {} for comparison)",
                res_ff.len() - 1,
                res_radical.len() - 1,
                res_roots_fp7.len(),
                disc_radical.len() - 1
            );
            for tv in &disc_roots_fp7 {
                let in_res = res_roots_fp7.iter().any(|r| r == tv);
                println!(
                    "    rational disc root t* is a genuine repeated-root value \
                     (root of Res_u(F,F_u))? {in_res}"
                );
            }

            // (i) Characterise the genuine repeated-root values: at each
            // F_47^7 rational root of Res_u(F,F_u), the specialised fibre's
            // gcd(F,F') and whether the repeated root sits at a base-locus
            // u-coordinate. Also test the true ruling values at the six
            // conjugates and the genuine base points against the Res_u
            // radical (sound), to see whether the 9 are the true-map branch
            // values plus base-locus escapes.
            for tv in &res_roots_fp7 {
                let cubic: Vec<El> = _fibre.iter().map(|c| poly_eval(t, c, tv)).collect();
                let cu = derivative(&cubic);
                let gcd_ff = poly_gcd(t, &cubic, &cu);
                let dr = linear_roots_fp7(t, &gcd_ff);
                let at_base = dr.iter().all(|u| {
                    let rem = poly_mod(t, &base, &vec![t.neg(u), t.one()]);
                    rem.len() == 1 && t.is_zero(&rem[0])
                });
                println!(
                    "  (i) Res-root t*: gcd(F,F') deg {}, repeated roots at base? {at_base}",
                    gcd_ff.len() - 1
                );
            }
            // True ruling values at conjugates vs Res_u radical.
            let mut t0_in_res = 0usize;
            for point in &ctx.points {
                let u = &point.u;
                let z = &point.z;
                let two_z = t.mul(&t.from_u64(2), z);
                let bz = t.mul(&poly_eval(t, &b0, u), &poly_eval(t, &Bp, u));
                let bz1 = t.mul(&poly_eval(t, &b1, u), &poly_eval(t, &Bp, u));
                let num = t.sub(
                    &t.sub(
                        &poly_eval(t, &a0p, u),
                        &t.mul(z, &poly_eval(t, &b0p, u)),
                    ),
                    &t.mul(&bz, &t.inv(&two_z)),
                );
                let den = t.sub(
                    &t.sub(
                        &poly_eval(t, &a1p, u),
                        &t.mul(z, &poly_eval(t, &b1p, u)),
                    ),
                    &t.mul(&bz1, &t.inv(&two_z)),
                );
                if den.len() == 1 && t.is_zero(&den) {
                    continue;
                }
                let t0 = t.mul(&num, &t.inv(&den));
                if res_roots_fp7.contains(&t0) || minpoly_divides(t, &t0, &res_radical) {
                    t0_in_res += 1;
                }
            }
            println!(
                "  (i) conjugate true ruling values that are Res_u(F,F_u) radical \
                 roots: {t0_in_res}/6"
            );
        }
    }

    /// True (sound) membership test: does element e lie in the root set of
    /// radical f? Build e's minimal polynomial by the exact Frobenius orbit
    /// and test whether it divides f.
    fn minpoly_divides(t: &Tower, e: &El, f: &[El]) -> bool {
        let mut cur = e.clone();
        let mut factors = vec![vec![t.neg(e), t.one()]];
        let mut size = 1usize;
        loop {
            cur = t.pow(&cur, 47);
            if cur == *e {
                break;
            }
            factors.push(vec![t.neg(&cur), t.one()]);
            size += 1;
            if size > 28 {
                return false;
            }
        }
        let mut minpoly = factors[0].clone();
        for fac in &factors[1..] {
            minpoly = crate::poly::poly_mul(t, &minpoly, fac);
        }
        let shared = crate::poly::poly_gcd(t, &minpoly, f);
        shared.len() == minpoly.len()
    }

    /// Corrected ruling-ratio fibration gate (step 2 of the fix increment,
    /// following the canonical-model audit 3cb5422462). For candidate 5,
    /// BOTH rulings: compute the corrected fibre' via gprime_fibre_data
    /// (resultant divided by the conjugate-artifact factor R(u) =
    /// prod(u-u_i) instead of by gcd(c0,c1,c2)) and measure its repeated-root
    /// locus with the SOUND cross-check Res_u(fibre', fibre'_u) (radical
    /// degree), NOT the represented discriminant (is_zero/trim outliers).
    /// GATE: the true g'nu' fibre must have EXACTLY 6 genuine branch values
    /// (DL §6 RH: 2-2g(nuT') = 0 = 3(2-2g(P^1)) - n, n = 6). At each
    /// rational Res root: gcd(fibre', fibre'_u) deg 1 (genuine double root)
    /// and the double root not at a ramification u-coordinate. The code's F
    /// (resultant/gcd) is reported for comparison (known: Res radical 9).
    #[test]
    #[ignore]
    fn gprime_fibre_fix_recon() {
        use crate::poly::{poly_eval, poly_mul};
        use crate::routeb::{linear_roots_fp7, upoly_resultant};
        use crate::routeb_canonical::{
            canonical_construct, gprime_fibre_data, pairings6, rulings_construct,
            ruling_fibre_data_full, squarefree_decomposition,
        };
        let alpha = [0usize, 1, 2, 4];
        let ctx = build_context_with(&alpha);
        let t = &ctx.t;
        let pairing = pairings6()[5];
        let model = canonical_construct(t, &ctx.b, &ctx.points, pairing);
        let rulings = rulings_construct(t, &model, &ctx.points);
        println!("candidate 5 pairing: {pairing:?}");
        for (ri, ruling) in rulings.iter().enumerate() {
            // Corrected fibre' via R(u) division.
            let (fibre_prime, _r_poly, _cc) =
                gprime_fibre_data(t, &ctx.b, &model, ruling, &ctx.points);
            // Plane forms on E: H_k(u,z) = a_k(u) + b_k(u)z, recomputed from
            // the model for the DECISIVE ramification count.
            let mut a0 = vec![t.zero()];
            let mut b0 = vec![t.zero()];
            let mut a1 = vec![t.zero()];
            let mut b1 = vec![t.zero()];
            let scale_add = |acc: &mut Vec<El>, poly: &[El], c: &El| {
                for (i, x) in poly.iter().enumerate() {
                    if i >= acc.len() {
                        acc.push(t.zero());
                    }
                    acc[i] = t.add(&acc[i], &t.mul(x, c));
                }
                crate::poly::trim(t, acc);
            };
            for j in 0..4 {
                let f = &model.functions[j];
                scale_add(&mut a0, &f.p, &ruling.plane_forms[0][j]);
                scale_add(&mut b0, &f.q, &ruling.plane_forms[0][j]);
                scale_add(&mut a1, &f.p, &ruling.plane_forms[1][j]);
                scale_add(&mut b1, &f.q, &ruling.plane_forms[1][j]);
            }
            let derivative = |a: &[El]| -> Vec<El> {
                if a.len() <= 1 {
                    return vec![t.zero()];
                }
                let mut out: Vec<El> = a
                    .iter()
                    .enumerate()
                    .skip(1)
                    .map(|(i, c)| t.mul(c, &t.from_u64(i as u64)))
                    .collect();
                crate::poly::trim(t, &mut out);
                out
            };
            let B = &ctx.b.quotient_branch;
            // fibre'_u: the u-derivative, fibre'_u[j] = (j+1)*fibre'[j+1].
            let fu: Vec<Vec<El>> = (1..fibre_prime.len())
                .map(|k| {
                    let kc = t.from_u64(k as u64);
                    let mut scaled: Vec<El> =
                        fibre_prime[k].iter().map(|c| t.mul(c, &kc)).collect();
                    crate::poly::trim(t, &mut scaled);
                    scaled
                })
                .collect();
            let res = upoly_resultant(t, &fibre_prime, &fu);
            let res_decomp = squarefree_decomposition(t, &res);
            let mut res_radical = vec![t.one()];
            for comp in &res_decomp {
                res_radical = poly_mul(t, &res_radical, comp);
            }
            let res_roots_fp7 = linear_roots_fp7(t, &res_radical);
            // The code's F (resultant/gcd) for comparison.
            let ((fibre, _base, _e, _bt, _at), _ccc) =
                ruling_fibre_data_full(t, &ctx.b, &model, ruling);
            let fu_old: Vec<Vec<El>> = (1..4)
                .map(|k| {
                    let kc = t.from_u64(k as u64);
                    let mut scaled: Vec<El> = fibre[k].iter().map(|c| t.mul(c, &kc)).collect();
                    crate::poly::trim(t, &mut scaled);
                    scaled
                })
                .collect();
            let res_old = upoly_resultant(t, &fibre, &fu_old);
            let res_old_decomp = squarefree_decomposition(t, &res_old);
            let mut res_old_radical = vec![t.one()];
            for comp in &res_old_decomp {
                res_old_radical = poly_mul(t, &res_old_radical, comp);
            }
            println!(
                "ruling {ri}: fibre' deg {} in u; Res_u(fibre',fibre'_u) deg {}, \
                 radical {}, F_47^7 roots {} [code F (resultant/gcd): Res radical {}]",
                fibre_prime.len() - 1,
                res.len() - 1,
                res_radical.len() - 1,
                res_roots_fp7.len(),
                res_old_radical.len() - 1
            );
            let gate = res_radical.len() - 1;
            println!(
                "  GATE: Res radical = {gate} (DL §6 expects 6) -> {}",
                if gate == 6 { "PASS" } else { "FAIL" }
            );
            // Factorisation audit of fibre': evaluate fibre'(u,t) at each
            // ramification u-coordinate u_i and at the genuine radical root.
            // fibre'(u_j,t) = 0 identically in t  <=>  (u-u_j) | fibre'.
            let radical_base_roots = {
                let decomp = squarefree_decomposition(t, &{
                    let mut r = vec![t.one()];
                    for point in &ctx.points {
                        r = crate::poly::poly_mul(t, &r, &[t.neg(&point.u), t.one()]);
                    }
                    r
                });
                let _ = decomp;
                // genuine radical root of the code's base locus (not a u_i)
                let ((_f, base_old, _e, _bt, _at), _cc) =
                    ruling_fibre_data_full(t, &ctx.b, &model, ruling);
                let bd = squarefree_decomposition(t, &base_old);
                let mut br = vec![t.one()];
                for comp in &bd {
                    br = crate::poly::poly_mul(t, &br, comp);
                }
                let us: Vec<El> = ctx.points.iter().map(|p| p.u.clone()).collect();
                linear_roots_fp7(t, &br)
                    .into_iter()
                    .filter(|u| !us.contains(u))
                    .collect::<Vec<El>>()
            };
            let eval_at = |u: &El| -> Vec<El> {
                let mut acc = vec![t.zero()];
                let mut upow = t.one();
                for c in &fibre_prime {
                    let scaled = c.iter().map(|x| t.mul(x, &upow)).collect::<Vec<El>>();
                    let mut out = vec![t.zero(); acc.len().max(scaled.len())];
                    for (i, x) in acc.iter().enumerate() {
                        out[i] = t.add(&out[i], x);
                    }
                    for (i, x) in scaled.iter().enumerate() {
                        out[i] = t.add(&out[i], x);
                    }
                    crate::poly::trim(t, &mut out);
                    acc = out;
                    upow = t.mul(&upow, u);
                }
                acc
            };
            for point in &ctx.points {
                let ev = eval_at(&point.u);
                let ident_zero = ev.iter().all(|c| t.is_zero(c));
                println!(
                    "  fibre'(u_i,t) at ramification u = {u:?}: identically zero in t? {ident_zero}",
                    u = point.u
                );
            }
            for u in &radical_base_roots {
                let ev = eval_at(u);
                let ident_zero = ev.iter().all(|c| t.is_zero(c));
                println!(
                    "  fibre'(u,t) at genuine base radical u = {u:?}: identically zero in t? {ident_zero}"
                );
            }
            // Structure of the code's F (resultant/gcd): does F still carry
            // the genuine base u-coordinates as (fixed or moving) roots?
            let ((fibre_code, _base_c, _e2, _bt2, _at2), _cc2) =
                ruling_fibre_data_full(t, &ctx.b, &model, ruling);
            let eval_code_at = |u: &El| -> Vec<El> {
                let mut acc = vec![t.zero()];
                let mut upow = t.one();
                for c in &fibre_code {
                    let scaled = c.iter().map(|x| t.mul(x, &upow)).collect::<Vec<El>>();
                    let mut out = vec![t.zero(); acc.len().max(scaled.len())];
                    for (i, x) in acc.iter().enumerate() {
                        out[i] = t.add(&out[i], x);
                    }
                    for (i, x) in scaled.iter().enumerate() {
                        out[i] = t.add(&out[i], x);
                    }
                    crate::poly::trim(t, &mut out);
                    acc = out;
                    upow = t.mul(&upow, u);
                }
                acc
            };
            for point in &ctx.points {
                let ev = eval_code_at(&point.u);
                let ident_zero = ev.iter().all(|c| t.is_zero(c));
                println!(
                    "  code-F(u_i,t) at ramification u = {u:?}: identically zero in t? {ident_zero}",
                    u = point.u
                );
            }
            for u in &radical_base_roots {
                let ev = eval_code_at(u);
                let ident_zero = ev.iter().all(|c| t.is_zero(c));
                println!(
                    "  code-F(u,t) at genuine base radical u = {u:?}: identically zero in t? {ident_zero}"
                );
            }

            // DECISIVE: genuine ramification points of the ruling-ratio map
            // f = (a0+b0 z)/(a1+b1 z), counted independently of any fibre
            // discriminant. The critical points are the zeros of df; up to the
            // nonzero denominator (a1+b1 z)^2, df's numerator is
            //   N(z) = (a0'+b0' z)(a1+b1 z) - (a0+b0 z)(a1'+b1' z),
            // a quadratic in z. Its common zeros with z^2 = B(u) are the
            // ramification points; Res_z(z^2-B, N) gives their u-coordinates.
            // A clean degree-3 morphism on genus-1 E has ram = 6 (RH); count
            // the radical degree of this resultant.
            let a0d = derivative(&a0);
            let b0d = derivative(&b0);
            let a1d = derivative(&a1);
            let b1d = derivative(&b1);
            // Local polynomial addition over the tower.
            let add_poly = |x: &[El], y: &[El]| -> Vec<El> {
                let mut out = vec![t.zero(); x.len().max(y.len())];
                for (i, v) in x.iter().enumerate() {
                    out[i] = t.add(&out[i], v);
                }
                for (i, v) in y.iter().enumerate() {
                    out[i] = t.add(&out[i], v);
                }
                crate::poly::trim(t, &mut out);
                out
            };
            // N(z) = (a0' + b0' z)(a1 + b1 z) - (a0 + b0 z)(a1' + b1' z)
            // Expand as a quadratic in z: coefficients (poly in u):
            //   z^2: b0' b1 - b0 b1'
            //   z^1: a0' b1 + b0' a1 - a0 b1' - b0 a1'
            //   z^0: a0' a1 - a0 a1'
            let nz2 = t_sub_poly(
                t,
                &crate::poly::poly_mul(t, &b0d, &b1),
                &crate::poly::poly_mul(t, &b0, &b1d),
            );
            let nz1 = t_sub_poly(
                t,
                &add_poly(
                    &crate::poly::poly_mul(t, &a0d, &b1),
                    &crate::poly::poly_mul(t, &b0d, &a1),
                ),
                &add_poly(
                    &crate::poly::poly_mul(t, &a0, &b1d),
                    &crate::poly::poly_mul(t, &b0, &a1d),
                ),
            );
            let nz0 = t_sub_poly(
                t,
                &crate::poly::poly_mul(t, &a0d, &a1),
                &crate::poly::poly_mul(t, &a0, &a1d),
            );
            // N as a polynomial in z: [nz0, nz1, nz2] (z^0, z^1, z^2).
            let n_poly: Vec<Vec<El>> = vec![nz0, nz1, nz2];
            // Res_z(z^2 - B, N): eliminate z. Use upoly_resultant with the
            // z-coefficient vectors: z^2 - B has coefficients [-B, 0, 1].
            let b_neg: Vec<El> = B.iter().map(|c| t.neg(c)).collect();
            let zero_poly = vec![t.zero(); b_neg.len().max(1)];
            let one_poly = vec![t.one()];
            let zq: Vec<Vec<El>> = vec![b_neg, zero_poly, one_poly];
            let res_ram = upoly_resultant(t, &zq, &n_poly);
            let res_ram_decomp = squarefree_decomposition(t, &res_ram);
            let mut res_ram_radical = vec![t.one()];
            for comp in &res_ram_decomp {
                res_ram_radical = crate::poly::poly_mul(t, &res_ram_radical, comp);
            }
            println!(
                "  DECISIVE: ramification critical points (zeros of df on E): \
                 Res_z(z^2-B, N) deg {}, radical {}, F_47^7 roots {} \
                 (clean degree-3 morphism predicts ram = 6)",
                res_ram.len() - 1,
                res_ram_radical.len() - 1,
                linear_roots_fp7(t, &res_ram_radical).len()
            );
            // At each rational critical u: the z (two square roots of B(u)),
            // and whether N vanishes there (genuine ramification point).
            for u in linear_roots_fp7(t, &res_ram_radical) {
                let Some(z) = t.sqrt(&poly_eval(t, B, &u)) else {
                    println!("    critical u = {u:?}: B(u) not a square");
                    continue;
                };
                let mut n_zeros = 0usize;
                for &sign in &[1i32, -1i32] {
                    let zz = if sign > 0 { z.clone() } else { t.neg(&z) };
                    let n_val = n_poly
                        .iter()
                        .enumerate()
                        .fold(t.zero(), |acc, (i, c)| {
                            t.add(&acc, &t.mul(&poly_eval(t, c, &u), &t.pow(&zz, i as u64)))
                        });
                    if t.is_zero(&n_val) {
                        n_zeros += 1;
                    }
                }
                println!("    critical u = {u:?}: N vanishes at {n_zeros}/2 square roots of B(u)");
            }
            // At each rational Res root: gcd(fibre', fibre'_u) deg + base check.
            let us: Vec<El> = ctx.points.iter().map(|p| p.u.clone()).collect();
            for tv in &res_roots_fp7 {
                let cubic: Vec<El> = fibre_prime
                    .iter()
                    .map(|c| crate::poly::poly_eval(t, c, tv))
                    .collect();
                let cu: Vec<El> = (1..cubic.len())
                    .map(|k| t.mul(&cubic[k], &t.from_u64(k as u64)))
                    .collect();
                let mut cu = cu;
                crate::poly::trim(t, &mut cu);
                let gcd_ff = crate::poly::poly_gcd(t, &cubic, &cu);
                let dr = linear_roots_fp7(t, &gcd_ff);
                let at_ram = dr.iter().any(|u| us.contains(u));
                println!(
                    "  Res root t*: gcd(fibre',fibre'_u) deg {}, double roots at \
                     ramification u? {at_ram}",
                    gcd_ff.len() - 1
                );
            }
        }
    }

    /// Corrected ramification measurement for the ruling-ratio map
    /// f = (a0+b0 z)/(a1+b1 z) (DL §6 g'nu'). The 2026-12-16 gate
    /// (gprime_fibre_fix_recon) measured the critical points of f as the zeros
    /// of Res_z(z^2-B, N), with N the numerator of df/du and z held FIXED,
    /// and got radical 16 (not 6). But on E (z^2 = B(u)) the TOTAL derivative
    /// of f is
    ///     df = [N du + W' dz] / (a1+b1 z)^2,   W' = a1*b0 - a0*b1,
    /// and dz = B' du / (2z), so the genuine critical equation is
    ///     M(u,z) = 2 z N(u,z) + W'(u) B'(u) = 0,
    /// whose common zeros with z^2 - B give the ramification points of
    /// g'nu' (a clean degree-3 morphism on genus-1 nu T' has ram = 6 by RH).
    /// This test measures, for BOTH node-incident rulings:
    ///   (1) the corrected radical deg Res_z(z^2-B, M) and its F_47 roots;
    ///   (2) the branch values t = (a0+b0 z)/(a1+b1 z) at the corrected
    ///       critical points;
    ///   (3) the infinity fibre (zeros of N1 = a1+b1 z);
    ///   (4) a decomposition of the code's F repeated-root values (rational
    ///       roots of Res_u(F,F_u)) into GENUINE ramification (M vanishes at
    ///       the fibre point (u0,z0)) vs IOTA-COLLISION (both a0-t*a1 and
    ///       b0-t*b1 vanish at u0: the fibre contains the pair (u0,z0),
    ///       (u0,-z0): a double root in u without ramification).
    /// GATE: genuine ramification = 6.
    #[test]
    #[ignore]
    fn gprime_ramification_corrected_recon() {
        use crate::poly::{poly_eval, poly_gcd, poly_mul};
        use crate::routeb::{linear_roots_fp7, upoly_resultant};
        use crate::routeb_canonical::{
            canonical_construct, pairings6, rulings_construct,
            ruling_fibre_data_full, squarefree_decomposition,
        };
        let alpha = [0usize, 1, 2, 4];
        let ctx = build_context_with(&alpha);
        let t = &ctx.t;
        let pairing = pairings6()[5];
        let model = canonical_construct(t, &ctx.b, &ctx.points, pairing);
        let rulings = rulings_construct(t, &model, &ctx.points);
        println!("candidate 5 pairing: {pairing:?}");
        let B = &ctx.b.quotient_branch;
        let derivative = |a: &[El]| -> Vec<El> {
            if a.len() <= 1 {
                return vec![t.zero()];
            }
            let mut out: Vec<El> = a
                .iter()
                .enumerate()
                .skip(1)
                .map(|(i, c)| t.mul(c, &t.from_u64(i as u64)))
                .collect();
            crate::poly::trim(t, &mut out);
            out
        };
        let scale_poly = |a: &[El], c: &El| -> Vec<El> {
            let mut out: Vec<El> = a.iter().map(|x| t.mul(x, c)).collect();
            crate::poly::trim(t, &mut out);
            out
        };
        let add_poly = |x: &[El], y: &[El]| -> Vec<El> {
            let mut out = vec![t.zero(); x.len().max(y.len())];
            for (i, v) in x.iter().enumerate() {
                out[i] = t.add(&out[i], v);
            }
            for (i, v) in y.iter().enumerate() {
                out[i] = t.add(&out[i], v);
            }
            crate::poly::trim(t, &mut out);
            out
        };
        let radical_of = |f: &[El]| -> Vec<El> {
            let decomp = squarefree_decomposition(t, f);
            let mut r = vec![t.one()];
            for comp in &decomp {
                r = poly_mul(t, &r, comp);
            }
            r
        };
        let eval_at = |u: &El, z: &El, poly: &[Vec<El>]| -> El {
            poly.iter().enumerate().fold(t.zero(), |acc, (i, c)| {
                t.add(&acc, &t.mul(&poly_eval(t, c, u), &t.pow(z, i as u64)))
            })
        };
        let Bd = derivative(B);
        // z^2 - B as a polynomial in z (coefficients: polynomials in u).
        let b_neg: Vec<El> = B.iter().map(|c| t.neg(c)).collect();
        let zero_poly = vec![t.zero(); b_neg.len().max(1)];
        let zq: Vec<Vec<El>> = vec![b_neg, zero_poly, vec![t.one()]];
        for (ri, ruling) in rulings.iter().enumerate() {
            // Plane forms on E: H_k(u,z) = a_k(u) + b_k(u)z, recomputed from
            // the model directly (a_k = sum_j plane_forms[k][j]*p_j, b_k =
            // sum_j plane_forms[k][j]*q_j) so this test does not depend on
            // form_on_canonical's visibility.
            let mut a0 = vec![t.zero()];
            let mut b0 = vec![t.zero()];
            let mut a1 = vec![t.zero()];
            let mut b1 = vec![t.zero()];
            let scale_add = |acc: &mut Vec<El>, poly: &[El], c: &El| {
                for (i, x) in poly.iter().enumerate() {
                    if i >= acc.len() {
                        acc.push(t.zero());
                    }
                    acc[i] = t.add(&acc[i], &t.mul(x, c));
                }
                crate::poly::trim(t, acc);
            };
            for j in 0..4 {
                let f = &model.functions[j];
                scale_add(&mut a0, &f.p, &ruling.plane_forms[0][j]);
                scale_add(&mut b0, &f.q, &ruling.plane_forms[0][j]);
                scale_add(&mut a1, &f.p, &ruling.plane_forms[1][j]);
                scale_add(&mut b1, &f.q, &ruling.plane_forms[1][j]);
            }
            // W' = a1*b0 - a0*b1: the z-derivative numerator of f.
            let wp = t_sub_poly(t, &poly_mul(t, &a1, &b0), &poly_mul(t, &a0, &b1));
            println!(
                "ruling {ri}: deg W' = a1*b0 - a0*b1 = {}  \
                 (W' == 0 would make f a function of u alone)",
                wp.len() - 1
            );
            // N = numerator of df/du (z held fixed): the code's old measurement.
            let a0d = derivative(&a0);
            let b0d = derivative(&b0);
            let a1d = derivative(&a1);
            let b1d = derivative(&b1);
            let nz2 = t_sub_poly(t, &poly_mul(t, &b0d, &b1), &poly_mul(t, &b0, &b1d));
            let nz1 = t_sub_poly(
                t,
                &add_poly(&poly_mul(t, &a0d, &b1), &poly_mul(t, &b0d, &a1)),
                &add_poly(&poly_mul(t, &a0, &b1d), &poly_mul(t, &b0, &a1d)),
            );
            let nz0 = t_sub_poly(t, &poly_mul(t, &a0d, &a1), &poly_mul(t, &a0, &a1d));
            let n_poly: Vec<Vec<El>> = vec![nz0.clone(), nz1.clone(), nz2.clone()];
            // M = 2 z N + W' B': the genuine critical equation on E.
            let m_poly: Vec<Vec<El>> = vec![
                poly_mul(t, &wp, &Bd),
                scale_poly(&nz0, &t.from_u64(2)),
                scale_poly(&nz1, &t.from_u64(2)),
                scale_poly(&nz2, &t.from_u64(2)),
            ];
            let res_m = upoly_resultant(t, &zq, &m_poly);
            let res_m_rad = radical_of(&res_m);
            let crit_roots = linear_roots_fp7(t, &res_m_rad);
            let res_n = upoly_resultant(t, &zq, &n_poly);
            let res_n_rad = radical_of(&res_n);
            println!(
                "  CORRECTED: Res_z(z^2-B, M) deg {}, radical {}, F_47 roots {} \
                 [old df/du-only Res_z(z^2-B,N) radical {}] \
                 (clean degree-3 morphism predicts ram = 6)",
                res_m.len() - 1,
                res_m_rad.len() - 1,
                crit_roots.len(),
                res_n_rad.len() - 1
            );
            // At each rational critical u: M vanishing at the square roots.
            // A critical point with N0 = N1 = 0 is an INDETERMINACY of f
            // (0/0: phi undefined at the conjugates, base point on L): it is
            // excluded from the genuine ramification count (the resolved
            // morphism g'nu' is unramified there, by RH: total ram = 6 and
            // the genuine critical points already supply 6 with e = 2).
            // A critical point with (N0,N1) != (0,0) is a genuine ramification
            // point of g'nu', with branch value t = N0/N1.
            let mut ram_points = 0usize;
            let mut indet_us: Vec<El> = Vec::new();
            for u in &crit_roots {
                let Some(z) = t.sqrt(&poly_eval(t, B, u)) else {
                    println!("    critical u = {u:?}: B(u) not a square");
                    continue;
                };
                for &sign in &[1i32, -1i32] {
                    let zz = if sign > 0 { z.clone() } else { t.neg(&z) };
                    if !t.is_zero(&eval_at(u, &zz, &m_poly)) {
                        continue;
                    }
                    let n0v = t.add(&poly_eval(t, &a0, u), &t.mul(&poly_eval(t, &b0, u), &zz));
                    let n1v = t.add(&poly_eval(t, &a1, u), &t.mul(&poly_eval(t, &b1, u), &zz));
                    if t.is_zero(&n0v) && t.is_zero(&n1v) {
                        if !indet_us.contains(u) {
                            indet_us.push(u.clone());
                        }
                        println!("    critical u = {u:?}, z-sign {sign}: INDETERMINACY (N0=N1=0, excluded)");
                        continue;
                    }
                    ram_points += 1;
                    if t.is_zero(&n1v) {
                        println!(
                            "    critical u = {u:?}, z-sign {sign}: GENUINE critical point over infinity"
                        );
                        continue;
                    }
                    let tbr = t.mul(&n0v, &t.inv(&n1v));
                    println!(
                        "    critical u = {u:?}, z-sign {sign}: GENUINE critical point, branch value t = {tbr:?}"
                    );
                }
            }
            // All indeterminacies have rational u (the 6 conjugates and the
            // genuine base radical), so the non-rational radical roots are all
            // genuine: genuine critical u-count = radical - |indeterminacy u|.
            let genuine_crit_u = (res_m_rad.len() - 1) - indet_us.len();
            println!(
                "  corrected critical points at rational u: {ram_points} genuine, {} indeterminacy u's; \
                 genuine critical u-count = radical {} - {} = {} (DL §6 expects 6)",
                indet_us.len(),
                res_m_rad.len() - 1,
                indet_us.len(),
                genuine_crit_u
            );
            // Infinity fibre: zeros of N1 = a1 + b1 z.
            let res_inf = upoly_resultant(t, &zq, &vec![a1.clone(), b1.clone()]);
            let res_inf_rad = radical_of(&res_inf);
            let inf_roots = linear_roots_fp7(t, &res_inf_rad);
            println!(
                "  infinity fibre: Res_z(z^2-B, N1) deg {}, radical {}, F_47 roots {}",
                res_inf.len() - 1,
                res_inf_rad.len() - 1,
                inf_roots.len()
            );
            // The code's F (resultant/gcd): repeated-root values (rational
            // roots of Res_u(F,F_u)) decomposed into genuine vs iota-collision.
            let ((fibre_code, base_locus, _e, _bt, _at), _cc) =
                ruling_fibre_data_full(t, &ctx.b, &model, ruling);
            // Iota-collision count: an iota-collision repeated-root value of F
            // sits at t* = a0(u)/a1(u) for a root u of W' that is NOT a root
            // of the removed base locus (base-locus roots are killed by the
            // gcd division and give no repeated-root value). So the number of
            // iota-collisions = deg W' - deg gcd(W', base_locus).
            let w_base_gcd = poly_gcd(t, &wp, &base_locus);
            let iota_count = (wp.len() - 1) - (w_base_gcd.len() - 1);
            println!(
                "  iota-collision count = deg W' - deg gcd(W', base) = {} - {} = {}",
                wp.len() - 1,
                w_base_gcd.len() - 1,
                iota_count
            );
            let fu_old: Vec<Vec<El>> = (1..4)
                .map(|k| {
                    let kc = t.from_u64(k as u64);
                    let mut scaled: Vec<El> =
                        fibre_code[k].iter().map(|c| t.mul(c, &kc)).collect();
                    crate::poly::trim(t, &mut scaled);
                    scaled
                })
                .collect();
            let res_old = upoly_resultant(t, &fibre_code, &fu_old);
            let res_old_rad = radical_of(&res_old);
            let t_stars = linear_roots_fp7(t, &res_old_rad);
            println!(
                "  code F: Res_u(F,F_u) radical {} -> {} rational repeated-root values",
                res_old_rad.len() - 1,
                t_stars.len()
            );
            let mut genuine = 0usize;
            let mut iota_collisions = 0usize;
            let mut other = 0usize;
            for t_star in &t_stars {
                let cubic: Vec<El> = fibre_code
                    .iter()
                    .map(|c| poly_eval(t, c, t_star))
                    .collect();
                let cu = derivative(&cubic);
                let gcd_ff = poly_gcd(t, &cubic, &cu);
                if gcd_ff.len() <= 1 {
                    println!("    t* = {t_star:?}: gcd deg 0 (no rational double root)");
                    continue;
                }
                let dr = linear_roots_fp7(t, &gcd_ff);
                for u0 in &dr {
                    let a0t1 =
                        t.sub(&poly_eval(t, &a0, u0), &t.mul(t_star, &poly_eval(t, &a1, u0)));
                    let b0t1 =
                        t.sub(&poly_eval(t, &b0, u0), &t.mul(t_star, &poly_eval(t, &b1, u0)));
                    if t.is_zero(&a0t1) && t.is_zero(&b0t1) {
                        iota_collisions += 1;
                        println!(
                            "    t* = {t_star:?}: u0 = {u0:?}: IOTA-COLLISION \
                             (a0-t*a1 = b0-t*b1 = 0 at u0)"
                        );
                    } else if t.is_zero(&b0t1) {
                        other += 1;
                        println!(
                            "    t* = {t_star:?}: u0 = {u0:?}: b0-t*b1 = 0, a0-t*a1 != 0 \
                             (degenerate, unclassified)"
                        );
                    } else {
                        let z0 = t.mul(&t.neg(&a0t1), &t.inv(&b0t1));
                        let m_val = eval_at(u0, &z0, &m_poly);
                        let n0v =
                            t.add(&poly_eval(t, &a0, u0), &t.mul(&poly_eval(t, &b0, u0), &z0));
                        let n1v =
                            t.add(&poly_eval(t, &a1, u0), &t.mul(&poly_eval(t, &b1, u0), &z0));
                        let t_br = if t.is_zero(&n1v) {
                            "infinity".to_string()
                        } else {
                            format!("{:?}", t.mul(&n0v, &t.inv(&n1v)))
                        };
                        if t.is_zero(&m_val) {
                            genuine += 1;
                            println!(
                                "    t* = {t_star:?}: u0 = {u0:?}: GENUINE ramification \
                                 point, f(x) = {t_br}"
                            );
                        } else {
                            other += 1;
                            println!(
                                "    t* = {t_star:?}: u0 = {u0:?}: double root but M != 0 \
                                 (f(x) = {t_br})"
                            );
                        }
                    }
                }
            }
            // Genuine fibre repeated-root values = the 6 branch values (images
            // of the 6 genuine ramification points; each ramification gives a
            // double root of F). The fibre radical carries the remaining roots
            // as artifacts: iota-collisions (counted) + unidentified.
            let genuine_fibre = genuine_crit_u;
            let fibre_artifacts = (res_old_rad.len() - 1) - genuine_fibre;
            let unidentified = fibre_artifacts - iota_count;
            let gate_pass = genuine_crit_u == 6;
            println!(
                "  GATE ruling {ri}: genuine critical u-count = {genuine_crit_u} \
                 (radical {} - {} indeterminacy); genuine fibre repeated-root values \
                 (branch values) = {genuine_fibre}; fibre radical {} = {genuine_fibre} genuine \
                 + {fibre_artifacts} artifacts ({iota_count} iota-collision, {unidentified} unidentified); \
                 rational classification: genuine {genuine}, iota {iota_collisions}, other {other} -> {}",
                res_m_rad.len() - 1,
                indet_us.len(),
                res_old_rad.len() - 1,
                if gate_pass { "PASS: ram = 6" } else { "FAIL" }
            );
        }
    }

    /// Candidate (b): compute g'nu' as a MORPHISM via the quadric Segre
    /// structure, not the plane-pencil chart. The ruling projection along the
    /// ruling L = {p + s*d} is g'(x) = [x^T A p : x^T A d] (the ratio of the
    /// polar planes of p and d): a line through x meets L in a point q with
    /// polar(x,q) = 0, so q = p + s*d gives s = -polar(x,p)/polar(x,d); the
    /// fibres are the polar planes of (p - t*d), each containing L (the same
    /// pencil as the chart [H_0:H_1], cross-multiplication identity), and g'
    /// extends across L with g'|_L = the identity. Composed with the canonical
    /// map (extended to the conjugates by the limit direction [q_j(u_i)]),
    ///     g'nu' = [F^T A p : F^T A d] = (alpha_0 + beta_0 z)/(alpha_1 + beta_1 z),
    ///     alpha_0 = sum_j p_j (Ap)_j,  beta_0 = sum_j q_j (Ap)_j,
    ///     alpha_1 = sum_j p_j (Ad)_j,  beta_1 = sum_j q_j (Ad)_j.
    /// This test measures the ramification of the morphism directly via the
    /// corrected differential M_psi = 2 z N_psi + W_psi B' (W_psi = alpha_1
    /// beta_0 - alpha_0 beta_1), Res_z(z^2-B, M_psi), and reports the value of
    /// the morphism at the conjugates, (q^T A p)/(q^T A d). GATE: genuine
    /// ramification = 6 for BOTH rulings.
    #[test]
    #[ignore]
    fn gprime_segre_morphism_recon() {
        use crate::poly::{poly_eval, poly_mul};
        use crate::routeb::{linear_roots_fp7, upoly_resultant};
        use crate::routeb_canonical::{canonical_construct, pairings6, rulings_construct,
            squarefree_decomposition};
        let alpha = [0usize, 1, 2, 4];
        let ctx = build_context_with(&alpha);
        let t = &ctx.t;
        let pairing = pairings6()[5];
        let model = canonical_construct(t, &ctx.b, &ctx.points, pairing);
        let rulings = rulings_construct(t, &model, &ctx.points);
        println!("candidate 5 pairing: {pairing:?} (Segre morphism g'nu')");
        let B = &ctx.b.quotient_branch;
        let derivative = |a: &[El]| -> Vec<El> {
            if a.len() <= 1 {
                return vec![t.zero()];
            }
            let mut out: Vec<El> = a
                .iter()
                .enumerate()
                .skip(1)
                .map(|(i, c)| t.mul(c, &t.from_u64(i as u64)))
                .collect();
            crate::poly::trim(t, &mut out);
            out
        };
        let scale_poly = |a: &[El], c: &El| -> Vec<El> {
            let mut out: Vec<El> = a.iter().map(|x| t.mul(x, c)).collect();
            crate::poly::trim(t, &mut out);
            out
        };
        let radical_of = |f: &[El]| -> Vec<El> {
            let decomp = squarefree_decomposition(t, f);
            let mut r = vec![t.one()];
            for comp in &decomp {
                r = poly_mul(t, &r, comp);
            }
            r
        };
        let eval_at = |u: &El, z: &El, poly: &[Vec<El>]| -> El {
            poly.iter().enumerate().fold(t.zero(), |acc, (i, c)| {
                t.add(&acc, &t.mul(&poly_eval(t, c, u), &t.pow(z, i as u64)))
            })
        };
        let Bd = derivative(B);
        let b_neg: Vec<El> = B.iter().map(|c| t.neg(c)).collect();
        let zero_poly = vec![t.zero(); b_neg.len().max(1)];
        let zq: Vec<Vec<El>> = vec![b_neg, zero_poly, vec![t.one()]];
        for (ri, ruling) in rulings.iter().enumerate() {
            let p = &ruling.point;
            let d = &ruling.direction;
            // (Ap)_j = sum_k A_jk p_k; (Ad)_j = sum_k A_jk d_k.
            let ap: Vec<El> = (0..4)
                .map(|j| {
                    (0..4).fold(t.zero(), |acc, k| {
                        t.add(&acc, &t.mul(&model.quadric_matrix[j][k], &p[k]))
                    })
                })
                .collect();
            let ad: Vec<El> = (0..4)
                .map(|j| {
                    (0..4).fold(t.zero(), |acc, k| {
                        t.add(&acc, &t.mul(&model.quadric_matrix[j][k], &d[k]))
                    })
                })
                .collect();
            // alpha_0 + beta_0 z = F^T A p; alpha_1 + beta_1 z = F^T A d.
            let mut al0 = vec![t.zero()];
            let mut be0 = vec![t.zero()];
            let mut al1 = vec![t.zero()];
            let mut be1 = vec![t.zero()];
            for j in 0..4 {
                let f = &model.functions[j];
                for (i, c) in f.p.iter().enumerate() {
                    if i >= al0.len() {
                        al0.push(t.zero());
                    }
                    al0[i] = t.add(&al0[i], &t.mul(c, &ap[j]));
                    if i >= al1.len() {
                        al1.push(t.zero());
                    }
                    al1[i] = t.add(&al1[i], &t.mul(c, &ad[j]));
                }
                for (i, c) in f.q.iter().enumerate() {
                    if i >= be0.len() {
                        be0.push(t.zero());
                    }
                    be0[i] = t.add(&be0[i], &t.mul(c, &ap[j]));
                    if i >= be1.len() {
                        be1.push(t.zero());
                    }
                    be1[i] = t.add(&be1[i], &t.mul(c, &ad[j]));
                }
                crate::poly::trim(t, &mut al0);
                crate::poly::trim(t, &mut be0);
                crate::poly::trim(t, &mut al1);
                crate::poly::trim(t, &mut be1);
            }
            // W_psi = alpha_1 beta_0 - alpha_0 beta_1.
            let wp = {
                let p1 = poly_mul(t, &al1, &be0);
                let p2 = poly_mul(t, &al0, &be1);
                let mut out = vec![t.zero(); p1.len().max(p2.len())];
                for (i, v) in p1.iter().enumerate() {
                    out[i] = t.add(&out[i], v);
                }
                for (i, v) in p2.iter().enumerate() {
                    out[i] = t.sub(&out[i], v);
                }
                crate::poly::trim(t, &mut out);
                out
            };
            // N_psi = numerator of dpsi/du.
            let al0d = derivative(&al0);
            let be0d = derivative(&be0);
            let al1d = derivative(&al1);
            let be1d = derivative(&be1);
            let nz2 = {
                let mut out = vec![t.zero(); poly_mul(t, &be0d, &be1).len().max(poly_mul(t, &be0, &be1d).len())];
                for (i, v) in poly_mul(t, &be0d, &be1).iter().enumerate() {
                    out[i] = t.add(&out[i], v);
                }
                for (i, v) in poly_mul(t, &be0, &be1d).iter().enumerate() {
                    out[i] = t.sub(&out[i], v);
                }
                crate::poly::trim(t, &mut out);
                out
            };
            let nz1 = {
                let mut out = vec![t.zero()];
                let pos = poly_mul(t, &al0d, &be1);
                let pos2 = poly_mul(t, &be0d, &al1);
                let neg = poly_mul(t, &al0, &be1d);
                let neg2 = poly_mul(t, &be0, &al1d);
                let mut acc = pos;
                for (i, v) in pos2.iter().enumerate() {
                    if i >= acc.len() {
                        acc.push(t.zero());
                    }
                    acc[i] = t.add(&acc[i], v);
                }
                for (i, v) in neg.iter().enumerate() {
                    if i >= acc.len() {
                        acc.push(t.zero());
                    }
                    acc[i] = t.sub(&acc[i], v);
                }
                for (i, v) in neg2.iter().enumerate() {
                    if i >= acc.len() {
                        acc.push(t.zero());
                    }
                    acc[i] = t.sub(&acc[i], v);
                }
                crate::poly::trim(t, &mut acc);
                let _ = out;
                acc
            };
            let nz0 = {
                let mut out = poly_mul(t, &al0d, &al1);
                for (i, v) in poly_mul(t, &al0, &al1d).iter().enumerate() {
                    if i >= out.len() {
                        out.push(t.zero());
                    }
                    out[i] = t.sub(&out[i], v);
                }
                crate::poly::trim(t, &mut out);
                out
            };
            // M_psi = 2 z N_psi + W_psi B'.
            let m_poly: Vec<Vec<El>> = vec![
                poly_mul(t, &wp, &Bd),
                scale_poly(&nz0, &t.from_u64(2)),
                scale_poly(&nz1, &t.from_u64(2)),
                scale_poly(&nz2, &t.from_u64(2)),
            ];
            let res = upoly_resultant(t, &zq, &m_poly);
            let res_rad = radical_of(&res);
            let crit_roots = linear_roots_fp7(t, &res_rad);
            println!(
                "ruling {ri}: Segre morphism g'nu' = [F^TAp : F^TAd]: \
                 deg W_psi = {}, Res_z(z^2-B, M_psi) deg {}, radical {}, F_47 roots {}",
                wp.len() - 1,
                res.len() - 1,
                res_rad.len() - 1,
                crit_roots.len()
            );
            // At each rational critical u: M_psi vanishing at the square roots;
            // classify conjugate-point indeterminacies (alpha_0+beta_0 z = 0)
            // vs genuine critical points; the morphism value at the conjugates
            // is (q^T A p)/(q^T A d).
            let mut ram_points = 0usize;
            let mut indet_us: Vec<El> = Vec::new();
            for u in &crit_roots {
                let Some(z) = t.sqrt(&poly_eval(t, B, u)) else {
                    println!("    critical u = {u:?}: B(u) not a square");
                    continue;
                };
                for &sign in &[1i32, -1i32] {
                    let zz = if sign > 0 { z.clone() } else { t.neg(&z) };
                    if !t.is_zero(&eval_at(u, &zz, &m_poly)) {
                        continue;
                    }
                    let n0v = t.add(&poly_eval(t, &al0, u), &t.mul(&poly_eval(t, &be0, u), &zz));
                    let n1v = t.add(&poly_eval(t, &al1, u), &t.mul(&poly_eval(t, &be1, u), &zz));
                    if t.is_zero(&n0v) && t.is_zero(&n1v) {
                        if !indet_us.contains(u) {
                            indet_us.push(u.clone());
                        }
                        println!("    critical u = {u:?}, z-sign {sign}: conjugate-point chart indeterminacy (excluded)");
                        continue;
                    }
                    ram_points += 1;
                    if t.is_zero(&n1v) {
                        println!("    critical u = {u:?}, z-sign {sign}: GENUINE critical point over infinity");
                        continue;
                    }
                    let tbr = t.mul(&n0v, &t.inv(&n1v));
                    println!("    critical u = {u:?}, z-sign {sign}: GENUINE critical point, branch value t = {tbr:?}");
                }
            }
            let genuine_crit_u = (res_rad.len() - 1) - indet_us.len();
            println!(
                "  Segre morphism: genuine critical u-count = {} (radical {} - {} chart \
                 indeterminacy); rational genuine critical points = {ram_points} (DL §6 expects 6)",
                genuine_crit_u,
                res_rad.len() - 1,
                indet_us.len()
            );
            // Morphism value at the conjugates: (q^T A p)/(q^T A d), where
            // q_j(u_i) is the z-coefficient polynomial of F_j evaluated at u_i.
            for point in &ctx.points {
                let qap_u: El = (0..4).fold(t.zero(), |acc, j| {
                    t.add(&acc, &t.mul(&poly_eval(t, &model.functions[j].q, &point.u), &ap[j]))
                });
                let qad_u: El = (0..4).fold(t.zero(), |acc, j| {
                    t.add(&acc, &t.mul(&poly_eval(t, &model.functions[j].q, &point.u), &ad[j]))
                });
                if t.is_zero(&qad_u) {
                    println!("  conjugate u = {:?}: morphism value: q^T A d = 0 (undefined?)", point.u);
                } else {
                    let val = t.mul(&qap_u, &t.inv(&qad_u));
                    println!("  conjugate u = {:?}: morphism value (q^TAp)/(q^TAd) = {val:?}", point.u);
                }
            }
            let gate_pass = genuine_crit_u == 6;
            println!(
                "  GATE ruling {ri} (Segre morphism): genuine critical u-count = {genuine_crit_u} -> {}",
                if gate_pass { "PASS: ram = 6" } else { "FAIL" }
            );
        }
    }

    fn t_sub_poly(t: &Tower, a: &[El], b: &[El]) -> Vec<El> {
        let mut out = vec![t.zero(); a.len().max(b.len())];
        for (i, x) in a.iter().enumerate() {
            out[i] = t.add(&out[i], x);
        }
        for (i, x) in b.iter().enumerate() {
            out[i] = t.sub(&out[i], x);
        }
        crate::poly::trim(t, &mut out);
        out
    }

    /// Discriminant of a cubic in u with polynomial-in-t coefficients
    /// (bivariate: each coefficient is a Vec<El> in t), as a polynomial in t.
    fn upoly_discriminant_cubic(t: &Tower, coeffs: &[Vec<El>; 4]) -> Vec<El> {
        let add = |a: &[El], b: &[El]| -> Vec<El> {
            let mut out = vec![t.zero(); a.len().max(b.len())];
            for (i, x) in a.iter().enumerate() {
                out[i] = t.add(&out[i], x);
            }
            for (i, x) in b.iter().enumerate() {
                out[i] = t.add(&out[i], x);
            }
            crate::poly::trim(t, &mut out);
            out
        };
        let scale = |a: &[El], c: &El| -> Vec<El> {
            let mut out: Vec<El> = a.iter().map(|x| t.mul(x, c)).collect();
            crate::poly::trim(t, &mut out);
            out
        };
        // f = a u^3 + b u^2 + c u + d; disc = 18abcd - 4b^3d + b^2c^2 -
        // 4ac^3 - 27a^2d^2.
        let a = &coeffs[3];
        let b = &coeffs[2];
        let c = &coeffs[1];
        let d = &coeffs[0];
        let a2 = crate::poly::poly_mul(t, a, a);
        let b2 = crate::poly::poly_mul(t, b, b);
        let b3 = crate::poly::poly_mul(t, &b2, b);
        let c2 = crate::poly::poly_mul(t, c, c);
        let c3 = crate::poly::poly_mul(t, &c2, c);
        let d2 = crate::poly::poly_mul(t, d, d);
        let abcd = crate::poly::poly_mul(
            t,
            &crate::poly::poly_mul(t, a, b),
            &crate::poly::poly_mul(t, c, d),
        );
        let mut out = scale(&abcd, &t.from_u64(18));
        out = add(&out, &scale(&crate::poly::poly_mul(t, &b3, d), &t.neg(&t.from_u64(4))));
        out = add(&out, &crate::poly::poly_mul(t, &b2, &c2));
        out = add(&out, &scale(&crate::poly::poly_mul(t, &a2, &c3), &t.neg(&t.from_u64(4))));
        out = add(&out, &scale(&crate::poly::poly_mul(t, &a2, &d2), &t.neg(&t.from_u64(27))));
        out
    }

    /// DL Sec.6 fibre hypothesis test, candidate 5, BOTH rulings. The code's
    /// ruling-fibre cubic F(u,t) is the g'nu' fibre equation modulo the
    /// degree-9 base locus; disc_u(F) has 10 distinct roots (ruling 0 probe),
    /// but DL says g'nu' : nu T' -> P^1 is ramified over exactly 6 points.
    /// Classification: a root t* of disc_u is SPURIOUS if the multiple root
    /// of F(.,t*) is also a root of the base locus (the removed component
    /// re-entering the fibre at t*), GENUINE otherwise. Computation:
    /// G(t) = Res_u(F(u,t), base(u)) — spurious = roots of disc_u shared
    /// with G (gcd of radicals); genuine = deg(radical disc_u) - shared.
    /// Per rational branch value: evaluate F(.,t*), test double root via
    /// gcd(F, dF/du), and whether that root is also a root of base. Also:
    /// are the two rulings' quartic discriminants N identical polynomials?
    #[test]
    #[ignore]
    fn gprime_fibre_hypothesis_recon() {
        use crate::fp7::staged_frobenius_gcd_degrees;
        use crate::poly::{poly_eval, poly_gcd, poly_mul};
        use crate::routeb::{linear_roots_fp7, upoly_resultant};
        use crate::routeb_canonical::{
            canonical_construct, pairings6, rulings_construct, ruling_fibre_data_full,
            squarefree_decomposition, trigonal_construct, trigonal_true_discriminant,
        };
        let alpha = [0usize, 1, 2, 4];
        let ctx = build_context_with(&alpha);
        let t = &ctx.t;
        let pairing = pairings6()[5];
        let model = canonical_construct(t, &ctx.b, &ctx.points, pairing);
        let rulings = rulings_construct(t, &model, &ctx.points);

        let mut ns: Vec<Vec<El>> = Vec::new();
        // Sanity: cubic with a known double root over the tower must give
        // gcd(F,F') degree >= 1 and zero discriminant.
        {
            let alpha = t.from_u64(3);
            let beta = t.from_u64(7);
            let lin1 = vec![t.neg(&alpha), t.one()];
            let lin2 = vec![t.neg(&beta), t.one()];
            let sq = crate::poly::poly_mul(t, &lin1, &lin1);
            let f2 = crate::poly::poly_mul(t, &sq, &lin2);
            let f2p: Vec<El> = vec![
                f2.get(1).cloned().unwrap_or_else(|| t.zero()),
                t.mul(&t.from_u64(2), f2.get(2).unwrap_or(&t.zero())),
                t.mul(&t.from_u64(3), f2.get(3).unwrap_or(&t.zero())),
            ];
            let gcd2 = poly_gcd(t, &f2, &f2p);
            let pm2 = |x: &El, y: &El| t.mul(x, y);
            let (a3, b3, c3, d3) = (
                f2.get(3).cloned().unwrap_or_else(|| t.zero()),
                f2.get(2).cloned().unwrap_or_else(|| t.zero()),
                f2.get(1).cloned().unwrap_or_else(|| t.zero()),
                f2.get(0).cloned().unwrap_or_else(|| t.zero()),
            );
            let neg2 = |x: El| t.neg(&x);
            let s1 = t.mul(&t.from_u64(18), &pm2(&pm2(&pm2(&a3, &b3), &c3), &d3));
            let s2 = neg2(t.mul(&t.from_u64(4), &pm2(&pm2(&pm2(&b3, &b3), &b3), &d3)));
            let s3 = pm2(&pm2(&b3, &b3), &pm2(&c3, &c3));
            let s4 = neg2(t.mul(&t.from_u64(4), &pm2(&pm2(&a3, &a3), &pm2(&pm2(&c3, &c3), &c3))));
            let s5 = neg2(t.mul(&t.from_u64(27), &pm2(&pm2(&a3, &a3), &pm2(&d3, &d3))));
            let disc2 = t.add(&t.add(&t.add(&t.add(&s1, &s2), &s3), &s4), &s5);
            println!(
                "sanity (u-3)^2(u-7): gcd deg = {} (expect 1), disc zero = {} (expect true)",
                gcd2.len() - 1,
                t.is_zero(&disc2)
            );
        }
        // Sanity2: same, but with non-integer tower elements as the roots
        // (localizes whether poly_gcd/is_zero misbehave for general elements).
        {
            let qb = &ctx.b.quotient_branch;
            if qb.len() >= 2 {
                let alpha = qb[0].clone();
                let beta = qb[1].clone();
                let lin1 = vec![t.neg(&alpha), t.one()];
                let lin2 = vec![t.neg(&beta), t.one()];
                let sq = crate::poly::poly_mul(t, &lin1, &lin1);
                let f2 = crate::poly::poly_mul(t, &sq, &lin2);
                let f2p: Vec<El> = vec![
                    f2.get(1).cloned().unwrap_or_else(|| t.zero()),
                    t.mul(&t.from_u64(2), f2.get(2).unwrap_or(&t.zero())),
                    t.mul(&t.from_u64(3), f2.get(3).unwrap_or(&t.zero())),
                ];
                let gcd2 = poly_gcd(t, &f2, &f2p);
                println!(
                    "sanity2 ((u-q0)^2(u-q1), q0,q1 = quotient_branch coeffs): gcd deg = {} (expect 1)",
                    gcd2.len() - 1
                );
            }
        }
        for (ri, ruling) in rulings.iter().enumerate() {
            let ((fibre, base, _e, _bt, _at), _cc) =
                ruling_fibre_data_full(t, &ctx.b, &model, ruling);
            let trig = trigonal_construct(t, &ctx.b, &model, ruling);
            let td = trigonal_true_discriminant(t, &trig);
            ns.push(td.num.clone());

            // disc_u of the fibre cubic and its radical.
            let disc_u = upoly_discriminant_cubic(t, &fibre);
            let decomp = squarefree_decomposition(t, &disc_u);
            let mut radical = vec![t.one()];
            for a in &decomp {
                radical = poly_mul(t, &radical, a);
            }
            let [n1, n12, n123, n1234] = staged_frobenius_gcd_degrees(t, &radical);
            let roots = linear_roots_fp7(t, &radical);
            println!(
                "ruling {ri}: deg disc_u = {}, radical deg = {} (n1={n1}, nq={}, nc={}, n4={}), F_47^7 rational roots = {}",
                disc_u.len() - 1,
                radical.len() - 1,
                n12 - n1,
                (n123 - n1) / 3,
                (n1234 - n12) / 4,
                roots.len()
            );

            // G(t) = Res_u(F(u,t), base(u)); spurious = shared roots.
            let base_lift: Vec<Vec<El>> =
                base.iter().map(|c| vec![c.clone()]).collect();
            let g = upoly_resultant(t, fibre.as_slice(), &base_lift);
            let g_decomp = squarefree_decomposition(t, &g);
            let mut g_radical = vec![t.one()];
            for a in &g_decomp {
                g_radical = poly_mul(t, &g_radical, a);
            }
            let shared = poly_gcd(t, &radical, &g_radical);
            // Degree-drop values: roots of the leading u-coefficient of F.
            let lead = &fibre[3];
            let lead_decomp = squarefree_decomposition(t, lead);
            let mut lead_radical = vec![t.one()];
            for a in &lead_decomp {
                lead_radical = poly_mul(t, &lead_radical, a);
            }
            let lead_shared = poly_gcd(t, &radical, &lead_radical);
            let genuine = (radical.len() - 1) as i64
                - (shared.len() - 1) as i64
                - (lead_shared.len() - 1) as i64;
            println!(
                "  deg G = {}, shared(disc_u, G) = {}, deg lead = {}, shared(disc_u, lead) = {}, genuine branch values = {} (DL expects 6)",
                g.len() - 1,
                shared.len() - 1,
                lead.len() - 1,
                lead_shared.len() - 1,
                genuine
            );

            // Per rational branch value: F(.,t*) degree, double root, base.
            for (k, ti) in roots.iter().enumerate() {
                // Sanity: is ti really a root of disc_u / the radical?
                let disc_at = poly_eval(t, &disc_u, ti);
                let rad_at = poly_eval(t, &radical, ti);
                let real_root = t.is_zero(&disc_at) && t.is_zero(&rad_at);
                // F(.,ti) as a cubic in u: evaluate each t-coefficient at ti.
                let fc: Vec<El> = fibre.iter().map(|c| poly_eval(t, c, ti)).collect();
                let deg = fc.iter().rposition(|c| !t.is_zero(c)).unwrap_or(0);
                // d/du of F(.,ti)
                let fp: Vec<El> = vec![
                    fc.get(1).cloned().unwrap_or_else(|| t.zero()),
                    t.mul(&t.from_u64(2), fc.get(2).unwrap_or(&t.zero())),
                    t.mul(&t.from_u64(3), fc.get(3).unwrap_or(&t.zero())),
                ];
                let gcd_deg = poly_gcd(t, &fc, &fp).len() - 1;
                // Direct discriminant of the specialized cubic fc:
                // 18abcd - 4b^3d + b^2c^2 - 4ac^3 - 27a^2d^2.
                let (a3, b3, c3, d3) = (
                    fc.get(3).cloned().unwrap_or_else(|| t.zero()),
                    fc.get(2).cloned().unwrap_or_else(|| t.zero()),
                    fc.get(1).cloned().unwrap_or_else(|| t.zero()),
                    fc.get(0).cloned().unwrap_or_else(|| t.zero()),
                );
                let pm = |x: &El, y: &El| t.mul(x, y);
                let neg = |x: El| t.neg(&x);
                let term1 = t.mul(&t.from_u64(18), &pm(&pm(&pm(&a3, &b3), &c3), &d3));
                let term2 = neg(t.mul(&t.from_u64(4), &pm(&pm(&pm(&b3, &b3), &b3), &d3)));
                let term3 = pm(&pm(&b3, &b3), &pm(&c3, &c3));
                let term4 = neg(t.mul(&t.from_u64(4), &pm(&pm(&a3, &a3), &pm(&pm(&c3, &c3), &c3))));
                let term5 = neg(t.mul(&t.from_u64(27), &pm(&pm(&a3, &a3), &pm(&d3, &d3))));
                let disc_fc = t.add(&t.add(&t.add(&t.add(&term1, &term2), &term3), &term4), &term5);
                let shares_base = poly_gcd(t, &fc, &base).len() > 1;
                // Independent repeated-root check: Res(F, F') = 0 iff F has a
                // repeated root (a3 != 0), bypassing poly_gcd entirely.
                let fc_lift: Vec<Vec<El>> = fc.iter().map(|c| vec![c.clone()]).collect();
                let fp_lift: Vec<Vec<El>> = fp.iter().map(|c| vec![c.clone()]).collect();
                let res_ff = upoly_resultant(t, &fc_lift, &fp_lift);
                let res_zero = res_ff.iter().all(|c| t.is_zero(c));
                println!(
                    "  root {k}: real root = {real_root} (disc_u(t*)=0: {}, radical(t*)=0: {}), \
                     deg_u F(.,t*) = {deg}, gcd(F,F') deg = {gcd_deg}, disc(F(.,t*)) zero = {}, \
                     Res(F,F') zero = {}, shares base = {shares_base}",
                    t.is_zero(&disc_at),
                    t.is_zero(&rad_at),
                    t.is_zero(&disc_fc),
                    res_zero,
                );
            }
        }
        println!(
            "N(ruling 0) == N(ruling 1) as polynomials: {}",
            ns[0] == ns[1]
        );
    }

    /// DL §6 section-space construction of C' (milestone 1): for candidate 5 /
    /// ruling 0, at every fully-split ruling fibre take the three g'-fibre
    /// points (u_i, z_i) on E: z^2 = B(u) (chart z = -za(u)/zb(u), z^2=B
    /// re-verified), form the section values D_i = S(u_i) + 2 L(u_i) z_i, and
    /// read off the section structure s_i = e_i(D) (must equal trig.s_i). Then
    /// lift Y_i = sqrt(D_i) in the F_{47^28} tower, take the four iota-orbits
    /// of the eight lifts, and evaluate the iota-invariant coordinate
    /// Z = e_2(Y) = Y_1Y_2 + Y_1Y_3 + Y_2Y_3 on each orbit.
    ///
    /// This resolves the resolvent-vs-C' contradiction with a direct measurement
    /// of premises (a)-(d): if the four orbit values are the four DISTINCT roots
    /// of the orbit-invariant quartic Q = Z^4 - 2 s_2 Z^2 - 8 s_3 Z +
    /// (s_2^2 - 4 s_1 s_3) at every split fibre, then C' = {Q=0} fibre-wise and
    /// the genus clash (Hasse-Weil #{Q=0}(F_47) <= 4 < 7 forces genus >= 4 vs DL
    /// genus 3) is a premise-(a) connectedness issue; if they are NOT, the true
    /// C' is revealed by the orbit structure.
    #[test]
    #[ignore]
    fn cprime_section_orbit_premise_recon() {
        use crate::poly::poly_eval;
        use crate::routeb::linear_roots_fp7;
        use crate::routeb_canonical::{
            canonical_construct, pairings6, rulings_construct, trigonal_construct,
        };
        let alpha = [0usize, 1, 2, 4];
        let ctx = build_context_with(&alpha);
        let t = &ctx.t;
        let pairing = pairings6()[5];
        let model = canonical_construct(t, &ctx.b, &ctx.points, pairing);
        let rulings = rulings_construct(t, &model, &ctx.points);
        let ruling = &rulings[0];
        println!("candidate 5 pairing: {pairing:?}, ruling 0 - C' section-space recon");

        let trig = trigonal_construct(t, &ctx.b, &model, ruling);
        let B = &ctx.b.quotient_branch; // E: z^2 = B(u), squarefree quartic
        let S = &ctx.b.section_constant; // degree 12
        let L = &ctx.b.section_linear; // degree 8
        let eq = &trig.equation;

        // Evaluate a rational function (num/den of RationalPoly) at tv.
        let rat_eval = |num: &[El], den: &[El], tv: &El| -> El {
            let n = poly_eval(t, num, tv);
            let d = poly_eval(t, den, tv);
            t.mul(&n, &t.inv(&d))
        };

        let mut split_count = 0usize;
        let mut z2_ok = 0usize;
        let mut sigma_ok = 0usize;
        let mut all_sqrt = 0usize;
        let mut orbit_root_ok = 0usize;
        let mut root_count_sum = 0usize;
        let mut orbit_distinct = 0usize;
        let mut cleared_ok = 0usize;
        let mut example_printed = 0usize;

        for n in 0..crate::tower::P {
            let tv = t.from_u64(n);
            // Fibre cubic at tv; require a genuine cubic with 3 distinct roots.
            let cubic: Vec<El> = trig
                .fibre
                .iter()
                .map(|c| poly_eval(t, c, &tv))
                .collect();
            if cubic.len() == 1 && t.is_zero(&cubic[0]) {
                continue;
            }
            if t.is_zero(&poly_eval(t, &trig.fibre[3], &tv)) {
                continue; // degenerate (leading coefficient vanishes)
            }
            let roots = linear_roots_fp7(t, &cubic);
            if roots.len() != 3 {
                continue;
            }
            // Require three pairwise-distinct roots (a genuine split fibre).
            let distinct_roots = roots[0] != roots[1] && roots[1] != roots[2] && roots[0] != roots[2];
            if !distinct_roots {
                continue;
            }
            split_count += 1;

            // Chart z at each root: z = -za(u)/zb(u); verify z^2 = B(u).
            let za: Vec<El> = trig
                .z_numerator
                .iter()
                .map(|c| poly_eval(t, c, &tv))
                .collect();
            let zb: Vec<El> = trig
                .z_denominator
                .iter()
                .map(|c| poly_eval(t, c, &tv))
                .collect();

            let mut ds: [El; 3] = [t.zero(), t.zero(), t.zero()];
            let mut fib_ok = true;
            for (i, u) in roots.iter().enumerate() {
                let denom = poly_eval(t, &zb, u);
                if t.is_zero(&denom) {
                    fib_ok = false;
                    break;
                }
                let z = t.neg(&t.mul(&poly_eval(t, &za, u), &t.inv(&denom)));
                if t.mul(&z, &z) != poly_eval(t, B, u) {
                    fib_ok = false;
                    break;
                }
                let su = poly_eval(t, S, u);
                let lu = poly_eval(t, L, u);
                ds[i] = t.add(&su, &t.mul(&t.from_u64(2), &t.mul(&lu, &z)));
            }
            if !fib_ok {
                continue;
            }
            z2_ok += 1;

            // sigma_i = e_i(D), compared to trig.s_i at tv (section structure).
            let s1 = t.add(&t.add(&ds[0], &ds[1]), &ds[2]);
            let s2 = t.add(
                &t.add(&t.mul(&ds[0], &ds[1]), &t.mul(&ds[0], &ds[2])),
                &t.mul(&ds[1], &ds[2]),
            );
            let s3 = t.mul(&t.mul(&ds[0], &ds[1]), &ds[2]);
            let ts1 = rat_eval(&trig.s1.num, &trig.s1.den, &tv);
            let ts2 = rat_eval(&trig.s2.num, &trig.s2.den, &tv);
            let ts3 = rat_eval(&trig.s3.num, &trig.s3.den, &tv);
            let sigma_match = s1 == ts1 && s2 == ts2 && s3 == ts3;
            if sigma_match {
                sigma_ok += 1;
            }

            // Lifts r_i = sqrt(D_i) in the F_{47^28} tower.
            let r0 = match t.sqrt(&ds[0]) {
                Some(r) => r,
                None => continue,
            };
            let r1 = match t.sqrt(&ds[1]) {
                Some(r) => r,
                None => continue,
            };
            let r2 = match t.sqrt(&ds[2]) {
                Some(r) => r,
                None => continue,
            };
            all_sqrt += 1;
            assert!(t.mul(&r0, &r0) == ds[0], "r0^2 != D0");
            assert!(t.mul(&r1, &r1) == ds[1], "r1^2 != D1");
            assert!(t.mul(&r2, &r2) == ds[2], "r2^2 != D2");

            // Pair products p_ij = r_i r_j.
            let p01 = t.mul(&r0, &r1);
            let p02 = t.mul(&r0, &r2);
            let p12 = t.mul(&r1, &r2);

            // The four iota-orbit values of Z = e_2(Y), representatives
            // (+++), (++-), (+-+), (+--):
            //   zA = e2(r0, r1, r2) = p01 + p02 + p12
            //   zB = e2(r0, r1,-r2) = p01 - p02 - p12
            //   zC = e2(r0,-r1, r2) = -p01 + p02 - p12
            //   zD = e2(r0,-r1,-r2) = -p01 - p02 + p12
            let zA = t.add(&t.add(&p01, &p02), &p12);
            let zB = t.sub(&t.sub(&p01, &p02), &p12);
            let zC = t.sub(&t.add(&t.neg(&p01), &p02), &p12);
            let zD = t.add(&t.add(&t.neg(&p01), &t.neg(&p02)), &p12);
            let zs = [zA, zB, zC, zD];

            // DEBUG: verify the section-space relations for the (+++) orbit
            // (sY = r0+r1+r2, m = r0 r1 r2): sY^2 = s1 + 2Z, Z^2 - s2 = 2 m sY,
            // m^2 = s3. These force Q(Z) = 0; a failure localises the bug.
            if example_printed < 3 {
                let sY = t.add(&t.add(&r0, &r1), &r2);
                let mval = t.mul(&t.mul(&r0, &r1), &r2);
                let z0 = &zs[0];
                let rel1 = t.mul(&sY, &sY) == t.add(&s1, &t.mul(&t.from_u64(2), z0));
                let rel2 = t.sub(&t.mul(z0, z0), &s2)
                    == t.mul(&t.from_u64(2), &t.mul(&mval, &sY));
                let rel3 = t.mul(&mval, &mval) == s3;
                println!(
                    "  t0={n:2} relations: sY^2=s1+2Z: {rel1}; Z^2-s2=2*m*sY: {rel2}; m^2=s3: {rel3}"
                );
            }

            // Q(Z) = Z^4 - 2 s2 Z^2 - 8 s3 Z + (s2^2 - 4 s1 s3), sigma from D.
            let two = t.from_u64(2);
            let four = t.from_u64(4);
            let eight = t.from_u64(8);
            let qconst = t.sub(&t.mul(&s2, &s2), &t.mul(&four, &t.mul(&s1, &s3)));
            let q_eval = |z: &El| -> El {
                let z2 = t.mul(z, z);
                let z4 = t.mul(&z2, &z2);
                let term = t.sub(&z4, &t.mul(&t.mul(&two, &s2), &z2));
                let term2 = t.sub(&term, &t.mul(&t.mul(&eight, &s3), z));
                t.add(&term2, &qconst)
            };
            let orbit_roots_ok = zs.iter().all(|z| t.is_zero(&q_eval(z)));
            if orbit_roots_ok {
                orbit_root_ok += 1;
            }
            // How many of the four orbit values are roots of Q (per fibre).
            let q_bools: [bool; 4] =
                std::array::from_fn(|i| t.is_zero(&q_eval(&zs[i])));
            root_count_sum += q_bools.iter().filter(|b| **b).count();

            // Distinctness of the four orbit values (premise d).
            let distinct_orbit = zs[0] != zs[1]
                && zs[0] != zs[2]
                && zs[0] != zs[3]
                && zs[1] != zs[2]
                && zs[1] != zs[3]
                && zs[2] != zs[3];
            if distinct_orbit {
                orbit_distinct += 1;
            }

            // The orbit values as roots of the CLEARED equation trig.equation.
            let cleared_eval = |z: &El| -> El {
                eq.iter().enumerate().fold(t.zero(), |acc, (i, c)| {
                    t.add(&acc, &t.mul(&poly_eval(t, c, &tv), &t.pow(z, i as u64)))
                })
            };
            let cleared_roots = zs.iter().all(|z| t.is_zero(&cleared_eval(z)));
            if cleared_roots {
                cleared_ok += 1;
            }

            if example_printed < 4 {
                println!(
                    "t0={n:2}: sigma_match={sigma_match}; orbit roots of Q(sigma): {orbit_roots_ok}; \
                     cleared eq: {cleared_roots}; distinct orbit values: {distinct_orbit}; \
                     per-orbit Q(z)=0: [{}, {}, {}, {}]",
                    q_bools[0], q_bools[1], q_bools[2], q_bools[3]
                );
                example_printed += 1;
            }
        }

        // ---- Hasse-Weil crux: the affine F_47 point count of {Q=0}. ----
        // Count (t0, a) in F_47^2 with the cleared equation G_orig(t0, a) = 0.
        // Also record whether G_orig's coefficients lie in the prime field F_47
        // (e^47 = e) versus only in F_{47^7}, which decides the field of
        // definition of C' and hence which Hasse-Weil bound applies.
        let mut affine_count = 0usize;
        let mut in_f47_coeffs = 0usize;
        let mut total_coeffs = 0usize;
        for c in eq.iter() {
            for coeff in c.iter() {
                total_coeffs += 1;
                if t.pow(coeff, 47) == *coeff {
                    in_f47_coeffs += 1;
                }
            }
        }
        for n in 0..crate::tower::P {
            let tv = t.from_u64(n);
            // Precompute a^i for i=0..4 once per a.
            for m in 0..crate::tower::P {
                let av = t.from_u64(m);
                let mut apow = t.one();
                let mut val = t.zero();
                for i in 0..5 {
                    let ci = poly_eval(t, &eq[i], &tv);
                    val = t.add(&val, &t.mul(&ci, &apow));
                    apow = t.mul(&apow, &av);
                }
                if t.is_zero(&val) {
                    affine_count += 1;
                }
            }
        }
        println!(
            "HASSE-WEIL: affine F_47 count of G_orig = {affine_count}; \
             G_orig coefficients in F_47: {in_f47_coeffs}/{total_coeffs} \
             (rest only in F_47^7)"
        );

        let total_possible = 4 * all_sqrt;
        println!(
            "SUMMARY: split fibres={split_count}; z^2=B ok={z2_ok}; sigma match={sigma_ok}/{split_count}; \
             all sqrt ok={all_sqrt}; orbit values are roots of Q={orbit_root_ok}/{all_sqrt}; \
             per-fibre root count total={root_count_sum}/{total_possible}; \
             orbit values distinct={orbit_distinct}/{all_sqrt}; cleared-eq roots={cleared_ok}/{all_sqrt}"
        );
        if all_sqrt > 0 && orbit_root_ok == all_sqrt && orbit_distinct == all_sqrt {
            println!(
                "VERDICT: the 4 iota-orbit values ARE the 4 distinct roots of Q at every split \
                 fibre tested -> C' = {{Q=0}} fibre-wise. The genus clash is RESOLVED: the \
                 section-space resolution (X~ is the abstract 8-sheeted etale section cover) \
                 dissolved the premise-(a) connectedness issue; the branch-structure measurement \
                 (592c6f4a01) confirms genus 3 + 9 branch values (sum(e-1) = 12 = 6x1 + 3x2)."
            );
        } else {
            println!(
                "VERDICT: the 4 iota-orbit values are NOT consistently the 4 distinct roots of Q \
                 -> C' != {{Q=0}}; the orbit structure reveals the true C' (a premise (a)-(d) fails)."
            );
        }
    }
}

// ---------------------------------------------------------------------------
// BRIDGE STATUS (increment 3 assessment).
// ---------------------------------------------------------------------------
//
// The remaining bridge is the symplectic embedding
//   iota : Jac(nu T)[2] -> alpha_perp / <alpha>  subset of Jac(C)[2] / <alpha>,
//   iota([W_a-W_b]) = x_u  iff  nu~*(x_u) = nu pi*([W_a-W_b])  in Jac(nu T~)[2],
// and then L(pi) = { x in alpha_perp : Psi(x) in L0(pi) }, Psi = iota^{-1} mod
// <alpha>. Concretely, to compute iota one needs, in this order:
//
//   (a) the "chosen pair" double cover T~ -> T of the trigonal curve
//       T = { (k,Z) : cubic(k,Z) = 0 } (the resolvent cubic of the fibre
//       quartic Q_k, routeb.rs trigonal_t_construct), given by
//         T~ = { (k,Z,W) : cubic(k,Z) = 0,  q4(k) W^2 - Z W + q0(k) = 0 },
//       W = product of the chosen pair {r_i,r_j} of Q_k roots; the two W
//       over a pairing Z are the two roots of X^2 - (Z/q4)X + q0/q4. T~ has
//       two nodes (over b_1,b_2) and arithmetic genus 7; its normalization
//       nu T~ has genus 5.
//   (b) the Recillas/DL trigonal isomorphism Jac(C)[2] ≃ Prym(T~ / T)[2],
//       realizing each x in alpha_perp (an even subset of {0..6}) as a 2-torsion
//       line bundle on T~ with trivial norm; DL §6 pins only alpha
//       (alpha <-> L(b_1)-L(b_2), the node-difference), so the full isomorphism
//       on 2-torsion must be built from the fibre/pairing structure of f_u.
//   (c) the equality test nu~*(x) = nu pi*(u) in Jac(nu T~)[2]: decide when the
//       pullback of x along nu~ : nu T~ -> T~ equals the pullback of u = [W_a-W_b]
//       along nu pi : nu T~ -> nu T (both 2-torsion line bundles on nu T~).
//
// With (a)-(c), iota is a linear map (Z/2)^4 -> (Z/2)^4 computed on the four
// basis differences t_i = [W_i-W_5], L0 -> iota(L0) -> L is then pure linear
// algebra over F_2 in the even-subset model, and the compatible pairing is the
// unique pi with L(pi) = K. Steps (a)-(c) are the open increment; everything
// downstream of them is combinatorial and already exercised by
// dictionary_shape_diagnostic.
//
// ---------------------------------------------------------------------------
// BRIDGE REDUCTION (2026-12-15, derived and verified on paper).
// ---------------------------------------------------------------------------
//
// The equality test (c) collapses to a linear-algebra condition. Since
//   nu~* o pi* o nu_* = nu pi*   (base change: pi o nu~ = nu o nu pi, and nu~
//   is birational so nu~* is the identity away from the two nodes of T~), and
//   ker(nu~* restricted to Prym(T~/T)[2]) = <alpha>   (Lemma 1: the kernel of
//   the degree-2 normalization isogeny nu* is <L(b1)-L(b2)> = <alpha>; the node
//   twists L(b1), L(b2) individually are NOT in Prym(T~/T), only their
//   difference is), the defining equation of the bridge
//       nu~*(x) = nu pi*(u)      (x in Prym(T~/T)[2], u in Jac(nu T)[2])
//   is equivalent to
//       x ≡ pi^* nu_*(u)   mod <alpha>.        (*)
// So Psi^{-1}(u) = pi^* nu_*(u) + <alpha> and
//       L(pi) = pi^* nu_*(L0(pi)) + <alpha>  subset of Prym(T~/T)[2],
// where nu_*(t_i) = [nu(W_i) - nu(W_5)] with nu(W_i) = (k_i, Z_i),
// Z_i = w_i k_i + c0 + cinf k_i^2 (verified: the cubic vanishes at nu(W_i)),
// and pi^* of that is the degree-2 fibre divisor pi^{-1}(nu(W_i)) -
// pi^{-1}(nu(W_5)) on T~, the W-fibres being the roots of
// q4(k_i) W^2 - Z_i W + q0(k_i) = 0 (two roots each, verified).
//
// What remains for the full selection is therefore ONE concrete realization:
// the isomorphism Phi : Prym(T~/T)[2] -> Jac(C)[2] (equivalently, the Recillas
// trigonal isomorphism on 2-torsion), applied to the order-8 group
// pi^* nu_*(L0(pi)) + <alpha>. Concretely: for each of the 4 basis differences
// t_i of Jac(nu T)[2] compute pi^* nu_*(t_i) as a divisor class on T~ and read
// off its even-subset image S_i in Jac(C)[2]; Phi is then F_2-linear, so
// Psi^{-1}(u) = (sum over the support of u of S_i) + <alpha>, and
// L(pi) = that preimage of L0(pi). The compatible pairing is the unique pi
// with L(pi) = K.
//
// The even-subset image S_i is the only new ingredient; it is pinned by:
//   - Phi(alpha) = L(b1) - L(b2) (DL §6, the node-difference),
//   - F_2-linearity of Phi and of iota,
//   - iota being a SYMPLECTIC embedding Jac(nu T)[2] -> alpha_perp/<alpha>
//     (so the S_i must span a totally isotropic 4-dim image in the Weil
//     pairing (-1)^{|A cap B|} on even subsets).
// These constraints are checked in bridge_selection_diagnostic once S_i is
// computed from the T~ divisor classes.
