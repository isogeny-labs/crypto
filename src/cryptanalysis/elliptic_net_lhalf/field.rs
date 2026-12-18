//! Exact finite fields for the elliptic-net kernels.
//!
//! Two implementations of a small [`Field`] trait: the prime field `F_p` with
//! `p < 2^32` ([`Fp`]) and the extension field `F_{p^m}` in the power basis
//! with `m <= 8` ([`Fq`]).  Characteristics two and three take no special
//! case.  Everything is `std`-only, so the module still builds with a bare
//! `rustc --test`.  [`Counted`] wraps any field and tallies multiplications
//! and inversions for the cost ledger.

use std::cell::Cell;
use std::fmt;

/// Largest extension degree [`Fq`] represents.
pub const MAX_DEGREE: usize = 8;

/// An exact commutative field whose elements carry their own context (the
/// modulus, the basis), so `zero()` and `one()` need no external argument.
pub trait Field: Clone + PartialEq + Eq + fmt::Debug {
    fn zero(&self) -> Self;
    fn one(&self) -> Self;
    fn is_zero(&self) -> bool;
    fn add(&self, rhs: &Self) -> Self;
    fn neg(&self) -> Self;
    fn mul(&self, rhs: &Self) -> Self;
    /// Multiplicative inverse; `None` at zero.
    fn inv(&self) -> Option<Self>;
    fn characteristic(&self) -> u64;
    /// Extension degree over the prime field (1 for [`Fp`]).
    fn degree(&self) -> usize;
    /// Image of an integer, reduced through the prime field.
    fn of_i64(&self, n: i64) -> Self;
    /// The canonical representative in `[0, p)` when `self` lies in the prime
    /// field.
    fn to_i64(&self) -> Option<i64>;
    /// Number of elements; saturates at `u64::MAX`.
    fn size(&self) -> u64;
    /// Element number `index` of the enumerations `size` counts, with digit
    /// `i` of `index` in base `p` the coefficient of `t^i`.
    fn element(&self, index: u64) -> Self;
    fn index(&self) -> u64;

    #[inline]
    fn sub(&self, rhs: &Self) -> Self {
        self.add(&rhs.neg())
    }
    #[inline]
    fn square(&self) -> Self {
        self.mul(self)
    }
    /// `self^e` by binary exponentiation.
    fn pow(&self, e: u64) -> Self {
        if e == 0 {
            return self.one();
        }
        let mut result = self.one();
        let mut base = self.clone();
        let mut e = e;
        while e > 1 {
            if e & 1 == 1 {
                result = result.mul(&base);
            }
            base = base.square();
            e >>= 1;
        }
        result.mul(&base)
    }
    #[inline]
    fn add_i64(&self, n: i64) -> Self {
        self.add(&self.of_i64(n))
    }
    #[inline]
    fn mul_i64(&self, n: i64) -> Self {
        self.mul(&self.of_i64(n))
    }
    /// `self / rhs`; panics at `rhs == 0`.
    #[inline]
    fn div(&self, rhs: &Self) -> Self {
        self.mul(&rhs.inv().expect("division by zero"))
    }
}

/// Inverse of `a` modulo the prime `m`, by the extended Euclidean algorithm.
pub fn inv_mod(a: u64, m: u64) -> u64 {
    let (mut old_r, mut r) = ((a % m) as i128, m as i128);
    let (mut old_s, mut s) = (1i128, 0i128);
    while r != 0 {
        let q = old_r / r;
        (old_r, r) = (r, old_r - q * r);
        (old_s, s) = (s, old_s - q * s);
    }
    debug_assert_eq!(old_r, 1, "{a} is not invertible modulo {m}");
    old_s.rem_euclid(m as i128) as u64
}

/// Prime field `F_p` for a prime `p < 2^32`.
#[derive(Clone, Copy, PartialEq, Eq, Hash, Debug)]
pub struct Fp {
    pub p: u64,
    pub v: u64,
}

impl Fp {
    pub fn new(p: u64, v: u64) -> Self {
        debug_assert!((2..(1 << 32)).contains(&p), "Fp needs 2 <= p < 2^32");
        Self { p, v: v % p }
    }
    /// Tonelli–Shanks square root; `None` for a non-square.
    pub fn sqrt(&self) -> Option<Fp> {
        if self.v == 0 || self.p == 2 {
            return Some(*self);
        }
        let one = Fp::new(self.p, 1);
        if self.pow(self.p / 2) != one {
            return None;
        }
        if self.p % 4 == 3 {
            return Some(self.pow((self.p + 1) / 4));
        }
        let (mut q, mut s) = (self.p - 1, 0u32);
        while q % 2 == 0 {
            q /= 2;
            s += 1;
        }
        let mut z = Fp::new(self.p, 2);
        while z.pow(self.p / 2) == one {
            z = Fp::new(self.p, z.v + 1);
        }
        let mut m = s;
        let mut c = z.pow(q);
        let mut t = self.pow(q);
        let mut r = self.pow(q.div_ceil(2));
        while t != one {
            let mut i = 0u32;
            let mut t2 = t;
            while t2 != one {
                t2 = t2.square();
                i += 1;
            }
            let mut b = c;
            for _ in 0..(m - i - 1) {
                b = b.square();
            }
            m = i;
            c = b.square();
            t = t.mul(&c);
            r = r.mul(&b);
        }
        Some(r)
    }
}

