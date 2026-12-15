//! Counted prime-field arithmetic, univariate polynomials, root finding,
//! Sylvester resultants, and exact F_p linear algebra.

use crate::sha256::FrozenRng;

#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
pub struct OpCounter {
    pub muls: u64,
    pub sqrs: u64,
    pub adds: u64,
    pub invs: u64,
    pub group_adds: u64,
    pub group_dbls: u64,
}

impl OpCounter {
    pub fn total_field_ops(&self) -> u64 {
        self.muls + self.sqrs + self.adds + self.invs
    }

    /// Standard FPM accounting (1 mul = 1, 1 sqr = 1, 1 inv = 1 inversion counted
    /// alongside ~10 muls equivalent; we report raw counters and charged FPM separately).
    pub fn charged_fpm(&self) -> u64 {
        self.muls + self.sqrs + 10 * self.invs
    }

    pub fn gae(&self) -> u64 {
        self.group_adds + self.group_dbls
    }

    pub fn merge(&mut self, other: &OpCounter) {
        self.muls += other.muls;
        self.sqrs += other.sqrs;
        self.adds += other.adds;
        self.invs += other.invs;
        self.group_adds += other.group_adds;
        self.group_dbls += other.group_dbls;
    }
}

#[derive(Clone, Copy, Debug)]
pub struct Fp {
    pub p: u64,
}

impl Fp {
    pub fn new(p: u64) -> Self {
        assert!(p > 3 && is_prime_u64(p), "modulus must be prime > 3");
        Self { p }
    }

    #[inline]
    pub fn red(&self, x: i128) -> u64 {
        let p = self.p as i128;
        let r = x % p;
        if r < 0 {
            (r + p) as u64
        } else {
            r as u64
        }
    }

    #[inline]
    pub fn add(&self, a: u64, b: u64, c: &mut OpCounter) -> u64 {
        c.adds += 1;
        let s = a + b;
        if s >= self.p {
            s - self.p
        } else {
            s
        }
    }

    #[inline]
    pub fn sub(&self, a: u64, b: u64, c: &mut OpCounter) -> u64 {
        c.adds += 1;
        if a >= b {
            a - b
        } else {
            a + self.p - b
        }
    }

    #[inline]
    pub fn neg(&self, a: u64, c: &mut OpCounter) -> u64 {
        c.adds += 1;
        if a == 0 {
            0
        } else {
            self.p - a
        }
    }

    #[inline]
    pub fn mul(&self, a: u64, b: u64, c: &mut OpCounter) -> u64 {
        c.muls += 1;
        ((a as u128 * b as u128) % (self.p as u128)) as u64
    }

    #[inline]
    pub fn sqr(&self, a: u64, c: &mut OpCounter) -> u64 {
        c.sqrs += 1;
        ((a as u128 * a as u128) % (self.p as u128)) as u64
    }

    pub fn pow(&self, mut base: u64, mut exp: u64, c: &mut OpCounter) -> u64 {
        let mut acc = 1u64;
        while exp > 0 {
            if exp & 1 == 1 {
                acc = self.mul(acc, base, c);
            }
            exp >>= 1;
            if exp > 0 {
                base = self.sqr(base, c);
            }
        }
        acc
    }

    pub fn inv(&self, a: u64, c: &mut OpCounter) -> Option<u64> {
        if a == 0 {
            return None;
        }
        c.invs += 1;
        Some(mod_inv_u64(a, self.p).expect("prime modulus"))
    }

    /// Montgomery simultaneous batch inversion: 1 inversion + 3(n-1) muls.
    pub fn batch_inv(&self, vals: &[u64], c: &mut OpCounter) -> Vec<Option<u64>> {
        let n = vals.len();
        if n == 0 {
            return vec![];
        }
        let mut prefix = Vec::with_capacity(n);
        let mut acc = 1u64;
        for &v in vals {
            if v != 0 {
                acc = self.mul(acc, v, c);
            }
            prefix.push(acc);
        }
        let mut inv_acc = self.inv(acc, c).unwrap_or(0);
        let mut out = vec![None; n];
        for i in (0..n).rev() {
            let v = vals[i];
            if v == 0 {
                out[i] = None;
                continue;
            }
            let prev = if i == 0 { 1 } else { prefix[i - 1] };
            out[i] = Some(self.mul(inv_acc, prev, c));
            inv_acc = self.mul(inv_acc, v, c);
        }
        out
    }

