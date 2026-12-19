//! T4 feasibility scan: which primes `ell` and extension degrees `k` admit a
//! nontrivial Weil-pairing verification of the (2,2,2)-isogeny over
//! F_{47^k}?
//!
//! A nontrivial pairing check `e_B(Psi(x), Psi(y)) = e_J(x, y)^{deg Phi}`
//! needs the Weil pairing of F_{47^k}-rational ell-torsion to land in
//! mu_ell(F_{47^k}) = mu_{gcd(ell, 47^k - 1)} (Galois-equivariance:
//! `e(x,y)^{47^k} = e(x^{phi^k}, y^{phi^k}) = e(x,y)` for F_{47^k}-rational
//! x, y), so BOTH conditions must hold simultaneously:
//!
//!   (a) rank(ell, k) := dim J[ell](F_{47^k}) = nullity(Phi^k - I mod ell) >= 2,
//!   (b) ell | 47^k - 1.
//!
//! Phi = integer companion matrix of the Frobenius charpoly
//!
//!   f(T) = T^6 - 7T^5 + 53T^4 - 375T^3 + 2491T^2 - 15463T + 103823
//!
//! frozen from the #X(F_47^k) counts (k <= 3) in `instance::EXPECTED_L`;
//! `#J(F_{47^k}) = det(I - Phi^k)`.
//!
//! Frozen scan result (asserted by `t4_usable_pairs_matches_frozen_result`):
//!
//!   usable (ell, k) = {(3,8), (7,6), (13,4), (13,8), (17,4), (17,8), (23,8)};
//!   T4 toy target (ell=13, k=4) primary, (17,4) fallback; both k = 4,
//!   inside the ff.rs degree-4 cap (El4, ExtField::new(_, 4)). The k = 6 and
//!   k = 8 pairs would still need a taller tower.
//!
//! Companion matrix convention: f(T) = T^6 + a5 T^5 + ... + a0 monic; the
//! companion M has M[i][i+1] = 1 (i < 5) and last row [-a0, -a1, ..., -a5]
//! = [-e6, e5, -e4, e3, -e2, e1] (the row order the integer #J computation
//! that reproduced 90523 used; an earlier buggy rank table had it reversed).

use crate::instance;

/// Integer companion matrix of the frozen Frobenius charpoly
/// (`instance::EXPECTED_L`): last row `[-a0, -a1, ..., -a5]`.
pub fn frobenius_companion() -> [[i64; 6]; 6] {
    let mut m = [[0i64; 6]; 6];
    for i in 0..5 {
        m[i][i + 1] = 1;
    }
    for j in 0..6 {
        // coefficient of T^j in EXPECTED_L (high-to-low) is EXPECTED_L[6 - j];
        // companion last row entry is its negation.
        m[5][j] = -(instance::EXPECTED_L[6 - j] as i64);
    }
    m
}

pub fn mat_mul_exact(a: &[[i64; 6]; 6], b: &[[i64; 6]; 6]) -> [[i64; 6]; 6] {
    let mut c = [[0i64; 6]; 6];
    for i in 0..6 {
        for j in 0..6 {
            let mut s = 0i64;
            for k in 0..6 {
                s += a[i][k] * b[k][j];
            }
            c[i][j] = s;
        }
    }
    c
}

pub fn mat_sub_id(m: &[[i64; 6]; 6]) -> [[i64; 6]; 6] {
    let mut r = *m;
    for i in 0..6 {
        r[i][i] -= 1;
    }
    r
}

pub fn mat_pow(m: &[[i64; 6]; 6], k: usize) -> [[i64; 6]; 6] {
    let mut r = [[0i64; 6]; 6];
    for i in 0..6 {
        r[i][i] = 1;
    }
    let mut b = *m;
    let mut e = k;
    while e > 0 {
        if e & 1 == 1 {
            r = mat_mul_exact(&r, &b);
        }
        b = mat_mul_exact(&b, &b);
        e >>= 1;
    }
    r
}

