//! Finite fields for the genus-3 P2 round-2 toy gate: `F_p` (p < 2^32) and the
//! extensions `F_{p^k}`, k <= 4. Extension elements are fixed-capacity
//! little-endian coefficient vectors ([`El4`], no heap per operation — the
//! counting chain does ~10^8 field multiplications at k = 3). Deterministic
//! modulus search (first monic polynomial in lexicographic order with no
//! factor of degree < deg: root-free for deg 2, 3; for deg 4 also no monic
//! quadratic factor), so replays are byte-stable.
//!
//! Native port of the counting chain in
//! `research/g3_affine_isogeny_points_20261202/src/verify_p47.py` (Python
//! stays only as frozen P1 evidence; the round-2 execution path is this Rust
//! module, per AGENTS.md "no Python").

/// Fixed-capacity extension-field element: little-endian coefficients
/// `[c0, c1, c2, c3]`; entries beyond the field degree are zero.
#[derive(Clone, Copy, PartialEq, Eq, Debug, Default, Hash)]
pub struct El4(pub [u64; 4]);

impl El4 {
    pub const fn c0(&self) -> u64 {
        self.0[0]
    }
}

pub trait Field: Clone + PartialEq + std::fmt::Debug {
    type El: Clone + PartialEq + std::fmt::Debug;
    fn zero(&self) -> Self::El;
    fn one(&self) -> Self::El;
    /// Image of an integer (reduced mod p).
    fn from_u64(&self, n: u64) -> Self::El;
    fn add(&self, a: &Self::El, b: &Self::El) -> Self::El;
    fn sub(&self, a: &Self::El, b: &Self::El) -> Self::El;
    fn mul(&self, a: &Self::El, b: &Self::El) -> Self::El;
    fn neg(&self, a: &Self::El) -> Self::El;
    fn pow(&self, a: &Self::El, e: u64) -> Self::El;
    /// Multiplicative inverse (panics on zero).
    fn inv(&self, a: &Self::El) -> Self::El;
    fn is_zero(&self, a: &Self::El) -> bool;
    /// Field cardinality q = p^k.
    fn order(&self) -> u64;
    /// Every field element, in a fixed deterministic order (q small in this
    /// study: at most p^3 <= 97^3 < 10^6).
    fn elements(&self) -> Vec<Self::El>;
}

/// Legendre symbol helper for prime fields: 1 = nonzero square, -1 = nonsquare,
/// 0 = zero. Uses Euler's criterion.
#[allow(dead_code)] // used by later increments (census labels, theta signs)
pub fn legendre(pf: &PrimeField, a: &u64) -> i64 {
    if pf.is_zero(a) {
        return 0;
    }
    let v = pf.pow(a, (pf.p() - 1) / 2);
    if v == 1 {
        1
    } else {
        -1
    }
}

#[derive(Clone, Debug, PartialEq, Eq)]
pub struct PrimeField {
    p: u64,
    /// Barrett multiplier floor(2^64 / p), for red() (see below). p >= 2
    /// makes mu <= 2^63, so it fits a u64.
    mu: u64,
}

impl PrimeField {
    pub fn new(p: u64) -> Self {
        assert!(p >= 2 && p < 1u64 << 32, "p out of range");
        // floor(2^64 / p): p >= 2 gives mu <= 2^63 < 2^64.
        let mu = ((1u128 << 64) / p as u128) as u64;
        Self { p, mu }
    }
    pub fn p(&self) -> u64 {
        self.p
    }
    /// Reduction mod p for x < 2^64 (Barrett): with mu = floor(2^64/p),
    /// q = floor(x*mu / 2^64) is in {floor(x/p)-1, floor(x/p)} for every
    /// x < 2^64 and p < 2^32 (standard Barrett analysis), so r = x - q*p
    /// lies in [0, 2p) and one conditional subtraction finishes. Replaces
    /// the u128 % u128 software division (__umodti3, ~40-80 cycles) that
    /// ran on every add/sub/mul; the field ops of the round-2 searches
    /// (Tower::mul: 784 pf.mul + 784 pf.add per multiply) are the hot path.
    #[inline]
    fn red(&self, x: u64) -> u64 {
        let q = (((x as u128) * (self.mu as u128)) >> 64) as u64;
        let r = (x as u128) - (q as u128) * (self.p as u128);
        if r >= self.p as u128 {
            (r - self.p as u128) as u64
        } else {
            r as u64
        }
    }
}

