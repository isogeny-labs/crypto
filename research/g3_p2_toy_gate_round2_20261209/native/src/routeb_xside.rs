//! X-side 2-torsion dictionary for the frozen p = 47 instance: the target
//! side of the THEORY.md §3 filter ("any candidate correspondence Z must
//! induce that same map on the F_p 2-torsion dictionary"), in the notation
//! of Donagi-Livne §5 (the hyperelliptic genus-3 case, which our instance
//! realises: C is hyperelliptic, y^2 = septic, 8 branch points).
//!
//! Port-not-reinvent: the Frobenius label action comes from theta.rs
//! (`frobenius_label_action`, recovered from the theta squares by fourth-power
//! matching, unique; affine over F_2^6), NOT recomputed here. This module
//! supplies the dictionary structure and the frozen-count cross-checks:
//!
//! - The 64 theta characteristics of X form a torsor over J(X)[2] ≅ (Z/2)^6;
//!   fixing the base characteristic ZC = ((0,0,0),(0,0,0)), the map
//!   c |-> class of (c - ZC) is a bijection. Characteristics are 6-bit
//!   vectors ((a,b), a,b in F_2^3) with Arf invariant q(c) = a.b mod 2
//!   (even q=0: 36; odd q=1: 28, the bitangents).
//! - The label action is affine, apply(c) = h + sum_{k: v_k = 1} cols[k];
//!   its linear part G acts on J(X)[2] classes LINEARLY (the h cancels in
//!   the base-point difference): Frobenius(u) = G.u for u in J(X)[2].
//!
//! PREDICTIONS (pinned in the 16:33Z direction entry, verified by tests):
//! - (P1) ker(G - I) = {0} over F_2  <==>  J(X)[2](F_47) = {0}, consistent
//!   with #J(X)(F_47) = 90523 odd; det(G - I) = 1 over F_2.
//! - (P2) charpoly_G mod 2 = x^6 + x^5 + x^4 + x^3 + x^2 + x + 1, the mod-2
//!   reduction of the characteristic polynomial of Frobenius on J(X), which
//!   the frozen counts [41, 2267, 103469] determine via Newton's identities:
//!   L(T) = 1 - 7T + 53T^2 - 375T^3 + 2491T^4 - 15463T^5 + 103823T^6
//!   (all coefficients odd).
//! - (P3) G^7 = I with order exactly 7 (eigenvalues = 7th roots of unity
//!   except 1; no fixed vectors by P1).
//! - (P4) parity preservation q(apply(c)) = q(c) on all 64 characteristics.
#![allow(dead_code)] // scaffolding for the Z construction; consumers land next

use crate::tables::{formulas_dir, load, ThetaTables};
use crate::theta::{even_chars, frobenius_label_action, theta_squares, Char, LabelAction};
use crate::tower::{El, Tower};
use std::sync::OnceLock;

/// The 64 theta characteristics: all ((a,b), a,b in F_2^3), in the same lex
/// order as even_chars() (a ascending, then b ascending over 3-bit vectors).
pub fn all_chars() -> Vec<Char> {
    let mut out = Vec::new();
    for a in 0..8u64 {
        let av = [(a >> 2) as usize, ((a >> 1) & 1) as usize, (a & 1) as usize];
        for b in 0..8u64 {
            let bv = [(b >> 2) as usize, ((b >> 1) & 1) as usize, (b & 1) as usize];
            out.push((av, bv));
        }
    }
    out
}

/// Arf invariant q(c) = a.b mod 2 (0 = even characteristic, 1 = odd / bitangent).
pub fn arf(c: &Char) -> usize {
    (c.0[0] * c.1[0] + c.0[1] * c.1[1] + c.0[2] * c.1[2]) % 2
}

/// 6-bit mask encoding: mask = a0*2^5 + a1*2^4 + a2*2^3 + b0*2^2 + b1*2 + b2.
pub fn char_to_mask(c: &Char) -> u8 {
    let v = [c.0[0], c.0[1], c.0[2], c.1[0], c.1[1], c.1[2]];
    (v[0] as u8) << 5
        | (v[1] as u8) << 4
        | (v[2] as u8) << 3
        | (v[3] as u8) << 2
        | (v[4] as u8) << 1
        | (v[5] as u8)
}

