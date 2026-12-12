// Exact m=2 residual sweep with single-large-prime partial relations.
// Prime-order and full-Z/8-torsion-quotient ladders.  No external crates.
use std::collections::{HashMap, HashSet};
use std::fmt::Write as _;
use std::time::{Duration, Instant};

const CELL_LIMIT: Duration = Duration::from_secs(20 * 60);
const TARGET_CAP: u64 = 2_000_000;

#[derive(Clone)]
struct Fp {
    p: u64,
    sqrt: Vec<i32>,
}
impl Fp {
    fn arith(p: u64) -> Self {
        assert!(p < (1u64 << 32));
        Fp { p, sqrt: Vec::new() }
    }
    fn new(p: u64) -> Self {
        assert!(p < (1u64 << 32));
        let mut sqrt = vec![-1i32; p as usize];
        for v in 0..p {
            let s = (v * v % p) as usize;
            if sqrt[s] == -1 {
                sqrt[s] = v as i32;
            }
        }
        Fp { p, sqrt }
    }
    fn add(&self, a: u64, b: u64) -> u64 {
        let s = a + b;
        if s >= self.p { s - self.p } else { s }
    }
    fn sub(&self, a: u64, b: u64) -> u64 {
        if a >= b { a - b } else { a + self.p - b }
    }
    fn mul(&self, a: u64, b: u64) -> u64 {
        // All experiment fields are below 2^32.
        (a * b) % self.p
    }
    fn neg(&self, a: u64) -> u64 {
        if a == 0 { 0 } else { self.p - a }
    }
    fn pow(&self, mut a: u64, mut e: u64) -> u64 {
        let mut r = 1u64;
        while e > 0 {
            if e & 1 == 1 { r = self.mul(r, a); }
            a = self.mul(a, a);
            e >>= 1;
        }
        r
    }
    fn inv(&self, a: u64) -> u64 {
        assert!(a != 0);
        self.pow(a, self.p - 2)
    }
    fn div(&self, a: u64, b: u64) -> u64 {
        self.mul(a, self.inv(b))
    }
    fn is_square(&self, a: u64) -> bool {
        a == 0 || self.sqrt[a as usize] >= 0
    }
}

// y^2 = x^3 + a x^2 + b x + c; None = O.
#[derive(Clone, Copy, Debug)]
struct WC { a: u64, b: u64, c: u64 }
type Pt = Option<(u64, u64)>;