impl Field for PrimeField {
    type El = u64;
    fn zero(&self) -> Self::El {
        0
    }
    fn one(&self) -> Self::El {
        1
    }
    fn from_u64(&self, n: u64) -> Self::El {
        n % self.p
    }
    fn add(&self, a: &Self::El, b: &Self::El) -> Self::El {
        // Coefficients are reduced (a, b < p < 2^32): s = a + b < 2^33 and
        // one conditional subtraction reduces. (The invariant "Field
        // elements are stored reduced" is maintained by every constructor
        // and operation in this crate.)
        let s = *a + *b;
        if s >= self.p {
            s - self.p
        } else {
            s
        }
    }
    fn sub(&self, a: &Self::El, b: &Self::El) -> Self::El {
        // a, b < p: s = a + p - b in (a, a + p] subset [0, 2p).
        let s = *a + self.p - *b;
        if s >= self.p {
            s - self.p
        } else {
            s
        }
    }
    fn mul(&self, a: &Self::El, b: &Self::El) -> Self::El {
        // a, b < p < 2^32: the product is < 2^64 (Barrett red applies).
        self.red(*a * *b)
    }
    fn neg(&self, a: &Self::El) -> Self::El {
        self.sub(&0, a)
    }
    fn pow(&self, a: &Self::El, mut e: u64) -> Self::El {
        let mut r = 1u64;
        let mut b = *a;
        while e > 0 {
            if e & 1 == 1 {
                r = self.mul(&r, &b);
            }
            b = self.mul(&b, &b);
            e >>= 1;
        }
        r
    }
    fn inv(&self, a: &Self::El) -> Self::El {
        assert!(!self.is_zero(a), "inverse of zero");
        self.pow(a, self.p - 2)
    }
    fn is_zero(&self, a: &Self::El) -> bool {
        *a == 0
    }
    fn order(&self) -> u64 {
        self.p
    }
    fn elements(&self) -> Vec<Self::El> {
        (0..self.p).collect()
    }
}

/// `F_{p^k}` (k <= 4): elements are [`El4`] coefficient vectors modulo the
/// stored monic irreducible polynomial (little-endian, length k+1, last 1).
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct ExtField {
    base: PrimeField,
    deg: usize,
    modulus: [u64; 5], // little-endian; modulus[deg] = 1
}

impl ExtField {
    pub fn new(base: &PrimeField, deg: usize) -> Self {
        assert!(deg >= 1 && deg <= 4, "ext degree out of range");
        let mut modulus = [0u64; 5];
        if deg >= 2 {
            // find_irreducible returns the monic polynomial little-endian
            // (length deg + 1, last entry 1). Entries past deg are unused:
            // mul_reduce reads only modulus[0..deg].
            let m = find_irreducible(base, deg);
            for (slot, c) in modulus.iter_mut().zip(m.iter()) {
                *slot = *c;
            }
        } else {
            modulus[1] = 1; // deg 1: the modulus is z itself.
        }
        Self {
            base: base.clone(),
            deg,
            modulus,
        }
    }
    pub fn base(&self) -> &PrimeField {
        &self.base
    }
    pub fn deg(&self) -> usize {
        self.deg
    }
    pub fn modulus(&self) -> &[u64; 5] {
        &self.modulus
    }

    /// Schoolbook product of two extension elements, reduced mod the modulus.
    /// x^d for d >= deg reduces via x^deg = -(mod_0 + mod_1 x + ... ), so the
    /// contribution of t[d] lands at t[i + (d - deg)].
    fn mul_reduce(&self, a: &El4, b: &El4) -> El4 {
        let mut t = [0u64; 8];
        for i in 0..self.deg {
            if a.0[i] == 0 {
                continue;
            }
            for j in 0..self.deg {
                if b.0[j] == 0 {
                    continue;
                }
                t[i + j] = self.base.add(&t[i + j], &self.base.mul(&a.0[i], &b.0[j]));
            }
        }
        for d in (self.deg..2 * self.deg).rev() {
            let c = t[d];
            if c == 0 {
                continue;
            }
            t[d] = 0;
            let off = d - self.deg;
            for i in 0..self.deg {
                let m = self.modulus[i];
                if m != 0 {
                    t[i + off] = self.base.sub(&t[i + off], &self.base.mul(&c, &m));
                }
            }
        }
        El4([t[0], t[1], t[2], t[3]])
    }
}

