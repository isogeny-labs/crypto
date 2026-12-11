//! Exact public toy for a target-dependent implicit labelled factor base.
//!
//! Solver entry points accept public coordinates and public seeds/labels only.
//! The evaluator owns the fixture scalar and compares recovered answers after
//! each solve. No wall clock is read anywhere in this crate.

use std::collections::BTreeMap;
use std::fmt::Write as FmtWrite;
use std::fs;
use std::path::{Path, PathBuf};

pub const P: u64 = 101;
pub const R: u64 = 107;
pub const CURVE_A: u64 = 3;
pub const CURVE_B: u64 = 17;
pub const MASTER_SEED: &str = "12a2cb0d093c9aa3a525d9c5b2fcb9d4414fcf168a05805d80a05ee9cd67c076";
pub const STUDY_ID: &str = "target-dependent-implicit-base-20261211-v1";
pub const TARGET_COUNT: u64 = R - 1;
pub const ANCHOR_COUNT: usize = 4;
pub const APS_LIST_SIZE: usize = 4;
pub const CANDIDATE_QUERY_CAP: u64 = 70;
pub const APS_QUERY_CAP: u64 = 64;
pub const RHO_ATTEMPTS: usize = 4;
pub const RHO_STEP_CAP: u64 = 512;

// ---------------------------------------------------------------------------
// SHA-256 and frozen seed derivation
// ---------------------------------------------------------------------------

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

pub fn sha256(input: &[u8]) -> [u8; 32] {
    let mut h = [
        0x6a09e667u32,
        0xbb67ae85,
        0x3c6ef372,
        0xa54ff53a,
        0x510e527f,
        0x9b05688c,
        0x1f83d9ab,
        0x5be0cd19,
    ];
    let bit_len = (input.len() as u64).wrapping_mul(8);
    let mut padded = input.to_vec();
    padded.push(0x80);
    while padded.len() % 64 != 56 {
        padded.push(0);
    }
    padded.extend_from_slice(&bit_len.to_be_bytes());
    for block in padded.as_chunks::<64>().0 {
        let mut w = [0u32; 64];
        for (i, word) in block.as_chunks::<4>().0.iter().enumerate() {
            w[i] = u32::from_be_bytes([word[0], word[1], word[2], word[3]]);
        }
        for i in 16..64 {
            let s0 = w[i - 15].rotate_right(7) ^ w[i - 15].rotate_right(18) ^ (w[i - 15] >> 3);
            let s1 = w[i - 2].rotate_right(17) ^ w[i - 2].rotate_right(19) ^ (w[i - 2] >> 10);
            w[i] = w[i - 16]
                .wrapping_add(s0)
                .wrapping_add(w[i - 7])
                .wrapping_add(s1);
        }
        let mut a = h[0];
        let mut b = h[1];
        let mut c = h[2];
        let mut d = h[3];
        let mut e = h[4];
        let mut f = h[5];
        let mut g = h[6];
        let mut hh = h[7];
        for i in 0..64 {
            let s1 = e.rotate_right(6) ^ e.rotate_right(11) ^ e.rotate_right(25);
            let ch = (e & f) ^ ((!e) & g);
            let t1 = hh
                .wrapping_add(s1)
                .wrapping_add(ch)
                .wrapping_add(SHA256_K[i])
                .wrapping_add(w[i]);
            let s0 = a.rotate_right(2) ^ a.rotate_right(13) ^ a.rotate_right(22);
            let maj = (a & b) ^ (a & c) ^ (b & c);
            let t2 = s0.wrapping_add(maj);
            hh = g;
            g = f;
            f = e;
            e = d.wrapping_add(t1);
            d = c;
            c = b;
            b = a;
            a = t1.wrapping_add(t2);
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
    for (i, word) in h.iter().enumerate() {
        out[4 * i..4 * i + 4].copy_from_slice(&word.to_be_bytes());
    }
    out
}

pub fn hex(data: &[u8]) -> String {
    const DIGITS: &[u8; 16] = b"0123456789abcdef";
    let mut out = String::with_capacity(data.len() * 2);
    for &byte in data {
        out.push(DIGITS[(byte >> 4) as usize] as char);
        out.push(DIGITS[(byte & 15) as usize] as char);
    }
    out
}

fn master_bytes() -> [u8; 32] {
    let mut out = [0u8; 32];
    for (i, byte) in out.iter_mut().enumerate() {
        *byte =
            u8::from_str_radix(&MASTER_SEED[2 * i..2 * i + 2], 16).expect("valid master seed hex");
    }
    out
}

pub fn derive_seed(domain: &str, target: u16, attempt: u8) -> u64 {
    let mut input = Vec::new();
    input.extend_from_slice(domain.as_bytes());
    input.push(0);
    input.extend_from_slice(&master_bytes());
    input.extend_from_slice(&target.to_be_bytes());
    input.push(attempt);
    let digest = sha256(&input);
    u64::from_be_bytes(digest[0..8].try_into().expect("eight bytes"))
}

#[derive(Clone, Copy, Debug)]
pub struct SplitMix64 {
    state: u64,
}

impl SplitMix64 {
    pub fn new(seed: u64) -> Self {
        Self { state: seed }
    }

    pub fn next_u64(&mut self) -> u64 {
        self.state = self.state.wrapping_add(0x9e37_79b9_7f4a_7c15);
        let mut z = self.state;
        z = (z ^ (z >> 30)).wrapping_mul(0xbf58_476d_1ce4_e5b9);
        z = (z ^ (z >> 27)).wrapping_mul(0x94d0_49bb_1331_11eb);
        z ^ (z >> 31)
    }
}

pub fn seed_manifest_json() -> String {
    let mut out = String::new();
    out.push_str("{\n");
    out.push_str("  \"schema\": \"isogeny-labs/experiment-seeds/v1\",\n");
    writeln!(out, "  \"study_id\": \"{STUDY_ID}\",").unwrap();
    out.push_str("  \"master_seed\": \"");
    out.push_str(MASTER_SEED);
    out.push_str("\",\n");
    out.push_str("  \"master_seed_derivation\": \"SHA256(UTF8(isogeny-labs/crypto/target-dependent-implicit-base/2026-12-11/v1), no trailing newline)\",\n");
    out.push_str("  \"prng\": {\"name\": \"SplitMix64\", \"width_bits\": 64, \"increment\": \"0x9e3779b97f4a7c15\", \"output\": \"source-defined finalizer u64\"},\n");
    out.push_str("  \"child_seed_derivation\": \"first 8 bytes big-endian of SHA256(domain || 0x00 || master_32_bytes || target_u16_be || attempt_u8)\",\n");
    out.push_str("  \"target_panel\": {\"first\": 1, \"last\": 106, \"count\": 106, \"order\": \"ascending\"},\n");
    writeln!(
        out,
        "  \"anchor_stream\": {{\"domain\": \"tdib/anchors/v1\", \"target\": 0, \"attempt\": 0, \"seed_hex\": \"{:016x}\"}},",
        derive_seed("tdib/anchors/v1", 0, 0)
    )
    .unwrap();
    out.push_str("  \"targets\": [\n");
    for target in 1..=TARGET_COUNT {
        let aps = derive_seed("tdib/aps/v1", target as u16, 0);
        write!(
            out,
            "    {{\"target_index\": {target}, \"aps_seed_hex\": \"{aps:016x}\", \"rho_attempt_seed_hex\": ["
        )
        .unwrap();
        for attempt in 0..RHO_ATTEMPTS {
            if attempt != 0 {
                out.push_str(", ");
            }
            write!(
                out,
                "\"{:016x}\"",
                derive_seed("tdib/rho/v1", target as u16, attempt as u8)
            )
            .unwrap();
        }
        out.push_str("]}");
        if target != TARGET_COUNT {
            out.push(',');
        }
        out.push('\n');
    }
    out.push_str("  ]\n}\n");
    out
}

// ---------------------------------------------------------------------------
// Freeze files
// ---------------------------------------------------------------------------

const FREEZE_FILES: [(&str, &str); 6] = [
    ("protocol_sha256", "PROTOCOL.md"),
    ("seed_manifest_sha256", "seed-manifest.json"),
    ("cargo_toml_sha256", "native/Cargo.toml"),
    ("cargo_lock_sha256", "native/Cargo.lock"),
    ("lib_rs_sha256", "native/src/lib.rs"),
    ("main_rs_sha256", "native/src/main.rs"),
];

pub fn freeze_json(root: &Path) -> Result<String, String> {
    let mut out = String::from("{\n  \"schema\": \"tdib-freeze/v1\",\n");
    for (index, (key, path)) in FREEZE_FILES.iter().enumerate() {
        let bytes = fs::read(root.join(path)).map_err(|e| format!("read {path}: {e}"))?;
        write!(out, "  \"{key}\": \"{}\"", hex(&sha256(&bytes))).unwrap();
        if index + 1 != FREEZE_FILES.len() {
            out.push(',');
        }
        out.push('\n');
    }
    out.push_str("}\n");
    Ok(out)
}

fn json_field<'a>(text: &'a str, key: &str) -> Result<&'a str, String> {
    let needle = format!("\"{key}\": \"");
    let start = text
        .find(&needle)
        .ok_or_else(|| format!("missing freeze field {key}"))?
        + needle.len();
    let tail = &text[start..];
    let end = tail
        .find('"')
        .ok_or_else(|| format!("unterminated freeze field {key}"))?;
    Ok(&tail[..end])
}

