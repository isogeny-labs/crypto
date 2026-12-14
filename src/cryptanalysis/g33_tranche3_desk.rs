//! G33 Tranche-3 desk-screen probes (plan
//! `Research_Goals_20261122_Prime_Field_Ic_Tranche3.md`, worked 2026-12-14).
//!
//! G33-009 — Waring / CP low-rank splitting of `S₄` and `S₅` on `a = 0`
//! curves. The cheapest falsifier: construct the exact `(x₁, x₂)` vs
//! `(x₃, …, x_Q)` flattening matrix of `S₄` (degree 4 per variable, 25×25)
//! and `S₅` (degree 8 per variable, 81×729) over `F_p` for the `a = 0`,
//! `a = −3` and generic shapes, and compute the exact rank.
//!
//! Kill criterion (plan §2): rank equals the full degree-box dimension (no
//! compression). Promotion: rank drops by `≥ 2×` on `a = 0` or `a = −3`
//! relative to the generic shape.
//!
//! All arithmetic is exact mod `p`, built on the module's verified Semaev
//! construction ([`crate::cryptanalysis::semaev_prime_poly`]); the dense
//! polynomial is cross-checked against [`semaev_prime_poly::Curve::summation`]
//! at off-grid points before any rank is reported. No randomness is used:
//! every input is a fixed constant, so no seed manifest is owed
//! (`docs/experiment-seeds.md` applies to randomized experiments).

use super::semaev_prime_poly::{Curve, Fp, MPoly};

/// `S_{m+1}` in `n = m + 1` variables as a dense [`MPoly`], by evaluation on
/// the grid `{0, …, 2^{n−2}}^n` and tensor interpolation (the module's
/// recursion, not a new one).
fn summation_poly_n(curve: &Curve, n: usize) -> MPoly {
    assert!((3..=5).contains(&n), "dense S_n built for n = 3..5 variables");
    let d = 1usize << (n - 2);
    let side = d + 1;
    let m = n - 1; // summands passed to `summation`; the last variable is `z`
    let total = side.pow(n as u32);
    let mut grid = vec![0u64; total];
    let mut xs = vec![0u64; n];
    for (idx, slot) in grid.iter_mut().enumerate() {
        let mut r = idx;
        for x in xs.iter_mut() {
            *x = (r % side) as u64;
            r /= side;
        }
        let z = xs[n - 1];
        *slot = curve.summation(&xs[..m], z);
    }
    MPoly::interpolate_grid(curve.f, n, d, grid)
}

/// Exact rank of a matrix over `F_p` by Gaussian elimination. `rows` is
/// consumed; returns `(rank, rows, cols)`.
pub fn rank_mod_p(f: Fp, rows: &mut [Vec<u64>], cols: usize) -> usize {
    let mut rank = 0usize;
    let mut pivot_col = 0usize;
    for r in 0..rows.len() {
        // find a pivot in columns `pivot_col..`
        let mut pivot = None;
        for c in pivot_col..cols {
            if rows[r][c] != 0 {
                pivot = Some(c);
                break;
            }
        }
        let Some(pc) = pivot else { continue };
        let inv = f.inv(rows[r][pc]);
        for v in rows[r].iter_mut() {
            *v = f.mul(*v, inv);
        }
        for (i, row) in rows.iter_mut().enumerate() {
            if i != r && row[pc] != 0 {
                let factor = row[pc];
                for c in pc..cols {
                    row[c] = f.sub(row[c], f.mul(factor, rows[r][c]));
                }
            }
        }
        rows.swap(r, rank);
        pivot_col = pc + 1;
        rank += 1;
        if pivot_col == cols {
            break;
        }
    }
    rank
}

/// The `(x₁, x₂) | (x₃, …, x_n)` flattening rank of a dense `S_n`, together
/// with the full degree-box dimension `(deg+1)² × (deg+1)^{n−2}` and the
/// number of nonzero coefficients (monomial count).
///
/// The left block is `(x₁, x₂)` (the pair the two-quadratic resultant
/// structure lives on); the right block is the remaining variables.
pub fn flatten_rank(curve: &Curve, n: usize) -> FlattenReport {
    let poly = summation_poly_n(curve, n);
    let deg = poly.deg;
    let side = deg + 1;
    let left = 2usize;
    let right = n - left;
    let rows_n = side.pow(left as u32);
    let cols_n = side.pow(right as u32);

    // row index: (a, b) for x1^a x2^b, column-major over the right variables.
    let mut matrix: Vec<Vec<u64>> = Vec::with_capacity(rows_n);
    for a in 0..side {
        for b in 0..side {
            let mut row = vec![0u64; cols_n];
            for c in 0..cols_n {
                // decode c into the right-variable exponents (x3..xn)
                let mut r = c;
                let mut exps = vec![0usize; n];
                for v in (left..n).rev() {
                    exps[v] = r % side;
                    r /= side;
                }
                exps[0] = a;
                exps[1] = b;
                row[c] = poly.coeff(&exps);
            }
            matrix.push(row);
        }
    }
    let monomials = poly.support().len();
    let rank = rank_mod_p(curve.f, &mut matrix, cols_n);
    FlattenReport {
        n,
        deg,
        rows_n,
        cols_n,
        rank,
        full_rank: rows_n.min(cols_n),
        monomials,
    }
}

