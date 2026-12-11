// Cover-induced factor bases: exact constrained Semaev system generation and validation.
// Experiment implementation is Rust; msolve performs Groebner/F4 computations.
// No external crates.  Usage: cover generate | cover run | cover parse

use std::collections::{BTreeMap, BTreeSet};
use std::fs::{self, File};
use std::io::Write;
use std::path::{Path, PathBuf};
use std::process::{Command, Stdio};
use std::time::Instant;

const P: u64 = 2003;
const A: u64 = 1962;
const BCOEF: u64 = 78;
const CCOEF: u64 = 0;
const LADDER_B: [usize; 3] = [4, 6, 8];
const ARMS: [&str; 4] = ["map", "interval", "random", "control"];
const RANDOM_BASE_SEED: u64 = 0x6a09_e667_f3bc_c909;
const CONTROL_SEED: u64 = 0xbb67_ae85_84ca_a73b;
const VALIDATION_SEED: u64 = 0x3c6e_f372_fe94_f82b;
const TIMEOUT_SECONDS: u64 = 1200;
const ADDRESS_SPACE_BYTES: u64 = 16 * 1024 * 1024 * 1024;

#[derive(Clone)]
struct Fp {
    p: u64,
    sqrt: Vec<i64>,
}
impl Fp {
    fn new(p: u64) -> Self {
        let mut sqrt = vec![-1; p as usize];
        for v in 0..p {
            let s = ((v as u128 * v as u128) % p as u128) as usize;
            if sqrt[s] == -1 {
                sqrt[s] = v as i64;
            }
        }
        Self { p, sqrt }
    }
    fn add(&self, a: u64, b: u64) -> u64 {
        let s = a + b;
        if s >= self.p { s - self.p } else { s }
    }
    fn sub(&self, a: u64, b: u64) -> u64 {
        if a >= b { a - b } else { a + self.p - b }
    }
    fn neg(&self, a: u64) -> u64 {
        if a == 0 { 0 } else { self.p - a }
    }
    fn mul(&self, a: u64, b: u64) -> u64 {
        ((a as u128 * b as u128) % self.p as u128) as u64
    }
    fn pow(&self, mut a: u64, mut e: u64) -> u64 {
        let mut r = 1;
        while e > 0 {
            if e & 1 == 1 { r = self.mul(r, a); }
            a = self.mul(a, a);
            e >>= 1;
        }
        r
    }
    fn inv(&self, a: u64) -> u64 {
        assert_ne!(a, 0);
        self.pow(a, self.p - 2)
    }
    fn div(&self, a: u64, b: u64) -> u64 {
        self.mul(a, self.inv(b))
    }
    fn sqroot(&self, a: u64) -> Option<u64> {
        let r = self.sqrt[a as usize];
        if r < 0 { None } else { Some(r as u64) }
    }
}

#[derive(Clone, Copy, Debug)]
struct WC { a: u64, b: u64, c: u64 }
type Pt = Option<(u64, u64)>;

fn w_on(f: &Fp, e: &WC, pt: &Pt) -> bool {
    match *pt {
        None => true,
        Some((x, y)) => f.mul(y, y) == w_rhs(f, e, x),
    }
}
fn w_rhs(f: &Fp, e: &WC, x: u64) -> u64 {
    let x2 = f.mul(x, x);
    let x3 = f.mul(x2, x);
    f.add(f.add(f.add(x3, f.mul(e.a, x2)), f.mul(e.b, x)), e.c)
}
fn w_neg(f: &Fp, pt: Pt) -> Pt {
    pt.map(|(x, y)| (x, f.neg(y)))
}
fn w_add(f: &Fp, e: &WC, p1: Pt, p2: Pt) -> Pt {
    match (p1, p2) {
        (None, q) => q,
        (q, None) => q,
        (Some((x1, y1)), Some((x2, y2))) => {
            if x1 == x2 && f.add(y1, y2) == 0 { return None; }
            let lam = if x1 == x2 && y1 == y2 {
                let num = f.add(f.add(f.mul(3, f.mul(x1, x1)), f.mul(f.mul(2, e.a), x1)), e.b);
                f.div(num, f.mul(2, y1))
            } else {
                f.div(f.sub(y2, y1), f.sub(x2, x1))
            };
            let x3 = f.sub(f.sub(f.sub(f.mul(lam, lam), e.a), x1), x2);
            let y3 = f.sub(f.mul(lam, f.sub(x1, x3)), y1);
            Some((x3, y3))
        }
    }
}
fn w_mul(f: &Fp, e: &WC, p: Pt, mut n: u64) -> Pt {
    let mut r = None;
    let mut b = p;
    while n > 0 {
        if n & 1 == 1 { r = w_add(f, e, r, b); }
        b = w_add(f, e, b, b);
        n >>= 1;
    }
    r
}
fn w_points(f: &Fp, e: &WC) -> Vec<(u64, u64)> {
    let mut out = Vec::new();
    for x in 0..f.p {
        if let Some(y) = f.sqroot(w_rhs(f, e, x)) {
            out.push((x, y));
            let other = f.neg(y);
            if other != y { out.push((x, other)); }
        }
    }
    out
}
fn w_order(f: &Fp, e: &WC, p: Pt) -> u64 {
    let mut n = 1;
    let mut q = p;
    while q.is_some() {
        q = w_add(f, e, q, p);
        n += 1;
        assert!(n < 20 * f.p, "order loop");
    }
    n
}

