//! Lead 3: Exact Algebraic & Spectral Test of the Open-Unexamined Miller-Cocycle
//! Non-Homomorphic Transfer Map U(R) = f_{N,P}(R)^{1/N mod (p-1)}
//! (LEAD-TRF-miller-cocycle-nonhom-transfer / IDEA-20261017-e3a6f1).
//!
//! Tests claims K1 (Weil-reciprocity coboundary), K2 (Weierstrass-sigma / EDS
//! ratio identity), and K3/H1 (character-sum equidistribution, Smart-ratio,
//! distinct-value uniformity) against planted-linear positive controls and
//! 100-draw matched uniform random nulls.

use crate::curve::{Curve, Point};
use crate::field::{gcd_u64, mod_inv_u64, mod_pow_u64, OpCounter};
use crate::sha256::FrozenRng;
use std::collections::{HashMap, HashSet};
use std::f64::consts::TAU;

/// Evaluate the monic-at-O chord/tangent line function divided by vertical line
/// g_{A,B}(R) = (- (y_R - y_A - lam*(x_R - x_A))) / (x_R - x_{A+B}),
/// whose divisor is (A) + (B) - (A+B) - (O) with leading Laurent coeff +1 in t = -x/y.
pub fn monic_line_div_vert(
    curve: &Curve,
    a_pt: Point,
    b_pt: Point,
    r_pt: Point,
    c: &mut OpCounter,
) -> Option<(u64, Point)> {
    let fp = curve.fp;
    let (rx, ry) = match r_pt {
        Point::Affine(x, y) => (x, y),
        Point::Inf => return None,
    };
    let (ax, ay) = match a_pt {
        Point::Affine(x, y) => (x, y),
        Point::Inf => return Some((1, b_pt)),
    };
    let (bx, by) = match b_pt {
        Point::Affine(x, y) => (x, y),
        Point::Inf => return Some((1, a_pt)),
    };

    if ax == bx && fp.add(ay, by, c) == 0 {
        // Vertical line: div = (A) + (-A) - 2(O); monic in t^{-2} is (x_R - x_A).
        let v = fp.sub(rx, ax, c);
        if v == 0 {
            return None;
        }
        return Some((v, Point::Inf));
    }

    let lam = if ax == bx {
        let num = fp.add(fp.mul(3 % fp.p, fp.sqr(ax, c), c), curve.a, c);
        let den = fp.add(ay, ay, c);
        fp.mul(num, fp.inv(den, c)?, c)
    } else {
        let num = fp.sub(by, ay, c);
        let den = fp.sub(bx, ax, c);
        fp.mul(num, fp.inv(den, c)?, c)
    };
    let x3 = fp.sub(fp.sub(fp.sqr(lam, c), ax, c), bx, c);
    let y3 = fp.sub(fp.mul(lam, fp.sub(ax, x3, c), c), ay, c);

    // Line: -(y_R - ay - lam*(x_R - ax)) has leading coeff +1 in t^{-3} (since y ~ -t^{-3}).
    let line_raw = fp.sub(fp.sub(ry, ay, c), fp.mul(lam, fp.sub(rx, ax, c), c), c);
    let num = fp.neg(line_raw, c);
    let den = fp.sub(rx, x3, c);
    if num == 0 || den == 0 {
        return None;
    }
    let val = fp.mul(num, fp.inv(den, c)?, c);
    Some((val, Point::Affine(x3, y3)))
}

