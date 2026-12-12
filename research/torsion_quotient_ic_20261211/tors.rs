// Torsion-quotient coordinates for prime-field Semaev index calculus: exact toy-scale tests.
// Stage 0: t = x' o phi_C is Moebius-equivalent to y^2 (k=2) and (xy)^2 (k=4) on Edwards.
// Stage 1: the relation locus in t equals Semaev S_3 of E/C (exhaustive fibre equality).
// Stage 3: relations per target at matched unknown count U, k = 1,2,4,8 + non-cyclic full 2-torsion.
// Control: j = 0, coordinate u = x^3 (automorphism deck group), per-variable degree read-off.
// All arithmetic exact mod p; no floating point in any verdict.

use std::collections::BTreeMap;
use std::fmt::Write as _;

#[derive(Clone)]
struct Fp {
    p: u64,
    sqrt: Vec<i64>, // sqrt[r] = one square root of r, or -1
}
impl Fp {
    fn new(p: u64) -> Self {
        let mut sqrt = vec![-1i64; p as usize];
        for v in 0..p {
            let s = (v as u128 * v as u128 % p as u128) as u64;
            if sqrt[s as usize] == -1 {
                sqrt[s as usize] = v as i64;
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
        (a as u128 * b as u128 % self.p as u128) as u64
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
        assert!(a != 0, "inverse of zero");
        self.pow(a, self.p - 2)
    }
    fn div(&self, a: u64, b: u64) -> u64 {
        self.mul(a, self.inv(b))
    }
    fn sqroot(&self, a: u64) -> Option<u64> {
        let r = self.sqrt[a as usize];
        if r < 0 { None } else { Some(r as u64) }
    }
    fn is_square(&self, a: u64) -> bool {
        a == 0 || self.sqrt[a as usize] >= 0
    }
}

// y^2 = x^3 + a x^2 + b x + c ; point None = O
#[derive(Clone, Copy, Debug)]
struct WC {
    a: u64,
    b: u64,
    c: u64,
}
type Pt = Option<(u64, u64)>;

fn w_on(f: &Fp, e: &WC, pt: &Pt) -> bool {
    match *pt {
        None => true,
        Some((x, y)) => {
            let rhs = f.add(f.add(f.add(f.pow(x, 3), f.mul(e.a, f.mul(x, x))), f.mul(e.b, x)), e.c);
            f.mul(y, y) == rhs
        }
    }
}
fn w_neg(f: &Fp, pt: Pt) -> Pt {
    pt.map(|(x, y)| (x, f.neg(y)))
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
fn w_mul(f: &Fp, e: &WC, p: Pt, mut n: u64) -> Pt {
    let mut r: Pt = None;
    let mut b = p;
    while n > 0 {
        if n & 1 == 1 {
            r = w_add(f, e, r, b);
        }
        b = w_add(f, e, b, b);
        n >>= 1;
    }
    r
}
fn w_points(f: &Fp, e: &WC) -> Vec<(u64, u64)> {
    let mut v = Vec::new();
    for x in 0..f.p {
        let rhs = f.add(f.add(f.add(f.pow(x, 3), f.mul(e.a, f.mul(x, x))), f.mul(e.b, x)), e.c);
        if let Some(r) = f.sqroot(rhs) {
            v.push((x, r));
            let o = f.neg(r);
            if o != r {
                v.push((x, o));
            }
        }
    }
    v
}
fn w_order(f: &Fp, e: &WC, p: Pt) -> u64 {
    let mut n = 1u64;
    let mut q = p;
    while q.is_some() {
        q = w_add(f, e, q, p);
        n += 1;
        assert!(n < 20 * f.p, "order loop");
    }
    n
}
// Semaev S_3 for y^2 = x^3 + a x^2 + b x + c, as a polynomial in x1,x2,x3.
// Derivation: line y = lam x + nu meets the curve in x1,x2,x3, so
// e1 = lam^2 - a, e2 = b - 2 lam nu, e3 = nu^2 - c, hence (e2-b)^2 = 4 (e1+a)(e3+c).
fn s3(f: &Fp, e: &WC, x1: u64, x2: u64, x3: u64) -> u64 {
    let e1 = f.add(f.add(x1, x2), x3);
    let e2 = f.add(f.add(f.mul(x1, x2), f.mul(x1, x3)), f.mul(x2, x3));
    let e3 = f.mul(f.mul(x1, x2), x3);
    let t = f.sub(e2, e.b);
    f.sub(f.mul(t, t), f.mul(4, f.mul(f.add(e1, e.a), f.add(e3, e.c))))
}
// S_3(x1,x2,u) as A2 u^2 + A1 u + A0 (exact coefficients).
fn s3_quad(f: &Fp, e: &WC, x1: u64, x2: u64) -> (u64, u64, u64) {
    let s = f.add(x1, x2);
    let q = f.mul(x1, x2);
    let a2 = f.sub(f.mul(s, s), f.mul(4, q));
    let a1 = f.sub(f.sub(f.mul(f.mul(2, s), f.sub(q, e.b)), f.mul(f.mul(4, q), f.add(s, e.a))), f.mul(4, e.c));
    let a0 = f.sub(f.mul(f.sub(q, e.b), f.sub(q, e.b)), f.mul(f.mul(4, e.c), f.add(s, e.a)));
    (a2, a1, a0)
}

// Edwards x^2 + y^2 = 1 + d x^2 y^2 (a = 1). O = (0,1), T2 = (0,-1), T4 = (1,0).
#[derive(Clone, Copy)]
struct Ed {
    d: u64,
}
fn ed_add(f: &Fp, c: &Ed, p1: (u64, u64), p2: (u64, u64)) -> (u64, u64) {
    let (x1, y1) = p1;
    let (x2, y2) = p2;
    let w = f.mul(f.mul(f.mul(c.d, x1), x2), f.mul(y1, y2));
    let x3 = f.div(f.add(f.mul(x1, y2), f.mul(x2, y1)), f.add(1, w));
    let y3 = f.div(f.sub(f.mul(y1, y2), f.mul(x1, x2)), f.sub(1, w));
    (x3, y3)
}
fn ed_neg(f: &Fp, p: (u64, u64)) -> (u64, u64) {
    (f.neg(p.0), p.1)
}
fn ed_mul(f: &Fp, c: &Ed, p: (u64, u64), mut n: u64) -> (u64, u64) {
    let mut r = (0u64, 1u64);
    let mut b = p;
    while n > 0 {
        if n & 1 == 1 {
            r = ed_add(f, c, r, b);
        }
        b = ed_add(f, c, b, b);
        n >>= 1;
    }
    r
}
fn ed_points(f: &Fp, c: &Ed) -> Vec<(u64, u64)> {
    let mut v = Vec::new();
    for x in 0..f.p {
        let den = f.sub(1, f.mul(c.d, f.mul(x, x)));
        if den == 0 {
            continue;
        }
        let rhs = f.div(f.sub(1, f.mul(x, x)), den);
        if let Some(r) = f.sqroot(rhs) {
            v.push((x, r));
            let o = f.neg(r);
            if o != r {
                v.push((x, o));
            }
        }
    }
    v
}
// Birational isomorphism to W: Y^2 = X^3 + AB X^2 + B^2 X, A = 2(1+d)/(1-d), B = 4/(1-d).
fn ed_to_w(f: &Fp, c: &Ed) -> (WC, u64, u64) {
    let dd = f.sub(1, c.d);
    let a = f.div(f.mul(2, f.add(1, c.d)), dd);
    let b = f.div(4, dd);
    (WC { a: f.mul(a, b), b: f.mul(b, b), c: 0 }, a, b)
}
fn ed_map(f: &Fp, c: &Ed, bmont: u64, pt: (u64, u64)) -> Pt {
    let (x, y) = pt;
    if x == 0 && y == 1 {
        return None; // O
    }
    if x == 0 {
        return Some((0, 0)); // T2
    }
    let xm = f.div(f.add(1, y), f.sub(1, y));
    let ym = f.div(f.add(1, y), f.mul(x, f.sub(1, y)));
    Some((f.mul(bmont, xm), f.mul(f.mul(bmont, bmont), ym)))
}

// One Velu 2-isogeny step, kernel (t0,0) on the source.
#[derive(Clone, Copy)]
struct Iso2 {
    t0: u64,
    a2: u64,
    b2: u64,
}
impl Iso2 {
    fn new(f: &Fp, src: &WC, t0: u64) -> Self {
        // shift x = Z + t0 kills the constant term (t0 is a root of the cubic)
        let a2 = f.add(src.a, f.mul(3, t0));
        let b2 = f.add(f.add(src.b, f.mul(f.mul(2, src.a), t0)), f.mul(3, f.mul(t0, t0)));
        Iso2 { t0, a2, b2 }
    }
    fn target(&self, f: &Fp) -> WC {
        // derived from x' = Z + b2/Z, y' = y(1 - b2/Z^2):
        // y'^2 = x'^3 + a2 x'^2 - 4 b2 x' - 4 a2 b2 (verified symbolically)
        WC {
            a: self.a2,
            b: f.neg(f.mul(4, self.b2)),
            c: f.neg(f.mul(f.mul(4, self.a2), self.b2)),
        }
    }
    fn map(&self, f: &Fp, pt: Pt) -> Pt {
        match pt {
            None => None,
            Some((x, y)) => {
                let z = f.sub(x, self.t0);
                if z == 0 {
                    return None; // kernel point -> O
                }
                let xp = f.add(z, f.div(self.b2, z));
                let yp = f.mul(y, f.sub(1, f.div(self.b2, f.mul(z, z))));
                Some((xp, yp))
            }
        }
    }
}

// Quotient by a cyclic 2-power torsion subgroup = chain of 2-isogenies.
// Also supports the non-cyclic full-2-torsion quotient, realised by [2] itself.
#[derive(Clone)]
enum Quot {
    Chain { steps: Vec<Iso2>, target: WC },
    Double { target: WC },
}
impl Quot {
    fn target(&self) -> WC {
        match self {
            Quot::Chain { target, .. } => *target,
            Quot::Double { target } => *target,
        }
    }
    fn map(&self, f: &Fp, src: &WC, mut pt: Pt) -> Pt {
        match self {
            Quot::Chain { steps, .. } => {
                let mut cur = *src;
                for s in steps {
                    pt = s.map(f, pt);
                    cur = s.target(f);
                }
                let _ = cur;
                pt
            }
            Quot::Double { .. } => w_mul(f, src, pt, 2),
        }
    }
}
fn chain_for(f: &Fp, src: &WC, gen: Pt, r: u32) -> Quot {
    assert_eq!(w_order(f, src, gen), 1u64 << r, "generator order must be 2^r");
    let mut steps = Vec::new();
    let mut cur = *src;
    let mut q = gen;
    let mut ord = 1u64 << r;
    for _ in 0..r {
        let ker = w_mul(f, &cur, q, ord / 2);
        let (kx, ky) = ker.expect("kernel point");
        assert_eq!(ky, 0, "kernel generator must be 2-torsion");
        let st = Iso2::new(f, &cur, kx);
        q = st.map(f, q);
        cur = st.target(f);
        ord /= 2;
        steps.push(st);
    }
    Quot::Chain { steps, target: cur }
}

// Exhaustive fibre test: for every pair of attained generic t-values, the set of t3
// produced by the group law on the relation locus equals the root set of S_3^{E'}(t1,t2,.).
fn fibre_test(
    f: &Fp,
    src: &WC,
    q: &Quot,
    k: u64,
    label: &str,
    out: &mut String,
) {
    let pts = w_points(f, src);
    let tgt = q.target();
    let mut fibres: BTreeMap<u64, Vec<Pt>> = BTreeMap::new();
    let mut undefined = 0u64;
    for &(x, y) in &pts {
        let im = q.map(f, src, Some((x, y)));
        match im {
            None => undefined += 1,
            Some((tx, _)) => fibres.entry(tx).or_default().push(Some((x, y))),
        }
    }
    let full = (2 * k) as usize;
    let generic: Vec<u64> = fibres
        .iter()
        .filter(|(_, v)| v.len() == full)
        .map(|(t, _)| *t)
        .collect();
    let ramified = fibres.len() - generic.len();
    // self-check: every image point is on the target curve
    for (&t, v) in fibres.iter().take(5) {
        let im = q.map(f, src, v[0]);
        assert!(w_on(f, &tgt, &im), "image off target curve");
        let _ = t;
    }
    let mut checked = 0u64;
    let mut mismatch = 0u64;
    let mut deg_hist: BTreeMap<usize, u64> = BTreeMap::new();
    let mut first_bad = String::new();
    for i in 0..generic.len() {
        for j in i..generic.len() {
            let (t1, t2) = (generic[i], generic[j]);
            let mut obs: Vec<u64> = Vec::new();
            for p1 in &fibres[&t1] {
                for p2 in &fibres[&t2] {
                    let s = w_add(f, src, *p1, *p2);
                    let p3 = w_neg(f, s);
                    if let Some((x3, _)) = p3 {
                        let im = q.map(f, src, p3);
                        if let Some((t3, _)) = im {
                            if !obs.contains(&t3) {
                                obs.push(t3);
                            }
                        }
                    }
                }
            }
            obs.sort();
            // predicted: roots of S_3^{target}(t1,t2,u)
            let (a2, a1, a0) = s3_quad(f, &tgt, t1, t2);
            let mut pred: Vec<u64> = Vec::new();
            if a2 == 0 {
                if a1 != 0 {
                    pred.push(f.div(f.neg(a0), a1));
                }
            } else {
                let disc = f.sub(f.mul(a1, a1), f.mul(f.mul(4, a2), a0));
                if let Some(r) = f.sqroot(disc) {
                    let u1 = f.div(f.add(f.neg(a1), r), f.mul(2, a2));
                    let u2 = f.div(f.sub(f.neg(a1), r), f.mul(2, a2));
                    pred.push(u1);
                    if u2 != u1 {
                        pred.push(u2);
                    }
                }
            }
            pred.sort();
            *deg_hist.entry(obs.len()).or_default() += 1;
            checked += 1;
            if obs != pred {
                mismatch += 1;
                if first_bad.is_empty() {
                    first_bad = format!("t1={} t2={} obs={:?} pred={:?}", t1, t2, obs, pred);
                }
            }
        }
    }
    writeln!(
        out,
        "[fibre:{}] k={} |E|={} attained={} generic_fibres={} ramified_fibres={} kernel_or_undefined={} pairs_checked={} mismatches={} |obs|_histogram={:?} {}",
        label, k, pts.len() + 1, fibres.len(), generic.len(), ramified, undefined, checked, mismatch, deg_hist, first_bad
    )
    .unwrap();
}

// Degree read-off for an arbitrary coordinate (j=0 control: u = x^3).
fn degree_readoff<FCoord>(
    f: &Fp,
    src: &WC,
    coord: FCoord,
    label: &str,
    out: &mut String,
) where
    FCoord: Fn(Pt) -> Option<u64>,
{
    let pts = w_points(f, src);
    let mut fibres: BTreeMap<u64, Vec<Pt>> = BTreeMap::new();
    for &(x, y) in &pts {
        if let Some(u) = coord(Some((x, y))) {
            fibres.entry(u).or_default().push(Some((x, y)));
        }
    }
    let full = fibres.values().map(|v| v.len()).max().unwrap_or(0);
    let generic: Vec<u64> = fibres
        .iter()
        .filter(|(_, v)| v.len() == full)
        .map(|(t, _)| *t)
        .collect();
    let mut hist: BTreeMap<usize, u64> = BTreeMap::new();
    for i in 0..generic.len() {
        for j in i..generic.len() {
            let (t1, t2) = (generic[i], generic[j]);
            let mut obs: Vec<u64> = Vec::new();
            for p1 in &fibres[&t1] {
                for p2 in &fibres[&t2] {
                    let p3 = w_neg(f, w_add(f, src, *p1, *p2));
                    if let Some(u3) = coord(p3) {
                        if !obs.contains(&u3) {
                            obs.push(u3);
                        }
                    }
                }
            }
            *hist.entry(obs.len()).or_default() += 1;
        }
    }
    writeln!(
        out,
        "[degree:{}] fibre_size={} generic_fibres={} relation_fibre_size_histogram={:?}",
        label, full, generic.len(), hist
    )
    .unwrap();
}

// Exact count of unordered multisets of size m from base whose sum equals target.
fn count_relations(f: &Fp, e: &WC, base: &[Pt], target: Pt, m: u32) -> u64 {
    let b = base.len();
    let mut idx: BTreeMap<(u64, u64), usize> = BTreeMap::new();
    for (i, p) in base.iter().enumerate() {
        idx.insert(p.unwrap(), i);
    }
    let mut n = 0u64;
    match m {
        2 => {
            for i in 0..b {
                let need = w_add(f, e, target, w_neg(f, base[i]));
                if let Some((x, y)) = need {
                    if let Some(&j) = idx.get(&(x, y)) {
                        if j >= i {
                            n += 1;
                        }
                    }
                }
            }
        }
        3 => {
            for i in 0..b {
                for j in i..b {
                    let s = w_add(f, e, base[i], base[j]);
                    let need = w_add(f, e, target, w_neg(f, s));
                    if let Some((x, y)) = need {
                        if let Some(&l) = idx.get(&(x, y)) {
                            if l >= j {
                                n += 1;
                            }
                        }
                    }
                }
            }
        }
        _ => unreachable!(),
    }
    n
}

fn binom(n: u64, k: u64) -> u128 {
    let mut r = 1u128;
    for i in 0..k {
        r = r * (n - i) as u128 / (i + 1) as u128;
    }
    r
}

struct Rng(u64);
impl Rng {
    fn next(&mut self) -> u64 {
        self.0 = self.0.wrapping_mul(6364136223846793005).wrapping_add(1442695040888963407);
        self.0 >> 16
    }
}

fn is_prime(n: u64) -> bool {
    if n < 2 {
        return false;
    }
    for d in 2..=((n as f64).sqrt() as u64 + 1) {
        if d * d > n {
            break;
        }
        if n % d == 0 {
            return false;
        }
    }
    true
}

fn main() {
    let mut out = String::new();
    let res = std::panic::catch_unwind(std::panic::AssertUnwindSafe(|| run(&mut out)));
    print!("{}", out);
    if res.is_err() {
        std::process::exit(101);
    }
}

fn run(out: &mut String) {
    let args: Vec<String> = std::env::args().collect();
    let which = args.get(1).map(|s| s.as_str()).unwrap_or("all");

    // ---------- find a toy Edwards curve with rational Z/8, #E = 8 * l, l prime ----------
    let mut found: Option<(u64, u64, u64)> = None; // p, d, l
    'outer: for p in (3000u64..9000).filter(|q| is_prime(*q)) {
        let f = Fp::new(p);
        for d in 2..600u64 {
            if f.is_square(d) {
                continue; // keep the Edwards law complete
            }
            // count on the isomorphic Weierstrass model (no inversions in the loop)
            let (wc, _, _) = ed_to_w(&f, &Ed { d });
            let wps = w_points(&f, &wc);
            let n = wps.len() as u64 + 1;
            if n % 8 != 0 {
                continue;
            }
            let l = n / 8;
            if !is_prime(l) {
                continue;
            }
            // need a point of exact order 8
            let has8 = wps.iter().any(|&pt| {
                let p8 = w_mul(&f, &wc, Some(pt), 8);
                p8.is_none() && w_mul(&f, &wc, Some(pt), 4).is_some()
            });
            if has8 {
                found = Some((p, d, l));
                break 'outer;
            }
        }
    }
    let (p, d, l) = found.expect("no Z/8 toy curve found");
    let f = Fp::new(p);
    let ed = Ed { d };
    let epts = ed_points(&f, &ed);
    writeln!(out, "=== toy Z/8 Edwards curve: p={} d={} #E={} = 8 * {} (prime) ===", p, d, epts.len(), l).unwrap();

    // generator of order 8
    let t8 = epts
        .iter()
        .copied()
        .find(|&pt| ed_mul(&f, &ed, pt, 8) == (0, 1) && ed_mul(&f, &ed, pt, 4) != (0, 1))
        .unwrap();
    let t4 = ed_mul(&f, &ed, t8, 2);
    let t2 = ed_mul(&f, &ed, t8, 4);
    writeln!(out, "T8={:?} T4={:?} T2={:?} (T4 should be (1,0) up to the chain)", t8, t4, t2).unwrap();

    // Edwards -> Weierstrass, verified as a bijective homomorphism
    let (w, amont, bmont) = ed_to_w(&f, &ed);
    let wpts = w_points(&f, &w);
    assert_eq!(wpts.len() + 1, epts.len(), "Edwards/Weierstrass point count mismatch");
    let mut images: Vec<Pt> = epts.iter().map(|&pt| ed_map(&f, &ed, bmont, pt)).collect();
    images.sort_by_key(|p| p.map(|(x, y)| (x, y)));
    images.dedup();
    assert_eq!(images.len(), epts.len(), "Edwards->Weierstrass not injective");
    for im in &images {
        assert!(w_on(&f, &w, im), "image not on Weierstrass curve");
    }
    let mut hom_ok = true;
    for &a in epts.iter().take(40) {
        for &b in epts.iter().take(40) {
            let lhs = ed_map(&f, &ed, bmont, ed_add(&f, &ed, a, b));
            let rhs = w_add(&f, &w, ed_map(&f, &ed, bmont, a), ed_map(&f, &ed, bmont, b));
            if lhs != rhs {
                hom_ok = false;
            }
        }
    }
    writeln!(out, "[setup] Edwards->Weierstrass bijective homomorphism on 1600 pairs: {}", hom_ok).unwrap();
    let _ = amont;

    // torsion points on the Weierstrass model
    let wt8 = ed_map(&f, &ed, bmont, t8);
    let wt4 = ed_map(&f, &ed, bmont, t4);
    let wt2 = ed_map(&f, &ed, bmont, t2);
    assert_eq!(w_order(&f, &w, wt8), 8);
    assert_eq!(w_order(&f, &w, wt4), 4);
    assert_eq!(wt2, Some((0, 0)));
    // quotient by the cyclic subgroup of order k, generated by the matching torsion point
    let quot = |k: u64| -> Quot {
        match k {
            1 => Quot::Chain { steps: vec![], target: w },
            2 => chain_for(&f, &w, wt2, 1),
            4 => chain_for(&f, &w, wt4, 2),
            8 => chain_for(&f, &w, wt8, 3),
            _ => unreachable!(),
        }
    };

    // ---------- Stage 0: Moebius equivalence of y^2 and (xy)^2 with x' o phi ----------
    for k in [2u64, 4, 8] {
        let q = quot(k);
        // homomorphism check of the quotient map
        let mut ok = true;
        for &a in wpts.iter().take(25) {
            for &b in wpts.iter().take(25) {
                let (pa, pb) = (Some(a), Some(b));
                let lhs = q.map(&f, &w, w_add(&f, &w, pa, pb));
                let rhs = w_add(&f, &q.target(), q.map(&f, &w, pa), q.map(&f, &w, pb));
                if lhs != rhs {
                    ok = false;
                }
            }
        }
        writeln!(out, "[stage0] k={} quotient map is a homomorphism on 625 pairs: {}", k, ok).unwrap();

        if k <= 4 {
            // fit v = (alpha u + beta)/(gamma u + delta) with u = y^2 (k=2) or (xy)^2 (k=4),
            // v = x' o phi_C, from three generic Edwards points, then verify on every point.
            let mut samples: Vec<(u64, u64)> = Vec::new();
            for &pt in &epts {
                let im = q.map(&f, &w, ed_map(&f, &ed, bmont, pt));
                if let Some((v, _)) = im {
                    let u = if k == 2 {
                        f.mul(pt.1, pt.1)
                    } else {
                        let xy = f.mul(pt.0, pt.1);
                        f.mul(xy, xy)
                    };
                    samples.push((u, v));
                }
            }
            // is v a function of u at all? (fibre partitions must coincide)
            let mut fnmap: BTreeMap<u64, u64> = BTreeMap::new();
            let mut conflicts = 0u64;
            for &(u, v) in &samples {
                match fnmap.get(&u) {
                    None => {
                        fnmap.insert(u, v);
                    }
                    Some(&w0) => {
                        if w0 != v {
                            conflicts += 1;
                        }
                    }
                }
            }
            writeln!(
                out,
                "[stage0] k={} coordinate functionality: distinct_u={} samples={} u_with_conflicting_v={}",
                k, fnmap.len(), samples.len(), conflicts
            )
            .unwrap();
            // pick three with distinct u, retrying different triples if the fit is singular
            let mut chosen: Vec<(u64, u64)> = Vec::new();
            let uniq: Vec<(u64, u64)> = fnmap.iter().map(|(a, b)| (*a, *b)).collect();
            let mut fitted: Option<(u64, u64, u64)> = None;
            'fit: for off in 0..uniq.len().min(25) {
                chosen.clear();
                for s in uniq.iter().skip(off) {
                    if chosen.iter().all(|c| c.0 != s.0) {
                        chosen.push(*s);
                    }
                    if chosen.len() == 3 {
                        break;
                    }
                }
                if chosen.len() < 3 {
                    break;
                }
                let (u1, v1) = chosen[0];
                let (u2, v2) = chosen[1];
                let (u3, v3) = chosen[2];
            // solve for alpha,beta,gamma with delta = 1:
            // alpha u + beta - gamma u v = v  (3x3 linear system)
            let m = [
                [u1, 1, f.neg(f.mul(u1, v1))],
                [u2, 1, f.neg(f.mul(u2, v2))],
                [u3, 1, f.neg(f.mul(u3, v3))],
            ];
            let rhs = [v1, v2, v3];
            match solve3(&f, m, rhs) {
                None => continue 'fit,
                Some(s) => {
                    fitted = Some(s);
                    break 'fit;
                }
            }
        }
        // second normalization: gamma = 1 (covers v = A + B/u, where delta = 0)
        let mut confirmed2 = false;
        if fitted.is_none() {
            'fit2: for off in 0..uniq.len().min(25) {
                let tri: Vec<(u64, u64)> = uniq.iter().skip(off).take(3).copied().collect();
                if tri.len() < 3 {
                    break;
                }
                let (u1, v1) = tri[0];
                let (u2, v2) = tri[1];
                let (u3, v3) = tri[2];
                // alpha u + beta - delta v = u v   (gamma = 1)
                let m = [[u1, 1, f.neg(v1)], [u2, 1, f.neg(v2)], [u3, 1, f.neg(v3)]];
                let rhs = [f.mul(u1, v1), f.mul(u2, v2), f.mul(u3, v3)];
                match solve3(&f, m, rhs) {
                    None => continue 'fit2,
                    Some((alpha, beta, delta)) => {
                        let mut good = 0u64;
                        let mut bad = 0u64;
                        for &(u, v) in &samples {
                            let den = f.add(u, delta);
                            if den == 0 {
                                continue;
                            }
                            if f.div(f.add(f.mul(alpha, u), beta), den) == v {
                                good += 1;
                            } else {
                                bad += 1;
                            }
                        }
                        writeln!(
                            out,
                            "[stage0] k={} gamma=1 normalization: v = ({} u + {})/(u + {}) ; matching={} mismatching={}",
                            k, alpha, beta, delta, good, bad
                        )
                        .unwrap();
                        if bad == 0 {
                            confirmed2 = true;
                        }
                        break 'fit2;
                    }
                }
            }
        }
        match fitted {
            None => {
                if !confirmed2 {
                    writeln!(out, "[stage0] k={} NO Moebius fit in either normalization (falsifier F1/F3 territory)", k).unwrap();
                }
            }
            Some((alpha, beta, gamma)) => {
                    let mut good = 0u64;
                    let mut bad = 0u64;
                    let mut first = String::new();
                    for &(u, v) in &samples {
                        let den = f.add(f.mul(gamma, u), 1);
                        if den == 0 {
                            continue;
                        }
                        let vv = f.div(f.add(f.mul(alpha, u), beta), den);
                        if vv == v {
                            good += 1;
                        } else {
                            bad += 1;
                            if first.is_empty() {
                                first = format!("u={} v={} fitted={}", u, v, vv);
                            }
                        }
                    }
                    writeln!(
                        out,
                        "[stage0] k={} t = x' o phi_C is Moebius in {} : alpha={} beta={} gamma={} delta=1 ; points matching={} mismatching={} {}",
                        k,
                        if k == 2 { "y^2" } else { "(xy)^2" },
                        alpha, beta, gamma, good, bad, first
                    )
                    .unwrap();
                }
            }
        }
    }