pub fn verify_freeze(root: &Path, freeze_path: &Path) -> Result<String, String> {
    let bytes = fs::read(freeze_path).map_err(|e| format!("read freeze: {e}"))?;
    let text = String::from_utf8(bytes.clone()).map_err(|e| format!("freeze UTF-8: {e}"))?;
    if json_field(&text, "schema")? != "tdib-freeze/v1" {
        return Err("wrong freeze schema".into());
    }
    for (key, path) in FREEZE_FILES {
        let actual = hex(&sha256(
            &fs::read(root.join(path)).map_err(|e| format!("read {path}: {e}"))?,
        ));
        let expected = json_field(&text, key)?;
        if actual != expected {
            return Err(format!(
                "freeze mismatch for {path}: {actual} != {expected}"
            ));
        }
    }
    Ok(hex(&sha256(&bytes)))
}

// ---------------------------------------------------------------------------
// Prime field and curve arithmetic
// ---------------------------------------------------------------------------

fn fp_add(a: u64, b: u64) -> u64 {
    let t = a + b;
    if t >= P {
        t - P
    } else {
        t
    }
}

fn fp_sub(a: u64, b: u64) -> u64 {
    if a >= b {
        a - b
    } else {
        a + P - b
    }
}

fn fp_mul(a: u64, b: u64) -> u64 {
    (a * b) % P
}

fn fp_pow(mut a: u64, mut e: u64) -> u64 {
    let mut out = 1;
    while e != 0 {
        if e & 1 != 0 {
            out = fp_mul(out, a);
        }
        a = fp_mul(a, a);
        e >>= 1;
    }
    out
}

fn fp_inv(a: u64) -> Option<u64> {
    (a != 0).then(|| fp_pow(a, P - 2))
}