/// Bareiss fraction-free elimination over the integers.
pub fn det_bareiss(m: &[[i64; 6]; 6]) -> i128 {
    let mut a: Vec<Vec<i128>> = m.iter().map(|r| r.iter().map(|&x| x as i128).collect()).collect();
    let mut prev = 1i128;
    let mut sign = 1i32;
    for c in 0..6 {
        let mut p = c;
        while p < 6 && a[p][c] == 0 {
            p += 1;
        }
        if p == 6 {
            return 0;
        }
        if p != c {
            a.swap(c, p);
            sign = -sign;
        }
        for r in c + 1..6 {
            for j in c + 1..6 {
                let num = a[r][j] * a[c][c] - a[r][c] * a[c][j];
                assert_eq!(num % prev, 0, "Bareiss divisibility");
                a[r][j] = num / prev;
            }
            a[r][c] = 0;
        }
        prev = a[c][c];
    }
    (sign as i128) * a[5][5]
}

/// determinant of `m` mod `n` (entries need not be reduced).
pub fn det_mod(m: &[[i64; 6]; 6], n: i64) -> i64 {
    let mut af = [[0i64; 6]; 6];
    for i in 0..6 {
        for j in 0..6 {
            af[i][j] = ((m[i][j] % n) + n) % n;
        }
    }
    laplace_det_mod(&af, n)
}

/// 6x6 determinant by permutation expansion (720 terms), mod `n`, with
/// sign = (-1)^inv(sigma) accumulated incrementally (inversions against
/// already-placed rows).
fn laplace_det_mod(a: &[[i64; 6]], n: i64) -> i64 {
    fn rec(
        pos: usize,
        idx: &mut [usize; 6],
        used: &mut [bool; 6],
        inv: usize,
        a: &[[i64; 6]],
        n: i64,
        total: &mut i64,
    ) {
        if pos == 6 {
            let mut s = 1i128;
            for i in 0..6 {
                s = s * (a[i][idx[i]] as i128) % (n as i128);
            }
            let term = if inv % 2 == 0 { s } else { (n as i128 - s) % (n as i128) };
            *total = (*total + term as i64) % n;
            return;
        }
        for j in 0..6 {
            if !used[j] {
                let mut add = 0usize;
                for i in 0..pos {
                    if idx[i] > j {
                        add += 1;
                    }
                }
                used[j] = true;
                idx[pos] = j;
                rec(pos + 1, idx, used, inv + add, a, n, total);
                used[j] = false;
            }
        }
    }
    let mut idx = [0usize; 6];
    let mut used = [false; 6];
    let mut total = 0i64;
    rec(0, &mut idx, &mut used, 0, a, n, &mut total);
    ((total % n) + n) % n
}

/// nullity of `m` mod `ell` (Gaussian elimination over F_ell).
pub fn nullity_mod(m: &[[i64; 6]; 6], ell: i64) -> usize {
    let mut a = vec![vec![0i64; 6]; 6];
    for i in 0..6 {
        for j in 0..6 {
            a[i][j] = ((m[i][j] % ell) + ell) % ell;
        }
    }
    let mut rank = 0usize;
    let mut row = 0usize;
    for c in 0..6 {
        let mut p = None;
        for r in row..6 {
            if a[r][c] != 0 {
                p = Some(r);
                break;
            }
        }
        let Some(p) = p else { continue };
        a.swap(row, p);
        let inv = mod_inv(a[row][c], ell);
        for j in 0..6 {
            a[row][j] = (a[row][j] * inv) % ell;
        }
        for r in 0..6 {
            if r != row && a[r][c] != 0 {
                let f = a[r][c];
                for j in 0..6 {
                    a[r][j] = ((a[r][j] - f * a[row][j]) % ell + ell) % ell;
                }
            }
        }
        row += 1;
        rank += 1;
    }
    6 - rank
}

/// inverse of `a` mod `m` via extended gcd.
pub fn mod_inv(a: i64, m: i64) -> i64 {
    let mut old_r = ((a % m) + m) % m;
    let mut r = m;
    let mut old_s = 1i64;
    let mut s = 0i64;
    while r != 0 {
        let q = old_r / r;
        let t = old_r - q * r;
        old_r = r;
        r = t;
        let t2 = old_s - q * s;
        old_s = s;
        s = t2;
    }
    ((old_s % m) + m) % m
}