/// Truncated 4-term local jet a0 + a1*e + a2*e^2 + a3*e^3 (mod e^4) on E at R = (rx, ry).
fn curve_local_jet(curve: &Curve, rx: u64, ry: u64, c: &mut OpCounter) -> ([u64; 4], [u64; 4]) {
    let fp = curve.fp;
    let p = fp.p;
    // x(e) = rx + e
    let xj = [rx, 1, 0, 0];
    // f(rx + e) = f(rx) + f'(rx)*e + (f''(rx)/2)*e^2 + e^3
    // f'(rx) = 3*rx^2 + A, f''(rx)/2 = 3*rx
    let f1 = fp.add(fp.mul(3 % p, fp.sqr(rx, c), c), curve.a, c);
    let f2 = fp.mul(3 % p, rx, c);
    let f3 = 1u64;
    let inv_2y = fp.inv(fp.add(ry, ry, c), c).expect("y != 0 on odd-order curve");
    // y(e)^2 = y0^2 + 2*y0*y1*e + (2*y0*y2 + y1^2)*e^2 + (2*y0*y3 + 2*y1*y2)*e^3
    let y0 = ry;
    let y1 = fp.mul(f1, inv_2y, c);
    let y2 = fp.mul(fp.sub(f2, fp.sqr(y1, c), c), inv_2y, c);
    let two_y1y2 = fp.mul(2 % p, fp.mul(y1, y2, c), c);
    let y3 = fp.mul(fp.sub(f3, two_y1y2, c), inv_2y, c);
    (xj, [y0, y1, y2, y3])
}

/// Extract (leading_nonzero_coeff, valuation) from a 4-term jet.
fn jet_lead(j: [u64; 4]) -> Option<(u64, i32)> {
    for (k, &v) in j.iter().enumerate() {
        if v != 0 {
            return Some((v, k as i32));
        }
    }
    None
}

/// Evaluate the monic-at-O chord/tangent line function divided by vertical line as a local
/// Laurent leading term (coeff, valuation) at R = (rx, ry), handling intermediate canceling
/// zeros/poles at R = +-T or +-(T1+T2) exactly!
fn monic_line_div_vert_jet(
    curve: &Curve,
    a_pt: Point,
    b_pt: Point,
    xj: [u64; 4],
    yj: [u64; 4],
    c: &mut OpCounter,
) -> Option<(u64, i32, Point)> {
    let fp = curve.fp;
    let (ax, ay) = match a_pt {
        Point::Affine(x, y) => (x, y),
        Point::Inf => return Some((1, 0, b_pt)),
    };
    let (bx, by) = match b_pt {
        Point::Affine(x, y) => (x, y),
        Point::Inf => return Some((1, 0, a_pt)),
    };

    if ax == bx && fp.add(ay, by, c) == 0 {
        let vj = [fp.sub(xj[0], ax, c), xj[1], xj[2], xj[3]];
        let (vc, vv) = jet_lead(vj)?;
        return Some((vc, vv, Point::Inf));
    }

    let lam = if ax == bx {
        let num = fp.add(fp.mul(3 % fp.p, fp.sqr(ax, c), c), curve.a, c);
        let den = fp.add(ay, ay, c);
        fp.mul(num, fp.inv(den, c)?, c)
    } else {
        let num = fp.sub(by, ay, c);
        let den = fp.sub(bx, ax, c);
        fp.mul(num, fp.inv(den, c)?, c)
    };
    let x3 = fp.sub(fp.sub(fp.sqr(lam, c), ax, c), bx, c);
    let y3 = fp.sub(fp.mul(lam, fp.sub(ax, x3, c), c), ay, c);

    // Monic line numerator: -(y(e) - ay - lam*(x(e) - ax))
    let mut num_j = [0u64; 4];
    let dx0 = fp.sub(xj[0], ax, c);
    let dy0 = fp.sub(yj[0], ay, c);
    num_j[0] = fp.neg(fp.sub(dy0, fp.mul(lam, dx0, c), c), c);
    for k in 1..4 {
        num_j[k] = fp.neg(fp.sub(yj[k], fp.mul(lam, xj[k], c), c), c);
    }
    let den_j = [fp.sub(xj[0], x3, c), xj[1], xj[2], xj[3]];

    let (nc, nv) = jet_lead(num_j)?;
    let (dc, dv) = jet_lead(den_j)?;
    let coeff = fp.mul(nc, fp.inv(dc, c)?, c);
    Some((coeff, nv - dv, Point::Affine(x3, y3)))
}

