use std::collections::HashSet;
use std::env;
use std::fs;
use std::path::Path;
use std::process;

// ============================================================================
// Constants matching SEEDS.json (isogeny-labs/experiment-seeds/v1)
// ============================================================================

const ROOT_PREIMAGE: &str = "isogeny-labs/crypto/prime-field-l5-box-transport/2026-12-17/v1";
const STREAM_TRANSLATIONS: &str = "translations_S";
const STREAM_CONTROL_POINTS: &str = "control_random_points";
const N_TRIALS_DEFAULT: usize = 200;

const PRIMARY_PRIMES: [u64; 3] = [100_003, 131_071, 199_999];
const PRIMARY_REPS: [u64; 3] = [0, 1, 2];
const TOY_PRIMES: [u64; 7] = [1_279, 2_017, 3_329, 8_191, 12_289, 65_537, 262_147];

// ============================================================================
// Minimal FIPS 180-4 SHA-256 (zero external crates)
// ============================================================================

const SHA256_K: [u32; 64] = [
    0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1, 0x923f82a4, 0xab1c5ed5,
    0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3, 0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174,
    0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
    0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147, 0x06ca6351, 0x14292967,
    0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13, 0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85,
    0xa2bfe8a1, 0xa81a664b, 0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
    0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f, 0x682e6ff3,
    0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208, 0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2,
];

fn sha256(data: &[u8]) -> [u8; 32] {
    let mut h: [u32; 8] = [
        0x6a09e667, 0xbb67ae85, 0x3c6ef372, 0xa54ff53a, 0x510e527f, 0x9b05688c, 0x1f83d9ab,
        0x5be0cd19,
    ];
    let bit_len = (data.len() as u64) * 8;
    let mut padded = Vec::with_capacity((data.len() + 9).div_ceil(64) * 64);
    padded.extend_from_slice(data);
    padded.push(0x80);
    while padded.len() % 64 != 56 {
        padded.push(0);
    }
    padded.extend_from_slice(&bit_len.to_be_bytes());

    for chunk in padded.as_chunks::<64>().0 {
        let mut w = [0u32; 64];
        for i in 0..16 {
            w[i] = u32::from_be_bytes([
                chunk[4 * i],
                chunk[4 * i + 1],
                chunk[4 * i + 2],
                chunk[4 * i + 3],
            ]);
        }
        for i in 16..64 {
            let s0 = w[i - 15].rotate_right(7) ^ w[i - 15].rotate_right(18) ^ (w[i - 15] >> 3);
            let s1 = w[i - 2].rotate_right(17) ^ w[i - 2].rotate_right(19) ^ (w[i - 2] >> 10);
            w[i] = w[i - 16]
                .wrapping_add(s0)
                .wrapping_add(w[i - 7])
                .wrapping_add(s1);
        }
        let [mut a, mut b, mut c, mut d, mut e, mut f, mut g, mut hh] = h;
        for i in 0..64 {
            let s1 = e.rotate_right(6) ^ e.rotate_right(11) ^ e.rotate_right(25);
            let ch = (e & f) ^ ((!e) & g);
            let temp1 = hh
                .wrapping_add(s1)
                .wrapping_add(ch)
                .wrapping_add(SHA256_K[i])
                .wrapping_add(w[i]);
            let s0 = a.rotate_right(2) ^ a.rotate_right(13) ^ a.rotate_right(22);
            let maj = (a & b) ^ (a & c) ^ (b & c);
            let temp2 = s0.wrapping_add(maj);

            hh = g;
            g = f;
            f = e;
            e = d.wrapping_add(temp1);
            d = c;
            c = b;
            b = a;
            a = temp1.wrapping_add(temp2);
        }
        h[0] = h[0].wrapping_add(a);
        h[1] = h[1].wrapping_add(b);
        h[2] = h[2].wrapping_add(c);
        h[3] = h[3].wrapping_add(d);
        h[4] = h[4].wrapping_add(e);
        h[5] = h[5].wrapping_add(f);
        h[6] = h[6].wrapping_add(g);
        h[7] = h[7].wrapping_add(hh);
    }

    let mut out = [0u8; 32];
    for i in 0..8 {
        out[4 * i..4 * i + 4].copy_from_slice(&h[i].to_be_bytes());
    }
    out
}

fn hex_lower(bytes: &[u8]) -> String {
    const HEX: &[u8; 16] = b"0123456789abcdef";
    let mut s = String::with_capacity(bytes.len() * 2);
    for &b in bytes {
        s.push(HEX[(b >> 4) as usize] as char);
        s.push(HEX[(b & 0xf) as usize] as char);
    }
    s
}

// ============================================================================
// SplitMix64 matching SEEDS.json
// ============================================================================

#[derive(Clone, Debug)]
struct SplitMix64 {
    state: u64,
}

impl SplitMix64 {
    fn from_stream(stream_name: &str, p: u64, rep: u64) -> (Self, u64) {
        let root_hex = hex_lower(&sha256(ROOT_PREIMAGE.as_bytes()));
        let mut msg = Vec::with_capacity(stream_name.len() + root_hex.len());
        msg.extend_from_slice(stream_name.as_bytes());
        msg.extend_from_slice(root_hex.as_bytes());
        let key = sha256(&msg);
        let base = u64::from_be_bytes([
            key[0], key[1], key[2], key[3], key[4], key[5], key[6], key[7],
        ]);
        let init = base
            ^ p.wrapping_mul(0x9E37_79B9_7F4A_7C15)
            ^ rep.wrapping_mul(0xD1B5_4A32_D192_ED03);
        (Self { state: init }, init)
    }

    fn next_u64(&mut self) -> u64 {
        self.state = self.state.wrapping_add(0x9E37_79B9_7F4A_7C15);
        let mut z = self.state;
        z = (z ^ (z >> 30)).wrapping_mul(0xBF58_476D_1CE4_E5B9);
        z = (z ^ (z >> 27)).wrapping_mul(0x94D0_49BB_1331_11EB);
        z ^ (z >> 31)
    }

    /// Rejection-free unbiased draw in [1, n - 1]
    fn sample_nonzero_scalar(&mut self, n: u64) -> u64 {
        let range = n - 1;
        let limit = u64::MAX - (u64::MAX % range);
        loop {
            let v = self.next_u64();
            if v < limit {
                return (v % range) + 1;
            }
        }
    }
}