fn w_neg(f: &Fp, p: Pt) -> Pt {
    p.map(|(x, y)| (x, f.neg(y)))
}
fn w_add(f: &Fp, e: &WC, p1: Pt, p2: Pt) -> Pt {
    match (p1, p2) {
        (None, q) => q,
        (q, None) => q,
        (Some((x1, y1)), Some((x2, y2))) => {
            if x1 == x2 && f.add(y1, y2) == 0 {
                return None;
            }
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
fn w_add_count(f: &Fp, e: &WC, p1: Pt, p2: Pt, ops: &mut u64) -> Pt {
    *ops += 1;
    w_add(f, e, p1, p2)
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
fn w_mul_count(f: &Fp, e: &WC, p: Pt, mut n: u64, ops: &mut u64) -> Pt {
    let mut r = None;
    let mut b = p;
    while n > 0 {
        if n & 1 == 1 { r = w_add_count(f, e, r, b, ops); }
        b = w_add_count(f, e, b, b, ops);
        n >>= 1;
    }
    r
}

fn count_points(f: &Fp, e: &WC) -> (u64, Vec<(u64, u64)>) {
    let mut n = 1u64;
    let mut first = Vec::new();
    for x in 0..f.p {
        let x2 = f.mul(x, x);
        let rhs = f.add(f.add(f.add(f.mul(x2, x), f.mul(e.a, x2)), f.mul(e.b, x)), e.c);
        let r = f.sqrt[rhs as usize];
        if r >= 0 {
            let y = r as u64;
            let oy = f.neg(y);
            n += if oy == y { 1 } else { 2 };
            if first.len() < 64 {
                first.push((x, y));
                if oy != y && first.len() < 64 { first.push((x, oy)); }
            }
        }
    }
    (n, first)
}

fn is_prime(n: u64) -> bool {
    if n < 2 { return false; }
    for p in [2u64, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37] {
        if n % p == 0 { return n == p; }
    }
    let mut d = n - 1;
    let mut s = 0;
    while d % 2 == 0 { d /= 2; s += 1; }
    // Deterministic for u64.
    for a in [2u64, 325, 9375, 28178, 450775, 9780504, 1795265022] {
        if a % n == 0 { continue; }
        let mut x = mod_pow(a % n, d, n);
        if x == 1 || x == n - 1 { continue; }
        let mut witness = true;
        for _ in 1..s {
            x = ((x as u128 * x as u128) % n as u128) as u64;
            if x == n - 1 { witness = false; break; }
        }
        if witness { return false; }
    }
    true
}
fn mod_pow(mut a: u64, mut e: u64, n: u64) -> u64 {
    let mut r = 1u64;
    while e > 0 {
        if e & 1 == 1 { r = ((r as u128 * a as u128) % n as u128) as u64; }
        a = ((a as u128 * a as u128) % n as u128) as u64;
        e >>= 1;
    }
    r
}

#[derive(Clone)]
struct PrimeCurve {
    p: u64,
    e: WC,
    n: u64,
    g: Pt,
}
#[derive(Clone)]
struct TorsionCurve {
    p: u64,
    d: u64,
    e: WC,
    n: u64,
    l: u64,
    wt8: Pt,
    g: Pt,
}

fn near(n: u64, target: u64) -> bool {
    let lo = target * 9 / 10;
    let hi = target * 11 / 10;
    n >= lo && n <= hi
}

fn hasse_order_with_generator(f: &Fp, e: &WC, g: Pt) -> Option<u64> {
    // If E has prime order, every non-O g generates it and BSGS finds #E in the
    // Hasse interval.  A returned value is only a candidate; acceptance below is
    // always certified by a complete exact point count.
    let p = f.p;
    let s = (p as f64).sqrt() as u64;
    let lo = p + 1 - 2 * s;
    let hi = p + 1 + 2 * s;
    let len = hi - lo;
    let mut m = (len as f64).sqrt() as u64 + 1;
    while m * m < len + 1 { m += 1; }
    let mut babies: HashMap<Pt, u64> = HashMap::new();
    let mut cur: Pt = None;
    for j in 0..m {
        babies.entry(cur).or_insert(j);
        cur = w_add(f, e, cur, g);
    }
    let target = w_neg(f, w_mul(f, e, g, lo));
    let step = w_neg(f, w_mul(f, e, g, m));
    let mut giant = target;
    for i in 0..=m {
        if let Some(&j) = babies.get(&giant) {
            let k = i * m + j;
            if k <= len {
                let n = lo + k;
                if w_mul(f, e, g, n).is_none() { return Some(n); }
            }
        }
        giant = w_add(f, e, giant, step);
    }
    None
}

fn first_point(f: &Fp, e: &WC) -> Pt {
    for x in 0..f.p {
        let x2 = f.mul(x, x);
        let rhs = f.add(f.add(f.add(f.mul(x2, x), f.mul(e.a, x2)), f.mul(e.b, x)), e.c);
        let y = f.sqrt[rhs as usize];
        if y >= 0 { return Some((x, y as u64)); }
    }
    None
}

fn find_prime_curve(target: u64, out: &mut String) -> Option<PrimeCurve> {
    let start = Instant::now();
    let lo = (target * 9 / 10).max(7);
    let hi = target * 11 / 10;
    let mut p_tried = 0u64;
    let mut curves = 0u64;
    for p in lo..=hi {
        if !is_prime(p) { continue; }
        p_tried += 1;
        let f = Fp::new(p);
        for aa in 0..4u64 {
            for bb in 1..400u64 {
                let e = WC { a: 0, b: aa % p, c: bb % p };
                if f.add(f.mul(4, f.pow(aa, 3)), f.mul(27, f.mul(bb, bb))) == 0 { continue; }
                curves += 1;
                let g = first_point(&f, &e);
                let candidate = hasse_order_with_generator(&f, &e, g);
                if let Some(n) = candidate.filter(|&n| near(n, target) && is_prime(n)) {
                    // Exact certification of the accepted curve, not a heuristic count.
                    let (exact_n, _) = count_points(&f, &e);
                    assert_eq!(exact_n, n);
                    writeln!(out, "[setup] kind=prime target={} p={} a=0 b={} c={} N={} primes_tried={} curves_tested_BSGS={} exact_count_confirmed=true seconds={:.3}",
                        target, p, aa, bb, n, p_tried, curves, start.elapsed().as_secs_f64()).unwrap();
                    return Some(PrimeCurve { p, e, n, g });
                }
                if start.elapsed() >= CELL_LIMIT {
                    writeln!(out, "[setup-unfinished] kind=prime target={} primes_tried={} curves_tested_BSGS={} seconds={:.3}",
                        target, p_tried, curves, start.elapsed().as_secs_f64()).unwrap();
                    return None;
                }
            }
        }
    }
    writeln!(out, "[setup-unfinished] kind=prime target={} reason=no_curve primes_tried={} curves_tested_BSGS={} seconds={:.3}",
        target, p_tried, curves, start.elapsed().as_secs_f64()).unwrap();
    None
}

// Edwards x^2+y^2=1+d x^2 y^2 to Weierstrass, copied from the exact torsion harness.
#[derive(Clone, Copy)]
struct Ed { d: u64 }
fn ed_to_w(f: &Fp, c: &Ed) -> (WC, u64, u64) {
    let dd = f.sub(1, c.d);
    let a = f.div(f.mul(2, f.add(1, c.d)), dd);
    let b = f.div(4, dd);
    (WC { a: f.mul(a, b), b: f.mul(b, b), c: 0 }, a, b)
}

fn torsion_from_points(f: &Fp, d: u64, e: WC, n: u64, first: &[(u64, u64)]) -> Option<TorsionCurve> {
    if n % 8 != 0 { return None; }
    let l = n / 8;
    if !is_prime(l) { return None; }
    let mut wt8 = None;
    let mut g = None;
    for &pt in first {
        let p = Some(pt);
        if wt8.is_none() {
            let c = w_mul(f, &e, p, l);
            if c.is_some() && w_mul(f, &e, c, 8).is_none() && w_mul(f, &e, c, 4).is_some() {
                wt8 = c;
            }
        }
        if g.is_none() {
            let c = w_mul(f, &e, p, 8);
            if c.is_some() && w_mul(f, &e, c, l).is_none() {
                g = c;
            }
        }
        if wt8.is_some() && g.is_some() { break; }
    }
    if wt8.is_none() || g.is_none() { return None; }
    Some(TorsionCurve { p: f.p, d, e, n, l, wt8, g })
}

fn fixed_torsion_curve(p: u64, d: u64, out: &mut String) -> Option<TorsionCurve> {
    let start = Instant::now();
    let f = Fp::new(p);
    let (e, _, _) = ed_to_w(&f, &Ed { d });
    let (n, first) = count_points(&f, &e);
    let ans = torsion_from_points(&f, d, e, n, &first).filter(|c| near(c.n, n));
    writeln!(out, "[setup] kind=torsion-fixed p={} d={} N={} l={} found={} seconds={:.3}",
        p, d, n, n / 8, ans.is_some(), start.elapsed().as_secs_f64()).unwrap();
    ans
}

fn find_torsion_curve(target: u64, out: &mut String) -> Option<TorsionCurve> {
    let start = Instant::now();
    let lo = (target * 9 / 10).max(3001);
    let hi = target * 11 / 10;
    let mut p_tried = 0u64;
    let mut curves = 0u64;
    for p in lo..=hi {
        if !is_prime(p) { continue; }
        p_tried += 1;
        let f = Fp::new(p);
        for d in 2..600u64 {
            if f.is_square(d) { continue; }
            let (e, _, _) = ed_to_w(&f, &Ed { d });
            let (n, first) = count_points(&f, &e);
            curves += 1;
            if near(n, target) {
                if let Some(c) = torsion_from_points(&f, d, e, n, &first) {
                    writeln!(out, "[setup] kind=torsion target={} p={} d={} N={} l={} primes_tried={} curves_counted={} seconds={:.3}",
                        target, p, d, n, c.l, p_tried, curves, start.elapsed().as_secs_f64()).unwrap();
                    return Some(c);
                }
            }
            if start.elapsed() >= CELL_LIMIT {
                writeln!(out, "[setup-unfinished] kind=torsion target={} primes_tried={} curves_counted={} seconds={:.3}",
                    target, p_tried, curves, start.elapsed().as_secs_f64()).unwrap();
                return None;
            }
        }
    }
    writeln!(out, "[setup-unfinished] kind=torsion target={} reason=no_curve primes_tried={} curves_counted={} seconds={:.3}",
        target, p_tried, curves, start.elapsed().as_secs_f64()).unwrap();
    None
}

// Velu 2-isogeny chain for the full cyclic Z/8 quotient.
#[derive(Clone, Copy)]
struct Iso2 { t0: u64, a2: u64, b2: u64 }
impl Iso2 {
    fn new(f: &Fp, src: &WC, t0: u64) -> Self {
        let a2 = f.add(src.a, f.mul(3, t0));
        let b2 = f.add(f.add(src.b, f.mul(f.mul(2, src.a), t0)), f.mul(3, f.mul(t0, t0)));
        Iso2 { t0, a2, b2 }
    }
    fn target(&self, f: &Fp) -> WC {
        WC { a: self.a2, b: f.neg(f.mul(4, self.b2)), c: f.neg(f.mul(f.mul(4, self.a2), self.b2)) }
    }
    fn map(&self, f: &Fp, pt: Pt) -> Pt {
        match pt {
            None => None,
            Some((x, y)) => {
                let z = f.sub(x, self.t0);
                if z == 0 { return None; }
                let xp = f.add(z, f.div(self.b2, z));
                let yp = f.mul(y, f.sub(1, f.div(self.b2, f.mul(z, z))));
                Some((xp, yp))
            }
        }
    }
}
#[derive(Clone)]
struct Quot { steps: Vec<Iso2>, target: WC }
impl Quot {
    fn map(&self, f: &Fp, mut pt: Pt) -> Pt {
        for s in &self.steps { pt = s.map(f, pt); }
        pt
    }
}
fn quotient8(f: &Fp, src: &WC, gen: Pt) -> Quot {
    assert!(gen.is_some() && w_mul(f, src, gen, 8).is_none() && w_mul(f, src, gen, 4).is_some());
    let mut steps = Vec::new();
    let mut cur = *src;
    let mut q = gen;
    let mut ord = 8u64;
    for _ in 0..3 {
        let ker = w_mul(f, &cur, q, ord / 2);
        let (kx, ky) = ker.expect("kernel");
        assert_eq!(ky, 0);
        let st = Iso2::new(f, &cur, kx);
        q = st.map(f, q);
        cur = st.target(f);
        ord /= 2;
        steps.push(st);
    }
    Quot { steps, target: cur }
}

#[derive(Clone)]
struct Rng(u64);
impl Rng {
    fn next(&mut self) -> u64 {
        self.0 = self.0.wrapping_add(0x9e3779b97f4a7c15);
        let mut z = self.0;
        z = (z ^ (z >> 30)).wrapping_mul(0xbf58476d1ce4e5b9);
        z = (z ^ (z >> 27)).wrapping_mul(0x94d049bb133111eb);
        z ^ (z >> 31)
    }
    fn below(&mut self, n: u64) -> u64 {
        assert!(n > 0);
        let threshold = n.wrapping_neg() % n;
        loop {
            let x = self.next();
            if x >= threshold { return x % n; }
        }
    }
}

#[derive(Clone)]
struct BasePoint { pt: Pt, log: u64 }
struct GroupInstance {
    label: String,
    ladder: String,
    p: u64,
    d: Option<u64>,
    cofactor_n: u64,
    l: u64,
    e: WC,
    g: Pt,
    q_secret: u64,
    q: Pt,
}

fn prime_instance(c: PrimeCurve, bits: u32) -> GroupInstance {
    let f = Fp::arith(c.p);
    let q_secret = 1 + (0x51a7_3c91_2d44_890bu64 % (c.n - 1));
    let q = w_mul(&f, &c.e, c.g, q_secret);
    GroupInstance {
        label: format!("prime-b{}", bits), ladder: "prime".into(), p: c.p, d: None,
        cofactor_n: c.n, l: c.n, e: c.e, g: c.g, q_secret, q,
    }
}
fn quotient_instance(c: TorsionCurve, bits: u32, toy: bool) -> GroupInstance {
    let f = Fp::arith(c.p);
    let quot = quotient8(&f, &c.e, c.wt8);
    let g = quot.map(&f, c.g);
    assert!(g.is_some() && w_mul(&f, &quot.target, g, c.l).is_none());
    // Homomorphism sanity on deterministic subgroup multiples.
    for j in 1..8u64 {
        let a = w_mul(&f, &c.e, c.g, j);
        let b = w_mul(&f, &c.e, c.g, j + 1);
        let lhs = quot.map(&f, w_add(&f, &c.e, a, b));
        let rhs = w_add(&f, &quot.target, quot.map(&f, a), quot.map(&f, b));
        assert_eq!(lhs, rhs);
    }
    let q_secret = 1 + (0x51a7_3c91_2d44_890bu64 % (c.l - 1));
    let q = w_mul(&f, &quot.target, g, q_secret);
    GroupInstance {
        label: if toy { "toy-Z8-quotient".into() } else { format!("Z8-quotient-total-b{}", bits) },
        ladder: if toy { "toy-quotient".into() } else { "torsion".into() },
        p: c.p, d: Some(c.d), cofactor_n: c.n, l: c.l, e: quot.target, g, q_secret, q,
    }
}

fn make_base(f: &Fp, ins: &GroupInstance, b: usize) -> Vec<BasePoint> {
    let mut rng = Rng(0xba5e_0000 ^ ins.l ^ ((ins.p as u64) << 17));
    let mut seen = HashSet::new();
    let mut base = Vec::new();
    while base.len() < b {
        let log = 1 + rng.below(ins.l - 1);
        let pt = w_mul(f, &ins.e, ins.g, log);
        let (x, y) = pt.unwrap();
        let ny = f.neg(y);
        let (canon_y, canon_log) = if y <= ny { (y, log) } else { (ny, ins.l - log) };
        if seen.insert(x) {
            base.push(BasePoint { pt: Some((x, canon_y)), log: canon_log });
        }
    }
    base
}

fn nearest_cuberoot(n: u64) -> usize {
    let mut r = (n as f64).cbrt().round() as u64;
    while r * r * r > n { r -= 1; }
    while (r + 1) * (r + 1) * (r + 1) <= n { r += 1; }
    // The loops above find floor; choose nearest by distance to the two cubes.
    let lo = r;
    let hi = r + 1;
    let best = if n.abs_diff(lo * lo * lo) <= n.abs_diff(hi * hi * hi) { lo } else { hi };
    best.max(8) as usize
}

#[derive(Clone, Copy, PartialEq)]
enum Arm { Plain, Single }
impl Arm { fn name(self) -> &'static str { match self { Arm::Plain => "plain", Arm::Single => "single-LP" } } }

#[derive(Clone)]
struct Partial { a: u64, b: u64, sign: u64, v: usize }

struct RankAudit {
    l: u64,
    basis: Vec<Option<Vec<u64>>>,
    rank: usize,
}
impl RankAudit {
    fn new(l: u64, b: usize) -> Self {
        RankAudit { l, basis: vec![None; b + 1], rank: 0 }
    }
    fn insert(&mut self, mut row: Vec<u64>) -> bool {
        let ncoef = self.basis.len();
        for c in 0..ncoef {
            if row[c] == 0 { continue; }
            if let Some(piv) = self.basis[c].clone() {
                let factor = row[c];
                for j in c..row.len() {
                    row[j] = mod_sub(row[j], mod_mul(factor, piv[j], self.l), self.l);
                }
            } else {
                let inv = mod_inv(row[c], self.l);
                for x in &mut row { *x = mod_mul(*x, inv, self.l); }
                self.basis[c] = Some(row);
                self.rank += 1;
                return true;
            }
        }
        assert_eq!(row[row.len() - 1], 0, "inconsistent exact relation");
        false
    }
}
fn mod_mul(a: u64, b: u64, l: u64) -> u64 { ((a as u128 * b as u128) % l as u128) as u64 }
fn mod_sub(a: u64, b: u64, l: u64) -> u64 { if a >= b { a - b } else { a + l - b } }
fn mod_inv(a: u64, l: u64) -> u64 { mod_pow(a, l - 2, l) }

#[derive(Clone)]
struct CellRec {
    ladder: String,
    arm: Arm,
    n: u64,
    cost: u64,
    rank: usize,
    finished: bool,
}
#[derive(Default)]
struct CellOut {
    targets: u64,
    residual_adds: u64,
    target_adds: u64,
    f_lookups: u64,
    lp_lookups: u64,
    full: u64,
    misses: u64,
    partials: u64,
    infinity: u64,
    occupied: u64,
    collision_buckets: u64,
    collisions: u64,
    distinct: usize,
    rank: usize,
    cost: u64,
    unfinished: bool,
}

fn add_coef(row: &mut [u64], idx: usize, delta: u64, l: u64) {
    row[idx] = (row[idx] + delta) % l;
}
fn canonical_row(mut row: Vec<u64>, l: u64) -> Option<Vec<u64>> {
    let ncoef = row.len() - 1;
    let first = (0..ncoef).find(|&i| row[i] != 0);
    match first {
        None => {
            assert_eq!(row[ncoef], 0, "0=nonzero relation");
            None
        }
        Some(i) => {
            let inv = mod_inv(row[i], l);
            for x in &mut row { *x = mod_mul(*x, inv, l); }
            Some(row)
        }
    }
}
fn verify_row(row: &[u64], base: &[BasePoint], q_secret: u64, l: u64) {
    let b = base.len();
    let mut s = row[b + 1];
    for i in 0..b { s = (s + mod_mul(row[i], base[i].log, l)) % l; }
    s = (s + mod_mul(row[b], q_secret, l)) % l;
    assert_eq!(s, 0, "relation fails retained-log certificate");
}

#[allow(clippy::too_many_arguments)]
fn collect(ins: &GroupInstance, b: usize, seed: u64, arm: Arm, out: &mut String) -> CellRec {
    let start = Instant::now();
    let f = Fp::arith(ins.p);
    let base = make_base(&f, ins, b);
    let fmap: HashMap<u64, usize> = base.iter().enumerate().map(|(i, p)| (p.pt.unwrap().0, i)).collect();
    let mut rng = Rng(seed ^ 0xd1b5_4a32_d192_ed03);
    let mut lp: HashMap<u64, Vec<Partial>> = HashMap::new();
    let mut seen: HashSet<Vec<u64>> = HashSet::new();
    let mut audit = RankAudit::new(ins.l, b);
    let mut co = CellOut::default();
    let target_rank = b + 1;

    'targets: while audit.rank < target_rank && co.targets < TARGET_CAP {
        if co.targets % 16 == 0 && start.elapsed() >= CELL_LIMIT {
            co.unfinished = true;
            break;
        }
        co.targets += 1;
        let a = rng.below(ins.l);
        let bb = rng.below(ins.l);
        let mut tops = 0u64;
        let ra = w_mul_count(&f, &ins.e, ins.g, a, &mut tops);
        let rb = w_mul_count(&f, &ins.e, ins.q, bb, &mut tops);
        let r = w_add_count(&f, &ins.e, ra, rb, &mut tops);
        co.target_adds += tops;

        for (v, bp) in base.iter().enumerate() {
            for sign in [1u64, ins.l - 1] {
                let pv = if sign == 1 { bp.pt } else { w_neg(&f, bp.pt) };
                let residual = w_add_count(&f, &ins.e, r, pv, &mut co.residual_adds);
                let Some((x, y)) = residual else {
                    co.infinity += 1;
                    continue;
                };
                co.f_lookups += 1;
                // R=aG+bQ and residual=R+sign*P_v.  A full hit residual=t*P_w
                // gives a+b*q+sign*f_v-t*f_w=0.  A partial is canonicalised to
                // a+b*q+sign*f_v=log(L); subtracting two rows with the same L
                // eliminates that large prime.  All previous bucket entries are
                // paired, so collision_pairs is exactly the all-pairs count.
                if let Some(&w) = fmap.get(&x) {
                    co.full += 1;
                    let canon = base[w].pt.unwrap();
                    let t = if y == canon.1 {
                        1
                    } else {
                        assert_eq!(y, f.neg(canon.1));
                        ins.l - 1
                    };
                    let mut row = vec![0u64; b + 2];
                    row[b + 1] = a;
                    row[b] = bb;
                    add_coef(&mut row, v, sign, ins.l);
                    add_coef(&mut row, w, if t == 1 { ins.l - 1 } else { 1 }, ins.l);
                    verify_row(&row, &base, ins.q_secret, ins.l);
                    if let Some(row) = canonical_row(row, ins.l) {
                        if seen.insert(row.clone()) { audit.insert(row); }
                    }
                } else {
                    co.misses += 1;
                    if arm == Arm::Single {
                        co.lp_lookups += 1;
                        co.partials += 1;
                        let ny = f.neg(y);
                        let (aa, bbb, ss) = if y <= ny {
                            (a, bb, sign)
                        } else {
                            ((ins.l - a) % ins.l, (ins.l - bb) % ins.l, (ins.l - sign) % ins.l)
                        };
                        let cur = Partial { a: aa, b: bbb, sign: ss, v };
                        let bucket = lp.entry(x).or_default();
                        if bucket.is_empty() { co.occupied += 1; }
                        if bucket.len() == 1 { co.collision_buckets += 1; }
                        for prev in bucket.iter() {
                            co.collisions += 1;
                            let mut row = vec![0u64; b + 2];
                            row[b + 1] = mod_sub(cur.a, prev.a, ins.l);
                            row[b] = mod_sub(cur.b, prev.b, ins.l);
                            add_coef(&mut row, cur.v, cur.sign, ins.l);
                            add_coef(&mut row, prev.v, (ins.l - prev.sign) % ins.l, ins.l);
                            verify_row(&row, &base, ins.q_secret, ins.l);
                            if let Some(row) = canonical_row(row, ins.l) {
                                if seen.insert(row.clone()) { audit.insert(row); }
                            }
                        }
                        bucket.push(cur);
                    }
                }
            }
        }
        if start.elapsed() >= CELL_LIMIT {
            co.unfinished = true;
            break 'targets;
        }
    }
    if co.targets >= TARGET_CAP && audit.rank < target_rank { co.unfinished = true; }
    co.distinct = seen.len();
    co.rank = audit.rank;
    co.cost = co.residual_adds + co.target_adds + co.f_lookups + co.lp_lookups + co.full + co.collisions;
    let universe = (ins.l - 1) / 2 - b as u64;
    let expected_coll = if arm == Arm::Single && co.partials > 1 {
        (co.partials as f64 * (co.partials - 1) as f64) / (2.0 * universe as f64)
    } else { 0.0 };
    let coll_ratio = if expected_coll > 0.0 { co.collisions as f64 / expected_coll } else { f64::NAN };
    let residual_non_o = co.f_lookups;
    let full_ratio = if residual_non_o > 0 {
        (co.full as f64 / residual_non_o as f64) / (2.0 * b as f64 / ins.l as f64)
    } else { f64::NAN };
    let beta = (b as f64).ln() / (ins.l as f64).ln();
    writeln!(out,
        "[cell] ladder={} curve={} arm={} status={} p={} d={} cofactorN={} N={} B={} beta={:.8} seed={} targets={} residual_adds={} target_adds={} F_lookups={} LP_lookups={} full={} misses={} partials={} infinity={} LP_buckets={} collision_buckets={} collision_pairs={} produced={} distinct={} rank={} target_rank={} cost={} cost_per_rank={:.8} LP_universe={} expected_collision_pairs={:.8} collision_ratio={:.8} full_yield_ratio={:.8} seconds={:.3}",
        ins.ladder, ins.label, arm.name(), if co.unfinished { "unfinished" } else { "complete" },
        ins.p, ins.d.map(|x| x.to_string()).unwrap_or_else(|| "NA".into()), ins.cofactor_n, ins.l,
        b, beta, seed, co.targets, co.residual_adds, co.target_adds, co.f_lookups, co.lp_lookups,
        co.full, co.misses, co.partials, co.infinity, co.occupied, co.collision_buckets,
        co.collisions, co.full + co.collisions, co.distinct, co.rank, target_rank, co.cost,
        co.cost as f64 / co.rank.max(1) as f64, universe, expected_coll, coll_ratio, full_ratio,
        start.elapsed().as_secs_f64()).unwrap();
    CellRec { ladder: ins.ladder.clone(), arm, n: ins.l, cost: co.cost, rank: co.rank,
        finished: !co.unfinished && co.rank == target_rank }
}

struct Fit { n: usize, slope: f64, intercept: f64, se: f64, lo: f64, hi: f64, r2: f64 }
fn student_t_95(df: usize) -> f64 {
    match df {
        1 => 12.706, 2 => 4.303, 3 => 3.182, 4 => 2.776, 5 => 2.571,
        6 => 2.447, 7 => 2.365, 8 => 2.306, 9 => 2.262, 10 => 2.228,
        11 => 2.201, 12 => 2.179, 13 => 2.160, 14 => 2.145, 15 => 2.131,
        16 => 2.120, 17 => 2.110, 18 => 2.101, 19 => 2.093, 20 => 2.086,
        21 => 2.080, 22 => 2.074, 23 => 2.069, 24 => 2.064, 25 => 2.060,
        26 => 2.056, 27 => 2.052, 28 => 2.048, 29 => 2.045, 30 => 2.042,
        _ => 1.96,
    }
}
fn fit_xy(xs: Vec<f64>, ys: Vec<f64>) -> Option<Fit> {
    let n = xs.len();
    if n < 3 || n != ys.len() { return None; }
    let mx = xs.iter().sum::<f64>() / n as f64;
    let my = ys.iter().sum::<f64>() / n as f64;
    let sxx = xs.iter().map(|x| (x - mx).powi(2)).sum::<f64>();
    if sxx == 0.0 { return None; }
    let sxy = xs.iter().zip(&ys).map(|(x, y)| (x - mx) * (y - my)).sum::<f64>();
    let slope = sxy / sxx;
    let intercept = my - slope * mx;
    let sse = xs.iter().zip(&ys).map(|(x, y)| (y - intercept - slope * x).powi(2)).sum::<f64>();
    let syy = ys.iter().map(|y| (y - my).powi(2)).sum::<f64>();
    let se = if n > 2 { (sse / (n - 2) as f64 / sxx).sqrt() } else { f64::NAN };
    let t = student_t_95(n - 2);
    Some(Fit { n, slope, intercept, se, lo: slope - t * se, hi: slope + t * se,
        r2: if syy > 0.0 { 1.0 - sse / syy } else { f64::NAN } })
}
fn print_fit(label: &str, recs: &[&CellRec], per_rank: bool, out: &mut String) {
    let xs = recs.iter().map(|r| (r.n as f64).log2()).collect::<Vec<_>>();
    let ys = recs.iter().map(|r| if per_rank {
        (r.cost as f64 / r.rank as f64).log2()
    } else { (r.cost as f64).log2() }).collect::<Vec<_>>();
    if let Some(f) = fit_xy(xs, ys) {
        writeln!(out, "[fit] metric={} ladder_arm={} n={} slope={:.6} CI95=[{:.6},{:.6}] se={:.6} intercept={:.6} R2={:.6}",
            if per_rank { "log2_cost_per_independent" } else { "log2_total_cost" }, label,
            f.n, f.slope, f.lo, f.hi, f.se, f.intercept, f.r2).unwrap();
    }
}
fn print_paired_fit(ladder: &str, completed: &[CellRec], out: &mut String) {
    // Pair in original matched order by (N, occurrence).
    let mut pairs: HashMap<u64, (Vec<&CellRec>, Vec<&CellRec>)> = HashMap::new();
    for r in completed.iter().filter(|r| r.ladder == ladder) {
        let e = pairs.entry(r.n).or_default();
        if r.arm == Arm::Plain { e.0.push(r); } else { e.1.push(r); }
    }
    let mut xs = Vec::new();
    let mut ys = Vec::new();
    for (n, (pv, sv)) in pairs {
        for (p, s) in pv.iter().zip(sv.iter()) {
            xs.push((n as f64).log2());
            ys.push((p.cost as f64).log2() - (s.cost as f64).log2());
        }
    }
    if let Some(f) = fit_xy(xs, ys) {
        writeln!(out, "[paired-fit] ladder={} metric=plain_minus_single_slope n={} slope={:.6} CI95=[{:.6},{:.6}] se={:.6} intercept={:.6} R2={:.6}",
            ladder, f.n, f.slope, f.lo, f.hi, f.se, f.intercept, f.r2).unwrap();
    }
}
fn print_all_fits(completed: &[CellRec], out: &mut String) {
    for ladder in ["prime", "torsion"] {
        for arm in [Arm::Plain, Arm::Single] {
            let recs = completed.iter().filter(|r| r.ladder == ladder && r.arm == arm).collect::<Vec<_>>();
            print_fit(&format!("{}-{}", ladder, arm.name()), &recs, false, out);
            print_fit(&format!("{}-{}", ladder, arm.name()), &recs, true, out);
        }
        print_paired_fit(ladder, completed, out);
    }
}

fn flush_out(out: &mut String) {
    print!("{}", out);
    out.clear();
}

fn run_prime_ladder(out: &mut String, completed: &mut Vec<CellRec>) {
    for bits in [12u32, 14, 16, 18, 20, 24] {
        let target = 1u64 << bits;
        let found = find_prime_curve(target, out);
        flush_out(out);
        let Some(c) = found else { continue; };
        let ins = prime_instance(c, bits);
        let b = nearest_cuberoot(ins.l);
        for seed in [0x1001u64, 0x2002, 0x3003] {
            for arm in [Arm::Plain, Arm::Single] {
                let r = collect(&ins, b, seed, arm, out);
                flush_out(out);
                if r.finished { completed.push(r); }
            }
        }
    }
}
fn run_prime_one(bits: u32, out: &mut String, completed: &mut Vec<CellRec>) {
    let target = 1u64 << bits;
    let found = find_prime_curve(target, out);
    flush_out(out);
    let Some(c) = found else { return; };
    let ins = prime_instance(c, bits);
    let b = nearest_cuberoot(ins.l);
    for seed in [0x1001u64, 0x2002, 0x3003] {
        for arm in [Arm::Plain, Arm::Single] {
            let r = collect(&ins, b, seed, arm, out);
            flush_out(out);
            if r.finished { completed.push(r); }
        }
    }
}

fn run_torsion_ladder(out: &mut String, completed: &mut Vec<CellRec>) {
    for bits in [15u32, 18, 21, 24] {
        let target = 1u64 << bits;
        let found = find_torsion_curve(target, out);
        flush_out(out);
        let Some(c) = found else { continue; };
        let ins = quotient_instance(c, bits, false);
        let b = nearest_cuberoot(ins.l);
        for seed in [0x1001u64, 0x2002, 0x3003] {
            for arm in [Arm::Plain, Arm::Single] {
                let r = collect(&ins, b, seed, arm, out);
                flush_out(out);
                if r.finished { completed.push(r); }
            }
        }
    }
}
fn run_toy(out: &mut String) {
    let Some(t) = fixed_torsion_curve(3001, 76, out) else { return; };
    flush_out(out);
    let tq = quotient_instance(t, 0, true);
    let Some(pc) = find_prime_curve(379, out) else { return; };
    flush_out(out);
    let mut pi = prime_instance(pc, 0);
    pi.label = "toy-matched-prime".into();
    pi.ladder = "toy-prime".into();
    for b in [8usize, 16] {
        for seed in [0x1001u64, 0x2002, 0x3003] {
            for arm in [Arm::Plain, Arm::Single] {
                collect(&tq, b, seed, arm, out);
                collect(&pi, b, seed, arm, out);
                flush_out(out);
            }
        }
    }
}

fn main() {
    let which = std::env::args().nth(1).unwrap_or_else(|| "all".into());
    let mut out = String::new();
    let mut completed = Vec::new();
    let result = std::panic::catch_unwind(std::panic::AssertUnwindSafe(|| {
        if which == "all" || which == "prime" { run_prime_ladder(&mut out, &mut completed); }
        if which == "prime-one" {
            let bits = std::env::args().nth(2).expect("prime-one BITS").parse().unwrap();
            run_prime_one(bits, &mut out, &mut completed);
        }
        if which == "all" || which == "torsion" { run_torsion_ladder(&mut out, &mut completed); }
        if which == "all" || which == "toy" { run_toy(&mut out); }
        print_all_fits(&completed, &mut out);
    }));
    print!("{}", out);
    if result.is_err() { std::process::exit(101); }
}