impl Field for Fp {
    fn zero(&self) -> Self {
        Self { p: self.p, v: 0 }
    }
    fn one(&self) -> Self {
        Self {
            p: self.p,
            v: 1 % self.p,
        }
    }
    fn is_zero(&self) -> bool {
        self.v == 0
    }
    fn add(&self, rhs: &Self) -> Self {
        debug_assert_eq!(self.p, rhs.p);
        let s = self.v + rhs.v;
        Self {
            p: self.p,
            v: if s >= self.p { s - self.p } else { s },
        }
    }
    fn neg(&self) -> Self {
        Self {
            p: self.p,
            v: if self.v == 0 { 0 } else { self.p - self.v },
        }
    }
    fn mul(&self, rhs: &Self) -> Self {
        debug_assert_eq!(self.p, rhs.p);
        Self {
            p: self.p,
            v: ((self.v as u128 * rhs.v as u128) % self.p as u128) as u64,
        }
    }
    fn inv(&self) -> Option<Self> {
        if self.v == 0 {
            None
        } else {
            Some(Self {
                p: self.p,
                v: inv_mod(self.v, self.p),
            })
        }
    }
    fn characteristic(&self) -> u64 {
        self.p
    }
    fn degree(&self) -> usize {
        1
    }
    fn of_i64(&self, n: i64) -> Self {
        Self {
            p: self.p,
            v: n.rem_euclid(self.p as i64) as u64,
        }
    }
    fn to_i64(&self) -> Option<i64> {
        Some(self.v as i64)
    }
    fn size(&self) -> u64 {
        self.p
    }
    fn element(&self, index: u64) -> Self {
        Self {
            p: self.p,
            v: index % self.p,
        }
    }
    fn index(&self) -> u64 {
        self.v
    }
}

// ---------------------------------------------------------------------------
// Polynomials over F_p as trimmed little-endian coefficient vectors.
// ---------------------------------------------------------------------------

fn ptrim(v: &mut Vec<u64>) {
    while v.last() == Some(&0) {
        v.pop();
    }
}

/// `a mod f` for a monic `f`.
fn pmod(a: &mut Vec<u64>, f: &[u64], p: u64) {
    let n = f.len();
    debug_assert!(n >= 1);
    for k in (n..a.len()).rev() {
        let c = a[k];
        if c == 0 {
            continue;
        }
        for j in 0..n {
            let sub = (c as u128 * f[j] as u128) % p as u128;
            a[k - n + j] = ((a[k - n + j] as u128 + p as u128 - sub) % p as u128) as u64;
        }
        a[k] = 0;
    }
    a.truncate(n);
    ptrim(a);
}

fn pmulmod(a: &[u64], b: &[u64], f: &[u64], p: u64) -> Vec<u64> {
    let mut acc = vec![0u128; a.len() + b.len().saturating_sub(1)];
    for (i, &x) in a.iter().enumerate() {
        if x == 0 {
            continue;
        }
        for (j, &y) in b.iter().enumerate() {
            acc[i + j] += x as u128 * y as u128;
        }
    }
    let mut c: Vec<u64> = acc.iter().map(|&t| (t % p as u128) as u64).collect();
    pmod(&mut c, f, p);
    c
}

fn ppowmod(base: &[u64], e: u64, f: &[u64], p: u64) -> Vec<u64> {
    let mut result = vec![1 % p];
    let mut b = base.to_vec();
    let mut e = e;
    while e > 0 {
        if e & 1 == 1 {
            result = pmulmod(&result, &b, f, p);
        }
        b = pmulmod(&b, &b, f, p);
        e >>= 1;
    }
    result
}

/// Monic `gcd(a, b)` of full coefficient vectors; the zero vector when both
/// inputs are zero.
fn pgcd(a: &[u64], b: &[u64], p: u64) -> Vec<u64> {
    let (mut r0, mut r1) = (a.to_vec(), b.to_vec());
    ptrim(&mut r0);
    ptrim(&mut r1);
    while !r1.is_empty() {
        let (_, rem) = pdivmod(&r0, &r1, p);
        r0 = r1;
        r1 = rem;
    }
    if let Some(&lead) = r0.last() {
        let il = inv_mod(lead, p);
        for c in &mut r0 {
            *c = (*c as u128 * il as u128 % p as u128) as u64;
        }
    }
    r0
}