impl Field for ExtField {
    type El = El4;
    fn zero(&self) -> Self::El {
        El4::default()
    }
    fn one(&self) -> Self::El {
        El4([1, 0, 0, 0])
    }
    fn from_u64(&self, n: u64) -> Self::El {
        El4([n % self.base.p(), 0, 0, 0])
    }
    fn add(&self, a: &Self::El, b: &Self::El) -> Self::El {
        let mut r = *a;
        for i in 0..self.deg {
            r.0[i] = self.base.add(&a.0[i], &b.0[i]);
        }
        r
    }
    fn sub(&self, a: &Self::El, b: &Self::El) -> Self::El {
        let mut r = *a;
        for i in 0..self.deg {
            r.0[i] = self.base.sub(&a.0[i], &b.0[i]);
        }
        r
    }
    fn mul(&self, a: &Self::El, b: &Self::El) -> Self::El {
        self.mul_reduce(a, b)
    }
    fn neg(&self, a: &Self::El) -> Self::El {
        let mut r = *a;
        for i in 0..self.deg {
            r.0[i] = self.base.neg(&a.0[i]);
        }
        r
    }
    fn pow(&self, a: &Self::El, mut e: u64) -> Self::El {
        let mut r = self.one();
        let mut b = *a;
        while e > 0 {
            if e & 1 == 1 {
                r = self.mul(&r, &b);
            }
            b = self.mul(&b, &b);
            e >>= 1;
        }
        r
    }
    fn inv(&self, a: &Self::El) -> Self::El {
        assert!(!self.is_zero(a), "inverse of zero");
        // a^(q-2), q = p^deg (Fermat).
        self.pow(a, self.base.p().pow(self.deg as u32) - 2)
    }
    fn is_zero(&self, a: &Self::El) -> bool {
        (0..self.deg).all(|i| a.0[i] == 0)
    }
    fn order(&self) -> u64 {
        self.base.p().pow(self.deg as u32)
    }
    fn elements(&self) -> Vec<Self::El> {
        // Mixed-radix enumeration: idx[0] is the least significant digit and
        // carries propagate upward.
        let mut out = Vec::with_capacity(self.order() as usize);
        let mut idx = [0u64; 4];
        loop {
            out.push(El4(idx));
            let mut i = 0;
            loop {
                if i == self.deg {
                    return out;
                }
                idx[i] += 1;
                if idx[i] < self.base.p() {
                    break;
                }
                idx[i] = 0;
                i += 1;
            }
        }
    }
}

/// Uniform handle over `F_p`, `F_{p^2}`, `F_{p^3}` with one element
/// representation ([`El4`]), for the counting chain that must run generically
/// over k = 1..3. (k = 4 — the T4 Weil-pairing target — goes through
/// `ExtField` directly; the counting chain never needs it.)
#[derive(Clone, PartialEq, Debug)]
pub enum SmallExt {
    K1(PrimeField),
    K2(ExtField),
    K3(ExtField),
}

impl SmallExt {
    pub fn new(base: &PrimeField, k: usize) -> Self {
        match k {
            1 => SmallExt::K1(base.clone()),
            2 => SmallExt::K2(ExtField::new(base, 2)),
            3 => SmallExt::K3(ExtField::new(base, 3)),
            _ => panic!("k out of range 1..=3"),
        }
    }
    fn ext(&self) -> &ExtField {
        match self {
            SmallExt::K2(f) | SmallExt::K3(f) => f,
            _ => unreachable!(),
        }
    }
}

