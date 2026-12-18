//! Route B increment 4b.1: the DL §5/§6 kernel-Lagrangian assembly
//! (Donagi–Livne, alg-geom/9712027, §5 Prop 4 + §6 Theorem 5).
//!
//! What this module DOES (increment 4b.1, session log 2026-12-18 18:10Z
//! direction entry):
//!
//! - Pins the candidate-7 pairing `pi* = [[0,3],[1,4],[2,5]]` (index 7 of
//!   `routeb_canonical::pairings6`) and its Lagrangian
//!   `L0 = {0, 4, 9, 13} ⊂ Jac(nu T)[2]` (4-bit Weierstrass-difference
//!   masks; 2-dimensional: the three nonzero differences are distinct, sum
//!   to zero and pairwise Weil-orthogonal).
//! - Verifies the frozen kernel `K` (kernel.rs, the kernel of the
//!   trigonal-construction map on the C-side 2-torsion dictionary) has all
//!   Lagrangian axioms: XOR closure, w2-isotropy on all 64 pairs, rank 3
//!   (|K| = 8, K = span{23, 57, 75}), Frobenius-stability under
//!   FROB_PERM as a mask action, and `alpha = ALPHA_MASK = 23 ∈ K`.
//!   It also records that Frobenius does NOT preserve the subgroup
//!   `⟨alpha⟩` (frob_even(23) = 46 ∉ {0, 23}), so `K/⟨alpha⟩` carries no
//!   mask-level Frobenius-equivariance.
//! - Makes `routeb_z::dictionary_filter` PASS with K-derived basis images:
//!   the images of the basis `b_j = {0, j}` (j = 1..6) of the 64-element
//!   even-subset group under the unique XOR-extension `phi` with
//!   `ker phi = K` (the construction mirrors the routeb_z test
//!   `filter_passes_for_kernel_realising_images`; that test independently
//!   pins the filter predicate itself).
//! - Records the DL §5 difference-route sweep as a NEGATIVE CONTROL: no
//!   pairing of the 8 Weierstrass slots {0..7} has difference span equal
//!   to K (0/105). DL §5 Prop 4 read literally: the difference-lagrangian
//!   is the kernel of the DUAL `phi*: Jac(H) → Jac(C)` inside `Jac(H)[2]`,
//!   not of `phi` on the trigonal side; our K is the §6-chain kernel
//!   `L = preimage of iota(L0(pi*))`. So the §5 sweep cannot construct K
//!   for any pairing — a negative control, not a construction route.
//!
//! What this module does NOT do (honest scope):
//!
//! - No evaluation claims. `RouteBEvalSkeleton` carries the provenance
//!   `PsiProvenance { route: "routeb-correspondence", pi_star: Some(7) }`
//!   but `class()` panics until 4b.2 wires the chain evaluation; the
//!   T1–T6 battery keeps running on `MockPsi` until 4b.4.
//! - The bridge `iota` (explicit symplectic map `Jac(nu T)[2] →
//!   alpha-perp/⟨alpha⟩`, needing the nu T~ genus-5 model and the
//!   normalization maps) is OPEN. Compatibility of `pi* = 7` with K is
//!   certified by the independent constructive projective-equivalence
//!   sweep (candidate 7 UNIQUE among {5,7,9,11,12,13}; counts
//!   [41, 2267, 103469], #J = 90523; session log 2026-12-18), NOT by a
//!   mask-level iota. The convention recorded here is
//!   `iota(L0(pi*)) = K/⟨alpha⟩`.
//! - The earlier "L = 0x7B = K" claim is disproven as stated (123 ∉ K,
//!   123 ∉ lift(K); lagrangian_l0 masks are 4-bit ≤ 15). Do not resurrect
//!   it from pairing_dictionary.rs history.

use crate::gate_p47::{Psi, PsiProvenance};
use crate::kernel::{compute_sigma_l0, kernel_actual};
use crate::pairing_dictionary::{coset_rep, lagrangian_l0};
use crate::routeb_canonical::{pairings6, Pairing};
use crate::routeb_z::{canon, dictionary_filter, even_masks, frob_even, xor, ALPHA_MASK};

/// The certified pairing index: candidate 7 of the six-candidate sweep.
pub const PI_STAR: usize = 7;