#[derive(Clone)]
struct Rng(u64);
impl Rng {
    fn next(&mut self) -> u64 {
        // xorshift64*, fixed and platform-independent.
        let mut x = self.0;
        x ^= x >> 12;
        x ^= x << 25;
        x ^= x >> 27;
        self.0 = x;
        x.wrapping_mul(0x2545_f491_4f6c_dd1d)
    }
    fn nonzero(&mut self, f: &Fp) -> u64 {
        1 + self.next() % (f.p - 1)
    }
}

// Sparse multivariate polynomial over F_p. Exponent vectors have length n.
#[derive(Clone, Debug)]
struct Poly {
    n: usize,
    terms: BTreeMap<Vec<u32>, u64>,
}
impl Poly {
    fn zero(n: usize) -> Self { Self { n, terms: BTreeMap::new() } }
    fn constant(f: &Fp, n: usize, c: u64) -> Self {
        let mut p = Self::zero(n);
        if c % f.p != 0 { p.terms.insert(vec![0; n], c % f.p); }
        p
    }
    fn one(f: &Fp, n: usize) -> Self { Self::constant(f, n, 1) }
    fn var(f: &Fp, n: usize, i: usize) -> Self {
        let mut e = vec![0; n];
        e[i] = 1;
        let mut p = Self::zero(n);
        p.terms.insert(e, 1 % f.p);
        p
    }
    fn clean(&mut self) { self.terms.retain(|_, c| *c != 0); }
    fn add(&self, f: &Fp, other: &Self) -> Self {
        assert_eq!(self.n, other.n);
        let mut out = self.clone();
        for (e, c) in &other.terms {
            let v = f.add(*out.terms.get(e).unwrap_or(&0), *c);
            out.terms.insert(e.clone(), v);
        }
        out.clean();
        out
    }
    fn neg(&self, f: &Fp) -> Self { self.scale(f, f.p - 1) }
    fn sub(&self, f: &Fp, other: &Self) -> Self { self.add(f, &other.neg(f)) }
    fn scale(&self, f: &Fp, c: u64) -> Self {
        let mut out = Self::zero(self.n);
        for (e, a) in &self.terms {
            let v = f.mul(*a, c);
            if v != 0 { out.terms.insert(e.clone(), v); }
        }
        out
    }
    fn mul(&self, f: &Fp, other: &Self) -> Self {
        assert_eq!(self.n, other.n);
        let mut out = Self::zero(self.n);
        for (e1, a) in &self.terms {
            for (e2, b) in &other.terms {
                let e: Vec<u32> = e1.iter().zip(e2).map(|(u, v)| u + v).collect();
                let old = *out.terms.get(&e).unwrap_or(&0);
                out.terms.insert(e, f.add(old, f.mul(*a, *b)));
            }
        }
        out.clean();
        out
    }
    fn pow(&self, f: &Fp, mut e: u32) -> Self {
        let mut out = Self::one(f, self.n);
        let mut b = self.clone();
        while e > 0 {
            if e & 1 == 1 { out = out.mul(f, &b); }
            b = b.mul(f, &b);
            e >>= 1;
        }
        out
    }
    fn eval(&self, f: &Fp, values: &[u64]) -> u64 {
        assert_eq!(self.n, values.len());
        let mut out = 0;
        for (e, c) in &self.terms {
            let mut v = *c;
            for (i, k) in e.iter().enumerate() { v = f.mul(v, f.pow(values[i], *k as u64)); }
            out = f.add(out, v);
        }
        out
    }
    fn total_degree(&self) -> u32 {
        self.terms.keys().map(|e| e.iter().sum()).max().unwrap_or(0)
    }
    fn degree_var(&self, i: usize) -> u32 {
        self.terms.keys().map(|e| e[i]).max().unwrap_or(0)
    }
    fn remove_var_with_value(&self, f: &Fp, idx: usize, value: u64) -> Self {
        let mut out = Self::zero(self.n - 1);
        for (e, c) in &self.terms {
            let mut en = e.clone();
            let k = en.remove(idx);
            let v = f.mul(*c, f.pow(value, k as u64));
            let old = *out.terms.get(&en).unwrap_or(&0);
            out.terms.insert(en, f.add(old, v));
        }
        out.clean();
        out
    }
    fn coeffs_in(&self, f: &Fp, idx: usize) -> Vec<Self> {
        let d = self.degree_var(idx) as usize;
        let mut out = vec![Self::zero(self.n); d + 1];
        for (e, c) in &self.terms {
            let k = e[idx] as usize;
            let mut en = e.clone();
            en[idx] = 0;
            let old = *out[k].terms.get(&en).unwrap_or(&0);
            out[k].terms.insert(en, f.add(old, *c));
        }
        for p in &mut out { p.clean(); }
        out
    }
    fn primitive_monic(&self, f: &Fp) -> (Self, u64) {
        // Over a field the primitive content is a nonzero scalar. Normalize the first
        // nonzero coefficient (in the deterministic exponent order) to one.
        let (&_, &c) = self.terms.iter().find(|(_, c)| **c != 0).expect("zero polynomial");
        let inv = f.inv(c);
        (self.scale(f, inv), c)
    }
    fn to_msolve(&self, f: &Fp, names: &[String]) -> String {
        assert_eq!(self.n, names.len());
        if self.terms.is_empty() { return "0".to_string(); }
        let mut terms = Vec::new();
        for (e, c) in &self.terms {
            let mut s = c.to_string();
            for (i, k) in e.iter().enumerate() {
                if *k > 0 {
                    s.push('*');
                    s.push_str(&names[i]);
                    if *k > 1 { s.push_str(&format!("^{}", k)); }
                }
            }
            terms.push(s);
        }
        let _ = f;
        terms.join("+")
    }
    fn randomize_support(&self, f: &Fp, rng: &mut Rng, preserve_monic_var: Option<usize>) -> Self {
        let mut out = Self::zero(self.n);
        let monic_degree = preserve_monic_var.map(|i| self.degree_var(i));
        for (e, _) in &self.terms {
            let is_monic = match preserve_monic_var {
                Some(i) => {
                    e[i] == monic_degree.unwrap()
                        && e.iter().enumerate().all(|(j, k)| j == i || *k == 0)
                }
                None => false,
            };
            out.terms.insert(e.clone(), if is_monic { 1 } else { rng.nonzero(f) });
        }
        out
    }
}

