//! Univariate polynomials over a [`Field`], little-endian coefficient vectors
//! (index = degree), trimmed to a canonical representative (the zero polynomial
//! is `[zero]`). Coefficient type is `F::El`. Port of the polynomial layer of
//! `research/g3_affine_isogeny_points_20261202/src/verify_p47.py`.

use crate::ff::Field;

/// Drop trailing zeros (keep at least one coefficient).
pub fn trim<F: Field>(f: &F, a: &mut Vec<F::El>) {
    while a.len() > 1 && f.is_zero(a.last().unwrap()) {
        a.pop();
    }
}

pub fn poly_mul<F: Field>(f: &F, a: &[F::El], b: &[F::El]) -> Vec<F::El> {
    if (a.len() == 1 && f.is_zero(&a[0])) || (b.len() == 1 && f.is_zero(&b[0])) {
        return vec![f.zero()];
    }
    let mut res = vec![f.zero(); a.len() + b.len() - 1];
    for (i, ai) in a.iter().enumerate() {
        if f.is_zero(ai) {
            continue;
        }
        for (j, bj) in b.iter().enumerate() {
            if f.is_zero(bj) {
                continue;
            }
            res[i + j] = f.add(&res[i + j], &f.mul(ai, bj));
        }
    }
    trim(f, &mut res);
    res
}

/// `a mod m`; `m` must have an invertible leading coefficient (monic in all
/// uses here).
pub fn poly_mod<F: Field>(f: &F, a: &[F::El], m: &[F::El]) -> Vec<F::El> {
    let mut a = a.to_vec();
    let dm = m.len() - 1;
    let inv = f.inv(m.last().unwrap());
    while a.len() - 1 >= dm && !(a.len() == 1 && f.is_zero(&a[0])) {
        if f.is_zero(a.last().unwrap()) {
            a.pop();
            continue;
        }
        let c = f.mul(a.last().unwrap(), &inv);
        let shift = a.len() - 1 - dm;
        for i in 0..=dm {
            a[shift + i] = f.sub(&a[shift + i], &f.mul(&c, &m[i]));
        }
        trim(f, &mut a);
    }
    trim(f, &mut a);
    a
}

/// Monic gcd (Euclidean).
pub fn poly_gcd<F: Field>(f: &F, a: &[F::El], b: &[F::El]) -> Vec<F::El> {
    let mut a = a.to_vec();
    let mut b = b.to_vec();
    trim(f, &mut a);
    trim(f, &mut b);
    while !(b.len() == 1 && f.is_zero(&b[0])) {
        let r = poly_mod(f, &a, &b);
        a = b;
        b = r;
    }
    let inv = f.inv(a.last().unwrap());
    a.iter().map(|c| f.mul(c, &inv)).collect()
}

/// `x^e mod m` by square-and-multiply.
pub fn poly_powmod_x<F: Field>(f: &F, e: u64, m: &[F::El]) -> Vec<F::El> {
    let mut result = vec![f.one()];
    let mut base = poly_mod(f, &[f.zero(), f.one()], m);
    let mut e = e;
    while e > 0 {
        if e & 1 == 1 {
            let t = poly_mul(f, &result, &base);
            result = poly_mod(f, &t, m);
        }
        let t = poly_mul(f, &base, &base);
        base = poly_mod(f, &t, m);
        e >>= 1;
    }
    result
}

/// Coefficient-wise sum, trimmed.
pub fn poly_add<F: Field>(f: &F, a: &[F::El], b: &[F::El]) -> Vec<F::El> {
    let z = f.zero();
    let n = a.len().max(b.len());
    let mut res = vec![z.clone(); n];
    for i in 0..n {
        res[i] = f.add(a.get(i).unwrap_or(&z), b.get(i).unwrap_or(&z));
    }
    trim(f, &mut res);
    res
}

/// Coefficient-wise difference `a - b`, trimmed.
pub fn poly_sub<F: Field>(f: &F, a: &[F::El], b: &[F::El]) -> Vec<F::El> {
    let z = f.zero();
    let n = a.len().max(b.len());
    let mut res = vec![z.clone(); n];
    for i in 0..n {
        let x = a.get(i).unwrap_or(&z);
        let y = b.get(i).unwrap_or(&z);
        res[i] = f.sub(x, y);
    }
    trim(f, &mut res);
    res
}

/// Negate every coefficient (length preserved; input already trimmed).
pub fn poly_neg<F: Field>(f: &F, a: &[F::El]) -> Vec<F::El> {
    a.iter().map(|c| f.neg(c)).collect()
}

/// Multiply every coefficient by `c`, trimmed.
pub fn poly_scale<F: Field>(f: &F, a: &[F::El], c: &F::El) -> Vec<F::El> {
    let mut res: Vec<F::El> = a.iter().map(|x| f.mul(x, c)).collect();
    trim(f, &mut res);
    res
}