impl Field for SmallExt {
    type El = El4;
    fn zero(&self) -> Self::El {
        match self {
            SmallExt::K1(_) => El4::default(),
            SmallExt::K2(_) | SmallExt::K3(_) => self.ext().zero(),
        }
    }
    fn one(&self) -> Self::El {
        match self {
            SmallExt::K1(_) => El4([1, 0, 0, 0]),
            SmallExt::K2(_) | SmallExt::K3(_) => self.ext().one(),
        }
    }
    fn from_u64(&self, n: u64) -> Self::El {
        El4([
            n % match self {
                SmallExt::K1(f) => f.p(),
                _ => self.ext().base().p(),
            },
            0,
            0,
            0,
        ])
    }
    fn add(&self, a: &Self::El, b: &Self::El) -> Self::El {
        match self {
            SmallExt::K1(f) => El4([f.add(&a.0[0], &b.0[0]), 0, 0, 0]),
            _ => self.ext().add(a, b),
        }
    }
    fn sub(&self, a: &Self::El, b: &Self::El) -> Self::El {
        match self {
            SmallExt::K1(f) => El4([f.sub(&a.0[0], &b.0[0]), 0, 0, 0]),
            _ => self.ext().sub(a, b),
        }
    }
    fn mul(&self, a: &Self::El, b: &Self::El) -> Self::El {
        match self {
            SmallExt::K1(f) => El4([f.mul(&a.0[0], &b.0[0]), 0, 0, 0]),
            _ => self.ext().mul(a, b),
        }
    }
    fn neg(&self, a: &Self::El) -> Self::El {
        match self {
            SmallExt::K1(f) => El4([f.neg(&a.0[0]), 0, 0, 0]),
            _ => self.ext().neg(a),
        }
    }
    fn pow(&self, a: &Self::El, e: u64) -> Self::El {
        match self {
            SmallExt::K1(f) => El4([f.pow(&a.0[0], e), 0, 0, 0]),
            _ => self.ext().pow(a, e),
        }
    }
    fn inv(&self, a: &Self::El) -> Self::El {
        match self {
            SmallExt::K1(f) => El4([f.inv(&a.0[0]), 0, 0, 0]),
            _ => self.ext().inv(a),
        }
    }
    fn is_zero(&self, a: &Self::El) -> bool {
        match self {
            SmallExt::K1(f) => f.is_zero(&a.0[0]),
            _ => self.ext().is_zero(a),
        }
    }
    fn order(&self) -> u64 {
        match self {
            SmallExt::K1(f) => f.order(),
            _ => self.ext().order(),
        }
    }
    fn elements(&self) -> Vec<Self::El> {
        match self {
            SmallExt::K1(f) => f.elements().into_iter().map(|x| El4([x, 0, 0, 0])).collect(),
            _ => self.ext().elements(),
        }
    }
}

/// First monic degree-`deg` polynomial over `F_p` that is irreducible.
/// Deterministic search order: constant coefficient 0, 1, 2, ... lexicographic.
/// Returns little-endian coefficients `[c_0, ..., c_{deg-1}, 1]`. For deg 2, 3
/// "no root in F_p" is exactly irreducibility; for deg 4 a nontrivial
/// factorization always contains a factor of degree <= 2, so the certificate
/// is: no F_p root AND no monic quadratic z^2 + b z + c divides the candidate
/// (reduce mod each of the p^2 monic quadratics via z^2 = -(b z + c); zero
/// remainder => factor).
fn find_irreducible(base: &PrimeField, deg: usize) -> Vec<u64> {
    assert!(deg == 2 || deg == 3 || deg == 4);
    let p = base.p();
    let total = p.pow((deg - 1) as u32);
    for n in 0..total {
        // Decode n into low coefficients (little-endian base p).
        let mut coeffs = vec![0u64; deg];
        let mut m = n;
        for c in coeffs.iter_mut() {
            *c = m % p;
            m /= p;
        }
        coeffs.push(1); // monic
        let has_root = base.elements().iter().any(|x| {
            let mut acc = 0u64;
            for &c in coeffs.iter().rev() {
                acc = base.add(&base.mul(&acc, x), &c);
            }
            base.is_zero(&acc)
        });
        if has_root {
            continue;
        }
        if deg == 4 {
            let has_quad_factor = (0..p).any(|c| {
                (0..p).any(|b| {
                    // Reduce the candidate mod q = z^2 + b z + c: z^k =
                    // -(b z^{k-1} + c z^{k-2}) for k >= 2, processed from the
                    // monic z^4 term down so the substitutions cascade.
                    let mut acc = [
                        coeffs[0], coeffs[1], coeffs[2], coeffs[3], coeffs[4],
                    ];
                    for k in (2..=4usize).rev() {
                        let a = acc[k];
                        if a == 0 {
                            continue;
                        }
                        acc[k - 1] = base.sub(&acc[k - 1], &base.mul(&b, &a));
                        acc[k - 2] = base.sub(&acc[k - 2], &base.mul(&c, &a));
                    }
                    // q divides the candidate iff the remainder is zero.
                    base.is_zero(&acc[0]) && base.is_zero(&acc[1])
                })
            });
            if has_quad_factor {
                continue;
            }
        }
        return coeffs;
    }
    unreachable!("irreducible polynomial of degree {deg} not found")
}