fn s3_poly(f: &Fp, e: &WC, n: usize, idx: [usize; 3]) -> Poly {
    let x1 = Poly::var(f, n, idx[0]);
    let x2 = Poly::var(f, n, idx[1]);
    let x3 = Poly::var(f, n, idx[2]);
    let e1 = x1.add(f, &x2).add(f, &x3);
    let e2 = x1.mul(f, &x2).add(f, &x1.mul(f, &x3)).add(f, &x2.mul(f, &x3));
    let e3 = x1.mul(f, &x2).mul(f, &x3);
    let t = e2.sub(f, &Poly::constant(f, n, e.b));
    let u = e1.add(f, &Poly::constant(f, n, e.a));
    let v = e3.add(f, &Poly::constant(f, n, e.c));
    t.pow(f, 2).sub(f, &u.mul(f, &v).scale(f, 4))
}

fn permutation_sign(p: &[usize; 4]) -> i32 {
    let mut inv = 0;
    for i in 0..4 { for j in i + 1..4 { if p[i] > p[j] { inv += 1; } } }
    if inv % 2 == 0 { 1 } else { -1 }
}
fn det4(f: &Fp, m: &[[Poly; 4]; 4]) -> Poly {
    let n = m[0][0].n;
    let mut out = Poly::zero(n);
    for a in 0..4 { for b in 0..4 { if b == a { continue; }
        for c in 0..4 { if c == a || c == b { continue; }
            for d in 0..4 { if d == a || d == b || d == c { continue; }
                let perm = [a, b, c, d];
                let term = m[0][a].mul(f, &m[1][b]).mul(f, &m[2][c]).mul(f, &m[3][d]);
                out = if permutation_sign(&perm) == 1 { out.add(f, &term) } else { out.sub(f, &term) };
            }
        }
    }}
    out
}
fn s4_poly(f: &Fp, e: &WC) -> Poly {
    // Variables 0..3 are x1..x4, variable 4 is the resultant variable X.
    let left = s3_poly(f, e, 5, [0, 1, 4]);
    let right = s3_poly(f, e, 5, [2, 3, 4]);
    assert_eq!(left.degree_var(4), 2);
    assert_eq!(right.degree_var(4), 2);
    let a = left.coeffs_in(f, 4);
    let b = right.coeffs_in(f, 4);
    let z = || Poly::zero(5);
    let mat = [
        [a[2].clone(), a[1].clone(), a[0].clone(), z()],
        [z(), a[2].clone(), a[1].clone(), a[0].clone()],
        [b[2].clone(), b[1].clone(), b[0].clone(), z()],
        [z(), b[2].clone(), b[1].clone(), b[0].clone()],
    ];
    let res = det4(f, &mat);
    assert!(res.terms.keys().all(|e| e[4] == 0), "resultant still contains X");
    let res4 = res.remove_var_with_value(f, 4, 0);
    let (primitive, _) = res4.primitive_monic(f);
    primitive
}

fn univariate_slice(f: &Fp, p: &Poly, var: usize, fixed: &[u64]) -> Vec<u64> {
    let mut out = vec![0; p.degree_var(var) as usize + 1];
    for (e, c) in &p.terms {
        let mut v = *c;
        for j in 0..p.n {
            if j != var { v = f.mul(v, f.pow(fixed[j], e[j] as u64)); }
        }
        let k = e[var] as usize;
        out[k] = f.add(out[k], v);
    }
    while out.len() > 1 && out.last() == Some(&0) { out.pop(); }
    out
}
fn up_derivative(f: &Fp, a: &[u64]) -> Vec<u64> {
    if a.len() <= 1 { return vec![0]; }
    (1..a.len()).map(|i| f.mul(a[i], (i as u64) % f.p)).collect()
}
fn up_rem(f: &Fp, a: &[u64], b: &[u64]) -> Vec<u64> {
    assert!(b.iter().any(|c| *c != 0));
    let mut r = a.to_vec();
    let db = b.len() - 1;
    let inv = f.inv(b[db]);
    while r.len() >= b.len() && r.iter().any(|c| *c != 0) {
        let dr = r.len() - 1;
        let q = f.mul(r[dr], inv);
        for j in 0..=db {
            let i = dr - db + j;
            r[i] = f.sub(r[i], f.mul(q, b[j]));
        }
        while r.len() > 1 && r.last() == Some(&0) { r.pop(); }
        if r.len() == 1 && r[0] == 0 { break; }
    }
    r
}
fn up_gcd(f: &Fp, a: &[u64], b: &[u64]) -> Vec<u64> {
    let mut x = a.to_vec();
    let mut y = b.to_vec();
    if x.iter().all(|c| *c == 0) { return y; }
    if y.iter().all(|c| *c == 0) { return x; }
    while y.iter().any(|c| *c != 0) {
        let r = up_rem(f, &x, &y);
        x = y;
        y = r;
        if x.len() == 1 && x[0] != 0 { return x; }
    }
    x
}

fn membership_poly(f: &Fp, n: usize, var: usize, roots: &[u64]) -> Poly {
    let mut out = Poly::one(f, n);
    let x = Poly::var(f, n, var);
    for &v in roots {
        out = out.mul(f, &x.sub(f, &Poly::constant(f, n, v)));
    }
    out
}

