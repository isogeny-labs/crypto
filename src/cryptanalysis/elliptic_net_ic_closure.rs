//! Exponent-level closure of the net-evaluation route into prime-field index
//! calculus.
//!
//! Background. PR #8504 proved that elliptic nets and Semaev's summation
//! polynomials are the same object -- for `m = 3`, exactly
//! `S_3(x_1,x_2,x_3) = prod_{eps in {±1}^3 / ±1} W_eps(P_1,P_2,P_3)` with no
//! extra factor -- and concluded that this buys index calculus nothing new.
//! Two of its three sub-arguments are airtight: the *solving* route eliminates
//! back to `S_{m+1}` leaving the solving degree unchanged, and the EDS-residue
//! route was closed negatively earlier. The third was asserted rather than
//! argued: that the net's genuine advantage -- evaluating `S_m` in `O(m)` field
//! operations through the recurrence, instead of expanding a polynomial of
//! degree `2^{m-2}` per variable -- cannot matter because "the bottleneck of
//! index calculus on prime-field curves is not evaluation".
//!
//! This module makes that an obstruction.
//!
//! The argument. Let `F` be a factor base on `E(F_q)` and consider `m`-term
//! decompositions `R = P_1 + ... + P_m` with `P_i in F`. For a constant
//! fraction of targets `R` to possess *any* such decomposition one needs
//!
//! ```text
//!     |F|^m / (m! q)  >~  1,      i.e.   |F|^m  >~  m! q .
//! ```
//!
//! `|F|^m` is precisely the size of the tuple space that an enumerate-and-test
//! route must traverse. Hence its cost is bounded below by `m! q`, whereas
//! Pollard rho costs `sqrt(pi q / 4)` group operations. The `m`-dependence
//! cancels identically: raising `m` shrinks the admissible `|F|` by exactly the
//! factor that keeps `|F|^m` pinned at `m! q`.
//!
//! The bound is deliberately generous to the attacker -- the decomposition test
//! is free, solving costs nothing, there is no linear algebra -- and it is
//! balance-free, assuming nothing about how `|F|` is chosen. It therefore holds
//! a fortiori for any real implementation.
//!
//! Consequence: no speed-up to *evaluating* the decomposition predicate, by
//! nets or by anything else, can yield a prime-field ECDLP improvement. What
//! must change is the *solving* cost, which #8504 showed the net leaves alone.
//!
//! Scope. This closes the "test" mechanism. It does **not** close the "sum"
//! mechanism of Zhang's section 5, which evaluates an aggregate over an
//! exponentially large index set through the Tate-curve theta structure without
//! visiting each term, so the enumeration floor does not apply to it. Nor does
//! it bear on the cube-root goal, whose relation source is not an `m`-term
//! factor-base decomposition. Every statement here is `[pcc:unverified]`.

/// `log2` of Pollard rho's expected group-operation count, `sqrt(pi N / 4)`,
/// for a group of order `N = 2^log2_n`.
pub fn rho_log2(log2_n: f64) -> f64 {
    0.5 * log2_n + 0.5 * (std::f64::consts::PI / 4.0).log2()
}

/// `log2(m!)`, exactly summed in floating point from integer factors.
pub fn log2_factorial(m: u32) -> f64 {
    (1..=m).map(|k| (k as f64).log2()).sum()
}

/// `log2` of the enumeration floor `m! q`: the least tuple-space size for which
/// a constant fraction of targets has an `m`-term decomposition at all, and
/// therefore a lower bound on any enumerate-and-test route's cost.
pub fn enumeration_floor_log2(m: u32, log2_q: f64) -> f64 {
    assert!(m >= 1, "m-term decomposition needs m >= 1");
    log2_q + log2_factorial(m)
}

/// The least `log2 |F|` consistent with decompositions existing, i.e. the
/// solution of `|F|^m = m! q`.
pub fn min_factor_base_log2(m: u32, log2_q: f64) -> f64 {
    enumeration_floor_log2(m, log2_q) / (m as f64)
}

/// How much the free-test route loses to matched rho, in `log2` units.
/// Positive means the test route is worse.
pub fn test_route_loss_log2(m: u32, log2_q: f64) -> f64 {
    enumeration_floor_log2(m, log2_q) - rho_log2(log2_q)
}