#[cfg(test)]
mod tests {
    use super::*;

    /// Frozen modulus coefficients for the degree-4 extension of F_47 used by
    /// the T4 Weil-pairing gate: the first monic quartic in lex order that is
    /// root-free and has no monic quadratic factor, z^4 + z + 5 (certified by
    /// `find_irreducible4_certified`, 2026-12-17).
    const FROZEN_IRRED4_C0: u64 = 5;
    const FROZEN_IRRED4_C1: u64 = 1;
    const FROZEN_IRRED4_C2: u64 = 0;
    const FROZEN_IRRED4_C3: u64 = 0;

    #[test]
    fn prime_field_axioms_p47() {
        let f = PrimeField::new(47);
        let els = f.elements();
        assert_eq!(els.len(), 47);
        for &a in &els {
            assert!(f.is_zero(&f.add(&a, &f.neg(&a))));
            assert_eq!(f.add(&a, &f.zero()), a);
            assert_eq!(f.mul(&a, &f.one()), a);
        }
        // Every nonzero element has an inverse and p-1-th power 1.
        for &a in &els {
            if f.is_zero(&a) {
                continue;
            }
            assert_eq!(f.mul(&a, &f.inv(&a)), 1);
            assert_eq!(f.pow(&a, 46), 1);
        }
    }

    #[test]
    fn ext_field_axioms_p47_k2_k3() {
        let pf = PrimeField::new(47);
        for deg in [2usize, 3usize] {
            let f = ExtField::new(&pf, deg);
            assert_eq!(f.order(), 47u64.pow(deg as u32));
            let els = f.elements();
            assert_eq!(els.len(), f.order() as usize);
            // Spot-check axioms on a sample (full sweep too slow for k=3).
            let step = if deg == 2 { 1 } else { 997 };
            for (i, a) in els.iter().enumerate().step_by(step) {
                assert!(f.is_zero(&f.sub(a, a)));
                assert_eq!(f.mul(a, &f.one()), *a);
                if !f.is_zero(a) {
                    assert_eq!(f.mul(a, &f.inv(a)), f.one(), "deg {deg}, i {i}");
                    assert_eq!(f.pow(a, f.order() - 1), f.one());
                }
                if i % 7 == 0 {
                    let b = els[(i * 13 + 5) % els.len()];
                    assert_eq!(f.mul(a, &b), f.mul(&b, a));
                }
            }
        }
    }

    #[test]
    fn ext_mul_is_reducible_consistent() {
        // z^3 (z the class of the variable) must equal the modulus's low
        // coefficients: z^deg = -(mod_0 + mod_1 z + ...) with the monic
        // convention z^deg = mod_low (sign folded into `sub`).
        let pf = PrimeField::new(47);
        let f = ExtField::new(&pf, 3);
        let mut z = El4::default();
        z.0[1] = 1;
        let mut z2 = f.mul(&z, &z);
        let z3 = f.mul(&z2, &z);
        // z^3 = modulus low part by definition of the quotient.
        let m = f.modulus();
        let expect = El4([m[0], m[1], m[2], 0]);
        // The convention: x^deg - modulus = 0 in the quotient, i.e.
        // z^3 = m[0] + m[1] z + m[2] z^2 ... but z^2 itself is the basis;
        // the modulus is z^3 - (m0 + m1 z + m2 z^2)? No: modulus is stored
        // little-endian as z^3 + m2 z^2 + m1 z + m0 (monic), so z^3 =
        // -(m0 + m1 z + m2 z^2).
        let neg_m = El4([pf.neg(&m[0]), pf.neg(&m[1]), pf.neg(&m[2]), 0]);
        assert_eq!(z3, neg_m, "z^3 = {z3:?}, expected {neg_m:?}");
        let _ = z2;
    }