fn cell_name(m: usize, size: usize, arm: &str) -> String { format!("m{}_B{}_{}", m, size, arm) }

fn select_bases(f: &Fp, e: &WC, size: usize) -> (Vec<u64>, Vec<u64>, Vec<u64>, Vec<u64>, Vec<u64>) {
    let points = w_points(f, e);
    let mut generic = Vec::new();
    for x in 0..f.p {
        if w_rhs(f, e, x) != 0 && points.iter().any(|&(u, _)| u == x) { generic.push(x); }
    }
    let interval: Vec<u64> = generic.iter().copied().take(size).collect();
    assert_eq!(interval.len(), size);

    let mut map = Vec::new();
    let mut map_s = Vec::new();
    let mut seen = BTreeSet::new();
    for s in 0..f.p {
        let x = f.mul(s, s);
        if generic.contains(&x) && seen.insert(x) {
            map.push(x);
            map_s.push(s);
            if map.len() == size { break; }
        }
    }
    assert_eq!(map.len(), size);

    let mut rng = Rng(RANDOM_BASE_SEED ^ size as u64);
    let mut random = Vec::new();
    while random.len() < size {
        let x = generic[(rng.next() as usize) % generic.len()];
        if !random.contains(&x) { random.push(x); }
    }
    random.sort();
    (generic, interval, map, map_s, random)
}