/// `(quotient, remainder)` of `a` by a nonzero `b`.
fn pdivmod(a: &[u64], b: &[u64], p: u64) -> (Vec<u64>, Vec<u64>) {
    let mut rem = a.to_vec();
    if b.is_empty() {
        return (Vec::new(), rem);
    }
    let mut q = vec![0u64; a.len().saturating_sub(b.len()) + 1];
    let il = inv_mod(*b.last().expect("nonempty"), p);
    while rem.len() >= b.len() {
        let shift = rem.len() - b.len();
        let factor = (*rem.last().expect("nonempty") as u128 * il as u128 % p as u128) as u64;
        q[shift] = factor;
        for j in 0..b.len() {
            let sub = (factor as u128 * b[j] as u128) % p as u128;
            rem[shift + j] = ((rem[shift + j] as u128 + p as u128 - sub) % p as u128) as u64;
        }
        ptrim(&mut rem);
    }
    ptrim(&mut q);
    (q, rem)
}

/// `(g, s)` with `a * s + f * t = g` for some `t`, `g` monic; the extended
/// Euclidean algorithm on polynomials.
fn pxgcd(a: &[u64], f: &[u64], p: u64) -> (Vec<u64>, Vec<u64>) {
    let (mut r0, mut r1) = (a.to_vec(), f.to_vec());
    let (mut s0, mut s1) = (vec![1 % p], vec![0u64]);
    ptrim(&mut r0);
    ptrim(&mut r1);
    while !r1.is_empty() {
        let (q, _rem) = pdivmod(&r0, &r1, p);
        // (r0, r1) <- (r1, r0 - q r1) and (s0, s1) <- (s1, s0 - q s1).
        let qr = pmul_full(&q, &r1, p);
        let qs = pmul_full(&q, &s1, p);
        let new_r = psub(&r0, &qr, p);
        let new_s = psub(&s0, &qs, p);
        r0 = r1;
        r1 = new_r;
        s0 = s1;
        s1 = new_s;
    }
    if let Some(&lead) = r0.last() {
        let il = inv_mod(lead, p);
        for c in &mut r0 {
            *c = (*c as u128 * il as u128 % p as u128) as u64;
        }
        for c in &mut s0 {
            *c = (*c as u128 * il as u128 % p as u128) as u64;
        }
    }
    (r0, s0)
}

fn pmul_full(a: &[u64], b: &[u64], p: u64) -> Vec<u64> {
    let mut acc = vec![0u128; a.len() + b.len().saturating_sub(1)];
    for (i, &x) in a.iter().enumerate() {
        for (j, &y) in b.iter().enumerate() {
            acc[i + j] += x as u128 * y as u128;
        }
    }
    let mut c: Vec<u64> = acc.iter().map(|&t| (t % p as u128) as u64).collect();
    ptrim(&mut c);
    c
}

fn psub(a: &[u64], b: &[u64], p: u64) -> Vec<u64> {
    let n = a.len().max(b.len());
    let mut c = vec![0u64; n];
    for i in 0..n {
        let x = a.get(i).copied().unwrap_or(0) as u128;
        let y = b.get(i).copied().unwrap_or(0) as u128;
        c[i] = ((x + p as u128 - y) % p as u128) as u64;
    }
    ptrim(&mut c);
    c
}

// ---------------------------------------------------------------------------
// F_{p^m}
// ---------------------------------------------------------------------------

/// Extension field `F_p[t]/(f(t))` with `f` monic irreducible of degree at most
/// [`MAX_DEGREE`], elements in the power basis `1, t, ..., t^{m-1}`.
#[derive(Clone, PartialEq, Eq)]
pub struct Fq {
    p: u64,
    n: usize,
    /// Low coefficients `f(0..n)` of the monic modulus.
    f: [u64; MAX_DEGREE],
    v: [u64; MAX_DEGREE],
}

impl fmt::Debug for Fq {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        write!(
            f,
            "Fq(p={}, f={:?}, v={:?})",
            self.p,
            &self.f[..self.n],
            &self.v[..self.n]
        )
    }
}

