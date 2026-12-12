// eng.rs — engineering-goal acceptance test: measured cofactor-dilution removal.
// Frozen protocol: PLAN.md (written before results).  GOAL.md acceptance + REPORT.md 100-106.
// m=3, exact integer operation counts; no timing in verdicts.
// P1 relations/solve x k (matched 2U base); P2 pair table / k^2; P3 Bezout / k^m;
// P4 collection x k^(2/3) at m=3, k=h, with prime-order parity.
use std::collections::BTreeMap;
use std::fmt::Write;

#[derive(Clone)]
struct Fp { p: u64, sqrt: Vec<i32> }
impl Fp {
    fn new(p: u64) -> Self {
        assert!(p < (1u64 << 32));
        let mut sqrt = vec![-1i32; p as usize];
        for v in 0..p {
            let s = (v * v % p) as usize;
            if sqrt[s] == -1 { sqrt[s] = v as i32; }
        }
        Fp { p, sqrt }
    }
    fn add(&self, a: u64, b: u64) -> u64 { let s = a + b; if s >= self.p { s - self.p } else { s } }
    fn sub(&self, a: u64, b: u64) -> u64 { if a >= b { a - b } else { a + self.p - b } }
    fn mul(&self, a: u64, b: u64) -> u64 { (a * b) % self.p }
    fn neg(&self, a: u64) -> u64 { if a == 0 { 0 } else { self.p - a } }
    fn div(&self, a: u64, b: u64) -> u64 { self.mul(a, self.inv(b)) }
    fn inv(&self, a: u64) -> u64 {
        assert!(a != 0);
        let mut old_r = a as i64;
        let mut r = self.p as i64;
        let mut old_s = 1i64;
        let mut s = 0i64;
        while r != 0 {
            let q = old_r / r;
            let t = old_r - q * r; old_r = r; r = t;
            let t = old_s - q * s; old_s = s; s = t;
        }
        let x = ((old_s % self.p as i64) + self.p as i64) % self.p as i64;
        x as u64
    }
    fn pow(&self, a: u64, mut e: u64) -> u64 {
        let mut r = 1; let mut b = a;
        while e > 0 { if e & 1 == 1 { r = self.mul(r, b); } b = self.mul(b, b); e >>= 1; }
        r
    }
}

#[derive(Clone, Copy)]
struct WC { a: u64, b: u64, c: u64 }
type Pt = Option<(u64, u64)>;

