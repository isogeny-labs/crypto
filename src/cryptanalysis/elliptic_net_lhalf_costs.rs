//! Exact cost-frontier helpers for the elliptic-net \(L[1/2]\) ECDLP paper.
//!
//! Model (16 December 2026 preprint, `build/cost.tex`, eq. `clockfinal`):
//! ```text
//!   log2 T <= SM * (Y^{A+o(1)} n^{(v+o(1))d} + Y^{R+o(1)}),
//!   d ~ t sqrt(n/log2 n),  log2 Y = (1/t + o(1)) X_n.
//! ```
//! The leading constant is `c(A,v,R) = min_{t>0} max(A/t + v t, R/t)`:
//! `2 sqrt(A v)` when `R <= 2 A`, otherwise `R sqrt(v/(R-A))`.
//! The current paper has `(A,v,R) = (6, 1/2, 10)` and gives `sqrt(12)`.
//! This module is the native Rust replacement for the imported constant and
//! small-space numerical checks.

/// Exponent profile `max(A/t + v t, R/t)`.
pub fn profile(a: f64, v: f64, r: f64, t: f64) -> f64 {
    (a / t + v * t).max(r / t)
}

/// Closed-form minimizer value of [`profile`] for `a,v,r > 0`.
pub fn leading_constant(a: f64, v: f64, r: f64) -> f64 {
    if r <= 2.0 * a {
        2.0 * (a * v).sqrt()
    } else {
        r * (v / (r - a)).sqrt()
    }
}

/// Optimal dimension parameter `t` for [`profile`].
pub fn optimal_t(a: f64, v: f64, r: f64) -> f64 {
    if r <= 2.0 * a {
        (a / v).sqrt()
    } else {
        ((r - a) / v).sqrt()
    }
}

/// Golden-section minimization of [`profile`] in `log t`, used to cross-check
/// the closed form numerically.
pub fn grid_min_constant(a: f64, v: f64, r: f64) -> (f64, f64) {
    let phi = (5.0f64.sqrt() - 1.0) / 2.0;
    let mut lo = 1e-3f64.ln();
    let mut hi = 1e5f64.ln();
    for _ in 0..160 {
        let m1 = lo + (1.0 - phi) * (hi - lo);
        let m2 = lo + phi * (hi - lo);
        if profile(a, v, r, m1.exp()) < profile(a, v, r, m2.exp()) {
            hi = m2;
        } else {
            lo = m1;
        }
    }
    let t = ((lo + hi) / 2.0).exp();
    (profile(a, v, r, t), t)
}

/// `sqrt(10)` sufficient condition in the current `R=10` model for
/// `A = 6 - delta`, `v = 1/2 - eps`.
pub fn meets_sqrt10_r10(delta: f64, eps: f64) -> bool {
    delta + 12.0 * eps - 2.0 * delta * eps >= 1.0 - 1e-12
}

/// `c = 3` sufficient condition in the current `R=10` model.
pub fn meets_three_r10(delta: f64, eps: f64) -> bool {
    if delta <= 1.0 {
        delta + 12.0 * eps - 2.0 * delta * eps >= 1.5 - 1e-12
    } else {
        9.0 * delta + 100.0 * eps >= 14.0 - 1e-12
    }
}

/// Special-case odd-block corollary: with `b <= (gamma + o(1)) n`,
/// `c <= sqrt(12 gamma)`.
pub fn odd_block_constant(gamma: f64) -> f64 {
    (12.0 * gamma).sqrt()
}

/// Dense single-tape cost profile from the 16 Dec paper:
/// `SM (Y^10 + Y^6 n^{d/2})`.
pub fn dense_profile(alpha: f64) -> f64 {
    (10.0 / alpha).max(6.0 / alpha + alpha / 2.0)
}

/// Streaming/small-space cost profile: `SM (Y^12 + Y^6 n^{d/2})`.
/// The extra `Y^2` simulation factor is `2^{O(sqrt n)} = 2^{o(X_n)}`.
pub fn streaming_profile(alpha: f64) -> f64 {
    (12.0 / alpha).max(6.0 / alpha + alpha / 2.0)
}