fn generate() {
    let root = PathBuf::from(".");
    for d in ["inputs", "logs", "outputs", "time"] { fs::create_dir_all(root.join(d)).unwrap(); }
    let f = Fp::new(P);
    let e = WC { a: A, b: BCOEF, c: CCOEF };
    let points = w_points(&f, &e);
    assert_eq!(points.len() + 1, 1964);

    let mut torsion = Vec::new();
    for x in 0..P { if w_rhs(&f, &e, x) == 0 { torsion.push(x); } }
    assert_eq!(torsion.len(), 3);
    let r3 = torsion[0];
    let r1 = torsion[1];
    let r2 = torsion[2];
    assert_eq!(r3, 0);
    assert!(r1 != r2 && r1 != 0 && r2 != 0);

    let mut validation = String::new();
    validation.push_str(&format!("p={} a={} b={} c={} #E={} r1={} r2={} r3={}\n", P, A, BCOEF, CCOEF, points.len() + 1, r1, r2, r3));
    validation.push_str(&format!("random_base_seed={} control_seed={} validation_seed={}\n", RANDOM_BASE_SEED, CONTROL_SEED, VALIDATION_SEED));

    // C: y^2=(x^2-r1)(x^2-r2)(x^2-r3)=E_rhs(x^2), pi(x,y)=(x^2,y).
    let mut cover_checked = 0;
    for x in 0..P {
        let rhs = w_rhs(&f, &e, f.mul(x, x));
        if let Some(y) = f.sqroot(rhs) {
            for yy in [y, f.neg(y)] {
                assert_eq!(f.mul(yy, yy), rhs);
                let image = Some((f.mul(x, x), yy));
                assert!(w_on(&f, &e, &image));
                cover_checked += 1;
                if cover_checked >= 40 { break; }
            }
        }
        if cover_checked >= 40 { break; }
    }
    assert!(cover_checked >= 40);
    validation.push_str(&format!("cover_map_points_checked={} mismatches=0; sextic_squarefree_over_algebraic_closure=yes (r_i distinct, p odd)\n", cover_checked));

    let s3 = s3_poly(&f, &e, 3, [0, 1, 2]);
    let s4 = s4_poly(&f, &e);
    validation.push_str(&format!("S3_total_degree={} S3_per_variable=[{},{},{}] S3_monomials={}\n", s3.total_degree(), s3.degree_var(0), s3.degree_var(1), s3.degree_var(2), s3.terms.len()));
    validation.push_str(&format!("S4_total_degree={} S4_per_variable=[{},{},{},{}] S4_monomials={} primitive_normalized=yes\n", s4.total_degree(), s4.degree_var(0), s4.degree_var(1), s4.degree_var(2), s4.degree_var(3), s4.terms.len()));

    // A repeated global factor would persist on generic univariate slices. Record exact
    // slice gcds; an independent symbolic check may be added, but no detected factor is ignored.
    let mut slice_rng = Rng(VALIDATION_SEED ^ 0xaaaa);
    let mut max_gcd_degree = 0usize;
    let mut slices = 0;
    for var in 0..4 {
        for _ in 0..8 {
            let fixed: Vec<u64> = (0..4).map(|_| slice_rng.next() % P).collect();
            let u = univariate_slice(&f, &s4, var, &fixed);
            let du = up_derivative(&f, &u);
            let g = up_gcd(&f, &u, &du);
            max_gcd_degree = max_gcd_degree.max(g.len().saturating_sub(1));
            slices += 1;
        }
    }
    assert_eq!(max_gcd_degree, 0, "repeated factor detected on S4 slice");
    validation.push_str(&format!("S4_squarefree_slice_checks={} max_gcd_degree={} (generic-slice check)\n", slices, max_gcd_degree));

    let mut rng = Rng(VALIDATION_SEED);
    let mut s3_checked = 0;
    let mut s4_checked = 0;
    for _ in 0..1000 {
        let p1 = Some(points[(rng.next() as usize) % points.len()]);
        let p2 = Some(points[(rng.next() as usize) % points.len()]);
        let p3 = w_neg(&f, w_add(&f, &e, p1, p2));
        if let (Some((x1, _)), Some((x2, _)), Some((x3, _))) = (p1, p2, p3) {
            assert_eq!(s3.eval(&f, &[x1, x2, x3]), 0);
            s3_checked += 1;
        }
        let q3 = Some(points[(rng.next() as usize) % points.len()]);
        let r = w_neg(&f, w_add(&f, &e, w_add(&f, &e, p1, p2), q3));
        if let (Some((x1, _)), Some((x2, _)), Some((x3, _)), Some((x4, _))) = (p1, p2, q3, r) {
            assert_eq!(s4.eval(&f, &[x1, x2, x3, x4]), 0);
            s4_checked += 1;
        }
    }
    validation.push_str(&format!("S3_random_group_decompositions={} mismatches=0\nS4_random_group_decompositions={} mismatches=0\n", s3_checked, s4_checked));

    // Full x4 fibre equality on generic random triples, not just necessary-condition checks.
    let mut fibre_checked = 0;
    let mut fibre_attempts = 0;
    while fibre_checked < 100 && fibre_attempts < 10000 {
        fibre_attempts += 1;
        let ps: Vec<Pt> = (0..3).map(|_| Some(points[(rng.next() as usize) % points.len()])).collect();
        let xs: Vec<u64> = ps.iter().map(|p| p.unwrap().0).collect();
        let u = univariate_slice(&f, &s4, 3, &[xs[0], xs[1], xs[2], 0]);
        if u.len() != 5 { continue; }
        let mut observed = BTreeSet::new();
        let mut infinite = false;
        for mask in 0..8 {
            let mut signed = [None; 3];
            for j in 0..3 { signed[j] = if mask & (1 << j) == 0 { ps[j] } else { w_neg(&f, ps[j]) }; }
            let sum = w_add(&f, &e, w_add(&f, &e, signed[0], signed[1]), signed[2]);
            let p4 = w_neg(&f, sum);
            if p4.is_none() { infinite = true; break; }
            observed.insert(p4.unwrap().0);
        }
        if infinite || observed.len() != 4 { continue; }
        let mut roots = BTreeSet::new();
        for x4 in 0..P {
            if s4.eval(&f, &[xs[0], xs[1], xs[2], x4]) == 0 { roots.insert(x4); }
        }
        assert_eq!(observed, roots, "S4 x4 fibre mismatch");
        fibre_checked += 1;
    }
    assert_eq!(fibre_checked, 100);
    validation.push_str(&format!("S4_generic_x4_fibres_checked={} mismatches=0 attempts={}\n", fibre_checked, fibre_attempts));

    // Fixed target: first order-491 point in canonical enumeration, then multiply by 17.
    let mut generator = None;
    for &pt in &points {
        let cand = w_mul(&f, &e, Some(pt), 4);
        if cand.is_some() && w_order(&f, &e, cand) == 491 { generator = cand; break; }
    }
    let generator = generator.expect("no order-491 generator");
    let target = w_mul(&f, &e, Some(generator), 17).expect("target at infinity");
    validation.push_str(&format!("generator_order491={:?} target_R=[17]G={:?} target_order={}\n", generator, target, w_order(&f, &e, Some(target))));

    let mut systems = String::from("cell\tm\tB\tarm\tnvars\tnequations\tequation_total_degrees\tequation_per_variable_degrees\tequation_monomials\tbase_x\tmap_s\ttarget_x\n");
    let mut bases = String::from("B\tarm\tnumber_x_fibres\tnumber_points\tbase_x\tmap_s\n");

    for &size in &LADDER_B {
        let (_generic, interval, map, map_s, random) = select_bases(&f, &e, size);
        for (arm, base) in [("map", &map), ("interval", &interval), ("random", &random)] {
            bases.push_str(&format!("{}\t{}\t{}\t{}\t{:?}\t{}\n", size, arm, base.len(), 2 * base.len(), base, if arm == "map" { format!("{:?}", map_s) } else { "NA".to_string() }));
        }
        for &m in &[2usize, 3usize] {
            let summation = if m == 2 {
                s3.remove_var_with_value(&f, 2, target.0)
            } else {
                s4.remove_var_with_value(&f, 3, target.0)
            };
            for arm in ARMS {
                let base = match arm { "map" | "control" => &map, "interval" => &interval, "random" => &random, _ => unreachable!() };
                let mut polys = Vec::new();
                polys.push(summation.clone());
                for i in 0..m { polys.push(membership_poly(&f, m, i, base)); }
                if arm == "control" {
                    let mut crng = Rng(CONTROL_SEED ^ ((m as u64) << 32) ^ size as u64);
                    polys = polys.iter().enumerate().map(|(i, p)| {
                        p.randomize_support(&f, &mut crng, if i == 0 { None } else { Some(i - 1) })
                    }).collect();
                }
                // Every real membership polynomial has exactly the intended distinct roots.
                if arm != "control" {
                    for (i, mp) in polys.iter().enumerate().skip(1) {
                        let mut roots = BTreeSet::new();
                        for v in 0..P {
                            let mut values = vec![0; m];
                            values[i - 1] = v;
                            if mp.eval(&f, &values) == 0 { roots.insert(v); }
                        }
                        assert_eq!(roots, base.iter().copied().collect::<BTreeSet<_>>());
                    }
                }
                let name = cell_name(m, size, arm);
                let vars: Vec<String> = (0..m).map(|i| format!("x{}", i + 1)).collect();
                let input = format!("{}\n{}\n{}\n", vars.join(","), P, polys.iter().map(|p| p.to_msolve(&f, &vars)).collect::<Vec<_>>().join(",\n"));
                fs::write(root.join("inputs").join(format!("{}.ms", name)), input).unwrap();
                let degrees = polys.iter().map(|p| p.total_degree().to_string()).collect::<Vec<_>>().join(";");
                let pervar = polys.iter().map(|p| (0..m).map(|i| p.degree_var(i).to_string()).collect::<Vec<_>>().join(",")).collect::<Vec<_>>().join(";");
                let monomials = polys.iter().map(|p| p.terms.len().to_string()).collect::<Vec<_>>().join(";");
                systems.push_str(&format!("{}\t{}\t{}\t{}\t{}\t{}\t{}\t{}\t{}\t{:?}\t{}\t{}\n", name, m, size, arm, m, polys.len(), degrees, pervar, monomials, base, if arm == "map" || arm == "control" { format!("{:?}", map_s) } else { "NA".to_string() }, target.0));
            }
        }
    }
    fs::write("validation.txt", validation).unwrap();
    fs::write("systems.tsv", systems).unwrap();
    fs::write("bases.tsv", bases).unwrap();
    println!("generation and exact validation complete; 24 inputs written");
}