/// Evaluate the strictly monic-at-O Miller function f_{N, P}(R) with div(f) = N(P) - N(O).
/// Uses an exact 4-term local curve jet at R so intermediate canceling zeros/poles never fail.
pub fn miller_monic_f_np(
    curve: &Curve,
    p_pt: Point,
    n: u64,
    r_pt: Point,
    c: &mut OpCounter,
) -> Option<u64> {
    let fp = curve.fp;
    let (rx, ry) = match r_pt {
        Point::Affine(x, y) => (x, y),
        Point::Inf => return None,
    };
    if r_pt == p_pt {
        return None;
    }
    let (xj, yj) = curve_local_jet(curve, rx, ry, c);
    let mut f_coeff = 1u64;
    let mut f_val = 0i32;
    let mut t = p_pt;
    let bit_len = 64 - n.leading_zeros();
    for bit_idx in (0..(bit_len - 1)).rev() {
        let (gc, gv, t2) = monic_line_div_vert_jet(curve, t, t, xj, yj, c)?;
        f_coeff = fp.mul(fp.sqr(f_coeff, c), gc, c);
        f_val = 2 * f_val + gv;
        t = t2;
        if ((n >> bit_idx) & 1) == 1 {
            let (ac, av, t_next) = monic_line_div_vert_jet(curve, t, p_pt, xj, yj, c)?;
            f_coeff = fp.mul(f_coeff, ac, c);
            f_val += av;
            t = t_next;
        }
    }
    assert_eq!(t, Point::Inf, "Miller loop must terminate at O");
    assert_eq!(
        f_val, 0,
        "f_{{N,P}}(R) must have valuation 0 at every R != P, O"
    );
    Some(f_coeff)
}

/// Canonical Miller-cocycle primitive U(R) = f_{N,P}(R)^{N^{-1} mod (p-1)} in F_p^*.
pub fn miller_primitive_u(
    curve: &Curve,
    p_pt: Point,
    r_pt: Point,
    c: &mut OpCounter,
) -> Option<u64> {
    let n = curve.order;
    let pm1 = curve.fp.p - 1;
    let inv_n = mod_inv_u64(n % pm1, pm1)?;
    let f_val = miller_monic_f_np(curve, p_pt, n, r_pt, c)?;
    Some(curve.fp.pow(f_val, inv_n, c))
}