// ============================================================================
// Exact Field & Elliptic Curve Arithmetic with Operation Counters
// ============================================================================

#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
struct EcOps {
    group_adds: u64,
    group_doubles: u64,
    field_muls: u64,
    field_sqrs: u64,
    field_invs: u64,
}

impl EcOps {
    fn group_ops(&self) -> u64 {
        self.group_adds + self.group_doubles
    }

    #[inline]
    fn fmul(&mut self, a: u64, b: u64, p: u64) -> u64 {
        self.field_muls += 1;
        ((a as u128 * b as u128) % (p as u128)) as u64
    }

    #[inline]
    fn fsqr(&mut self, a: u64, p: u64) -> u64 {
        self.field_sqrs += 1;
        ((a as u128 * a as u128) % (p as u128)) as u64
    }

    #[inline]
    fn finv(&mut self, a: u64, p: u64) -> u64 {
        self.field_invs += 1;
        mod_inv(a, p)
    }
}

#[inline]
fn mod_add(a: u64, b: u64, p: u64) -> u64 {
    let s = a as u128 + b as u128;
    if s >= p as u128 {
        (s - p as u128) as u64
    } else {
        s as u64
    }
}

#[inline]
fn mod_sub(a: u64, b: u64, p: u64) -> u64 {
    if a >= b {
        a - b
    } else {
        p - (b - a)
    }
}

#[inline]
fn mod_mul_raw(a: u64, b: u64, p: u64) -> u64 {
    ((a as u128 * b as u128) % (p as u128)) as u64
}

fn mod_pow_raw(mut base: u64, mut exp: u64, p: u64) -> u64 {
    let mut res = 1u64;
    base %= p;
    while exp > 0 {
        if exp & 1 == 1 {
            res = mod_mul_raw(res, base, p);
        }
        base = mod_mul_raw(base, base, p);
        exp >>= 1;
    }
    res
}

fn mod_inv(a: u64, p: u64) -> u64 {
    assert!(a != 0 && a < p, "mod_inv called with invalid input {a} mod {p}");
    let (mut t, mut new_t): (i128, i128) = (0, 1);
    let (mut r, mut new_r): (i128, i128) = (p as i128, a as i128);
    while new_r != 0 {
        let q = r / new_r;
        let tmp_t = t - q * new_t;
        t = new_t;
        new_t = tmp_t;
        let tmp_r = r - q * new_r;
        r = new_r;
        new_r = tmp_r;
    }
    assert_eq!(r, 1, "not invertible");
    if t < 0 {
        t += p as i128;
    }
    t as u64
}

fn legendre_symbol(a: u64, p: u64) -> i64 {
    let a = a % p;
    if a == 0 {
        return 0;
    }
    let e = mod_pow_raw(a, (p - 1) / 2, p);
    if e == 1 {
        1
    } else {
        -1
    }
}

fn sqrt_mod(a: u64, p: u64) -> Option<u64> {
    let a = a % p;
    if a == 0 {
        return Some(0);
    }
    if legendre_symbol(a, p) != 1 {
        return None;
    }
    if p % 4 == 3 {
        let y = mod_pow_raw(a, (p + 1) / 4, p);
        return Some(y.min(p - y));
    }
    // Tonelli-Shanks
    let mut q = p - 1;
    let mut s = 0u32;
    while q.is_multiple_of(2) {
        q /= 2;
        s += 1;
    }
    let mut z = 2u64;
    while legendre_symbol(z, p) != -1 {
        z += 1;
    }
    let mut m = s;
    let mut c = mod_pow_raw(z, q, p);
    let mut t = mod_pow_raw(a, q, p);
    let mut r = mod_pow_raw(a, q.div_ceil(2), p);
    while t != 1 {
        let mut tt = t;
        let mut i = 0u32;
        while tt != 1 {
            tt = mod_mul_raw(tt, tt, p);
            i += 1;
        }
        let b = mod_pow_raw(c, 1u64 << (m - i - 1), p);
        m = i;
        c = mod_mul_raw(b, b, p);
        t = mod_mul_raw(t, c, p);
        r = mod_mul_raw(r, b, p);
    }
    debug_assert_eq!(mod_mul_raw(r, r, p), a);
    Some(r.min(p - r))
}