    // ---------- Stage 1: relation locus in t is Semaev on E/C (exhaustive) ----------
    if which == "all" || which == "fibre" {
        let q1 = Quot::Chain { steps: vec![], target: w };
        fibre_test(&f, &w, &q1, 1, "k=1 control (t = x on E)", out);
        for k in [2u64, 4, 8] {
            let q = quot(k);
            fibre_test(&f, &w, &q, k, &format!("cyclic C, k={}", k), out);
        }
    }

    // ---------- j = 0 control: u = x^3 has automorphism deck group ----------
    if which == "all" || which == "j0" {
        let mut done = false;
        for p0 in (300u64..4000).filter(|q| is_prime(*q)) {
            if p0 % 6 != 1 {
                continue;
            }
            let f0 = Fp::new(p0);
            let e0 = WC { a: 0, b: 0, c: 7 };
            let pts0 = w_points(&f0, &e0);
            if pts0.len() < 200 {
                continue;
            }
            degree_readoff(
                &f0,
                &e0,
                |pt| pt.map(|(x, _)| f0.pow(x, 3)),
                "j=0, u = x^3 (automorphism deck mu_6)",
                out,
            );
            degree_readoff(&f0, &e0, |pt| pt.map(|(x, _)| x), "j=0, t = x (Kummer control)", out);
            writeln!(out, "[j0] p={} #E={}", p0, pts0.len() + 1).unwrap();
            done = true;
            break;
        }
        assert!(done);
    }