fn fp_sqrt(a: u64) -> Option<u64> {
    if a == 0 {
        return Some(0);
    }
    if fp_pow(a, (P - 1) / 2) != 1 {
        return None;
    }
    let mut q = P - 1;
    let mut s = 0u32;
    while q.is_multiple_of(2) {
        q /= 2;
        s += 1;
    }
    let mut z = 2;
    while fp_pow(z, (P - 1) / 2) != P - 1 {
        z += 1;
    }
    let mut c = fp_pow(z, q);
    let mut x = fp_pow(a, q.div_ceil(2));
    let mut t = fp_pow(a, q);
    let mut m = s;
    while t != 1 {
        let mut i = 1u32;
        let mut t2i = fp_mul(t, t);
        while t2i != 1 {
            t2i = fp_mul(t2i, t2i);
            i += 1;
            if i >= m {
                return None;
            }
        }
        let b = fp_pow(c, 1u64 << (m - i - 1));
        x = fp_mul(x, b);
        t = fp_mul(fp_mul(t, b), b);
        c = fp_mul(b, b);
        m = i;
    }
    Some(x)
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Point {
    Infinity,
    Affine { x: u64, y: u64 },
}

pub const G: Point = Point::Affine { x: 0, y: 44 };

impl Point {
    pub fn xy(self) -> Option<(u64, u64)> {
        match self {
            Point::Infinity => None,
            Point::Affine { x, y } => Some((x, y)),
        }
    }

    pub fn x(self) -> Option<u64> {
        self.xy().map(|v| v.0)
    }
}

fn point_neg(p: Point) -> Point {
    match p {
        Point::Infinity => Point::Infinity,
        Point::Affine { x, y } => Point::Affine {
            x,
            y: if y == 0 { 0 } else { P - y },
        },
    }
}

fn point_add_raw(p: Point, q: Point) -> Point {
    match (p, q) {
        (Point::Infinity, other) | (other, Point::Infinity) => other,
        (Point::Affine { x: x1, y: y1 }, Point::Affine { x: x2, y: y2 }) => {
            if x1 == x2 {
                if fp_add(y1, y2) == 0 {
                    return Point::Infinity;
                }
                if y1 != y2 {
                    return Point::Infinity;
                }
                let slope = fp_mul(
                    fp_add(fp_mul(3, fp_mul(x1, x1)), CURVE_A),
                    fp_inv(fp_mul(2, y1)).expect("nonzero doubling denominator"),
                );
                let x3 = fp_sub(fp_sub(fp_mul(slope, slope), x1), x2);
                let y3 = fp_sub(fp_mul(slope, fp_sub(x1, x3)), y1);
                Point::Affine { x: x3, y: y3 }
            } else {
                let slope = fp_mul(
                    fp_sub(y2, y1),
                    fp_inv(fp_sub(x2, x1)).expect("distinct abscissae"),
                );
                let x3 = fp_sub(fp_sub(fp_mul(slope, slope), x1), x2);
                let y3 = fp_sub(fp_mul(slope, fp_sub(x1, x3)), y1);
                Point::Affine { x: x3, y: y3 }
            }
        }
    }
}

fn scalar_mul_raw(p: Point, mut k: u64) -> Point {
    let mut out = Point::Infinity;
    let mut addend = p;
    while k != 0 {
        if k & 1 != 0 {
            out = point_add_raw(out, addend);
        }
        k >>= 1;
        if k != 0 {
            addend = point_add_raw(addend, addend);
        }
    }
    out
}

pub fn on_curve(p: Point) -> bool {
    match p {
        Point::Infinity => true,
        Point::Affine { x, y } => {
            fp_mul(y, y) == fp_add(fp_add(fp_mul(fp_mul(x, x), x), fp_mul(CURVE_A, x)), CURVE_B)
        }
    }
}

#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
pub struct Cost {
    pub group_adds: u64,
    pub native_ops: u64,
}

impl Cost {
    fn add(&mut self, other: Cost) {
        self.group_adds += other.group_adds;
        self.native_ops += other.native_ops;
    }

    pub fn work(self, w_num: u64, w_den: u64) -> f64 {
        self.group_adds as f64 + (self.native_ops as f64 * w_num as f64 / w_den as f64)
    }
}

fn point_add_counted(p: Point, q: Point, cost: &mut Cost) -> Point {
    cost.group_adds += 1;
    point_add_raw(p, q)
}

fn scalar_mul_counted(p: Point, mut k: u64, cost: &mut Cost) -> Point {
    let mut out = Point::Infinity;
    let mut addend = p;
    while k != 0 {
        if k & 1 != 0 {
            out = point_add_counted(out, addend, cost);
        }
        k >>= 1;
        if k != 0 {
            addend = point_add_counted(addend, addend, cost);
        }
    }
    out
}

fn combine_counted(a: u64, p: Point, b: u64, q: Point, cost: &mut Cost) -> Point {
    let ap = scalar_mul_counted(p, a, cost);
    let bq = scalar_mul_counted(q, b, cost);
    point_add_counted(ap, bq, cost)
}

fn tracked_fp_add(a: u64, b: u64, cost: &mut Cost) -> u64 {
    cost.native_ops += 1;
    fp_add(a, b)
}

fn tracked_fp_sub(a: u64, b: u64, cost: &mut Cost) -> u64 {
    cost.native_ops += 1;
    fp_sub(a, b)
}

fn tracked_fp_mul(a: u64, b: u64, cost: &mut Cost) -> u64 {
    cost.native_ops += 1;
    fp_mul(a, b)
}

fn tracked_fp_inv(a: u64, cost: &mut Cost) -> Option<u64> {
    cost.native_ops += 1;
    fp_inv(a)
}

fn tracked_fp_sqrt(a: u64, cost: &mut Cost) -> Option<u64> {
    cost.native_ops += 1;
    fp_sqrt(a)
}

fn r_add(a: u64, b: u64, cost: &mut Cost) -> u64 {
    cost.native_ops += 1;
    (a + b) % R
}

fn r_sub(a: u64, b: u64, cost: &mut Cost) -> u64 {
    cost.native_ops += 1;
    if a >= b {
        a - b
    } else {
        a + R - b
    }
}

fn r_mul(a: u64, b: u64, cost: &mut Cost) -> u64 {
    cost.native_ops += 1;
    (a * b) % R
}

fn r_inv(a: u64, cost: &mut Cost) -> Option<u64> {
    cost.native_ops += 1;
    if a == 0 {
        None
    } else {
        let mut base = a;
        let mut e = R - 2;
        let mut out = 1;
        while e != 0 {
            if e & 1 != 0 {
                out = (out * base) % R;
            }
            base = (base * base) % R;
            e >>= 1;
        }
        Some(out)
    }
}

// ---------------------------------------------------------------------------
// S3 predicate, implicit extraction, and source recovery
// ---------------------------------------------------------------------------

#[derive(Clone, Copy, Debug, Default)]
pub struct Counters {
    pub membership_calls: u64,
    pub extraction_s3_calls: u64,
    pub extraction_root_lifts: u64,
    pub source_recovery_calls: u64,
    pub source_candidate_checks: u64,
    pub ambiguous_sources: u64,
    pub relation_queries: u64,
    pub failed_queries: u64,
    pub signed_candidates: u64,
    pub zero_relations: u64,
    pub unusable_beta_zero: u64,
    pub rho_steps: u64,
    pub rho_restarts: u64,
    pub rho_fruitless_collisions: u64,
    pub rho_identity_exits: u64,
    pub rho_canonicalizations: u64,
    pub rho_collision_checks: u64,
}

#[derive(Clone, Copy, Debug)]
pub struct LabelledPoint {
    pub point: Point,
    pub a: u64,
    pub b: u64,
}

#[derive(Clone, Copy, Debug)]
pub struct ExtractionBudget {
    pub max_s3_calls: u64,
    pub max_base_entries: usize,
    pub max_group_adds: u64,
    pub max_native_ops: u64,
}

impl Default for ExtractionBudget {
    fn default() -> Self {
        Self {
            max_s3_calls: 4,
            max_base_entries: 8,
            max_group_adds: 128,
            max_native_ops: 8192,
        }
    }
}

#[derive(Clone, Debug)]
pub struct ExtractionFailure {
    pub message: String,
    pub cost: Cost,
    pub counters: Counters,
    pub base_size: usize,
}

fn s3_quadratic(x: u64, z: u64, cost: &mut Cost) -> (u64, u64, u64) {
    let xz = tracked_fp_mul(x, z, cost);
    let x_plus_z = tracked_fp_add(x, z, cost);
    let x_minus_z = tracked_fp_sub(x, z, cost);
    let a2 = tracked_fp_mul(x_minus_z, x_minus_z, cost);
    let xz_plus_a = tracked_fp_add(xz, CURVE_A, cost);
    let left = tracked_fp_mul(x_plus_z, xz_plus_a, cost);
    let two_b = tracked_fp_add(CURVE_B, CURVE_B, cost);
    let bracket = tracked_fp_add(left, two_b, cost);
    let b1 = tracked_fp_sub(0, tracked_fp_add(bracket, bracket, cost), cost);
    let xz_minus_a = tracked_fp_sub(xz, CURVE_A, cost);
    let c_left = tracked_fp_mul(xz_minus_a, xz_minus_a, cost);
    let four_b = tracked_fp_add(two_b, two_b, cost);
    let c_right = tracked_fp_mul(four_b, x_plus_z, cost);
    let c0 = tracked_fp_sub(c_left, c_right, cost);
    (a2, b1, c0)
}

fn s3_eval(x: u64, z: u64, u: u64, cost: &mut Cost) -> u64 {
    let (a2, b1, c0) = s3_quadratic(x, z, cost);
    let u2 = tracked_fp_mul(u, u, cost);
    let left = tracked_fp_mul(a2, u2, cost);
    let middle = tracked_fp_mul(b1, u, cost);
    tracked_fp_add(tracked_fp_add(left, middle, cost), c0, cost)
}

fn s3_roots(x: u64, z: u64, cost: &mut Cost) -> Result<Vec<u64>, String> {
    let (a2, b1, c0) = s3_quadratic(x, z, cost);
    if a2 == 0 {
        if b1 == 0 {
            if c0 == 0 {
                return Err("S3 predicate is identically zero on a degenerate branch".into());
            }
            return Ok(Vec::new());
        }
        let inv = tracked_fp_inv(b1, cost).ok_or("zero linear S3 denominator")?;
        let root = tracked_fp_mul(tracked_fp_sub(0, c0, cost), inv, cost);
        return Ok(vec![root]);
    }
    let b2 = tracked_fp_mul(b1, b1, cost);
    let four_a = tracked_fp_add(
        tracked_fp_add(a2, a2, cost),
        tracked_fp_add(a2, a2, cost),
        cost,
    );
    let four_ac = tracked_fp_mul(four_a, c0, cost);
    let disc = tracked_fp_sub(b2, four_ac, cost);
    let sqrt = tracked_fp_sqrt(disc, cost).ok_or("S3 discriminant has no rational square root")?;
    let two_a = tracked_fp_add(a2, a2, cost);
    let inv = tracked_fp_inv(two_a, cost).ok_or("zero quadratic S3 denominator")?;
    let minus_b = tracked_fp_sub(0, b1, cost);
    let root0 = tracked_fp_mul(tracked_fp_add(minus_b, sqrt, cost), inv, cost);
    let root1 = tracked_fp_mul(tracked_fp_sub(minus_b, sqrt, cost), inv, cost);
    if root0 == root1 {
        Ok(vec![root0])
    } else {
        Ok(vec![root0, root1])
    }
}

fn lift_x(x: u64, cost: &mut Cost) -> Result<Point, String> {
    let x2 = tracked_fp_mul(x, x, cost);
    let x3 = tracked_fp_mul(x2, x, cost);
    let ax = tracked_fp_mul(CURVE_A, x, cost);
    let rhs = tracked_fp_add(tracked_fp_add(x3, ax, cost), CURVE_B, cost);
    let y = tracked_fp_sqrt(rhs, cost).ok_or("S3 root does not lift to the public curve")?;
    let canonical_y = if y > P - y { P - y } else { y };
    Ok(Point::Affine { x, y: canonical_y })
}

fn recover_source(
    q: Point,
    anchor: Point,
    anchor_a: u64,
    point: Point,
    cost: &mut Cost,
    counters: &mut Counters,
) -> Result<LabelledPoint, String> {
    counters.source_recovery_calls += 1;
    for epsilon in [1i8, -1i8] {
        for delta in [1i8, -1i8] {
            counters.source_candidate_checks += 1;
            let eq = if epsilon == 1 { q } else { point_neg(q) };
            let da = if delta == 1 {
                anchor
            } else {
                point_neg(anchor)
            };
            let candidate = point_add_counted(eq, da, cost);
            if candidate == point {
                return Ok(LabelledPoint {
                    point,
                    a: if delta == 1 { anchor_a } else { R - anchor_a },
                    b: if epsilon == 1 { 1 } else { R - 1 },
                });
            }
        }
    }
    Err("extracted point has no public signed source".into())
}

fn check_extraction_budget(
    entries: usize,
    cost: Cost,
    counters: Counters,
    budget: ExtractionBudget,
) -> Result<(), String> {
    if counters.extraction_s3_calls > budget.max_s3_calls
        || entries > budget.max_base_entries
        || cost.group_adds > budget.max_group_adds
        || cost.native_ops > budget.max_native_ops
    {
        return Err("KILLED_EXTRACTION_BUDGET".into());
    }
    Ok(())
}

pub fn extract_implicit_base(
    q: Point,
    anchors: &[LabelledPoint; ANCHOR_COUNT],
    budget: ExtractionBudget,
) -> Result<(Vec<LabelledPoint>, Cost, Counters), Box<ExtractionFailure>> {
    let mut cost = Cost::default();
    let mut counters = Counters::default();
    let mut entries: BTreeMap<u64, LabelledPoint> = BTreeMap::new();
    let result = (|| -> Result<(), String> {
        let (qx, _) = q.xy().ok_or("target must be nonidentity")?;
        for anchor in anchors {
            let (ax, _) = anchor.point.xy().ok_or("anchor must be nonidentity")?;
            counters.membership_calls += 1;
            counters.extraction_s3_calls += 1;
            let roots = s3_roots(qx, ax, &mut cost)?;
            for x in roots {
                counters.extraction_root_lifts += 1;
                let point = lift_x(x, &mut cost)?;
                let labelled =
                    recover_source(q, anchor.point, anchor.a, point, &mut cost, &mut counters)?;
                if let std::collections::btree_map::Entry::Vacant(slot) = entries.entry(x) {
                    slot.insert(labelled);
                } else {
                    counters.ambiguous_sources += 1;
                }
            }
            check_extraction_budget(entries.len(), cost, counters, budget)?;
        }
        Ok(())
    })();
    match result {
        Ok(()) => Ok((entries.into_values().collect(), cost, counters)),
        Err(message) => Err(Box::new(ExtractionFailure {
            message,
            cost,
            counters,
            base_size: entries.len(),
        })),
    }
}

pub fn public_membership(
    q: Point,
    anchors: &[LabelledPoint; ANCHOR_COUNT],
    candidate: Point,
) -> Result<(Option<LabelledPoint>, Cost, Counters), String> {
    if candidate == Point::Infinity || !on_curve(candidate) {
        return Err("membership candidate is not a nonidentity public curve point".into());
    }
    let mut cost = Cost::default();
    let mut counters = Counters::default();
    let (qx, _) = q.xy().ok_or("target must be nonidentity")?;
    let (rx, _) = candidate.xy().expect("nonidentity");
    for anchor in anchors {
        let (ax, _) = anchor.point.xy().ok_or("anchor must be nonidentity")?;
        counters.membership_calls += 1;
        if s3_eval(qx, ax, rx, &mut cost) == 0 {
            let labelled = recover_source(
                q,
                anchor.point,
                anchor.a,
                candidate,
                &mut cost,
                &mut counters,
            )?;
            return Ok((Some(labelled), cost, counters));
        }
    }
    Ok((None, cost, counters))
}

pub fn base_digest(entries: &[LabelledPoint]) -> String {
    let mut bytes = Vec::new();
    for entry in entries {
        let (x, y) = entry.point.xy().expect("base entries are affine");
        bytes.extend_from_slice(&x.to_be_bytes());
        bytes.extend_from_slice(&y.to_be_bytes());
    }
    hex(&sha256(&bytes))
}

// ---------------------------------------------------------------------------
// Relation search and recovery
// ---------------------------------------------------------------------------

#[derive(Clone, Copy, Debug)]
struct Relation {
    a: u64,
    b: u64,
}

fn search_relations(
    entries: &[LabelledPoint],
    aps_partitioned: bool,
    cap: u64,
    cost: &mut Cost,
    counters: &mut Counters,
) -> Option<Relation> {
    let mut triples = Vec::new();
    if aps_partitioned {
        for i in 0..APS_LIST_SIZE {
            for j in APS_LIST_SIZE..2 * APS_LIST_SIZE {
                for k in 2 * APS_LIST_SIZE..3 * APS_LIST_SIZE {
                    triples.push([i, j, k]);
                }
            }
        }
    } else {
        for i in 0..entries.len() {
            for j in i + 1..entries.len() {
                for k in j + 1..entries.len() {
                    triples.push([i, j, k]);
                }
            }
        }
    }
    for [i, j, k] in triples {
        if counters.relation_queries >= cap {
            break;
        }
        counters.relation_queries += 1;
        let p0 = entries[i];
        let p1 = entries[j];
        let p2 = entries[k];
        let x0 = p0.point.x().expect("affine");
        let x1 = p1.point.x().expect("affine");
        let x2 = p2.point.x().expect("affine");
        if s3_eval(x0, x1, x2, cost) != 0 {
            counters.failed_queries += 1;
            continue;
        }
        for (s1, s2) in [(1i8, 1i8), (1i8, -1i8), (-1i8, 1i8), (-1i8, -1i8)] {
            counters.signed_candidates += 1;
            let q1 = if s1 == 1 {
                p1.point
            } else {
                point_neg(p1.point)
            };
            let q2 = if s2 == 1 {
                p2.point
            } else {
                point_neg(p2.point)
            };
            let sum = point_add_counted(point_add_counted(p0.point, q1, cost), q2, cost);
            let a01 = if s1 == 1 { p1.a } else { r_sub(0, p1.a, cost) };
            let a = r_add(p0.a, a01, cost);
            let a = if s2 == 1 {
                r_add(a, p2.a, cost)
            } else {
                r_sub(a, p2.a, cost)
            };
            let b01 = if s1 == 1 { p1.b } else { r_sub(0, p1.b, cost) };
            let b = r_add(p0.b, b01, cost);
            let b = if s2 == 1 {
                r_add(b, p2.b, cost)
            } else {
                r_sub(b, p2.b, cost)
            };
            if sum == Point::Infinity {
                counters.zero_relations += 1;
                if b == 0 {
                    counters.unusable_beta_zero += 1;
                    continue;
                }
                return Some(Relation { a, b });
            }
        }
        counters.failed_queries += 1;
    }
    None
}

fn recover_relation(relation: Relation, cost: &mut Cost) -> Result<u64, String> {
    let inv = r_inv(relation.b, cost).ok_or("relation target coefficient is not invertible")?;
    let numerator = r_sub(0, relation.a, cost);
    Ok(r_mul(numerator, inv, cost))
}

// ---------------------------------------------------------------------------
// Solver records and candidate/APS arms
// ---------------------------------------------------------------------------

#[derive(Clone, Debug)]
pub struct TargetRecord {
    pub arm: String,
    pub target_index: u64,
    pub q: Point,
    pub status: String,
    pub recovered: Option<u64>,
    pub evaluator_match: bool,
    pub base_size: usize,
    pub base_digest: Option<String>,
    pub phases: [Cost; 5],
    pub counters: Counters,
    pub error: Option<String>,
}

impl TargetRecord {
    fn new(arm: &str, q: Point) -> Self {
        Self {
            arm: arm.into(),
            target_index: 0,
            q,
            status: "not_run".into(),
            recovered: None,
            evaluator_match: false,
            base_size: 0,
            base_digest: None,
            phases: [Cost::default(); 5],
            counters: Counters::default(),
            error: None,
        }
    }

    fn total_cost(&self) -> Cost {
        let mut total = Cost::default();
        for phase in self.phases {
            total.add(phase);
        }
        total
    }
}

fn finish_record(mut record: TargetRecord, relation: Option<Relation>, q: Point) -> TargetRecord {
    if let Some(relation) = relation {
        match recover_relation(relation, &mut record.phases[3]) {
            Ok(k) => {
                record.recovered = Some(k);
                let check = scalar_mul_counted(G, k, &mut record.phases[4]);
                if check == q {
                    record.status = "recovered".into();
                } else {
                    record.status = "wrong_group_replay".into();
                    record.error = Some("recovered scalar failed [k]G=Q".into());
                }
            }
            Err(error) => {
                record.status = "recovery_failed".into();
                record.error = Some(error);
            }
        }
    } else {
        record.status = "query_budget_exhausted".into();
    }
    record
}

pub fn solve_candidate(q: Point, anchor_labels: [u64; ANCHOR_COUNT]) -> TargetRecord {
    let mut record = TargetRecord::new("candidate", q);
    let mut anchors: Vec<LabelledPoint> = Vec::with_capacity(ANCHOR_COUNT);
    for a in anchor_labels {
        let point = scalar_mul_counted(G, a, &mut record.phases[0]);
        anchors.push(LabelledPoint { point, a, b: 0 });
    }
    let anchors: [LabelledPoint; ANCHOR_COUNT] = anchors.try_into().expect("four anchors");
    match extract_implicit_base(q, &anchors, ExtractionBudget::default()) {
        Ok((entries, extraction_cost, extraction_counters)) => {
            record.phases[1] = extraction_cost;
            record.counters = extraction_counters;
            record.base_size = entries.len();
            record.base_digest = Some(base_digest(&entries));
            let relation = search_relations(
                &entries,
                false,
                CANDIDATE_QUERY_CAP,
                &mut record.phases[2],
                &mut record.counters,
            );
            finish_record(record, relation, q)
        }
        Err(error) => {
            record.phases[1] = error.cost;
            record.counters = error.counters;
            record.base_size = error.base_size;
            record.status = if error.message == "KILLED_EXTRACTION_BUDGET" {
                "killed_extraction_budget".into()
            } else {
                "extraction_failed".into()
            };
            record.error = Some(error.message);
            record
        }
    }
}

fn canonicalize_labelled(mut labelled: LabelledPoint, cost: &mut Cost) -> LabelledPoint {
    if let Point::Affine { y, .. } = labelled.point {
        cost.native_ops += 1;
        if y > P - y {
            labelled.point = point_neg(labelled.point);
            labelled.a = r_sub(0, labelled.a, cost);
            labelled.b = r_sub(0, labelled.b, cost);
        }
    }
    labelled
}

pub fn solve_aps(q: Point, seed: u64) -> TargetRecord {
    let mut record = TargetRecord::new("aps", q);
    let mut rng = SplitMix64::new(seed);
    let mut entries: Vec<LabelledPoint> = Vec::with_capacity(3 * APS_LIST_SIZE);
    let mut abscissae = std::collections::BTreeSet::new();
    let mut setup_failed = None;
    'lists: for _list in 0..3 {
        let before = entries.len();
        let mut draws = 0;
        while entries.len() < before + APS_LIST_SIZE {
            draws += 1;
            if draws > 256 {
                setup_failed = Some("APS 256-draw source cap exhausted".to_string());
                break 'lists;
            }
            let a = rng.next_u64() % R;
            let b = rng.next_u64() % R;
            if a == 0 && b == 0 {
                continue;
            }
            let point = combine_counted(a, G, b, q, &mut record.phases[0]);
            if point == Point::Infinity {
                continue;
            }
            let labelled =
                canonicalize_labelled(LabelledPoint { point, a, b }, &mut record.phases[0]);
            if abscissae.insert(labelled.point.x().expect("affine")) {
                entries.push(labelled);
            }
        }
    }
    if let Some(error) = setup_failed {
        record.status = "setup_failed".into();
        record.error = Some(error);
        record.base_size = entries.len();
        return record;
    }
    record.base_size = entries.len();
    record.base_digest = Some(base_digest(&entries));
    let relation = search_relations(
        &entries,
        true,
        APS_QUERY_CAP,
        &mut record.phases[2],
        &mut record.counters,
    );
    finish_record(record, relation, q)
}