/// Division with remainder: `a = q*m + r` with `deg r < deg m`; `m` must have
/// an invertible leading coefficient. Returns `(q, r)`, both trimmed.
pub fn poly_div_rem<F: Field>(f: &F, a: &[F::El], m: &[F::El]) -> (Vec<F::El>, Vec<F::El>) {
    let dm = m.len() - 1;
    let inv_lc = f.inv(m.last().unwrap());
    let mut r = a.to_vec();
    trim(f, &mut r);
    let mut q = vec![f.zero(); r.len().saturating_sub(dm)];
    while !(r.len() == 1 && f.is_zero(&r[0])) && r.len() - 1 >= dm {
        let c = f.mul(r.last().unwrap(), &inv_lc);
        let shift = r.len() - 1 - dm;
        for i in 0..=dm {
            r[shift + i] = f.sub(&r[shift + i], &f.mul(&c, &m[i]));
        }
        q[shift] = c;
        trim(f, &mut r);
    }
    trim(f, &mut q);
    if q.is_empty() {
        q.push(f.zero());
    }
    (q, r)
}

/// Extended GCD: returns `(g, s, t)` with `g` monic and `s*a + t*b = g`.
pub fn poly_xgcd<F: Field>(
    f: &F,
    a: &[F::El],
    b: &[F::El],
) -> (Vec<F::El>, Vec<F::El>, Vec<F::El>) {
    let mut r0 = a.to_vec();
    let mut r1 = b.to_vec();
    trim(f, &mut r0);
    trim(f, &mut r1);
    let mut s0 = vec![f.one()];
    let mut t0 = vec![f.zero()];
    let mut s1 = vec![f.zero()];
    let mut t1 = vec![f.one()];
    while !(r1.len() == 1 && f.is_zero(&r1[0])) {
        let (q, r) = poly_div_rem(f, &r0, &r1);
        let s2 = poly_sub(f, &s0, &poly_mul(f, &q, &s1));
        let t2 = poly_sub(f, &t0, &poly_mul(f, &q, &t1));
        r0 = r1;
        r1 = r;
        s0 = s1;
        s1 = s2;
        t0 = t1;
        t1 = t2;
    }
    let inv = f.inv(r0.last().unwrap());
    (
        poly_scale(f, &r0, &inv),
        poly_scale(f, &s0, &inv),
        poly_scale(f, &t0, &inv),
    )
}