    #[test]
    fn ext_field_frobenius_fixed_points() {
        // In F_{p^k}, a in F_p iff a^p = a. Check the embedding: constants
        // are fixed by x -> x^p, and the modulus root is not.
        let pf = PrimeField::new(47);
        let f = ExtField::new(&pf, 2);
        for &a in &[0u64, 1, 5, 46] {
            let e = f.from_u64(a);
            assert_eq!(f.pow(&e, 47), e, "constant {a}");
        }
        // z^47 != z for the generator (z is not in F_47 since the modulus is
        // irreducible): find any non-constant element and check.
        let mut z = El4::default();
        z.0[1] = 1;
        assert_ne!(f.pow(&z, 47), z);
    }

    #[test]
    fn legendre_p47() {
        let f = PrimeField::new(47);
        assert_eq!(legendre(&f, &0), 0);
        // Squares exactly: b^2 for b = 1..23.
        let mut squares = std::collections::BTreeSet::new();
        for b in 1..47u64 {
            squares.insert(f.mul(&b, &b));
        }
        assert_eq!(squares.len(), 23);
        for a in 1..47u64 {
            let expect = if squares.contains(&a) { 1 } else { -1 };
            assert_eq!(legendre(&f, &a), expect, "a = {a}");
        }
    }

    /// Barrett/conditional-subtraction arithmetic must equal full mod on the
    /// whole input domain (adopted 2026-12-10 with the red() replacement of
    /// u128 % u128). Deterministic LCG streams; p = 2 (boundary), 47 (the
    /// instance prime), 65537 (Fermat), 2^32 - 1 (max p < 2^32).
    #[test]
    fn prime_field_barrett_matches_mod() {
        for &p in &[2u64, 3, 47, 65537, (1u64 << 32) - 1] {
            let f = PrimeField::new(p);
            let mut x = 0x12345678u64;
            for i in 0..4096u64 {
                x = x
                    .wrapping_mul(6364136223846793005)
                    .wrapping_add(1442695040888963407);
                let a = (x >> 33) % p;
                x = x
                    .wrapping_mul(6364136223846793005)
                    .wrapping_add(1442695040888963407);
                let b = (x >> 33) % p;
                assert_eq!(f.add(&a, &b), (a + b) % p, "add p={p} i={i}");
                assert_eq!(f.sub(&a, &b), (p + a - b) % p, "sub p={p} i={i}");
                assert_eq!(
                    f.mul(&a, &b),
                    ((a as u128 * b as u128) % p as u128) as u64,
                    "mul p={p} i={i}"
                );
                assert_eq!(f.neg(&a), (p - a) % p, "neg p={p} i={i}");
            }
            // boundary values: 0, 1, p-1 and their pairwise products
            for &a in &[0u64, 1, p - 1] {
                for &b in &[0u64, 1, p - 1] {
                    assert_eq!(f.mul(&a, &b), ((a as u128 * b as u128) % p as u128) as u64);
                    assert_eq!(f.add(&a, &b), (a + b) % p);
                    assert_eq!(f.sub(&a, &b), (p + a - b) % p);
                }
            }
        }
    }