/// Is the monic polynomial with low coefficients `low` irreducible over `F_p`?
pub fn is_irreducible(low: &[u64], p: u64) -> bool {
    let n = low.len();
    if p < 2 || low.iter().any(|&c| c >= p) {
        return false;
    }
    if n == 1 {
        return true;
    }
    if low[0] == 0 {
        return false;
    }
    // The full modulus, leading coefficient included.
    let mut full = low.to_vec();
    full.push(1);
    // t^{p^k} mod f, applied k times one Frobenius step at a time.
    let x = vec![0u64, 1 % p];
    let mut cur = x.clone();
    for _ in 0..n {
        cur = ppowmod(&cur, p, low, p);
    }
    if cur != x {
        return false;
    }
    let mut primes = Vec::new();
    let mut m = n;
    let mut ell = 2u64;
    while ell * ell <= m as u64 {
        if m.is_multiple_of(ell as usize) {
            primes.push(ell);
            while m.is_multiple_of(ell as usize) {
                m /= ell as usize;
            }
        }
        ell += 1;
    }
    if m > 1 {
        primes.push(m as u64);
    }
    for ell in primes {
        let mut cur = x.clone();
        for _ in 0..(n / ell as usize) {
            cur = ppowmod(&cur, p, low, p);
        }
        let diff = psub(&cur, &x, p);
        if pgcd(&diff, &full, p).len() != 1 {
            return false;
        }
    }
    true
}

/// The least monic irreducible polynomial of degree `n` over `F_p` in the
/// order of the integer `sum c_i p^i`, as its low coefficients.
pub fn irreducible_modulus(p: u64, n: usize) -> Vec<u64> {
    assert!(p >= 2 && (1..=MAX_DEGREE).contains(&n), "bad field size");
    if n == 1 {
        return vec![0];
    }
    let count = (p as u128).pow(n as u32);
    assert!(count <= 1 << 40, "field too large to search");
    for c in 1..count as u64 {
        let mut digits = vec![0u64; n];
        let mut rest = c;
        for d in digits.iter_mut() {
            *d = rest % p;
            rest /= p;
        }
        if digits[0] == 0 {
            continue;
        }
        if is_irreducible(&digits, p) {
            return digits;
        }
    }
    unreachable!("an irreducible polynomial of every degree exists");
}

// ---------------------------------------------------------------------------
// 256-bit unsigned helpers for the Tonelli-Shanks exponent. p < 2^32 and
// n <= MAX_DEGREE = 8, so p^n < 2^256 fits in four u64 limbs; the exponent
// (p^n - 1) and its 2-adic pieces are carried in this fixed-width arithmetic
// because Field::pow takes a u64 exponent.
// ---------------------------------------------------------------------------

/// `p^n` as four limbs, by repeated 256-bit multiplication by `p`.
fn u256_pow(p: u64, n: usize) -> [u64; 4] {
    let mut acc = [1u64, 0, 0, 0];
    for _ in 0..n {
        acc = u256_mul_small(acc, p);
    }
    acc
}

fn u256_mul_small(x: [u64; 4], m: u64) -> [u64; 4] {
    let mut out = [0u64; 4];
    let mut carry = 0u128;
    for i in 0..4 {
        let prod = (x[i] as u128) * (m as u128) + carry;
        out[i] = prod as u64;
        carry = prod >> 64;
    }
    out
}

/// `x - 1`, for `x >= 1`.
fn u256_pred(x: [u64; 4]) -> [u64; 4] {
    let mut out = x;
    for i in 0..4 {
        let (d, borrow) = out[i].overflowing_sub(1);
        out[i] = d;
        if !borrow {
            break;
        }
    }
    out
}

/// `x + k` for a small `k`.
fn u256_add_small(x: [u64; 4], k: u64) -> [u64; 4] {
    let mut out = x;
    let mut carry = k as u128;
    for i in 0..4 {
        let s = out[i] as u128 + carry;
        out[i] = s as u64;
        carry = s >> 64;
        if carry == 0 {
            break;
        }
    }
    out
}

/// `x >> s` for `s < 256`.
fn u256_shr(x: [u64; 4], s: u32) -> [u64; 4] {
    let limb = (s / 64) as usize;
    let rem = s % 64;
    let mut out = [0u64; 4];
    if rem == 0 {
        out[..4 - limb].copy_from_slice(&x[limb..]);
    } else {
        for i in limb..4 {
            let hi = if i + 1 < 4 { x[i + 1] << (64 - rem) } else { 0 };
            out[i - limb] = (x[i] >> rem) | hi;
        }
    }
    out
}

fn u256_is_even(x: [u64; 4]) -> bool {
    x[0] & 1 == 0
}

impl Fq {
    /// The zero element of `F_p[t]/(f)` for the monic `f` given by its low
    /// coefficients.  The caller supplies an irreducible `f`; a reducible one
    /// yields a ring in which some nonzero elements have no inverse.
    pub fn new(p: u64, modulus: &[u64]) -> Option<Self> {
        let n = modulus.len();
        if !(2..(1 << 32)).contains(&p)
            || p >= 1 << 32
            || !(1..=MAX_DEGREE).contains(&n)
            || modulus.iter().any(|&c| c >= p)
        {
            return None;
        }
        let mut f = [0u64; MAX_DEGREE];
        f[..n].copy_from_slice(modulus);
        Some(Self {
            p,
            n,
            f,
            v: [0u64; MAX_DEGREE],
        })
    }