    // ---------- odd translation deck groups: Velu x-coordinate for C of order 3 and 5 ----------
    if which == "all" || which == "odd" {
        for &kk in &[3u64, 5] {
            let mut done = false;
            for p2 in (300u64..4000).filter(|q| is_prime(*q)) {
                if done {
                    break;
                }
                let f2 = Fp::new(p2);
                for bb in 1..60u64 {
                    let e2 = WC { a: 0, b: 1, c: bb };
                    if f2.add(4, f2.mul(27, f2.mul(bb, bb))) == 0 {
                        continue;
                    }
                    let pts2 = w_points(&f2, &e2);
                    if pts2.len() < 150 {
                        continue;
                    }
                    let mut tgen: Pt = None;
                    for &pt in &pts2 {
                        let q = Some(pt);
                        if w_order(&f2, &e2, q) == kk {
                            tgen = q;
                            break;
                        }
                    }
                    if tgen.is_none() {
                        continue;
                    }
                    let torsion: Vec<Pt> = (1..kk).map(|j| w_mul(&f2, &e2, tgen, j)).collect();
                    // Velu x-coordinate of the quotient by C = <T>: t(P) = x + sum_{Q in C*} (x(P+Q) - x_Q)
                    let coord = |pt: Pt| -> Option<u64> {
                        let (x, _) = pt?;
                        let mut t = x;
                        for &tq in &torsion {
                            let (tx, _) = tq?;
                            let s = w_add(&f2, &e2, pt, tq);
                            let (sx, _) = s?;
                            t = f2.add(t, f2.sub(sx, tx));
                        }
                        Some(t)
                    };
                    let mut inv_ok = true;
                    let mut inv_checked = 0u64;
                    for &pt in &pts2 {
                        let p = Some(pt);
                        let shifted = w_add(&f2, &e2, p, tgen);
                        if let (Some(a), Some(b)) = (coord(p), coord(shifted)) {
                            inv_checked += 1;
                            if a != b {
                                inv_ok = false;
                            }
                        }
                    }
                    writeln!(
                        out,
                        "[odd] k={} p={} #E={} : Velu quotient coordinate invariant under C-translation on {} points: {}",
                        kk, p2, pts2.len() + 1, inv_checked, inv_ok
                    )
                    .unwrap();
                    degree_readoff(
                        &f2,
                        &e2,
                        coord,
                        &format!("translation deck of order 2k={} (rational C of order {})", 2 * kk, kk),
                        out,
                    );
                    done = true;
                    break;
                }
            }
            assert!(done, "no toy curve with the requested odd torsion");
        }
    }