// ---------------------------------------------------------------------------
// Same-target negation-map rho control
// ---------------------------------------------------------------------------

#[derive(Clone, Copy, Debug)]
struct RhoState {
    point: Point,
    a: u64,
    b: u64,
}

fn rho_step(
    state: RhoState,
    jumps: &[RhoState; 4],
    cost: &mut Cost,
    counters: &mut Counters,
) -> Option<RhoState> {
    let (x, y) = state.point.xy()?;
    let index = ((x + y) % 4) as usize;
    let jump = jumps[index];
    let point = point_add_counted(state.point, jump.point, cost);
    let a = r_add(state.a, jump.a, cost);
    let b = r_add(state.b, jump.b, cost);
    counters.rho_steps += 1;
    let mut out = RhoState { point, a, b };
    if let Point::Affine { y, .. } = out.point {
        counters.rho_canonicalizations += 1;
        cost.native_ops += 1;
        if y > P - y {
            out.point = point_neg(out.point);
            out.a = r_sub(0, out.a, cost);
            out.b = r_sub(0, out.b, cost);
        }
    }
    Some(out)
}

pub fn solve_rho(q: Point, attempt_seeds: [u64; RHO_ATTEMPTS]) -> TargetRecord {
    let mut record = TargetRecord::new("rho", q);
    for (attempt, seed) in attempt_seeds.into_iter().enumerate() {
        if attempt != 0 {
            record.counters.rho_restarts += 1;
        }
        let mut rng = SplitMix64::new(seed);
        let mut jumps_vec = Vec::with_capacity(4);
        for _ in 0..4 {
            let (u, v) = loop {
                let u = rng.next_u64() % R;
                let v = rng.next_u64() % R;
                if u != 0 || v != 0 {
                    break (u, v);
                }
            };
            let point = combine_counted(u, G, v, q, &mut record.phases[0]);
            if point == Point::Infinity {
                continue;
            }
            jumps_vec.push(RhoState { point, a: u, b: v });
        }
        if jumps_vec.len() != 4 {
            continue;
        }
        let jumps: [RhoState; 4] = jumps_vec.try_into().expect("four jumps");
        let (a0, b0) = loop {
            let a = rng.next_u64() % R;
            let b = rng.next_u64() % R;
            if a != 0 || b != 0 {
                break (a, b);
            }
        };
        let start_point = combine_counted(a0, G, b0, q, &mut record.phases[0]);
        if start_point == Point::Infinity {
            continue;
        }
        let start = canonicalize_labelled(
            LabelledPoint {
                point: start_point,
                a: a0,
                b: b0,
            },
            &mut record.phases[0],
        );
        let start = RhoState {
            point: start.point,
            a: start.a,
            b: start.b,
        };
        let mut tortoise = start;
        let mut hare = start;
        let mut collision = None;
        for _ in 0..RHO_STEP_CAP {
            let Some(next) = rho_step(
                tortoise,
                &jumps,
                &mut record.phases[2],
                &mut record.counters,
            ) else {
                record.counters.rho_identity_exits += 1;
                break;
            };
            tortoise = next;
            if tortoise.point == Point::Infinity {
                record.counters.rho_identity_exits += 1;
                break;
            }
            let Some(next) = rho_step(hare, &jumps, &mut record.phases[2], &mut record.counters)
            else {
                record.counters.rho_identity_exits += 1;
                break;
            };
            hare = next;
            if hare.point == Point::Infinity {
                record.counters.rho_identity_exits += 1;
                break;
            }
            let Some(next) = rho_step(hare, &jumps, &mut record.phases[2], &mut record.counters)
            else {
                record.counters.rho_identity_exits += 1;
                break;
            };
            hare = next;
            if hare.point == Point::Infinity {
                record.counters.rho_identity_exits += 1;
                break;
            }
            record.counters.rho_collision_checks += 1;
            record.phases[2].native_ops += 1;
            if tortoise.point == hare.point {
                collision = Some((tortoise, hare));
                break;
            }
        }
        if let Some((tortoise, hare)) = collision {
            let denominator = r_sub(tortoise.b, hare.b, &mut record.phases[3]);
            if denominator == 0 {
                record.counters.rho_fruitless_collisions += 1;
                continue;
            }
            if let Some(inv) = r_inv(denominator, &mut record.phases[3]) {
                let numerator = r_sub(hare.a, tortoise.a, &mut record.phases[3]);
                let k = r_mul(numerator, inv, &mut record.phases[3]);
                record.recovered = Some(k);
                let check = scalar_mul_counted(G, k, &mut record.phases[4]);
                if check == q {
                    record.status = "recovered".into();
                    return record;
                }
                record.error = Some("rho scalar failed [k]G=Q".into());
                record.status = "wrong_group_replay".into();
                return record;
            }
        }
    }
    if record.status == "not_run" {
        record.status = "rho_attempts_exhausted".into();
    }
    record
}