fn count_point_relations(f: &Fp, e: &WC, base: &[Pt], target: Pt, m: usize) -> u64 {
    let mut index = BTreeMap::new();
    for (i, p) in base.iter().enumerate() { index.insert(p.unwrap(), i); }
    let mut count = 0;
    match m {
        2 => {
            for i in 0..base.len() {
                let need = w_add(f, e, target, w_neg(f, base[i]));
                if let Some(q) = need {
                    if let Some(&j) = index.get(&q) { if j >= i { count += 1; } }
                }
            }
        }
        3 => {
            for i in 0..base.len() {
                for j in i..base.len() {
                    let sum = w_add(f, e, base[i], base[j]);
                    let need = w_add(f, e, target, w_neg(f, sum));
                    if let Some(q) = need {
                        if let Some(&k) = index.get(&q) { if k >= j { count += 1; } }
                    }
                }
            }
        }
        _ => unreachable!(),
    }
    count
}

// Post-run exact diagnostic, not a pre-registered solver metric: explain which real
// systems have an actual rational decomposition and interpret the non-generic cell.
fn relation_counts() {
    let f = Fp::new(P);
    let e = WC { a: A, b: BCOEF, c: CCOEF };
    let points = w_points(&f, &e);
    let mut generator = None;
    for &pt in &points {
        let cand = w_mul(&f, &e, Some(pt), 4);
        if cand.is_some() && w_order(&f, &e, cand) == 491 { generator = cand; break; }
    }
    let target = w_mul(&f, &e, generator, 17);
    let mut out = String::from("m\tB\tarm\tpoint_base_size\texact_unordered_point_relations\n");
    for &size in &LADDER_B {
        let (_generic, interval, map, _map_s, random) = select_bases(&f, &e, size);
        for (arm, xs) in [("map", map), ("interval", interval), ("random", random)] {
            let mut base: Vec<Pt> = Vec::new();
            for &x in &xs {
                let y = f.sqroot(w_rhs(&f, &e, x)).unwrap();
                base.push(Some((x, y)));
                base.push(Some((x, f.neg(y))));
            }
            base.sort_by_key(|p| p.unwrap());
            base.dedup();
            assert_eq!(base.len(), 2 * size);
            for &m in &[2usize, 3usize] {
                let n = count_point_relations(&f, &e, &base, target, m);
                out.push_str(&format!("{}\t{}\t{}\t{}\t{}\n", m, size, arm, base.len(), n));
            }
        }
    }
    fs::write("relation_counts.tsv", out).unwrap();
    println!("wrote relation_counts.tsv (post-run exact group-law diagnostic)");
}

fn run_cells() {
    // Sequential, fixed-option, fixed-order runs. Existing logs are never overwritten.
    for &m in &[2usize, 3usize] {
        for &size in &LADDER_B {
            for arm in ARMS {
                let name = cell_name(m, size, arm);
                let log_path = Path::new("logs").join(format!("{}.log", name));
                if log_path.exists() {
                    eprintln!("refusing to overwrite existing cell log: {}", log_path.display());
                    continue;
                }
                let input = Path::new("inputs").join(format!("{}.ms", name));
                let output = Path::new("outputs").join(format!("{}.out", name));
                let timing = Path::new("time").join(format!("{}.time", name));
                let log = File::create(&log_path).unwrap();
                let err = log.try_clone().unwrap();
                let start = Instant::now();
                let status = Command::new("/usr/bin/prlimit")
                    .arg(format!("--as={}", ADDRESS_SPACE_BYTES))
                    .arg("--")
                    .arg("/usr/bin/time")
                    .arg("-v")
                    .arg("-o").arg(&timing)
                    .arg("/usr/bin/timeout")
                    .arg("--signal=TERM")
                    .arg("--kill-after=10s")
                    .arg(format!("{}s", TIMEOUT_SECONDS))
                    .arg("/usr/bin/msolve")
                    .arg("-f").arg(&input)
                    .arg("-o").arg(&output)
                    .arg("-v").arg("2")
                    .arg("-t").arg("1")
                    .arg("-c").arg("0")
                    .arg("-d").arg("0")
                    .stdout(Stdio::from(log))
                    .stderr(Stdio::from(err))
                    .status()
                    .unwrap();
                let elapsed = start.elapsed();
                let mut status_file = File::create(Path::new("logs").join(format!("{}.status", name))).unwrap();
                writeln!(status_file, "cell={}", name).unwrap();
                writeln!(status_file, "exit_code={}", status.code().map(|x| x.to_string()).unwrap_or_else(|| "signal".to_string())).unwrap();
                writeln!(status_file, "rust_wall_seconds={:.6}", elapsed.as_secs_f64()).unwrap();
                writeln!(status_file, "timeout_seconds={}", TIMEOUT_SECONDS).unwrap();
                writeln!(status_file, "address_space_limit_bytes={}", ADDRESS_SPACE_BYTES).unwrap();
                eprintln!("{} exit={} wall={:.3}s", name, status, elapsed.as_secs_f64());
            }
        }
    }
}

