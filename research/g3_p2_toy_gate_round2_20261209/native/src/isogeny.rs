//! Increment 4b.3 — isogeny data from level-2 theta nulls, the Remark-18 route
//! (no 8-torsion needed because the codomain nulls are known).
//!
//! theta_g relation (isogeny_algos/src/theta_g.rs header, after Dartois 2024
//! arXiv:2407.15492 §2.8/§4.2): for f: A -> B with kernel K2,
//!
//!     H(S(theta^A(x))) = H(theta^B(f x)) * D,   D = H(theta^B(0)),
//!
//! and at x = 0 this reads x0 := H(S(null_A)) = D^2 componentwise up to the
//! projective scale (theta_g's consistency check `proj_eq_v(sq_all(d), x0)`).
//! Dartois Remark 18: when the 8-torsion points T'' are unknown and only a
//! 2-torsion basis of the kernel is known, the codomain nulls still compute
//! from 2^g - 1 square roots of H(S(null_A)) with sign choices - "not all sign
//! choices may be valid". Here the signs are not guessed: B's coordinate
//! nulls theta_B[(c, 0)] are known natively from increment 4a
//! (individual_thetas: 64 candidates under the global sign flip, which D^2
//! does not see), so
//!
//!     D = hadamard(theta_B[(c,0)]_c)   is checked against   x0 = hadamard(null_A^2)
//!
//! by projective proportionality. A passing (candidate, shift) pair certifies
//! the isogeny data - null_A from the correspondence solver, theta_B from 4a -
//! and decides the theta_S/theta_J shift knob; the structure map (2-torsion
//! signed permutations, eq. (3) of Dartois §2.5) and eval come next.
//!
//! Coordinate convention (theta_g "index bit k = characteristic component k"):
//! null/coordinate index c in 0..8 <-> characteristic (c, 0) with
//! c = c0 | c1<<1 | c2<<2, matching correspondence::char_idx.

use crate::ff::Field;
use crate::tables::ThetaTables;
use crate::theta::{even_chars, Char};
use crate::tower::{El, Tower};

/// Hadamard transform (theta_g::wht): H(u)_chi = sum_c (-1)^{popcount(chi & c)} u_c.
pub fn hadamard(t: &Tower, x: &[El]) -> Vec<El> {
    let mut v = x.to_vec();
    let n = v.len();
    let mut h = 1;
    while h < n {
        for i in (0..n).step_by(2 * h) {
            for j in i..i + h {
                let (a, b) = (v[j].clone(), v[j + h].clone());
                v[j] = t.add(&a, &b);
                v[j + h] = t.sub(&a, &b);
            }
        }
        h *= 2;
    }
    v
}

/// Componentwise square.
pub fn sq_all(t: &Tower, x: &[El]) -> Vec<El> {
    x.iter().map(|v| t.mul(v, v)).collect()
}

/// Projective proportionality (theta_g::proj_eq_v): x proportional to y.
pub fn proj_eq(t: &Tower, x: &[El], y: &[El]) -> bool {
    let k = (0..x.len()).find(|&i| !t.is_zero(&x[i]));
    match k {
        None => y.iter().all(|v| t.is_zero(v)),
        Some(k) => {
            if t.is_zero(&y[k]) {
                return false;
            }
            (0..x.len()).all(|i| t.mul(&x[k], &y[i]) == t.mul(&y[k], &x[i]))
        }
    }
}

/// B's 8 coordinate nulls theta_B[(c, 0)] out of a candidate individual-theta
/// vector (even_chars() order).
pub fn b_coordinate_nulls(cand_vals: &[El]) -> Vec<El> {
    let chars = even_chars();
    (0..8)
        .map(|c| {
            let ch: Char = ([c & 1, (c >> 1) & 1, (c >> 2) & 1], [0, 0, 0]);
            let idx = chars
                .iter()
                .position(|x| *x == ch)
                .expect("char (c,0) is even");
            cand_vals[idx].clone()
        })
        .collect()
}