pub fn mask_to_char(m: u8) -> Char {
    let v = [
        (m >> 5) & 1,
        (m >> 4) & 1,
        (m >> 3) & 1,
        (m >> 2) & 1,
        (m >> 1) & 1,
        m & 1,
    ];
    ([v[0] as usize, v[1] as usize, v[2] as usize], [v[3] as usize, v[4] as usize, v[5] as usize])
}

/// Characteristic addition (tensor product of the corresponding line bundles,
/// up to the base-point convention) = XOR of the 6-bit masks.
pub fn cadd(x: &Char, y: &Char) -> Char {
    let u = char_to_mask(x);
    let v = char_to_mask(y);
    mask_to_char(u ^ v)
}

/// The linear part G of the affine label action: apply(c) = h + G.v(c) with
/// G[i][k] = cols[k][i] (cols[k] is the image-of-basis-column vector).
pub fn frobenius_linear(act: &LabelAction) -> [[u8; 6]; 6] {
    let mut g = [[0u8; 6]; 6];
    for k in 0..6 {
        for i in 0..6 {
            g[i][k] = act.cols[k][i] as u8;
        }
    }
    g
}

pub fn apply_linear(g: &[[u8; 6]; 6], v: [u8; 6]) -> [u8; 6] {
    let mut out = [0u8; 6];
    for i in 0..6 {
        let mut s = 0u8;
        for k in 0..6 {
            s ^= g[i][k] & v[k];
        }
        out[i] = s;
    }
    out
}

/// Integer determinant of a square 0/1-ish integer matrix (for the charpoly
/// via principal minors). Bareiss fraction-free elimination, any size.
fn det_int(m: &[Vec<i64>]) -> i64 {
    let n = m.len();
    if n == 0 {
        return 1;
    }
    let mut a: Vec<Vec<i64>> = m.to_vec();
    let mut prev = 1i64;
    let mut sign = 1i64;
    for k in 0..n {
        if a[k][k] == 0 {
            // swap with a lower row having nonzero pivot
            let mut swap_row = None;
            for r in (k + 1)..n {
                if a[r][k] != 0 {
                    swap_row = Some(r);
                    break;
                }
            }
            let Some(r) = swap_row else {
                return 0;
            };
            a.swap(k, r);
            sign = -sign;
        }
        for i in (k + 1)..n {
            for j in (k + 1)..n {
                let num = a[i][j] * a[k][k] - a[i][k] * a[k][j];
                assert_eq!(num % prev, 0, "Bareiss divisibility");
                a[i][j] = num / prev;
            }
        }
        prev = a[k][k];
    }
    sign * a[n - 1][n - 1]
}

/// Characteristic polynomial coefficients (ascending) of a 0/1 matrix mod 2.
/// det(xI - M) = sum_k (-1)^k * sigma_k(M) * x^{6-k}, where sigma_k(M) is
/// the sum of the k x k principal minors of M (integer-valued; the k-th
/// coefficient of the integer charpoly). Reduction mod 2 is then exact.
pub fn charpoly_mod2(m: &[[u8; 6]; 6]) -> [u8; 7] {
    let mut out = [0u8; 7];
    for k in 0..=6 {
        let mut sigma = 0i64;
        // iterate over k-subsets of {0..5} via 6-bit masks
        for mask in 0..64u8 {
            let subset: Vec<usize> = (0..6).filter(|&b| (mask >> b) & 1 != 0).collect();
            if subset.len() != k {
                continue;
            }
            let d: Vec<Vec<i64>> = (0..k)
                .map(|i| {
                    (0..k)
                        .map(|j| m[subset[i]][subset[j]] as i64)
                        .collect()
                })
                .collect();
            sigma += det_int(&d);
        }
        let sign = if k % 2 == 0 { 1 } else { -1 };
        out[6 - k] = ((((sign * sigma) % 2) + 2) % 2) as u8;
    }
    out
}