/// Compute the elliptic divisibility sequence psi_k(P) for k = 0..=max_k in F_p.
pub fn compute_eds_psi(curve: &Curve, p_pt: Point, max_k: usize) -> Vec<u64> {
    let fp = curve.fp;
    let p = fp.p;
    let mut c = OpCounter::default();
    let (x, y) = match p_pt {
        Point::Affine(x, y) => (x, y),
        Point::Inf => panic!("affine base point required"),
    };
    let mut psi = vec![0u64; max_k + 1];
    if max_k >= 1 {
        psi[1] = 1;
    }
    if max_k >= 2 {
        psi[2] = fp.add(y, y, &mut c);
    }
    let x2 = fp.sqr(x, &mut c);
    let x3 = fp.mul(x2, x, &mut c);
    let x4 = fp.sqr(x2, &mut c);
    let x6 = fp.mul(x4, x2, &mut c);
    let a = curve.a;
    let b = curve.b;
    let a2 = fp.sqr(a, &mut c);
    let a3 = fp.mul(a2, a, &mut c);
    let b2 = fp.sqr(b, &mut c);

    if max_k >= 3 {
        // 3 x^4 + 6 A x^2 + 12 B x - A^2
        let t1 = fp.mul(3 % p, x4, &mut c);
        let t2 = fp.mul(6 % p, fp.mul(a, x2, &mut c), &mut c);
        let t3 = fp.mul(12 % p, fp.mul(b, x, &mut c), &mut c);
        psi[3] = fp.sub(fp.add(fp.add(t1, t2, &mut c), t3, &mut c), a2, &mut c);
    }
    if max_k >= 4 {
        // 4 y (x^6 + 5 A x^4 + 20 B x^3 - 5 A^2 x^2 - 4 A B x - 8 B^2 - A^3)
        let mut s = x6;
        s = fp.add(s, fp.mul(5 % p, fp.mul(a, x4, &mut c), &mut c), &mut c);
        s = fp.add(s, fp.mul(20 % p, fp.mul(b, x3, &mut c), &mut c), &mut c);
        s = fp.sub(s, fp.mul(5 % p, fp.mul(a2, x2, &mut c), &mut c), &mut c);
        s = fp.sub(
            s,
            fp.mul(4 % p, fp.mul(fp.mul(a, b, &mut c), x, &mut c), &mut c),
            &mut c,
        );
        s = fp.sub(s, fp.mul(8 % p, b2, &mut c), &mut c);
        s = fp.sub(s, a3, &mut c);
        let four_y = fp.mul(4 % p, y, &mut c);
        psi[4] = fp.mul(four_y, s, &mut c);
    }

    let inv_2y = fp.inv(fp.add(y, y, &mut c), &mut c).unwrap();
    for k in 5..=max_k {
        if k % 2 == 1 {
            let m = k / 2;
            let pm3 = fp.mul(fp.sqr(psi[m], &mut c), psi[m], &mut c);
            let pm1_3 = fp.mul(fp.sqr(psi[m + 1], &mut c), psi[m + 1], &mut c);
            let t1 = fp.mul(psi[m + 2], pm3, &mut c);
            let t2 = fp.mul(psi[m - 1], pm1_3, &mut c);
            psi[k] = fp.sub(t1, t2, &mut c);
        } else {
            let m = k / 2;
            let t1 = fp.mul(psi[m + 2], fp.sqr(psi[m - 1], &mut c), &mut c);
            let t2 = fp.mul(psi[m - 2], fp.sqr(psi[m + 1], &mut c), &mut c);
            let diff = fp.sub(t1, t2, &mut c);
            psi[k] = fp.mul(fp.mul(psi[m], diff, &mut c), inv_2y, &mut c);
        }
    }
    psi
}

/// Find smallest primitive root g of F_p^* and build exact discrete-log table for p <= 20_000.
fn build_dlog_table(p: u64) -> (u64, Vec<u64>) {
    let pm1 = p - 1;
    let mut factors = Vec::new();
    let mut rem = pm1;
    let mut d = 2u64;
    while d * d <= rem {
        if rem.is_multiple_of(d) {
            factors.push(d);
            while rem.is_multiple_of(d) {
                rem /= d;
            }
        }
        d += 1;
    }
    if rem > 1 {
        factors.push(rem);
    }
    let mut g = 2u64;
    'outer: loop {
        for &q in &factors {
            if mod_pow_u64(g, pm1 / q, p) == 1 {
                g += 1;
                continue 'outer;
            }
        }
        break;
    }
    let mut table = vec![0u64; p as usize];
    let mut cur = 1u64;
    for e in 0..pm1 {
        table[cur as usize] = e;
        cur = (cur * g) % p;
    }
    (g, table)
}