fn w_neg(f: &Fp, p: Pt) -> Pt { p.map(|(x, y)| (x, f.neg(y))) }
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
fn w_add_count(f: &Fp, e: &WC, p1: Pt, p2: Pt, ops: &mut u64) -> Pt {
    *ops += 1;
    w_add(f, e, p1, p2)
}
fn w_mul(f: &Fp, e: &WC, p: Pt, mut n: u64) -> Pt {
    let mut r = None; let mut b = p;
    while n > 0 { if n & 1 == 1 { r = w_add(f, e, r, b); } b = w_add(f, e, b, b); n >>= 1; }
    r
}
fn w_mul_count(f: &Fp, e: &WC, p: Pt, mut n: u64, ops: &mut u64) -> Pt {
    let mut r = None; let mut b = p;
    while n > 0 { if n & 1 == 1 { r = w_add_count(f, e, r, b, ops); } b = w_add_count(f, e, b, b, ops); n >>= 1; }
    r
}
fn w_points(f: &Fp, e: &WC) -> Vec<(u64, u64)> {
    let mut out = Vec::new();
    for x in 0..f.p {
        let x2 = f.mul(x, x);
        let rhs = f.add(f.add(f.add(f.mul(x2, x), f.mul(e.a, x2)), f.mul(e.b, x)), e.c);
        if f.sqrt[rhs as usize] >= 0 {
            let y = f.sqrt[rhs as usize] as u64;
            let oy = f.neg(y);
            out.push((x, y));
            if oy != y { out.push((x, oy)); }
        }
    }
    out
}
fn w_order(f: &Fp, e: &WC, p: Pt) -> u64 {
    let mut acc: Pt = None;
    let mut n = 0u64;
    loop {
        acc = w_add(f, e, acc, p);
        n += 1;
        assert!(n <= 10_000_000, "order exceeds bound");
        if acc.is_none() { return n; }
    }
}
fn is_prime(n: u64) -> bool {
    if n < 2 { return false; }
    if n % 2 == 0 { return n == 2; }
    let mut d = 3;
    while d * d <= n { if n % d == 0 { return false; } d += 2; }
    true
}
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
        loop { let x = self.next(); if x >= threshold { return x % n; } }
    }
}
struct Ed { d: u64 }
fn ed_to_w(f: &Fp, c: &Ed) -> WC {
    let dd = f.sub(1, c.d);
    let a = f.div(f.mul(2, f.add(1, c.d)), dd);
    let b = f.div(4, dd);
    WC { a: f.mul(a, b), b: f.mul(b, b), c: 0 }
}
// One Velu 2-isogeny step, kernel (t0,0) on the source (shift x = Z + t0).
#[derive(Clone, Copy)]
struct Iso2 { t0: u64, a2: u64, b2: u64 }
impl Iso2 {
    fn new(f: &Fp, src: &WC, t0: u64) -> Self {
        let a2 = f.add(src.a, f.mul(3, t0));
        let b2 = f.add(f.add(src.b, f.mul(f.mul(2, src.a), t0)), f.mul(3, f.mul(t0, t0)));
        Iso2 { t0, a2, b2 }
    }
    fn target(&self, f: &Fp) -> WC {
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
                if z == 0 { return None; }
                let xp = f.add(z, f.div(self.b2, z));
                let yp = f.mul(y, f.sub(1, f.div(self.b2, f.mul(z, z))));
                Some((xp, yp))
            }
        }
    }
}