/// The L-polynomial coefficients (ascending, integer) of a genus-3 curve from
/// the point counts #X(F_q), #X(F_q^2), #X(F_q^3) (q = 47): sum alpha =
/// q + 1 - #X(F_q) etc., then Newton's identities, then the functional
/// equation a_{6-k} = a_k * q^(k-3).
pub fn lpoly_from_counts(q: i64, counts: [u64; 3]) -> [i64; 7] {
    let p1 = q + 1 - counts[0] as i64;
    let p2 = q * q + 1 - counts[1] as i64;
    let p3 = q * q * q + 1 - counts[2] as i64;
    // Newton: e1 = p1; e2 = (e1 p1 - p2)/2; e3 = (p3 - e1 p2 + e2 p1)/3.
    let e1 = p1;
    let e2 = (e1 * p1 - p2) / 2;
    let e3 = (p3 - e1 * p2 + e2 * p1) / 3;
    // L(T) = 1 - e1 T + e2 T^2 - e3 T^3 + ...; functional equation:
    // a_{6-k} = a_k * q^(k-3).
    let mut a = [0i64; 7];
    a[0] = 1;
    a[1] = -e1;
    a[2] = e2;
    a[3] = -e3;
    for k in 4..7 {
        a[k] = a[6 - k] * q.pow((k - 3) as u32);
    }
    a
}

// ---------------------------------------------------------------------------
// Tests
// ---------------------------------------------------------------------------

#[cfg(test)]
mod tests {
    use super::*;
    use crate::roots::es_values;