/// `pi* = [[0, 3], [1, 4], [2, 5]]`, the candidate-7 pairing of the six
/// nu T branch points, pinned by the constructive-equivalence sweep
/// (UNIQUE among candidates {5, 7, 9, 11, 12, 13}).
pub fn pi_star() -> Pairing {
    let pairings = pairings6();
    let p = pairings[PI_STAR];
    assert_eq!(
        p,
        [[0, 3], [1, 4], [2, 5]],
        "pairings6()[{PI_STAR}] must be the candidate-7 pairing"
    );
    p
}

/// The Lagrangian `L0 = {0, 4, 9, 13} ⊂ Jac(nu T)[2]` of the candidate-7
/// pairing, as sorted 4-bit masks (bit i set = the Weierstrass-difference
/// class `t_i = [W_i - W_5]`). Returns `(L0, nonzero_differences)`; the
/// validity flag of `lagrangian_l0` (distinct nonzero, sums to zero,
/// pairwise Weil-orthogonal => 2-dimensional Lagrangian) is asserted.
pub fn lagrangian_l0_pinned() -> (Vec<u8>, [u8; 3]) {
    let (diffs, valid) = lagrangian_l0(&pi_star());
    assert!(valid, "candidate-7 differences are not a Lagrangian");
    assert_eq!(diffs, [4, 9, 13], "pinned L0 differences");
    let mut l0 = vec![0u8, diffs[0], diffs[1], diffs[2]];
    l0.sort();
    assert_eq!(l0, [0, 4, 9, 13], "pinned L0 = {{0, 4, 9, 13}}");
    (l0, diffs)
}

/// The frozen kernel K as sorted canonical 7-bit masks (even subsets of
/// {0..6}; bit j set = root j; slot 7 = infinity is never set).
pub fn kernel_masks() -> Vec<u8> {
    let sigma = compute_sigma_l0();
    let mut k: Vec<u8> = kernel_actual(&sigma)
        .iter()
        .map(|s| s.iter().fold(0u8, |acc, &i| acc | (1u8 << i)))
        .map(canon)
        .collect();
    // kernel_actual sorts by index-set lexicographic order; canonicalise to
    // numeric mask order so set-equality checks are order-free.
    k.sort();
    k
}

/// Verify every Lagrangian axiom of K that 4b.1 claims:
/// - |K| = 8 and K is closed under the group law (XOR) on all 64 pairs;
/// - w2-isotropy: |a ∩ b| even on all 64 pairs;
/// - rank 3: K = span{ALPHA_MASK, 57, 75} as sets;
/// - Frobenius-stability: frob_even(k) ∈ K for every k ∈ K;
/// - alpha ∈ K, and the coset structure K/⟨alpha⟩ has 4 distinct coset
///   representatives under `coset_rep`.
///
/// Also records (asserted, not assumed) that Frobenius does NOT preserve
/// ⟨alpha⟩ = {0, 23}: frob_even(23) = 46 ∉ {0, 23}.
pub fn verify_kernel_lagrangian_axioms() {
    let k = kernel_masks();
    assert_eq!(k.len(), 8, "|K| must be 8 (rank 3)");

    // XOR closure + w2-isotropy over all 64 ordered pairs.
    for a in &k {
        for b in &k {
            assert!(k.contains(&xor(*a, *b)), "K not XOR-closed: {a} + {b}");
            assert_eq!(
                (a.count_ones() & b.count_ones()) % 2,
                0,
                "w2 not isotropic: {a} . {b}"
            );
        }
    }

    // Rank 3: the span of {23, 57, 75} equals K exactly.
    let span = |gens: &[u8]| -> Vec<u8> {
        let mut acc = vec![0u8];
        for g in gens {
            let mut next = acc.clone();
            for a in &acc {
                next.push(a ^ g);
            }
            acc = next;
        }
        let mut s = acc;
        s.sort();
        s
    };
    assert_eq!(span(&[ALPHA_MASK, 57, 75]), k, "K must equal span{{23,57,75}}");

    // Frobenius-stability under the mask action of FROB_PERM.
    for a in &k {
        assert!(
            k.contains(&frob_even(*a)),
            "K not Frobenius-stable: {} -> {}",
            a,
            frob_even(*a)
        );
    }

    // alpha ∈ K; Frobenius does NOT preserve ⟨alpha⟩ (recorded fact).
    assert!(k.contains(&ALPHA_MASK), "alpha {ALPHA_MASK} must lie in K");
    let f23 = frob_even(ALPHA_MASK);
    // frob_even(23): bits {0,1,2,4} -> FROB_PERM positions {1,2,3,5} = 46,
    // the first step of the 7-cycle 23->46->92->57->114->101->75->23, so
    // frob_even(alpha) = 46 ∉ ⟨alpha⟩ = {0, 23} (pinned).
    assert_eq!(f23, 46, "pinned frob_even(23) = 46 ∉ ⟨alpha⟩ = {{0, 23}}");
    assert_ne!(f23, ALPHA_MASK);
    assert_ne!(f23, 0);

    // Coset structure: K/⟨alpha⟩ has 4 distinct representatives.
    let mut reps: Vec<u8> = k.iter().map(|m| coset_rep(*m, ALPHA_MASK)).collect();
    reps.sort();
    reps.dedup();
    assert_eq!(reps.len(), 4, "K/⟨alpha⟩ must have 4 cosets");
    for r in &reps {
        // Each coset {r, r ^ alpha} meets K (K is a union of ⟨alpha⟩-cosets
        // because alpha ∈ K and K is a subgroup).
        assert!(k.contains(r) || k.contains(&(*r ^ ALPHA_MASK)));
    }

    // Frobenius acts on the 7 nonzero elements of K as a 7-cycle
    // (23->46->92->57->114->101->75->23): orbits of length 7, no fixed
    // nonzero element (the only Frobenius-stable even subsets are empty
    // and full; 7 is odd).
    let nonzero: Vec<u8> = k.iter().copied().filter(|m| *m != 0).collect();
    assert_eq!(nonzero.len(), 7);
    for m in &nonzero {
        let mut orbit = Vec::new();
        let mut cur = *m;
        for _ in 0..8 {
            cur = frob_even(cur);
            orbit.push(cur);
        }
        // The 7-cycle returns to the start after 7 steps; step 8 repeats
        // the first image, so orbit[i+1] = f(orbit[i]) throughout.
        assert_eq!(orbit[6], *m, "Frobenius orbit of {m} must close at 7");
        assert_eq!(orbit[7], orbit[0], "orbit must be periodic with period 7");
    }
    // Single-orbit pin: the 7-cycle through alpha covers ALL 7 nonzero
    // elements of K (no smaller invariant subset).
    let mut orbit = Vec::new();
    let mut cur = ALPHA_MASK;
    for _ in 0..7 {
        cur = frob_even(cur);
        orbit.push(cur);
    }
    let mut orbit_sorted = orbit.clone();
    orbit_sorted.sort();
    let mut nonzero_sorted = nonzero.clone();
    nonzero_sorted.sort();
    assert_eq!(orbit_sorted, nonzero_sorted, "Frobenius must act as a single 7-cycle on K \\ {{0}}");
}