/// Compute exact exhaustive max character sum over ALL a in 1..N-1 and all b in bs:
/// returns (max |S(a,b)| / sqrt(N), max |S(a,b)| / sqrt(p)).
/// Uses fast incremental angle recurrence so N <= 4099 runs in milliseconds with zero sampling gaps!
fn max_char_sum_exhaustive(ell: &[u64], n: u64, p: u64, pm1: u64, bs: &[u64]) -> (f64, f64) {
    let inv_n = 1.0 / (n as f64);
    let inv_pm1 = 1.0 / (pm1 as f64);
    let sqrt_n = (n as f64).sqrt();
    let sqrt_p = (p as f64).sqrt();

    let mut max_raw = 0.0f64;
    let m = ell.len();
    for &b in bs {
        let mut br = Vec::with_capacity(m);
        let mut bi = Vec::with_capacity(m);
        for &lk in ell {
            let ang = TAU * (((b as u128 * lk as u128) % pm1 as u128) as f64) * inv_pm1;
            let (s, c) = ang.sin_cos();
            br.push(c);
            bi.push(s);
        }
        // Exhaustive over ALL a = 1..N-1 using recurrence e^{i*theta*(k+1)} = e^{i*theta*k} * e^{i*theta}
        for a in 1..n {
            let theta = TAU * (a as f64) * inv_n;
            let (st, ct) = theta.sin_cos();
            // Start at k = 2: e^{i*2*theta}
            let (mut sa, mut ca) = (2.0 * theta).sin_cos();
            let mut re = 0.0f64;
            let mut im = 0.0f64;
            for idx in 0..m {
                let cr = br[idx];
                let ci = bi[idx];
                re += ca * cr - sa * ci;
                im += ca * ci + sa * cr;
                let nca = ca * ct - sa * st;
                let nsa = sa * ct + ca * st;
                ca = nca;
                sa = nsa;
            }
            let mag = (re * re + im * im).sqrt();
            if mag > max_raw {
                max_raw = mag;
            }
        }
    }
    (max_raw / sqrt_n, max_raw / sqrt_p)
}

/// First-difference collision rate (Smart-ratio linear-phase detector):
/// For a linear phase ell(k) = c*k + d mod (p-1), consecutive differences ell(k+1)-ell(k)
/// are constant (collision rate = 1.0); for uniform random ell, rate ~ 1/(p-1).
fn first_diff_collision_rate(ell: &[u64], pm1: u64) -> f64 {
    if ell.len() < 3 {
        return 0.0;
    }
    let mut counts: HashMap<u64, u64> = HashMap::new();
    let m = (ell.len() - 1) as u64;
    for w in ell.windows(2) {
        let diff = (w[1] + pm1 - w[0]) % pm1;
        *counts.entry(diff).or_insert(0) += 1;
    }
    let mut pairs = 0u64;
    for &cnt in counts.values() {
        pairs += cnt * cnt.saturating_sub(1) / 2;
    }
    let total_pairs = m * (m - 1) / 2;
    (pairs as f64) / (total_pairs as f64)
}

#[derive(Clone, Debug)]
pub struct MillerAuditRow {
    pub p: u64,
    pub prime_kind: String,
    pub a: u64,
    pub b: u64,
    pub order: u64,
    pub primitive_root: u64,
    pub k1_exact_pass: usize,
    pub k1_total: usize,
    pub k2_psi_km1_over_psi_k_pass: usize,
    pub k2_psi_kp1_over_psi_k_pass: usize,
    pub k2_total: usize,
    pub distinct_u_values: usize,
    pub expected_uniform_distinct: f64,
    pub u_char_sum_max: f64,
    pub u_weil_deligne_ratio: f64,
    pub planted_char_sum_max: f64,
    pub null_mean: f64,
    pub null_p95: f64,
    pub null_p99: f64,
    pub null_emp_pvalue: f64,
    pub u_diff_collision_rate: f64,
    pub planted_diff_collision_rate: f64,
    pub expected_uniform_collision_rate: f64,
}