/// One flattening measurement.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct FlattenReport {
    /// number of variables of the summation polynomial
    pub n: usize,
    /// degree in each variable (`2^{n−2}`)
    pub deg: usize,
    /// flattening rows (monomials of the left block)
    pub rows_n: usize,
    /// flattening columns (monomials of the right block)
    pub cols_n: usize,
    /// exact rank over `F_p`
    pub rank: usize,
    /// `min(rows, cols)`: the full degree-box dimension
    pub full_rank: usize,
    /// nonzero coefficients of the dense polynomial (monomial count)
    pub monomials: usize,
}

/// The three curve shapes the plan names, on a toy prime.
pub fn plan_shapes(p: u64) -> [(&'static str, Curve); 3] {
    let b_generic = 12345 % p;
    [
        ("a=0 (secp256k1 shape)", Curve::new(p, 0, 7)),
        ("a=-3", Curve::new(p, p.wrapping_sub(3), b_generic)),
        ("generic (a,b)", Curve::new(p, 23456 % p, b_generic)),
    ]
}

#[cfg(test)]
mod tests {
    use super::*;

    /// The dense `S_n` agrees with the recursion's evaluator at off-grid
    /// points (the grid only ever sees `{0..deg}`; these probes do not).
    #[test]
    fn dense_matches_evaluator_off_grid() {
        for p in [10007u64, 65537] {
            for (name, curve) in plan_shapes(p) {
                let _ = name;
                for n in [3usize, 4, 5] {
                    let poly = summation_poly_n(&curve, n);
                    let probes: Vec<Vec<u64>> = match n {
                        3 => vec![vec![101, 202, 303]],
                        4 => vec![vec![101, 202, 303, 404]],
                        _ => vec![vec![101, 202, 303, 404, 505]],
                    };
                    for xs in probes {
                        let m = n - 1;
                        let z = xs[n - 1];
                        assert_eq!(
                            poly.eval(&xs),
                            curve.summation(&xs[..m], z),
                            "S_{n} mismatch on p={p}"
                        );
                    }
                }
            }
        }
    }

    /// G33-009 falsifier: exact flattening ranks and monomial counts for the
    /// three plan shapes, `S₄` and `S₅`, on two toy primes. Deterministic.
    #[test]
    fn flatten_ranks_s4_s5_three_shapes() {
        for p in [10007u64, 65537] {
            for (name, curve) in plan_shapes(p) {
                for n in [4usize, 5] {
                    let rep = flatten_rank(&curve, n);
                    println!(
                        "p={p} {name} S{n}: rank {}/{} ({}x{}), monomials {}",
                        rep.rank, rep.full_rank, rep.rows_n, rep.cols_n, rep.monomials
                    );
                    // The rank can never exceed min(rows, cols); recorded for
                    // the report. Kill/promotion is read off the printed table.
                    assert!(rep.rank <= rep.full_rank);
                    assert!(rep.monomials <= rep.rows_n * rep.cols_n);
                }
                // S₃ calibration: degree 2 per variable, flattening
                // (x1)|(x2,x3) is 3x9 — rank must be 3 (degree in x1).
                let s3 = summation_poly_n(&curve, 3);
                let mut rows: Vec<Vec<u64>> = (0..3usize)
                    .map(|a| {
                        (0..9usize)
                            .map(|c| {
                                let b = c / 3;
                                let cc = c % 3;
                                s3.coeff(&[a, b, cc])
                            })
                            .collect()
                    })
                    .collect();
                let r3 = rank_mod_p(curve.f, &mut rows, 9);
                assert_eq!(r3, 3, "S3 (x1)|(x2,x3) calibration rank on {name}");
            }
        }
    }

    /// The two-quadratic Sylvester structure: every monomial of `S₄` factors
    /// as (monomial of some `c_i c_j`) × (monomial of some `e_k e_l`), so the
    /// flattening rank is bounded by 6 on every shape. This is the desk-side
    /// prediction the measured rank is checked against.
    #[test]
    fn s4_flatten_rank_at_most_six() {
        for p in [10007u64, 65537] {
            for (_name, curve) in plan_shapes(p) {
                let rep = flatten_rank(&curve, 4);
                assert!(
                    rep.rank <= 6,
                    "S4 flattening rank {} exceeds the Sylvester bound 6 (p={p})",
                    rep.rank
                );
            }
        }
    }
}