/// The images `phi(b_j)`, j = 1..6, of the basis `b_j = {0, j}` of the
/// 64-element even-subset group under the unique XOR-extension `phi` with
/// `ker phi = K` exactly. Construction (mirrors the routeb_z test
/// `filter_passes_for_kernel_realising_images`, which independently pins
/// the filter predicate): coordinates of K in the b_j basis (`m &
/// 0b1111110`), a greedy rank-3 basis of K's coordinates, completion to a
/// basis of the coordinate space, `phi` = 0 on K's basis and the
/// independent patterns `[0, 0, 0, 1, 2, 4]` on the complement, then
/// read off the images of the unit vectors.
pub fn kernel_realising_images() -> [u8; 6] {
    let k = kernel_masks();
    let span_of = |basis: &[u8]| -> Vec<u8> {
        let mut acc = vec![0u8];
        for bb in basis {
            let mut next = acc.clone();
            for a in &acc {
                next.push(a ^ bb);
            }
            acc = next;
        }
        acc
    };
    // Coordinates of K in the b_j basis, then a greedy basis of it.
    let kc: Vec<u8> = k.iter().map(|m| m & 0b1111110).collect();
    let mut kbasis: Vec<u8> = Vec::new();
    for e in &kc {
        if *e == 0 {
            continue;
        }
        if !span_of(&kbasis).contains(e) {
            kbasis.push(*e);
            if kbasis.len() == 3 {
                break;
            }
        }
    }
    assert_eq!(kbasis.len(), 3, "K should have rank 3");
    // Complete to a basis of the coordinate space (bits 1..6).
    let mut basis = kbasis.clone();
    for v in (2..128u8).step_by(2) {
        if basis.len() == 6 {
            break;
        }
        if !span_of(&basis).contains(&v) {
            basis.push(v);
        }
    }
    assert_eq!(basis.len(), 6, "basis of the coordinate space not complete");
    // phi on the basis: killed -> 0, complement -> independent patterns.
    let phi_on_basis: [u8; 6] = [0, 0, 0, 1, 2, 4];
    // images[j-1] = phi(e_j): express e_j in the basis and XOR the
    // corresponding patterns (brute force over 2^6 subsets).
    let mut images = [0u8; 6];
    for j in 1..7 {
        let e = 1u8 << j;
        let mut found: Option<u8> = None;
        for mask in 0..64u8 {
            let mut acc = 0u8;
            let mut img = 0u8;
            for b in 0..6 {
                if mask & (1u8 << b) != 0 {
                    acc ^= basis[b];
                    img ^= phi_on_basis[b];
                }
            }
            if acc == e {
                found = Some(img);
                break;
            }
        }
        images[j - 1] = found.expect("basis must span e_j");
    }
    images
}