    #[test]
    fn ext_field4_axioms_p47() {
        let pf = PrimeField::new(47);
        let f = ExtField::new(&pf, 4);
        // Sample elements from mixed coefficient patterns (deterministic).
        let mut xs: Vec<El4> = Vec::new();
        for i in 0..9u64 {
            let a = (17 * i + 3) % 47;
            let b = (29 * i + 11) % 47;
            let c = (31 * i + 7) % 47;
            let d = (41 * i + 5) % 47;
            xs.push(El4([a, b, c, d]));
        }
        for &a in &xs {
            for &b in &xs {
                assert_eq!(f.mul(&a, &b), f.mul(&b, &a), "comm");
                assert_eq!(f.add(&a, &b), f.add(&b, &a), "add comm");
                for &c in &xs {
                    assert_eq!(
                        f.mul(&f.mul(&a, &b), &c),
                        f.mul(&a, &f.mul(&b, &c)),
                        "assoc"
                    );
                    assert_eq!(
                        f.mul(&a, &f.add(&b, &c)),
                        f.add(&f.mul(&a, &b), &f.mul(&a, &c)),
                        "dist"
                    );
                }
            }
        }
        for &a in &xs {
            if !f.is_zero(&a) {
                assert_eq!(f.mul(&a, &f.inv(&a)), f.one(), "inverse");
            }
        }
        // Frobenius: a^(p^4) = a.
        for &a in &xs {
            assert_eq!(f.pow(&a, 47u64.pow(4)), a, "frobenius fixed");
        }
    }

    #[test]
    fn ext4_mul_is_reducible_consistent() {
        let pf = PrimeField::new(47);
        let f = ExtField::new(&pf, 4);
        let mut z = El4::default();
        z.0[1] = 1;
        let z4 = f.mul(&f.mul(&f.mul(&z, &z), &z), &z);
        // z^4 = -(m0 + m1 z + m2 z^2 + m3 z^3) in the quotient.
        let m = f.modulus();
        let expect = El4([
            pf.neg(&m[0]),
            pf.neg(&m[1]),
            pf.neg(&m[2]),
            pf.neg(&m[3]),
        ]);
        assert_eq!(z4, expect);
    }

    #[test]
    fn find_irreducible4_certified() {
        let pf = PrimeField::new(47);
        let poly = find_irreducible(&pf, 4);
        assert_eq!(poly.len(), 5);
        assert_eq!(poly[4], 1, "monic");
        // Determinism: same answer on a second run.
        assert_eq!(poly, find_irreducible(&pf, 4));
        // Certificate 1: no root in F_47 (direct Horner).
        for x in pf.elements() {
            let mut acc = 0u64;
            for &c in poly.iter().rev() {
                acc = pf.add(&pf.mul(&acc, &x), &c);
            }
            assert!(!pf.is_zero(&acc), "root at {x}");
        }
        // Certificate 2: no monic quadratic factor. Independent check via
        // the ring R = F_47[z]/(z^2 + b z + c) represented as pairs (r0, r1)
        // (r0 + r1 z), with z^2 = -(b z + c): Horner-evaluate the candidate
        // in R; q | candidate iff the evaluation is zero.
        for b in 0..47u64 {
            for c in 0..47u64 {
                // acc = 0 in R; iterate coefficients high-to-low.
                let mut acc = (0u64, 0u64);
                for &coef in poly.iter().rev() {
                    // acc = acc * (0, 1) + (coef, 0)
                    let (r0, r1) = acc;
                    // (r0 + r1 z) * z = r0 z + r1 z^2 = r0 z - r1 (b z + c)
                    //                 = -c r1 + (r0 - b r1) z
                    let nr0 = pf.neg(&pf.mul(&c, &r1));
                    let nr1 = pf.sub(&r0, &pf.mul(&b, &r1));
                    acc = (
                        pf.add(&nr0, &coef),
                        nr1,
                    );
                }
                assert!(
                    !(pf.is_zero(&acc.0) && pf.is_zero(&acc.1)),
                    "quadratic factor z^2 + {b} z + {c}"
                );
            }
        }
        // Freeze the modulus for replay stability (FROZEN 2026-12-17:
        // first monic quartic in lex order, root-free and quadratic-free).
        eprintln!("FROZEN4 {:?}", &poly[..4]);
        assert_eq!(
            poly,
            vec![FROZEN_IRRED4_C0, FROZEN_IRRED4_C1, FROZEN_IRRED4_C2, FROZEN_IRRED4_C3, 1]
        );
    }
}