    /// The zero element of `F_{p^n}`, with the modulus [`irreducible_modulus`]
    /// returns.
    pub fn extension(p: u64, n: usize) -> Self {
        Self::new(p, &irreducible_modulus(p, n)).expect("irreducible modulus")
    }

    pub fn modulus(&self) -> &[u64] {
        &self.f[..self.n]
    }

    fn pack(&self, low: &[u64]) -> Self {
        let mut v = [0u64; MAX_DEGREE];
        v[..low.len().min(self.n)].copy_from_slice(&low[..low.len().min(self.n)]);
        Self {
            p: self.p,
            n: self.n,
            f: self.f,
            v,
        }
    }

    /// `self^e` for a 256-bit exponent `e` (four limbs, least significant
    /// last), by the square-and-multiply method from the most significant
    /// bit. Used by [`Fq::sqrt`], whose exponents do not fit a `u64`.
    fn pow256(&self, e: &[u64; 4]) -> Self {
        let mut result = self.one();
        let a = self.clone();
        for limb in e.iter().rev() {
            let mut bit = 1u64 << 63;
            for _ in 0..64 {
                result = result.square();
                if limb & bit != 0 {
                    result = result.mul(&a);
                }
                bit >>= 1;
            }
        }
        result
    }

    /// The next field element in the base-`p` enumeration `element(0..size)`:
    /// increments the low coefficients with carry, so a walk from any element
    /// visits every element of `F_{p^n}` in index order.
    fn next_element(&self, z: &Self) -> Self {
        let mut v = z.v;
        let mut i = 0;
        while i < self.n {
            v[i] += 1;
            if v[i] < self.p {
                break;
            }
            v[i] = 0;
            i += 1;
        }
        self.pack(&v[..self.n])
    }

    /// Tonelli-Shanks square root in `F_{p^n}`; `None` for a non-square.
    ///
    /// In characteristic two the squaring map is the Frobenius automorphism,
    /// so `a^(2^(n-1))` is the unique square root (`(a^(2^(n-1)))^2 =
    /// a^(2^n) = a` on `F_{2^n}`). For odd `p` the exponent `p^n - 1` is
    /// carried as 256-bit limbs (p < 2^32, n <= 8 give p^n < 2^256), so no
    /// field size is too large: Euler's criterion `a^((p^n-1)/2) = 1` decides
    /// squareness; `p^n ≡ 3 (mod 4)` is a single exponentiation
    /// `a^((p^n+1)/4)`; otherwise the Tonelli-Shanks loop runs over the
    /// 2-adic decomposition `p^n - 1 = 2^s q`.
    ///
    /// The non-residue `z` (with `z^((p^n-1)/2) = -1`) is found by a walk in
    /// the base-p enumeration: for odd `n` a small integer works (a non-square
    /// of `F_p` stays a non-square of `F_{p^n}`); for even `n` every element of
    /// `F_p` is a square in `F_{p^n}`, so the walk starts at `t` and crosses
    /// the prime subfield in one step. Both walks meet a non-residue in
    /// expectation after O(1) steps, since half the field is non-squares.
    pub fn sqrt(&self) -> Option<Self> {
        if self.is_zero() {
            return Some(self.clone());
        }
        let one = self.one();
        if self.p == 2 {
            debug_assert!((1..=MAX_DEGREE).contains(&self.n));
            return Some(self.pow(1u64 << (self.n - 1)));
        }
        let pn1 = u256_pred(u256_pow(self.p, self.n));
        let half = u256_shr(pn1, 1);
        // Euler's criterion: a is a square iff a^((p^n-1)/2) = 1.
        if self.pow256(&half) != one {
            return None;
        }
        // p odd: p^n ≡ 3 (mod 4) exactly when p ≡ 3 (mod 4) and n is odd.
        if self.p % 4 == 3 && self.n % 2 == 1 {
            // sqrt(a) = a^((p^n+1)/4) = a^((pn1 + 2) >> 2).
            let e = u256_shr(u256_add_small(pn1, 2), 2);
            return Some(self.pow256(&e));
        }
        // Tonelli-Shanks: p^n - 1 = 2^s * q with q odd.
        let mut q = pn1;
        let mut s = 0u32;
        while u256_is_even(q) {
            q = u256_shr(q, 1);
            s += 1;
        }
        let neg_one = one.neg();
        // A non-residue z: z^((p^n-1)/2) = -1.
        let mut z = if self.n % 2 == 1 {
            self.of_i64(2)
        } else {
            // n even: F_p is all squares in F_{p^n}; start at t (index p).
            self.pack(&[0, 1])
        };
        let mut guard = 0u64;
        while z.pow256(&half) != neg_one {
            z = self.next_element(&z);
            guard += 1;
            debug_assert!(guard < 1 << 20, "non-residue search did not terminate");
        }
        let mut m = s;
        let mut c = z.pow256(&q);
        let mut t = self.pow256(&q);
        // q is odd, so (q+1)/2 = (q + 1) >> 1.
        let mut r = self.pow256(&u256_shr(u256_add_small(q, 1), 1));
        while t != one {
            let mut i = 0u32;
            let mut t2 = t.clone();
            while t2 != one {
                t2 = t2.square();
                i += 1;
            }
            let mut b = c.clone();
            for _ in 0..(m - i - 1) {
                b = b.square();
            }
            m = i;
            c = b.square();
            t = t.mul(&c);
            r = r.mul(&b);
        }
        Some(r)
    }
}