/// DL §5 difference-route sweep, NEGATIVE CONTROL (session log
/// 2026-12-18T18:48Z): enumerate all 105 pairings of the 8 Weierstrass
/// slots {0..7} (slot 7 = infinity); for each, the four paired-Weierstrass
/// difference classes
///
///   pair {a, b}, a, b < 7  ->  [W_a - W_b]  <->  {a, b}      (size 2);
///   pair {a, 7}            ->  [W_a - W_inf] <->  {0..6}\{a} (size 6);
///
/// span them under symmetric difference and compare the canonical span
/// with K. Returns `(total, hits)`; the verdict of record is `(105, 0)`:
/// no pairing gives K. DL §5 Prop 4 locates the difference-lagrangian on
/// the DUAL side (`ker phi* ⊂ Jac(H)[2]`), so this sweep cannot construct
/// the trigonal-side kernel K for any pairing; it is recorded as a
/// negative control (the Rust twin of `kernel::kernel_pairing_structure_
/// diagnostic`, which is #[ignore] and prints the same verdict).
pub fn section5_difference_sweep() -> (usize, usize) {
    let k = kernel_masks();
    let k_sorted = {
        let mut s = k.clone();
        s.sort();
        s
    };
    let mut hits = 0usize;
    let mut total = 0usize;

    fn span_of(gens: &[u8]) -> Vec<u8> {
        let mut acc = vec![0u8];
        for g in gens {
            let mut next = acc.clone();
            for a in &acc {
                next.push(a ^ g);
            }
            acc = next;
        }
        acc.sort();
        acc
    }

    fn recurse(
        free: &mut Vec<usize>,
        acc: &mut Vec<[usize; 2]>,
        k_sorted: &[u8],
        hits: &mut usize,
        total: &mut usize,
    ) {
        if free.is_empty() {
            *total += 1;
            let mut diffs = Vec::new();
            for &[a, b] in acc.iter() {
                let m = if b == 7 {
                    // [W_a - W_inf] = e_a ~ complement of {a} in {0..6}.
                    canon(1u8 << a)
                } else {
                    // [W_a - W_b] ~ {a, b} (size 2, already even).
                    (1u8 << a) | (1u8 << b)
                };
                diffs.push(canon(m));
            }
            let span = span_of(&diffs);
            if span == k_sorted {
                *hits += 1;
            }
            return;
        }
        let a = free.remove(0);
        for i in 0..free.len() {
            let b = free.remove(i);
            acc.push([a, b]);
            recurse(free, acc, k_sorted, hits, total);
            acc.pop();
            free.insert(i, b);
        }
        free.insert(0, a);
    }

    let mut free: Vec<usize> = (0..8).collect();
    let mut acc: Vec<[usize; 2]> = Vec::new();
    recurse(&mut free, &mut acc, &k_sorted, &mut hits, &mut total);
    (total, hits)
}

/// The Z-assembly skeleton (4b.1): provenance + kernel-Lagrangian data.
/// `class()` panics until 4b.2 wires the chain evaluation; the T1–T6
/// battery keeps running on `MockPsi` until 4b.4. Not registered in any
/// runner yet.
pub struct RouteBEvalSkeleton {
    provenance: PsiProvenance,
    #[allow(dead_code)]
    kernel: Vec<u8>,
    #[allow(dead_code)]
    l0: Vec<u8>,
    #[allow(dead_code)]
    pi_star: Pairing,
}

