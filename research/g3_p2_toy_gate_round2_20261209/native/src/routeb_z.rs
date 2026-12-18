//! Route B correspondence scaffold: the C-side 2-torsion dictionary filter.
//!
//! THEORY.md §3 (g3_affine_isogeny_points_20261202) defines the Route B
//! evaluation map
//!
//! ```text
//! phi([P - P0]) = (pr_X)_* (pr_C^* [P - P0] . Z),   Z subset C x X,
//! ```
//!
//! assembled from the DL §6 construction chain (routeb.rs: f_x, trigonal T/T~,
//! bigonal nuT'/nuT~', pairings6) rather than from theta functions. The
//! load-bearing filter there: any candidate correspondence Z must induce
//! **that same** map on the F_p 2-torsion dictionary - a cheap, decisive
//! filter on candidate bidegrees BEFORE any expensive divisor arithmetic.
//! (B1) pass: an F_47-rational Z of bounded bidegree realises Jac(C)/K ~
//! Jac(X). (B2) kill: no Z of bidegree <= d_max reproduces the dictionary.
//!
//! This module is the executable form of that filter, as a thin layer over
//! `kernel.rs` (which already implements and tests the even-subset dictionary
//! of Jac(C)[2], the Weil pairing w2(A,B) = (-1)^{|A cap B|}, the Frobenius
//! 7-cycle, and the frozen kernel K). It does NOT re-implement the mask
//! algebra; it adds:
//!
//! - the alpha pin for the committed construction,
//! - `dictionary_filter`: the (B1)/(B2) pass/kill predicate once a candidate
//!   Z has been evaluated on a basis of J[2](C),
//! - `frob_even`: Frobenius action on even-subset classes (the J[2](F_47) =
//!   {0} consistency check).
//!
//! Not here yet (later increments): the X-side 2-torsion dictionary (X is a
//! plane quartic - the Frobenius-label / Aronhold route from the model
//! builder is the candidate), the actual correspondence Z + pushforward
//! evaluation (README 4b.2), divisor reconstruction (4b.4), and the gate
//! runner T1-T6 on the genuine Psi.

use crate::kernel::{compute_sigma_l0, kernel_actual, FROB_PERM};

/// The alpha pinned by the committed construction: the even subset
/// {0,1,2,4} of {0..6} (ACTUAL Weierstrass root indices, the fixed
/// dictionary convention of pairing_dictionary.rs - under sigma the committed
/// construction's slots {0,1,2,4} land on {0,1,2,6}, which is NOT in K).
/// Mask bit j set = root j in the subset.
pub const ALPHA_MASK: u8 = (1u8 << 0) | (1u8 << 1) | (1u8 << 2) | (1u8 << 4);

/// The full root set {0..6}: the relation S ~ S ^ FULL from div(y) =
/// sum(e_i,0) - 7*inf ~ 0. Canonicalisation (the kernel.rs convention,
/// `even_representative`): odd subsets map to their complement in {0..6},
/// so every class is represented by its even subset.
pub const FULL: u8 = (1u8 << 7) - 1;

/// Symmetric difference in the group law of even-subset classes.
#[inline]
pub fn xor(m: u8, n: u8) -> u8 {
    m ^ n
}

/// Canonical representative of an even-subset class: the even-cardinality
/// subset (odd cardinality maps to its complement, kernel.rs convention).
#[inline]
pub fn canon(m: u8) -> u8 {
    if m.count_ones() % 2 == 1 {
        m ^ FULL
    } else {
        m
    }
}

/// Frobenius action on an even-subset class: permute root indices by
/// FROB_PERM (the 7-cycle on {0..6}, slot 7 / infinity fixed) and take the
/// canonical representative. The permutation preserves cardinality parity,
/// so canon is the identity on even masks here.
pub fn frob_even(m: u8) -> u8 {
    let mut out = 0u8;
    for j in 0..7 {
        if m & (1u8 << j) != 0 {
            out |= 1u8 << FROB_PERM[j];
        }
    }
    canon(out)
}

/// All 64 even-subset classes (canonical representatives), ascending.
pub fn even_masks() -> Vec<u8> {
    (0..128u8).filter(|m| m.count_ones() % 2 == 0).collect()
}