    pub fn is_qr(&self, a: u64, c: &mut OpCounter) -> bool {
        if a == 0 {
            return true;
        }
        self.pow(a, (self.p - 1) / 2, c) == 1
    }

    /// Tonelli-Shanks square root in F_p.
    pub fn sqrt(&self, n: u64, c: &mut OpCounter) -> Option<u64> {
        if n == 0 {
            return Some(0);
        }
        if !self.is_qr(n, c) {
            return None;
        }
        if self.p % 4 == 3 {
            return Some(self.pow(n, (self.p + 1) / 4, c));
        }
        let mut q = self.p - 1;
        let mut s = 0u32;
        while q.is_multiple_of(2) {
            q /= 2;
            s += 1;
        }
        let mut z = 2u64;
        while self.is_qr(z, c) {
            z += 1;
        }
        let mut m = s;
        let mut cc = self.pow(z, q, c);
        let mut t = self.pow(n, q, c);
        let mut r = self.pow(n, q.div_ceil(2), c);
        while t != 1 {
            let mut i = 1u32;
            let mut tt = self.sqr(t, c);
            while tt != 1 {
                tt = self.sqr(tt, c);
                i += 1;
                if i >= m {
                    return None;
                }
            }
            let b = self.pow(cc, 1u64 << (m - i - 1), c);
            m = i;
            cc = self.sqr(b, c);
            t = self.mul(t, cc, c);
            r = self.mul(r, b, c);
        }
        Some(r)
    }
}

pub fn gcd_u64(mut a: u64, mut b: u64) -> u64 {
    while b != 0 {
        let r = a % b;
        a = b;
        b = r;
    }
    a
}

pub fn mod_inv_u64(a: u64, m: u64) -> Option<u64> {
    let (mut t, mut new_t) = (0i128, 1i128);
    let (mut r, mut new_r) = (m as i128, (a % m) as i128);
    while new_r != 0 {
        let q = r / new_r;
        (t, new_t) = (new_t, t - q * new_t);
        (r, new_r) = (new_r, r - q * new_r);
    }
    if r != 1 {
        return None;
    }
    if t < 0 {
        t += m as i128;
    }
    Some(t as u64)
}

pub fn is_prime_u64(n: u64) -> bool {
    if n < 2 {
        return false;
    }
    for &p in &[2u64, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37] {
        if n == p {
            return true;
        }
        if n.is_multiple_of(p) {
            return false;
        }
    }
    let mut d = n - 1;
    let mut s = 0u32;
    while d.is_multiple_of(2) {
        d /= 2;
        s += 1;
    }
    let bases = [2u64, 325, 9375, 28178, 450775, 9780504, 1795265022];
    for &a_raw in &bases {
        let a = a_raw % n;
        if a == 0 {
            continue;
        }
        let mut x = mod_pow_u64(a, d, n);
        if x == 1 || x == n - 1 {
            continue;
        }
        let mut composite = true;
        for _ in 1..s {
            x = ((x as u128 * x as u128) % (n as u128)) as u64;
            if x == n - 1 {
                composite = false;
                break;
            }
        }
        if composite {
            return false;
        }
    }
    true
}

pub fn mod_pow_u64(mut base: u64, mut exp: u64, m: u64) -> u64 {
    let mut acc = 1u128;
    let mut b = (base % m) as u128;
    let m128 = m as u128;
    while exp > 0 {
        if exp & 1 == 1 {
            acc = (acc * b) % m128;
        }
        b = (b * b) % m128;
        exp >>= 1;
    }
    let _ = base;
    base = acc as u64;
    base
}

/// Univariate polynomial over F_p stored in ascending degree order: coeffs[i] * x^i.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Poly {
    pub coeffs: Vec<u64>,
}

impl Poly {
    pub fn zero() -> Self {
        Self { coeffs: vec![] }
    }

    pub fn constant(v: u64) -> Self {
        if v == 0 {
            Self::zero()
        } else {
            Self { coeffs: vec![v] }
        }
    }