pub fn pow_mod(b: i64, e: u32, m: i64) -> i64 {
    let mut r = 1i64;
    let mut b = b % m;
    let mut e = e;
    while e > 0 {
        if e & 1 == 1 {
            r = (r * b) % m;
        }
        b = (b * b) % m;
        e >>= 1;
    }
    r
}

#[cfg(test)]
mod tests {
    use super::*;

    /// Frozen cross-checks: the companion matrix of `EXPECTED_L` reproduces
    /// #J(F_47) = 90523 and the k = 2, 3 factorizations; the Laplace det-mod
    /// agrees with the Bareiss det on the same matrices.
    #[test]
    fn t4_frobenius_cross_checks() {
        let phi = frobenius_companion();
        let d1 = det_bareiss(&mat_sub_id(&phi));
        assert_eq!(d1, instance::EXPECTED_J_ORDER, "#J(F_47) must be 90523 (frozen)");
        let phi2 = mat_mul_exact(&phi, &phi);
        let d2 = det_bareiss(&mat_sub_id(&phi2));
        assert_eq!(
            d2,
            90523 * 7 * 13 * 17 * 79,
            "#J(F_47^2) factorization (frozen)"
        );
        let phi3 = mat_mul_exact(&phi2, &phi);
        let d3 = det_bareiss(&mat_sub_id(&phi3));
        assert_eq!(d3, 49 * 43 * 529338040219, "#J(F_47^3) factorization (frozen)");

        // det_mod (Laplace) vs Bareiss on the same matrices
        for (k, exact) in [(1usize, d1), (2, d2), (3, d3)] {
            let m = match k {
                1 => &phi,
                2 => &phi2,
                _ => &phi3,
            };
            let minus = mat_sub_id(m);
            for &n in &[7i64, 9, 49, 343, 121] {
                let got = det_mod(&minus, n);
                let want = (((exact % n as i128) + n as i128) % n as i128) as i64;
                assert_eq!(got, want, "det_mod(k={k}, n={n}) = {got} != {want}");
            }
        }
    }

    /// T4 scan: usable (ell, k) pairs for the Weil-pairing check, with the
    /// rank <= v_ell(#J(F_{47^k})) cross-check baked in (ell-Sylow argument:
    /// J(F_q)[ell] = (Z/ell)^r is a subgroup of the ell-Sylow, whose order is
    /// ell^{sum a_i} >= ell^r; v_ell capped at 3 via det mod ell^3).
    /// ell = p = 47 is excluded from the cross-check: char-p torsion is not
    /// etale, so the companion nullity is not the torsion rank there.
    #[test]
    fn t4_usable_pairs_matches_frozen_result() {
        let phi = frobenius_companion();
        let p = instance::P as i64;
        let primes: Vec<i64> = vec![
            3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37, 41, 43, 47, 53, 59, 61, 67, 71, 73, 79, 83,
            89, 97,
        ];
        let kmax = 8usize;

        let mut usable: Vec<(i64, usize)> = Vec::new();
        for &ell in &primes {
            for k in 1..=kmax {
                let pk = mat_pow(&phi, k);
                let minus = mat_sub_id(&pk);
                let r = nullity_mod(&minus, ell);
                let ell3 = ell * ell * ell;
                let v = if det_mod(&minus, ell3) == 0 {
                    3
                } else if det_mod(&minus, ell * ell) == 0 {
                    2
                } else if det_mod(&minus, ell) == 0 {
                    1
                } else {
                    0
                };
                assert!(
                    r > 3 || r <= v as usize || ell == 47,
                    "rank {r} > v_ell {v} for ell={ell}, k={k}"
                );
                let divides = pow_mod(p, k as u32, ell) == 1;
                if r >= 2 && divides {
                    usable.push((ell, k));
                }
            }
        }

        // Frozen result: T4 toy target (13, 4) primary, (17, 4) fallback;
        // both k = 4, inside the ff.rs degree-4 cap (El4, ExtField::new(_, 4)).
        assert_eq!(
            usable,
            vec![(3, 8), (7, 6), (13, 4), (13, 8), (17, 4), (17, 8), (23, 8)],
            "T4 usable (ell, k) set changed -- re-derive before trusting the gate"
        );
    }
}