    // ---------- non-cyclic full 2-torsion: t = x(2P), quotient by E[2] ----------
    if which == "all" || which == "noncyclic" {
        let mut got: Option<(u64, WC, u64)> = None;
        'nc: for p1 in (2000u64..9000).filter(|q| is_prime(*q)) {
            let f1 = Fp::new(p1);
            for r1 in 1..40u64 {
                for r2 in (r1 + 1)..60u64 {
                    let e1 = WC {
                        a: f1.neg(f1.add(r1, r2)),
                        b: f1.mul(r1, r2),
                        c: 0,
                    };
                    let n = w_points(&f1, &e1).len() as u64 + 1;
                    if n % 4 == 0 && is_prime(n / 4) && n / 4 > 100 {
                        got = Some((p1, e1, n / 4));
                        break 'nc;
                    }
                }
            }
        }
        let (p1, e1, l1) = got.expect("no full-2-torsion toy curve");
        let f1 = Fp::new(p1);
        writeln!(out, "=== full rational 2-torsion curve: p={} {:?} #E=4*{} ===", p1, e1, l1).unwrap();
        let qd = Quot::Double { target: e1 };
        fibre_test(&f1, &e1, &qd, 4, "non-cyclic C = E[2], t = x(2P)", out);

        // yield on this curve, k = 4 non-cyclic versus naive x-system on the same base
        yield_run(&f1, &e1, &qd, 4, l1, 4, 16, 3, 60, out);
        yield_run(&f1, &e1, &qd, 4, l1, 4, 16, 2, 60, out);
    }

    // ---------- Stage 3: relations per target at matched U ----------
    if which == "all" || which == "yield" {
        for k in [1u64, 2, 4, 8] {
            let q = quot(k);
            for &m in &[2u32, 3] {
                yield_run(&f, &w, &q, k, l, 8, 16, m, 60, out);
            }
        }
        // random-base and matched prime-order controls at matched U
        prime_order_control(l, 16, out);
    }

}