    pub fn from_coeffs(mut coeffs: Vec<u64>) -> Self {
        while coeffs.last() == Some(&0) {
            coeffs.pop();
        }
        Self { coeffs }
    }

    pub fn is_zero(&self) -> bool {
        self.coeffs.is_empty()
    }

    pub fn deg(&self) -> Option<usize> {
        if self.coeffs.is_empty() {
            None
        } else {
            Some(self.coeffs.len() - 1)
        }
    }

    pub fn lc(&self) -> u64 {
        *self.coeffs.last().unwrap_or(&0)
    }

    pub fn coeff(&self, i: usize) -> u64 {
        self.coeffs.get(i).copied().unwrap_or(0)
    }

    pub fn eval(&self, fp: Fp, x: u64, c: &mut OpCounter) -> u64 {
        let mut acc = 0u64;
        for &co in self.coeffs.iter().rev() {
            acc = fp.mul(acc, x, c);
            acc = fp.add(acc, co, c);
        }
        acc
    }

    pub fn add(&self, other: &Poly, fp: Fp, c: &mut OpCounter) -> Poly {
        let n = self.coeffs.len().max(other.coeffs.len());
        let mut out = vec![0u64; n];
        for (i, slot) in out.iter_mut().enumerate() {
            *slot = fp.add(self.coeff(i), other.coeff(i), c);
        }
        Poly::from_coeffs(out)
    }

    pub fn sub(&self, other: &Poly, fp: Fp, c: &mut OpCounter) -> Poly {
        let n = self.coeffs.len().max(other.coeffs.len());
        let mut out = vec![0u64; n];
        for (i, slot) in out.iter_mut().enumerate() {
            *slot = fp.sub(self.coeff(i), other.coeff(i), c);
        }
        Poly::from_coeffs(out)
    }

    pub fn neg(&self, fp: Fp, c: &mut OpCounter) -> Poly {
        Poly::from_coeffs(self.coeffs.iter().map(|&v| fp.neg(v, c)).collect())
    }

    pub fn scale(&self, s: u64, fp: Fp, c: &mut OpCounter) -> Poly {
        if s == 0 || self.is_zero() {
            return Poly::zero();
        }
        Poly::from_coeffs(self.coeffs.iter().map(|&v| fp.mul(v, s, c)).collect())
    }

    pub fn shift(&self, k: usize) -> Poly {
        if self.is_zero() || k == 0 {
            return self.clone();
        }
        let mut out = vec![0u64; k + self.coeffs.len()];
        out[k..].copy_from_slice(&self.coeffs);
        Poly { coeffs: out }
    }

    pub fn mul(&self, other: &Poly, fp: Fp, c: &mut OpCounter) -> Poly {
        if self.is_zero() || other.is_zero() {
            return Poly::zero();
        }
        let mut out = vec![0u64; self.coeffs.len() + other.coeffs.len() - 1];
        for (i, &a) in self.coeffs.iter().enumerate() {
            if a == 0 {
                continue;
            }
            for (j, &b) in other.coeffs.iter().enumerate() {
                if b == 0 {
                    continue;
                }
                let prod = fp.mul(a, b, c);
                out[i + j] = fp.add(out[i + j], prod, c);
            }
        }
        Poly::from_coeffs(out)
    }

    pub fn make_monic(&self, fp: Fp, c: &mut OpCounter) -> Poly {
        if self.is_zero() {
            return Poly::zero();
        }
        let inv_lc = fp.inv(self.lc(), c).unwrap();
        self.scale(inv_lc, fp, c)
    }

    pub fn div_rem(&self, divisor: &Poly, fp: Fp, c: &mut OpCounter) -> (Poly, Poly) {
        assert!(!divisor.is_zero(), "division by zero polynomial");
        let db = divisor.deg().unwrap();
        if self.is_zero() || self.deg().unwrap() < db {
            return (Poly::zero(), self.clone());
        }
        let mut rem = self.coeffs.clone();
        let inv_lc = fp.inv(divisor.lc(), c).unwrap();
        let mut q = vec![0u64; rem.len() - db];
        for i in (db..rem.len()).rev() {
            let lead = rem[i];
            if lead == 0 {
                continue;
            }
            let factor = fp.mul(lead, inv_lc, c);
            q[i - db] = factor;
            for j in 0..=db {
                let prod = fp.mul(factor, divisor.coeffs[j], c);
                rem[i - db + j] = fp.sub(rem[i - db + j], prod, c);
            }
        }
        (Poly::from_coeffs(q), Poly::from_coeffs(rem))
    }