/// One multiplication in the ring, returning the low coefficients.
fn fq_mul_raw(a: &[u64], b: &[u64], f: &[u64], p: u64) -> Vec<u64> {
    let n = f.len();
    let mut acc = vec![0u128; 2 * n - 1];
    for i in 0..n {
        if a[i] == 0 {
            continue;
        }
        for j in 0..n {
            acc[i + j] += a[i] as u128 * b[j] as u128;
        }
    }
    let mut c: Vec<u64> = acc.iter().map(|&t| (t % p as u128) as u64).collect();
    for k in (n..2 * n - 1).rev() {
        let ck = c[k];
        if ck == 0 {
            continue;
        }
        for j in 0..n {
            let sub = (ck as u128 * f[j] as u128) % p as u128;
            c[k - n + j] = ((c[k - n + j] as u128 + p as u128 - sub) % p as u128) as u64;
        }
        c[k] = 0;
    }
    c.truncate(n);
    c
}

impl Field for Fq {
    fn zero(&self) -> Self {
        self.pack(&[])
    }
    fn one(&self) -> Self {
        self.pack(&[1 % self.p])
    }
    fn is_zero(&self) -> bool {
        self.v[..self.n].iter().all(|&c| c == 0)
    }
    fn add(&self, rhs: &Self) -> Self {
        debug_assert_eq!((self.p, self.n, self.f), (rhs.p, rhs.n, rhs.f));
        let mut v = [0u64; MAX_DEGREE];
        for i in 0..self.n {
            let s = self.v[i] + rhs.v[i];
            v[i] = if s >= self.p { s - self.p } else { s };
        }
        Self {
            p: self.p,
            n: self.n,
            f: self.f,
            v,
        }
    }
    fn neg(&self) -> Self {
        let mut v = [0u64; MAX_DEGREE];
        for i in 0..self.n {
            v[i] = if self.v[i] == 0 {
                0
            } else {
                self.p - self.v[i]
            };
        }
        Self {
            p: self.p,
            n: self.n,
            f: self.f,
            v,
        }
    }
    fn mul(&self, rhs: &Self) -> Self {
        debug_assert_eq!((self.p, self.n, self.f), (rhs.p, rhs.n, rhs.f));
        let c = fq_mul_raw(
            &self.v[..self.n],
            &rhs.v[..self.n],
            &self.f[..self.n],
            self.p,
        );
        self.pack(&c)
    }
    fn inv(&self) -> Option<Self> {
        if self.is_zero() {
            return None;
        }
        let mut a = self.v[..self.n].to_vec();
        ptrim(&mut a);
        // The full modulus, leading coefficient included.
        let mut modulus = self.f[..self.n].to_vec();
        modulus.push(1);
        let (g, s) = pxgcd(&a, &modulus, self.p);
        if g.len() != 1 {
            return None; // zero divisor: the modulus is not irreducible
        }
        let ig = inv_mod(g[0], self.p);
        let s: Vec<u64> = s
            .iter()
            .map(|&c| (c as u128 * ig as u128 % self.p as u128) as u64)
            .collect();
        let mut s = s;
        pmod(&mut s, &self.f[..self.n], self.p);
        Some(self.pack(&s))
    }
    fn characteristic(&self) -> u64 {
        self.p
    }
    fn degree(&self) -> usize {
        self.n
    }
    fn of_i64(&self, n: i64) -> Self {
        let mut v = [0u64; MAX_DEGREE];
        v[0] = n.rem_euclid(self.p as i64) as u64;
        Self {
            p: self.p,
            n: self.n,
            f: self.f,
            v,
        }
    }
    fn to_i64(&self) -> Option<i64> {
        if self.v[1..self.n].iter().any(|&c| c != 0) {
            None
        } else {
            Some(self.v[0] as i64)
        }
    }
    fn size(&self) -> u64 {
        let mut size = 1u128;
        for _ in 0..self.n {
            size = (size * self.p as u128).min(u64::MAX as u128);
        }
        size as u64
    }
    fn element(&self, index: u64) -> Self {
        let mut v = [0u64; MAX_DEGREE];
        let mut rest = index;
        for slot in v.iter_mut().take(self.n) {
            *slot = rest % self.p;
            rest /= self.p;
        }
        Self {
            p: self.p,
            n: self.n,
            f: self.f,
            v,
        }
    }
    fn index(&self) -> u64 {
        let mut idx = 0u128;
        for i in (0..self.n).rev() {
            idx = idx * self.p as u128 + self.v[i] as u128;
        }
        idx.min(u64::MAX as u128) as u64
    }
}