// ---------------------------------------------------------------------------
// Evaluator, aggregate accounting, and reports
// ---------------------------------------------------------------------------

#[derive(Clone, Debug)]
pub struct ArmSummary {
    pub arm: String,
    pub recovered: u64,
    pub wrong: u64,
    pub total: Cost,
    pub expected: [f64; 3],
    pub ratio_to_rho: [f64; 3],
}

fn summarize_arm(arm: &str, records: &[TargetRecord], rho_mean: [f64; 3]) -> ArmSummary {
    let mut total = Cost::default();
    let mut recovered = 0;
    let mut wrong = 0;
    for record in records.iter().filter(|r| r.arm == arm) {
        total.add(record.total_cost());
        if record.status == "recovered" && record.evaluator_match {
            recovered += 1;
        }
        if record.recovered.is_some() && !record.evaluator_match {
            wrong += 1;
        }
    }
    let weights = [(0, 1), (1, 10), (1, 1)];
    let mut expected = [f64::INFINITY; 3];
    let mut ratio = [f64::INFINITY; 3];
    for (i, (wn, wd)) in weights.into_iter().enumerate() {
        if recovered != 0 {
            expected[i] = total.work(wn, wd) / recovered as f64;
            ratio[i] = expected[i] / rho_mean[i];
        }
    }
    ArmSummary {
        arm: arm.into(),
        recovered,
        wrong,
        total,
        expected,
        ratio_to_rho: ratio,
    }
}

pub struct Panel {
    pub freeze_sha256: String,
    pub protocol_sha256: String,
    pub seed_manifest_sha256: String,
    pub records: Vec<TargetRecord>,
    pub summaries: Vec<ArmSummary>,
    pub rho_mean: [f64; 3],
    pub candidate_kill: Option<String>,
    pub distinct_candidate_bases: usize,
    pub controls: Vec<(String, bool)>,
}

fn public_anchors(labels: [u64; ANCHOR_COUNT]) -> [LabelledPoint; ANCHOR_COUNT] {
    labels.map(|a| LabelledPoint {
        point: scalar_mul_raw(G, a),
        a,
        b: 0,
    })
}