/// Normalized logarithmic space exponent for the dense array proof:
/// `log2 S / X_n -> 2/alpha`.
pub fn dense_space_exponent(alpha: f64) -> f64 {
    2.0 / alpha
}

#[cfg(test)]
mod tests {
    use super::*;

    fn close(a: f64, b: f64, tol: f64) -> bool {
        (a - b).abs() <= tol
    }

    #[test]
    fn current_paper_at_sqrt12_and_frontier_endpoints() {
        let root12 = 12.0f64.sqrt();
        assert!(close(profile(6.0, 0.5, 10.0, root12), root12, 1e-12));
        assert!(close(leading_constant(6.0, 0.5, 10.0), root12, 1e-12));
        // sqrt(10) endpoints in current R=10 model
        assert!(close(
            profile(5.0, 0.5, 10.0, 10.0f64.sqrt()),
            10.0f64.sqrt(),
            1e-12
        ));
        assert!(close(
            leading_constant(5.0, 0.5, 10.0),
            10.0f64.sqrt(),
            1e-12
        ));
        assert!(close(
            profile(6.0, 5.0 / 12.0, 10.0, (72.0f64 / 5.0).sqrt()),
            10.0f64.sqrt(),
            1e-12
        ));
        // c = 3 endpoints
        assert!(close(profile(6.0, 3.0 / 8.0, 10.0, 4.0), 3.0, 1e-12));
        assert!(close(
            profile(40.0 / 9.0, 0.5, 10.0, 10.0 / 3.0),
            3.0,
            1e-12
        ));
        assert!(close(
            profile(4.0, 0.5, 10.0, 12.0f64.sqrt()),
            5.0 / 3.0f64.sqrt(),
            1e-10
        ));
    }

    #[test]
    fn closed_form_matches_grid_minimization() {
        for &r in &[8.0, 10.0, 12.0] {
            for &a in &[2.5, 4.0, 5.0, 6.0] {
                for &v in &[0.25, 0.375, 0.5] {
                    let (grid, _) = grid_min_constant(a, v, r);
                    assert!(
                        close(grid, leading_constant(a, v, r), 1e-7),
                        "a={a} v={v} r={r} grid={grid} closed={}",
                        leading_constant(a, v, r)
                    );
                    let t = optimal_t(a, v, r);
                    assert!(close(profile(a, v, r, t), leading_constant(a, v, r), 1e-10));
                }
            }
        }
    }

    #[test]
    fn frontier_conditions() {
        assert!(meets_sqrt10_r10(1.0, 0.0)); // A=5, v=1/2
        assert!(meets_sqrt10_r10(0.0, 1.0 / 12.0)); // A=6, v=5/12
        assert!(!meets_sqrt10_r10(0.0, 0.08));
        assert!(meets_three_r10(0.0, 0.125)); // A=6, v=3/8
        assert!(meets_three_r10(14.0 / 9.0, 0.0)); // A=40/9, v=1/2
        assert!(meets_three_r10(2.0, 0.0)); // A=4, v=1/2
        assert!(!meets_three_r10(0.5, 0.0));
        // old R=12 roadmap condition delta + 16 eps >= 2
        assert!(0.0 + 16.0 * 0.125 >= 2.0 - 1e-12);
    }

    #[test]
    fn effective_block_and_small_space_constants() {
        assert!(close(odd_block_constant(5.0 / 6.0), 10.0f64.sqrt(), 1e-12));
        assert!(close(odd_block_constant(3.0 / 4.0), 3.0, 1e-12));
        assert!(close(odd_block_constant(0.5), 6.0f64.sqrt(), 1e-12));
        assert!(close(odd_block_constant(1.0 / 3.0), 2.0, 1e-12));
        let root12 = 12.0f64.sqrt();
        assert!(close(dense_profile(root12), root12, 1e-12));
        assert!(close(streaming_profile(root12), root12, 1e-12));
        assert!(close(dense_space_exponent(root12), 2.0 / root12, 1e-12));
        // square-root space has normalized log exponent zero
        assert!(dense_space_exponent(root12) > 0.0);
    }
}