    /// Exact division by (x - r) via synthetic division in O(d).
    pub fn div_linear_exact(&self, r: u64, fp: Fp, c: &mut OpCounter) -> Result<Poly, u64> {
        let d = match self.deg() {
            Some(d) if d >= 1 => d,
            _ => return Err(self.coeff(0)),
        };
        let mut q = vec![0u64; d];
        let mut acc = self.coeffs[d];
        q[d - 1] = acc;
        for i in (1..d).rev() {
            let t = fp.mul(acc, r, c);
            acc = fp.add(self.coeffs[i], t, c);
            q[i - 1] = acc;
        }
        let rem = fp.add(self.coeffs[0], fp.mul(acc, r, c), c);
        if rem != 0 {
            return Err(rem);
        }
        Ok(Poly::from_coeffs(q))
    }

    pub fn gcd(&self, other: &Poly, fp: Fp, c: &mut OpCounter) -> Poly {
        let mut a = self.clone();
        let mut b = other.clone();
        while !b.is_zero() {
            let (_, r) = a.div_rem(&b, fp, c);
            a = b;
            b = r;
        }
        a.make_monic(fp, c)
    }

    /// Inversion-free pseudo-GCD (scaled remainder sequence avoiding per-step F_p inversions).
    pub fn pseudo_gcd(&self, other: &Poly, fp: Fp, c: &mut OpCounter) -> Poly {
        let mut a = self.clone();
        let mut b = other.clone();
        while !b.is_zero() {
            let da = match a.deg() {
                Some(d) => d,
                None => return b.make_monic(fp, c),
            };
            let db = b.deg().unwrap();
            if da < db {
                std::mem::swap(&mut a, &mut b);
                continue;
            }
            let mut rem = a.coeffs.clone();
            let lc_b = b.lc();
            for i in (db..=da).rev() {
                let lead = rem[i];
                if lead == 0 {
                    continue;
                }
                for val in rem.iter_mut().take(i) {
                    if *val != 0 {
                        *val = fp.mul(*val, lc_b, c);
                    }
                }
                rem[i] = 0;
                for j in 0..db {
                    let bj = b.coeffs[j];
                    if bj != 0 {
                        let prod = fp.mul(lead, bj, c);
                        rem[i - db + j] = fp.sub(rem[i - db + j], prod, c);
                    }
                }
            }
            a = b;
            b = Poly::from_coeffs(rem);
        }
        a.make_monic(fp, c)
    }

    pub fn pow_mod(&self, mut exp: u64, modulus: &Poly, fp: Fp, c: &mut OpCounter) -> Poly {
        let mut acc = Poly::constant(1);
        let (_, mut base) = self.div_rem(modulus, fp, c);
        while exp > 0 {
            if exp & 1 == 1 {
                let prod = acc.mul(&base, fp, c);
                acc = prod.div_rem(modulus, fp, c).1;
            }
            exp >>= 1;
            if exp > 0 {
                let sq = base.mul(&base, fp, c);
                base = sq.div_rem(modulus, fp, c).1;
            }
        }
        acc
    }

    /// Check if monic poly splits completely into distinct F_p roots via gcd(x^p - x, f) == f.
    pub fn splits_completely_distinct(&self, fp: Fp, c: &mut OpCounter) -> bool {
        let d = match self.deg() {
            Some(d) if d >= 1 => d,
            _ => return false,
        };
        let x = Poly::from_coeffs(vec![0, 1]);
        let xp = x.pow_mod(fp.p, self, fp, c);
        let diff = xp.sub(&x, fp, c);
        let g = self.gcd(&diff, fp, c);
        g.deg() == Some(d)
    }