pub fn deterministic_controls() -> Vec<(String, bool)> {
    let mut controls = Vec::new();
    let mut points = vec![Point::Infinity];
    for x in 0..P {
        for y in 0..P {
            let point = Point::Affine { x, y };
            if on_curve(point) {
                points.push(point);
            }
        }
    }
    controls.push((
        "exhaustive_curve_order_107".into(),
        points.len() == R as usize,
    ));
    controls.push((
        "generator_order_107".into(),
        scalar_mul_raw(G, R) == Point::Infinity,
    ));
    controls.push((
        "generator_nonidentity_prefix".into(),
        (1..R).all(|k| scalar_mul_raw(G, k) != Point::Infinity),
    ));
    let anchors = public_anchors([1, 2, 3, 4]);
    let q0 = G;
    let q1 = scalar_mul_raw(G, 2);
    let base0 = extract_implicit_base(q0, &anchors, ExtractionBudget::default());
    let base1 = extract_implicit_base(q1, &anchors, ExtractionBudget::default());
    controls.push((
        "control_targets_extract".into(),
        base0.is_ok() && base1.is_ok(),
    ));
    if let (Ok((entries0, _, _)), Ok((entries1, _, _))) = (&base0, &base1) {
        controls.push((
            "target_changes_base_digest".into(),
            base_digest(entries0) != base_digest(entries1),
        ));
    }
    let mut exhaustive_membership = true;
    let mut negative_found = false;
    if let Ok((entries, _, _)) = &base0 {
        let expected: std::collections::BTreeSet<u64> =
            entries.iter().map(|e| e.point.x().unwrap()).collect();
        for candidate in points.iter().skip(1) {
            let (member, _, _) =
                public_membership(q0, &anchors, *candidate).expect("control membership evaluates");
            let expected_hit = expected.contains(&candidate.x().unwrap());
            exhaustive_membership &= member.is_some() == expected_hit;
            negative_found |= member.is_none();
            if let Some(labelled) = member {
                let reconstructed = point_add_raw(
                    scalar_mul_raw(G, labelled.a),
                    scalar_mul_raw(q0, labelled.b),
                );
                exhaustive_membership &= reconstructed == *candidate;
            }
        }
    } else {
        exhaustive_membership = false;
    }
    controls.push((
        "public_membership_matches_signed_enumeration".into(),
        exhaustive_membership,
    ));
    controls.push(("negative_membership_control_found".into(), negative_found));
    let zero_budget = ExtractionBudget {
        max_s3_calls: 0,
        ..ExtractionBudget::default()
    };
    let kill = extract_implicit_base(q0, &anchors, zero_budget).err();
    controls.push((
        "extraction_budget_kill_control".into(),
        kill.as_ref().map(|error| error.message.as_str()) == Some("KILLED_EXTRACTION_BUDGET"),
    ));
    controls.push((
        "extraction_kill_retains_partial_cost".into(),
        kill.as_ref()
            .map(|error| error.counters.extraction_s3_calls == 1 && error.cost.native_ops != 0)
            .unwrap_or(false),
    ));
    controls
}

pub fn execute_panel(root: &Path, freeze_path: &Path) -> Result<Panel, String> {
    let freeze_sha256 = verify_freeze(root, freeze_path)?;
    let protocol_sha256 = hex(&sha256(
        &fs::read(root.join("PROTOCOL.md")).map_err(|e| e.to_string())?,
    ));
    let seed_manifest_sha256 = hex(&sha256(
        &fs::read(root.join("seed-manifest.json")).map_err(|e| e.to_string())?,
    ));
    let anchor_seed = derive_seed("tdib/anchors/v1", 0, 0);
    let mut anchor_rng = SplitMix64::new(anchor_seed);
    let mut labels = [0u64; ANCHOR_COUNT];
    let mut used = std::collections::BTreeSet::new();
    for label in &mut labels {
        *label = loop {
            let a = 1 + anchor_rng.next_u64() % (R - 1);
            if used.insert(a) {
                break a;
            }
        };
    }
    let controls = deterministic_controls();
    if controls.iter().any(|(_, pass)| !pass) {
        return Err("deterministic control failed before seeded panel".into());
    }
    let mut records = Vec::new();
    let mut extraction_killed = false;
    for target in 1..=TARGET_COUNT {
        let q = scalar_mul_raw(G, target); // evaluator-only known-answer construction
        if !extraction_killed {
            let mut record = solve_candidate(q, labels);
            record.target_index = target;
            record.evaluator_match = record.recovered == Some(target);
            extraction_killed = record.status == "killed_extraction_budget";
            records.push(record);
        } else {
            let mut record = TargetRecord::new("candidate", q);
            record.target_index = target;
            record.status = "not_run_candidate_kill".into();
            records.push(record);
        }
        let mut aps = solve_aps(q, derive_seed("tdib/aps/v1", target as u16, 0));
        aps.target_index = target;
        aps.evaluator_match = aps.recovered == Some(target);
        records.push(aps);
        let seeds =
            std::array::from_fn(|attempt| derive_seed("tdib/rho/v1", target as u16, attempt as u8));
        let mut rho = solve_rho(q, seeds);
        rho.target_index = target;
        rho.evaluator_match = rho.recovered == Some(target);
        records.push(rho);
    }
    let rho_total =
        records
            .iter()
            .filter(|r| r.arm == "rho")
            .fold(Cost::default(), |mut total, record| {
                total.add(record.total_cost());
                total
            });
    let weights = [(0, 1), (1, 10), (1, 1)];
    let rho_mean = weights.map(|(wn, wd)| rho_total.work(wn, wd) / TARGET_COUNT as f64);
    let summaries = vec![
        summarize_arm("candidate", &records, rho_mean),
        summarize_arm("aps", &records, rho_mean),
        summarize_arm("rho", &records, rho_mean),
    ];
    let candidate_kill = if extraction_killed {
        Some("killed_extraction_budget".into())
    } else if summaries[0].recovered == 0 || summaries[0].ratio_to_rho[0] > 1.0 {
        Some("killed_coverage_expected_work_exceeds_rho".into())
    } else {
        None
    };
    let distinct_candidate_bases = records
        .iter()
        .filter(|r| r.arm == "candidate")
        .filter_map(|r| r.base_digest.as_ref())
        .collect::<std::collections::BTreeSet<_>>()
        .len();
    Ok(Panel {
        freeze_sha256,
        protocol_sha256,
        seed_manifest_sha256,
        records,
        summaries,
        rho_mean,
        candidate_kill,
        distinct_candidate_bases,
        controls,
    })
}

fn point_json(point: Point) -> String {
    match point {
        Point::Infinity => "null".into(),
        Point::Affine { x, y } => format!("{{\"x\":{x},\"y\":{y}}}"),
    }
}

fn cost_json(cost: Cost) -> String {
    format!(
        "{{\"group_adds\":{},\"native_ops\":{}}}",
        cost.group_adds, cost.native_ops
    )
}

fn counters_json(c: Counters) -> String {
    format!(
        "{{\"membership_calls\":{},\"extraction_s3_calls\":{},\"extraction_root_lifts\":{},\"source_recovery_calls\":{},\"source_candidate_checks\":{},\"ambiguous_sources\":{},\"relation_queries\":{},\"failed_queries\":{},\"signed_candidates\":{},\"zero_relations\":{},\"unusable_beta_zero\":{},\"rho_steps\":{},\"rho_restarts\":{},\"rho_fruitless_collisions\":{},\"rho_identity_exits\":{},\"rho_canonicalizations\":{},\"rho_collision_checks\":{}}}",
        c.membership_calls,
        c.extraction_s3_calls,
        c.extraction_root_lifts,
        c.source_recovery_calls,
        c.source_candidate_checks,
        c.ambiguous_sources,
        c.relation_queries,
        c.failed_queries,
        c.signed_candidates,
        c.zero_relations,
        c.unusable_beta_zero,
        c.rho_steps,
        c.rho_restarts,
        c.rho_fruitless_collisions,
        c.rho_identity_exits,
        c.rho_canonicalizations,
        c.rho_collision_checks
    )
}

fn finite_or_null(value: f64) -> String {
    if value.is_finite() {
        format!("{value:.12}")
    } else {
        "null".into()
    }
}