fn log_scalar(log: &str, key: &str) -> Option<String> {
    log.lines().find_map(|line| {
        let t = line.trim_start();
        t.strip_prefix(key).map(|v| v.trim().to_string())
    })
}
fn log_u64(log: &str, key: &str) -> Option<u64> {
    log_scalar(log, key)?.split_whitespace().next()?.parse().ok()
}
fn log_f64(log: &str, key: &str) -> Option<f64> {
    log_scalar(log, key)?.split_whitespace().next()?.parse().ok()
}
fn clock_seconds(s: &str) -> Option<f64> {
    let parts: Vec<&str> = s.split(':').collect();
    match parts.as_slice() {
        [m, sec] => Some(60.0 * m.parse::<f64>().ok()? + sec.parse::<f64>().ok()?),
        [h, m, sec] => Some(3600.0 * h.parse::<f64>().ok()? + 60.0 * m.parse::<f64>().ok()? + sec.parse::<f64>().ok()?),
        _ => s.parse().ok(),
    }
}

fn parse_results() {
    // Parser for the tabular F4 format printed by msolve 0.9.4 at -v 2.
    // Only rows with `deg sel pairs rows x cols ... new ... zero ...` are rounds.
    let systems = fs::read_to_string("systems.tsv").unwrap();
    let mut out = String::from("cell\tm\tB\tarm\texit_code\trust_wall_seconds\ttime_wall_seconds\tmsolve_overall_seconds\tpeak_rss_kb\tsolution_status\tmax_step_degree\tstep_degrees\tf4_rounds\tselected_pairs_sum\tmax_matrix_rows\tmax_matrix_columns\tmsolve_max_matrix\tpairs_reduced\trows_reduced\tzero_reductions\tgm_criterion\tfirst_fall_degree\tfield_multiplications\tnote\n");
    for line in systems.lines().skip(1) {
        let cols: Vec<&str> = line.split('\t').collect();
        let (name, m, size, arm) = (cols[0], cols[1], cols[2], cols[3]);
        let status = fs::read_to_string(format!("logs/{}.status", name)).unwrap_or_default();
        let exit = status.lines().find_map(|l| l.strip_prefix("exit_code=")).unwrap_or("NA");
        let rust_wall = status.lines().find_map(|l| l.strip_prefix("rust_wall_seconds=")).unwrap_or("NA");
        let timing = fs::read_to_string(format!("time/{}.time", name)).unwrap_or_default();
        let time_wall = timing.lines().find_map(|l| l.split_once(": ").and_then(|(k, v)| if k.trim() == "Elapsed (wall clock) time (h:mm:ss or m:ss)" { Some(v.trim()) } else { None })).unwrap_or("NA");
        let time_wall_seconds = clock_seconds(time_wall).map(|v| format!("{:.6}", v)).unwrap_or_else(|| "NA".to_string());
        let peak = timing.lines().find_map(|l| l.split_once(": ").and_then(|(k, v)| if k.trim() == "Maximum resident set size (kbytes)" { Some(v.trim()) } else { None })).unwrap_or("NA");
        let log = fs::read_to_string(format!("logs/{}.log", name)).unwrap_or_default();
        let output = fs::read_to_string(format!("outputs/{}.out", name)).unwrap_or_default();
        let mut degree_list = Vec::new();
        let mut rounds = 0usize;
        let mut selected_pairs_sum = 0u64;
        let mut max_rows = 0usize;
        let mut max_cols = 0usize;
        for l in log.lines() {
            let t: Vec<&str> = l.split_whitespace().collect();
            if t.len() >= 12 && t[4] == "x" && t.iter().any(|v| *v == "new") && t.iter().any(|v| *v == "zero") {
                if let (Ok(deg), Ok(sel), Ok(_pairs), Ok(rows), Ok(columns)) = (t[0].parse::<u32>(), t[1].parse::<u64>(), t[2].parse::<u64>(), t[3].parse::<usize>(), t[5].parse::<usize>()) {
                    degree_list.push(deg.to_string());
                    rounds += 1;
                    selected_pairs_sum += sel;
                    max_rows = max_rows.max(rows);
                    max_cols = max_cols.max(columns);
                }
            }
        }
        let max_degree = degree_list.iter().filter_map(|d| d.parse::<u32>().ok()).max().map(|d| d.to_string()).unwrap_or_else(|| "NA".to_string());
        let ds = if degree_list.is_empty() { "NA".to_string() } else { degree_list.join(";") };
        let msolve_time = log_f64(&log, "msolve overall time").map(|v| format!("{:.6}", v)).unwrap_or_else(|| "NA".to_string());
        let max_matrix = log_scalar(&log, "max. matrix data").and_then(|v| v.split('(').next().map(|s| s.trim().to_string())).unwrap_or_else(|| "NA".to_string());
        let pairs_reduced = log_u64(&log, "#pairs reduced").map(|v| v.to_string()).unwrap_or_else(|| "NA".to_string());
        let rows_reduced = log_u64(&log, "#rows reduced").map(|v| v.to_string()).unwrap_or_else(|| "NA".to_string());
        let zero_reductions = log_u64(&log, "#zero reductions").map(|v| v.to_string()).unwrap_or_else(|| "NA".to_string());
        let gm = log_u64(&log, "#GM criterion").map(|v| v.to_string()).unwrap_or_else(|| "NA".to_string());
        let solution = if log.contains("Computation failed") || log.contains("Staircase is not generic") {
            "unfinished_nongeneric"
        } else if output.trim_start().starts_with("[-1]") || log.contains("No solution") {
            "no_solution"
        } else if output.trim_start().starts_with("[1,") {
            "positive_dimensional"
        } else if output.trim().is_empty() {
            "no_output"
        } else {
            "finite_or_unclassified"
        };
        let note = if log.is_empty() {
            "not_run_or_missing_log"
        } else if solution == "unfinished_nongeneric" {
            "GB_done_param_failed;msolve_exit_0_not_completion;all_round_dimensions_in_raw_log"
        } else {
            "all_round_dimensions_in_raw_log"
        };
        out.push_str(&format!("{}\t{}\t{}\t{}\t{}\t{}\t{}\t{}\t{}\t{}\t{}\t{}\t{}\t{}\t{}\t{}\t{}\t{}\t{}\t{}\t{}\tNA\tNA\t{}\n",
            name, m, size, arm, exit, rust_wall, time_wall_seconds, msolve_time, peak, solution,
            max_degree, ds, rounds, selected_pairs_sum, max_rows, max_cols, max_matrix,
            pairs_reduced, rows_reduced, zero_reductions, gm, note));
    }
    fs::write("results.tsv", out).unwrap();
    println!("wrote results.tsv; first-fall and field multiplications remain NA (not reported by msolve)");
}