// Build a C-stable base with U unknowns (U fibres, 2kU points), then count relations
// per target for the t-system (on the quotient) and the x-system (on the same point set).
#[allow(clippy::too_many_arguments)]
fn yield_run(
    f: &Fp,
    src: &WC,
    q: &Quot,
    k: u64,
    l: u64,
    h: u64,
    u: usize,
    m: u32,
    ntargets: usize,
    out: &mut String,
) {
    let pts = w_points(f, src);
    let n = pts.len() as u64 + 1;
    assert_eq!(n, h * l);
    // generator of the prime-order subgroup G = [h] E(F_p)
    let mut g: Pt = None;
    for &pt in &pts {
        let cand = w_mul(f, src, Some(pt), h);
        if cand.is_some() && w_order(f, src, cand) == l {
            g = cand;
            break;
        }
    }
    assert!(g.is_some(), "no generator of the order-l subgroup");
    // collect U generic fibres in deterministic order
    let mut fibres: BTreeMap<u64, Vec<Pt>> = BTreeMap::new();
    for &pt in &pts {
        let p = Some(pt);
        if let Some((tx, _)) = q.map(f, src, p) {
            fibres.entry(tx).or_default().push(p);
        }
    }
    let full = (2 * k) as usize;
    let chosen: Vec<u64> = fibres
        .iter()
        .filter(|(_, v)| v.len() == full)
        .map(|(t, _)| *t)
        .take(u)
        .collect();
    if chosen.len() < u {
        writeln!(out, "[yield] k={} not enough generic fibres", k).unwrap();
        return;
    }
    let mut base: Vec<Pt> = Vec::new();
    for t in &chosen {
        for p in &fibres[t] {
            base.push(*p);
        }
    }
    base.sort_by_key(|p| p.unwrap());
    base.dedup();
    // quotient base: images of the fibres (2U points)
    let mut qbase: Vec<Pt> = Vec::new();
    for t in &chosen {
        let im = q.map(f, src, fibres[t][0]);
        qbase.push(im);
        qbase.push(w_neg(f, im));
    }
    qbase.sort_by_key(|p| p.unwrap());
    qbase.dedup();
    let tgt_curve = q.target();
    // random +-closed base of 2U points on the same curve (the naive matched-U arm)
    let mut rbase: Vec<Pt> = Vec::new();
    let mut rrng = Rng(0xabcd_5555_1111);
    while rbase.len() < 2 * u {
        let pt = Some(pts[(rrng.next() as usize) % pts.len()]);
        if !rbase.contains(&pt) && !rbase.contains(&w_neg(f, pt)) {
            rbase.push(pt);
            rbase.push(w_neg(f, pt));
        }
    }
    rbase.sort_by_key(|p| p.unwrap());
    let mut rng = Rng(0x5eed_1234_9876);
    let mut sum_t = 0u64;
    let mut sum_x = 0u64;
    let mut sum_r = 0u64;
    let mut used = 0u64;
    for _ in 0..ntargets {
        let j = 1 + rng.next() % (l - 1);
        let r = w_mul(f, src, g, j);
        let rt = q.map(f, src, r);
        sum_t += count_relations(f, &tgt_curve, &qbase, rt, m);
        sum_x += count_relations(f, src, &base, r, m);
        sum_r += count_relations(f, src, &rbase, r, m);
        used += 1;
    }
    let bt = qbase.len() as u64;
    let bx = base.len() as u64;
    // KN-FIND-007 exact means
    let mean_t = binom(bt + m as u64 - 1, m as u64) as f64 / (n / k) as f64;
    let mean_x = binom(bx + m as u64 - 1, m as u64) as f64 / n as f64;
    let obs_t = sum_t as f64 / used as f64;
    let obs_x = sum_x as f64 / used as f64;
    let obs_r = sum_r as f64 / used as f64;
    let mean_r = binom(2 * u as u64 + m as u64 - 1, m as u64) as f64 / n as f64;
    let mean_prime_order = binom(2 * u as u64 + m as u64 - 1, m as u64) as f64 / l as f64;
    writeln!(
        out,
        "[yield] k={} m={} U={} |F|={} ({} t-values) |phi(F)|={} targets={} | relations/target: t={:.4} (mean {:.4}) x-same-base={:.4} (mean {:.4}) random-2U={:.4} (mean {:.4}) | bundles x/t={:.3} (pred k^(m-1)={}) | t/random={:.3} (pred k={}) | t/prime-order-tie={:.3} (pred k/h={:.3})",
        k, m, u, bx, chosen.len(), bt, used, obs_t, mean_t, obs_x, mean_x, obs_r, mean_r,
        if obs_t > 0.0 { obs_x / obs_t } else { f64::NAN },
        k.pow(m - 1),
        if obs_r > 0.0 { obs_t / obs_r } else { f64::NAN },
        k,
        mean_t / mean_prime_order,
        k as f64 / h as f64
    )
    .unwrap();
}