pub fn panel_json(panel: &Panel) -> String {
    let mut out = String::new();
    out.push_str("{\n  \"schema\": \"tdib-results/v1\",\n");
    writeln!(out, "  \"study_id\": \"{STUDY_ID}\",").unwrap();
    writeln!(out, "  \"freeze_sha256\": \"{}\",", panel.freeze_sha256).unwrap();
    writeln!(out, "  \"protocol_sha256\": \"{}\",", panel.protocol_sha256).unwrap();
    writeln!(
        out,
        "  \"seed_manifest_sha256\": \"{}\",",
        panel.seed_manifest_sha256
    )
    .unwrap();
    out.push_str("  \"curve\": {\"icv1_slug\":\"icv1-fp7-tm5-7bc8be1d\",\"ec1_alias\":\"EC1P7Cfphf080843839af\",\"p\":101,\"a\":3,\"b\":17,\"r\":107,\"generator\":{\"x\":0,\"y\":44}},\n");
    out.push_str("  \"timing\": {\"recorded\":false,\"reason\":\"counted-operation deterministic toy only\"},\n");
    out.push_str("  \"controls\": [");
    for (i, (name, pass)) in panel.controls.iter().enumerate() {
        if i != 0 {
            out.push(',');
        }
        write!(out, "{{\"name\":\"{name}\",\"pass\":{pass}}}").unwrap();
    }
    out.push_str("],\n");
    writeln!(
        out,
        "  \"distinct_candidate_base_digests\": {},",
        panel.distinct_candidate_bases
    )
    .unwrap();
    match &panel.candidate_kill {
        Some(kill) => writeln!(out, "  \"candidate_kill\": \"{kill}\",").unwrap(),
        None => out.push_str("  \"candidate_kill\": null,\n"),
    }
    out.push_str("  \"records\": [\n");
    for (index, record) in panel.records.iter().enumerate() {
        out.push_str("    {");
        write!(
            out,
            "\"arm\":\"{}\",\"target_index\":{},\"q\":{},\"status\":\"{}\",",
            record.arm,
            record.target_index,
            point_json(record.q),
            record.status
        )
        .unwrap();
        match record.recovered {
            Some(k) => write!(out, "\"recovered\":{k},").unwrap(),
            None => out.push_str("\"recovered\":null,"),
        }
        write!(
            out,
            "\"evaluator_match\":{},\"base_size\":{},",
            record.evaluator_match, record.base_size
        )
        .unwrap();
        match &record.base_digest {
            Some(digest) => write!(out, "\"base_digest\":\"{digest}\",").unwrap(),
            None => out.push_str("\"base_digest\":null,"),
        }
        out.push_str("\"phases\":{");
        for (i, name) in [
            "setup",
            "membership_extraction",
            "relation_search",
            "recovery",
            "verification",
        ]
        .iter()
        .enumerate()
        {
            if i != 0 {
                out.push(',');
            }
            write!(out, "\"{name}\":{}", cost_json(record.phases[i])).unwrap();
        }
        out.push_str("},");
        write!(out, "\"counters\":{}", counters_json(record.counters)).unwrap();
        if let Some(error) = &record.error {
            write!(out, ",\"error\":\"{}\"", error.replace('"', "'")).unwrap()
        }
        out.push('}');
        if index + 1 != panel.records.len() {
            out.push(',');
        }
        out.push('\n');
    }
    out.push_str("  ],\n  \"summaries\": [\n");
    for (index, summary) in panel.summaries.iter().enumerate() {
        writeln!(
            out,
            "    {{\"arm\":\"{}\",\"recovered\":{},\"coverage_numerator\":{},\"coverage_denominator\":106,\"wrong_recoveries\":{},\"total\":{},\"expected_work_per_recovery\":[{},{},{}],\"ratio_to_rho\":[{},{},{}]}}",
            summary.arm,
            summary.recovered,
            summary.recovered,
            summary.wrong,
            cost_json(summary.total),
            finite_or_null(summary.expected[0]),
            finite_or_null(summary.expected[1]),
            finite_or_null(summary.expected[2]),
            finite_or_null(summary.ratio_to_rho[0]),
            finite_or_null(summary.ratio_to_rho[1]),
            finite_or_null(summary.ratio_to_rho[2])
        )
        .unwrap();
        if index + 1 != panel.summaries.len() {
            out.push_str(",\n");
        } else {
            out.push('\n');
        }
    }
    out.push_str("  ],\n");
    writeln!(
        out,
        "  \"rho_mean_work\": [{},{},{}]",
        finite_or_null(panel.rho_mean[0]),
        finite_or_null(panel.rho_mean[1]),
        finite_or_null(panel.rho_mean[2])
    )
    .unwrap();
    out.push_str("}\n");
    out
}

pub fn panel_svg(panel: &Panel) -> String {
    let mut out = String::from(
        "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"1000\" height=\"620\" viewBox=\"0 0 1000 620\">\n",
    );
    out.push_str("<rect width=\"1000\" height=\"620\" fill=\"#f8fafc\"/>\n");
    out.push_str("<style>text{font-family:monospace;fill:#172033}.title{font-size:22px;font-weight:bold}.label{font-size:15px}.small{font-size:12px}.bar{fill:#2563eb}.rho{fill:#dc2626}</style>\n");
    out.push_str("<text x=\"40\" y=\"42\" class=\"title\">Target-dependent implicit base: exhaustive toy census</text>\n");
    out.push_str("<text x=\"40\" y=\"68\" class=\"small\">icv1-fp7-tm5-7bc8be1d | 106 public targets | counted operations, no wall timing</text>\n");
    out.push_str(
        "<text x=\"40\" y=\"110\" class=\"label\">Verified recoveries (coverage / 106)</text>\n",
    );
    for (i, summary) in panel.summaries.iter().enumerate() {
        let y = 145 + i * 55;
        let width = 600.0 * summary.recovered as f64 / 106.0;
        writeln!(
            out,
            "<text x=\"40\" y=\"{}\" class=\"label\">{}</text>",
            y + 15,
            summary.arm
        )
        .unwrap();
        writeln!(
            out,
            "<rect x=\"180\" y=\"{}\" width=\"{width:.2}\" height=\"24\" class=\"bar\"/>",
            y
        )
        .unwrap();
        writeln!(
            out,
            "<text x=\"800\" y=\"{}\" class=\"label\">{}/106</text>",
            y + 17,
            summary.recovered
        )
        .unwrap();
    }
    out.push_str("<text x=\"40\" y=\"340\" class=\"label\">Failure-charged expected work / matched rho (w=0)</text>\n");
    for (i, summary) in panel
        .summaries
        .iter()
        .filter(|s| s.arm != "rho")
        .enumerate()
    {
        let y = 380 + i * 70;
        let ratio = summary.ratio_to_rho[0];
        let width = if ratio.is_finite() {
            (ratio * 100.0).min(600.0)
        } else {
            600.0
        };
        writeln!(
            out,
            "<text x=\"40\" y=\"{}\" class=\"label\">{}</text>",
            y + 15,
            summary.arm
        )
        .unwrap();
        writeln!(
            out,
            "<rect x=\"180\" y=\"{}\" width=\"{width:.2}\" height=\"24\" class=\"rho\"/>",
            y
        )
        .unwrap();
        writeln!(
            out,
            "<text x=\"800\" y=\"{}\" class=\"label\">{}</text>",
            y + 17,
            finite_or_null(ratio)
        )
        .unwrap();
    }
    out.push_str("<line x1=\"280\" y1=\"360\" x2=\"280\" y2=\"510\" stroke=\"#111827\" stroke-dasharray=\"5 4\"/>\n");
    out.push_str("<text x=\"255\" y=\"530\" class=\"small\">rho parity</text>\n");
    let kill = panel
        .candidate_kill
        .as_deref()
        .unwrap_or("no candidate kill at w=0");
    writeln!(
        out,
        "<text x=\"40\" y=\"575\" class=\"label\">Verdict: {kill}</text>"
    )
    .unwrap();
    writeln!(out, "<text x=\"40\" y=\"600\" class=\"small\">Distinct candidate base digests: {} | Freeze SHA-256: {}</text>", panel.distinct_candidate_bases, panel.freeze_sha256).unwrap();
    out.push_str("</svg>\n");
    out
}

fn pdf_escape(text: &str) -> String {
    text.replace('\\', "\\\\")
        .replace('(', "\\(")
        .replace(')', "\\)")
}

fn pdf_text_stream(lines: &[String]) -> String {
    let mut out = String::from("BT /F1 10 Tf 48 756 Td 14 TL\n");
    for line in lines {
        writeln!(out, "({}) Tj T*", pdf_escape(line)).unwrap();
    }
    out.push_str("ET\n");
    out
}