#[derive(Clone)]
struct ResultRow {
    m: usize,
    size: usize,
    arm: String,
    status: String,
    rows: f64,
    rust_wall: f64,
    max_degree: u32,
}
fn read_result_rows() -> Vec<ResultRow> {
    let text = fs::read_to_string("results.tsv").unwrap();
    let mut lines = text.lines();
    let header: Vec<&str> = lines.next().unwrap().split('\t').collect();
    let col = |name: &str| header.iter().position(|h| *h == name).unwrap();
    let (im, ib, ia, istat, irows, iwall, ideg) = (col("m"), col("B"), col("arm"), col("solution_status"), col("rows_reduced"), col("rust_wall_seconds"), col("max_step_degree"));
    lines.map(|line| {
        let c: Vec<&str> = line.split('\t').collect();
        ResultRow {
            m: c[im].parse().unwrap(),
            size: c[ib].parse().unwrap(),
            arm: c[ia].to_string(),
            status: c[istat].to_string(),
            rows: c[irows].parse().unwrap(),
            rust_wall: c[iwall].parse().unwrap(),
            max_degree: c[ideg].parse().unwrap(),
        }
    }).collect()
}
fn log_slope(points: &[(f64, f64)]) -> f64 {
    let n = points.len() as f64;
    let mx = points.iter().map(|(x, _)| x.ln()).sum::<f64>() / n;
    let my = points.iter().map(|(_, y)| y.ln()).sum::<f64>() / n;
    let num = points.iter().map(|(x, y)| (x.ln() - mx) * (y.ln() - my)).sum::<f64>();
    let den = points.iter().map(|(x, _)| (x.ln() - mx).powi(2)).sum::<f64>();
    num / den
}
fn analyze() {
    let rows = read_result_rows();
    let mut slopes = String::from("m\tarm\talpha_rows_reduced\talpha_rust_wall_with_process_overhead\tmitm_reference\tstatus_note\n");
    for &m in &[2usize, 3usize] {
        for arm in ARMS {
            let mut cells: Vec<&ResultRow> = rows.iter().filter(|r| r.m == m && r.arm == arm).collect();
            cells.sort_by_key(|r| r.size);
            let work: Vec<(f64, f64)> = cells.iter().map(|r| (r.size as f64, r.rows)).collect();
            let wall: Vec<(f64, f64)> = cells.iter().map(|r| (r.size as f64, r.rust_wall)).collect();
            let unfinished = cells.iter().any(|r| r.status != "no_solution" && r.status != "finite_or_unclassified");
            slopes.push_str(&format!("{}\t{}\t{:.6}\t{:.6}\t{}\t{}\n", m, arm, log_slope(&work), log_slope(&wall), m - 1,
                if unfinished { "includes_GB_work_from_unfinished_parametrization" } else { "all_cells_finished" }));
        }
    }
    fs::write("slopes.tsv", slopes).unwrap();

    let mut ratios = String::from("m\tB\tmap_rows\tinterval_rows\trandom_rows\tcontrol_rows\tmap_over_interval\tmap_over_random\tmap_over_control\tmap_degree\tinterval_degree\trandom_degree\tcontrol_degree\n");
    for &m in &[2usize, 3usize] {
        for &size in &LADDER_B {
            let get = |arm: &str| rows.iter().find(|r| r.m == m && r.size == size && r.arm == arm).unwrap();
            let (map, interval, random, control) = (get("map"), get("interval"), get("random"), get("control"));
            ratios.push_str(&format!("{}\t{}\t{}\t{}\t{}\t{}\t{:.6}\t{:.6}\t{:.6}\t{}\t{}\t{}\t{}\n",
                m, size, map.rows, interval.rows, random.rows, control.rows,
                map.rows / interval.rows, map.rows / random.rows, map.rows / control.rows,
                map.max_degree, interval.max_degree, random.max_degree, control.max_degree));
        }
    }
    fs::write("ratios.tsv", ratios).unwrap();
    println!("wrote slopes.tsv and ratios.tsv");
}

fn main() {
    let mode = std::env::args().nth(1).unwrap_or_else(|| "generate".to_string());
    match mode.as_str() {
        "generate" => generate(),
        "run" => run_cells(),
        "parse" => parse_results(),
        "relations" => relation_counts(),
        "analyze" => analyze(),
        _ => panic!("usage: cover generate | cover run | cover parse | cover relations | cover analyze"),
    }
}