    fn tables() -> &'static ThetaTables {
        static TB: OnceLock<ThetaTables> = OnceLock::new();
        TB.get_or_init(|| load(&formulas_dir()).expect("load tables"))
    }

    fn context() -> (Tower, Vec<crate::theta::ThetaSquare>, LabelAction) {
        let t = Tower::new();
        let sq = theta_squares(&t, tables(), &es_values(&t, 4));
        let act = frobenius_label_action(&t, &sq).expect("label action not unique");
        (t, sq, act)
    }

    /// (A) Dictionary structure: 64 characteristics, 36 even / 28 odd, mask
    /// encoding is a group isomorphism (XOR = characteristic addition), and
    /// the Arf invariant is the quadratic form a.b.
    #[test]
    fn dictionary_structure() {
        let chars = all_chars();
        assert_eq!(chars.len(), 64);
        let even = chars.iter().filter(|c| arf(c) == 0).count();
        assert_eq!(even, 36, "36 even characteristics");
        assert_eq!(chars.iter().filter(|c| arf(c) == 1).count(), 28);
        // Mask round-trip.
        for c in &chars {
            assert_eq!(mask_to_char(char_to_mask(c)), *c);
        }
        // XOR = characteristic addition on all pairs.
        for a in &chars {
            for b in &chars {
                let sum = cadd(a, b);
                assert_eq!(char_to_mask(&sum), char_to_mask(a) ^ char_to_mask(b));
            }
        }
        // Arf is a quadratic form: q(x+y) = q(x) + q(y) + (x.0.y.1 + y.0.x.1),
        // over ALL 64 x 64 pairs. (NOTE: the even characteristics do NOT form
        // a subgroup - two even characteristics can sum to an odd one - so
        // there is no "even sum is even" shortcut here.)
        for x in &chars {
            for y in &chars {
                let s = cadd(x, y);
                let cross =
                    (x.0[0] * y.1[0] + x.0[1] * y.1[1] + x.0[2] * y.1[2]
                        + y.0[0] * x.1[0] + y.0[1] * x.1[1] + y.0[2] * x.1[2])
                        % 2;
                assert_eq!(arf(&s), (arf(x) + arf(y) + cross) % 2, "Arf quadratic form");
            }
        }
    }

    /// (B) P1 + P3: the Frobenius linear part G has ker(G - I) = {0} over
    /// F_2 (J(X)[2](F_47) = {0}, consistent with #J = 90523 odd), det(G - I)
    /// = 1, and G^7 = I with order exactly 7.
    #[test]
    fn frobenius_linear_part_p1_p3() {
        let (_t, _sq, act) = context();
        let g = frobenius_linear(&act);
        // ker(G - I) = {0} over F_2.
        for v in 0..64u8 {
            let vec = [
                (v >> 5) & 1,
                (v >> 4) & 1,
                (v >> 3) & 1,
                (v >> 2) & 1,
                (v >> 1) & 1,
                v & 1,
            ];
            let gv = apply_linear(&g, vec);
            let fixed = (0..6).all(|i| gv[i] == vec[i]);
            if fixed {
                assert_eq!(v, 0, "G must have no nonzero fixed vector (P1)");
            }
        }
        // det(G - I) = 1 over F_2 (integer determinant of the 0/1 matrix,
        // then mod 2).
        let d: Vec<Vec<i64>> = (0..6)
            .map(|i| {
                (0..6)
                    .map(|j| {
                        if i == j {
                            (1 - g[i][j] as i64) as i64
                        } else {
                            -(g[i][j] as i64)
                        }
                    })
                    .collect()
            })
            .collect();
        let det = det_int(&d);
        assert_eq!(det % 2, 1, "det(G - I) odd (P1)");
        // G^7 = I, order exactly 7 (P3).
        let mut id = [[0u8; 6]; 6];
        for i in 0..6 {
            id[i][i] = 1;
        }
        let mut acc = id;
        let mut powers: Vec<[[u8; 6]; 6]> = Vec::new();
        for _k in 1..=7 {
            acc = matmul_mod2(&acc, &g);
            powers.push(acc);
        }
        assert_eq!(acc, id, "G^7 = I (P3)");
        for k in 1..7 {
            assert_ne!(powers[k - 1], id, "G^k != I for k < 7 (order exactly 7)");
        }
    }

    fn matmul_mod2(a: &[[u8; 6]; 6], b: &[[u8; 6]; 6]) -> [[u8; 6]; 6] {
        let mut out = [[0u8; 6]; 6];
        for i in 0..6 {
            for j in 0..6 {
                let mut s = 0u8;
                for k in 0..6 {
                    s ^= a[i][k] & b[k][j];
                }
                out[i][j] = s;
            }
        }
        out
    }

    /// (C) P2: charpoly_G mod 2 = x^6 + x^5 + x^4 + x^3 + x^2 + x + 1, and
    /// this equals the mod-2 reduction of the L-polynomial determined by the
    /// frozen counts [41, 2267, 103469] via Newton's identities (recomputed
    /// here, not hardcoded).
    #[test]
    fn charpoly_matches_frozen_counts_p2() {
        let (_t, _sq, act) = context();
        let g = frobenius_linear(&act);
        let cp = charpoly_mod2(&g);
        // x^6 + ... + x + 1 mod 2, ascending coefficients.
        assert_eq!(cp, [1, 1, 1, 1, 1, 1, 1], "charpoly_G = (x^7+1)/(x+1) mod 2");
        // Independent cross-check: L(T) from the frozen counts.
        let l = lpoly_from_counts(47, [41, 2267, 103469]);
        assert_eq!(
            l,
            [1, -7, 53, -375, 2491, -15463, 103823],
            "L-polynomial from frozen counts"
        );
        let l_mod2: [u8; 7] = std::array::from_fn(|k| (((l[k] % 2) + 2) % 2) as u8);
        assert_eq!(l_mod2, cp, "charpoly_G = L mod 2 (all coefficients odd)");
        // L(1) = #J(X)(F_47) = 90523, odd: det(Phi - I) odd.
        let l1: i64 = l.iter().sum();
        assert_eq!(l1, 90523, "L(1) = #J(X)(F_47)");
        assert_eq!(l1 % 2, 1, "odd Jacobian order (P1 consistency)");
    }

    /// (D) P4: the affine label action preserves theta parity on all 64
    /// characteristics (Frobenius maps even characteristics to even, odd to
    /// odd; the affine extension is the canonical one).
    #[test]
    fn parity_preservation_p4() {
        let (_t, _sq, act) = context();
        for c in &all_chars() {
            let gc = act.apply(c);
            assert_eq!(arf(&gc), arf(c), "parity preserved under the label action");
        }
    }

    /// (E) Entrywise pin of the concrete G for the Lean target Xside.lean:
    /// the native-side cross-check of the Lean pin (G[i][k] = cols[k][i]
    /// from frobenius_label_action; extracted 2026-12-18T16:57Z).
    #[test]
    fn frobenius_linear_entries_pinned() {
        let (_t, _sq, act) = context();
        let g = frobenius_linear(&act);
        let pinned: [[u8; 6]; 6] = [
            [0, 1, 1, 0, 0, 0],
            [0, 0, 1, 0, 0, 0],
            [1, 0, 0, 0, 0, 0],
            [0, 0, 0, 0, 1, 0],
            [0, 0, 0, 0, 1, 1],
            [0, 0, 0, 1, 0, 0],
        ];
        assert_eq!(g, pinned, "G entries pinned for Xside.lean");
    }
}