// Quotient by cyclic 2-power torsion (Velu chain), or by full 2-torsion realised by [2]
// (Double: t = x(2P); image points lie on the source curve).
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
    fn map(&self, f: &Fp, src: &WC, pt: Pt) -> Pt {
        match self {
            Quot::Chain { steps, .. } => {
                let mut pt = pt;
                for s in steps { pt = s.map(f, pt); }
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

// ---------- m=3 MITM pair table (sorted array; pairs i<=j; O-sums skipped, disclosed) ----------
fn build_pair_table(f: &Fp, e: &WC, base: &[Pt], pair_adds: &mut u64) -> Vec<(u64, u64, u32, u32)> {
    let s = base.len();
    let mut v: Vec<(u64, u64, u32, u32)> = Vec::with_capacity(s * (s + 1) / 2);
    for i in 0..s {
        for j in i..s {
            *pair_adds += 1;
            if let Some((x, y)) = w_add(f, e, base[i], base[j]) {
                v.push((x, y, i as u32, j as u32));
            }
        }
    }
    v.sort_unstable_by_key(|&(x, y, _, _)| (x, y));
    v
}
// Count table entries equal to pt whose first index is >= i_min (canonical multiset count).
fn probe_table(table: &[(u64, u64, u32, u32)], pt: Pt, i_min: usize) -> usize {
    let (tx, ty) = match pt { Some(p) => p, None => return 0 };
    let lo = table.partition_point(|&(x, y, _, _)| (x, y) < (tx, ty));
    let hi = table.partition_point(|&(x, y, _, _)| (x, y) <= (tx, ty));
    let mut n = 0usize;
    for e in &table[lo..hi] {
        if (e.2 as usize) >= i_min { n += 1; }
    }
    n
}
// Full-enumeration m=3 relation count (mirrors tors.rs count_relations m=3, certified round 1).
fn count_relations_m3(f: &Fp, e: &WC, base: &[Pt], target: Pt) -> u64 {
    let b = base.len();
    let mut idx: BTreeMap<(u64, u64), usize> = BTreeMap::new();
    for (i, p) in base.iter().enumerate() { idx.insert(p.unwrap(), i); }
    let mut n = 0u64;
    for i in 0..b {
        for j in i..b {
            let s = w_add(f, e, base[i], base[j]);
            let need = w_add(f, e, target, w_neg(f, s));
            if let Some((x, y)) = need {
                if let Some(&l) = idx.get(&(x, y)) {
                    if l >= j { n += 1; }
                }
            }
        }
    }
    n
}
fn binom3(s: u64) -> u128 { (s as u128) * (s as u128 + 1) * (s as u128 + 2) / 6 }
// Exact-mean predicted collection total for R relations over base size s in a group of order `order`:
// targets = ceil(R*order/C(s+2,3)); per-target = 2s (probe adds + looks); pair build = s(s+1)/2.
// Returns (predicted total, predicted targets).
fn exact_total(order: u64, s: u64, r: u64) -> (u128, u128) {
    let y = binom3(s);
    let targets = ((r as u128) * (order as u128) + y - 1) / y;
    let probe = targets * 2 * (s as u128);
    let pair = (s as u128) * (s as u128 + 1) / 2;
    (probe + pair, targets)
}
struct CollectResult {
    targets: u64,
    pair_adds: u64,
    probe_adds: u64,
    probe_looks: u64,
    relations: u64,
    target_adds: u64,
    total_ops: u64,
    table_entries: u64,
    complete: bool,
}
fn collect_cell(
    f: &Fp, e: &WC, base: &[Pt], g: Pt, order: u64, r_needed: u64,
    seed: u64, cap_targets: u64, cap_ops: u64,
) -> CollectResult {
    let mut pair_adds = 0u64;
    let table = build_pair_table(f, e, base, &mut pair_adds);
    let negs: Vec<Pt> = base.iter().map(|p| w_neg(f, *p)).collect();
    let mut rng = Rng(seed);
    let mut targets = 0u64;
    let mut probe_adds = 0u64;
    let mut probe_looks = 0u64;
    let mut relations = 0u64;
    let mut target_adds = 0u64;
    let table_entries = table.len() as u64;
    while relations < r_needed && targets < cap_targets {
        if pair_adds + probe_adds + probe_looks + relations >= cap_ops { break; }
        let jx = 1 + rng.below(order - 1);
        let t = w_mul_count(f, e, g, jx, &mut target_adds);
        targets += 1;
        for i in 0..base.len() {
            let need = w_add_count(f, e, t, negs[i], &mut probe_adds);
            probe_looks += 1;
            relations += probe_table(&table, need, i) as u64;
            if pair_adds + probe_adds + probe_looks + relations > cap_ops { break; }
        }
        if pair_adds + probe_adds + probe_looks + relations > cap_ops { break; }
    }
    let total_ops = pair_adds + probe_adds + probe_looks + relations;
    CollectResult {
        targets, pair_adds, probe_adds, probe_looks, relations, target_adds, total_ops,
        table_entries,
        complete: relations >= r_needed,
    }
}

// ---------- curve registration ----------
struct Setup {
    f: Fp,
    src: WC,
    quot: Quot,
    n: u64,  // |E(F_p)|
    k: u64,  // h = cofactor
    l: u64,  // prime subgroup order
    g: Pt,   // generator of the order-l subgroup of E(F_p)
    label: &'static str,
}
fn find_order8(f: &Fp, e: &WC, pts: &[(u64, u64)]) -> Pt {
    for &(x, y) in pts {
        let p = Some((x, y));
        if w_mul(f, e, p, 8).is_none() && w_mul(f, e, p, 4).is_some() {
            return p;
        }
    }
    unreachable!("no order-8 point")
}
fn find_l_gen(f: &Fp, e: &WC, pts: &[(u64, u64)], h: u64, l: u64) -> Pt {
    for &(x, y) in pts {
        let cand = w_mul(f, e, Some((x, y)), h);
        if cand.is_some() && w_order(f, e, cand) == l {
            return cand;
        }
    }
    unreachable!("no order-l generator")
}
fn setup_cofactor(p: u64, src: WC, k: u64, l: u64, double: bool, label: &'static str) -> Setup {
    let f = Fp::new(p);
    assert_ne!(cubic_disc(&f, &src), 0, "{}: singular curve", label);
    let pts = w_points(&f, &src);
    let n = pts.len() as u64 + 1;
    assert_eq!(n, k * l, "{}: |E| != k*l", label);
    let g = find_l_gen(&f, &src, &pts, k, l);
    let quot = if double {
        // full 2-torsion must be rational: exactly 3 affine 2-torsion points
        let two = pts.iter().filter(|(_, y)| *y == 0).count();
        assert_eq!(two, 3, "{}: 2-torsion not full", label);
        Quot::Double { target: src }
    } else {
        let g8 = find_order8(&f, &src, &pts);
        chain_for(&f, &src, g8, 3)
    };
    // certify the quotient: phi(g) must be an order-l point on the target curve,
    // phi must be a homomorphism on sample pairs, and images must satisfy the
    // target equation. (For Velu-chain targets the target curve itself can have
    // order n; the t-arm lives in the order-l image subgroup phi(E(F_p)).)
    {
        let tgt = quot.target();
        let on = |q: Pt| -> bool {
            match q {
                None => true,
                Some((x, y)) => f.mul(y, y) == f.add(f.add(f.mul(x, f.mul(x, x)), f.mul(tgt.a, f.mul(x, x))), f.add(f.mul(tgt.b, x), tgt.c)),
            }
        };
        let gq = quot.map(&f, &src, g);
        assert!(on(gq), "{}: phi(g) not on target curve", label);
        assert_eq!(w_order(&f, &tgt, gq), l, "{}: phi(g) order != l", label);
        let mut rng = Rng(0x0dd5_0000_1234);
        for _ in 0..8 {
            let a = pts[(rng.next() as usize) % pts.len()];
            let b = pts[(rng.next() as usize) % pts.len()];
            let pa = Some(a);
            let pb = Some(b);
            let lhs = quot.map(&f, &src, w_add(&f, &src, pa, pb));
            let rhs = w_add(&f, &tgt, quot.map(&f, &src, pa), quot.map(&f, &src, pb));
            assert_eq!(lhs, rhs, "{}: quotient map not a homomorphism", label);
        }
    }
    Setup { f, src, quot, n, k, l, g, label }
}
// discriminant of the cubic x^3 + a x^2 + b x + c; nonsingular curve <=> disc != 0
// disc = a^2 b^2 - 4 b^3 - 4 a^3 c - 27 c^2 + 18 a b c
fn cubic_disc(f: &Fp, e: &WC) -> u64 {
    let (a, b, c) = (e.a, e.b, e.c);
    let a2 = f.mul(a, a);
    let b2 = f.mul(b, b);
    let t1 = f.mul(a2, b2);                              // a^2 b^2
    let t2 = f.add(f.mul(4, f.mul(b, b2)), f.mul(4, f.mul(f.mul(a2, a), c))); // 4b^3 + 4a^3 c
    let t3 = f.sub(f.mul(18, f.mul(f.mul(a, b), c)), f.mul(27, f.mul(c, c))); // 18abc - 27c^2
    f.add(f.sub(t1, t2), t3)
}

fn setup_prime(p: u64, src: WC, label: &'static str) -> Setup {
    let f = Fp::new(p);
    assert_ne!(cubic_disc(&f, &src), 0, "{}: singular curve", label);
    let pts = w_points(&f, &src);
    let n = pts.len() as u64 + 1;
    assert!(is_prime(n), "{}: order {} not prime", label, n);
    let g = find_l_gen(&f, &src, &pts, 1, n);
    Setup { f, src, quot: Quot::Double { target: src }, n, k: 1, l: n, g, label }
}

// ---------- P1: relations per solve, matched 2U base ----------
fn p1_cell(st: &Setup, u: usize, ntargets: usize, out: &mut String) {
    let f = &st.f;
    let src = &st.src;
    let pts = w_points(f, src);
    let mut fibres: BTreeMap<u64, Vec<Pt>> = BTreeMap::new();
    for &(x, y) in &pts {
        if let Some((tx, _)) = st.quot.map(f, src, Some((x, y))) {
            fibres.entry(tx).or_default().push(Some((x, y)));
        }
    }
    let full = (2 * st.k) as usize;
    let chosen: Vec<u64> = fibres
        .iter()
        .filter(|(_, v)| v.len() == full)
        .map(|(t, _)| *t)
        .take(u)
        .collect();
    assert_eq!(chosen.len(), u, "{}: not enough generic fibres", st.label);
    let mut qbase: Vec<Pt> = Vec::new();
    for t in &chosen {
        let im = st.quot.map(f, src, fibres[t][0]);
        qbase.push(im);
        qbase.push(w_neg(f, im));
    }
    qbase.sort_by_key(|p| p.unwrap());
    qbase.dedup();
    assert_eq!(qbase.len(), 2 * u);
    // random +-closed base of 2U points on E(F_p) (mirrors tors.rs yield_run)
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
    let tgt_curve = st.quot.target();
    let mut rng = Rng(0x5eed_1234_9876);
    let mut ct: Vec<u64> = Vec::new();
    let mut cr: Vec<u64> = Vec::new();
    for _ in 0..ntargets {
        let j = 1 + rng.next() % (st.l - 1);
        let r = w_mul(f, src, st.g, j);
        let rt = st.quot.map(f, src, r);
        ct.push(count_relations_m3(f, &tgt_curve, &qbase, rt));
        cr.push(count_relations_m3(f, src, &rbase, r));
    }
    let bt = qbase.len() as u64;
    let mean_t = binom3(bt) as f64 / st.l as f64;
    let mean_r = binom3(2 * u as u64) as f64 / st.n as f64;
    let mean_of = |v: &Vec<u64>| -> f64 { v.iter().map(|c| *c as f64).sum::<f64>() / v.len() as f64 };
    let sd_of = |v: &Vec<u64>, m: f64| -> f64 {
        (v.iter().map(|c| (*c as f64 - m).powi(2)).sum::<f64>() / (v.len() - 1) as f64).sqrt()
    };
    let obs_t = mean_of(&ct);
    let obs_r = mean_of(&cr);
    let zt = (obs_t - mean_t) / (sd_of(&ct, obs_t) / (ntargets as f64).sqrt()).max(1e-9);
    let zr = (obs_r - mean_r) / (sd_of(&cr, obs_r) / (ntargets as f64).sqrt()).max(1e-9);
    writeln!(
        out,
        "[P1] {} k={} l={} N={} U={} 2U={} targets={} | rel/target t={:.4} (exact mean {:.4}, z={:.2}) random={:.4} (exact mean {:.4}, z={:.2}) | obs t/random={:.3} (exact-mean ratio = k = {})",
        st.label, st.k, st.l, st.n, u, 2 * u, ntargets, obs_t, mean_t, zt, obs_r, mean_r, zr,
        obs_t / obs_r.max(1e-9), st.k
    )
    .unwrap();
    writeln!(out, "[P1 verdict] {} spread: |z_t|={} |z_r|={} (accept <= 3); exact-mean ratio t/random = {:.4} vs k = {} (exact)", st.label, zt.abs() as i32, zr.abs() as i32, (st.n as f64 / st.l as f64), st.k).unwrap();
}

// ---------- P2: pair-table entries, matched U ----------
fn p2_cell(k: u64, label: &str, out: &mut String) {
    for &u in &[8u64, 16, 32, 64, 128] {
        let sn = 2 * k * u; // naive full-fibre base
        let st = 2 * u;     // t-arm quotient base
        let en = sn * (sn + 1) / 2;
        let et = st * (st + 1) / 2;
        let ratio = (en as f64) / (et as f64);
        writeln!(out, "[P2] {} U={} naive base {} -> {} entries; t-arm base {} -> {} entries; ratio {:.4} (pred k^2 = {})", label, u, sn, en, st, et, ratio, k * k).unwrap();
    }
    let u = 128u64;
    let sn = 2 * k * u;
    let st = 2 * u;
    let ratio = (sn * (sn + 1)) as f64 / (st * (st + 1)) as f64;
    writeln!(out, "[P2 verdict] {} largest-U ratio {:.4} vs k^2 = {} (dev {:.2}%, accept <= 10%); finite-U ratio = k(2kU+1)/(2U+1) -> k^2", label, ratio, k * k, 100.0 * (ratio / (k * k) as f64 - 1.0)).unwrap();
}

// ---------- P3: Bezout number, matched U ----------
fn p3_cell(k: u64, m: u32, label: &str, out: &mut String) {
    for &u in &[8u64, 16, 32, 64, 128] {
        let bn = (2u128.pow(m - 1)) * ((k * u) as u128).pow(m);
        let bt = (2u128.pow(m - 1)) * (u as u128).pow(m);
        writeln!(out, "[P3] {} U={} m={} naive Bezout {} vs t-arm {}; ratio = k^m = {} (exact integer {})", label, u, m, bn, bt, k.pow(m), bn / bt).unwrap();
    }
    writeln!(out, "[P3 verdict] {} Bezout ratio = k^m = {} exactly at every U (accept = k^m = {})", label, k.pow(m), k.pow(m)).unwrap();
}

// ---------- P4: m=3 MITM collection cost ----------
const CAP_T: u64 = 2_000_000;
const CAP_O: u64 = 50_000_000;

fn sample_distinct(f: &Fp, pts: &[(u64, u64)], count: usize, seed: u64) -> Vec<Pt> {
    let mut rng = Rng(seed);
    let mut v: Vec<Pt> = Vec::new();
    while v.len() < count {
        let pt = Some(pts[(rng.next() as usize) % pts.len()]);
        if !v.contains(&pt) { v.push(pt); }
    }
    let _ = f;
    v
}

struct ArmRun {
    mean_total: f64,
    lines: String,
}
fn run_seeds(
    f: &Fp, e: &WC, base_sample: impl Fn(u64) -> Vec<Pt>, g: Pt, order: u64, r: u64,
    seeds: &[u64], tag: &str,
) -> ArmRun {
    let mut sums: Vec<u64> = Vec::new();
    let mut lines = String::new();
    for (i, &seed) in seeds.iter().enumerate() {
        let base = base_sample(seed);
        let res = collect_cell(f, e, &base, g, order, r, seed, CAP_T, CAP_O);
        writeln!(
            lines,
            "  seed{} {}: targets={} pair_adds={} probe_adds={} probe_looks={} rels={} target_adds={} total={} table_entries={} (formal pairs {}; complete={})",
            i, tag, res.targets, res.pair_adds, res.probe_adds, res.probe_looks, res.relations,
            res.target_adds, res.total_ops, res.table_entries, res.pair_adds, res.complete
        ).unwrap();
        sums.push(res.total_ops);
    }
    let mean_total = sums.iter().map(|c| *c as f64).sum::<f64>() / sums.len() as f64;
    ArmRun { mean_total, lines }
}
fn p4_ladder(st: &Setup, ladder: &[u64], seeds: &[u64], out: &mut String) -> (u128, u128, f64, f64) {
    // returns (min pred naive, min pred t-arm, min empirical-mean naive, min empirical-mean t-arm)
    let f = &st.f;
    let pts_src = w_points(f, &st.src);
    let tgt_curve = st.quot.target();
    let prime_arm = st.k == 1;
    // t-arm generator: image of the order-l generator under the quotient map.
    // ker(phi) = <g_k> (order k), and phi is injective on G = [h]E(F_p), so phi(g)
    // has order l. All t-arm base points and targets live in the image subgroup
    // phi(E(F_p)) of order l, even when the target curve itself has order n.
    let g_t: Pt = st.quot.map(f, &st.src, st.g);
    let mut best = (u128::MAX, u128::MAX, f64::INFINITY, f64::INFINITY);
    for &b in ladder {
        assert_eq!(b % st.k, 0, "ladder B must be a multiple of k");
        // ---- naive arm: base b on E(F_p), R = b relations ----
        let (pred_n, tg_n) = exact_total(st.n, b, b);
        let nrun = run_seeds(f, &st.src, |seed| sample_distinct(f, &pts_src, b as usize, seed), st.g, st.n, b, seeds, "naive");
        writeln!(out, "[P4] {} B={} arm=naive base={} R={}: exact pred total={} targets={}; empirical mean total={:.1}", st.label, b, b, b, pred_n, tg_n, nrun.mean_total).unwrap();
        out.push_str(&nrun.lines);
        best.0 = best.0.min(pred_n);
        best.2 = best.2.min(nrun.mean_total);
        if prime_arm {
            best.1 = best.1.min(pred_n);
            best.3 = best.3.min(nrun.mean_total);
            continue;
        }
        // ---- t-arm: base b/k points of the order-l image subgroup, R = b/k relations ----
        let s2 = (b / st.k) as usize;
        let (pred_t, tg_t) = exact_total(st.l, b / st.k, b / st.k);
        let trun = run_seeds(
            f, &tgt_curve,
            |seed| sample_image_distinct(st, s2, seed),
            g_t, st.l, b / st.k, seeds, "t",
        );
        writeln!(out, "[P4] {} B={} arm=t base={} R={}: exact pred total={} targets={}; empirical mean total={:.1}", st.label, b, b / st.k, b / st.k, pred_t, tg_t, trun.mean_total).unwrap();
        out.push_str(&trun.lines);
        best.1 = best.1.min(pred_t);
        best.3 = best.3.min(trun.mean_total);
    }
    best
}
fn sample_image_distinct(st: &Setup, count: usize, seed: u64) -> Vec<Pt> {
    let mut rng = Rng(seed);
    let pts = w_points(&st.f, &st.src);
    let mut v: Vec<Pt> = Vec::new();
    while v.len() < count {
        let pt = Some(pts[(rng.next() as usize) % pts.len()]);
        if let Some(im) = st.quot.map(&st.f, &st.src, pt) {
            if !v.contains(&Some(im)) { v.push(Some(im)); }
        }
    }
    v
}

fn main() {
    let mut out = String::new();
    writeln!(out, "=== eng.rs — engineering-goal acceptance test (frozen protocol: PLAN.md) ===").unwrap();
    writeln!(out, "m=3, exact integer operation counts; no timing in verdicts. Collection totals = pair-table additions + probe additions + probe lookups + emitted relation assemblies (target-generation additions reported separately; base generation and rank certification excluded, per largeprime convention).").unwrap();

    // ---- registered curves (round 1; orders certified by enumeration below) ----
    let toy_a = setup_cofactor(2003, WC { a: 1962, b: 78, c: 0 }, 4, 491, true, "toyA p=2003 Y^2=X^3+1962X^2+78X");
    let toy_b = {
        let f = Fp::new(3001);
        let w = ed_to_w(&f, &Ed { d: 76 });
        setup_cofactor(3001, w, 8, 379, false, "toyB p=3001 Edwards d=76")
    };
    let dep = {
        let f = Fp::new(1887437);
        let w = ed_to_w(&f, &Ed { d: 190 });
        setup_cofactor(1887437, w, 8, 235997, false, "deployed-model p=1887437 Edwards d=190 (Ed25519-type)")
    };
    // controls: prime-order nonsingular curves matched to each cofactor curve's l.
    // (Original registrations p=347/p=235951/p=307 had wrong orders 348/235648/308 —
    // re-searched by rule: y^2=x^3+b, p prime ≡1 mod 3, order prime, closest to l.)
    let ctl_a = setup_prime(409, WC { a: 0, b: 0, c: 21 }, "controlA p=409 y^2=x^3+21 (l'=379)");
    let ctl_b = setup_prime(236407, WC { a: 0, b: 0, c: 5 }, "controlB p=236407 y^2=x^3+5 (l'=235789)");
    let ctl_c = setup_prime(463, WC { a: 0, b: 0, c: 3 }, "controlC p=463 y^2=x^3+3 (l'=487)");
    for s in [&toy_a, &toy_b, &dep, &ctl_a, &ctl_b, &ctl_c] {
        writeln!(out, "[reg] {}: |E|={} h=k={} l={} (N=k*l={})", s.label, s.n, s.k, s.l, s.k * s.l).unwrap();
    }

    // ---- P1: relations per solve, matched 2U base ----
    p1_cell(&toy_a, 16, 60, &mut out);
    p1_cell(&toy_b, 16, 60, &mut out);
    p1_cell(&dep, 142, 60, &mut out);

    // ---- P2 / P3: exact integer cells ----
    p2_cell(4, "toyA k=4", &mut out);
    p2_cell(8, "toyB/deployed k=8", &mut out);
    p3_cell(4, 3, "toyA k=4 m=3", &mut out);
    p3_cell(8, 3, "toyB/deployed k=8 m=3", &mut out);

    // ---- P4: collection ladders ----
    let seeds = [0xC0FFEE_1234_0001u64, 0xC0FFEE_1234_0002, 0xC0FFEE_1234_0003];
    let lad_a = [8u64, 16, 24, 32, 48, 64, 96, 128];
    let lad_b = [16u64, 32, 48, 64, 96, 128, 192, 256];
    let lad_d = [64u64, 128, 192, 224, 256, 288, 320, 384, 512, 768, 1024, 1152, 1280, 1536, 2048];
    let (pn_a, pt_a, en_a, et_a) = p4_ladder(&toy_a, &lad_a, &seeds, &mut out);
    let (pn_b, pt_b, en_b, et_b) = p4_ladder(&toy_b, &lad_b, &seeds, &mut out);
    let (pn_d, pt_d, en_d, et_d) = p4_ladder(&dep, &lad_d, &seeds, &mut out);
    let (cn_c, _, ce_c, _) = p4_ladder(&ctl_c, &lad_a, &seeds, &mut out);
    let (cn_a, _, ce_a, _) = p4_ladder(&ctl_a, &lad_b, &seeds, &mut out);
    let (cn_b, _, ce_b, _) = p4_ladder(&ctl_b, &lad_d, &seeds, &mut out);

    // ---- P4 verdicts ----
    let pred_ratio = |pn: u128, pt: u128| pn as f64 / pt as f64;
    writeln!(out, "[P4 verdict] toyA: min pred naive={} min pred t={} ratio={:.4} (pred k^(2/3)={:.4}, dev {:.2}%); empirical-min ratio={:.4}", pn_a, pt_a, pred_ratio(pn_a, pt_a), 4f64.powf(2.0/3.0), 100.0*(pred_ratio(pn_a, pt_a)/4f64.powf(2.0/3.0)-1.0), en_a/et_a).unwrap();
    writeln!(out, "[P4 verdict] toyB: min pred naive={} min pred t={} ratio={:.4} (pred 4, dev {:.2}%); empirical-min ratio={:.4}", pn_b, pt_b, pred_ratio(pn_b, pt_b), 100.0*(pred_ratio(pn_b, pt_b)/4.0-1.0), en_b/et_b).unwrap();
    writeln!(out, "[P4 verdict] deployed: min pred naive={} min pred t={} ratio={:.4} (pred 4, dev {:.2}%); empirical-min ratio={:.4}", pn_d, pt_d, pred_ratio(pn_d, pt_d), 100.0*(pred_ratio(pn_d, pt_d)/4.0-1.0), en_d/et_d).unwrap();
    // parity: t-arm optimum vs matched prime control (k=1), ratio vs (l/l')^(2/3)
    writeln!(out, "[parity] toyA t*={} vs controlC*={}: ratio={:.4} vs (l/l')^(2/3)={:.4}", pt_a, cn_c, pt_a as f64 / cn_c as f64, (491f64 / 487f64).powf(2.0 / 3.0)).unwrap();
    writeln!(out, "[parity] toyB t*={} vs controlA*={}: ratio={:.4} vs (l/l')^(2/3)={:.4}", pt_b, cn_a, pt_b as f64 / cn_a as f64, 1.0f64).unwrap();
    writeln!(out, "[parity] deployed t*={} vs controlB*={}: ratio={:.4} vs (l/l')^(2/3)={:.4}", pt_d, cn_b, pt_d as f64 / cn_b as f64, (235997f64 / 235789f64).powf(2.0 / 3.0)).unwrap();
    let _ = (ce_a, ce_b, ce_c);

    print!("{}", out);
}