/// Horner evaluation of `a` at `x`.
pub fn poly_eval<F: Field>(f: &F, a: &[F::El], x: &F::El) -> F::El {
    let mut acc = f.zero();
    for c in a.iter().rev() {
        acc = f.add(&f.mul(&acc, x), c);
    }
    acc
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::ff::PrimeField;

    #[test]
    fn poly_mul_matches_brute_force_p17() {
        let f = PrimeField::new(17);
        let a = vec![3u64, 5, 0, 11]; // 3 + 5x + 11x^3
        let b = vec![7u64, 2];
        let prod = poly_mul(&f, &a, &b);
        // Brute force: evaluate both sides at every point.
        for x in f.elements() {
            let lhs = poly_eval(&f, &prod, &x);
            let rhs = f.mul(&poly_eval(&f, &a, &x), &poly_eval(&f, &b, &x));
            assert_eq!(lhs, rhs, "x = {x}");
        }
    }

    #[test]
    fn poly_mod_is_correct_division_p17() {
        let f = PrimeField::new(17);
        let m = vec![1u64, 0, 1]; // x^2 + 1 (monic; reducibility irrelevant)
        let a = vec![3u64, 5, 0, 11, 7, 2];
        let r = poly_mod(&f, &a, &m);
        assert!(r.len() <= 2, "remainder degree {r:?}");
        // a - r must be a multiple of m: divide (a - r) by m to zero.
        let mut d: Vec<u64> = a.clone();
        for i in 0..r.len() {
            d[i] = f.sub(&d[i], &r[i]);
        }
        trim(&f, &mut d);
        let mut rem = d.clone();
        while rem.len() > m.len() && !(rem.len() == 1 && f.is_zero(&rem[0])) {
            rem = poly_mod(&f, &rem, &m);
        }
        assert!(rem.len() == 1 && f.is_zero(&rem[0]), "remainder {rem:?}");
        // Cross-check at a point: a(x) = r(x) + m(x)*q(x) with q = (a-r)/m
        // recovered by evaluation is not direct; instead check a and r agree
        // modulo m by verifying (a - r) has m as a factor via gcd.
        let g = poly_gcd(&f, &d, &m);
        // d is a multiple of m, so gcd(d, m) = m (monic).
        assert_eq!(g, m, "gcd(d, m) = {g:?}");
    }

    #[test]
    fn powmod_x_matches_repeated_multiplication() {
        let f = PrimeField::new(13);
        let m = vec![f.neg(&f.from_u64(2)), f.from_u64(1), f.from_u64(1)]; // x^2 + x - 2
        let r = poly_powmod_x(&f, 20, &m);
        // Reference: multiply by x twenty times, reducing mod m each step.
        let x = vec![f.zero(), f.one()];
        let mut acc = vec![f.one()];
        for _ in 0..20 {
            let t = poly_mul(&f, &acc, &x);
            acc = poly_mod(&f, &t, &m);
        }
        assert_eq!(r, acc);
    }

    #[test]
    fn poly_gcd_divides_p17() {
        let f = PrimeField::new(17);
        let a = vec![1u64, 0, 1]; // x^2 + 1
        let b = vec![1u64, 1]; // x + 1
        let g = poly_gcd(&f, &a, &b);
        // gcd is monic of degree 0 or 1; check it divides both by testing that
        // a mod g and b mod g are zero, or g is the unit.
        if g.len() > 1 {
            assert!(poly_mod(&f, &a, &g).iter().all(|c| f.is_zero(c)));
            assert!(poly_mod(&f, &b, &g).iter().all(|c| f.is_zero(c)));
        }
    }

    #[test]
    fn add_sub_are_inverses_p17() {
        let f = PrimeField::new(17);
        let a: Vec<u64> = (0..6).map(|i| (i * 7 + 3) % 17).collect();
        let b: Vec<u64> = (0..4).map(|i| (i * 5 + 11) % 17).collect();
        let sum = poly_add(&f, &a, &b);
        let back = poly_sub(&f, &sum, &b);
        assert_eq!(back, a);
        // Cross-check addition pointwise.
        for x in f.elements() {
            let lhs = poly_eval(&f, &sum, &x);
            let rhs = f.add(&poly_eval(&f, &a, &x), &poly_eval(&f, &b, &x));
            assert_eq!(lhs, rhs, "x = {x}");
        }
    }

    #[test]
    fn div_rem_reconstructs_p17() {
        let f = PrimeField::new(17);
        // m = 2x^3 + x + 1 (lc = 2, invertible, not monic)
        let m = vec![1u64, 1, 0, 2];
        let a: Vec<u64> = (0..9).map(|i| (i * i * 3 + i) % 17).collect();
        let (q, r) = poly_div_rem(&f, &a, &m);
        // deg r < deg m
        assert!(r.len() <= 3 || (r.len() == 1 && f.is_zero(&r[0])));
        // q*m + r == a
        let recon = poly_add(&f, &poly_mul(&f, &q, &m), &r);
        assert_eq!(recon, a, "q = {q:?}, r = {r:?}");
        // Pointwise evaluation cross-check.
        for x in f.elements() {
            let lhs = poly_eval(&f, &a, &x);
            let rhs = f.add(
                &f.mul(&poly_eval(&f, &q, &x), &poly_eval(&f, &m, &x)),
                &poly_eval(&f, &r, &x),
            );
            assert_eq!(lhs, rhs, "x = {x}");
        }
    }

    #[test]
    fn div_rem_exact_when_multiple_p17() {
        let f = PrimeField::new(17);
        let m = vec![1u64, 0, 1]; // x^2 + 1, monic
        let q = vec![3u64, 5, 0, 11];
        let a = poly_mul(&f, &q, &m);
        let (q2, r) = poly_div_rem(&f, &a, &m);
        assert_eq!(q2, q);
        assert!(r.len() == 1 && f.is_zero(&r[0]), "r = {r:?}");
    }

    #[test]
    fn xgcd_bezout_identity_p17() {
        let f = PrimeField::new(17);
        let a = vec![1u64, 0, 1]; // x^2 + 1
        let b = vec![1u64, 1]; // x + 1
        let (g, s, t) = poly_xgcd(&f, &a, &b);
        // g monic
        assert!(f.is_zero(&f.sub(g.last().unwrap(), &f.one())), "g = {g:?}");
        // s*a + t*b == g
        let lhs = poly_add(&f, &poly_mul(&f, &s, &a), &poly_mul(&f, &t, &b));
        assert_eq!(lhs, g, "s = {s:?}, t = {t:?}");
        // g divides both a and b
        if g.len() > 1 {
            let (_, ra) = poly_div_rem(&f, &a, &g);
            let (_, rb) = poly_div_rem(&f, &b, &g);
            assert!(ra.len() == 1 && f.is_zero(&ra[0]), "a mod g = {ra:?}");
            assert!(rb.len() == 1 && f.is_zero(&rb[0]), "b mod g = {rb:?}");
        }
    }

    #[test]
    fn xgcd_coprime_and_common_factor_p17() {
        let f = PrimeField::new(17);
        // coprime pair: g = 1
        let a = vec![1u64, 0, 1];
        let b = vec![1u64, 1];
        let (g, ..) = poly_xgcd(&f, &a, &b);
        assert_eq!(g, vec![f.one()]);
        // shared factor (x - 2): g = x - 2 (monic)
        let a2 = vec![f.neg(&f.from_u64(2)), f.one()]; // x - 2
        let b2 = vec![
            f.neg(&f.from_u64(8)),
            f.zero(),
            f.zero(),
            f.one(),
        ]; // x^3 - 8, vanishes at x = 2
        let (g2, s2, t2) = poly_xgcd(&f, &a2, &b2);
        assert_eq!(g2, a2, "g = {g2:?}");
        let lhs = poly_add(&f, &poly_mul(&f, &s2, &a2), &poly_mul(&f, &t2, &b2));
        assert_eq!(lhs, g2);
    }
}