    /// Find all distinct roots in F_p via Frobenius GCD + Cantor-Zassenhaus equal-degree splitting.
    pub fn roots_fp(&self, fp: Fp, rng: &mut FrozenRng, c: &mut OpCounter) -> Vec<u64> {
        if self.is_zero() || self.deg() == Some(0) {
            return vec![];
        }
        let mut roots = Vec::new();
        let mut f = self.make_monic(fp, c);
        if f.coeff(0) == 0 {
            roots.push(0);
            while !f.is_zero() && f.coeff(0) == 0 {
                f = Poly::from_coeffs(f.coeffs[1..].to_vec());
            }
        }
        if f.deg().unwrap_or(0) == 0 {
            roots.sort_unstable();
            roots.dedup();
            return roots;
        }
        let x = Poly::from_coeffs(vec![0, 1]);
        let xp = x.pow_mod(fp.p, &f, fp, c);
        let mut split = f.gcd(&xp.sub(&x, fp, c), fp, c);
        if split.deg().unwrap_or(0) == 0 {
            roots.sort_unstable();
            roots.dedup();
            return roots;
        }
        let mut stack = vec![split];
        while let Some(cur) = stack.pop() {
            match cur.deg() {
                None | Some(0) => {}
                Some(1) => {
                    let r = fp.neg(cur.coeff(0), c);
                    roots.push(r);
                }
                Some(2) => {
                    // x^2 + b*x + cc = 0
                    let b = cur.coeff(1);
                    let cc = cur.coeff(0);
                    let b2 = fp.sqr(b, c);
                    let four_c = fp.mul(4 % fp.p, cc, c);
                    let disc = fp.sub(b2, four_c, c);
                    if let Some(sd) = fp.sqrt(disc, c) {
                        let inv2 = fp.inv(2, c).unwrap();
                        let nb = fp.neg(b, c);
                        let r1 = fp.mul(fp.add(nb, sd, c), inv2, c);
                        let r2 = fp.mul(fp.sub(nb, sd, c), inv2, c);
                        roots.push(r1);
                        if r2 != r1 {
                            roots.push(r2);
                        }
                    }
                }
                Some(_) => {
                    let shift = rng.gen_range(fp.p);
                    let lin = Poly::from_coeffs(vec![shift, 1]);
                    let pw = lin.pow_mod((fp.p - 1) / 2, &cur, fp, c);
                    let g = cur.gcd(&pw.sub(&Poly::constant(1), fp, c), fp, c);
                    if let Some(dg) = g.deg() {
                        if dg > 0 && dg < cur.deg().unwrap() {
                            let (q, _) = cur.div_rem(&g, fp, c);
                            stack.push(g);
                            stack.push(q);
                            continue;
                        }
                    }
                    stack.push(cur);
                }
            }
        }
        split = Poly::zero();
        let _ = split;
        roots.sort_unstable();
        roots.dedup();
        roots
    }

    pub fn from_roots(roots: &[u64], fp: Fp, c: &mut OpCounter) -> Poly {
        let mut acc = Poly::constant(1);
        for &r in roots {
            let lin = Poly::from_coeffs(vec![fp.neg(r, c), 1]);
            acc = acc.mul(&lin, fp, c);
        }
        acc
    }

    /// Lagrange interpolation through points (xs[i], ys[i]) in F_p.
    pub fn interpolate(xs: &[u64], ys: &[u64], fp: Fp, c: &mut OpCounter) -> Poly {
        assert_eq!(xs.len(), ys.len());
        let n = xs.len();
        let mut acc = Poly::zero();
        for i in 0..n {
            if ys[i] == 0 {
                continue;
            }
            let mut num = Poly::constant(1);
            let mut den = 1u64;
            for j in 0..n {
                if i == j {
                    continue;
                }
                let lin = Poly::from_coeffs(vec![fp.neg(xs[j], c), 1]);
                num = num.mul(&lin, fp, c);
                let diff = fp.sub(xs[i], xs[j], c);
                den = fp.mul(den, diff, c);
            }
            let inv_den = fp.inv(den, c).expect("distinct x nodes");
            let w = fp.mul(ys[i], inv_den, c);
            acc = acc.add(&num.scale(w, fp, c), fp, c);
        }
        acc
    }
}

