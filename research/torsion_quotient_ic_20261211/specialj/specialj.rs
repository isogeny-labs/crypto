// Exact special-j Semaev / automorphism / Mobius experiment.
// Rust std only. All mathematical arithmetic is exact modulo p.
use std::collections::{BTreeMap, BTreeSet};
use std::fmt::Write as _;
use std::fs;
use std::path::{Path, PathBuf};
use std::process::Command;
use std::time::Instant;

#[derive(Clone)]
struct Fp {
    p: u64,
    sqrt: Vec<i64>,
    inv: Vec<u64>,
}
impl Fp {
    fn new(p: u64) -> Self {
        let mut sqrt = vec![-1; p as usize];
        let mut inv = vec![0; p as usize];
        for x in 0..p {
            let s = ((x as u128 * x as u128) % p as u128) as u64;
            if sqrt[s as usize] == -1 { sqrt[s as usize] = x as i64; }
        }
        for x in 1..p {
            // p is prime in every experiment.
            inv[x as usize] = mod_pow(x, p - 2, p);
        }
        Fp { p, sqrt, inv }
    }
    fn add(&self, a: u64, b: u64) -> u64 { let s = a + b; if s >= self.p { s - self.p } else { s } }
    fn sub(&self, a: u64, b: u64) -> u64 { if a >= b { a - b } else { a + self.p - b } }
    fn neg(&self, a: u64) -> u64 { if a == 0 { 0 } else { self.p - a } }
    fn mul(&self, a: u64, b: u64) -> u64 { ((a as u128 * b as u128) % p128(self.p)) as u64 }
    fn div(&self, a: u64, b: u64) -> u64 { self.mul(a, self.inv[b as usize]) }
    fn pow(&self, mut a: u64, mut e: u64) -> u64 {
        let mut r = 1;
        while e > 0 { if e & 1 == 1 { r = self.mul(r, a); } a = self.mul(a, a); e >>= 1; }
        r
    }
    fn sqroot(&self, a: u64) -> Option<u64> {
        let r = self.sqrt[a as usize];
        if r < 0 { None } else { Some(r as u64) }
    }
}
fn p128(p: u64) -> u128 { p as u128 }
fn mod_pow(mut a: u64, mut e: u64, p: u64) -> u64 {
    let mut r = 1u64;
    while e > 0 {
        if e & 1 == 1 { r = ((r as u128 * a as u128) % p as u128) as u64; }
        a = ((a as u128 * a as u128) % p as u128) as u64;
        e >>= 1;
    }
    r
}
fn is_prime(n: u64) -> bool {
    if n < 2 { return false; }
    if n % 2 == 0 { return n == 2; }
    let mut d = 3;
    while d * d <= n { if n % d == 0 { return false; } d += 2; }
    true
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
struct Curve { a: u64, b: u64 } // y^2 = x^3 + a*x + b
type Pt = Option<(u64, u64)>; // None = O

fn on_curve(f: &Fp, e: &Curve, p: Pt) -> bool {
    match p {
        None => true,
        Some((x, y)) => f.mul(y, y) == f.add(f.add(f.pow(x, 3), f.mul(e.a, x)), e.b),
    }
}
fn neg(f: &Fp, p: Pt) -> Pt { p.map(|(x, y)| (x, f.neg(y))) }
fn add(f: &Fp, e: &Curve, p: Pt, q: Pt) -> Pt {
    match (p, q) {
        (None, r) => r,
        (r, None) => r,
        (Some((x1, y1)), Some((x2, y2))) => {
            if x1 == x2 && f.add(y1, y2) == 0 { return None; }
            let lambda = if x1 == x2 && y1 == y2 {
                f.div(f.add(f.mul(3, f.mul(x1, x1)), e.a), f.mul(2, y1))
            } else {
                f.div(f.sub(y2, y1), f.sub(x2, x1))
            };
            let x3 = f.sub(f.sub(f.mul(lambda, lambda), x1), x2);
            let y3 = f.sub(f.mul(lambda, f.sub(x1, x3)), y1);
            Some((x3, y3))
        }
    }
}
fn mul(f: &Fp, e: &Curve, p: Pt, mut n: u64) -> Pt {
    let mut r = None;
    let mut b = p;
    while n > 0 {
        if n & 1 == 1 { r = add(f, e, r, b); }
        b = add(f, e, b, b);
        n >>= 1;
    }
    r
}
fn points(f: &Fp, e: &Curve) -> Vec<(u64, u64)> {
    let mut v = Vec::new();
    for x in 0..f.p {
        let rhs = f.add(f.add(f.pow(x, 3), f.mul(e.a, x)), e.b);
        if let Some(y) = f.sqroot(rhs) {
            v.push((x, y));
            let ny = f.neg(y);
            if ny != y { v.push((x, ny)); }
        }
    }
    v
}
fn point_order(f: &Fp, e: &Curve, p: Pt) -> u64 {
    let mut n = 1;
    let mut q = p;
    while q.is_some() {
        q = add(f, e, q, p);
        n += 1;
        assert!(n < 20 * f.p, "point order loop");
    }
    n
}
fn largest_prime_split(mut n: u64) -> (u64, u64) {
    let original = n;
    let mut largest = 1;
    let mut d = 2;
    while d * d <= n {
        while n % d == 0 { largest = d; n /= d; }
        d += if d == 2 { 1 } else { 2 };
    }
    if n > 1 { largest = n; }
    (largest, original / largest)
}

#[derive(Clone)]
struct Setup {
    size: String,
    p: u64,
    arm: String,
    curve: Curve,
    order: u64,
    ell: u64,
    h: u64,
    generator: (u64, u64),
    target: (u64, u64),
}

fn select_curve(f: &Fp, arm: &str) -> (Curve, u64, u64, u64) {
    let theoretical_min = if arm == "j1728" { 2 } else { 1 };
    let mut best: Option<(u64, Curve, u64, u64)> = None; // h, curve, N, ell
    let mut consider = |e: Curve, best: &mut Option<(u64, Curve, u64, u64)>| -> bool {
        if f.add(f.mul(4, f.pow(e.a, 3)), f.mul(27, f.mul(e.b, e.b))) == 0 { return false; }
        let n = points(f, &e).len() as u64 + 1;
        let (ell, h) = largest_prime_split(n);
        if ell < f.p / 8 || h > 64 { return false; }
        let replace = match best {
            None => true,
            Some((bh, _, _, _)) => h < *bh,
        };
        if replace { *best = Some((h, e, n, ell)); }
        h == theoretical_min && ell >= f.p / 4 && h <= 16
    };
    match arm {
        "j0" => {
            for b in 1..=512 {
                if consider(Curve { a: 0, b }, &mut best) { break; }
            }
        }
        "j1728" => {
            for a in 1..=512 {
                if consider(Curve { a, b: 0 }, &mut best) { break; }
            }
        }
        "generic" => {
            'outer: for a in 1..=64 {
                for b in 1..=256 {
                    if consider(Curve { a, b }, &mut best) { break 'outer; }
                }
            }
        }
        _ => unreachable!(),
    }
    let (h, e, n, ell) = best.expect("no suitable curve");
    (e, n, ell, h)
}

fn make_setup(size: &str, p: u64) -> Vec<Setup> {
    assert_eq!(p % 12, 1);
    assert!(is_prime(p));
    let f = Fp::new(p);
    let mut out = Vec::new();
    for arm in ["j0", "j1728", "generic"] {
        eprintln!("selecting size={} p={} arm={}", size, p, arm);
        let (curve, order, ell, h) = select_curve(&f, arm);
        let pts = points(&f, &curve);
        let mut generator = None;
        for &pt in &pts {
            let q = mul(&f, &curve, Some(pt), h);
            if q.is_some() && point_order(&f, &curve, q) == ell {
                generator = q;
                break;
            }
        }
        let generator = generator.expect("no large-subgroup generator");
        let scalar = 1 + (0x5eedu64 % (ell - 1));
        let target = mul(&f, &curve, Some(generator), scalar).expect("target O");
        assert!(on_curve(&f, &curve, Some(target)));
        out.push(Setup {
            size: size.to_string(), p, arm: arm.to_string(), curve, order, ell, h,
            generator, target,
        });
    }
    out
}

#[derive(Clone)]
struct Rng(u64);
impl Rng {
    fn next(&mut self) -> u64 {
        self.0 = self.0.wrapping_mul(6364136223846793005).wrapping_add(1442695040888963407);
        self.0 >> 16
    }
}

// Sparse multivariate polynomial with exponent vectors of length n.
#[derive(Clone, Debug)]
struct Poly {
    n: usize,
    terms: BTreeMap<Vec<u32>, u64>,
}
impl Poly {
    fn zero(n: usize) -> Self { Poly { n, terms: BTreeMap::new() } }
    fn constant(n: usize, c: u64) -> Self {
        let mut p = Self::zero(n);
        if c != 0 { p.terms.insert(vec![0; n], c); }
        p
    }
    fn var(n: usize, i: usize) -> Self {
        let mut e = vec![0; n]; e[i] = 1;
        let mut p = Self::zero(n); p.terms.insert(e, 1); p
    }
    fn normalize(&mut self, p: u64) { self.terms.retain(|_, c| { *c %= p; *c != 0 }); }
    fn add(&self, f: &Fp, rhs: &Self) -> Self {
        assert_eq!(self.n, rhs.n);
        let mut out = self.clone();
        for (e, &c) in &rhs.terms {
            let v = f.add(*out.terms.get(e).unwrap_or(&0), c);
            if v == 0 { out.terms.remove(e); } else { out.terms.insert(e.clone(), v); }
        }
        out
    }
    fn neg(&self, f: &Fp) -> Self {
        let mut out = self.clone();
        for c in out.terms.values_mut() { *c = f.neg(*c); }
        out
    }
    fn sub(&self, f: &Fp, rhs: &Self) -> Self { self.add(f, &rhs.neg(f)) }
    fn scale(&self, f: &Fp, c: u64) -> Self {
        let mut out = self.clone();
        for v in out.terms.values_mut() { *v = f.mul(*v, c); }
        out.normalize(f.p); out
    }
    fn mul(&self, f: &Fp, rhs: &Self) -> Self {
        assert_eq!(self.n, rhs.n);
        let mut out = Self::zero(self.n);
        for (e1, &c1) in &self.terms {
            for (e2, &c2) in &rhs.terms {
                let e: Vec<u32> = e1.iter().zip(e2).map(|(&a, &b)| a + b).collect();
                let v = f.add(*out.terms.get(&e).unwrap_or(&0), f.mul(c1, c2));
                if v == 0 { out.terms.remove(&e); } else { out.terms.insert(e, v); }
            }
        }
        out
    }
    fn square(&self, f: &Fp) -> Self { self.mul(f, self) }
    fn coeff_univariate(&self, var: usize, degree: u32) -> Self {
        let mut out = Self::zero(self.n);
        for (e, &c) in &self.terms {
            if e[var] == degree {
                let mut ee = e.clone(); ee[var] = 0;
                out.terms.insert(ee, c);
            }
        }
        out
    }
    fn drop_last(&self) -> Self {
        let mut out = Self::zero(self.n - 1);
        for (e, &c) in &self.terms {
            assert_eq!(e[self.n - 1], 0);
            out.terms.insert(e[..self.n - 1].to_vec(), c);
        }
        out
    }
    fn substitute_last(&self, f: &Fp, value: u64) -> Self {
        let mut out = Self::zero(self.n - 1);
        for (e, &c) in &self.terms {
            let k = e[self.n - 1];
            let cc = f.mul(c, f.pow(value, k as u64));
            let ee = e[..self.n - 1].to_vec();
            let v = f.add(*out.terms.get(&ee).unwrap_or(&0), cc);
            if v == 0 { out.terms.remove(&ee); } else { out.terms.insert(ee, v); }
        }
        out
    }
    fn eval(&self, f: &Fp, values: &[u64]) -> u64 {
        assert_eq!(self.n, values.len());
        let mut r = 0;
        for (e, &c) in &self.terms {
            let mut v = c;
            for (i, &k) in e.iter().enumerate() { v = f.mul(v, f.pow(values[i], k as u64)); }
            r = f.add(r, v);
        }
        r
    }
    fn total_degree(&self) -> u32 { self.terms.keys().map(|e| e.iter().sum()).max().unwrap_or(0) }
    fn randomize_support(&self, f: &Fp, rng: &mut Rng) -> Self {
        let mut out = self.clone();
        for c in out.terms.values_mut() {
            let mut r = 0;
            while r == 0 { r = rng.next() % f.p; }
            *c = r;
        }
        out
    }
    fn msolve(&self) -> String {
        if self.terms.is_empty() { return "0".to_string(); }
        let mut s = String::new();
        for (j, (e, &c)) in self.terms.iter().enumerate() {
            if j > 0 { s.push('+'); }
            write!(s, "{}", c).unwrap();
            for (i, &k) in e.iter().enumerate() {
                if k > 0 { write!(s, "*x{}^{}", i + 1, k).unwrap(); }
            }
        }
        s
    }
}

// S3 on the three specified variable positions in an n-variable polynomial ring.
fn s3(f: &Fp, e: &Curve, n: usize, ids: [usize; 3]) -> Poly {
    let x1 = Poly::var(n, ids[0]);
    let x2 = Poly::var(n, ids[1]);
    let x3 = Poly::var(n, ids[2]);
    let e1 = x1.add(f, &x2).add(f, &x3);
    let e2 = x1.mul(f, &x2).add(f, &x1.mul(f, &x3)).add(f, &x2.mul(f, &x3));
    let e3 = x1.mul(f, &x2).mul(f, &x3);
    let t = e2.sub(f, &Poly::constant(n, e.a));
    let u = e3.add(f, &Poly::constant(n, e.b));
    t.square(f).sub(f, &e1.mul(f, &u).scale(f, 4))
}

// Resultant of two quadratics a X^2+b X+c and d X^2+e X+g:
// (a g-c d)^2 - (a e-b d)(b g-c e).
fn s4(f: &Fp, e: &Curve) -> Poly {
    let left = s3(f, e, 5, [0, 1, 4]);
    let right = s3(f, e, 5, [2, 3, 4]);
    let a = left.coeff_univariate(4, 2);
    let b = left.coeff_univariate(4, 1);
    let c = left.coeff_univariate(4, 0);
    let d = right.coeff_univariate(4, 2);
    let ee = right.coeff_univariate(4, 1);
    let g = right.coeff_univariate(4, 0);
    let t1 = a.mul(f, &g).sub(f, &c.mul(f, &d)).square(f);
    let t2a = a.mul(f, &ee).sub(f, &b.mul(f, &d));
    let t2b = b.mul(f, &g).sub(f, &c.mul(f, &ee));
    let r = t1.sub(f, &t2a.mul(f, &t2b));
    r.drop_last()
}

fn membership(f: &Fp, n: usize, var: usize, roots: &[u64]) -> Poly {
    let mut p = Poly::constant(n, 1);
    let x = Poly::var(n, var);
    for &r in roots {
        p = p.mul(f, &x.sub(f, &Poly::constant(n, r)));
    }
    p
}

fn validate_semaev(f: &Fp, setup: &Setup, trials: usize, out: &mut String) {
    let e = setup.curve;
    let s4p = s4(f, &e);
    let s3p = s3(f, &e, 3, [0, 1, 2]);
    let pts = points(f, &e);
    let mut rng = Rng(0x51ea_e001 ^ setup.p ^ (setup.curve.a << 17) ^ setup.curve.b);
    let mut ok3 = 0;
    let mut ok4 = 0;
    let mut bad3 = 0;
    let mut bad4 = 0;
    let mut attempts = 0;
    while ok4 + bad4 < trials && attempts < 20 * trials {
        attempts += 1;
        let p1 = Some(pts[rng.next() as usize % pts.len()]);
        let p2 = Some(pts[rng.next() as usize % pts.len()]);
        let p3 = Some(pts[rng.next() as usize % pts.len()]);
        if let Some((x1, _)) = p1 {
            if let Some((x2, _)) = p2 {
                let q3 = neg(f, add(f, &e, p1, p2));
                if let Some((x3, _)) = q3 {
                    if s3p.eval(f, &[x1, x2, x3]) == 0 { ok3 += 1; } else { bad3 += 1; }
                }
            }
        }
        let q4 = neg(f, add(f, &e, add(f, &e, p1, p2), p3));
        if let (Some((x1, _)), Some((x2, _)), Some((x3, _)), Some((x4, _))) = (p1, p2, p3, q4) {
            if s4p.eval(f, &[x1, x2, x3, x4]) == 0 { ok4 += 1; } else { bad4 += 1; }
        }
    }
    writeln!(out, "[semaev-validation] p={} arm={} S3_zero={} S3_bad={} S4_zero={} S4_bad={} S4_support={} S4_total_degree={}",
        setup.p, setup.arm, ok3, bad3, ok4, bad4, s4p.terms.len(), s4p.total_degree()).unwrap();
}

#[derive(Clone)]
struct Job {
    name: String,
    size: String,
    p: u64,
    m: usize,
    base_degree: usize,
    base_kind: String,
    arm: String,
    control_of: String,
    support: usize,
    sem_degree: u32,
    input: PathBuf,
    output: PathBuf,
}

fn write_input(dir: &Path, job_stem: &str, p: u64, polys: &[Poly]) -> PathBuf {
    let mut s = String::new();
    let n = polys[0].n;
    for i in 0..n { if i > 0 { s.push(','); } write!(s, "x{}", i + 1).unwrap(); }
    writeln!(s, "\n{}", p).unwrap();
    for (i, poly) in polys.iter().enumerate() {
        if i > 0 { s.push_str(",\n"); }
        s.push_str(&poly.msolve());
    }
    s.push('\n');
    let path = dir.join(format!("{}.ms", job_stem));
    fs::write(&path, s).unwrap();
    path
}

fn cube_root(f: &Fp) -> u64 {
    for t in 2..f.p {
        let z = f.pow(t, (f.p - 1) / 3);
        if z != 1 { assert_eq!(f.pow(z, 3), 1); return z; }
    }
    panic!("no cube root");
}
fn fourth_root(f: &Fp) -> u64 {
    for t in 2..f.p {
        let z = f.pow(t, (f.p - 1) / 4);
        if z != 1 && z != f.p - 1 { assert_eq!(f.mul(z, z), f.p - 1); return z; }
    }
    panic!("no fourth root");
}

fn automorphism_orbit(f: &Fp, setup: &Setup, pt: (u64, u64)) -> BTreeSet<(u64, u64)> {
    let (x, y) = pt;
    let mut orbit = BTreeSet::new();
    match setup.arm.as_str() {
        "j0" => {
            let z = cube_root(f);
            let mut xx = x;
            for _ in 0..3 {
                orbit.insert((xx, y));
                orbit.insert((xx, f.neg(y)));
                xx = f.mul(z, xx);
            }
        }
        "j1728" => {
            let i = fourth_root(f);
            let iy = f.mul(i, y);
            orbit.insert((x, y));
            orbit.insert((f.neg(x), iy));
            orbit.insert((x, f.neg(y)));
            orbit.insert((f.neg(x), f.neg(iy)));
        }
        "generic" => {
            orbit.insert((x, y));
            orbit.insert((x, f.neg(y)));
        }
        _ => unreachable!(),
    }
    orbit
}

fn automorphism_bases(f: &Fp, setup: &Setup, max_u: usize) -> Vec<BTreeSet<(u64, u64)>> {
    let pts = points(f, &setup.curve);
    let full = match setup.arm.as_str() { "j0" => 6, "j1728" => 4, _ => 2 };
    let mut seen = BTreeSet::new();
    let mut bases = Vec::new();
    for &pt in &pts {
        if seen.contains(&pt) { continue; }
        let orbit = automorphism_orbit(f, setup, pt);
        for &q in &orbit {
            assert!(on_curve(f, &setup.curve, Some(q)));
            seen.insert(q);
        }
        if orbit.len() == full { bases.push(orbit); }
        if bases.len() == max_u { break; }
    }
    assert!(bases.len() >= max_u, "not enough full automorphism orbits");
    bases
}

fn subgroup_automorphism_bases(f: &Fp, setup: &Setup, max_u: usize) -> Vec<BTreeSet<(u64, u64)>> {
    let mut subgroup = BTreeSet::new();
    for &pt in &points(f, &setup.curve) {
        if let Some(q) = mul(f, &setup.curve, Some(pt), setup.h) { subgroup.insert(q); }
    }
    let full = match setup.arm.as_str() { "j0" => 6, "j1728" => 4, _ => 2 };
    let mut seen = BTreeSet::new();
    let mut bases = Vec::new();
    for &pt in &subgroup {
        if seen.contains(&pt) { continue; }
        let orbit = automorphism_orbit(f, setup, pt);
        for &q in &orbit { seen.insert(q); }
        if orbit.len() == full && orbit.iter().all(|&q| subgroup.contains(&q)) { bases.push(orbit); }
        if bases.len() == max_u { break; }
    }
    assert!(bases.len() >= max_u, "not enough full subgroup automorphism orbits");
    bases
}

fn build_jobs(root: &Path, setups: &[Setup]) -> Vec<Job> {
    let raw = root.join("raw");
    fs::create_dir_all(&raw).unwrap();
    let mut jobs = Vec::new();
    let mut planted_log = String::new();
    let bs = |size: &str, m: usize| -> usize {
        match (size, m) {
            ("S1", 2) => 4, ("S2", 2) => 6, ("S3", 2) => 8,
            ("S1", 3) => 3, ("S2", 3) => 4, ("S3", 3) => 5,
            _ => unreachable!(),
        }
    };
    for size in ["S1", "S2", "S3"] {
        for m in [2usize, 3] {
            let b = bs(size, m);
            let interval: Vec<u64> = (0..b as u64).collect();
            for setup in setups.iter().filter(|s| s.size == size) {
                let f = Fp::new(setup.p);
                let sem = if m == 2 {
                    s3(&f, &setup.curve, 3, [0, 1, 2]).substitute_last(&f, setup.target.0)
                } else {
                    s4(&f, &setup.curve).substitute_last(&f, setup.target.0)
                };
                let mem: Vec<Poly> = (0..m).map(|i| membership(&f, m, i, &interval)).collect();
                let mut polys = vec![sem.clone()]; polys.extend(mem.clone());
                let stem = format!("{}_interval_m{}_{}", size, m, setup.arm);
                let input = write_input(&raw, &stem, setup.p, &polys);
                jobs.push(Job {
                    name: stem.clone(), size: size.into(), p: setup.p, m, base_degree: b,
                    base_kind: "interval".into(), arm: setup.arm.clone(), control_of: String::new(),
                    support: sem.terms.len(), sem_degree: sem.total_degree(), output: raw.join(format!("{}.out", stem)), input,
                });
                let seed = 0xc001_d00du64 ^ setup.p ^ ((m as u64) << 40) ^ ((b as u64) << 48)
                    ^ match setup.arm.as_str() { "j0" => 0x1111, "j1728" => 0x2222, _ => 0x3333 };
                let random = sem.randomize_support(&f, &mut Rng(seed));
                let mut rpolys = vec![random.clone()]; rpolys.extend(mem);
                let rstem = format!("{}_interval_m{}_{}ctl", size, m, setup.arm);
                let rinput = write_input(&raw, &rstem, setup.p, &rpolys);
                jobs.push(Job {
                    name: rstem.clone(), size: size.into(), p: setup.p, m, base_degree: b,
                    base_kind: "interval".into(), arm: format!("{}ctl", setup.arm), control_of: setup.arm.clone(),
                    support: random.terms.len(), sem_degree: random.total_degree(), output: raw.join(format!("{}.out", rstem)), input: rinput,
                });
            }
            // Representative-restricted full-point-orbit systems, matched U=B.
            for setup in setups.iter().filter(|s| s.size == size) {
                let f = Fp::new(setup.p);
                let orbits = automorphism_bases(&f, setup, b.max(8));
                let roots: Vec<u64> = orbits.iter().take(b).map(|o| o.iter().next().unwrap().0).collect();
                let sem = if m == 2 {
                    s3(&f, &setup.curve, 3, [0, 1, 2]).substitute_last(&f, setup.target.0)
                } else {
                    s4(&f, &setup.curve).substitute_last(&f, setup.target.0)
                };
                let mem: Vec<Poly> = (0..m).map(|i| membership(&f, m, i, &roots)).collect();
                let mut polys = vec![sem.clone()]; polys.extend(mem);
                let stem = format!("{}_repfold_m{}_{}", size, m, setup.arm);
                let input = write_input(&raw, &stem, setup.p, &polys);
                jobs.push(Job {
                    name: stem.clone(), size: size.into(), p: setup.p, m, base_degree: b,
                    base_kind: "repfold".into(), arm: setup.arm.clone(), control_of: String::new(),
                    support: sem.terms.len(), sem_degree: sem.total_degree(), output: raw.join(format!("{}.out", stem)), input,
                });
                if size == "S1" {
                    let mut full_roots = BTreeSet::new();
                    for o in orbits.iter().take(b) { for &(x, _) in o { full_roots.insert(x); } }
                    let full_roots: Vec<u64> = full_roots.into_iter().collect();
                    let mem: Vec<Poly> = (0..m).map(|i| membership(&f, m, i, &full_roots)).collect();
                    let mut polys = vec![sem.clone()]; polys.extend(mem);
                    let stem = format!("{}_fullorbit_m{}_{}", size, m, setup.arm);
                    let input = write_input(&raw, &stem, setup.p, &polys);
                    jobs.push(Job {
                        name: stem.clone(), size: size.into(), p: setup.p, m, base_degree: full_roots.len(),
                        base_kind: "fullorbit".into(), arm: setup.arm.clone(), control_of: String::new(),
                        support: sem.terms.len(), sem_degree: sem.total_degree(), output: raw.join(format!("{}.out", stem)), input,
                    });
                }
                // Post-primary positive case: U full orbits inside the order-ell subgroup,
                // with R equal to the sum of m consecutive canonical representatives.
                let suborbits = subgroup_automorphism_bases(&f, setup, b);
                let reps: Vec<(u64, u64)> = suborbits.iter().map(|o| *o.iter().next().unwrap()).collect();
                let roots: Vec<u64> = reps.iter().map(|p| p.0).collect();
                let mut planted = None;
                for start in 0..=b - m {
                    let mut r = None;
                    for &p in &reps[start..start + m] { r = add(&f, &setup.curve, r, Some(p)); }
                    if r.is_some() { planted = Some((start, r.unwrap())); break; }
                }
                let (start, target) = planted.expect("no non-O planted target");
                let psem = if m == 2 {
                    s3(&f, &setup.curve, 3, [0, 1, 2]).substitute_last(&f, target.0)
                } else {
                    s4(&f, &setup.curve).substitute_last(&f, target.0)
                };
                let planted_x: Vec<u64> = reps[start..start + m].iter().map(|p| p.0).collect();
                assert_eq!(psem.eval(&f, &planted_x), 0, "planted relation does not satisfy Semaev");
                let mem: Vec<Poly> = (0..m).map(|i| membership(&f, m, i, &roots)).collect();
                let mut polys = vec![psem.clone()]; polys.extend(mem);
                let stem = format!("{}_planted_m{}_{}", size, m, setup.arm);
                let input = write_input(&raw, &stem, setup.p, &polys);
                writeln!(planted_log, "[planted] size={} p={} m={} arm={} U={} start={} R=({},{}) relation_x={:?} semeval=0",
                    size, setup.p, m, setup.arm, b, start, target.0, target.1, planted_x).unwrap();
                jobs.push(Job {
                    name: stem.clone(), size: size.into(), p: setup.p, m, base_degree: b,
                    base_kind: "planted_repfold".into(), arm: setup.arm.clone(), control_of: String::new(),
                    support: psem.terms.len(), sem_degree: psem.total_degree(), output: raw.join(format!("{}.out", stem)), input,
                });
            }
        }
    }
    fs::write(root.join("planted_targets.txt"), planted_log).unwrap();
    jobs
}

#[derive(Debug)]
struct MatRecord { degree: Option<u32>, rows: u64, cols: u64, selected: Option<u64>, pairs: Option<u64>, kind: String }

fn parse_matrix_line(line: &str) -> Option<MatRecord> {
    let t = line.trim();
    let is_step = t.as_bytes().first().map(|c| c.is_ascii_digit()).unwrap_or(false);
    let is_final = t.starts_with("reduce final basis");
    if !is_step && !is_final { return None; }
    let tok: Vec<&str> = t.split_whitespace().collect();
    let xpos = tok.iter().position(|&s| s == "x")?;
    if xpos == 0 || xpos + 1 >= tok.len() { return None; }
    let rows = tok[xpos - 1].parse().ok()?;
    let cols = tok[xpos + 1].parse().ok()?;
    if is_step {
        Some(MatRecord {
            degree: tok[0].parse().ok(), rows, cols,
            selected: tok.get(1).and_then(|s| s.parse().ok()),
            pairs: tok.get(2).and_then(|s| s.parse().ok()), kind: "f4".into(),
        })
    } else {
        Some(MatRecord { degree: None, rows, cols, selected: None, pairs: None, kind: "final_reduce".into() })
    }
}
fn parse_number_after(log: &str, key: &str) -> Option<u64> {
    for line in log.lines() {
        if line.contains(key) {
            let tail = line.split(key).nth(1)?;
            for word in tail.split_whitespace() {
                let clean = word.trim_matches(|c: char| !c.is_ascii_digit());
                if !clean.is_empty() { if let Ok(v) = clean.parse() { return Some(v); } }
            }
        }
    }
    None
}
fn parse_time_stderr(s: &str) -> (String, Option<u64>) {
    let mut wall = String::new();
    let mut rss = None;
    for line in s.lines() {
        if line.contains("Elapsed (wall clock) time") {
            if let Some(v) = line.split(':').last() { wall = v.trim().to_string(); }
            // The value itself contains colons; use the fixed label suffix instead.
            if let Some(pos) = line.find("): ") { wall = line[pos + 3..].trim().to_string(); }
        }
        if line.contains("Maximum resident set size (kbytes):") {
            if let Some(v) = line.split(':').last() { rss = v.trim().parse().ok(); }
        }
    }
    (wall, rss)
}
fn json_escape(s: &str) -> String { s.replace('\\', "\\\\").replace('"', "\\\"") }

fn run_job(job: &Job) -> String {
    let log_path = job.input.with_extension("log");
    let time_path = job.input.with_extension("time");
    let result_path = job.input.with_extension("result.json");
    let start = Instant::now();
    let output = Command::new("/usr/bin/timeout")
        .arg("--signal=KILL").arg("1200")
        .arg("/usr/bin/time").arg("-v")
        .arg("/usr/bin/prlimit").arg("--as=17179869184").arg("--")
        .arg("/usr/bin/msolve")
        .arg("-f").arg(&job.input)
        .arg("-o").arg(&job.output)
        .arg("-t").arg("1").arg("-v").arg("2").arg("-g").arg("2")
        .output().expect("failed to spawn timeout/time/msolve");
    let harness_elapsed = start.elapsed().as_secs_f64();
    let stdout = String::from_utf8_lossy(&output.stdout).into_owned();
    let stderr = String::from_utf8_lossy(&output.stderr).into_owned();
    fs::write(&log_path, &stdout).unwrap();
    fs::write(&time_path, &stderr).unwrap();
    let mut matrices = Vec::new();
    for line in stdout.lines() { if let Some(m) = parse_matrix_line(line) { matrices.push(m); } }
    let max_degree = matrices.iter().filter_map(|m| m.degree).max();
    let work: u128 = matrices.iter().map(|m| m.rows as u128 * m.cols as u128).sum();
    let rows: u64 = matrices.iter().map(|m| m.rows).sum();
    let cols: u64 = matrices.iter().map(|m| m.cols).sum();
    let selected: u64 = matrices.iter().filter_map(|m| m.selected).sum();
    let (wall, rss) = parse_time_stderr(&stderr);
    let code = output.status.code().unwrap_or(-1);
    let status = if output.status.success() { "ok".to_string() }
        else if code == 124 || code == 137 { "timeout".to_string() }
        else { "error".to_string() };
    let basis_len = parse_number_after(&stdout, "size of basis");
    let basis_terms = parse_number_after(&stdout, "#terms in basis");
    let rows_reduced = parse_number_after(&stdout, "#rows reduced");
    let zero_reductions = parse_number_after(&stdout, "#zero reductions");
    let pairs_reduced = parse_number_after(&stdout, "#pairs reduced");
    let mut matrix_json = String::from("[");
    for (i, m) in matrices.iter().enumerate() {
        if i > 0 { matrix_json.push(','); }
        write!(matrix_json, "{{\"degree\":{},\"rows\":{},\"cols\":{},\"selected\":{},\"pairs\":{},\"kind\":\"{}\"}}",
            m.degree.map(|v| v.to_string()).unwrap_or("null".into()), m.rows, m.cols,
            m.selected.map(|v| v.to_string()).unwrap_or("null".into()),
            m.pairs.map(|v| v.to_string()).unwrap_or("null".into()), m.kind).unwrap();
    }
    matrix_json.push(']');
    let json = format!("{{\"name\":\"{}\",\"size\":\"{}\",\"p\":{},\"m\":{},\"base_degree\":{},\"base_kind\":\"{}\",\"arm\":\"{}\",\"control_of\":\"{}\",\"support\":{},\"sem_degree\":{},\"status\":\"{}\",\"exit_code\":{},\"max_step_degree\":{},\"matrix_count\":{},\"work_rows_times_cols\":{},\"sum_rows\":{},\"sum_cols\":{},\"selected_pairs\":{},\"wall_time\":\"{}\",\"harness_elapsed_seconds\":{:.6},\"max_rss_kb\":{},\"basis_len\":{},\"basis_terms\":{},\"rows_reduced\":{},\"zero_reductions\":{},\"pairs_reduced\":{},\"matrices\":{},\"input\":\"{}\",\"output\":\"{}\"}}\n",
        json_escape(&job.name), job.size, job.p, job.m, job.base_degree, job.base_kind, job.arm, job.control_of,
        job.support, job.sem_degree, status, code,
        max_degree.map(|v| v.to_string()).unwrap_or("null".into()), matrices.len(), work, rows, cols, selected,
        wall, harness_elapsed, rss.map(|v| v.to_string()).unwrap_or("null".into()),
        basis_len.map(|v| v.to_string()).unwrap_or("null".into()), basis_terms.map(|v| v.to_string()).unwrap_or("null".into()),
        rows_reduced.map(|v| v.to_string()).unwrap_or("null".into()), zero_reductions.map(|v| v.to_string()).unwrap_or("null".into()),
        pairs_reduced.map(|v| v.to_string()).unwrap_or("null".into()), matrix_json,
        json_escape(&job.input.to_string_lossy()), json_escape(&job.output.to_string_lossy()));
    fs::write(&result_path, &json).unwrap();
    json
}

fn mobius_image(f: &Fp, a: u64, b: u64, c: u64, d: u64, x: Option<u64>) -> Option<u64> {
    match x {
        None => if c == 0 { None } else { Some(f.div(a, c)) },
        Some(x) => {
            let den = f.add(f.mul(c, x), d);
            if den == 0 { None } else { Some(f.div(f.add(f.mul(a, x), b), den)) }
        }
    }
}
fn mobius_stabilizer(f: &Fp, branch: &[Option<u64>; 4]) -> Vec<(u64, u64, u64, u64)> {
    let set: BTreeSet<Option<u64>> = branch.iter().copied().collect();
    assert_eq!(set.len(), 4);
    let mut maps = Vec::new();
    let mut test = |a, b, c, d| {
        if branch.iter().all(|&x| set.contains(&mobius_image(f, a, b, c, d, x))) {
            maps.push((a, b, c, d));
        }
    };
    // c=0, normalize d=1; determinant a != 0.
    for a in 1..f.p { for b in 0..f.p { test(a, b, 0, 1); } }
    // c != 0, normalize c=1; determinant a*d-b != 0.
    for a in 0..f.p {
        for d in 0..f.p {
            let forbidden = f.mul(a, d);
            for b in 0..f.p { if b != forbidden { test(a, b, 1, d); } }
        }
    }
    maps
}
fn run_mobius(root: &Path) {
    let mut out = String::new();
    for p in [109u64, 157] {
        let f = Fp::new(p);
        let z = cube_root(&f);
        let z2 = f.mul(z, z);
        let cases = vec![
            ("j0", Curve { a: 0, b: p - 1 }, [Some(1), Some(z), Some(z2), None]),
            ("j1728", Curve { a: p - 1, b: 0 }, [Some(0), Some(1), Some(p - 1), None]),
            ("generic", Curve { a: p - 7, b: 6 }, [Some(1), Some(2), Some(p - 3), None]),
        ];
        for (arm, curve, branch) in cases {
            for &r in branch.iter().flatten() {
                assert_eq!(f.add(f.add(f.pow(r, 3), f.mul(curve.a, r)), curve.b), 0);
            }
            let maps = mobius_stabilizer(&f, &branch);
            writeln!(out, "[mobius] p={} arm={} curve_a={} curve_b={} branch={:?} order={} expected={}",
                p, arm, curve.a, curve.b, branch, maps.len(), match arm { "j0" => 12, "j1728" => 8, _ => 4 }).unwrap();
            for (a, b, c, d) in maps {
                writeln!(out, "  map a={} b={} c={} d={} : x -> ({}*x+{})/({}*x+{})", a, b, c, d, a, b, c, d).unwrap();
            }
            match arm {
                "j0" => writeln!(out, "  curve-aut x-action: x -> {}*x (order 3); sign acts trivially on x", z).unwrap(),
                "j1728" => writeln!(out, "  curve-aut x-action: x -> -x (order 2); sign acts trivially on x").unwrap(),
                _ => writeln!(out, "  curve-aut x-action: identity; sign acts trivially on x").unwrap(),
            }
        }
    }
    fs::write(root.join("mobius.txt"), out).unwrap();
}

fn run_folds(root: &Path, setups: &[Setup]) {
    let mut out = String::from("size,p,arm,U,raw_point_atoms,folded_point_unknowns,raw_x_atoms,folded_x_unknowns,full_orbit_size,small_orbits_excluded\n");
    let mut detail = String::new();
    for setup in setups {
        let f = Fp::new(setup.p);
        let orbits = automorphism_bases(&f, setup, 8);
        let full = match setup.arm.as_str() { "j0" => 6, "j1728" => 4, _ => 2 };
        // Homomorphism sanity check for the generating automorphism on 16 deterministic pairs.
        let pts = points(&f, &setup.curve);
        let auto = |p: Pt| -> Pt {
            p.map(|(x, y)| match setup.arm.as_str() {
                "j0" => (f.mul(cube_root(&f), x), y),
                "j1728" => (f.neg(x), f.mul(fourth_root(&f), y)),
                _ => (x, f.neg(y)),
            })
        };
        let mut hom_ok = true;
        for &p in pts.iter().take(4) { for &q in pts.iter().take(4) {
            if auto(add(&f, &setup.curve, Some(p), Some(q))) != add(&f, &setup.curve, auto(Some(p)), auto(Some(q))) { hom_ok = false; }
        }}
        writeln!(detail, "[automorphism-check] p={} arm={} generator_homomorphism_16_pairs={}", setup.p, setup.arm, hom_ok).unwrap();
        for u in [3usize, 4, 5, 6, 8] {
            let selected = &orbits[..u];
            let raw_points: usize = selected.iter().map(|o| o.len()).sum();
            let mut raw_x = BTreeSet::new();
            let mut folded_x = BTreeSet::new();
            for o in selected {
                for &(x, _) in o { raw_x.insert(x); }
                folded_x.insert(o.iter().next().unwrap().0);
            }
            writeln!(out, "{},{},{},{},{},{},{},{},{},0", setup.size, setup.p, setup.arm, u,
                raw_points, u, raw_x.len(), folded_x.len(), full).unwrap();
        }
    }
    fs::write(root.join("folds.csv"), out).unwrap();
    fs::write(root.join("automorphism_checks.txt"), detail).unwrap();
}

fn write_setup(root: &Path, setups: &[Setup]) {
    let mut out = String::new();
    for s in setups {
        writeln!(out, "[setup] size={} p={} arm={} A={} B={} #E={} ell={} h={} ell_over_p={:.6} G=({},{}) R=({},{}) relaxed={}",
            s.size, s.p, s.arm, s.curve.a, s.curve.b, s.order, s.ell, s.h, s.ell as f64 / s.p as f64,
            s.generator.0, s.generator.1, s.target.0, s.target.1, !(s.ell >= s.p / 4 && s.h <= 16)).unwrap();
        validate_semaev(&Fp::new(s.p), s, 64, &mut out);
    }
    fs::write(root.join("setup.txt"), out).unwrap();
}

fn write_manifest(root: &Path, jobs: &[Job]) {
    let mut out = String::from("name,size,p,m,base_degree,base_kind,arm,control_of,support,sem_degree,input\n");
    for j in jobs {
        writeln!(out, "{},{},{},{},{},{},{},{},{},{},{}", j.name, j.size, j.p, j.m, j.base_degree,
            j.base_kind, j.arm, j.control_of, j.support, j.sem_degree, j.input.display()).unwrap();
    }
    fs::write(root.join("manifest.csv"), out).unwrap();
}

fn feasible_arm(f: &Fp, arm: &str) -> bool {
    let mut good = |e: Curve| {
        if f.add(f.mul(4, f.pow(e.a, 3)), f.mul(27, f.mul(e.b, e.b))) == 0 { return false; }
        let n = points(f, &e).len() as u64 + 1;
        let (ell, h) = largest_prime_split(n);
        ell >= f.p / 4 && h <= 16
    };
    match arm {
        "j0" => (1..=512).any(|b| good(Curve { a: 0, b })),
        "j1728" => (1..=512).any(|a| good(Curve { a, b: 0 })),
        _ => (1..=32).any(|a| (1..=128).any(|b| good(Curve { a, b }))),
    }
}

fn find_feasible_primes() {
    for target in [1000u64, 10000, 100000] {
        let mut found = None;
        for p in (target + 1..target + 10000).filter(|&q| q % 12 == 1 && is_prime(q)) {
            eprintln!("feasibility probe p={}", p);
            let f = Fp::new(p);
            if feasible_arm(&f, "j0") && feasible_arm(&f, "j1728") && feasible_arm(&f, "generic") {
                found = Some(p);
                break;
            }
        }
        println!("target={} feasible_p={}", target, found.expect("no feasible prime in range"));
    }
}

fn main() {
    let args: Vec<String> = std::env::args().collect();
    let mode = args.get(1).map(|s| s.as_str()).unwrap_or("check");
    let filter = args.get(2).cloned();
    let root = PathBuf::from("/home/adamburan/work/torsion_ic_20261210/specialj");
    if mode == "findp" { find_feasible_primes(); return; }
    fs::create_dir_all(root.join("raw")).unwrap();
    let mut setups = Vec::new();
    for (size, p) in [("S1", 1021u64), ("S2", 10093), ("S3", 100129)] {
        setups.extend(make_setup(size, p));
    }
    write_setup(&root, &setups);
    run_mobius(&root);
    run_folds(&root, &setups);
    let jobs = build_jobs(&root, &setups);
    write_manifest(&root, &jobs);
    if mode == "check" {
        println!("setup, Semaev validation, Mobius, folds, and {} generated inputs complete", jobs.len());
        return;
    }
    if mode != "run" { panic!("mode must be check or run"); }
    let results_path = root.join("results.jsonl");
    for job in &jobs {
        if let Some(filter) = &filter { if !job.name.contains(filter) { continue; } }
        let result_path = job.input.with_extension("result.json");
        if result_path.exists() {
            println!("SKIP existing {}", job.name);
            continue;
        }
        println!("RUN {}", job.name);
        let json = run_job(job);
        fs::OpenOptions::new().create(true).append(true).open(&results_path).unwrap().write_all(json.as_bytes()).unwrap();
        println!("DONE {}", job.name);
    }
}

use std::io::Write as _;