/// Solve-regime reference at the standard balance `|F| = q^{1/(m+1)}`
/// (PR #8504 / Gaudry-Diem). Returns `(log2 |F|, log2 trials, log2 linear
/// algebra)`, with `trials = |F| * m! * q / |F|^m` and linear algebra `|F|^2`.
/// Nets do not change any of these: the net system eliminates back to
/// `S_{m+1}`, so only the per-trial solving cost -- excluded here -- is at
/// issue, and its degree data are unchanged.
pub fn solve_regime_log2(m: u32, log2_q: f64) -> (f64, f64, f64) {
    let lf = log2_q / ((m + 1) as f64);
    let trials = lf + log2_factorial(m) + log2_q - (m as f64) * lf;
    (lf, trials, 2.0 * lf)
}

#[cfg(test)]
mod tests {
    use super::*;

    const SIZES: [f64; 5] = [64.0, 131.0, 160.0, 256.0, 384.0];

    #[test]
    fn enumeration_floor_is_q_up_to_the_factorial() {
        // The m-dependence cancels: the floor exceeds log2 q by exactly
        // log2(m!), never by anything that grows with the field.
        for &lq in SIZES.iter() {
            for m in 1..=8u32 {
                let f = enumeration_floor_log2(m, lq);
                assert!((f - lq - log2_factorial(m)).abs() < 1e-9);
                // and the m! slack is tiny against the field size
                assert!(log2_factorial(m) < 16.0);
            }
        }
    }

    #[test]
    fn min_factor_base_shrinks_exactly_as_m_grows() {
        // |F|^m stays pinned at m! q, so log2|F| ~ (log2 q)/m.
        let lq = 131.0;
        for m in 2..=6u32 {
            let lf = min_factor_base_log2(m, lq);
            assert!(((m as f64) * lf - enumeration_floor_log2(m, lq)).abs() < 1e-9);
        }
        assert!(min_factor_base_log2(2, lq) > min_factor_base_log2(6, lq));
    }

    #[test]
    fn free_test_loses_to_rho_by_a_square_root_at_every_size_and_m() {
        for &lq in SIZES.iter() {
            let rho = rho_log2(lq);
            for m in 1..=8u32 {
                let loss = test_route_loss_log2(m, lq);
                assert!(loss > 0.0, "free test must lose to rho");
                // the loss is essentially rho itself: a full square root
                assert!((loss - rho).abs() < 16.0);
            }
        }
    }

    #[test]
    fn published_loss_table_reproduces() {
        // The table in research/elliptic_net_ic_closure_20261217/, m = 2.
        let expect = [
            (64.0f64, 31.8f64, 64.0f64),
            (131.0, 65.3, 131.0),
            (160.0, 79.8, 160.0),
            (256.0, 127.8, 256.0),
            (384.0, 191.8, 384.0),
        ];
        for (lq, rho_e, floor_e) in expect {
            assert!((rho_log2(lq) - rho_e).abs() < 0.05);
            // floor quoted without the small m! slack
            assert!((enumeration_floor_log2(1, lq) - floor_e).abs() < 0.05);
        }
    }

    #[test]
    fn solve_regime_matches_the_standard_balance() {
        // At |F| = q^{1/(m+1)} the relation-collection and linear-algebra
        // exponents agree at 2/(m+1), the classical Gaudry-Diem balance.
        let lq = 256.0;
        for m in 2..=5u32 {
            let (lf, trials, la) = solve_regime_log2(m, lq);
            assert!((lf - lq / ((m + 1) as f64)).abs() < 1e-9);
            assert!((la - 2.0 * lq / ((m + 1) as f64)).abs() < 1e-9);
            // trials = m! * q^{2/(m+1)}
            assert!((trials - log2_factorial(m) - 2.0 * lq / ((m + 1) as f64)).abs() < 1e-9);
        }
    }

    #[test]
    fn solve_regime_can_beat_rho_but_test_regime_never_can() {
        // m = 4 at 256 bits: solve-regime exponent 2/5 < 1/2 (ignoring the
        // Groebner constant), while the test regime is still above q.
        let lq = 256.0;
        let (_, trials, la) = solve_regime_log2(4, lq);
        assert!(trials.max(la) < rho_log2(lq));
        assert!(enumeration_floor_log2(4, lq) > rho_log2(lq));
    }
}