/// Exact Sylvester resultant of a(X) (degree m) and b(X) (degree n) over F_p.
pub fn sylvester_resultant(a: &[u64], b: &[u64], fp: Fp, c: &mut OpCounter) -> u64 {
    let m = a.len().saturating_sub(1);
    let n = b.len().saturating_sub(1);
    let dim = m + n;
    if dim == 0 {
        return 1;
    }
    let mut mat = vec![vec![0u64; dim]; dim];
    // n rows of a (descending coefficients)
    for row in 0..n {
        for j in 0..=m {
            mat[row][row + j] = a[m - j];
        }
    }
    // m rows of b (descending coefficients)
    for row in 0..m {
        for j in 0..=n {
            mat[n + row][row + j] = b[n - j];
        }
    }
    det_fp(&mut mat, fp, c)
}

/// Exact determinant of a square matrix over F_p.
#[allow(clippy::needless_range_loop)]
pub fn det_fp(mat: &mut [Vec<u64>], fp: Fp, c: &mut OpCounter) -> u64 {
    let n = mat.len();
    let mut det = 1u64;
    let mut sign_neg = false;
    for col in 0..n {
        let mut pivot = None;
        for row in col..n {
            if mat[row][col] != 0 {
                pivot = Some(row);
                break;
            }
        }
        let piv = match pivot {
            Some(r) => r,
            None => return 0,
        };
        if piv != col {
            mat.swap(col, piv);
            sign_neg = !sign_neg;
        }
        let pv = mat[col][col];
        det = fp.mul(det, pv, c);
        let inv_pv = fp.inv(pv, c).unwrap();
        for row in (col + 1)..n {
            let v = mat[row][col];
            if v == 0 {
                continue;
            }
            let factor = fp.mul(v, inv_pv, c);
            mat[row][col] = 0;
            for k in (col + 1)..n {
                let mv = mat[col][k];
                if mv != 0 {
                    let prod = fp.mul(factor, mv, c);
                    mat[row][k] = fp.sub(mat[row][k], prod, c);
                }
            }
        }
    }
    if sign_neg {
        fp.neg(det, c)
    } else {
        det
    }
}

/// Exact F_p Gaussian elimination returning (rank, right-nullspace basis vectors).
#[allow(clippy::needless_range_loop)]
pub fn rref_and_nullspace(rows: &[Vec<u64>], ncols: usize, fp: Fp, c: &mut OpCounter) -> (usize, Vec<Vec<u64>>) {
    let mut mat = rows.to_vec();
    let nrows = mat.len();
    let mut pivot_cols = Vec::new();
    let mut r = 0usize;
    for col in 0..ncols {
        if r >= nrows {
            break;
        }
        let mut piv = None;
        for row in r..nrows {
            if mat[row][col] != 0 {
                piv = Some(row);
                break;
            }
        }
        let p_row = match piv {
            Some(pr) => pr,
            None => continue,
        };
        if p_row != r {
            mat.swap(r, p_row);
        }
        let inv_pv = fp.inv(mat[r][col], c).unwrap();
        for k in col..ncols {
            if mat[r][k] != 0 {
                mat[r][k] = fp.mul(mat[r][k], inv_pv, c);
            }
        }
        for row in 0..nrows {
            if row == r {
                continue;
            }
            let v = mat[row][col];
            if v == 0 {
                continue;
            }
            mat[row][col] = 0;
            for k in (col + 1)..ncols {
                let mrk = mat[r][k];
                if mrk != 0 {
                    let prod = fp.mul(v, mrk, c);
                    mat[row][k] = fp.sub(mat[row][k], prod, c);
                }
            }
        }
        pivot_cols.push(col);
        r += 1;
    }

    let mut is_pivot = vec![false; ncols];
    for &pc in &pivot_cols {
        is_pivot[pc] = true;
    }
    let mut null_basis = Vec::new();
    for free_col in 0..ncols {
        if is_pivot[free_col] {
            continue;
        }
        let mut vec_null = vec![0u64; ncols];
        vec_null[free_col] = 1;
        for (row_idx, &pc) in pivot_cols.iter().enumerate() {
            let val = mat[row_idx][free_col];
            if val != 0 {
                vec_null[pc] = fp.neg(val, c);
            }
        }
        null_basis.push(vec_null);
    }
    (pivot_cols.len(), null_basis)
}