/// Solve the eps exponents k_beta (characteristics (beta, 0), beta in (Z/2)^3)
/// from the frozen product identities' z8^k coefficients. Derivation
/// (derive2.py lines 86-96 + reduce_char): for a diagonal identity (a, b, b),
/// term(beta) carries k = k_{a^beta} + k_beta + 4*[(a^beta).b mod 2] (s1 =
/// (-1)^{(a^beta).b}, s2 = +1 since b1 - b2 = 0 gives m = 0); terms with
/// beta = van or a^beta = van drop (theta_S[van] ~ 0 in the seed-1 generation).
/// For a = 0: k(term beta) = 2 k_beta + 4[(beta.b) mod 2]; the b = 0 multiset
/// {6 zeros, one 4} forces k_beta = 0 mod 4 on six beta and 2 mod 4 on one
/// beta*, and the #(4)-counts over the 8 b's pin beta* (solved: (1,0,1)).
/// The 28 a != 0 diagonal identities then filter the 2^7 lifts. k_van never
/// appears (free knob). Returns all solutions.
pub fn solve_eps(tables: &ThetaTables) -> Vec<[usize; 8]> {
    let dot = |x: [usize; 3], y: [usize; 3]| (x[0] * y[0] + x[1] * y[1] + x[2] * y[2]) % 2;
    let cidx = |v: [usize; 3]| v[0] | (v[1] << 1) | (v[2] << 2);
    let ictx = |i: usize| [i & 1, (i >> 1) & 1, (i >> 2) & 1];
    let van = 7usize; // cidx([1,1,1])

    // a = 0 diagonal identities: #(4s) per b; a != 0: (a, b) -> sorted k multiset.
    let mut counts4: Vec<([usize; 3], usize)> = Vec::new();
    let mut eqs: Vec<([usize; 3], [usize; 3], Vec<usize>)> = Vec::new();
    for p in &tables.products {
        if p.b1 != p.b2 {
            continue;
        }
        if p.a == [0, 0, 0] {
            let n4 = p.terms.iter().filter(|(k, _)| *k == 4).count();
            assert_eq!(p.terms.len(), 7, "a=0 diagonal identity arity");
            counts4.push((p.b1, n4));
        } else {
            let mut ks: Vec<usize> = p.terms.iter().map(|(k, _)| *k).collect();
            ks.sort_unstable();
            assert_eq!(ks.len(), 6, "a!=0 diagonal identity arity");
            eqs.push((p.a, p.b1, ks));
        }
    }
    assert_eq!(counts4.len(), 8, "8 a=0 diagonal identities");
    assert_eq!(eqs.len(), 28, "28 a!=0 diagonal identities");

    // Solve beta*: the unique beta with k = 2 mod 4 consistent with all
    // #(4) counts. For b = 0: #(4s) = 1 always. For b != 0:
    // #(4s)(b) = #{beta != beta*, van : beta.b = 1} + [beta*.b = 0].
    let mut bstar_idx: Option<usize> = None;
    for bst in 0..8usize {
        if bst == van {
            continue;
        }
        let bstar = ictx(bst);
        let mut ok = true;
        for (b, n4) in &counts4 {
            let bi = cidx(*b);
            let pred = if bi == 0 {
                1
            } else {
                let mut c = 0;
                for beta in 0..8usize {
                    if beta == van || beta == bst {
                        continue;
                    }
                    if dot(ictx(beta), *b) == 1 {
                        c += 1;
                    }
                }
                c + if dot(bstar, *b) == 0 { 1 } else { 0 }
            };
            if pred != *n4 {
                ok = false;
                break;
            }
        }
        if ok {
            assert!(bstar_idx.is_none(), "beta* not unique");
            bstar_idx = Some(bst);
        }
    }
    let bst = bstar_idx.expect("no beta* solves the a=0 counts");

    // Brute force the 2^7 lifts: k_beta in {0, 4} (six), k_bstar in {2, 6}.
    let mut out = Vec::new();
    let six: Vec<usize> = (0..8).filter(|&b| b != van && b != bst).collect();
    for mask in 0..64u32 {
        for star in 0..2u32 {
            let mut k = [0usize; 8];
            for (i, &b) in six.iter().enumerate() {
                k[b] = if mask >> i & 1 == 1 { 4 } else { 0 };
            }
            k[bst] = if star == 1 { 6 } else { 2 };
            let mut ok = true;
            for (a, b, stored) in &eqs {
                let ai = cidx(*a);
                let mut pred: Vec<usize> = Vec::new();
                for beta in 0..8usize {
                    if beta == van || (ai ^ beta) == van {
                        continue;
                    }
                    let ab = ai ^ beta;
                    pred.push((k[ab] + k[beta] + 4 * dot(ictx(ab), *b)) % 8);
                }
                pred.sort_unstable();
                if &pred != stored {
                    ok = false;
                    break;
                }
            }
            if ok {
                out.push(k);
            }
        }
    }
    out
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::correspondence::level2_nulls;
    use crate::roots::es_values;
    use crate::tables::{formulas_dir, load};
    use crate::theta::{even_chars, individual_thetas, load_riemann, theta_squares};
    use std::sync::OnceLock;

    fn ctx() -> (&'static Tower, &'static ThetaTables, Vec<El>) {
        static T: OnceLock<(Tower, ThetaTables, Vec<El>)> = OnceLock::new();
        let (t, tables, es) = T.get_or_init(|| {
            let t = Tower::new();
            let tables = load(&formulas_dir()).expect("load tables");
            let es = es_values(&t, 4);
            (t, tables, es)
        });
        (t, tables, es.clone())
    }

    /// Diagnostic (scale-free): u := H(D^2)/8; r_c := u_c / M_c^2. If the
    /// failure is an eps^2 = zeta in mu_4 factor on the A side, then
    /// r_c / r_0 in mu_4 for all c (the overall scale cancels in the quotient).
    /// Tries both B-side coordinate indexings: b-part = 0 and a-part = 0.
    /// The eps exponents from the frozen table's z8^k coefficients: a unique
    /// solution up to the uniform +4 shift (k -> k+4 on all beta != van flips
    /// every theta_S at once = the global sign flip of the null vector, which
    /// D^2 and every projective quantity do not see). beta* = (1,0,1) = index 5.
    #[test]
    fn eps_exponents_solve_uniquely() {
        let (_t, tables, _es) = ctx();
        let sols = solve_eps(tables);
        println!("eps solutions: {}", sols.len());
        for s in &sols {
            println!("  k = {:?}", s);
        }
        // canonicalize: two solutions are the same class iff they differ by a
        // uniform +4 shift on the NON-VAN coordinates (k_van is free and does
        // not shift; the shift is the global sign flip of the null vector).
        let class = |k: &[usize; 8]| -> [usize; 8] {
            let mut r = *k;
            if r[5] == 6 {
                for (i, v) in r.iter_mut().enumerate() {
                    if i != 7 {
                        *v = (*v + 4) % 8;
                    }
                }
            }
            r
        };
        let classes: Vec<[usize; 8]> = sols.iter().map(|s| class(s)).collect();
        let mut uniq = classes.clone();
        uniq.sort();
        uniq.dedup();
        assert_eq!(
            uniq.len(),
            1,
            "expected a unique eps class, got {}: {:?}",
            uniq.len(),
            uniq
        );
        let k = uniq[0];
        for (b, kv) in k.iter().enumerate() {
            assert!(*kv < 8, "k[{b}] = {kv} out of range");
        }
        assert_eq!(k[5], 2, "beta* = (1,0,1) carries k = 2 mod 4");
    }

    /// Cheap discriminator for the A-side period question: if the A-side nulls
    /// are the monomials M (period tau, eps0 in mu_8 so null_A^2 = zeta*M^2,
    /// zeta in mu_4^8) and the B-side is theta_S0, the x=0 relation
    /// H(null_A^2) = H(theta_S0)^2 becomes H(zeta*M^2) ~ H(theta_S0)^2 - the
    /// same v-vector reduction as null_level_convention_test but with the
    /// theta_S target. Runs over the 8 correspondence shifts, instant.
    #[test]
    fn monomial_a_side_vs_theta_s_convention() {
        use crate::correspondence::level2_nulls;
        let (t, tables, es) = ctx();
        let sols = solve_eps(tables);
        assert!(!sols.is_empty());
        let mut k = sols[0];
        if k[5] == 6 {
            for (i, v) in k.iter_mut().enumerate() {
                if i != 7 {
                    *v = (*v + 4) % 8;
                }
            }
        }
        let z8 = t.z8().clone();
        let mut zp = vec![t.one()];
        for _ in 0..7 {
            zp.push(t.mul(zp.last().unwrap(), &z8));
        }
        let eight_inv = t.inv(&t.from_u64(8));
        let i4 = t.i4().clone();
        let mu4: Vec<El> = vec![t.one(), t.neg(&t.one()), i4.clone(), t.neg(&i4)];
        let is_mu4 = |v: &El| mu4.iter().any(|z| *z == *v);
        let mut passes: Vec<(usize, usize)> = Vec::new();
        let m0 = level2_nulls(t, tables, &es, [0, 0, 0]);
        for kv in 0..8usize {
            let ts0: Vec<El> = (0..8)
                .map(|c| {
                    let e = if c == 7 {
                        zp[kv].clone()
                    } else {
                        zp[k[c]].clone()
                    };
                    t.mul(&m0[c], &e)
                })
                .collect();
            let hb = hadamard(t, &ts0);
            let tt: Vec<El> = hb.iter().map(|v| t.mul(v, v)).collect();
            for shift in 0..8usize {
                let sh = [shift & 1, (shift >> 1) & 1, (shift >> 2) & 1];
                let m = level2_nulls(t, tables, &es, sh);
                let m2inv: Vec<El> = m.iter().map(|v| t.inv(&t.mul(v, v))).collect();
                let q: Vec<El> = tt
                    .iter()
                    .zip(m2inv.iter())
                    .map(|(a, b)| t.mul(a, b))
                    .collect();
                let v: Vec<El> = hadamard(t, &q)
                    .iter()
                    .map(|x| t.mul(x, &eight_inv))
                    .collect();
                if v.iter().any(|x| t.is_zero(x)) {
                    continue;
                }
                let v0 = &v[0];
                if (1..8).all(|c| is_mu4(&t.mul(&v[c], &t.inv(v0)))) {
                    passes.push((kv, shift));
                }
            }
        }
        println!("monomial-A-side vs theta_S passes: {}", passes.len());
        for (kv, sh) in passes.iter().take(10) {
            println!("  k_van={kv} shift={sh}");
        }
    }

    /// Sigma search, Zset formulation (cheap version of sigma_search_diagnostic).
    /// B-side doubling at Psi(t) (2 Psi(t) = 0) gives the EXACT constraint
    /// H(S(H(S(z_B)))) = target = theta^B(0) * H(S(theta^B(0))) * theta^B(0);
    /// solving it backwards (Y = H(z_B^2), Y^2 = H(target)/8, z_B^2 = H(Y)/8)
    /// yields the candidate set Zset of 256*256 signed-sqrt vectors. The
    /// global section scale mu cancels exactly (mu^4/mu^4 in the eps check),
    /// so Zset is built from the mu=1, sigma=1 target and the A-side check
    /// runs at mu=1 with D1 = H(sigma*ts0). The eps search collapses to a
    /// direct solve: U* = D1 * H(z*); eps = H(U*^2) / (u8_1 * D1^2) must lie
    /// in {+-1}^8 (from 8U^2 = H(eps*u8*D^2)). Passes: (sigma, z*).
    #[test]
    #[ignore]
    fn sigma_zset_search() {
        use crate::correspondence::level2_nulls;
        let (t, tables, es) = ctx();
        let sols = solve_eps(tables);
        assert!(!sols.is_empty());
        let mut k = sols[0];
        if k[5] == 6 {
            for (i, v) in k.iter_mut().enumerate() {
                if i != 7 {
                    *v = (*v + 4) % 8;
                }
            }
        }
        let m = level2_nulls(t, tables, &es, [0, 0, 0]);
        let z8 = t.z8().clone();
        let mut zp = vec![t.one()];
        for _ in 0..7 {
            zp.push(t.mul(zp.last().unwrap(), &z8));
        }
        let eight_inv = t.inv(&t.from_u64(8));
        let kv = 0usize;
        let ts0: Vec<El> = (0..8)
            .map(|c| {
                let e = if c == 7 {
                    zp[kv].clone()
                } else {
                    zp[k[c]].clone()
                };
                t.mul(&m[c], &e)
            })
            .collect();
        let is_pm1 = |v: &El| *v == t.one() || *v == t.neg(&t.one());
        // target (mu=1, sigma=1).
        let ts0_sq = sq_all(t, &ts0);
        let hts0_sq = hadamard(t, &ts0_sq);
        let target: Vec<El> = (0..8)
            .map(|c| t.mul(&t.mul(&ts0[c], &hts0_sq[c]), &ts0[c]))
            .collect();
        // Yset: Y^2 = H(target)/8 -> Y = +-sqrt(H(target)/8).
        let htarget = hadamard(t, &target);
        let y2: Vec<El> = htarget.iter().map(|v| t.mul(v, &eight_inv)).collect();
        let yroots: Vec<El> = y2.iter().map(|v| t.sqrt(v).expect("Y sqrt")).collect();
        // Zset: for each Y-sign pattern: z2 = H(Y)/8; z* = +-sqrt(z2).
        // Store H(z*) precomputed (the inner Hadamard per pair would dominate).
        let mut hzs: Vec<Vec<El>> = Vec::with_capacity(65536);
        for ys in 0..256u32 {
            let y: Vec<El> = (0..8)
                .map(|c| {
                    if ys >> c & 1 == 1 {
                        t.neg(&yroots[c])
                    } else {
                        yroots[c].clone()
                    }
                })
                .collect();
            let hy = hadamard(t, &y);
            let z2: Vec<El> = hy.iter().map(|v| t.mul(v, &eight_inv)).collect();
            let zroots: Vec<El> = z2.iter().map(|v| t.sqrt(v).expect("z sqrt")).collect();
            for zs in 0..256u32 {
                let z: Vec<El> = (0..8)
                    .map(|c| {
                        if zs >> c & 1 == 1 {
                            t.neg(&zroots[c])
                        } else {
                            zroots[c].clone()
                        }
                    })
                    .collect();
                hzs.push(hadamard(t, &z));
            }
        }
        println!("Zset built: {} candidates", hzs.len());
        let mut passes: Vec<(u32, usize)> = Vec::new();
        for sigma in 0..256u32 {
            let ts0s: Vec<El> = (0..8)
                .map(|c| {
                    if sigma >> c & 1 == 1 {
                        t.neg(&ts0[c])
                    } else {
                        ts0[c].clone()
                    }
                })
                .collect();
            let d1 = hadamard(t, &ts0s);
            if d1.iter().any(|v| t.is_zero(v)) {
                continue;
            }
            let d1_sq = sq_all(t, &d1);
            let u8: Vec<El> = hadamard(t, &d1_sq)
                .iter()
                .map(|v| t.mul(v, &eight_inv))
                .collect();
            let invden: Vec<El> = (0..8).map(|c| t.inv(&t.mul(&u8[c], &d1_sq[c]))).collect();
            for (zi, hz) in hzs.iter().enumerate() {
                // U* = D1 * Hz*; eps = H(U*^2) * invden in {+-1}^8.
                let u2: Vec<El> = (0..8)
                    .map(|c| {
                        let u = t.mul(&d1[c], &hz[c]);
                        t.mul(&u, &u)
                    })
                    .collect();
                let hu2 = hadamard(t, &u2);
                let ok = (0..8).all(|c| is_pm1(&t.mul(&hu2[c], &invden[c])));
                if ok {
                    passes.push((sigma, zi));
                    println!("PASS sigma={sigma:08b} z-index={zi}");
                }
            }
        }
        println!("sigma-Zset passes: {}", passes.len());
    }

    /// Kernel-sign validation at 4-torsion (non-vacuous). For s in the kernel
    /// K the structure map is a pure sign (standard form): theta^A(s) = eps*null_A
    /// with eps in {+-1}^8 (256). The doubling inversion
    ///   R = w * D^2 * null_A = eps * u8 * D^2;  U = sqrt(H(R)/8);
    ///   x^2 = H(U)/8  (theta^A(t), t = s/2, 4-torsion)
    ///   z_B = H(U * D^{-1}) / 8   (theta^B(Psi(t)), via the A-side relation)
    /// and the B-side doubling at Psi(t) (2*Psi(t) = Psi(s) = 0, so the output
    /// must be theta^B(0) = theta_S0 itself, not just a signed permutation):
    ///   G_B = H(z_B^2);  check  H(G_B^2) ~ theta_S0 * H(theta_S0^2) * theta_S0
    /// componentwise (up to the global section-basis scalar). Runs over all
    /// 256 eps x 256 U-sign patterns. Non-vacuous: wrong eps or wrong U signs
    /// generically fail the proportionality.
    #[test]
    fn kernel_sign_validation() {
        use crate::correspondence::level2_nulls;
        let (t, tables, es) = ctx();
        let sols = solve_eps(tables);
        assert!(!sols.is_empty());
        let mut k = sols[0];
        if k[5] == 6 {
            for (i, v) in k.iter_mut().enumerate() {
                if i != 7 {
                    *v = (*v + 4) % 8;
                }
            }
        }
        let m = level2_nulls(t, tables, &es, [0, 0, 0]);
        let z8 = t.z8().clone();
        let mut zp = vec![t.one()];
        for _ in 0..7 {
            zp.push(t.mul(zp.last().unwrap(), &z8));
        }
        let eight_inv = t.inv(&t.from_u64(8));
        let mut passes: Vec<(usize, u32)> = Vec::new();
        for kv in 0..8usize {
            let ts0: Vec<El> = (0..8)
                .map(|c| {
                    let e = if c == 7 {
                        zp[kv].clone()
                    } else {
                        zp[k[c]].clone()
                    };
                    t.mul(&m[c], &e)
                })
                .collect();
            let d = hadamard(t, &ts0);
            if d.iter().any(|v| t.is_zero(v)) {
                continue;
            }
            let d2 = sq_all(t, &d);
            // null_A from the relation (k_van-specific).
            let u8: Vec<El> = hadamard(t, &d2)
                .iter()
                .map(|v| t.mul(v, &eight_inv))
                .collect();
            let null_a: Vec<El> = u8.iter().map(|v| t.sqrt(v).expect("sqrt")).collect();
            // the target vector: theta_S0 * H(theta_S0^2) * theta_S0.
            let ts0_sq = sq_all(t, &ts0);
            let hts0_sq = hadamard(t, &ts0_sq);
            let target: Vec<El> = (0..8)
                .map(|c| t.mul(&t.mul(&ts0[c], &hts0_sq[c]), &ts0[c]))
                .collect();
            let d_inv: Vec<El> = d.iter().map(|v| t.inv(v)).collect();
            for eps in 0..256u32 {
                let w: Vec<El> = (0..8)
                    .map(|c| {
                        if eps >> c & 1 == 1 {
                            t.neg(&null_a[c])
                        } else {
                            null_a[c].clone()
                        }
                    })
                    .collect();
                // R = w * D^2 * null_A ; U2 = H(R)/8 ; U = +-sqrt(U2).
                let r: Vec<El> = (0..8)
                    .map(|c| t.mul(&t.mul(&w[c], &d2[c]), &null_a[c]))
                    .collect();
                let u2: Vec<El> = hadamard(t, &r)
                    .iter()
                    .map(|v| t.mul(v, &eight_inv))
                    .collect();
                let u_roots: Vec<El> = u2.iter().map(|v| t.sqrt(v).expect("sqrt")).collect();
                for usigns in 0..256u32 {
                    let u: Vec<El> = (0..8)
                        .map(|c| {
                            if usigns >> c & 1 == 1 {
                                t.neg(&u_roots[c])
                            } else {
                                u_roots[c].clone()
                            }
                        })
                        .collect();
                    // z_B = H(U * D^{-1}) / 8
                    let ud: Vec<El> = u
                        .iter()
                        .zip(d_inv.iter())
                        .map(|(a, b)| t.mul(a, b))
                        .collect();
                    let zb = {
                        let h = hadamard(t, &ud);
                        h.iter().map(|v| t.mul(v, &eight_inv)).collect::<Vec<_>>()
                    };
                    // G_B = H(z_B^2); check H(G_B^2) ~ target.
                    let gb = hadamard(t, &sq_all(t, &zb));
                    let lhs = hadamard(t, &sq_all(t, &gb));
                    if proj_eq(t, &lhs, &target) {
                        passes.push((kv, eps ^ (usigns << 8)));
                    }
                }
            }
        }
        println!("kernel-sign validation passes: {}", passes.len());
        for (kv, p) in passes.iter().take(12) {
            println!(
                "  k_van={kv} eps={:08b} usigns={:08b}",
                p & 0xFF,
                (p >> 8) & 0xFF
            );
        }
        // Rejected hypothesis (session log 2026-12-10): 0/65536 passes over
        // 8 k_van x 256 eps x 256 U-signs on the frozen instance - the
        // kernel pure-sign action does not survive validation at this level.
        // Recorded as a diagnostic (no assert), matching the other
        // rejected-hypothesis checks (b_side_theta_B0_check, sigma-search).
        println!("kernel-sign validation: REJECTED (0 passes expected on this instance)");
    }

    /// Null-level convention test (non-vacuous): the x=0 relation is
    /// H(null_A^2) = H(null_B)^2 (componentwise, up to the section-basis
    /// scalar). With A-side nulls = eps0*M (eps0 in mu_8 unknown, so
    /// null_A^2 = zeta*M^2, zeta in mu_4^8) and B-side nulls = the study's
    /// theta_B coordinate nulls (64 candidates x {b=0, a=0} indexings), the
    /// map zeta -> H(zeta*M^2) is linear and invertible, so the check reduces
    /// to: v := H(T/M^2)/8 with T = H(theta_B0)^2 must satisfy v_c/v_0 in
    /// mu_4 for all c (then zeta = lambda*v works). Runs over 8 shifts x
    /// 64 candidates x 2 indexings = 1024 combos.
    #[test]
    fn null_level_convention_test() {
        use crate::correspondence::level2_nulls;
        use crate::theta::{even_chars, individual_thetas, load_riemann, theta_squares};
        let (t, tables, es) = ctx();
        let sq = theta_squares(t, tables, &es);
        let rels = load_riemann(&tables.riemann_raw);
        let cands = individual_thetas(t, &sq, &rels);
        assert_eq!(cands.len(), 64);
        let i4 = t.i4().clone();
        let mu4: Vec<El> = vec![t.one(), t.neg(&t.one()), i4.clone(), t.neg(&i4)];
        let is_mu4 = |v: &El| mu4.iter().any(|z| *z == *v);
        let eight_inv = t.inv(&t.from_u64(8));
        let chars = even_chars();
        let mut passes: Vec<(usize, usize, &'static str)> = Vec::new();
        for shift in 0..8usize {
            let sh = [shift & 1, (shift >> 1) & 1, (shift >> 2) & 1];
            let m = level2_nulls(t, tables, &es, sh);
            let m2inv: Vec<El> = m.iter().map(|v| t.inv(&t.mul(v, v))).collect();
            for (ci, cand) in cands.iter().enumerate() {
                for (tag, pick) in [("b0", false), ("a0", true)].iter() {
                    let mut tb0 = vec![t.zero(); 8];
                    let mut ok = true;
                    for c in 0..8 {
                        let ch: Char = if *pick {
                            ([0, 0, 0], [c & 1, (c >> 1) & 1, (c >> 2) & 1])
                        } else {
                            ([c & 1, (c >> 1) & 1, (c >> 2) & 1], [0, 0, 0])
                        };
                        match chars.iter().position(|x| *x == ch) {
                            Some(idx) => tb0[c] = cand.vals[idx].clone(),
                            None => {
                                ok = false;
                                break;
                            }
                        }
                    }
                    if !ok {
                        continue;
                    }
                    let hb = hadamard(t, &tb0);
                    let tt: Vec<El> = hb.iter().map(|v| t.mul(v, v)).collect();
                    // v = H(T / M^2) / 8
                    let v: Vec<El> = {
                        let q: Vec<El> = tt
                            .iter()
                            .zip(m2inv.iter())
                            .map(|(a, b)| t.mul(a, b))
                            .collect();
                        hadamard(t, &q)
                            .iter()
                            .map(|x| t.mul(x, &eight_inv))
                            .collect()
                    };
                    if v.iter().any(|x| t.is_zero(x)) {
                        continue;
                    }
                    let v0 = &v[0];
                    if (1..8).all(|c| is_mu4(&t.mul(&v[c], &t.inv(v0)))) {
                        passes.push((shift, ci, tag));
                    }
                }
            }
        }
        println!("null-level convention passes: {}", passes.len());
        for p in passes.iter().take(16) {
            println!("  shift={} cand={} {}", p.0, p.1, p.2);
        }
    }

    /// Structure-map first validation at 2-torsion. NOTE (session log
    /// 2026-12-10 ~16:30): this check turned out VACUOUS - the permutation
    /// part of sigma_s only contributes a phase (-1)^{chi.delta} after
    /// squaring + Hadamard (the signs drop), so every delta passes for every
    /// test point. Kept as a diagnostic of the vacuity; the non-vacuous
    /// checks are null_level_convention_test and the 4-torsion validation.
    #[test]
    fn structure_map_first_validation() {
        use crate::correspondence::level2_nulls;
        let (t, tables, es) = ctx();
        let sols = solve_eps(tables);
        assert!(!sols.is_empty());
        let mut k = sols[0];
        if k[5] == 6 {
            for (i, v) in k.iter_mut().enumerate() {
                if i != 7 {
                    *v = (*v + 4) % 8;
                }
            }
        }
        let m = level2_nulls(t, tables, &es, [0, 0, 0]);
        let z8 = t.z8().clone();
        let mut zp = vec![t.one()];
        for _ in 0..7 {
            zp.push(t.mul(zp.last().unwrap(), &z8));
        }
        let eight_inv = t.inv(&t.from_u64(8));
        // test points: 2-torsion classes of es-slot pairs (a few).
        let pairs: &[[usize; 2]] = &[[0, 1], [1, 2], [0, 3], [2, 5], [4, 7], [6, 7]];
        let mut passes: Vec<(usize, [usize; 2], usize, Vec<usize>)> = Vec::new();
        for kv in 0..8usize {
            let ts0: Vec<El> = (0..8)
                .map(|c| {
                    let e = if c == 7 {
                        zp[kv].clone()
                    } else {
                        zp[k[c]].clone()
                    };
                    t.mul(&m[c], &e)
                })
                .collect();
            let d = hadamard(t, &ts0);
            if d.iter().any(|v| t.is_zero(v)) {
                println!("k_van={kv}: D has a zero component - skipped");
                continue;
            }
            let d2 = sq_all(t, &d);
            let u = hadamard(t, &d2);
            let u8: Vec<El> = u.iter().map(|v| t.mul(v, &eight_inv)).collect();
            let null_a: Vec<El> = u8.iter().map(|v| t.sqrt(v).expect("sqrt")).collect();
            let d_inv: Vec<El> = d.iter().map(|v| t.inv(v)).collect();
            for pair in pairs {
                for delta in 1..8usize {
                    // w_c = null_{c ^ delta} (signs invisible after squaring)
                    let w: Vec<El> = (0..8).map(|c| null_a[c ^ delta].clone()).collect();
                    let hw = hadamard(t, &sq_all(t, &w));
                    // theta^B(Psi(s)) = H(L / D) / 8  (the relation gives
                    // H(theta^B(Psi s)) = L/D; apply H^{-1} = H/8).
                    let ld: Vec<El> = hw
                        .iter()
                        .zip(d_inv.iter())
                        .map(|(a, b)| t.mul(a, b))
                        .collect();
                    let v: Vec<El> = hadamard(t, &ld)
                        .iter()
                        .map(|x| t.mul(x, &eight_inv))
                        .collect();
                    // signed-permutation check: v_c^2 must hit theta_S0^2 with
                    // a system of distinct representatives, then signs +-1.
                    let ts0_sq: Vec<El> = ts0.iter().map(|x| t.mul(x, x)).collect();
                    let mut cands: Vec<Vec<usize>> = Vec::new();
                    let mut ok = true;
                    for c in 0..8 {
                        let vs = t.mul(&v[c], &v[c]);
                        let mut hits = Vec::new();
                        for c2 in 0..8 {
                            if vs == ts0_sq[c2] {
                                hits.push(c2);
                            }
                        }
                        if hits.is_empty() {
                            ok = false;
                            break;
                        }
                        cands.push(hits);
                    }
                    if !ok {
                        continue;
                    }
                    // backtracking for a system of distinct representatives +
                    // sign check v_c == +- theta_S0_{pi(c)}.
                    fn extend(
                        t: &Tower,
                        v: &[El],
                        ts0: &[El],
                        pi: &mut Vec<usize>,
                        used: &mut [bool; 8],
                        cands: &[Vec<usize>],
                        out: &mut Vec<(usize, Vec<usize>, Vec<usize>)>,
                        delta: usize,
                        kv: usize,
                    ) {
                        let c = pi.len();
                        if c == 8 {
                            // sign check
                            let mut signs = Vec::new();
                            let mut good = true;
                            for (i, &p) in pi.iter().enumerate() {
                                let r = t.mul(&v[i], &t.inv(&ts0[p]));
                                let r2 = t.mul(&r, &r);
                                if r == t.one() {
                                    signs.push(1usize);
                                } else if r == t.neg(&t.one()) {
                                    signs.push(0usize);
                                } else {
                                    good = false;
                                    break;
                                }
                                let _ = r2;
                            }
                            if good {
                                out.push((delta, pi.clone(), signs));
                            }
                            return;
                        }
                        for &p in &cands[c] {
                            if used[p] {
                                continue;
                            }
                            used[p] = true;
                            pi.push(p);
                            extend(t, v, ts0, pi, used, cands, out, delta, kv);
                            pi.pop();
                            used[p] = false;
                        }
                    }
                    let mut out = Vec::new();
                    let mut pi = Vec::new();
                    let mut used = [false; 8];
                    extend(t, &v, &ts0, &mut pi, &mut used, &cands, &mut out, delta, kv);
                    for (dl, p, sg) in out {
                        passes.push((kv, *pair, dl, p.clone()));
                        println!("k_van={kv} pair={pair:?} delta={dl} pi={p:?} signs={sg:?}");
                    }
                }
            }
        }
        println!("structure-map validation passes: {}", passes.len());
    }

    /// Derive the A-side nulls from the relation null_A^2 = H(D^2)/8 with
    /// D = H(theta_S(0)), theta_S(0)_c = z8^{k_c} M_c (eps from the table, M
    /// the solved monomials), k_van free. Diagnostic: checks (i) roots^2 ==
    /// theta_S0^2 and (ii) the monomial structure n4 = mu*T[A_c] (the odd-
    /// vanishing check is vacuous; see session log 2026-12-10 ~16:00).
    #[test]
    fn derive_a_side_nulls_from_relation() {
        use crate::correspondence::solve_correspondence;
        let (t, tables, es) = ctx();
        let sols = solve_eps(tables);
        assert!(!sols.is_empty());
        let mut k = sols[0];
        if k[5] == 6 {
            for (i, v) in k.iter_mut().enumerate() {
                if i != 7 {
                    *v = (*v + 4) % 8;
                }
            }
        }
        let m = crate::correspondence::level2_nulls(t, tables, &es, [0, 0, 0]);
        let z8 = t.z8().clone();
        let mut zp = vec![t.one()];
        for _ in 0..7 {
            zp.push(t.mul(zp.last().unwrap(), &z8));
        }
        let eight_inv = t.inv(&t.from_u64(8));
        // the 35 es monomials T[A] = prod (es[j]-es[i]) over the 12 pairs
        // (6 within A + 6 within A^c), roots.rs thomae_monos enumeration.
        let mut monos: Vec<El> = Vec::new();
        for a in 1..8 {
            for b in (a + 1)..8 {
                for c in (b + 1)..8 {
                    let aset = [0usize, a, b, c];
                    let comp: Vec<usize> = (0..8).filter(|x| !aset.contains(x)).collect();
                    let mut prod = t.one();
                    for grp in [aset.to_vec(), comp] {
                        for i in 0..4 {
                            for j in i + 1..4 {
                                let (x, y) = (grp[i], grp[j]);
                                prod = t.mul(&prod, &t.sub(&es[y], &es[x]));
                            }
                        }
                    }
                    monos.push(prod);
                }
            }
        }
        assert_eq!(monos.len(), 35);
        let corr = solve_correspondence(tables);
        let mut hits_i = Vec::new();
        let mut hits_ii: Vec<(usize, Vec<usize>)> = Vec::new();
        for kv in 0..8usize {
            let ts0: Vec<El> = (0..8)
                .map(|c| {
                    let e = if c == 7 {
                        zp[kv].clone()
                    } else {
                        zp[k[c]].clone()
                    };
                    t.mul(&m[c], &e)
                })
                .collect();
            let d = hadamard(t, &ts0);
            let d2 = sq_all(t, &d);
            let u = hadamard(t, &d2);
            let u8: Vec<El> = u.iter().map(|v| t.mul(v, &eight_inv)).collect();
            let roots: Vec<El> = u8
                .iter()
                .map(|v| t.sqrt(v).expect("square root exists"))
                .collect();
            // (i) roots^2 == theta_S0^2 ?
            let ts0_sq: Vec<El> = ts0.iter().map(|v| t.mul(v, v)).collect();
            if roots
                .iter()
                .zip(ts0_sq.iter())
                .all(|(r, s)| t.mul(r, r) == *s)
            {
                hits_i.push(kv);
            }
            // (ii) monomial structure of n4 = roots^4 (sign-independent).
            let n4: Vec<El> = roots
                .iter()
                .map(|v| {
                    let s2 = t.mul(v, v);
                    t.mul(&s2, &s2)
                })
                .collect();
            'anchor: for a0 in 0..35 {
                let mu = t.mul(&n4[0], &t.inv(&monos[a0]));
                let mut assign = Vec::new();
                for c in 0..8 {
                    let mut hit = None;
                    for a in 0..35 {
                        if n4[c] == t.mul(&mu, &monos[a]) {
                            hit = Some(a);
                            break;
                        }
                    }
                    match hit {
                        Some(a) => assign.push(a),
                        None => continue 'anchor,
                    }
                }
                hits_ii.push((kv, assign));
                break;
            }
        }
        println!("(i) roots^2 == theta_S0^2 for k_van: {:?}", hits_i);
        println!(
            "(ii) monomial structure found for k_van: {:?}",
            hits_ii.iter().map(|(kv, _)| kv).collect::<Vec<_>>()
        );
        for (kv, assign) in hits_ii.iter().take(4) {
            let sets: Vec<Vec<usize>> = assign
                .iter()
                .map(|&a| {
                    // the assignment index -> 4-subset (roots.rs enumeration)
                    let mut i = a;
                    for b in 1..8 {
                        for c in (b + 1)..8 {
                            if i == 0 {
                                return vec![0usize, b, c];
                            }
                            i -= 1;
                        }
                    }
                    unreachable!()
                })
                .collect();
            println!("  k_van={kv}: A_c = {:?}", sets);
            println!(
                "  (theta_S corr: {:?})",
                corr.iter().map(|s| s.to_vec()).collect::<Vec<_>>()
            );
        }
    }

    /// Structured mu_8 phase-family search: theta^B(0) = phi * theta_S0 with
    /// phi_c = z8^{q(c)} for q in a structured family. NOTE: s(c) (component
    /// sum) = w(c) (Hamming weight) on 3-bit vectors, so the "a*w + b*s + d"
    /// family degenerates to (a+b)*w + d - the real symmetric family is
    /// alpha*e1 + beta*e2 + gamma*e3 + delta (elementary symmetric polynomials
    /// of the bits), 4096 candidates. Stage 1 (this test): the weight-only
    /// subfamily phi_c = z8^{alpha*w(c) + delta} (64 candidates, ~5 min).
    /// Zset(target) depends only on psi = phi^2 - grouped. The eps check is
    /// exact (mu cancels mu^4/mu^4 as for sigma).
    #[test]
    #[ignore]
    fn sigma_mu8_family_search() {
        use crate::correspondence::level2_nulls;
        let (t, tables, es) = ctx();
        let sols = solve_eps(tables);
        assert!(!sols.is_empty());
        let mut k = sols[0];
        if k[5] == 6 {
            for (i, v) in k.iter_mut().enumerate() {
                if i != 7 {
                    *v = (*v + 4) % 8;
                }
            }
        }
        let m = level2_nulls(t, tables, &es, [0, 0, 0]);
        let z8 = t.z8().clone();
        let mut zp = vec![t.one()];
        for _ in 0..7 {
            zp.push(t.mul(zp.last().unwrap(), &z8));
        }
        let eight_inv = t.inv(&t.from_u64(8));
        let is_pm1 = |v: &El| *v == t.one() || *v == t.neg(&t.one());
        let kv = 0usize;
        let ts0: Vec<El> = (0..8)
            .map(|c| {
                let e = if c == 7 {
                    zp[kv].clone()
                } else {
                    zp[k[c]].clone()
                };
                t.mul(&m[c], &e)
            })
            .collect();
        // family: phi_c = z8^{(alpha * w(c) + delta) % 8}, (alpha, delta) in (Z/8)^2
        let weight = |c: usize| (c & 1 + (c >> 1 & 1) + (c >> 2 & 1)) as usize;
        let mut passes: Vec<(usize, usize)> = Vec::new();
        for alpha in 0..8usize {
            for delta in 0..8usize {
                let pe: Vec<usize> = (0..8).map(|c| (alpha * weight(c) + delta) % 8).collect();
                let qe: Vec<usize> = pe.iter().map(|&e| (2 * e) % 8).collect();
                let psi: Vec<El> = qe.iter().map(|&e| zp[e].clone()).collect();
                // target(psi) = psi * (ts0 * H(psi*ts0^2) * ts0)  (phi^2 factored out)
                let ts0psi: Vec<El> = (0..8).map(|c| t.mul(&psi[c], &ts0[c])).collect();
                let hpsi_ts0sq = hadamard(t, &sq_all(t, &ts0psi));
                let tgt0: Vec<El> = (0..8)
                    .map(|c| t.mul(&t.mul(&ts0[c], &hpsi_ts0sq[c]), &ts0[c]))
                    .collect();
                let target: Vec<El> = (0..8).map(|c| t.mul(&psi[c], &tgt0[c])).collect();
                // Zset from target: Y^2 = H(target)/8; z^2 = H(Y)/8; store H(z*).
                let ht = hadamard(t, &target);
                let y2: Vec<El> = ht.iter().map(|v| t.mul(v, &eight_inv)).collect();
                let yroots: Vec<El> = y2.iter().map(|v| t.sqrt(v).expect("Y sqrt")).collect();
                let mut hzs: Vec<Vec<El>> = Vec::with_capacity(65536);
                for ys in 0..256u32 {
                    let y: Vec<El> = (0..8)
                        .map(|c| {
                            if ys >> c & 1 == 1 {
                                t.neg(&yroots[c])
                            } else {
                                yroots[c].clone()
                            }
                        })
                        .collect();
                    let hy = hadamard(t, &y);
                    let z2: Vec<El> = hy.iter().map(|v| t.mul(v, &eight_inv)).collect();
                    let zroots: Vec<El> = z2.iter().map(|v| t.sqrt(v).expect("z sqrt")).collect();
                    for zs in 0..256u32 {
                        let z: Vec<El> = (0..8)
                            .map(|c| {
                                if zs >> c & 1 == 1 {
                                    t.neg(&zroots[c])
                                } else {
                                    zroots[c].clone()
                                }
                            })
                            .collect();
                        hzs.push(hadamard(t, &z));
                    }
                }
                // per-phi eps check
                let phi: Vec<El> = pe.iter().map(|&e| zp[e].clone()).collect();
                let ts0phi: Vec<El> = (0..8).map(|c| t.mul(&phi[c], &ts0[c])).collect();
                let dd = hadamard(t, &ts0phi);
                if dd.iter().any(|v| t.is_zero(v)) {
                    continue;
                }
                let dd2 = sq_all(t, &dd);
                let u8: Vec<El> = hadamard(t, &dd2)
                    .iter()
                    .map(|v| t.mul(v, &eight_inv))
                    .collect();
                let invden: Vec<El> = (0..8).map(|c| t.inv(&t.mul(&u8[c], &dd2[c]))).collect();
                for hz in &hzs {
                    let u2: Vec<El> = (0..8)
                        .map(|c| {
                            let u = t.mul(&dd[c], &hz[c]);
                            t.mul(&u, &u)
                        })
                        .collect();
                    let hu2 = hadamard(t, &u2);
                    if (0..8).all(|c| is_pm1(&t.mul(&hu2[c], &invden[c]))) {
                        passes.push((alpha, delta));
                        println!("PASS alpha={alpha} delta={delta}");
                    }
                }
            }
        }
        println!("mu8 weight-family passes: {}", passes.len());
    }

    /// Microbenchmark (diagnostic, ignored): per-op costs of the round-2
    /// field/transform primitives on this host, used to calibrate the mu_8
    /// stage-2 class runtime projection (session log 2026-12-10 ~20:55).
    #[test]
    #[ignore]
    fn mu8_op_microbenchmark() {
        let (t, _tables, _es) = ctx();
        use std::time::Instant;
        let z8 = t.z8().clone();
        let mut a = t.mul(&z8, &z8);
        // field mul
        let n1 = 10_000u32;
        let s = Instant::now();
        for _ in 0..n1 {
            a = t.mul(&a, &z8);
        }
        let mul_us = s.elapsed().as_secs_f64() * 1e6 / n1 as f64;
        // sqrt (cached-nonsquare TS)
        let x = t.from_u64(3);
        let mut acc = t.one();
        let n2 = 200u32;
        let s = Instant::now();
        for i in 0..n2 {
            let v = t.add(&a, &t.from_u64(i as u64 + 1));
            acc = t.sqrt(&v).expect("sqrt");
        }
        let sqrt_ms = s.elapsed().as_secs_f64() * 1e3 / n2 as f64;
        // hadamard (8-component)
        let u: Vec<El> = (0..8)
            .map(|c| t.mul(&x, &t.from_u64(c as u64 + 1)))
            .collect();
        let n3 = 10_000u32;
        let s = Instant::now();
        let mut hh = u.clone();
        for _ in 0..n3 {
            hh = hadamard(t, &hh);
        }
        let had_us = s.elapsed().as_secs_f64() * 1e6 / n3 as f64;
        // one check pair: hz^2 (8 sq) + 8 muls + hadamard
        let hz: Vec<El> = (0..8)
            .map(|c| t.mul(&z8, &t.from_u64(c as u64 + 2)))
            .collect();
        let dd2 = sq_all(t, &hz);
        let n4 = 10_000u32;
        let s = Instant::now();
        for _ in 0..n4 {
            let hz2 = sq_all(t, &hz);
            let u2: Vec<El> = (0..8).map(|c| t.mul(&dd2[c], &hz2[c])).collect();
            let _hu = hadamard(t, &u2);
        }
        let pair_us = s.elapsed().as_secs_f64() * 1e6 / n4 as f64;
        println!("field mul: {mul_us:.1} us");
        println!("sqrt: {sqrt_ms:.2} ms");
        println!("hadamard: {had_us:.1} us");
        println!("check pair (hz^2 + 8 mul + hadamard): {pair_us:.1} us");
        let _ = acc;
    }

    /// Q-form identity check (pins the algebra behind the quadratic-form
    /// check-loop variant): the Hadamard convolution identity
    /// H(a⊙b)[m] = (1/8) Σ_r H(a)[r]·H(b)[m⊕r] and H(H(x)) = 8x. The
    /// check relation H(dd2 ⊙ H(z)²)[m] = 8·Σ_{j,k} z[j]z[k]·C[m⊕j⊕k]
    /// (C = ts0phi ⊛ ts0phi) follows from these two plus z[j]z[k] =
    /// sz[j]sz[k]·zroots[j]zroots[k] (signs free). Adopted 2026-12-10 if
    /// the slow-class check-loop optimization lands.
    #[test]
    fn hadamard_convolution_identities() {
        let (t, _tables, _es) = ctx();
        let z8 = t.z8().clone();
        let a: Vec<El> = (0..8)
            .map(|c| t.mul(&z8, &t.from_u64(c as u64 + 1)))
            .collect();
        let b: Vec<El> = (0..8)
            .map(|c| t.mul(&t.z8(), &t.from_u64(c as u64 + 7)))
            .collect();
        let ab: Vec<El> = (0..8).map(|c| t.mul(&a[c], &b[c])).collect();
        let lhs = hadamard(t, &ab);
        let ha = hadamard(t, &a);
        let hb = hadamard(t, &b);
        let eight_inv = t.inv(&t.from_u64(8));
        for m in 0..8 {
            let mut rhs = t.zero();
            for r in 0..8 {
                rhs = t.add(&rhs, &t.mul(&ha[r], &hb[m ^ r]));
            }
            rhs = t.mul(&rhs, &eight_inv);
            assert_eq!(lhs[m], rhs, "convolution identity at m={m}");
        }
        let hh = hadamard(t, &hadamard(t, &a));
        let eight = t.from_u64(8);
        for c in 0..8 {
            assert_eq!(hh[c], t.mul(&eight, &a[c]), "H^2 = 8I at c={c}");
        }
    }

    /// Stage 2: the full symmetric mu_8 family theta^B(0) = phi * theta_S0
    /// with phi_c = z8^{(alpha*e1(c) + beta*e2(c) + gamma*e3(c) + delta) % 8},
    /// (alpha,beta,gamma,delta) in (Z/8)^4 — 4096 candidates. e1,e2,e3 are
    /// the elementary symmetric polynomials of the 3 characteristic bits; on
    /// 3-bit vectors the tuple (e1,e2,e3) is determined by the Hamming weight
    /// alone: 0->(0,0,0), 1->(1,0,0), 2->(2,1,0), 3->(3,3,1). So the target
    /// (hence the Zset) depends only on psi = phi^2, i.e. on the 4 values
    /// 2*q(class) mod 8. The map (alpha,beta,gamma,delta) mod 8 -> that key
    /// determines (alpha,beta,gamma,delta) mod 4 bijectively (D, A+D, 2A+B+D,
    /// 3A+3B+C+D over Z/4), so there are exactly 256 distinct psi classes
    /// with 16 lifts each (asserted below). The Zset (2048 sqrt + 65536
    /// Hadamards per class) is generated FUSED with the check -- no 117 MB
    /// table is materialized (the materialized variant stalled 28 of 32
    /// threads >12.9 min in the table phase under host contention while 4
    /// threads ran the identical code in 17 s). Per (ys, zs): hz = H(z),
    /// hz2 = hz^2 shared by all 16 lifts; per (hz, lift): u2 = dd2*hz^2
    /// (8 mults, equal to (dd*hz)^2 exactly), one Hadamard, and 8
    /// comparisons against the precomputed +-den (hu2*invden = +-1 <=>
    /// hu2 = +-den, exact). 12 threads.
    #[test]
    #[ignore]
    fn sigma_mu8_symmetric_search() {
        use crate::correspondence::level2_nulls;
        use std::collections::HashMap;
        use std::sync::Mutex;
        use std::thread;
        let (t, tables, _es) = ctx();
        let sols = solve_eps(tables);
        assert!(!sols.is_empty());
        let mut k = sols[0];
        if k[5] == 6 {
            for (i, v) in k.iter_mut().enumerate() {
                if i != 7 {
                    *v = (*v + 4) % 8;
                }
            }
        }
        // convention knobs (diagnostic): MU8_SHIFT=a,b,c and MU8_KVAN=n
        // select the level-2 null shift and the free vanishing exponent; the
        // default run is (shift=[0,0,0], kv=0). The filtered search is cheap
        // (~24 s per convention), so the convention space is explored by
        // rerunning with these env vars (session log 2026-12-11 ~00:20).
        let shift: [usize; 3] = std::env::var("MU8_SHIFT")
            .map(|s| {
                let v: Vec<usize> = s
                    .split(',')
                    .map(|x| x.trim().parse().expect("MU8_SHIFT usize"))
                    .collect();
                assert_eq!(v.len(), 3);
                [v[0], v[1], v[2]]
            })
            .unwrap_or([0, 0, 0]);
        let m = level2_nulls(t, tables, &_es, shift);
        let z8 = t.z8().clone();
        let mut zp = vec![t.one()];
        for _ in 0..7 {
            zp.push(t.mul(zp.last().unwrap(), &z8));
        }
        let eight_inv = t.inv(&t.from_u64(8));
        let kv: usize = std::env::var("MU8_KVAN")
            .map(|s| s.trim().parse().expect("MU8_KVAN usize"))
            .unwrap_or(0);
        let ts0: Vec<El> = (0..8)
            .map(|c| {
                let e = if c == 7 {
                    zp[kv].clone()
                } else {
                    zp[k[c]].clone()
                };
                t.mul(&m[c], &e)
            })
            .collect();
        // class(c) = Hamming weight of c; e1(w) = w, e2/e3 per weight class.
        let hamming = |c: usize| (c & 1 + (c >> 1 & 1) + (c >> 2 & 1)) as usize;
        let e2_of = [0usize, 0, 1, 3];
        let e3_of = [0usize, 0, 0, 1];
        let q_of = |w: usize, a: usize, b: usize, g: usize, d: usize| {
            (a * w + b * e2_of[w] + g * e3_of[w] + d) % 8
        };
        // group the 4096 candidates by their psi key
        // [2q(0), 2q(1), 2q(2), 2q(3)] mod 8.
        let mut groups: HashMap<[u8; 4], Vec<(usize, usize, usize, usize)>> = HashMap::new();
        for a in 0..8usize {
            for b in 0..8usize {
                for g in 0..8usize {
                    for d in 0..8usize {
                        let key = [
                            (2 * q_of(0, a, b, g, d) % 8) as u8,
                            (2 * q_of(1, a, b, g, d) % 8) as u8,
                            (2 * q_of(2, a, b, g, d) % 8) as u8,
                            (2 * q_of(3, a, b, g, d) % 8) as u8,
                        ];
                        groups.entry(key).or_default().push((a, b, g, d));
                    }
                }
            }
        }
        assert_eq!(groups.len(), 256, "expected 256 distinct psi classes");
        assert!(
            groups.values().all(|v| v.len() == 16),
            "expected 16 lifts per class"
        );
        // 32 threads: the fused loop has no per-thread table (the materialized
        // variant's 32 x 117 MB tables stalled under host load); host load is
        // ~17 on 64 cores, so 32 threads fit without contention.
        let n_threads = 32usize;
        // calibration knob (diagnostic): MU8_MAX_CLASSES=N caps each thread
        // at N classes, for timing one class end-to-end (session log
        // 2026-12-10 ~21:00: the projected ~45 s/class did not match the
        // observed >14 min zero-completion rate).
        let max_classes: Option<usize> = std::env::var("MU8_MAX_CLASSES")
            .ok()
            .and_then(|s| s.parse().ok());
        let mut keys: Vec<[u8; 4]> = groups.keys().copied().collect();
        keys.sort();
        if let Some(n) = max_classes {
            keys.truncate(n_threads * n);
        }
        eprintln!(
            "mu8 symmetric search: {} psi classes x 16 lifts",
            keys.len()
        );
        let passes: Mutex<Vec<(usize, usize, usize, usize)>> = Mutex::new(Vec::new());
        let done: Mutex<usize> = Mutex::new(0);
        let start = std::time::Instant::now();
        let chunks: Vec<Vec<[u8; 4]>> = {
            let mut v: Vec<Vec<[u8; 4]>> = (0..n_threads).map(|_| Vec::new()).collect();
            for (i, key) in keys.iter().enumerate() {
                v[i % n_threads].push(*key);
            }
            v
        };
        // explicit shared references: the spawned closures are `move`, so the
        // shared data must be behind references (all Sync: &Tower, plain
        // Vec/HashMap/Mutex data).
        let zp_r = &zp;
        let ts0_r = &ts0;
        let eight_r = &eight_inv;
        let groups_r = &groups;
        let passes_r = &passes;
        let done_r = &done;
        let start_r = &start;
        let q_of_r = &q_of;
        let hamming_r = &hamming;
        let phase_timing = std::env::var("MU8_PHASE_TIMING").is_ok();
        let phase_r = &phase_timing;
        // theta_g filter (MU8_FILTER): the isogeny relation at x=0,
        // D1^2 ~ H(null_A^2) with D1 = H(phi*ts0), is NECESSARY for the true
        // solution. theta_g's null_A is DERIVED from theta_S0 by
        // null_A^2 = H^{-1}(H(theta_S0)^2) (session log 2026-12-10 ~15:30,
        // bridge identification), so H(null_A^2) = H(ts0)^2 -- the SQUARE OF
        // THE HADAMARD (first version used H(ts0^2), the Hadamard of the
        // square -- wrong, filtered everything out). Filter per lift:
        // proj_eq(h0, dd2) (global scale) OR per-coordinate mu_8
        // (dd2[c] = z8^j * h0[c]). A random lift hits it with probability
        // ~ (8/(p^28-1))^8 -- sharp. Classes with no surviving lift skip the
        // Zset entirely. Safety net: the unfiltered full-exhaust run (this
        // same binary without MU8_FILTER) decides accept/reject regardless.
        let filter_mode = std::env::var("MU8_FILTER").is_ok();
        let h0: Vec<El> = if filter_mode {
            sq_all(t, &hadamard(t, &ts0))
        } else {
            Vec::new()
        };
        let mu8h0: Vec<Vec<El>> = if filter_mode {
            (0..8)
                .map(|j| (0..8).map(|c| t.mul(&zp[j], &h0[c])).collect())
                .collect()
        } else {
            Vec::new()
        };
        let filter_r = &filter_mode;
        let h0_r = &h0;
        let mu8h0_r = &mu8h0;
        thread::scope(|s| {
            for chunk in &chunks {
                s.spawn(move || {
                    for &key in chunk {
                        let pt0 = std::time::Instant::now();
                        // Per-lift data, precomputed once per class: lifts with a
                        // zero component of D = H(phi*ts0) are skipped (as in the
                        // per-lift formulation). den = u8*dd2; the +-1 check
                        // hu2*invden = +-1 becomes hu2 = +-den (exact field
                        // arithmetic, no inverse, no negation per hz).
                        let mut lifts: Vec<(usize, usize, usize, usize, Vec<El>, Vec<El>, Vec<El>)> = Vec::new();
                        for &(a, b, g, d) in &groups_r[&key] {
                            let pe: Vec<usize> =
                                (0..8).map(|c| q_of_r(hamming_r(c), a, b, g, d)).collect();
                            let phi: Vec<El> = pe.iter().map(|&e| zp_r[e].clone()).collect();
                            let ts0phi: Vec<El> =
                                (0..8).map(|c| t.mul(&phi[c], &ts0_r[c])).collect();
                            let dd = hadamard(t, &ts0phi);
                            if dd.iter().any(|v| t.is_zero(v)) {
                                continue;
                            }
                            let dd2 = sq_all(t, &dd);
                            let u8: Vec<El> = hadamard(t, &dd2)
                                .iter()
                                .map(|v| t.mul(v, eight_r))
                                .collect();
                            let den: Vec<El> =
                                (0..8).map(|c| t.mul(&u8[c], &dd2[c])).collect();
                            let negden: Vec<El> = den.iter().map(|v| t.neg(v)).collect();
                            lifts.push((a, b, g, d, dd2, den, negden));
                        }
                        if *phase_r {
                            eprintln!(
                                "[{key:?}] lifts precompute: {:.2}s",
                                pt0.elapsed().as_secs_f64()
                            );
                        }
                        // theta_g filter: keep only lifts whose D1^2 is
                        // proportional to H(ts0^2) (or per-coordinate mu_8).
                        // No survivors => the class cannot contain the true
                        // solution => skip the Zset entirely.
                        if *filter_r {
                            let n_before = lifts.len();
                            lifts.retain(|(_a, _b, _g, _d, dd2, _den, _negden)| {
                                let proj_hit = proj_eq(t, h0_r, dd2);
                                let mu8_hit = (0..8)
                                    .all(|c| (0..8).any(|j| dd2[c] == mu8h0_r[j][c]));
                                proj_hit || mu8_hit
                            });
                            if *phase_r {
                                eprintln!(
                                    "[{key:?}] filter: {}/{} survivors",
                                    lifts.len(),
                                    n_before
                                );
                            }
                            if lifts.is_empty() {
                                let n = {
                                    let mut dn = done_r.lock().unwrap();
                                    *dn += 1;
                                    *dn
                                };
                                if n % 16 == 0 {
                                    eprintln!(
                                        "mu8 symmetric: {n}/256 classes done in {:.0}s",
                                        start_r.elapsed().as_secs_f64()
                                    );
                                }
                                continue;
                            }
                        }
                        // psi = phi^2 from the key: psi[c] = zp[2*q(class(c))].
                        let psi: Vec<El> =
                            (0..8).map(|c| zp_r[key[hamming_r(c)] as usize].clone()).collect();
                        // target(psi) = psi * (ts0 * H(psi*ts0^2) * ts0).
                        let ts0psi: Vec<El> =
                            (0..8).map(|c| t.mul(&psi[c], &ts0_r[c])).collect();
                        let hpsi_ts0sq = hadamard(t, &sq_all(t, &ts0psi));
                        let tgt0: Vec<El> = (0..8)
                            .map(|c| t.mul(&t.mul(&ts0_r[c], &hpsi_ts0sq[c]), &ts0_r[c]))
                            .collect();
                        let target: Vec<El> = (0..8).map(|c| t.mul(&psi[c], &tgt0[c])).collect();
                        if *phase_r {
                            eprintln!("[{key:?}] target: {:.2}s", pt0.elapsed().as_secs_f64());
                        }
                        let pt1 = std::time::Instant::now();
                        // Zset from target: Y^2 = H(target)/8; z^2 = H(Y)/8;
                        // store H(z*) for all 256*256 sign combinations.
                        let ht = hadamard(t, &target);
                        let y2: Vec<El> = ht.iter().map(|v| t.mul(v, eight_r)).collect();
                        let yroots: Vec<El> =
                            y2.iter().map(|v| t.sqrt(v).expect("Y sqrt")).collect();
                        if *phase_r {
                            eprintln!("[{key:?}] yroots: {:.2}s", pt1.elapsed().as_secs_f64());
                        }
                        let pt3 = std::time::Instant::now();
                        // Fused Zset+check: the 117 MB hzs table is NOT
                        // materialized. The materialized variant stalled 28 of
                        // 32 threads >12.9 min in the table phase under host
                        // contention (4 threads ran it in 17 s); the fused loop
                        // keeps zroots/hz hot in cache, streams no table, and
                        // shares hz^2 across all 16 lifts -- the same exact
                        // computation. Per (ys, zs): hz = H(z) (1 Hadamard),
                        // hz2 = hz^2 (8 mults, shared by the lifts); per
                        // (hz, lift): u2 = dd2*hz^2 (8 mults, equal to
                        // (dd*hz)^2 exactly), one Hadamard, +-den comparisons.
                        let mut acc_sqrt = 0f64;
                        let mut acc_check = 0f64;
                        for ys in 0..256u32 {
                            let y: Vec<El> = (0..8)
                                .map(|c| {
                                    if ys >> c & 1 == 1 {
                                        t.neg(&yroots[c])
                                    } else {
                                        yroots[c].clone()
                                    }
                                })
                                .collect();
                            let hy = hadamard(t, &y);
                            let z2: Vec<El> = hy.iter().map(|v| t.mul(v, eight_r)).collect();
                            let ts_sqrt = std::time::Instant::now();
                            let zroots: Vec<El> =
                                z2.iter().map(|v| t.sqrt(v).expect("z sqrt")).collect();
                            acc_sqrt += ts_sqrt.elapsed().as_secs_f64();
                            let ts_check = std::time::Instant::now();
                            for zs in 0..256u32 {
                                let z: Vec<El> = (0..8)
                                    .map(|c| {
                                        if zs >> c & 1 == 1 {
                                            t.neg(&zroots[c])
                                        } else {
                                            zroots[c].clone()
                                        }
                                    })
                                    .collect();
                                let hz = hadamard(t, &z);
                                let hz2 = sq_all(t, &hz);
                                for (a, b, g, d, dd2, den, negden) in &lifts {
                                    let u2: Vec<El> =
                                        (0..8).map(|c| t.mul(&dd2[c], &hz2[c])).collect();
                                    let hu2 = hadamard(t, &u2);
                                    if (0..8).all(|c| {
                                        hu2[c] == *den[c] || hu2[c] == *negden[c]
                                    }) {
                                        passes_r.lock().unwrap().push((*a, *b, *g, *d));
                                        println!(
                                            "PASS alpha={a} beta={b} gamma={g} delta={d} key={key:?}"
                                        );
                                    }
                                }
                            }
                            acc_check += ts_check.elapsed().as_secs_f64();
                        }
                        if *phase_r {
                            eprintln!(
                                "[{key:?}] fused split: sqrt {:.2}s check {:.2}s",
                                acc_sqrt, acc_check
                            );
                        }
                        if *phase_r {
                            eprintln!(
                                "[{key:?}] fused Zset+check (2048 sqrt + 65536 x {} lifts): {:.2}s",
                                lifts.len(),
                                pt3.elapsed().as_secs_f64()
                            );
                        }
                        let n = {
                            let mut dn = done_r.lock().unwrap();
                            *dn += 1;
                            *dn
                        };
                        if n % 16 == 0 {
                            eprintln!(
                                "mu8 symmetric: {n}/256 classes done in {:.0}s",
                                start_r.elapsed().as_secs_f64()
                            );
                        }
                    }
                });
            }
        });
        let p = passes.lock().unwrap();
        println!(
            "mu8 symmetric-family passes: {} in {:.0}s",
            p.len(),
            start.elapsed().as_secs_f64()
        );
        let mut sorted = p.clone();
        sorted.sort();
        for (a, b, g, d) in sorted {
            println!("  (alpha, beta, gamma, delta) = ({a}, {b}, {g}, {d})");
        }
    }

    /// Post-bridge theta_g consistency check. MU8_FOUND="alpha,beta,gamma,
    /// delta,k_van" (the discovered phase candidate from the mu_8 searches +
    /// the free vanishing exponent). Reconstructs theta^B(0) = phi * theta_S0
    /// with phi_c = z8^{(alpha*e1+beta*e2+gamma*e3+delta) % 8} and
    /// theta_S0 = null_A * z8^{k} (k_van in the free slot c=7), then checks
    /// the isogeny relation at x=0: H(null_A^2) ~ D^2 with D = H(theta^B(0))
    /// (proj_eq, section-basis scale free), for both shift knobs [0,0,0] and
    /// [0,1,0]. The search pass certified the eps/Riemann relation; this
    /// certifies the isogeny data itself (null_A from the correspondence +
    /// theta^B(0) from the discovered phase). At least one shift must pass;
    /// which one is the convention decision, finalized by the Smith agreement.
    #[test]
    #[ignore]
    fn bridge_candidate_theta_g_check() {
        use crate::correspondence::level2_nulls;
        let found_raw = std::env::var("MU8_FOUND").expect("MU8_FOUND=alpha,beta,gamma,delta,k_van");
        let f: Vec<usize> = found_raw
            .split(',')
            .map(|s| s.trim().parse().expect("MU8_FOUND usize"))
            .collect();
        assert_eq!(f.len(), 5, "MU8_FOUND=alpha,beta,gamma,delta,k_van");
        let (alpha, beta, gamma, delta, k_van) = (f[0], f[1], f[2], f[3], f[4]);
        let (t, tables, es) = ctx();
        let sols = solve_eps(tables);
        assert!(!sols.is_empty());
        let mut k = sols[0];
        if k[5] == 6 {
            for (i, v) in k.iter_mut().enumerate() {
                if i != 7 {
                    *v = (*v + 4) % 8;
                }
            }
        }
        let z8 = t.z8().clone();
        let mut zp = vec![t.one()];
        for _ in 0..7 {
            zp.push(t.mul(zp.last().unwrap(), &z8));
        }
        let hamming = |c: usize| (c & 1 + (c >> 1 & 1) + (c >> 2 & 1)) as usize;
        let e2_of = [0usize, 0, 1, 3];
        let e3_of = [0usize, 0, 0, 1];
        let pe: Vec<usize> = (0..8)
            .map(|c| {
                let w = hamming(c);
                (alpha * w + beta * e2_of[w] + gamma * e3_of[w] + delta) % 8
            })
            .collect();
        let phi: Vec<El> = pe.iter().map(|&e| zp[e].clone()).collect();
        let mut any_pass = false;
        for shift in [[0usize, 0, 0], [0, 1, 0]] {
            let m = level2_nulls(t, tables, &es, shift);
            let ts0: Vec<El> = (0..8)
                .map(|c| {
                    let e = if c == 7 {
                        zp[k_van].clone()
                    } else {
                        zp[k[c]].clone()
                    };
                    t.mul(&m[c], &e)
                })
                .collect();
            let theta_b0: Vec<El> = (0..8).map(|c| t.mul(&phi[c], &ts0[c])).collect();
            let d = hadamard(t, &theta_b0);
            // theta_g relation at x=0: D^2 ~ H(null_A^2), and theta_g's
            // null_A is derived from theta_S0 by null_A^2 = H^{-1}(H(ts0)^2),
            // so H(null_A^2) = H(ts0)^2 -- the SQUARE OF THE HADAMARD.
            let x0 = sq_all(t, &hadamard(t, &ts0));
            let d2 = sq_all(t, &d);
            let hit = proj_eq(t, &x0, &d2);
            println!(
                "shift={:?}: theta_g consistency H(null_A^2) ~ D^2: {}",
                shift, hit
            );
            any_pass |= hit;
        }
        assert!(any_pass, "theta_g consistency failed for both shift knobs");
    }

    /// Definitive all-phi bridge search. Assumes the theta_g relation
    /// D1^2 ~ H(ts0)^2 (necessary for a valid isogeny: isogeny_g returns
    /// None otherwise) and solves for (epsilon, hz0) directly instead of
    /// searching phi over mu_8. Derivation (session log 2026-12-11 ~00:30):
    ///   theta^B(0) = sigma * H^{-1}(W_eps),  W_eps = eps * H(ts0),
    ///     eps in {+-1}^8 (mod global sign: 128), sigma in F*;
    ///   D1 = H(theta^B(0)) = sigma * W_eps;  hz = sigma * hz0 with
    ///     hz0 in Zset(eps, 1) (the Zset scales by sigma: target ~ sigma^4);
    ///   the eps check H((D1*hz)^2) = +-den reduces (sigma^4 cancels;
    ///   W_eps^2 = H(ts0)^2 for every eps since eps^2 = 1) to
    ///     P(hz0):  H(G * hz0^2) = +-const,  G = H(ts0)^2,
    ///     const = (H(G)/8) * G,
    ///   which is LINEAR in V = hz0^2: V_sign = invG * H(sign*const)/8 for
    ///   the 256 coordinate signs; hz0 = sqrt(V) needs V all-square (Euler
    ///   test ~1.6 s for 256; generically ~1 sign yields squares).
    ///   Zset membership: invert the chain from hz0 --
    ///     z0 = H(hz0)/8;  Y = H(z0^2);  target0_req = H(Y^2)
    ///   -- and match against the 128 precomputed
    ///     target0(eps) = U^2 * H(U^2),  U = H(W_eps)/8.
    /// A pass gives the bridge up to the global scale sigma:
    ///   theta^B(0) = sigma * H^{-1}(W_eps);
    /// sigma is pinned by the study's normalization (ts0[c] /
    /// H^{-1}(W_eps)[c] must be constant across c). Total ~27 s per
    /// convention; MU8_SWEEP_ALL=1 loops all 16 (8 kv x 2 shift) in one
    /// process (~8 min). Result at (kv=0, shift=[0,0,0]): 65536 candidates,
    /// 0 passes (2026-12-11).
    #[test]
    #[ignore]
    fn sigma_definitive_bridge_search() {
        use crate::correspondence::level2_nulls;
        let (t, tables, _es) = ctx();
        let sols = solve_eps(tables);
        assert!(!sols.is_empty());
        let mut k = sols[0];
        if k[5] == 6 {
            for (i, v) in k.iter_mut().enumerate() {
                if i != 7 {
                    *v = (*v + 4) % 8;
                }
            }
        }
        // Convention knobs (same as the stage-2 search): MU8_SHIFT / MU8_KVAN
        // select one convention; MU8_SWEEP_ALL=1 loops all 16 (8 kv x 2
        // shift) in one process (ctx() paid once; each convention ~27 s).
        let z8 = t.z8().clone();
        let mut zp = vec![t.one()];
        for _ in 0..7 {
            zp.push(t.mul(zp.last().unwrap(), &z8));
        }
        let eight_inv = t.inv(&t.from_u64(8));
        let sweep_all = std::env::var("MU8_SWEEP_ALL").is_ok();
        let shifts: Vec<[usize; 3]> = if sweep_all {
            vec![[0, 0, 0], [0, 1, 0]]
        } else {
            vec![std::env::var("MU8_SHIFT")
                .map(|s| {
                    let v: Vec<usize> = s
                        .split(',')
                        .map(|x| x.trim().parse().expect("MU8_SHIFT usize"))
                        .collect();
                    assert_eq!(v.len(), 3);
                    [v[0], v[1], v[2]]
                })
                .unwrap_or([0, 0, 0])]
        };
        let kvs: Vec<usize> = if sweep_all {
            (0..8).collect()
        } else {
            vec![std::env::var("MU8_KVAN")
                .map(|s| s.trim().parse().expect("MU8_KVAN usize"))
                .unwrap_or(0)]
        };
        for &kv in &kvs {
            for &shift in &shifts {
                let m = level2_nulls(t, tables, &_es, shift);
                let ts0: Vec<El> = (0..8)
                    .map(|c| {
                        let e = if c == 7 {
                            zp[kv].clone()
                        } else {
                            zp[k[c]].clone()
                        };
                        t.mul(&m[c], &e)
                    })
                    .collect();
                // G = H(ts0)^2; const = (H(G)/8)*G; invG.
                let g = sq_all(t, &hadamard(t, &ts0));
                let hg = hadamard(t, &g);
                let const_vec: Vec<El> = (0..8)
                    .map(|c| t.mul(&t.mul(&hg[c], &eight_inv), &g[c]))
                    .collect();
                let inv_g: Vec<El> = g.iter().map(|v| t.inv(v)).collect();
                // 128 eps (mod global sign): eps[0] = +1, eps[1..8] in {+-1}^7.
                let hts0 = hadamard(t, &ts0);
                let mut target0s: Vec<Vec<El>> = Vec::with_capacity(128);
                for mask in 0..128u32 {
                    let w: Vec<El> = (0..8)
                        .map(|c| {
                            let neg = c > 0 && mask >> (c - 1) & 1 == 1;
                            if neg {
                                t.neg(&hts0[c])
                            } else {
                                hts0[c].clone()
                            }
                        })
                        .collect();
                    let u: Vec<El> = {
                        let h = hadamard(t, &w);
                        h.iter().map(|x| t.mul(x, &eight_inv)).collect()
                    };
                    let u2 = sq_all(t, &u);
                    let hu2 = hadamard(t, &u2);
                    let target0: Vec<El> = (0..8).map(|c| t.mul(&u2[c], &hu2[c])).collect();
                    target0s.push(target0);
                }
                eprintln!("definitive search: shift={shift:?} kv={kv}, 128 targets precomputed");
                // P-solve + membership.
                let mut npass = 0usize;
                let mut ncand = 0usize;
                for sign_mask in 0..256u32 {
                    let rhs: Vec<El> = (0..8)
                        .map(|c| {
                            if sign_mask >> c & 1 == 1 {
                                t.neg(&const_vec[c])
                            } else {
                                const_vec[c].clone()
                            }
                        })
                        .collect();
                    let hr = hadamard(t, &rhs);
                    let v: Vec<El> = (0..8)
                        .map(|c| t.mul(&inv_g[c], &t.mul(&hr[c], &eight_inv)))
                        .collect();
                    // all components must be squares (Euler test) for hz0 to exist
                    if !(0..8).all(|c| t.is_square(&v[c])) {
                        continue;
                    }
                    let sqrt_v: Vec<El> = v
                        .iter()
                        .map(|x| t.sqrt(x).expect("sqrt of square"))
                        .collect();
                    for sgn in 0..256u32 {
                        let hz0: Vec<El> = (0..8)
                            .map(|c| {
                                if sgn >> c & 1 == 1 {
                                    t.neg(&sqrt_v[c])
                                } else {
                                    sqrt_v[c].clone()
                                }
                            })
                            .collect();
                        ncand += 1;
                        // invert the Zset chain: z0 = H(hz0)/8; Y = H(z0^2);
                        // target0_req = H(Y^2).
                        let z0: Vec<El> = {
                            let h = hadamard(t, &hz0);
                            h.iter().map(|x| t.mul(x, &eight_inv)).collect()
                        };
                        let y = hadamard(t, &sq_all(t, &z0));
                        let target0_req = hadamard(t, &sq_all(t, &y));
                        for (ei, target0) in target0s.iter().enumerate() {
                            if (0..8).all(|c| target0_req[c] == target0[c]) {
                                npass += 1;
                                println!(
                            "DEFINITIVE PASS: sign_mask={sign_mask} sgn={sgn} eps_index={ei}"
                        );
                            }
                        }
                    }
                }
                println!(
                    "definitive search: {} candidates, {} passes (shift={shift:?} kv={kv})",
                    ncand, npass
                );
            } // shift
        } // kv (convention loop)
    }

    /// B-side = theta_B0 hypothesis (kernel-sign formulation, direct). The
    /// Zset sigma-search rejected theta^B(0) = sigma*theta_S0 (sigma in
    /// {+-1}^8); the period argument 2*Omega_B = tau+S assumed the study's
    /// tau_B is theta_g's Omega_B. This checks the alternative:
    /// theta^B(0) = theta_B0, the study's B constants at tau_B
    /// (individual_thetas candidates x {b=0, a=0} indexings). Per candidate:
    /// D = H(theta_B0); target = theta_B0*H(theta_B0^2)*theta_B0;
    /// u8 = H(D^2)/8; per eps: R = eps*u8*D^2; U^2 = H(R)/8 (sqrt shared
    /// across 256 U-signs); z_B = H(U*D^{-1})/8; G_B = H(z_B^2);
    /// check H(G_B^2) ~ target.
    #[test]
    #[ignore]
    fn b_side_theta_B0_check() {
        use crate::theta::{even_chars, individual_thetas, load_riemann, theta_squares};
        let (t, tables, es) = ctx();
        let sq = theta_squares(t, tables, &es);
        let rels = load_riemann(&tables.riemann_raw);
        let cands = individual_thetas(t, &sq, &rels);
        assert_eq!(cands.len(), 64);
        let eight_inv = t.inv(&t.from_u64(8));
        let mut passes: Vec<(usize, &'static str, u32, u32)> = Vec::new();
        for (ci, cand) in cands.iter().enumerate() {
            for (tag, pick) in [("b0", false), ("a0", true)].iter() {
                let mut tb0: Vec<El> = Vec::with_capacity(8);
                let mut ok = true;
                for c in 0..8 {
                    let ch: Char = if *pick {
                        ([0, 0, 0], [c & 1, (c >> 1) & 1, (c >> 2) & 1])
                    } else {
                        ([c & 1, (c >> 1) & 1, (c >> 2) & 1], [0, 0, 0])
                    };
                    match even_chars().iter().position(|x| *x == ch) {
                        Some(idx) => tb0.push(cand.vals[idx].clone()),
                        None => {
                            ok = false;
                            break;
                        }
                    }
                }
                if !ok {
                    continue;
                }
                let d = hadamard(t, &tb0);
                if d.iter().any(|v| t.is_zero(v)) {
                    continue;
                }
                let d2 = sq_all(t, &d);
                let htb0_sq = hadamard(t, &sq_all(t, &tb0));
                let target: Vec<El> = (0..8)
                    .map(|c| t.mul(&t.mul(&tb0[c], &htb0_sq[c]), &tb0[c]))
                    .collect();
                let u8: Vec<El> = hadamard(t, &d2)
                    .iter()
                    .map(|v| t.mul(v, &eight_inv))
                    .collect();
                let d_inv: Vec<El> = d.iter().map(|v| t.inv(v)).collect();
                for eps in 0..256u32 {
                    let r: Vec<El> = (0..8)
                        .map(|c| {
                            let s = if eps >> c & 1 == 1 {
                                t.neg(&u8[c])
                            } else {
                                u8[c].clone()
                            };
                            t.mul(&s, &d2[c])
                        })
                        .collect();
                    let u2: Vec<El> = hadamard(t, &r)
                        .iter()
                        .map(|v| t.mul(v, &eight_inv))
                        .collect();
                    let uroots = match u2.iter().map(|v| t.sqrt(v)).collect::<Option<Vec<_>>>() {
                        Some(u) => u,
                        None => continue,
                    };
                    let w: Vec<El> = uroots
                        .iter()
                        .zip(d_inv.iter())
                        .map(|(a, b)| t.mul(a, b))
                        .collect();
                    for us in 0..256u32 {
                        let sw: Vec<El> = (0..8)
                            .map(|c| {
                                if us >> c & 1 == 1 {
                                    t.neg(&w[c])
                                } else {
                                    w[c].clone()
                                }
                            })
                            .collect();
                        let zb: Vec<El> = hadamard(t, &sw)
                            .iter()
                            .map(|v| t.mul(v, &eight_inv))
                            .collect();
                        let gb = hadamard(t, &sq_all(t, &zb));
                        let lhs = hadamard(t, &sq_all(t, &gb));
                        if proj_eq(t, &lhs, &target) {
                            passes.push((ci, if *pick { "a0" } else { "b0" }, eps, us));
                            println!("PASS cand={ci} {} eps={eps:08b} us={us:08b}", tag);
                        }
                    }
                }
            }
        }
        println!("b_side_theta_B0 passes: {}", passes.len());
    }

    /// theta_g relation scan over all codomain-null candidate sources. The
    /// theta_B0 test rejected the 128 individual_thetas candidates via the
    /// Zset relation but NEVER checked them against the theta_g isogeny
    /// relation D^2 ~ H(null_A^2) = H(ts0)^2 (null_A^2 = H^{-1}(H(ts0)^2)).
    /// The definitive all-phi search only covers theta^B(0) whose
    /// D1/H(ts0) is constant -- the theta_B0 candidates can lie outside that
    /// coverage, so their theta_g status is unknown. Scan (milliseconds):
    ///   (1) 128 individual_thetas candidates x {b0, a0} indexings;
    ///   (2) constant z8 phases of ts0 (sanity: theta_g passes trivially
    ///       since D^2 picks up z8^{2j}; their eps status was decided by the
    ///       definitive/mu_8 searches -- rejected).
    #[test]
    #[ignore]
    fn theta_g_relation_candidate_scan() {
        use crate::correspondence::level2_nulls;
        use crate::theta::{even_chars, individual_thetas, load_riemann, theta_squares};
        let (t, tables, es) = ctx();
        let sols = solve_eps(tables);
        assert!(!sols.is_empty());
        let mut k = sols[0];
        if k[5] == 6 {
            for (i, v) in k.iter_mut().enumerate() {
                if i != 7 {
                    *v = (*v + 4) % 8;
                }
            }
        }
        let m = level2_nulls(t, tables, &es, [0, 0, 0]);
        let z8 = t.z8().clone();
        let mut zp = vec![t.one()];
        for _ in 0..7 {
            zp.push(t.mul(zp.last().unwrap(), &z8));
        }
        let ts0: Vec<El> = (0..8)
            .map(|c| {
                let e = if c == 7 {
                    zp[0].clone()
                } else {
                    zp[k[c]].clone()
                };
                t.mul(&m[c], &e)
            })
            .collect();
        // H(null_A^2) = H(ts0)^2.
        let g_target = sq_all(t, &hadamard(t, &ts0));
        // sanity: ts0 itself satisfies the relation trivially.
        let d_ts0_sq = sq_all(t, &hadamard(t, &ts0));
        println!(
            "sanity ts0: theta_g relation {}",
            proj_eq(t, &d_ts0_sq, &g_target)
        );
        // (1) individual_thetas candidates x {b0, a0} indexings.
        let sq = theta_squares(t, tables, &es);
        let rels = load_riemann(&tables.riemann_raw);
        let cands = individual_thetas(t, &sq, &rels);
        assert_eq!(cands.len(), 64);
        let mut npass = 0;
        for (ci, cand) in cands.iter().enumerate() {
            for (tag, pick) in [("b0", false), ("a0", true)].iter() {
                let mut tb0: Vec<El> = Vec::with_capacity(8);
                let mut ok = true;
                for c in 0..8 {
                    let ch: Char = if *pick {
                        ([0, 0, 0], [c & 1, (c >> 1) & 1, (c >> 2) & 1])
                    } else {
                        ([c & 1, (c >> 1) & 1, (c >> 2) & 1], [0, 0, 0])
                    };
                    match even_chars().iter().position(|x| *x == ch) {
                        Some(idx) => tb0.push(cand.vals[idx].clone()),
                        None => {
                            ok = false;
                            break;
                        }
                    }
                }
                if !ok {
                    continue;
                }
                let d = hadamard(t, &tb0);
                if d.iter().any(|v| t.is_zero(v)) {
                    continue;
                }
                let d2 = sq_all(t, &d);
                if proj_eq(t, &d2, &g_target) {
                    npass += 1;
                    println!("THETA_G PASS: cand={ci} {tag}");
                }
            }
        }
        // (2) constant z8 phases of ts0 (sanity: must all pass).
        let mut nphase = 0;
        for j in 0..8 {
            let tb: Vec<El> = (0..8).map(|c| t.mul(&zp[j], &ts0[c])).collect();
            let d2 = sq_all(t, &hadamard(t, &tb));
            if proj_eq(t, &d2, &g_target) {
                nphase += 1;
            }
        }
        println!(
            "theta_g relation scan: {npass}/128 candidates pass; constant-phase sanity {nphase}/8"
        );
        println!("(null_A hypothesis scan continues below)");
        // (3) null_A hypothesis scan: the derivation null_A^2 =
        // H^{-1}(H(theta_S)^2) assumed theta^B(0) = theta_S; if that
        // identification is wrong the target changes. Scan the three
        // candidate targets g_target in {H(ts0)^2 (R1), H(ts0^2) (R2:
        // null_A = ts0), H(M^2) (R3: null_A = M)} against all candidate
        // sources: the 128 thB candidates, the 8 constant phases of ts0,
        // and the 4096 mu_8 family phases (the full symmetric family).
        let m_raw = level2_nulls(t, tables, &es, [0, 0, 0]);
        let targets: [(&str, Vec<El>); 3] = [
            ("R1 H(ts0)^2", g_target.clone()),
            ("R2 H(ts0^2)", hadamard(t, &sq_all(t, &ts0))),
            ("R3 H(M^2)", hadamard(t, &sq_all(t, &m_raw))),
        ];
        // candidate sources: thB candidates (128), constant phases (8),
        // mu_8 symmetric-family phases (4096).
        let mut src_cands: Vec<(String, Vec<El>)> = Vec::new();
        for (ci, cand) in cands.iter().enumerate() {
            for (tag, pick) in [("b0", false), ("a0", true)].iter() {
                let mut tb0: Vec<El> = Vec::with_capacity(8);
                let mut ok = true;
                for c in 0..8 {
                    let ch: Char = if *pick {
                        ([0, 0, 0], [c & 1, (c >> 1) & 1, (c >> 2) & 1])
                    } else {
                        ([c & 1, (c >> 1) & 1, (c >> 2) & 1], [0, 0, 0])
                    };
                    match even_chars().iter().position(|x| *x == ch) {
                        Some(idx) => tb0.push(cand.vals[idx].clone()),
                        None => {
                            ok = false;
                            break;
                        }
                    }
                }
                if ok {
                    src_cands.push((format!("thB#{ci}{tag}"), tb0));
                }
            }
        }
        for j in 0..8 {
            let tb: Vec<El> = (0..8).map(|c| t.mul(&zp[j], &ts0[c])).collect();
            src_cands.push((format!("phase z8^{j}*ts0"), tb));
        }
        let e2_of = [0usize, 0, 1, 3];
        let e3_of = [0usize, 0, 0, 1];
        let hamming = |c: usize| (c & 1 + (c >> 1 & 1) + (c >> 2 & 1)) as usize;
        for a in 0..8usize {
            for b in 0..8usize {
                for g in 0..8usize {
                    for d in 0..8usize {
                        let tb: Vec<El> = (0..8)
                            .map(|c| {
                                let w = hamming(c);
                                let pe = (a * w + b * e2_of[w] + g * e3_of[w] + d) % 8;
                                t.mul(&zp[pe], &ts0[c])
                            })
                            .collect();
                        src_cands.push((format!("mu8 ({a},{b},{g},{d})*ts0"), tb));
                    }
                }
            }
        }
        for (tname, target) in &targets {
            let mut np = 0;
            for (sname, cand) in &src_cands {
                let d2 = sq_all(t, &hadamard(t, cand));
                if proj_eq(t, &d2, target) {
                    np += 1;
                    println!("THETA_G PASS [{tname}]: {sname}");
                }
            }
            println!(
                "[{tname}]: {np}/{} candidate-source pairs pass",
                src_cands.len()
            );
        }
    }

    /// Remark 18 bridge search (Dartois 2024 Remark 18): when the 8-torsion
    /// points T'' are unknown and only a 2-torsion kernel basis is known,
    /// the codomain nulls compute from 2^g - 1 square roots of H(S(null_A))
    /// with sign choices. Construction (null_A = ts0 by default, or M via
    /// MU8_REMARK18_NULLA=M):
    ///   G = H(null_A^2);  sqrtG[c] = sqrt(G[c]) (all components must be
    ///   squares);  D1 = eps * sqrtG,  eps in {+-1}^8 (256 sign choices);
    ///   theta^B(0) = H(D1)/8 = H(eps*sqrtG)/8.
    /// signs^2 = 1 makes D1^2 = G EXACTLY, so the eps check
    ///   H((D1*hz)^2) = +- (H(D1^2)/8)*D1^2
    /// reduces (sign-independent) to the same linear-in-V = hz0^2 P-solve as
    /// the definitive search:
    ///   P(hz0):  H(G * hz0^2) = +- const,  const = (H(G)/8)*G.
    /// Zset membership ties hz0 to eps: target(eps) = theta^B(0)^2 *
    /// H(theta^B(0)^2) (componentwise; target depends only on theta^B(0)^2),
    /// and the chain inversion z0 = H(hz0)/8, Y = H(z0^2),
    /// target_req = H(Y^2) must equal target(eps). A pass gives the bridge
    /// WITHOUT the theta_S identification (theta^B(0) = H(eps*sqrtG)/8, no
    /// free scale). ~20 s. This construction is OUTSIDE the definitive
    /// search's coverage (its D1/H(ts0) is not constant) and was not among
    /// the R2/R3 scan candidates -- genuinely untested territory.
    #[test]
    #[ignore]
    fn remark18_bridge_search() {
        use crate::correspondence::level2_nulls;
        let (t, tables, es) = ctx();
        let sols = solve_eps(tables);
        assert!(!sols.is_empty());
        let mut k = sols[0];
        if k[5] == 6 {
            for (i, v) in k.iter_mut().enumerate() {
                if i != 7 {
                    *v = (*v + 4) % 8;
                }
            }
        }
        let m = level2_nulls(t, tables, &es, [0, 0, 0]);
        let z8 = t.z8().clone();
        let mut zp = vec![t.one()];
        for _ in 0..7 {
            zp.push(t.mul(zp.last().unwrap(), &z8));
        }
        let eight_inv = t.inv(&t.from_u64(8));
        let ts0: Vec<El> = (0..8)
            .map(|c| {
                let e = if c == 7 {
                    zp[0].clone()
                } else {
                    zp[k[c]].clone()
                };
                t.mul(&m[c], &e)
            })
            .collect();
        let use_m = std::env::var("MU8_REMARK18_NULLA").as_deref() == Ok("M");
        let null_a = if use_m { m.clone() } else { ts0.clone() };
        let tag = if use_m { "M" } else { "ts0" };
        // G = H(null_A^2); every component must be a square for sqrtG.
        let g = sq_all(t, &hadamard(t, &null_a));
        let mut sqrt_g: Vec<El> = Vec::with_capacity(8);
        for c in 0..8 {
            match t.sqrt(&g[c]) {
                Some(r) => sqrt_g.push(r),
                None => {
                    println!("Remark18 [{tag}]: G[{c}] = H(null_A^2)[{c}] not a square -- construction impossible");
                    return;
                }
            }
        }
        let hg = hadamard(t, &g);
        let const_vec: Vec<El> = (0..8)
            .map(|c| t.mul(&t.mul(&hg[c], &eight_inv), &g[c]))
            .collect();
        let inv_g: Vec<El> = g.iter().map(|v| t.inv(v)).collect();
        // 256 target(eps): theta^B(0) = H(eps*sqrtG)/8; target = tb^2 * H(tb^2).
        let mut targets: Vec<Vec<El>> = Vec::with_capacity(256);
        for emask in 0..256u32 {
            let d1: Vec<El> = (0..8)
                .map(|c| {
                    if emask >> c & 1 == 1 {
                        t.neg(&sqrt_g[c])
                    } else {
                        sqrt_g[c].clone()
                    }
                })
                .collect();
            let tb: Vec<El> = {
                let h = hadamard(t, &d1);
                h.iter().map(|x| t.mul(x, &eight_inv)).collect()
            };
            let tb2 = sq_all(t, &tb);
            let htb2 = hadamard(t, &tb2);
            let target: Vec<El> = (0..8).map(|c| t.mul(&tb2[c], &htb2[c])).collect();
            targets.push(target);
        }
        eprintln!("Remark18 [{tag}]: 256 targets precomputed, P-solve starting");
        let mut npass = 0usize;
        let mut ncand = 0usize;
        for sign_mask in 0..256u32 {
            let rhs: Vec<El> = (0..8)
                .map(|c| {
                    if sign_mask >> c & 1 == 1 {
                        t.neg(&const_vec[c])
                    } else {
                        const_vec[c].clone()
                    }
                })
                .collect();
            let hr = hadamard(t, &rhs);
            let v: Vec<El> = (0..8)
                .map(|c| t.mul(&inv_g[c], &t.mul(&hr[c], &eight_inv)))
                .collect();
            if !(0..8).all(|c| t.is_square(&v[c])) {
                continue;
            }
            let sqrt_v: Vec<El> = v
                .iter()
                .map(|x| t.sqrt(x).expect("sqrt of square"))
                .collect();
            for sgn in 0..256u32 {
                let hz0: Vec<El> = (0..8)
                    .map(|c| {
                        if sgn >> c & 1 == 1 {
                            t.neg(&sqrt_v[c])
                        } else {
                            sqrt_v[c].clone()
                        }
                    })
                    .collect();
                ncand += 1;
                let z0: Vec<El> = {
                    let h = hadamard(t, &hz0);
                    h.iter().map(|x| t.mul(x, &eight_inv)).collect()
                };
                let y = hadamard(t, &sq_all(t, &z0));
                let target_req = hadamard(t, &sq_all(t, &y));
                for (ei, target) in targets.iter().enumerate() {
                    if (0..8).all(|c| target_req[c] == target[c]) {
                        npass += 1;
                        println!(
                            "REMARK18 PASS [{tag}]: eps_mask={ei} sign_mask={sign_mask} sgn={sgn}"
                        );
                    }
                }
            }
        }
        println!("Remark18 [{tag}]: {ncand} candidates, {npass} passes");
    }
}