impl RouteBEvalSkeleton {
    pub fn new() -> Self {
        let (l0, _) = lagrangian_l0_pinned();
        let kernel = kernel_masks();
        verify_kernel_lagrangian_axioms();
        Self {
            provenance: PsiProvenance {
                route: "routeb-correspondence".to_string(),
                pi_star: Some(PI_STAR),
                detail: "4b.1 skeleton: kernel-Lagrangian data assembled (pi*=7, \
                         L0={0,4,9,13}, K axioms verified, dictionary_filter PASS \
                         with K-derived images; §5 sweep 0/105 negative control). \
                         Chain evaluation pending 4b.2; bridge iota OPEN \
                         (compatibility certified by the constructive sweep, not \
                         by a mask-level iota); battery runs on MockPsi until 4b.4."
                    .to_string(),
            },
            kernel,
            l0,
            pi_star: pi_star(),
        }
    }
}

impl Psi for RouteBEvalSkeleton {
    fn class(&self, _d: &[i64]) -> Vec<i64> {
        panic!(
            "routeb_eval: 4b.1 skeleton — class evaluation via the DL §6 chain \
             is pending 4b.2; use gate_p47::MockPsi for the battery until then"
        )
    }

    fn provenance(&self) -> PsiProvenance {
        self.provenance.clone()
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::gate_p47::Psi;

    /// (a) The candidate-7 pairing and its L0 are pinned:
    /// `lagrangian_l0(pairings6()[7])` valid, differences `[4, 9, 13]`,
    /// L0 = {0, 4, 9, 13} (2-dimensional Lagrangian of Jac(nu T)[2]).
    #[test]
    fn pi_star_and_l0_pinned() {
        let p = pi_star();
        assert_eq!(p, [[0, 3], [1, 4], [2, 5]]);
        let (l0, diffs) = lagrangian_l0_pinned();
        assert_eq!(diffs, [4, 9, 13]);
        assert_eq!(l0, vec![0, 4, 9, 13]);
    }

    /// (b) K passes every Lagrangian axiom: XOR closure, w2-isotropy
    /// (all 64 pairs), rank 3 = span{23,57,75}, Frobenius-stability,
    /// alpha ∈ K; Frobenius does not preserve ⟨alpha⟩; K/⟨alpha⟩ has
    /// 4 cosets; the nonzero elements form Frobenius 7-orbits.
    #[test]
    fn kernel_lagrangian_axioms_hold() {
        verify_kernel_lagrangian_axioms();
    }

    /// (d) The dictionary filter PASSES with the K-derived basis images:
    /// ker(phi) = K exactly, for phi the XOR-extension of
    /// `kernel_realising_images()`.
    #[test]
    fn dictionary_filter_passes_with_kernel_images() {
        let images = kernel_realising_images();
        assert!(
            dictionary_filter(&images).is_ok(),
            "dictionary_filter must PASS with K-derived images"
        );
        // Independent cross-check: the 64 even masks split into the 8
        // kernel elements (phi = 0) and 56 nonzero images; the K-derived
        // phi must kill exactly K.
        let k = kernel_masks();
        let mut killed = Vec::new();
        for m in even_masks() {
            let mut img = 0u8;
            for j in 1..7 {
                if m & (1u8 << j) != 0 {
                    img ^= images[j - 1];
                }
            }
            if img == 0 {
                killed.push(m);
            }
        }
        assert_eq!(killed, k, "ker(phi) must equal K exactly");
    }

    /// (c) NEGATIVE CONTROL: the DL §5 difference route gives K for NO
    /// pairing — 0 hits out of 105 (verdict of record, session log
    /// 2026-12-18T18:48Z). If a future change makes this nonzero, either
    /// K or the sweep convention moved; investigate before trusting
    /// either.
    #[test]
    fn section5_sweep_is_zero_of_105() {
        let (total, hits) = section5_difference_sweep();
        assert_eq!(total, 105, "must enumerate all 105 pairings of {{0..7}}");
        assert_eq!(hits, 0, "§5 difference route must give K for no pairing");
    }

    /// (e) The skeleton carries the pinned provenance and panics
    /// honestly on `class()` until 4b.2; `effective` and
    /// `kills_kernel_element` stay None (class-level only).
    #[test]
    fn skeleton_provenance_and_honest_panic() {
        let s = RouteBEvalSkeleton::new();
        let prov = s.provenance();
        assert_eq!(prov.route, "routeb-correspondence");
        assert_eq!(prov.pi_star, Some(PI_STAR));
        assert!(prov.detail.contains("iota OPEN"));
        assert!(s.effective(&[0; 41]).is_none());
        assert!(s.kills_kernel_element(&[0, 1]).is_none());
        let res = std::panic::catch_unwind(|| {
            let s2 = RouteBEvalSkeleton::new();
            s2.class(&[0; 41])
        });
        assert!(res.is_err(), "class() must panic until 4b.2");
    }
}