// ---------------------------------------------------------------------------
// Counting wrapper
// ---------------------------------------------------------------------------

thread_local! {
    static OPS_MUL: Cell<u64> = const { Cell::new(0) };
    static OPS_INV: Cell<u64> = const { Cell::new(0) };
}

/// Multiplications and inversions since the last [`reset_ops`].
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
pub struct OpCounts {
    pub mul: u64,
    pub inv: u64,
}

pub fn reset_ops() {
    OPS_MUL.with(|c| c.set(0));
    OPS_INV.with(|c| c.set(0));
}

pub fn take_ops() -> OpCounts {
    OpCounts {
        mul: OPS_MUL.with(Cell::get),
        inv: OPS_INV.with(Cell::get),
    }
}

/// A field element that counts its multiplications and inversions.
#[derive(Clone, PartialEq, Eq, Debug)]
pub struct Counted<F>(pub F);

impl<F: Field> Field for Counted<F> {
    fn zero(&self) -> Self {
        Counted(self.0.zero())
    }
    fn one(&self) -> Self {
        Counted(self.0.one())
    }
    fn is_zero(&self) -> bool {
        self.0.is_zero()
    }
    fn add(&self, rhs: &Self) -> Self {
        Counted(self.0.add(&rhs.0))
    }
    fn neg(&self) -> Self {
        Counted(self.0.neg())
    }
    fn mul(&self, rhs: &Self) -> Self {
        OPS_MUL.with(|c| c.set(c.get() + 1));
        Counted(self.0.mul(&rhs.0))
    }
    fn inv(&self) -> Option<Self> {
        OPS_INV.with(|c| c.set(c.get() + 1));
        self.0.inv().map(Counted)
    }
    fn characteristic(&self) -> u64 {
        self.0.characteristic()
    }
    fn degree(&self) -> usize {
        self.0.degree()
    }
    fn of_i64(&self, n: i64) -> Self {
        Counted(self.0.of_i64(n))
    }
    fn to_i64(&self) -> Option<i64> {
        self.0.to_i64()
    }
    fn size(&self) -> u64 {
        self.0.size()
    }
    fn element(&self, index: u64) -> Self {
        Counted(self.0.element(index))
    }
    fn index(&self) -> u64 {
        self.0.index()
    }
}

#[cfg(test)]
mod tests {
    use super::super::curve::Curve;
    use super::*;

    /// Small fields, exhaustive: `sqrt` is `Some` exactly on the squares (the
    /// oracle squares every element), and a returned root squares back to the
    /// input. Covers odd and even extension degrees and both characteristics.
    #[test]
    fn fq_sqrt_small_fields_exhaustive() {
        for (p, n) in [
            (2u64, 3usize),
            (2, 5),
            (3, 2),
            (3, 4),
            (5, 2),
            (7, 2),
            (11, 3),
        ] {
            let ctx = Fq::extension(p, n);
            let size = ctx.size() as usize;
            let mut squares = vec![false; size];
            for i in 0..size {
                let x = ctx.element(i as u64);
                squares[x.square().index() as usize] = true;
            }
            for i in 0..size {
                let a = ctx.element(i as u64);
                match a.sqrt() {
                    Some(r) => {
                        assert!(
                            squares[i],
                            "sqrt returned a root for a non-square: p={p} n={n} index={i}"
                        );
                        assert_eq!(
                            r.square(),
                            a,
                            "root does not square back: p={p} n={n} index={i}"
                        );
                    }
                    None => {
                        assert!(
                            !squares[i],
                            "sqrt returned None for a square: p={p} n={n} index={i}"
                        );
                    }
                }
            }
        }
    }