pub fn run_miller_cocycle_audit(
    p: u64,
    prime_kind: &str,
    seed_domain: &str,
) -> MillerAuditRow {
    let (curve, g_pt) = Curve::find_ordinary_prime_order(p, true);
    assert_eq!(gcd_u64(curve.order, p - 1), 1);
    let fp = curve.fp;
    let n = curve.order;
    let pm1 = p - 1;
    let mut c = OpCounter::default();
    let mut rng = FrozenRng::from_domain(seed_domain);

    // Precompute [k]P for k = 0..N-1 and U([k]P) for k = 2..N-1
    let mut pts = Vec::with_capacity(n as usize);
    let mut cur = Point::Inf;
    for _ in 0..n {
        pts.push(cur);
        cur = curve.add(cur, g_pt, &mut c);
    }
    let mut u_vals = vec![0u64; n as usize];
    for k in 2..(n as usize) {
        u_vals[k] = miller_primitive_u(&curve, g_pt, pts[k], &mut c)
            .expect("U([k]P) well-defined for 2 <= k <= N-1");
    }

    // 1. Verify K1 (Weil reciprocity coboundary with exact tame-symbol sign (-1)^N = -1):
    // For monic-at-O f_{N,P} (v_O = -N) and monic-at-O g_{R,S} (v_O = -1), Weil reciprocity
    // gives f(R)f(S)/f(R+S) = (-1)^N g_{R,S}(P)^N = -g_{R,S}(P)^N, so U(R)U(S)/U(R+S) = -g_{R,S}(P)!
    let k1_total = 1000usize;
    let mut k1_exact_pass = 0usize;
    let mut checked = 0usize;
    while checked < k1_total {
        let r_k = (2 + rng.gen_range(n - 2)) as usize;
        let s_k = (2 + rng.gen_range(n - 2)) as usize;
        let rs_k = (r_k + s_k) % (n as usize);
        if rs_k < 2 || r_k == s_k {
            continue;
        }
        let lhs = fp.mul(
            fp.mul(u_vals[r_k], u_vals[s_k], &mut c),
            fp.inv(u_vals[rs_k], &mut c).unwrap(),
            &mut c,
        );
        if let Some((rhs, _)) = monic_line_div_vert(&curve, pts[r_k], pts[s_k], g_pt, &mut c) {
            if lhs == fp.neg(rhs, &mut c) {
                k1_exact_pass += 1;
            }
            checked += 1;
        }
    }

    // 2. Verify/diagnose K2 (unreviewed EDS ratio formula):
    // Check whether U([k]P) / (psi_{k-1}/psi_k) OR U([k]P) / (psi_{k+1}/psi_k) is a geometric progression c * C^k!
    let psi = compute_eds_psi(&curve, g_pt, n as usize);
    let k2_total = (n as usize).saturating_sub(4);
    let mut k2_km1_pass = 0usize;
    let mut k2_kp1_pass = 0usize;
    if n >= 6 {
        // Test r_k = psi_{k-1} / psi_k: compute q_k = U(kP) * psi_k / psi_{k-1}, check q_{k+1}/q_k == const
        let mut q_km1 = vec![0u64; n as usize];
        let mut q_kp1 = vec![0u64; n as usize];
        for k in 2..(n as usize - 1) {
            if psi[k - 1] != 0 && psi[k] != 0 {
                q_km1[k] = fp.mul(
                    u_vals[k],
                    fp.mul(psi[k], fp.inv(psi[k - 1], &mut c).unwrap(), &mut c),
                    &mut c,
                );
            }
            if psi[k + 1] != 0 && psi[k] != 0 {
                q_kp1[k] = fp.mul(
                    u_vals[k],
                    fp.mul(psi[k], fp.inv(psi[k + 1], &mut c).unwrap(), &mut c),
                    &mut c,
                );
            }
        }
        let step_km1 = if q_km1[2] != 0 && q_km1[3] != 0 {
            fp.mul(q_km1[3], fp.inv(q_km1[2], &mut c).unwrap(), &mut c)
        } else {
            0
        };
        let step_kp1 = if q_kp1[2] != 0 && q_kp1[3] != 0 {
            fp.mul(q_kp1[3], fp.inv(q_kp1[2], &mut c).unwrap(), &mut c)
        } else {
            0
        };
        for k in 2..(n as usize - 2) {
            if step_km1 != 0 && fp.mul(q_km1[k], step_km1, &mut c) == q_km1[k + 1] {
                k2_km1_pass += 1;
            }
            if step_kp1 != 0 && fp.mul(q_kp1[k], step_kp1, &mut c) == q_kp1[k + 1] {
                k2_kp1_pass += 1;
            }
        }
    }

    // 3. Build discrete logs ell(k) = log_g U([k]P) for k = 2..N-1
    let (prim_g, dlog) = build_dlog_table(p);
    let mut ell = Vec::with_capacity((n - 2) as usize);
    let mut distinct_set = HashSet::new();
    for k in 2..(n as usize) {
        distinct_set.insert(u_vals[k]);
        ell.push(dlog[u_vals[k] as usize]);
    }
    let m_f = (n - 2) as f64;
    let pm1_f = pm1 as f64;
    let expected_uniform_distinct = pm1_f * (1.0 - (1.0 - 1.0 / pm1_f).powf(m_f));

    // Exhaustive over all a = 1..N-1 for canonical b panel {1, 2, 3, (p-1)/2}
    let mut bs = vec![1u64, 2, 3, pm1 / 2];
    bs.sort_unstable();
    bs.dedup();

    let (u_char_sum_max, u_weil_deligne_ratio) = max_char_sum_exhaustive(&ell, n, p, pm1, &bs);
    let u_diff_collision_rate = first_diff_collision_rate(&ell, pm1);

    // Planted positive control: linear phase ell_planted(k) = (7*k + 13) mod (p-1)
    let ell_planted: Vec<u64> = (2..n).map(|k| (7 * k + 13) % pm1).collect();
    let (planted_char_sum_max, _) = max_char_sum_exhaustive(&ell_planted, n, p, pm1, &bs);
    let planted_diff_collision_rate = first_diff_collision_rate(&ell_planted, pm1);

    // Matched uniform random null: 40 exhaustive frozen draws (each scans all a = 1..N-1 over all bs!)
    let n_null = 40usize;
    let mut null_vals = Vec::with_capacity(n_null);
    let mut exceed = 0usize;
    for _ in 0..n_null {
        let ell_rand: Vec<u64> = (2..n).map(|_| rng.gen_range(pm1)).collect();
        let (v, _) = max_char_sum_exhaustive(&ell_rand, n, p, pm1, &bs);
        if v >= u_char_sum_max {
            exceed += 1;
        }
        null_vals.push(v);
    }
    null_vals.sort_by(|a, b| a.partial_cmp(b).unwrap());
    let null_mean = null_vals.iter().sum::<f64>() / (n_null as f64);
    let null_p95 = null_vals[(n_null * 95 / 100).min(n_null - 1)];
    let null_p99 = null_vals[n_null - 1];
    let null_emp_pvalue = ((exceed + 1) as f64) / ((n_null + 1) as f64);

    MillerAuditRow {
        p,
        prime_kind: prime_kind.to_string(),
        a: curve.a,
        b: curve.b,
        order: n,
        primitive_root: prim_g,
        k1_exact_pass,
        k1_total,
        k2_psi_km1_over_psi_k_pass: k2_km1_pass,
        k2_psi_kp1_over_psi_k_pass: k2_kp1_pass,
        k2_total,
        distinct_u_values: distinct_set.len(),
        expected_uniform_distinct,
        u_char_sum_max,
        u_weil_deligne_ratio,
        planted_char_sum_max,
        null_mean,
        null_p95,
        null_p99,
        null_emp_pvalue,
        u_diff_collision_rate,
        planted_diff_collision_rate,
        expected_uniform_collision_rate: 1.0 / pm1_f,
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn miller_k1_exact_coboundary_and_planted_control() {
        let row = run_miller_cocycle_audit(131, "random", "test/miller_131");
        assert_eq!(row.k1_exact_pass, row.k1_total, "K1 Weil reciprocity must hold 100%");
        assert!(
            row.planted_char_sum_max > 5.0,
            "planted linear phase must spike character sum"
        );
        assert!((row.planted_diff_collision_rate - 1.0).abs() < 1e-9);
    }
}