// Matched prime-order curve: relations per target with a random base of 2U points.
fn prime_order_control(l: u64, u: usize, out: &mut String) {
    let mut best: Option<(u64, WC, u64)> = None;
    'pc: for p0 in ((l * 4 / 5).max(7)..=(l * 6 / 5)).filter(|q| is_prime(*q)) {
        let f0 = Fp::new(p0);
        for aa in 0..4u64 {
            for bb in 1..400u64 {
                // short Weierstrass with nonzero constant term: no forced rational 2-torsion
                let e0 = WC { a: 0, b: aa % p0, c: bb % p0 };
                if f0.add(f0.mul(4, f0.pow(aa, 3)), f0.mul(27, f0.mul(bb, bb))) == 0 {
                    continue;
                }
                let n = w_points(&f0, &e0).len() as u64 + 1;
                if is_prime(n) && ((n as f64 - l as f64).abs() / l as f64) < 0.10 {
                    best = Some((p0, e0, n));
                    break 'pc;
                }
            }
        }
    }
    match best {
        None => writeln!(out, "[control] no prime-order curve within 5% of l={}", l).unwrap(),
        Some((p0, e0, l0)) => {
            let f0 = Fp::new(p0);
            let pts = w_points(&f0, &e0);
            let mut rng = Rng(0xc0ffee);
            let mut base: Vec<Pt> = Vec::new();
            while base.len() < 2 * u {
                let pt = Some(pts[(rng.next() as usize) % pts.len()]);
                if !base.contains(&pt) && !base.contains(&w_neg(&f0, pt)) {
                    base.push(pt);
                    base.push(w_neg(&f0, pt));
                }
            }
            base.sort_by_key(|p| p.unwrap());
            for &m in &[2u32, 3] {
                let mut tot = 0u64;
                let nt = 60;
                for _ in 0..nt {
                    let j = 1 + rng.next() % (l0 - 1);
                    let r = w_mul(&f0, &e0, Some(pts[0]), j);
                    tot += count_relations(&f0, &e0, &base, r, m);
                }
                let mean = binom(2 * u as u64 + m as u64 - 1, m as u64) as f64 / l0 as f64;
                writeln!(
                    out,
                    "[control] prime-order p={} l={} (target l={}) m={} U={} random base 2U={} relations/target={:.4} exact mean={:.4}",
                    p0, l0, l, m, u, base.len(), tot as f64 / nt as f64, mean
                )
                .unwrap();
            }
        }
    }
}

fn solve3(f: &Fp, m: [[u64; 3]; 3], rhs: [u64; 3]) -> Option<(u64, u64, u64)> {
    let mut a = [
        [m[0][0], m[0][1], m[0][2], rhs[0]],
        [m[1][0], m[1][1], m[1][2], rhs[1]],
        [m[2][0], m[2][1], m[2][2], rhs[2]],
    ];
    for col in 0..3 {
        let mut piv = None;
        for r in col..3 {
            if a[r][col] != 0 {
                piv = Some(r);
                break;
            }
        }
        let pr = piv?;
        a.swap(col, pr);
        let inv = f.inv(a[col][col]);
        for c in 0..4 {
            a[col][c] = f.mul(a[col][c], inv);
        }
        for r in 0..3 {
            if r != col && a[r][col] != 0 {
                let factor = a[r][col];
                for c in 0..4 {
                    a[r][c] = f.sub(a[r][c], f.mul(factor, a[col][c]));
                }
            }
        }
    }
    Some((a[0][3], a[1][3], a[2][3]))
}