/// Fast exact F_p matrix rank (row echelon without back-substitution).
#[allow(clippy::needless_range_loop)]
pub fn matrix_rank_fp(mut mat: Vec<Vec<u64>>, ncols: usize, fp: Fp, c: &mut OpCounter) -> usize {
    let nrows = mat.len();
    let mut r = 0usize;
    for col in 0..ncols {
        if r >= nrows {
            break;
        }
        let mut piv = None;
        for row in r..nrows {
            if mat[row][col] != 0 {
                piv = Some(row);
                break;
            }
        }
        let p_row = match piv {
            Some(pr) => pr,
            None => continue,
        };
        if p_row != r {
            mat.swap(r, p_row);
        }
        let inv_pv = fp.inv(mat[r][col], c).unwrap();
        for row in (r + 1)..nrows {
            let v = mat[row][col];
            if v == 0 {
                continue;
            }
            let factor = fp.mul(v, inv_pv, c);
            mat[row][col] = 0;
            for k in (col + 1)..ncols {
                let mrk = mat[r][k];
                if mrk != 0 {
                    let prod = fp.mul(factor, mrk, c);
                    mat[row][k] = fp.sub(mat[row][k], prod, c);
                }
            }
        }
        r += 1;
    }
    r
}

/// Solve linear system A * x = b over F_mod (prime modulus r) returning unique solution if full column rank.
#[allow(clippy::needless_range_loop)]
pub fn solve_linear_system_mod(
    rows: &[Vec<u64>],
    rhs: &[u64],
    ncols: usize,
    modulus: u64,
    c: &mut OpCounter,
) -> Option<Vec<u64>> {
    let fr = Fp::new(modulus);
    let nrows = rows.len();
    assert_eq!(nrows, rhs.len());
    let mut aug: Vec<Vec<u64>> = rows
        .iter()
        .zip(rhs.iter())
        .map(|(row, &b)| {
            let mut v = Vec::with_capacity(ncols + 1);
            v.extend_from_slice(row);
            v.push(b % modulus);
            v
        })
        .collect();

    let mut pivot_row_for_col = vec![None; ncols];
    let mut r = 0usize;
    for col in 0..ncols {
        if r >= nrows {
            break;
        }
        let mut piv = None;
        for row in r..nrows {
            if aug[row][col] != 0 {
                piv = Some(row);
                break;
            }
        }
        let p_row = match piv {
            Some(pr) => pr,
            None => continue,
        };
        if p_row != r {
            aug.swap(r, p_row);
        }
        let inv_pv = fr.inv(aug[r][col], c)?;
        for k in col..=ncols {
            if aug[r][k] != 0 {
                aug[r][k] = fr.mul(aug[r][k], inv_pv, c);
            }
        }
        for row in 0..nrows {
            if row == r {
                continue;
            }
            let v = aug[row][col];
            if v == 0 {
                continue;
            }
            aug[row][col] = 0;
            for k in (col + 1)..=ncols {
                let mrk = aug[r][k];
                if mrk != 0 {
                    let prod = fr.mul(v, mrk, c);
                    aug[row][k] = fr.sub(aug[row][k], prod, c);
                }
            }
        }
        pivot_row_for_col[col] = Some(r);
        r += 1;
    }

    if pivot_row_for_col.iter().any(|x| x.is_none()) {
        return None;
    }
    // Check consistency of overdetermined rows.
    for row in r..nrows {
        if aug[row][ncols] != 0 {
            return None;
        }
    }
    let mut sol = vec![0u64; ncols];
    for col in 0..ncols {
        sol[col] = aug[pivot_row_for_col[col].unwrap()][ncols];
    }
    Some(sol)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn poly_roots_and_gcd_exact() {
        let fp = Fp::new(1009);
        let mut c = OpCounter::default();
        let mut rng = FrozenRng::from_domain("test/poly_roots");
        let roots_in = vec![0, 7, 42, 513, 999];
        let p = Poly::from_roots(&roots_in, fp, &mut c);
        let found = p.roots_fp(fp, &mut rng, &mut c);
        assert_eq!(found, roots_in);

        let q = Poly::from_roots(&[7, 42, 888], fp, &mut c);
        let g1 = p.gcd(&q, fp, &mut c);
        let g2 = p.pseudo_gcd(&q, fp, &mut c);
        assert_eq!(g1, g2);
        assert_eq!(g1.roots_fp(fp, &mut rng, &mut c), vec![7, 42]);
    }
}