pub fn panel_pdf(panel: &Panel) -> Vec<u8> {
    let mut lines = vec![
        "Target-dependent implicit labelled base - frozen toy result".to_string(),
        "Curve icv1-fp7-tm5-7bc8be1d; 106 exhaustive public targets.".to_string(),
        "Counted operations only; no wall-clock or general ECDLP claim.".to_string(),
        format!("Freeze SHA-256: {}", panel.freeze_sha256),
        format!(
            "Distinct candidate base digests: {}",
            panel.distinct_candidate_bases
        ),
        format!(
            "Candidate verdict: {}",
            panel.candidate_kill.as_deref().unwrap_or("no kill at w=0")
        ),
        String::new(),
        "arm | recovered | expected/rho at w=0, 0.1, 1".to_string(),
    ];
    for summary in &panel.summaries {
        lines.push(format!(
            "{} | {}/106 | {}, {}, {}",
            summary.arm,
            summary.recovered,
            finite_or_null(summary.ratio_to_rho[0]),
            finite_or_null(summary.ratio_to_rho[1]),
            finite_or_null(summary.ratio_to_rho[2])
        ));
    }
    lines.push(String::new());
    lines.push("Expected work includes setup, extraction, all failed queries,".into());
    lines.push("membership/source recovery, scalar recovery and verification.".into());
    lines.push("No relation or base is reused between targets.".into());
    lines.push("Raw records: results.json. Visual: RESULTS.svg.".into());
    let content1 = pdf_text_stream(&lines);
    let mut content2 = String::from("BT /F1 16 Tf 48 750 Td (Coverage and w=0 cost ratio) Tj ET\n");
    for (i, summary) in panel.summaries.iter().enumerate() {
        let y = 680 - i as i32 * 90;
        let width = 400.0 * summary.recovered as f64 / 106.0;
        writeln!(
            content2,
            "BT /F1 11 Tf 48 {} Td ({}) Tj ET",
            y + 5,
            summary.arm
        )
        .unwrap();
        writeln!(content2, "0.15 0.39 0.92 rg 150 {} {width:.2} 24 re f", y).unwrap();
        writeln!(
            content2,
            "BT /F1 11 Tf 570 {} Td ({}/106) Tj ET",
            y + 6,
            summary.recovered
        )
        .unwrap();
    }
    content2.push_str("0.86 0.15 0.15 rg\n");
    for (i, summary) in panel
        .summaries
        .iter()
        .filter(|s| s.arm != "rho")
        .enumerate()
    {
        let y = 390 - i as i32 * 90;
        let ratio = summary.ratio_to_rho[0];
        let width = if ratio.is_finite() {
            (ratio * 60.0).min(360.0)
        } else {
            360.0
        };
        writeln!(content2, "150 {} {width:.2} 24 re f", y).unwrap();
        writeln!(
            content2,
            "BT /F1 11 Tf 48 {} Td ({} / rho) Tj ET",
            y + 6,
            summary.arm
        )
        .unwrap();
        writeln!(
            content2,
            "BT /F1 11 Tf 530 {} Td ({}) Tj ET",
            y + 6,
            finite_or_null(ratio)
        )
        .unwrap();
    }
    content2.push_str("0.1 0.1 0.1 RG 210 330 m 210 500 l S\n");
    content2.push_str("BT /F1 10 Tf 180 315 Td (rho parity at w=0) Tj ET\n");

    let objects = [
        "<< /Type /Catalog /Pages 2 0 R >>".to_string(),
        "<< /Type /Pages /Kids [3 0 R 4 0 R] /Count 2 >>".to_string(),
        "<< /Type /Page /Parent 2 0 R /MediaBox [0 0 612 792] /Resources << /Font << /F1 5 0 R >> >> /Contents 6 0 R >>".to_string(),
        "<< /Type /Page /Parent 2 0 R /MediaBox [0 0 612 792] /Resources << /Font << /F1 5 0 R >> >> /Contents 7 0 R >>".to_string(),
        "<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>".to_string(),
        format!("<< /Length {} >>\nstream\n{}endstream", content1.len(), content1),
        format!("<< /Length {} >>\nstream\n{}endstream", content2.len(), content2),
    ];
    let mut pdf = String::from("%PDF-1.4\n%TDIB\n");
    let mut offsets = vec![0usize];
    for (i, object) in objects.iter().enumerate() {
        offsets.push(pdf.len());
        writeln!(pdf, "{} 0 obj\n{}\nendobj", i + 1, object).unwrap();
    }
    let xref = pdf.len();
    writeln!(pdf, "xref\n0 {}", objects.len() + 1).unwrap();
    pdf.push_str("0000000000 65535 f \n");
    for offset in offsets.iter().skip(1) {
        writeln!(pdf, "{offset:010} 00000 n ").unwrap();
    }
    writeln!(
        pdf,
        "trailer\n<< /Size {} /Root 1 0 R >>\nstartxref\n{}\n%%EOF",
        objects.len() + 1,
        xref
    )
    .unwrap();
    pdf.into_bytes()
}

pub fn write_new(path: &Path, bytes: &[u8]) -> Result<(), String> {
    use std::io::Write;
    if let Some(parent) = path.parent() {
        fs::create_dir_all(parent).map_err(|e| format!("create {}: {e}", parent.display()))?;
    }
    let mut file = fs::OpenOptions::new()
        .write(true)
        .create_new(true)
        .open(path)
        .map_err(|e| format!("create-new {}: {e}", path.display()))?;
    file.write_all(bytes)
        .map_err(|e| format!("write {}: {e}", path.display()))
}

pub fn study_file(root: &Path, relative: &str) -> PathBuf {
    root.join(relative)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn sha256_known_vectors() {
        assert_eq!(
            hex(&sha256(b"")),
            "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855"
        );
        assert_eq!(
            hex(&sha256(b"abc")),
            "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad"
        );
        assert_eq!(
            MASTER_SEED,
            hex(&sha256(
                b"isogeny-labs/crypto/target-dependent-implicit-base/2026-12-11/v1"
            ))
        );
    }

    #[test]
    fn square_roots_are_exact_for_every_field_element() {
        for a in 0..P {
            if let Some(root) = fp_sqrt(a) {
                assert_eq!(fp_mul(root, root), a, "root for {a}");
            } else {
                assert_eq!(fp_pow(a, (P - 1) / 2), P - 1, "nonresidue {a}");
            }
        }
    }

    #[test]
    fn curve_and_generator_match_registered_fixture() {
        let mut points = vec![Point::Infinity];
        for x in 0..P {
            for y in 0..P {
                let point = Point::Affine { x, y };
                if on_curve(point) {
                    points.push(point);
                }
            }
        }
        assert_eq!(points.len(), R as usize);
        assert_eq!(scalar_mul_raw(G, R), Point::Infinity);
        for k in 1..R {
            assert_ne!(scalar_mul_raw(G, k), Point::Infinity);
            assert!(on_curve(scalar_mul_raw(G, k)));
        }
    }

    #[test]
    fn s3_roots_equal_signed_group_sum_abscissae() {
        let scalars = [1, 2, 3, 5, 8, 13, 21, 53, 54, 105, 106];
        for a in scalars {
            for b in scalars {
                let p = scalar_mul_raw(G, a);
                let q = scalar_mul_raw(G, b);
                let (x, _) = p.xy().unwrap();
                let (z, _) = q.xy().unwrap();
                let mut cost = Cost::default();
                let actual: std::collections::BTreeSet<u64> =
                    s3_roots(x, z, &mut cost).unwrap().into_iter().collect();
                let expected: std::collections::BTreeSet<u64> =
                    [point_add_raw(p, q), point_add_raw(p, point_neg(q))]
                        .into_iter()
                        .filter_map(|point| point.x())
                        .collect();
                assert_eq!(actual, expected, "S3 roots for {a}, {b}");
            }
        }
    }

    #[test]
    fn deterministic_public_controls_pass() {
        let controls = deterministic_controls();
        for (name, pass) in &controls {
            assert!(pass, "control {name}");
        }
        assert!(controls.len() >= 7);
    }

    #[test]
    fn seed_manifest_is_complete_and_repeatable() {
        let first = seed_manifest_json();
        let second = seed_manifest_json();
        assert_eq!(first, second);
        assert_eq!(first.matches("target_index").count(), TARGET_COUNT as usize);
        assert_eq!(
            derive_seed("tdib/aps/v1", 1, 0),
            derive_seed("tdib/aps/v1", 1, 0)
        );
        assert_ne!(
            derive_seed("tdib/aps/v1", 1, 0),
            derive_seed("tdib/aps/v1", 2, 0)
        );
        assert_ne!(
            derive_seed("tdib/rho/v1", 1, 0),
            derive_seed("tdib/rho/v1", 1, 1)
        );
    }

    #[test]
    fn rho_identity_is_returned_and_next_call_is_none() {
        let jump = RhoState {
            point: point_neg(G),
            a: 1,
            b: 1,
        };
        let jumps = [jump; 4];
        let state = RhoState {
            point: G,
            a: 1,
            b: 0,
        };
        let mut cost = Cost::default();
        let mut counters = Counters::default();
        let identity = rho_step(state, &jumps, &mut cost, &mut counters)
            .expect("a step to identity is a valid output");
        assert_eq!(identity.point, Point::Infinity);
        assert!(rho_step(identity, &jumps, &mut cost, &mut counters).is_none());
    }

    #[test]
    fn relation_recovery_is_evaluator_checked() {
        let d = 17u64;
        let b = 9u64;
        let a = (R - (b * d) % R) % R;
        let relation = Relation { a, b };
        let mut cost = Cost::default();
        let recovered = recover_relation(relation, &mut cost).unwrap();
        assert_eq!(recovered, d);
        assert_eq!(scalar_mul_raw(G, recovered), scalar_mul_raw(G, d));
    }
}