    /// Characteristic two: the squaring map is the Frobenius automorphism, so
    /// every element has the unique square root `a^(2^(n-1))`. Exhaustive.
    #[test]
    fn fq_sqrt_characteristic_two_is_frobenius() {
        for n in [2usize, 3, 5, 8] {
            let ctx = Fq::extension(2, n);
            let size = ctx.size() as usize;
            for i in 0..size {
                let a = ctx.element(i as u64);
                let r = a.sqrt().expect("every element of F_{2^n} is a square");
                assert_eq!(r.square(), a, "Frobenius root does not square back: n={n}");
            }
        }
    }

    /// Larger fields, deterministic spread sample: a root squares back, and a
    /// `None` is confirmed a non-square by Euler's criterion computed
    /// independently of the search. (p^n < 2^64 here, so the exponent fits.)
    #[test]
    fn fq_sqrt_larger_fields_sampled() {
        for (p, n) in [
            (101u64, 2usize),
            (47, 2),
            (13, 4),
            (1021, 2),
            (3, 6),
            (5, 5),
        ] {
            let ctx = Fq::extension(p, n);
            let size = ctx.size();
            let one = ctx.one();
            let neg_one = one.neg();
            let euler_exp = (size - 1) / 2;
            let mut some_count = 0u64;
            for j in 0..300u64 {
                let idx = (j * 7919 + 13) % size;
                let a = ctx.element(idx);
                match a.sqrt() {
                    Some(r) => {
                        some_count += 1;
                        assert_eq!(
                            r.square(),
                            a,
                            "root does not square back: p={p} n={n} idx={idx}"
                        );
                    }
                    None => {
                        assert_eq!(
                            a.pow(euler_exp),
                            neg_one,
                            "None returned for a square: p={p} n={n} idx={idx}"
                        );
                    }
                }
            }
            // Both classes are met: the sample is not all-squares or all-non.
            assert!(
                some_count > 0 && some_count < 300,
                "p={p} n={n} sample degenerate"
            );
        }
    }

    /// Edge cases: zero and one.
    #[test]
    fn fq_sqrt_edges() {
        for (p, n) in [(3u64, 2usize), (5, 2), (2, 3), (7, 2)] {
            let ctx = Fq::extension(p, n);
            let zero = ctx.zero();
            assert_eq!(zero.sqrt(), Some(zero.clone()), "sqrt(0) = 0: p={p} n={n}");
            let one = ctx.one();
            let r = one.sqrt().expect("1 is a square");
            assert_eq!(r.square(), one, "sqrt(1) squares back: p={p} n={n}");
        }
    }

    /// The open thread this closes: an extension-field point is found by a
    /// Tonelli-Shanks root, not by enumeration. A short Weierstrass curve over
    /// F_{p^2}; for an abscissa in the prime subfield the curve equation has a
    /// root over F_{p^2} (every element of F_p is a square in F_{p^2} for the
    /// even degree), and the lift `y = (s - L(x)) / 2`, `s = sqrt(L(x)^2 +
    /// 4 N(x))` produces a point on the curve. Mirrors the mode's `lift`.
    #[test]
    fn fq_sqrt_enables_extension_field_lift() {
        for (p, a, b) in [(47u64, 1i64, 2i64), (61, 3, 5), (101, 2, 7)] {
            let ctx = Fq::extension(p, 2);
            let mk = |k: i64| ctx.of_i64(k);
            let curve = Curve::new([mk(0), mk(0), mk(0), mk(a), mk(b)]).expect("nonsingular");
            // Scan the prime subfield for an abscissa whose curve equation has
            // no root over F_p but does over F_{p^2} -- the mode's NoLift case.
            let mut found_pointless_over_fp = false;
            for xv in 0..p {
                let x = ctx.of_i64(xv as i64);
                let n = curve.rhs(&x);
                // Over F_p: is N(x) a square? (Embed F_p into F_{p^2}.)
                let over_fp_square = Fp::new(p, xv).sqrt().is_some();
                // Over F_{p^2}: the lift via the Tonelli-Shanks root.
                let l = curve.ell(&x);
                let w = l.square().add(&n.mul_i64(4));
                let s = w
                    .sqrt()
                    .expect("N(x) is a square in F_{p^2} for even degree");
                let two_inv = mk(2).inv().expect("2 invertible");
                let y = s.sub(&l).mul(&two_inv);
                assert!(
                    curve.on_curve(&Some((x.clone(), y.clone()))),
                    "lifted point not on curve: p={p} x={xv}"
                );
                assert_eq!(
                    y.square().add(&l.mul(&y)),
                    n,
                    "curve equation not satisfied"
                );
                if !over_fp_square {
                    found_pointless_over_fp = true;
                }
            }
            assert!(
                found_pointless_over_fp,
                "no abscissa was pointless over F_p: p={p} (the quadratic-extension resolution would be vacuous)"
            );
        }
    }
}