fn is_prime_u64(n: u64) -> bool {
    if n < 2 {
        return false;
    }
    for &small in &[2u64, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37] {
        if n == small {
            return true;
        }
        if n.is_multiple_of(small) {
            return false;
        }
    }
    let mut d = n - 1;
    let mut s = 0u32;
    while d.is_multiple_of(2) {
        d /= 2;
        s += 1;
    }
    for &a in &[2u64, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37] {
        let mut x = mod_pow_raw(a % n, d, n);
        if x == 1 || x == n - 1 {
            continue;
        }
        let mut composite = true;
        for _ in 1..s {
            x = mod_mul_raw(x, x, n);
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

#[derive(Clone, Copy, Debug, PartialEq, Eq, Hash)]
enum Point {
    Inf,
    Affine(u64, u64),
}

#[derive(Clone, Debug)]
struct Curve {
    p: u64,
    a: u64,
    b: u64,
    order: u64,
    j_inv: u64,
    generator: Point,
}

impl Curve {
    fn is_on_curve(&self, pt: Point) -> bool {
        match pt {
            Point::Inf => true,
            Point::Affine(x, y) => {
                let lhs = mod_mul_raw(y, y, self.p);
                let x2 = mod_mul_raw(x, x, self.p);
                let x3 = mod_mul_raw(x2, x, self.p);
                let ax = mod_mul_raw(self.a, x, self.p);
                let rhs = mod_add(mod_add(x3, ax, self.p), self.b, self.p);
                lhs == rhs
            }
        }
    }

    fn add(&self, p1: Point, p2: Point, ops: &mut EcOps) -> Point {
        match (p1, p2) {
            (Point::Inf, q) => q,
            (q, Point::Inf) => q,
            (Point::Affine(x1, y1), Point::Affine(x2, y2)) => {
                if x1 == x2 {
                    if mod_add(y1, y2, self.p) == 0 {
                        return Point::Inf;
                    }
                    // Doubling
                    ops.group_doubles += 1;
                    let x1_sq = ops.fsqr(x1, self.p);
                    let num = mod_add(
                        mod_add(mod_add(x1_sq, x1_sq, self.p), x1_sq, self.p),
                        self.a,
                        self.p,
                    );
                    let den = mod_add(y1, y1, self.p);
                    let inv_den = ops.finv(den, self.p);
                    let lam = ops.fmul(num, inv_den, self.p);
                    let lam2 = ops.fsqr(lam, self.p);
                    let x3 = mod_sub(mod_sub(lam2, x1, self.p), x2, self.p);
                    let dx = mod_sub(x1, x3, self.p);
                    let y3 = mod_sub(ops.fmul(lam, dx, self.p), y1, self.p);
                    Point::Affine(x3, y3)
                } else {
                    // General chord addition
                    ops.group_adds += 1;
                    let num = mod_sub(y2, y1, self.p);
                    let den = mod_sub(x2, x1, self.p);
                    let inv_den = ops.finv(den, self.p);
                    let lam = ops.fmul(num, inv_den, self.p);
                    let lam2 = ops.fsqr(lam, self.p);
                    let x3 = mod_sub(mod_sub(lam2, x1, self.p), x2, self.p);
                    let dx = mod_sub(x1, x3, self.p);
                    let y3 = mod_sub(ops.fmul(lam, dx, self.p), y1, self.p);
                    Point::Affine(x3, y3)
                }
            }
        }
    }

    fn scalar_mul(&self, mut k: u64, mut base: Point, ops: &mut EcOps) -> Point {
        let mut acc = Point::Inf;
        while k > 0 {
            if k & 1 == 1 {
                acc = self.add(acc, base, ops);
            }
            k >>= 1;
            if k > 0 {
                base = self.add(base, base, ops);
            }
        }
        acc
    }
}

/// Deterministic curve discovery per PROTOCOL.md:
/// y^2 = x^3 + 3x + b over F_p, smallest b >= 1, non-singular, j != 0, 1728,
/// n = #E(F_p) prime, n != p (non-anomalous), n != p + 1 (ordinary).
fn find_protocol_curve(p: u64) -> Curve {
    assert!(p > 3 && is_prime_u64(p), "p must be prime > 3");
    let a = 3u64;
    let four_a3 = (4 * a * a * a) % p; // 108 mod p

    for b in 1..p {
        let b2 = mod_mul_raw(b, b, p);
        let disc_core = mod_add(four_a3, mod_mul_raw(27 % p, b2, p), p);
        if disc_core == 0 {
            continue;
        }
        let j_inv = mod_mul_raw(
            mod_mul_raw(1728 % p, four_a3, p),
            mod_inv(disc_core, p),
            p,
        );
        if j_inv == 0 || j_inv == (1728 % p) {
            continue;
        }
        // Exact point count: #E(F_p) = 1 + sum_{x=0}^{p-1} (1 + (x^3 + 3x + b | p))
        let mut count: i64 = 1 + (p as i64);
        for x in 0..p {
            let x2 = mod_mul_raw(x, x, p);
            let x3 = mod_mul_raw(x2, x, p);
            let ax = mod_mul_raw(a, x, p);
            let rhs = mod_add(mod_add(x3, ax, p), b, p);
            count += legendre_symbol(rhs, p);
        }
        let order = count as u64;
        if order == p || order == p + 1 || !is_prime_u64(order) {
            continue;
        }
        // Deterministic generator: smallest x >= 0 with nonzero QR rhs, y = min(sqrt, p - sqrt)
        let mut gen = Point::Inf;
        for x in 0..p {
            let x2 = mod_mul_raw(x, x, p);
            let x3 = mod_mul_raw(x2, x, p);
            let ax = mod_mul_raw(a, x, p);
            let rhs = mod_add(mod_add(x3, ax, p), b, p);
            if rhs != 0 {
                if let Some(y) = sqrt_mod(rhs, p) {
                    gen = Point::Affine(x, y);
                    break;
                }
            }
        }
        let curve = Curve {
            p,
            a,
            b,
            order,
            j_inv,
            generator: gen,
        };
        let mut check_ops = EcOps::default();
        assert!(curve.is_on_curve(gen));
        assert_eq!(
            curve.scalar_mul(order, gen, &mut check_ops),
            Point::Inf,
            "order verification failed for p={p}, b={b}, n={order}"
        );
        return curve;
    }
    panic!("no protocol curve found for p={p}");
}

// ============================================================================
// Small-x Box V and Exact Greedy Interval Cover
// ============================================================================

/// Smallest integer X such that X^3 >= p. Then {0, ..., X-1} = { x >= 0 : x < p^{1/3} }.
fn ceil_cbrt(p: u64) -> u64 {
    let mut x = (p as f64).cbrt().floor() as u64;
    while (x as u128) * (x as u128) * (x as u128) < (p as u128) {
        x += 1;
    }
    while x > 0 && ((x - 1) as u128) * ((x - 1) as u128) * ((x - 1) as u128) >= (p as u128) {
        x -= 1;
    }
    x
}

fn isqrt(p: u64) -> u64 {
    let mut x = (p as f64).sqrt().floor() as u64;
    while (x as u128 + 1) * (x as u128 + 1) <= p as u128 {
        x += 1;
    }
    while (x as u128) * (x as u128) > p as u128 {
        x -= 1;
    }
    x
}

fn build_small_x_box(curve: &Curve) -> (u64, Vec<Point>) {
    let x_bound = ceil_cbrt(curve.p);
    let mut v = Vec::new();
    for x in 0..x_bound {
        let x2 = mod_mul_raw(x, x, curve.p);
        let x3 = mod_mul_raw(x2, x, curve.p);
        let ax = mod_mul_raw(curve.a, x, curve.p);
        let rhs = mod_add(mod_add(x3, ax, curve.p), curve.b, curve.p);
        if rhs == 0 {
            v.push(Point::Affine(x, 0));
        } else if let Some(y) = sqrt_mod(rhs, curve.p) {
            v.push(Point::Affine(x, y));
            v.push(Point::Affine(x, curve.p - y));
        }
    }
    (x_bound, v)
}

/// Exact minimum number of linear intervals [a, a + width - 1] covering sorted distinct `xs`.
fn cover_linear(xs: &[u64], width: u64) -> usize {
    if xs.is_empty() {
        return 0;
    }
    assert!(width >= 1);
    let mut count = 0usize;
    let mut i = 0usize;
    let m = xs.len();
    while i < m {
        count += 1;
        let start = xs[i];
        let end_excl = start.saturating_add(width);
        i += 1;
        while i < m && xs[i] < end_excl {
            i += 1;
        }
    }
    count
}

/// Exact minimum number of cyclic F_p-intervals [a, a + width - 1] mod p covering sorted distinct `xs`.
/// Trying every x in `xs` as the left endpoint of the first interval and running greedy clockwise
/// is provably optimal in O(|xs|^2).
fn cover_cyclic(xs: &[u64], p: u64, width: u64) -> usize {
    let m = xs.len();
    if m == 0 {
        return 0;
    }
    assert!(width >= 1);
    if width >= p {
        return 1;
    }
    let mut best = m;
    for start_idx in 0..m {
        let mut count = 0usize;
        let mut covered = 0usize;
        let mut cur = start_idx;
        while covered < m {
            count += 1;
            if count >= best {
                break;
            }
            let anchor = xs[cur];
            covered += 1;
            cur = (cur + 1) % m;
            while covered < m {
                let dist = if xs[cur] >= anchor {
                    xs[cur] - anchor
                } else {
                    p - anchor + xs[cur]
                };
                if dist < width {
                    covered += 1;
                    cur = (cur + 1) % m;
                } else {
                    break;
                }
            }
        }
        if count < best {
            best = count;
        }
    }
    best
}

fn sorted_unique_x(points: &[Point]) -> Vec<u64> {
    let mut xs: Vec<u64> = points
        .iter()
        .filter_map(|pt| match *pt {
            Point::Inf => None,
            Point::Affine(x, _) => Some(x),
        })
        .collect();
    xs.sort_unstable();
    xs.dedup();
    xs
}

// ============================================================================
// Summary Statistics & Cell Execution
// ============================================================================

#[derive(Clone, Debug)]
struct TrialRow {
    p: u64,
    rep: u64,
    arm: &'static str,
    trial_idx: usize,
    scalar_k: u64,
    v_size: usize,
    x_image_size: usize,
    cover_cyclic: usize,
    cover_linear: usize,
    cover_2w: usize,
    cover_sqrt: usize,
    cover_w1: usize,
    c_ratio: f64,
}

impl TrialRow {
    fn to_jsonl(&self) -> String {
        let arm_short = if self.arm == "translation" {
            "trans"
        } else {
            "ctrl"
        };
        format!(
            "{{\"p\":{},\"rep\":{},\"arm\":\"{}\",\"i\":{},\"k\":{},\"B\":{},\"m\":{},\"cov\":{},\"lin\":{},\"w2\":{},\"sq\":{},\"w1\":{},\"c\":{:.6}}}",
            self.p,
            self.rep,
            arm_short,
            self.trial_idx,
            self.scalar_k,
            self.v_size,
            self.x_image_size,
            self.cover_cyclic,
            self.cover_linear,
            self.cover_2w,
            self.cover_sqrt,
            self.cover_w1,
            self.c_ratio
        )
    }
}

#[derive(Clone, Debug)]
struct ArmStats {
    n_trials: usize,
    min_c: f64,
    median_c: f64,
    max_c: f64,
    mean_c: f64,
    min_cover: usize,
    median_cover: f64,
    max_cover: usize,
    min_c_linear: f64,
    min_c_2w: f64,
    min_c_sqrt: f64,
    min_c_w1: f64,
    ops: EcOps,
}

fn summarize_arm(rows: &[TrialRow], ops: EcOps) -> ArmStats {
    assert!(!rows.is_empty());
    let mut cs: Vec<f64> = rows.iter().map(|r| r.c_ratio).collect();
    cs.sort_by(|a, b| a.total_cmp(b));
    let n = cs.len();
    let median_c = if n % 2 == 1 {
        cs[n / 2]
    } else {
        0.5 * (cs[n / 2 - 1] + cs[n / 2])
    };
    let mean_c = cs.iter().sum::<f64>() / (n as f64);

    let mut covs: Vec<usize> = rows.iter().map(|r| r.cover_cyclic).collect();
    covs.sort_unstable();
    let median_cover = if n % 2 == 1 {
        covs[n / 2] as f64
    } else {
        0.5 * ((covs[n / 2 - 1] + covs[n / 2]) as f64)
    };

    let b = rows[0].v_size as f64;
    let min_c_linear = rows.iter().map(|r| r.cover_linear).min().unwrap() as f64 / b;
    let min_c_2w = rows.iter().map(|r| r.cover_2w).min().unwrap() as f64 / b;
    let min_c_sqrt = rows.iter().map(|r| r.cover_sqrt).min().unwrap() as f64 / b;
    let min_c_w1 = rows.iter().map(|r| r.cover_w1).min().unwrap() as f64 / b;

    ArmStats {
        n_trials: n,
        min_c: cs[0],
        median_c,
        max_c: cs[n - 1],
        mean_c,
        min_cover: covs[0],
        median_cover,
        max_cover: covs[n - 1],
        min_c_linear,
        min_c_2w,
        min_c_sqrt,
        min_c_w1,
        ops,
    }
}

#[derive(Clone, Debug)]
struct CellResult {
    cell_id: String,
    p: u64,
    rep: u64,
    curve_b: u64,
    curve_order: u64,
    curve_j: u64,
    gen_x: u64,
    gen_y: u64,
    x_bound: u64,
    w_sqrt: u64,
    v_size: usize,
    v_x_count: usize,
    pos_ctrl_cover: usize,
    pos_ctrl_c: f64,
    seed_trans_hex: String,
    seed_ctrl_hex: String,
    trans: ArmStats,
    ctrl: ArmStats,
    p1_holds: bool,
    falsifier_fired: bool,
    decision: &'static str,
}

impl CellResult {
    fn to_json(&self) -> String {
        format!(
            concat!(
                "{{\n",
                "  \"status\": \"ok\",\n",
                "  \"cell_id\": \"{}\",\n",
                "  \"p\": {},\n",
                "  \"rep\": {},\n",
                "  \"curve\": {{\"a\": 3, \"b\": {}, \"order\": {}, \"j_invariant\": {}, \"generator\": [{}, {}]}},\n",
                "  \"box\": {{\"x_bound\": {}, \"w_sqrt\": {}, \"v_size\": {}, \"v_x_count\": {}}},\n",
                "  \"seeds\": {{\"translations_init_u64\": \"{}\", \"control_init_u64\": \"{}\"}},\n",
                "  \"positive_control_identity\": {{\"cover_cyclic\": {}, \"c_ratio\": {:.6}}},\n",
                "  \"translation_arm\": {{\n",
                "    \"n_trials\": {},\n",
                "    \"min_c\": {:.6}, \"median_c\": {:.6}, \"max_c\": {:.6}, \"mean_c\": {:.6},\n",
                "    \"min_cover\": {}, \"median_cover\": {:.2}, \"max_cover\": {},\n",
                "    \"diagnostics\": {{\"min_c_linear\": {:.6}, \"min_c_2w\": {:.6}, \"min_c_sqrt\": {:.6}, \"min_c_w1\": {:.6}}},\n",
                "    \"cost\": {{\"group_ops\": {}, \"group_adds\": {}, \"group_doubles\": {}, \"field_muls\": {}, \"field_sqrs\": {}, \"field_invs\": {}}}\n",
                "  }},\n",
                "  \"control_random_points_arm\": {{\n",
                "    \"n_trials\": {},\n",
                "    \"min_c\": {:.6}, \"median_c\": {:.6}, \"max_c\": {:.6}, \"mean_c\": {:.6},\n",
                "    \"min_cover\": {}, \"median_cover\": {:.2}, \"max_cover\": {},\n",
                "    \"diagnostics\": {{\"min_c_linear\": {:.6}, \"min_c_2w\": {:.6}, \"min_c_sqrt\": {:.6}, \"min_c_w1\": {:.6}}},\n",
                "    \"cost\": {{\"group_ops\": {}, \"group_adds\": {}, \"group_doubles\": {}, \"field_muls\": {}, \"field_sqrs\": {}, \"field_invs\": {}}}\n",
                "  }},\n",
                "  \"decision_inputs\": {{\n",
                "    \"min_cover_ratio\": {:.6},\n",
                "    \"median_cover_ratio\": {:.6},\n",
                "    \"max_cover_ratio\": {:.6},\n",
                "    \"control_min_cover_ratio\": {:.6},\n",
                "    \"control_median_cover_ratio\": {:.6},\n",
                "    \"p1_min_ge_half\": {},\n",
                "    \"falsifier_min_le_tenth\": {},\n",
                "    \"cell_decision\": \"{}\"\n",
                "  }}\n",
                "}}\n"
            ),
            self.cell_id,
            self.p,
            self.rep,
            self.curve_b,
            self.curve_order,
            self.curve_j,
            self.gen_x,
            self.gen_y,
            self.x_bound,
            self.w_sqrt,
            self.v_size,
            self.v_x_count,
            self.seed_trans_hex,
            self.seed_ctrl_hex,
            self.pos_ctrl_cover,
            self.pos_ctrl_c,
            self.trans.n_trials,
            self.trans.min_c,
            self.trans.median_c,
            self.trans.max_c,
            self.trans.mean_c,
            self.trans.min_cover,
            self.trans.median_cover,
            self.trans.max_cover,
            self.trans.min_c_linear,
            self.trans.min_c_2w,
            self.trans.min_c_sqrt,
            self.trans.min_c_w1,
            self.trans.ops.group_ops(),
            self.trans.ops.group_adds,
            self.trans.ops.group_doubles,
            self.trans.ops.field_muls,
            self.trans.ops.field_sqrs,
            self.trans.ops.field_invs,
            self.ctrl.n_trials,
            self.ctrl.min_c,
            self.ctrl.median_c,
            self.ctrl.max_c,
            self.ctrl.mean_c,
            self.ctrl.min_cover,
            self.ctrl.median_cover,
            self.ctrl.max_cover,
            self.ctrl.min_c_linear,
            self.ctrl.min_c_2w,
            self.ctrl.min_c_sqrt,
            self.ctrl.min_c_w1,
            self.ctrl.ops.group_ops(),
            self.ctrl.ops.group_adds,
            self.ctrl.ops.group_doubles,
            self.ctrl.ops.field_muls,
            self.ctrl.ops.field_sqrs,
            self.ctrl.ops.field_invs,
            self.trans.min_c,
            self.trans.median_c,
            self.trans.max_c,
            self.ctrl.min_c,
            self.ctrl.median_c,
            self.p1_holds,
            self.falsifier_fired,
            self.decision
        )
    }

    fn to_summary_jsonl(&self) -> String {
        format!(
            "{{\"cell_id\":\"{}\",\"p\":{},\"rep\":{},\"b\":{},\"order\":{},\"j\":{},\"x_bound\":{},\"B\":{},\"pos_ctrl_cov\":{},\"pos_ctrl_c\":{:.6},\"trans_min_c\":{:.6},\"trans_med_c\":{:.6},\"trans_max_c\":{:.6},\"ctrl_min_c\":{:.6},\"ctrl_med_c\":{:.6},\"ctrl_max_c\":{:.6},\"trans_min_c_2w\":{:.6},\"trans_min_c_sqrt\":{:.6},\"trans_gops\":{},\"trans_fmuls\":{},\"trans_finvs\":{},\"ctrl_gops\":{},\"ctrl_fmuls\":{},\"ctrl_finvs\":{},\"p1_holds\":{},\"falsifier_fired\":{},\"decision\":\"{}\"}}",
            self.cell_id,
            self.p,
            self.rep,
            self.curve_b,
            self.curve_order,
            self.curve_j,
            self.x_bound,
            self.v_size,
            self.pos_ctrl_cover,
            self.pos_ctrl_c,
            self.trans.min_c,
            self.trans.median_c,
            self.trans.max_c,
            self.ctrl.min_c,
            self.ctrl.median_c,
            self.ctrl.max_c,
            self.trans.min_c_2w,
            self.trans.min_c_sqrt,
            self.trans.ops.group_ops(),
            self.trans.ops.field_muls + self.trans.ops.field_sqrs,
            self.trans.ops.field_invs,
            self.ctrl.ops.group_ops(),
            self.ctrl.ops.field_muls + self.ctrl.ops.field_sqrs,
            self.ctrl.ops.field_invs,
            self.p1_holds,
            self.falsifier_fired,
            self.decision
        )
    }
}

fn parse_cell_id(cell_id: &str) -> Result<(u64, u64), String> {
    let s = cell_id
        .strip_prefix('p')
        .ok_or_else(|| format!("cell id must start with 'p': {cell_id}"))?;
    let (p_str, r_str) = s
        .split_once("-r")
        .ok_or_else(|| format!("cell id must match p<prime>-r<rep>: {cell_id}"))?;
    let p: u64 = p_str
        .parse()
        .map_err(|_| format!("invalid prime in cell id: {cell_id}"))?;
    let rep: u64 = r_str
        .parse()
        .map_err(|_| format!("invalid rep in cell id: {cell_id}"))?;
    Ok((p, rep))
}

fn run_cell(p: u64, rep: u64, n_trials: usize) -> (CellResult, Vec<TrialRow>) {
    let cell_id = format!("p{p}-r{rep}");
    let curve = find_protocol_curve(p);
    let (x_bound, v_pts) = build_small_x_box(&curve);
    let v_size = v_pts.len();
    assert!(v_size > 0, "empty factor base V for p={p}");
    let w_sqrt = isqrt(p);
    let w_2 = 2 * x_bound;

    // Positive control: S = O (identity translation)
    let v_xs = sorted_unique_x(&v_pts);
    let pos_ctrl_cover = cover_cyclic(&v_xs, p, x_bound);
    let pos_ctrl_c = (pos_ctrl_cover as f64) / (v_size as f64);
    assert_eq!(
        pos_ctrl_cover, 1,
        "positive control S=O failed: V itself not covered by 1 interval of width {x_bound}"
    );

    // Arm 1: 200 distinct random non-identity translations S = [k]G
    let (mut rng_trans, init_trans) = SplitMix64::from_stream(STREAM_TRANSLATIONS, p, rep);
    let mut trans_ops = EcOps::default();
    let mut seen_s = HashSet::with_capacity(n_trials);
    let mut trans_rows = Vec::with_capacity(n_trials);

    for trial_idx in 0..n_trials {
        let k = loop {
            let cand = rng_trans.sample_nonzero_scalar(curve.order);
            if seen_s.insert(cand) {
                break cand;
            }
        };
        let s_pt = curve.scalar_mul(k, curve.generator, &mut trans_ops);
        let mut shifted = Vec::with_capacity(v_size);
        for &pt in &v_pts {
            let sum = curve.add(pt, s_pt, &mut trans_ops);
            if let Point::Affine(_, _) = sum {
                shifted.push(sum);
            }
        }
        let xs = sorted_unique_x(&shifted);
        let cov = cover_cyclic(&xs, p, x_bound);
        let cov_lin = cover_linear(&xs, x_bound);
        let cov_2w = cover_cyclic(&xs, p, w_2);
        let cov_sq = cover_cyclic(&xs, p, w_sqrt);
        let cov_1 = cover_cyclic(&xs, p, 1);
        let c_ratio = (cov as f64) / (v_size as f64);
        trans_rows.push(TrialRow {
            p,
            rep,
            arm: "translation",
            trial_idx,
            scalar_k: k,
            v_size,
            x_image_size: xs.len(),
            cover_cyclic: cov,
            cover_linear: cov_lin,
            cover_2w: cov_2w,
            cover_sqrt: cov_sq,
            cover_w1: cov_1,
            c_ratio,
        });
    }

    // Arm 2: 200 independent random subsets of |V| distinct non-identity points of E(F_p)
    let (mut rng_ctrl, init_ctrl) = SplitMix64::from_stream(STREAM_CONTROL_POINTS, p, rep);
    let mut ctrl_ops = EcOps::default();
    let mut ctrl_rows = Vec::with_capacity(n_trials);

    for trial_idx in 0..n_trials {
        let mut chosen_k = HashSet::with_capacity(v_size);
        let mut pts = Vec::with_capacity(v_size);
        while pts.len() < v_size {
            let k = rng_ctrl.sample_nonzero_scalar(curve.order);
            if chosen_k.insert(k) {
                pts.push(curve.scalar_mul(k, curve.generator, &mut ctrl_ops));
            }
        }
        let xs = sorted_unique_x(&pts);
        let cov = cover_cyclic(&xs, p, x_bound);
        let cov_lin = cover_linear(&xs, x_bound);
        let cov_2w = cover_cyclic(&xs, p, w_2);
        let cov_sq = cover_cyclic(&xs, p, w_sqrt);
        let cov_1 = cover_cyclic(&xs, p, 1);
        let c_ratio = (cov as f64) / (v_size as f64);
        ctrl_rows.push(TrialRow {
            p,
            rep,
            arm: "control_random_points",
            trial_idx,
            scalar_k: 0,
            v_size,
            x_image_size: xs.len(),
            cover_cyclic: cov,
            cover_linear: cov_lin,
            cover_2w: cov_2w,
            cover_sqrt: cov_sq,
            cover_w1: cov_1,
            c_ratio,
        });
    }

    let trans_stats = summarize_arm(&trans_rows, trans_ops);
    let ctrl_stats = summarize_arm(&ctrl_rows, ctrl_ops);

    let p1_holds = trans_stats.min_c >= 0.5;
    let falsifier_fired = trans_stats.min_c <= 0.1;
    let decision = if falsifier_fired {
        "open_lead"
    } else if p1_holds {
        "closure"
    } else {
        "inconclusive"
    };

    let (gen_x, gen_y) = match curve.generator {
        Point::Affine(x, y) => (x, y),
        Point::Inf => unreachable!(),
    };

    let result = CellResult {
        cell_id,
        p,
        rep,
        curve_b: curve.b,
        curve_order: curve.order,
        curve_j: curve.j_inv,
        gen_x,
        gen_y,
        x_bound,
        w_sqrt,
        v_size,
        v_x_count: v_xs.len(),
        pos_ctrl_cover,
        pos_ctrl_c,
        seed_trans_hex: format!("{init_trans:016x}"),
        seed_ctrl_hex: format!("{init_ctrl:016x}"),
        trans: trans_stats,
        ctrl: ctrl_stats,
        p1_holds,
        falsifier_fired,
        decision,
    };

    let mut all_rows = trans_rows;
    all_rows.extend(ctrl_rows);
    (result, all_rows)
}

// ============================================================================
// Minimal JSON field extraction for `summarize`
// ============================================================================

fn extract_json_str(content: &str, key: &str) -> Option<String> {
    let needle = format!("\"{key}\":");
    let pos = content.find(&needle)?;
    let rest = content[pos + needle.len()..].trim_start();
    let rest = rest.strip_prefix('"')?;
    let end = rest.find('"')?;
    Some(rest[..end].to_string())
}

fn extract_json_f64(content: &str, key: &str) -> Option<f64> {
    let needle = format!("\"{key}\":");
    let pos = content.find(&needle)?;
    let rest = content[pos + needle.len()..].trim_start();
    let end = rest
        .find(|c: char| !c.is_ascii_digit() && c != '.' && c != '-' && c != 'e' && c != 'E' && c != '+')
        .unwrap_or(rest.len());
    rest[..end].parse::<f64>().ok()
}

fn cmd_summarize(dir: &Path, out_path: &Path) -> Result<(), String> {
    let mut cell_files: Vec<_> = fs::read_dir(dir)
        .map_err(|e| format!("read_dir {}: {e}", dir.display()))?
        .filter_map(|e| e.ok())
        .map(|e| e.path())
        .filter(|p| {
            p.file_name()
                .and_then(|s| s.to_str())
                .map(|s| s.starts_with("cell-") && s.ends_with(".json"))
                .unwrap_or(false)
        })
        .collect();
    cell_files.sort();

    let mut cells_done = 0usize;
    let mut cells_censored = 0usize;
    let mut global_min_c = f64::INFINITY;
    let mut global_ctrl_min_c = f64::INFINITY;
    let mut any_falsifier = false;
    let mut all_p1 = true;

    for path in &cell_files {
        let body = fs::read_to_string(path)
            .map_err(|e| format!("read {}: {e}", path.display()))?;
        let status = extract_json_str(&body, "status").unwrap_or_default();
        if status == "ok" {
            cells_done += 1;
            let min_c = extract_json_f64(&body, "min_cover_ratio")
                .ok_or_else(|| format!("missing min_cover_ratio in {}", path.display()))?;
            let ctrl_min_c = extract_json_f64(&body, "control_min_cover_ratio")
                .ok_or_else(|| format!("missing control_min_cover_ratio in {}", path.display()))?;
            if min_c < global_min_c {
                global_min_c = min_c;
            }
            if ctrl_min_c < global_ctrl_min_c {
                global_ctrl_min_c = ctrl_min_c;
            }
            if min_c <= 0.1 {
                any_falsifier = true;
            }
            if min_c < 0.5 {
                all_p1 = false;
            }
        } else if status == "censored" {
            cells_censored += 1;
        }
    }

    // Frozen replay check on cell p100003-r0
    let replay_path = dir.join("cell-p100003-r0.json");
    let (replay_identical, replay_sha256) = if replay_path.exists() {
        let committed = fs::read_to_string(&replay_path)
            .map_err(|e| format!("read replay sample {}: {e}", replay_path.display()))?;
        let (replayed, _) = run_cell(100_003, 0, N_TRIALS_DEFAULT);
        let replayed_json = replayed.to_json();
        let digest = hex_lower(&sha256(replayed_json.as_bytes()));
        (committed == replayed_json, digest)
    } else {
        (false, String::new())
    };

    let decision = if any_falsifier {
        "open_lead"
    } else if cells_done > 0 && all_p1 {
        "closure"
    } else {
        "inconclusive"
    };

    let summary_json = format!(
        concat!(
            "{{\n",
            "  \"study_id\": \"crypto-prime-field-l5-box-transport-20261217\",\n",
            "  \"decision\": \"{}\",\n",
            "  \"p1_holds_all_cells\": {},\n",
            "  \"falsifier_fired_any_cell\": {},\n",
            "  \"min_cover_ratio\": {:.6},\n",
            "  \"control_min_cover_ratio\": {:.6},\n",
            "  \"cells_done\": {},\n",
            "  \"cells_censored\": {},\n",
            "  \"replay_cell\": \"p100003-r0\",\n",
            "  \"replay_identical\": {},\n",
            "  \"replay_sha256\": \"{}\"\n",
            "}}\n"
        ),
        decision,
        all_p1,
        any_falsifier,
        global_min_c,
        global_ctrl_min_c,
        cells_done,
        cells_censored,
        replay_identical,
        replay_sha256
    );
    if let Some(parent) = out_path.parent() {
        fs::create_dir_all(parent).map_err(|e| format!("mkdir: {e}"))?;
    }
    fs::write(out_path, summary_json).map_err(|e| format!("write {}: {e}", out_path.display()))?;
    Ok(())
}

fn write_jsonl(path: &Path, lines: &[String]) -> Result<(), String> {
    if let Some(parent) = path.parent() {
        fs::create_dir_all(parent).map_err(|e| format!("mkdir: {e}"))?;
    }
    let mut out = String::new();
    for l in lines {
        out.push_str(l);
        out.push('\n');
    }
    fs::write(path, out).map_err(|e| format!("write {}: {e}", path.display()))
}

fn main() {
    let args: Vec<String> = env::args().collect();
    if args.len() < 2 {
        eprintln!(
            "Usage:\n  {} cell --cell p<prime>-r<rep> --out <file> [--trials-out <jsonl>]\n  {} summarize --dir <out_dir> --out <summary.json>\n  {} run-all --out-dir <out_dir>",
            args[0], args[0], args[0]
        );
        process::exit(2);
    }

    match args[1].as_str() {
        "cell" => {
            let mut cell_id = None;
            let mut out_file = None;
            let mut trials_out = None;
            let mut i = 2;
            while i < args.len() {
                match args[i].as_str() {
                    "--cell" => {
                        cell_id = args.get(i + 1).cloned();
                        i += 2;
                    }
                    "--out" => {
                        out_file = args.get(i + 1).cloned();
                        i += 2;
                    }
                    "--trials-out" => {
                        trials_out = args.get(i + 1).cloned();
                        i += 2;
                    }
                    other => {
                        eprintln!("unknown argument: {other}");
                        process::exit(2);
                    }
                }
            }
            let cell_id = cell_id.expect("--cell required");
            let out_file = out_file.expect("--out required");
            let (p, rep) = parse_cell_id(&cell_id).unwrap_or_else(|e| {
                eprintln!("{e}");
                process::exit(2);
            });
            let (res, rows) = run_cell(p, rep, N_TRIALS_DEFAULT);
            let out_path = Path::new(&out_file);
            if let Some(parent) = out_path.parent() {
                fs::create_dir_all(parent).expect("create_dir_all");
            }
            fs::write(out_path, res.to_json()).expect("write cell json");
            if let Some(tp) = trials_out {
                let lines: Vec<String> = rows.iter().map(|r| r.to_jsonl()).collect();
                write_jsonl(Path::new(&tp), &lines).expect("write trials jsonl");
            }
            println!(
                "{}: b={} n={} B={} pos_ctrl_c={:.4} trans_c=[{:.4}, {:.4}, {:.4}] ctrl_c=[{:.4}, {:.4}, {:.4}] decision={}",
                res.cell_id,
                res.curve_b,
                res.curve_order,
                res.v_size,
                res.pos_ctrl_c,
                res.trans.min_c,
                res.trans.median_c,
                res.trans.max_c,
                res.ctrl.min_c,
                res.ctrl.median_c,
                res.ctrl.max_c,
                res.decision
            );
        }
        "summarize" => {
            let mut dir = None;
            let mut out_file = None;
            let mut i = 2;
            while i < args.len() {
                match args[i].as_str() {
                    "--dir" => {
                        dir = args.get(i + 1).cloned();
                        i += 2;
                    }
                    "--out" => {
                        out_file = args.get(i + 1).cloned();
                        i += 2;
                    }
                    other => {
                        eprintln!("unknown argument: {other}");
                        process::exit(2);
                    }
                }
            }
            let dir = dir.expect("--dir required");
            let out_file = out_file.expect("--out required");
            cmd_summarize(Path::new(&dir), Path::new(&out_file)).unwrap_or_else(|e| {
                eprintln!("summarize error: {e}");
                process::exit(1);
            });
        }
        "run-all" => {
            let mut out_dir = None;
            let mut i = 2;
            while i < args.len() {
                match args[i].as_str() {
                    "--out-dir" => {
                        out_dir = args.get(i + 1).cloned();
                        i += 2;
                    }
                    other => {
                        eprintln!("unknown argument: {other}");
                        process::exit(2);
                    }
                }
            }
            let out_dir = out_dir.expect("--out-dir required");
            let out_path = Path::new(&out_dir);
            fs::create_dir_all(out_path).expect("create out dir");

            let mut schedule: Vec<(u64, u64)> = Vec::new();
            for &p in &PRIMARY_PRIMES {
                for &rep in &PRIMARY_REPS {
                    schedule.push((p, rep));
                }
            }
            for &p in &TOY_PRIMES {
                schedule.push((p, 0));
            }

            let mut cell_summary_lines = Vec::with_capacity(schedule.len());
            for (p, rep) in schedule {
                let (res, rows) = run_cell(p, rep, N_TRIALS_DEFAULT);
                let cell_file = out_path.join(format!("cell-{}.json", res.cell_id));
                fs::write(&cell_file, res.to_json()).expect("write cell json");

                let trials_file = out_path.join(format!("trials-{}.jsonl", res.cell_id));
                let trial_lines: Vec<String> = rows.iter().map(|r| r.to_jsonl()).collect();
                write_jsonl(&trials_file, &trial_lines).expect("write trials jsonl");

                cell_summary_lines.push(res.to_summary_jsonl());
                println!(
                    "{:12} b={:<3} n={:<7} W={:<3} B={:<3} pos={:.4} trans=[{:.4}, {:.4}, {:.4}] ctrl=[{:.4}, {:.4}, {:.4}] {}",
                    res.cell_id,
                    res.curve_b,
                    res.curve_order,
                    res.x_bound,
                    res.v_size,
                    res.pos_ctrl_c,
                    res.trans.min_c,
                    res.trans.median_c,
                    res.trans.max_c,
                    res.ctrl.min_c,
                    res.ctrl.median_c,
                    res.ctrl.max_c,
                    res.decision
                );
            }
            write_jsonl(&out_path.join("cells.jsonl"), &cell_summary_lines)
                .expect("write cells.jsonl");
            cmd_summarize(out_path, &out_path.join("summary.json")).expect("summarize");
        }
        other => {
            eprintln!("unknown subcommand: {other}");
            process::exit(2);
        }
    }
}

// ============================================================================
// Unit Tests
// ============================================================================

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_sha256_vectors() {
        assert_eq!(
            hex_lower(&sha256(b"abc")),
            "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad"
        );
        assert_eq!(
            hex_lower(&sha256(ROOT_PREIMAGE.as_bytes())),
            "27b7b8605b0b27637f90cfb6480ceab670979e8ca9590503ad7b5ff6c3b192de"
        );
    }

    #[test]
    fn test_ceil_cbrt() {
        assert_eq!(ceil_cbrt(100_003), 47);
        assert_eq!(ceil_cbrt(131_071), 51);
        assert_eq!(ceil_cbrt(199_999), 59);
        assert_eq!(ceil_cbrt(125), 5);
        assert_eq!(ceil_cbrt(126), 6);
    }

    #[test]
    fn test_curve_group_law_and_order() {
        let c = find_protocol_curve(1_279);
        assert_ne!(c.order, c.p);
        assert_ne!(c.order, c.p + 1);
        assert!(is_prime_u64(c.order));
        let mut ops = EcOps::default();
        let g = c.generator;
        let g2 = c.add(g, g, &mut ops);
        let g3_a = c.add(g2, g, &mut ops);
        let g3_b = c.scalar_mul(3, g, &mut ops);
        assert_eq!(g3_a, g3_b);
        assert_eq!(c.scalar_mul(c.order, g, &mut ops), Point::Inf);
        assert!(ops.group_ops() > 0 && ops.field_invs > 0 && ops.field_muls > 0);
    }

    #[test]
    fn test_cyclic_cover_wraparound_and_exactness() {
        // Wrap-around case: p = 100, width = 10, points at {2, 95, 98} -> covered by 1 interval [95..104 mod 100]
        let xs = vec![2, 95, 98];
        assert_eq!(cover_linear(&xs, 10), 2);
        assert_eq!(cover_cyclic(&xs, 100, 10), 1);

        // Points at {0, 10, 20, 30} with width = 10, p = 100 -> 4 intervals
        let xs2 = vec![0, 10, 20, 30];
        assert_eq!(cover_cyclic(&xs2, 100, 10), 4);
        assert_eq!(cover_cyclic(&xs2, 100, 11), 2);
    }

    #[test]
    fn test_positive_control_and_replay_determinism() {
        let (r1, rows1) = run_cell(1_279, 0, 20);
        let (r2, rows2) = run_cell(1_279, 0, 20);
        assert_eq!(r1.pos_ctrl_cover, 1);
        assert_eq!(r1.to_json(), r2.to_json());
        assert_eq!(rows1.len(), rows2.len());
        assert_eq!(rows1[0].to_jsonl(), rows2[0].to_jsonl());
    }
}