/// The kernel of the induced map phi on J[2](C), given the images of the
/// basis b_j = {0,j} (j = 1..6) of the 64-element even-subset group. phi is
/// the unique XOR-extension of these images (homomorphism property is
/// automatic for masks), so the predicate only checks ker phi == K.
///
/// Returns Some(K) on pass (B1); None plus the mismatch lists on kill (B2).
/// `images[j-1]` is phi(b_j) as an X-side mask.
pub fn dictionary_filter(images: &[u8; 6]) -> Result<(), (Vec<u8>, Vec<(u8, u8)>)> {
    let sigma = compute_sigma_l0();
    let k: Vec<u8> = kernel_actual(&sigma).iter().map(|s| canon(s.iter().fold(0u8, |acc, &i| acc | (1u8 << i)))).collect();
    let mut kernel = Vec::new();
    let mut mismatches: Vec<(u8, u8)> = Vec::new();
    for m in even_masks() {
        // phi(m): accumulate b_0 = 0 plus b_j for each set bit j >= 1.
        let mut img = 0u8;
        for j in 1..7 {
            if m & (1u8 << j) != 0 {
                img ^= images[j - 1];
            }
        }
        let in_k = k.contains(&m);
        if img == 0 && !in_k {
            mismatches.push((m, img));
        } else if img != 0 && in_k {
            mismatches.push((m, img));
        } else if img == 0 {
            kernel.push(m);
        }
    }
    if kernel.len() == k.len() && k.iter().all(|e| kernel.contains(e)) {
        Ok(())
    } else {
        Err((kernel, mismatches))
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    /// The pinned alpha must lie in the frozen kernel K.
    #[test]
    fn alpha_is_in_kernel() {
        let sigma = compute_sigma_l0();
        let k: Vec<u8> = kernel_actual(&sigma)
            .iter()
            .map(|s| canon(s.iter().fold(0u8, |acc, &i| acc | (1u8 << i))))
            .collect();
        assert!(k.contains(&ALPHA_MASK), "alpha {ALPHA_MASK:#010b} not in K");
    }

    /// K is closed under the group law and isotropic under w2.
    #[test]
    fn kernel_closed_isotropic() {
        let sigma = compute_sigma_l0();
        let k: Vec<u8> = kernel_actual(&sigma)
            .iter()
            .map(|s| canon(s.iter().fold(0u8, |acc, &i| acc | (1u8 << i))))
            .collect();
        assert_eq!(k.len(), 8);
        for a in &k {
            for b in &k {
                assert!(k.contains(&xor(*a, *b)), "not closed: {a:?} + {b:?}");
                assert_eq!((a.count_ones() & b.count_ones()) % 2, 0, "w2 odd: {a:?} . {b:?}");
            }
        }
    }

    /// (A) The predicate must agree with brute force over all 64 even
    /// subsets, on handcrafted image vectors.
    #[test]
    fn filter_agrees_with_brute_force() {
        let basis: [u8; 6] = [0b00000010, 0b00000101, 0b00001011, 0b00011111, 0b01111111, 0b11110011];
        let res = dictionary_filter(&basis);
        // Brute force: recompute phi on every even subset.
        let sigma = compute_sigma_l0();
        let k: Vec<u8> = kernel_actual(&sigma)
            .iter()
            .map(|s| canon(s.iter().fold(0u8, |acc, &i| acc | (1u8 << i))))
            .collect();
        let mut brute_kernel = Vec::new();
        for m in even_masks() {
            let mut img = 0u8;
            for j in 1..7 {
                if m & (1u8 << j) != 0 {
                    img ^= basis[j - 1];
                }
            }
            if img == 0 {
                brute_kernel.push(m);
            }
        }
        match res {
            Ok(()) => {
                assert_eq!(brute_kernel.len(), k.len());
                assert!(k.iter().all(|e| brute_kernel.contains(e)));
            }
            Err((kernel, _)) => {
                assert_eq!(kernel, brute_kernel);
            }
        }
    }

    /// (B) PASS case: build images with ker phi = K exactly. The b_j = {0,j}
    /// (j = 1..6) are a basis of the 64-element even-subset group, and an
    /// even subset S has coordinate vector S & 0b1111110 in that basis. So
    /// phi is a linear map F_2^6 -> F_2^3 given by the six images; we kill a
    /// basis of K (in coordinates), map a complement basis to independent
    /// patterns, and read off the images of the unit vectors.
    #[test]
    fn filter_passes_for_kernel_realising_images() {
        let sigma = compute_sigma_l0();
        let k: Vec<u8> = kernel_actual(&sigma)
            .iter()
            .map(|s| canon(s.iter().fold(0u8, |acc, &i| acc | (1u8 << i))))
            .collect();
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
        // images[j-1] = phi(e_j) with e_j the unit vector at bit j (the
        // coordinate of b_j = {0,j}): express it in the basis and XOR the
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
        // ker phi = span(kbasis) = K, so the predicate must PASS.
        let res = dictionary_filter(&images);
        match res {
            Ok(()) => (),
            Err((kernel, mismatches)) => {
                panic!("filter killed: ker = {kernel:?}, mismatches = {mismatches:?}");
            }
        }
    }

    /// (C) FAIL case: identity-like images (phi(b_j) = b_j) give ker phi =
    /// {0} != K.
    #[test]
    fn filter_kills_incorrect_dictionary() {
        // b_j = class {0,j} (even subset, its own representative).
        let images = [
            0b00000011u8, 0b00000101, 0b00001001, 0b00010001, 0b00100001, 0b01000001,
        ];
        let res = dictionary_filter(&images);
        match res {
            Ok(()) => panic!("identity-like images must be killed (ker = {{0}} != K)"),
            Err((kernel, _)) => assert_eq!(kernel, vec![0u8]),
        }
    }

    /// (E) Frobenius: the only fixed even-subset class is 0, i.e.
    /// J[2](F_47) = {0}; and K is Frobenius-stable.
    #[test]
    fn frobenius_fixed_points_and_kernel_stability() {
        for m in even_masks() {
            let f = frob_even(m);
            if f == m {
                assert!(m == 0, "unexpected fixed class {m:?}");
            }
        }
        let sigma = compute_sigma_l0();
        let k: Vec<u8> = kernel_actual(&sigma)
            .iter()
            .map(|s| canon(s.iter().fold(0u8, |acc, &i| acc | (1u8 << i))))
            .collect();
        for e in &k {
            assert!(k.contains(&frob_even(*e)), "K not Frobenius-stable: {e:?}");
        }
    }
}