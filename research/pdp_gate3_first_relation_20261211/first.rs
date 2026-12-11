//! PDP-gate 3 first-relation counted-work producer. The chart constructor and
//! exact RCB census are copied from `native.rs`; this binary adds the frozen
//! old-versus-RCB first-verified-relation algorithm and its charged extraction.
//! Every producer-side number is [pcc:unverified].
//!
//! `pdp_gate3_first first <p> <t> <old|rcb> <label> <out.json>` runs one
//! independent target and writes a `pdp-gate3/first/v1` record. The other
//! modes remain available for deterministic controls.
use crypto_lib::cryptanalysis::{
    challenge_ladder::is_prime_u64,
    f4_fp_tower::{RPoly, SquareRule, TowerF4Options, TowerRing, f4_tower},
    ic_boundary::{CountedGroup, GroupOps, PrimeCurve, PrimePoint},
    ic_framework::prime_tower::primitive_two_power_root,
};
use serde_json::{Value, json};
use std::{
    collections::{HashMap, HashSet},
    env, fs,
    time::Instant,
};

// Frozen bounds (PROTOCOL.md, "Bounds").
const MAX_DEGREE: u32 = 32;
const MAX_NNZ: u64 = 400_000_000;
const MAX_DENSE: u64 = 800_000_000;
const B_DIM: usize = 1 << 20;

fn peak_rss_kib() -> Option<u64> {
    fs::read_to_string("/proc/self/status")
        .ok()?
        .lines()
        .find_map(|l| {
            l.strip_prefix("VmHWM:")?
                .split_whitespace()
                .next()?
                .parse()
                .ok()
        })
}

// ── Fixture ──────────────────────────────────────────────────────────

struct Fixture {
    curve: PrimeCurve,
    r: u64,
    generator: PrimePoint,
}

fn fixture(p: u64) -> Result<Fixture, String> {
    let (a, b, r) = match p {
        769 => (2, 5, 751),
        12_289 => (2, 28, 12_373),
        _ => return Err("p is outside the frozen panel".into()),
    };
    if !is_prime_u64(p) || !is_prime_u64(r) {
        return Err("fixture primality check failed".into());
    }
    let curve = PrimeCurve { p, a, b };
    let mut order = 1u64;
    for x in 0..p {
        order += match curve.rhs(x) {
            0 => 1,
            rhs if curve.legendre(rhs) == 1 => 2,
            _ => 0,
        };
    }
    if order != r {
        return Err(format!("fixture order {order} != {r}"));
    }
    let (gx, gy) = (0..p)
        .find_map(|x| curve.sqrt(curve.rhs(x)).filter(|&y| y != 0).map(|y| (x, y)))
        .ok_or("fixture has no generator")?;
    let generator = PrimePoint::affine(gx, gy);
    if !curve.mul(&mut GroupOps::default(), generator, r).infinity {
        return Err("generator does not have order r".into());
    }
    Ok(Fixture {
        curve,
        r,
        generator,
    })
}

fn powm(mut b: u64, mut e: u64, p: u64) -> u64 {
    let mut acc = 1u64;
    b %= p;
    while e > 0 {
        if e & 1 == 1 {
            acc = (acc as u128 * b as u128 % p as u128) as u64;
        }
        b = (b as u128 * b as u128 % p as u128) as u64;
        e >>= 1;
    }
    acc
}

fn inv(a: u64, p: u64) -> u64 {
    powm(a, p - 2, p)
}

/// `V = μ_(2^t)` (g = 1), ascending residues.
fn base_set(p: u64, t: u32) -> Result<Vec<u64>, String> {
    let z = primitive_two_power_root(p, t).ok_or("2^t does not divide p - 1")?;
    let mut v: Vec<u64> = (0..(1u64 << t)).map(|k| powm(z, k, p)).collect();
    v.sort_unstable();
    v.dedup();
    if v.len() as u64 != 1u64 << t {
        return Err("base set has repeats".into());
    }
    Ok(v)
}

/// Signed base points: V ascending, the smaller ordinate first, then its
/// negative (a 2-torsion point once).
fn base_points(curve: &PrimeCurve, v: &[u64]) -> Vec<PrimePoint> {
    let p = curve.p;
    let mut out = Vec::new();
    for &x in v {
        if let Some(y) = curve.sqrt(curve.rhs(x)) {
            let y0 = y.min((p - y) % p);
            out.push(PrimePoint::affine(x, y0));
            if y0 != 0 {
                out.push(PrimePoint::affine(x, p - y0));
            }
        }
    }
    out
}

// ── Charts and the exhaustive reference ──────────────────────────────

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
enum Chart {
    G,
    C,
    I,
    Rcb,
}

impl Chart {
    fn parse(s: &str) -> Result<Self, String> {
        match s {
            "G" => Ok(Chart::G),
            "C" => Ok(Chart::C),
            "I" => Ok(Chart::I),
            "RCB" | "rcb" => Ok(Chart::Rcb),
            _ => Err(format!("unknown chart {s}")),
        }
    }
    fn name(self) -> &'static str {
        match self {
            Chart::G => "G",
            Chart::C => "C",
            Chart::I => "I",
            Chart::Rcb => "RCB",
        }
    }
}

/// The chart of a relation `(P1, …, Pm)` by `U = P1 + P2`.
fn chart_of(curve: &PrimeCurve, p1: PrimePoint, u: PrimePoint) -> Chart {
    if u.infinity {
        Chart::I
    } else if u == curve.neg(p1) {
        Chart::C
    } else {
        Chart::G
    }
}

fn add(curve: &PrimeCurve, a: PrimePoint, b: PrimePoint) -> PrimePoint {
    curve.add(&mut GroupOps::default(), a, b)
}

fn sub(curve: &PrimeCurve, a: PrimePoint, b: PrimePoint) -> PrimePoint {
    add(curve, a, curve.neg(b))
}

/// Every ordered tuple of signed base points with sum `q`, by meet in the
/// middle on `P1 + P2` (m = 3, 4) or directly (m = 2).
fn reference(
    curve: &PrimeCurve,
    pts: &[PrimePoint],
    m: usize,
    q: PrimePoint,
) -> Vec<Vec<PrimePoint>> {
    let key = |pt: &PrimePoint| (pt.infinity, pt.x, pt.y);
    let mut out = Vec::new();
    match m {
        2 => {
            let set: HashMap<_, _> = pts.iter().map(|pt| (key(pt), *pt)).collect();
            for &p1 in pts {
                let p2 = sub(curve, q, p1);
                if !p2.infinity && set.contains_key(&key(&p2)) {
                    out.push(vec![p1, p2]);
                }
            }
        }
        3 => {
            let set: HashMap<_, _> = pts.iter().map(|pt| (key(pt), *pt)).collect();
            for &p1 in pts {
                for &p2 in pts {
                    let p3 = sub(curve, q, add(curve, p1, p2));
                    if !p3.infinity && set.contains_key(&key(&p3)) {
                        out.push(vec![p1, p2, p3]);
                    }
                }
            }
        }
        4 => {
            let mut by_sum: HashMap<(bool, u64, u64), Vec<(PrimePoint, PrimePoint)>> =
                HashMap::new();
            for &p3 in pts {
                for &p4 in pts {
                    by_sum
                        .entry(key(&add(curve, p3, p4)))
                        .or_default()
                        .push((p3, p4));
                }
            }
            for &p1 in pts {
                for &p2 in pts {
                    let need = sub(curve, q, add(curve, p1, p2));
                    if let Some(list) = by_sum.get(&key(&need)) {
                        for &(p3, p4) in list {
                            out.push(vec![p1, p2, p3, p4]);
                        }
                    }
                }
            }
        }
        _ => unreachable!(),
    }
    out
}

fn reference3_counted(
    curve: &PrimeCurve,
    pts: &[PrimePoint],
    q: PrimePoint,
) -> (Vec<Vec<PrimePoint>>, GroupOps) {
    let key = |pt: &PrimePoint| (pt.infinity, pt.x, pt.y);
    let set: HashMap<_, _> = pts.iter().map(|pt| (key(pt), *pt)).collect();
    let mut ops = GroupOps::default();
    let mut out = Vec::new();
    for &p1 in pts {
        for &p2 in pts {
            let u = curve.add(&mut ops, p1, p2);
            let p3 = curve.add(&mut ops, q, curve.neg(u));
            if !p3.infinity && set.contains_key(&key(&p3)) {
                out.push(vec![p1, p2, p3]);
            }
        }
    }
    (out, ops)
}

fn group_ops_json(ops: &GroupOps) -> Value {
    json!({
        "adds": ops.adds, "doubles": ops.doubles,
        "fp_muls": ops.field_ops.muls, "fp_sqrs": ops.field_ops.sqrs,
        "fp_invs": ops.field_ops.invs,
    })
}

// ── Polynomials in the ring's variables (layout only) ────────────────

#[derive(Clone, Debug)]
struct Pol {
    n: usize,
    terms: HashMap<Vec<u32>, u64>,
}

impl Pol {
    fn zero(n: usize) -> Self {
        Pol {
            n,
            terms: HashMap::new(),
        }
    }
    fn constant(n: usize, c: u64, p: u64) -> Self {
        let mut f = Pol::zero(n);
        if !c.is_multiple_of(p) {
            f.terms.insert(vec![0; n], c % p);
        }
        f
    }
    fn var(n: usize, i: usize) -> Self {
        let mut e = vec![0; n];
        e[i] = 1;
        let mut f = Pol::zero(n);
        f.terms.insert(e, 1);
        f
    }
    fn add(&self, o: &Pol, p: u64) -> Pol {
        let mut f = self.clone();
        for (e, &c) in &o.terms {
            let s = f.terms.entry(e.clone()).or_insert(0);
            *s = (*s + c) % p;
        }
        f.terms.retain(|_, c| *c != 0);
        f
    }
    fn scale(&self, k: u64, p: u64) -> Pol {
        let mut f = Pol::zero(self.n);
        for (e, &c) in &self.terms {
            let v = (c as u128 * (k % p) as u128 % p as u128) as u64;
            if v != 0 {
                f.terms.insert(e.clone(), v);
            }
        }
        f
    }
    fn sub(&self, o: &Pol, p: u64) -> Pol {
        self.add(&o.scale(p - 1, p), p)
    }
    fn mul(&self, o: &Pol, p: u64) -> Pol {
        let mut f = Pol::zero(self.n);
        for (e1, &c1) in &self.terms {
            for (e2, &c2) in &o.terms {
                let e: Vec<u32> = e1.iter().zip(e2).map(|(a, b)| a + b).collect();
                let s = f.terms.entry(e).or_insert(0);
                *s = ((*s as u128 + c1 as u128 * c2 as u128) % p as u128) as u64;
            }
        }
        f.terms.retain(|_, c| *c != 0);
        f
    }
    fn raw(&self) -> Vec<(Vec<u32>, u64)> {
        let mut v: Vec<_> = self.terms.iter().map(|(e, &c)| (e.clone(), c)).collect();
        v.sort();
        v
    }
}

/// `x³ + ax + b`.
fn f_of(x: &Pol, a: u64, b: u64, p: u64) -> Pol {
    let n = x.n;
    x.mul(x, p)
        .mul(x, p)
        .add(&x.scale(a, p), p)
        .add(&Pol::constant(n, b, p), p)
}

/// `S₃(N₁/D₁, N₂/D₂, N₃/D₃)` with the squared denominators cleared:
/// `(N1D2 − N2D1)² N3² − 2[(N1D2 + N2D1)(N1N2 + aD1D2) + 2b D1²D2²] N3D3
///  + [(N1N2 − aD1D2)² − 4b(N1D2 + N2D1)D1D2] D3²`.
fn s3_frac(x1: (&Pol, &Pol), x2: (&Pol, &Pol), x3: (&Pol, &Pol), a: u64, b: u64, p: u64) -> Pol {
    let (n1, d1) = x1;
    let (n2, d2) = x2;
    let (n3, d3) = x3;
    let dd = n1.mul(d2, p).sub(&n2.mul(d1, p), p);
    let ss = n1.mul(d2, p).add(&n2.mul(d1, p), p);
    let pr = n1.mul(n2, p);
    let dprod = d1.mul(d2, p);
    let al = dd.mul(&dd, p);
    let be = ss
        .mul(&pr.add(&dprod.scale(a, p), p), p)
        .add(&dprod.mul(&dprod, p).scale(2 * b % p, p), p)
        .scale(p - 2, p);
    let q = pr.sub(&dprod.scale(a, p), p);
    let ga = q.mul(&q, p).sub(&ss.mul(&dprod, p).scale(4 * b % p, p), p);
    al.mul(n3, p)
        .mul(n3, p)
        .add(&be.mul(n3, p).mul(d3, p), p)
        .add(&ga.mul(d3, p).mul(d3, p), p)
}

/// `4f(x1)·x2 − (3x1² + a)² + 8x1·f(x1)`: `x2 = x(2P1)`.
fn doubling(x1: &Pol, x2: &Pol, a: u64, b: u64, p: u64) -> Pol {
    let n = x1.n;
    let f1 = f_of(x1, a, b, p);
    let tt = x1.mul(x1, p).scale(3, p).add(&Pol::constant(n, a, p), p);
    f1.mul(x2, p)
        .scale(4, p)
        .sub(&tt.mul(&tt, p), p)
        .add(&x1.mul(&f1, p).scale(8, p), p)
}

/// General-`a` RCB Algorithm 1 in the same operation order as the tested
/// native implementations. Inputs and output are homogeneous `(X:Y:Z)`.
fn rcb_add_poly(
    p1: (&Pol, &Pol, &Pol),
    p2: (&Pol, &Pol, &Pol),
    a: u64,
    b3: u64,
    p: u64,
) -> [Pol; 3] {
    let (x1, y1, z1) = p1;
    let (x2, y2, z2) = p2;
    let mut t0 = x1.mul(x2, p);
    let mut t1 = y1.mul(y2, p);
    let mut t2 = z1.mul(z2, p);
    let mut t3 = x1.add(y1, p);
    let mut t4 = x2.add(y2, p);
    t3 = t3.mul(&t4, p);
    t4 = t0.add(&t1, p);
    t3 = t3.sub(&t4, p);
    t4 = x1.add(z1, p);
    let mut t5 = x2.add(z2, p);
    t4 = t4.mul(&t5, p);
    t5 = t0.add(&t2, p);
    t4 = t4.sub(&t5, p);
    t5 = y1.add(z1, p);
    let mut x3 = y2.add(z2, p);
    t5 = t5.mul(&x3, p);
    x3 = t1.add(&t2, p);
    t5 = t5.sub(&x3, p);
    let mut z3 = t4.scale(a, p);
    x3 = t2.scale(b3, p);
    z3 = x3.add(&z3, p);
    x3 = t1.sub(&z3, p);
    z3 = t1.add(&z3, p);
    let mut y3 = x3.mul(&z3, p);
    t1 = t0.add(&t0, p);
    t1 = t1.add(&t0, p);
    t2 = t2.scale(a, p);
    t4 = t4.scale(b3, p);
    t1 = t1.add(&t2, p);
    t2 = t0.sub(&t2, p);
    t2 = t2.scale(a, p);
    t4 = t4.add(&t2, p);
    t0 = t1.mul(&t4, p);
    y3 = y3.add(&t0, p);
    t0 = t5.mul(&t4, p);
    x3 = t3.mul(&x3, p);
    x3 = x3.sub(&t0, p);
    t0 = t3.mul(&t1, p);
    z3 = t5.mul(&z3, p);
    z3 = z3.add(&t0, p);
    [x3, y3, z3]
}

/// Numeric general-`a` RCB addition for independent arithmetic controls.
fn rcb_add_u64(curve: &PrimeCurve, p1: PrimePoint, p2: PrimePoint) -> PrimePoint {
    let p = curve.p;
    let mm = |x: u64, y: u64| (x as u128 * y as u128 % p as u128) as u64;
    let ad = |x: u64, y: u64| (x + y) % p;
    let sb = |x: u64, y: u64| (x + p - y) % p;
    let (x1, y1, z1) = if p1.infinity {
        (0, 1, 0)
    } else {
        (p1.x, p1.y, 1)
    };
    let (x2, y2, z2) = if p2.infinity {
        (0, 1, 0)
    } else {
        (p2.x, p2.y, 1)
    };
    let mut t0 = mm(x1, x2);
    let mut t1 = mm(y1, y2);
    let mut t2 = mm(z1, z2);
    let mut t3 = ad(x1, y1);
    let mut t4 = ad(x2, y2);
    t3 = mm(t3, t4);
    t4 = ad(t0, t1);
    t3 = sb(t3, t4);
    t4 = ad(x1, z1);
    let mut t5 = ad(x2, z2);
    t4 = mm(t4, t5);
    t5 = ad(t0, t2);
    t4 = sb(t4, t5);
    t5 = ad(y1, z1);
    let mut x3 = ad(y2, z2);
    t5 = mm(t5, x3);
    x3 = ad(t1, t2);
    t5 = sb(t5, x3);
    let mut z3 = mm(curve.a, t4);
    x3 = mm(3 * curve.b % p, t2);
    z3 = ad(x3, z3);
    x3 = sb(t1, z3);
    z3 = ad(t1, z3);
    let mut y3 = mm(x3, z3);
    t1 = ad(t0, t0);
    t1 = ad(t1, t0);
    t2 = mm(curve.a, t2);
    t4 = mm(3 * curve.b % p, t4);
    t1 = ad(t1, t2);
    t2 = sb(t0, t2);
    t2 = mm(curve.a, t2);
    t4 = ad(t4, t2);
    t0 = mm(t1, t4);
    y3 = ad(y3, t0);
    t0 = mm(t5, t4);
    x3 = mm(t3, x3);
    x3 = sb(x3, t0);
    t0 = mm(t3, t1);
    z3 = mm(t5, z3);
    z3 = ad(z3, t0);
    if z3 == 0 {
        assert_eq!(x3, 0, "RCB infinity has nonzero X");
        assert_ne!(y3, 0, "RCB returned the zero projective vector");
        PrimePoint::INFINITY
    } else {
        let zi = inv(z3, p);
        PrimePoint::affine(mm(x3, zi), mm(y3, zi))
    }
}

struct System {
    ring: TowerRing,
    eqs: Vec<Pol>,
    free_names: Vec<&'static str>,
    selector: bool,
}

/// The chart system of PROTOCOL.md, "Systems". Tower blocks are leaf-major
/// (`Y_(i,j)` at `i·t + j`), the selector follows, then the free variables.
fn build(fx: &Fixture, m: usize, chart: Chart, t: usize, q: PrimePoint) -> Result<System, String> {
    let (p, a, b) = (fx.curve.p, fx.curve.a, fx.curve.b);
    let selector = m == 4 && chart != Chart::I;
    let free_names: Vec<&'static str> = match (m, chart) {
        (2, Chart::G) => vec!["y", "h"],
        (2, Chart::C) => vec![],
        (3, Chart::G) => vec!["u", "v", "y", "h"],
        (3, Chart::Rcb) => vec!["y1", "y2", "y3"],
        (3, Chart::C) | (3, Chart::I) => vec![],
        (4, Chart::G) => vec!["u", "v", "y", "h", "w"],
        (4, Chart::C) => vec!["w"],
        (4, Chart::I) => vec![],
        _ => return Err(format!("no chart {} at m = {m}", chart.name())),
    };
    let n_tower = m * t + usize::from(selector);
    let n_free = free_names.len();
    let n = n_tower + n_free;
    let mut rules = Vec::with_capacity(n_tower);
    for i in 0..m {
        for j in 0..t {
            rules.push(if j + 1 == t {
                SquareRule {
                    next: None,
                    a: 0,
                    b: 0,
                    c: 0,
                    d: 1,
                }
            } else {
                SquareRule {
                    next: Some((i * t + j + 1) as u8),
                    a: 0,
                    b: 1,
                    c: 0,
                    d: 0,
                }
            });
        }
    }
    if selector {
        rules.push(SquareRule {
            next: None,
            a: 0,
            b: 0,
            c: 1,
            d: 0,
        });
    }
    let ring = TowerRing::new(p, rules, n_free);
    let x: Vec<Pol> = (0..m).map(|i| Pol::var(n, i * t)).collect();
    let fv = |name: &str| {
        Pol::var(
            n,
            n_tower + free_names.iter().position(|&s| s == name).unwrap(),
        )
    };
    let one = Pol::constant(n, 1, p);
    let c = |v: u64| Pol::constant(n, v, p);
    let (xq, yq) = (c(q.x), c(q.y));
    let mut eqs = Vec::new();
    if chart == Chart::Rcb {
        if m != 3 {
            return Err("the substituted RCB system is defined only at m = 3".into());
        }
        let y: Vec<Pol> = (0..3).map(|i| fv(free_names[i])).collect();
        for i in 0..3 {
            eqs.push(y[i].mul(&y[i], p).sub(&f_of(&x[i], a, b, p), p));
        }
        let u = rcb_add_poly((&x[0], &y[0], &one), (&x[1], &y[1], &one), a, 3 * b % p, p);
        let total = rcb_add_poly((&u[0], &u[1], &u[2]), (&x[2], &y[2], &one), a, 3 * b % p, p);
        eqs.push(total[0].sub(&total[2].mul(&xq, p), p));
        eqs.push(total[1].sub(&total[2].mul(&yq, p), p));
        return Ok(System {
            ring,
            eqs,
            free_names,
            selector,
        });
    }
    // The lifted pair (P1, P2) -> U.
    let ux = match chart {
        Chart::G => {
            let y = fv("y");
            let h = fv("h");
            let (u, v) = if m == 2 {
                (xq.clone(), yq.clone())
            } else {
                (fv("u"), fv("v"))
            };
            if m != 2 {
                eqs.push(v.mul(&v, p).sub(&f_of(&u, a, b, p), p));
            }
            eqs.push(y.mul(&y, p).sub(&f_of(&x[0], a, b, p), p));
            let du = u.sub(&x[0], p);
            let rhs = v.add(&y, p);
            eqs.push(
                du.mul(&du, p)
                    .mul(&x[1].add(&u, p).add(&x[0], p), p)
                    .sub(&rhs.mul(&rhs, p), p),
            );
            eqs.push(h.mul(&du, p).sub(&one, p));
            Some(u)
        }
        Chart::C => {
            eqs.push(doubling(&x[0], &x[1], a, b, p));
            if m == 2 {
                eqs.push(x[0].sub(&xq, p));
            }
            Some(x[0].clone())
        }
        Chart::I => {
            eqs.push(x[1].sub(&x[0], p));
            None
        }
        Chart::Rcb => unreachable!("RCB returned before the old chart constructor"),
    };
    // The rest: m = 3 terminal, m = 4 pair (P3, P4) -> W and terminal.
    match (m, ux) {
        (2, _) => {}
        (3, Some(u)) => eqs.push(s3_frac((&u, &one), (&x[2], &one), (&xq, &one), a, b, p)),
        (3, None) => eqs.push(x[2].sub(&xq, p)),
        (4, Some(u)) => {
            let w = fv("w");
            let z = Pol::var(n, m * t);
            eqs.push(s3_frac((&x[2], &one), (&x[3], &one), (&w, &z), a, b, p));
            eqs.push(s3_frac((&u, &one), (&w, &z), (&xq, &one), a, b, p));
            eqs.push(one.sub(&z, p).mul(&w.sub(&one, p), p));
        }
        (4, None) => eqs.push(s3_frac((&x[2], &one), (&x[3], &one), (&xq, &one), a, b, p)),
        _ => unreachable!(),
    }
    Ok(System {
        ring,
        eqs,
        free_names,
        selector,
    })
}

/// A reference relation as a point of its chart's system (PROTOCOL.md, C1).
fn chart_point(fx: &Fixture, sys: &System, m: usize, t: usize, rel: &[PrimePoint]) -> Vec<u64> {
    let p = fx.curve.p;
    let n_tower = sys.ring.n_tower();
    let mut pt = vec![0u64; sys.ring.n_vars()];
    for i in 0..m {
        let mut y = rel[i].x;
        for j in 0..t {
            pt[i * t + j] = y;
            y = (y as u128 * y as u128 % p as u128) as u64;
        }
    }
    let u = add(&fx.curve, rel[0], rel[1]);
    let wpt = if m == 4 {
        add(&fx.curve, rel[2], rel[3])
    } else {
        PrimePoint::INFINITY
    };
    if sys.selector {
        pt[m * t] = u64::from(!wpt.infinity);
    }
    for (k, name) in sys.free_names.iter().enumerate() {
        pt[n_tower + k] = match *name {
            "u" => u.x,
            "v" => u.y,
            "y" => rel[0].y,
            "y1" => rel[0].y,
            "y2" => rel[1].y,
            "y3" => rel[2].y,
            "h" => inv((u.x + p - rel[0].x) % p, p),
            "w" => {
                if wpt.infinity {
                    1
                } else {
                    wpt.x
                }
            }
            _ => unreachable!(),
        };
    }
    pt
}

/// The rules hold at the point: `Y² = rule(Y)` for every tower variable.
fn rules_hold(ring: &TowerRing, pt: &[u64]) -> bool {
    let p = ring.p;
    let mm = |a: u64, b: u64| (a as u128 * b as u128 % p as u128) as u64;
    ring.rules.iter().enumerate().all(|(j, r)| {
        let yj = pt[j];
        let yn = r.next.map(|k| pt[k as usize]).unwrap_or(0);
        let rhs = (mm(r.a, mm(yj, yn)) + mm(r.b, yn) + mm(r.c, yj) + r.d) % p;
        mm(yj, yj) == rhs
    })
}

#[derive(Default, Debug)]
struct Census {
    candidates: u64,
    field_checks: u64,
    field_failures: u64,
    algebraic_accepts: u64,
    distinct_algebraic: usize,
    target_checks: u64,
    spurious: u64,
    missing: usize,
    first: Option<Vec<PrimePoint>>,
}

#[derive(Default, Debug, Clone)]
struct Work {
    f4_muladds: u64,
    extraction_muls: u64,
    extraction_sqrs: u64,
    extraction_adds: u64,
    extraction_invs: u64,
    target_muls: u64,
    target_sqrs: u64,
    target_invs: u64,
    candidates: u64,
    algebraic_accepts: u64,
    spurious_rejected: u64,
    unpriced_native_group_adds: u64,
}

impl Work {
    fn total(&self) -> u64 {
        self.f4_muladds
            + self.extraction_muls
            + self.extraction_sqrs
            + self.extraction_adds
            + 32 * self.extraction_invs
            + self.target_muls
            + self.target_sqrs
            + 32 * self.target_invs
    }

    fn merge(&mut self, other: &Work) {
        self.f4_muladds += other.f4_muladds;
        self.extraction_muls += other.extraction_muls;
        self.extraction_sqrs += other.extraction_sqrs;
        self.extraction_adds += other.extraction_adds;
        self.extraction_invs += other.extraction_invs;
        self.target_muls += other.target_muls;
        self.target_sqrs += other.target_sqrs;
        self.target_invs += other.target_invs;
        self.candidates += other.candidates;
        self.algebraic_accepts += other.algebraic_accepts;
        self.spurious_rejected += other.spurious_rejected;
        self.unpriced_native_group_adds += other.unpriced_native_group_adds;
    }

    fn merge_encoding_ops(&mut self, ops: GroupOps) {
        self.extraction_muls += ops.field_ops.muls;
        self.extraction_sqrs += ops.field_ops.sqrs;
        self.extraction_invs += ops.field_ops.invs;
        self.unpriced_native_group_adds += ops.adds + ops.doubles;
    }

    fn merge_target_ops(&mut self, ops: GroupOps) {
        self.target_muls += ops.field_ops.muls;
        self.target_sqrs += ops.field_ops.sqrs;
        self.target_invs += ops.field_ops.invs;
        self.unpriced_native_group_adds += ops.adds + ops.doubles;
    }

    fn json(&self) -> Value {
        json!({
            "unit": "pdp-gate3-work/v1",
            "total": self.total(),
            "f4_muladds": self.f4_muladds,
            "extraction_fp_muls": self.extraction_muls,
            "extraction_fp_sqrs": self.extraction_sqrs,
            "extraction_fp_adds": self.extraction_adds,
            "extraction_fp_invs": self.extraction_invs,
            "target_check_fp_muls": self.target_muls,
            "target_check_fp_sqrs": self.target_sqrs,
            "target_check_fp_invs": self.target_invs,
            "candidate_evaluations": self.candidates,
            "algebraic_accepts": self.algebraic_accepts,
            "spurious_rejected": self.spurious_rejected,
            "unpriced_native_group_adds": self.unpriced_native_group_adds,
            "inversion_weight": 32,
        })
    }
}

fn mm_work(a: u64, b: u64, p: u64, square: bool, work: &mut Work) -> u64 {
    if square {
        work.extraction_sqrs += 1;
    } else {
        work.extraction_muls += 1;
    }
    (a as u128 * b as u128 % p as u128) as u64
}

fn add_work(a: u64, b: u64, p: u64, work: &mut Work) -> u64 {
    work.extraction_adds += 1;
    (a + b) % p
}

fn powm_work(mut b: u64, mut e: u64, p: u64, work: &mut Work) -> u64 {
    let mut acc = 1u64;
    b %= p;
    while e > 0 {
        if e & 1 == 1 {
            acc = mm_work(acc, b, p, false, work);
        }
        b = mm_work(b, b, p, true, work);
        e >>= 1;
    }
    acc
}

fn eval_pol_work(f: &Pol, pt: &[u64], p: u64, work: &mut Work) -> u64 {
    let mut acc = 0u64;
    for (e, &c) in &f.terms {
        let mut term = c;
        for (i, &exponent) in e.iter().enumerate() {
            if exponent != 0 {
                let power = powm_work(pt[i], u64::from(exponent), p, work);
                term = mm_work(term, power, p, false, work);
            }
        }
        acc = add_work(acc, term, p, work);
    }
    acc
}

fn rules_hold_work(ring: &TowerRing, pt: &[u64], work: &mut Work) -> bool {
    let p = ring.p;
    ring.rules.iter().enumerate().all(|(j, r)| {
        let yj = pt[j];
        let yn = r.next.map(|k| pt[k as usize]).unwrap_or(0);
        let yjyn = mm_work(yj, yn, p, false, work);
        let left = mm_work(r.a, yjyn, p, false, work);
        let byn = mm_work(r.b, yn, p, false, work);
        let cyj = mm_work(r.c, yj, p, false, work);
        let rhs = add_work(
            add_work(add_work(left, byn, p, work), cyj, p, work),
            r.d,
            p,
            work,
        );
        mm_work(yj, yj, p, true, work) == rhs
    })
}

fn tuple_key(rel: &[PrimePoint]) -> Vec<(u64, u64)> {
    rel.iter().map(|pt| (pt.x, pt.y)).collect()
}

fn field_element_ok(c: u64, p: u64) -> bool {
    c < p && powm(c, p, p) == c
}

fn chart_point_counted(
    fx: &Fixture,
    sys: &System,
    t: usize,
    rel: &[PrimePoint],
    chart: Chart,
    u: Option<PrimePoint>,
    work: &mut Work,
) -> Vec<u64> {
    let p = fx.curve.p;
    let n_tower = sys.ring.n_tower();
    let mut pt = vec![0u64; sys.ring.n_vars()];
    for i in 0..3 {
        let mut y = rel[i].x;
        for j in 0..t {
            pt[i * t + j] = y;
            work.extraction_sqrs += 1;
            y = (y as u128 * y as u128 % p as u128) as u64;
        }
    }
    if chart == Chart::Rcb {
        for (k, name) in sys.free_names.iter().enumerate() {
            pt[n_tower + k] = match *name {
                "y1" => rel[0].y,
                "y2" => rel[1].y,
                "y3" => rel[2].y,
                _ => unreachable!(),
            };
        }
        return pt;
    }
    let u = u.expect("old chart encoding supplies its pair sum");
    for (k, name) in sys.free_names.iter().enumerate() {
        pt[n_tower + k] = match *name {
            "u" => u.x,
            "v" => u.y,
            "y" => rel[0].y,
            "h" => {
                work.extraction_invs += 1;
                inv((u.x + p - rel[0].x) % p, p)
            }
            _ => unreachable!("first-relation m=3 has no w coordinate"),
        };
    }
    pt
}

fn extract_first(
    fx: &Fixture,
    pts: &[PrimePoint],
    t: usize,
    q: PrimePoint,
    chart: Chart,
    sys: &System,
) -> Result<(Option<Vec<PrimePoint>>, Work), String> {
    let mut work = Work::default();
    for &p1 in pts {
        for &p2 in pts {
            for &p3 in pts {
                let rel = vec![p1, p2, p3];
                let u = if chart == Chart::Rcb {
                    None
                } else {
                    let mut ops = GroupOps::default();
                    let u = fx.curve.add(&mut ops, p1, p2);
                    work.merge_encoding_ops(ops);
                    if chart_of(&fx.curve, p1, u) != chart {
                        continue;
                    }
                    Some(u)
                };
                work.candidates += 1;
                let enc = chart_point_counted(fx, sys, t, &rel, chart, u, &mut work);
                if !rules_hold_work(&sys.ring, &enc, &mut work)
                    || !sys
                        .eqs
                        .iter()
                        .all(|g| eval_pol_work(g, &enc, fx.curve.p, &mut work) == 0)
                {
                    continue;
                }
                work.algebraic_accepts += 1;
                let mut ops = GroupOps::default();
                let left = fx.curve.add(&mut ops, p1, p2);
                let sum = fx.curve.add(&mut ops, left, p3);
                work.merge_target_ops(ops);
                let on_curve = rel.iter().all(|&pt| {
                    work.target_muls += 3;
                    work.target_sqrs += 1;
                    fx.curve.is_on_curve(pt)
                });
                if sum != q || !on_curve {
                    if chart == Chart::Rcb {
                        return Err("spurious rational RCB encoding".into());
                    }
                    work.spurious_rejected += 1;
                    continue;
                }
                return Ok((Some(rel), work));
            }
        }
    }
    Ok((None, work))
}

/// Exhaust the canonical F_p encodings of the substituted RCB system. There
/// are no auxiliary free coordinates, so this is a complete rational census,
/// not merely a completeness sample drawn from known relations.
fn census_rcb(
    fx: &Fixture,
    pts: &[PrimePoint],
    t: usize,
    q: PrimePoint,
    sys: &System,
    input: &[RPoly],
    reference: &[Vec<PrimePoint>],
) -> Census {
    let mut out = Census::default();
    let p = fx.curve.p;
    let mut algebraic = HashSet::new();
    let expected: HashSet<_> = reference.iter().map(|r| tuple_key(r)).collect();
    for &p1 in pts {
        for &p2 in pts {
            for &p3 in pts {
                out.candidates += 1;
                let rel = vec![p1, p2, p3];
                let enc = chart_point(fx, sys, 3, t, &rel);
                let field_ok = enc.iter().all(|&c| {
                    out.field_checks += 1;
                    let ok = field_element_ok(c, p);
                    out.field_failures += u64::from(!ok);
                    ok
                });
                if !field_ok {
                    continue;
                }
                if !rules_hold(&sys.ring, &enc)
                    || !input.iter().all(|g| sys.ring.eval(g, &enc) == 0)
                {
                    continue;
                }
                out.algebraic_accepts += 1;
                algebraic.insert(tuple_key(&rel));
                out.target_checks += 1;
                let sum = add(&fx.curve, add(&fx.curve, p1, p2), p3);
                if sum != q || rel.iter().any(|&pt| !fx.curve.is_on_curve(pt)) {
                    out.spurious += 1;
                } else if out.first.is_none() {
                    out.first = Some(rel);
                }
            }
        }
    }
    out.distinct_algebraic = algebraic.len();
    out.missing = expected.difference(&algebraic).count();
    out
}

fn rcb_numeric_control(fx: &Fixture, pts: &[PrimePoint]) -> (u64, u64) {
    let mut cases = 0;
    let mut failures = 0;
    let mut controls = vec![PrimePoint::INFINITY];
    controls.extend_from_slice(pts);
    for &a in &controls {
        for &b in &controls {
            cases += 1;
            let got = rcb_add_u64(&fx.curve, a, b);
            let want = add(&fx.curve, a, b);
            if got != want || !fx.curve.is_on_curve(got) {
                failures += 1;
            }
        }
    }
    (cases, failures)
}

// ── Targets ──────────────────────────────────────────────────────────

/// The first m-tuple of signed base points, lexicographic in index, whose
/// relation lies in `want` with a sum other than O (G: distinct points).
fn planted(
    fx: &Fixture,
    pts: &[PrimePoint],
    m: usize,
    want: Chart,
) -> Option<(Vec<PrimePoint>, PrimePoint)> {
    let curve = &fx.curve;
    if want == Chart::C
        && !pts.iter().any(|&p1| {
            let p2 = curve.neg(curve.double(&mut GroupOps::default(), p1));
            pts.contains(&p2)
        })
    {
        return None;
    }
    if want == Chart::I && m == 2 {
        return None;
    }
    let n = pts.len();
    let mut idx = vec![0usize; m];
    if n == 0 {
        return None;
    }
    loop {
        let tup: Vec<PrimePoint> = idx.iter().map(|&i| pts[i]).collect();
        let distinct = (0..m).all(|i| (i + 1..m).all(|j| idx[i] != idx[j]));
        let u = add(curve, tup[0], tup[1]);
        let mut q = u;
        for &pt in &tup[2..] {
            q = add(curve, q, pt);
        }
        if !q.infinity && chart_of(curve, tup[0], u) == want && (want != Chart::G || distinct) {
            return Some((tup, q));
        }
        // next index tuple
        let mut k = m;
        loop {
            if k == 0 {
                return None;
            }
            k -= 1;
            idx[k] += 1;
            if idx[k] < n {
                break;
            }
            idx[k] = 0;
        }
    }
}

fn target(
    fx: &Fixture,
    pts: &[PrimePoint],
    m: usize,
    label: &str,
) -> Result<(PrimePoint, Value), String> {
    if let Some(k) = label.strip_prefix('k') {
        let k: u64 = k.parse().map_err(|_| format!("bad label {label}"))?;
        let q = fx.curve.mul(&mut GroupOps::default(), fx.generator, k);
        return Ok((q, json!({"kind": "scalar", "k": k})));
    }
    let want = match label {
        "plantG" => Chart::G,
        "plantC" => Chart::C,
        "plantI" => Chart::I,
        _ => return Err(format!("bad label {label}")),
    };
    let (tup, q) =
        planted(fx, pts, m, want).ok_or(format!("{label} does not exist in this cell"))?;
    let tv: Vec<Value> = tup.iter().map(|pt| json!([pt.x, pt.y])).collect();
    Ok((
        q,
        json!({"kind": "planted", "chart": want.name(), "tuple": tv}),
    ))
}

fn labels(fx: &Fixture, pts: &[PrimePoint], m: usize) -> Vec<String> {
    let mut out = Vec::new();
    for (lab, ch) in [
        ("plantG", Chart::G),
        ("plantC", Chart::C),
        ("plantI", Chart::I),
    ] {
        if planted(fx, pts, m, ch).is_some() {
            out.push(lab.to_string());
        }
    }
    out.extend((1..=8).map(|k| format!("k{k}")));
    out
}

fn charts(m: usize) -> &'static [Chart] {
    if m == 2 {
        &[Chart::G, Chart::C]
    } else {
        &[Chart::G, Chart::C, Chart::I]
    }
}

// ── Main ─────────────────────────────────────────────────────────────

fn census_json(c: &Census) -> Value {
    json!({
        "candidates": c.candidates,
        "field_checks": c.field_checks,
        "field_failures": c.field_failures,
        "algebraic_accepts": c.algebraic_accepts,
        "distinct_algebraic": c.distinct_algebraic,
        "target_checks": c.target_checks,
        "spurious": c.spurious,
        "missing": c.missing,
        "first": c.first.as_ref().map(|r| r.iter().map(|pt| json!([pt.x, pt.y])).collect::<Vec<_>>()),
    })
}

fn first_relation(
    fx: &Fixture,
    pts: &[PrimePoint],
    t: usize,
    q: PrimePoint,
    arm: &str,
) -> Result<
    (
        Option<Vec<PrimePoint>>,
        Work,
        Vec<Value>,
        String,
        GroupOps,
        usize,
    ),
    String,
> {
    let (rels, reference_ops) = reference3_counted(&fx.curve, pts, q);
    let expected: HashSet<_> = rels.iter().map(|r| tuple_key(r)).collect();
    let mut evaluator_ops = reference_ops;
    let charts: Vec<Chart> = match arm {
        "old" => vec![Chart::G, Chart::C, Chart::I],
        "rcb" => vec![Chart::Rcb],
        _ => return Err(format!("unknown first-relation arm {arm}")),
    };
    let mut total = Work::default();
    let mut calls = Vec::new();
    for chart in charts {
        let chart_rels = rels
            .iter()
            .filter(|r| {
                chart == Chart::Rcb || {
                    let u = fx.curve.add(&mut evaluator_ops, r[0], r[1]);
                    chart_of(&fx.curve, r[0], u) == chart
                }
            })
            .count();
        let sys = build(fx, 3, chart, t, q)?;
        let input: Vec<RPoly> = sys
            .eqs
            .iter()
            .map(|e| sys.ring.from_raw(&e.raw()))
            .collect();
        let opts = TowerF4Options::new(MAX_DEGREE)
            .with_max_nnz(MAX_NNZ)
            .with_max_dense(MAX_DENSE);
        let rep = f4_tower(&input, &sys.ring, &opts);
        let complete = !rep.oversize && !rep.timed_out && rep.pairs_above_bound == 0;
        let quotient_dimension = if complete && !rep.inconsistent {
            rep.quotient_dimension(&sys.ring, B_DIM)
        } else {
            None
        };
        total.f4_muladds += rep.muladds;
        calls.push(json!({
            "chart": chart.name(), "complete": complete,
            "inconsistent": rep.inconsistent,
            "solving_degree_max": rep.solving_degree_max,
            "muladds": rep.muladds, "quotient_dimension": quotient_dimension,
            "oversize": rep.oversize, "timed_out": rep.timed_out,
            "pairs_above_bound": rep.pairs_above_bound,
            "reference_relations": chart_rels,
        }));
        if !complete {
            return Ok((
                None,
                total,
                calls,
                "stopped".into(),
                evaluator_ops,
                rels.len(),
            ));
        }
        if rep.inconsistent {
            if chart_rels != 0 {
                return Err(format!(
                    "F4 refuted {} with {chart_rels} reference relations",
                    chart.name()
                ));
            }
            continue;
        }
        let (first, extraction) = extract_first(fx, pts, t, q, chart, &sys)?;
        total.merge(&extraction);
        if let Some(rel) = first {
            if !expected.contains(&tuple_key(&rel)) {
                return Err("extracted relation is absent from the independent reference".into());
            }
            return Ok((
                Some(rel),
                total,
                calls,
                "complete".into(),
                evaluator_ops,
                rels.len(),
            ));
        }
        if chart_rels != 0 {
            return Err(format!(
                "complete consistent {} extraction missed its reference",
                chart.name()
            ));
        }
    }
    Ok((
        None,
        total,
        calls,
        "complete".into(),
        evaluator_ops,
        rels.len(),
    ))
}

fn parse<T: std::str::FromStr>(s: &str, what: &str) -> Result<T, String> {
    s.parse().map_err(|_| format!("bad {what}: {s}"))
}

fn run() -> Result<bool, String> {
    let args: Vec<String> = env::args().collect();
    let usage = "pdp_gate3_first first <p> <t> <old|rcb> <label> <out.json> | plan <p> <m> <t> | census <p> <t> <label> <out.json> | case <p> <m> <chart> <t> <label> <out.json>";
    match args.get(1).map(String::as_str) {
        Some("plan") if args.len() == 5 => {
            let p: u64 = parse(&args[2], "p")?;
            let m: usize = parse(&args[3], "m")?;
            let t: u32 = parse(&args[4], "t")?;
            let fx = fixture(p)?;
            let v = base_set(p, t)?;
            let pts = base_points(&fx.curve, &v);
            for l in labels(&fx, &pts, m) {
                println!("{l}");
            }
            eprintln!(
                "plan p={p} m={m} t={t}: |V|={} signed base points {} charts {}",
                v.len(),
                pts.len(),
                charts(m).iter().map(|c| c.name()).collect::<String>()
            );
            Ok(true)
        }
        Some("census") if args.len() == 6 => {
            let p: u64 = parse(&args[2], "p")?;
            let t: usize = parse(&args[3], "t")?;
            let label = &args[4];
            let out = &args[5];
            let fx = fixture(p)?;
            let v = base_set(p, t as u32)?;
            let pts = base_points(&fx.curve, &v);
            let (q, tinfo) = target(&fx, &pts, 3, label)?;
            let rels = reference(&fx.curve, &pts, 3, q);
            let sys = build(&fx, 3, Chart::Rcb, t, q)?;
            let input: Vec<RPoly> = sys
                .eqs
                .iter()
                .map(|e| sys.ring.from_raw(&e.raw()))
                .collect();
            let census = census_rcb(&fx, &pts, t, q, &sys, &input, &rels);
            let (numeric_cases, numeric_failures) = rcb_numeric_control(&fx, &pts);
            let rec = json!({
                "schema": "pdp-gate3/census/v1",
                "p": p, "a": fx.curve.a, "b": fx.curve.b, "r": fx.r,
                "m": 3, "t": t, "label": label,
                "target": {"x": q.x, "y": q.y, "info": tinfo},
                "base": {"V": v.len(), "signed_points": pts.len()},
                "system": {
                    "n_tower": sys.ring.n_tower(), "n_free": sys.ring.n_free,
                    "free": sys.free_names, "equations": sys.eqs.len(),
                    "input_terms": input.iter().map(|g| g.monos.len()).collect::<Vec<_>>(),
                },
                "reference_relations": rels.len(),
                "numeric_rcb": {"cases": numeric_cases, "failures": numeric_failures},
                "census": census_json(&census),
            });
            fs::write(out, serde_json::to_string_pretty(&rec).unwrap() + "\n")
                .map_err(|e| format!("write {out}: {e}"))?;
            println!(
                "p={p} t={t} {label}: candidates={} algebraic={} reference={} spurious={} missing={} numeric_fail={}",
                census.candidates,
                census.distinct_algebraic,
                rels.len(),
                census.spurious,
                census.missing,
                numeric_failures
            );
            if census.spurious != 0
                || census.missing != 0
                || census.field_failures != 0
                || numeric_failures != 0
                || census.distinct_algebraic != rels.len()
            {
                println!("status error");
                return Err("RCB census/control mismatch".into());
            }
            println!("status complete");
            Ok(true)
        }
        Some("first") if args.len() == 7 => {
            let p: u64 = parse(&args[2], "p")?;
            let t: usize = parse(&args[3], "t")?;
            let arm = &args[4];
            let label = &args[5];
            let out = &args[6];
            let fx = fixture(p)?;
            let v = base_set(p, t as u32)?;
            let pts = base_points(&fx.curve, &v);
            let (q, tinfo) = target(&fx, &pts, 3, label)?;
            let (first, work, calls, status, reference_ops, reference_count) =
                first_relation(&fx, &pts, t, q, arm)?;
            let rec = json!({
                "schema": "pdp-gate3/first/v1",
                "p": p, "a": fx.curve.a, "b": fx.curve.b, "r": fx.r,
                "m": 3, "t": t, "arm": arm, "label": label,
                "target": {"x": q.x, "y": q.y, "info": tinfo},
                "base": {"V": v.len(), "signed_points": pts.len()},
                "status": status,
                "work": work.json(),
                "evaluator_reference": {"relations": reference_count, "ops": group_ops_json(&reference_ops)},
                "first": first.as_ref().map(|r| r.iter().map(|pt| json!([pt.x, pt.y])).collect::<Vec<_>>()),
                "calls": calls,
            });
            fs::write(out, serde_json::to_string_pretty(&rec).unwrap() + "\n")
                .map_err(|e| format!("write {out}: {e}"))?;
            println!(
                "p={p} t={t} arm={arm} {label}: work={} first={} status={status}",
                work.total(),
                first.is_some()
            );
            println!("status {status}");
            Ok(true)
        }
        Some("case") if args.len() == 8 => {
            let started = Instant::now();
            let p: u64 = parse(&args[2], "p")?;
            let m: usize = parse(&args[3], "m")?;
            let chart = Chart::parse(&args[4])?;
            let t: usize = parse(&args[5], "t")?;
            let label = &args[6];
            let out = &args[7];
            let chart_admitted = charts(m).contains(&chart) || (m == 3 && chart == Chart::Rcb);
            if !(2..=4).contains(&m) || !chart_admitted {
                return Err(format!(
                    "chart {} at m = {m} is outside the protocol",
                    chart.name()
                ));
            }
            let fx = fixture(p)?;
            let v = base_set(p, t as u32)?;
            let pts = base_points(&fx.curve, &v);
            let (q, tinfo) = target(&fx, &pts, m, label)?;
            if q.infinity {
                return Err("target is O".into());
            }
            // Exhaustive reference (independent of F4).
            let rels = reference(&fx.curve, &pts, m, q);
            let mut per_chart = HashMap::new();
            for r in &rels {
                let u = add(&fx.curve, r[0], r[1]);
                *per_chart
                    .entry(chart_of(&fx.curve, r[0], u).name())
                    .or_insert(0u64) += 1;
            }
            let ref_this = if chart == Chart::Rcb {
                rels.len() as u64
            } else {
                per_chart.get(chart.name()).copied().unwrap_or(0)
            };
            // System and C1.
            let sys = build(&fx, m, chart, t, q)?;
            let input: Vec<RPoly> = sys
                .eqs
                .iter()
                .map(|e| sys.ring.from_raw(&e.raw()))
                .collect();
            let degrees: Vec<u32> = sys
                .eqs
                .iter()
                .map(|e| {
                    e.terms
                        .keys()
                        .map(|k| k.iter().sum::<u32>())
                        .max()
                        .unwrap_or(0)
                })
                .collect();
            let (mut c1_checked, mut c1_fail) = (0u64, 0u64);
            for r in &rels {
                let u = add(&fx.curve, r[0], r[1]);
                if chart != Chart::Rcb && chart_of(&fx.curve, r[0], u) != chart {
                    continue;
                }
                c1_checked += 1;
                let pt = chart_point(&fx, &sys, m, t, r);
                let ok =
                    rules_hold(&sys.ring, &pt) && input.iter().all(|g| sys.ring.eval(g, &pt) == 0);
                if !ok {
                    c1_fail += 1;
                }
            }
            let setup_ms = started.elapsed().as_secs_f64() * 1e3;
            // Complete, count-bounded F4: no deadline.
            let opts = TowerF4Options::new(MAX_DEGREE)
                .with_max_nnz(MAX_NNZ)
                .with_max_dense(MAX_DENSE);
            let f4_started = Instant::now();
            let rep = f4_tower(&input, &sys.ring, &opts);
            let f4_ms = f4_started.elapsed().as_secs_f64() * 1e3;
            let complete = !rep.oversize && !rep.timed_out && rep.pairs_above_bound == 0;
            let quotient_dimension = if complete && !rep.inconsistent {
                rep.quotient_dimension(&sys.ring, B_DIM)
            } else {
                None
            };
            let census =
                (chart == Chart::Rcb).then(|| census_rcb(&fx, &pts, t, q, &sys, &input, &rels));
            let status = if complete { "complete" } else { "stopped" };
            let stop_reason = if complete {
                Value::Null
            } else if rep.oversize {
                json!("oversize")
            } else if rep.pairs_above_bound > 0 {
                json!("degree_cap")
            } else {
                json!("timed_out")
            };
            let system = json!({
                "n_tower": sys.ring.n_tower(), "n_free": sys.ring.n_free,
                "free": sys.free_names, "selector": sys.selector,
                "equations": sys.eqs.len(), "input_degrees": degrees,
                "input_terms": input.iter().map(|g| g.monos.len()).collect::<Vec<_>>(),
            });
            let reference_v = json!({
                "relations_all_charts": rels.len(),
                "relations_G": per_chart.get("G").copied().unwrap_or(0),
                "relations_C": per_chart.get("C").copied().unwrap_or(0),
                "relations_I": per_chart.get("I").copied().unwrap_or(0),
                "relations_RCB": rels.len(),
                "relations_this_chart": ref_this,
            });
            let stopped_step = rep.stopped_step.as_ref().map(|s| {
                json!({"degree": s.degree, "nnz": s.nnz, "cols": s.cols,
                       "s_rows": s.s_rows, "reducer_rows": s.reducer_rows})
            });
            let trace: Vec<Value> = rep
                .trace
                .iter()
                .map(|s| {
                    json!({"degree": s.degree, "s_rows": s.s_rows, "reducer_rows": s.reducer_rows,
                           "cols": s.cols, "nnz": s.nnz, "residual_rows": s.residual_rows})
                })
                .collect();
            let mut f4 = serde_json::Map::new();
            for (k, val) in [
                ("status", json!(status)),
                ("stop_reason", stop_reason),
                ("inconsistent", json!(rep.inconsistent)),
                ("complete", json!(complete)),
                ("solving_degree_max", json!(rep.solving_degree_max)),
                ("degree_reached", json!(rep.degree_reached)),
                ("last_productive_degree", json!(rep.last_productive_degree)),
                ("muladds", json!(rep.muladds)),
                ("steps", json!(rep.steps)),
                ("max_rows", json!(rep.max_rows)),
                ("max_cols", json!(rep.max_cols)),
                ("max_nnz", json!(rep.max_nnz)),
                ("max_dense_entries", json!(rep.max_dense_entries)),
                ("pairs_above_bound", json!(rep.pairs_above_bound)),
                ("oversize", json!(rep.oversize)),
                ("timed_out", json!(rep.timed_out)),
                ("basis_len", json!(rep.basis.len())),
                ("quotient_dimension", json!(quotient_dimension)),
                ("stopped_step", json!(stopped_step)),
                ("trace", json!(trace)),
            ] {
                f4.insert(k.to_string(), val);
            }
            let mut rec = serde_json::Map::new();
            for (k, val) in [
                ("schema", json!("pdp-gate3/case/v1")),
                ("p", json!(p)),
                ("a", json!(fx.curve.a)),
                ("b", json!(fx.curve.b)),
                ("r", json!(fx.r)),
                ("generator", json!([fx.generator.x, fx.generator.y])),
                ("m", json!(m)),
                ("chart", json!(chart.name())),
                ("t", json!(t)),
                ("label", json!(label)),
                ("target", json!({"x": q.x, "y": q.y, "info": tinfo})),
                ("base", json!({"V": v.len(), "signed_points": pts.len()})),
                ("system", system),
                ("reference", reference_v),
                ("c1", json!({"checked": c1_checked, "failures": c1_fail})),
                (
                    "census",
                    census.as_ref().map(census_json).unwrap_or(Value::Null),
                ),
                (
                    "bounds",
                    json!({"max_degree": MAX_DEGREE, "max_nnz": MAX_NNZ, "max_dense": MAX_DENSE, "deadline": Value::Null}),
                ),
                ("f4", Value::Object(f4)),
                (
                    "diagnostics",
                    json!({"setup_ms": setup_ms, "f4_ms": f4_ms, "peak_rss_kib": peak_rss_kib()}),
                ),
            ] {
                rec.insert(k.to_string(), val);
            }
            let rec = Value::Object(rec);
            fs::write(out, serde_json::to_string_pretty(&rec).unwrap() + "\n")
                .map_err(|e| format!("write {out}: {e}"))?;
            println!(
                "p={p} m={m} chart={} t={t} {label}: ref={ref_this} c1={c1_checked}/{c1_fail} inconsistent={} D={} muladds={} Dquot={:?} {status}",
                chart.name(),
                rep.inconsistent,
                rep.solving_degree_max,
                rep.muladds,
                quotient_dimension
            );
            if let Some(c) = &census {
                println!(
                    "census: algebraic={} spurious={} missing={} field_failures={}",
                    c.distinct_algebraic, c.spurious, c.missing, c.field_failures
                );
                if c.spurious != 0
                    || c.missing != 0
                    || c.field_failures != 0
                    || c.distinct_algebraic != rels.len()
                {
                    println!("status error");
                    return Err("RCB case census mismatch".into());
                }
            }
            println!("status {status}");
            Ok(true)
        }
        _ => Err(usage.into()),
    }
}

fn main() {
    match run() {
        Ok(_) => {}
        Err(e) => {
            eprintln!("error: {e}");
            println!("status error");
            std::process::exit(2);
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn system_input(sys: &System) -> Vec<RPoly> {
        sys.eqs
            .iter()
            .map(|e| sys.ring.from_raw(&e.raw()))
            .collect()
    }

    #[test]
    fn rcb_shape_and_old_generic_shape_are_distinct() {
        let fx = fixture(769).unwrap();
        let v = base_set(769, 2).unwrap();
        let pts = base_points(&fx.curve, &v);
        let (q, _) = target(&fx, &pts, 3, "plantG").unwrap();
        let rcb = build(&fx, 3, Chart::Rcb, 2, q).unwrap();
        assert_eq!(rcb.ring.n_free, 3);
        assert_eq!(rcb.eqs.len(), 5);
        assert_eq!(rcb.free_names, ["y1", "y2", "y3"]);
        assert!(rcb.eqs.iter().all(|e| {
            e.terms
                .keys()
                .map(|m| m.iter().sum::<u32>())
                .max()
                .unwrap_or(0)
                <= 10
        }));
        let old = build(&fx, 3, Chart::G, 2, q).unwrap();
        assert_eq!(old.ring.n_free, 4);
        assert_eq!(old.free_names, ["u", "v", "y", "h"]);
        assert_eq!(old.eqs.len(), 5);
    }

    #[test]
    fn field_gate_rejects_unreduced_coordinates() {
        assert!(field_element_ok(0, 769));
        assert!(field_element_ok(1, 769));
        assert!(field_element_ok(768, 769));
        assert!(!field_element_ok(769, 769));
        assert!(!field_element_ok(770, 769));
    }

    #[test]
    fn counted_evaluation_and_extraction_are_correct() {
        let fx = fixture(769).unwrap();
        let x = Pol::var(1, 0);
        let f = x
            .mul(&x, fx.curve.p)
            .add(&x.scale(2, fx.curve.p), fx.curve.p)
            .add(&Pol::constant(1, 3, fx.curve.p), fx.curve.p);
        let mut work = Work::default();
        assert_eq!(eval_pol_work(&f, &[4], fx.curve.p, &mut work), 27);
        assert!(work.total() != 0);

        let v = base_set(769, 2).unwrap();
        let pts = base_points(&fx.curve, &v);
        let (q, _) = target(&fx, &pts, 3, "plantG").unwrap();
        let rels = reference(&fx.curve, &pts, 3, q);
        for chart in [Chart::G, Chart::Rcb] {
            let sys = build(&fx, 3, chart, 2, q).unwrap();
            let (first, _) = extract_first(&fx, &pts, 2, q, chart, &sys).unwrap();
            let first = first.expect("planted relation");
            assert!(rels.iter().any(|r| tuple_key(r) == tuple_key(&first)));
        }
    }

    #[test]
    fn rcb_matches_affine_on_every_p769_pair() {
        let fx = fixture(769).unwrap();
        let mut points = vec![PrimePoint::INFINITY];
        for x in 0..fx.curve.p {
            if let Some(y) = fx.curve.sqrt(fx.curve.rhs(x)) {
                points.push(PrimePoint::affine(x, y));
                if y != 0 {
                    points.push(PrimePoint::affine(x, fx.curve.p - y));
                }
            }
        }
        assert_eq!(points.len() as u64, fx.r);
        for &a in &points {
            for &b in &points {
                let got = rcb_add_u64(&fx.curve, a, b);
                assert_eq!(got, add(&fx.curve, a, b), "RCB mismatch on {a:?} + {b:?}");
                assert!(fx.curve.is_on_curve(got));
            }
        }
    }

    #[test]
    fn rcb_census_matches_reference_on_frozen_controls() {
        let fx = fixture(769).unwrap();
        let v = base_set(769, 2).unwrap();
        let pts = base_points(&fx.curve, &v);
        for label in ["plantG", "plantI", "k1"] {
            let (q, _) = target(&fx, &pts, 3, label).unwrap();
            let rels = reference(&fx.curve, &pts, 3, q);
            let sys = build(&fx, 3, Chart::Rcb, 2, q).unwrap();
            let input = system_input(&sys);
            let census = census_rcb(&fx, &pts, 2, q, &sys, &input, &rels);
            assert_eq!(census.field_failures, 0, "{label}");
            assert_eq!(census.spurious, 0, "{label}");
            assert_eq!(census.missing, 0, "{label}");
            assert_eq!(census.distinct_algebraic, rels.len(), "{label}");
            assert_eq!(census.first.is_some(), !rels.is_empty(), "{label}");
        }
    }

    #[test]
    fn mutated_target_rejects_the_planted_encoding() {
        let fx = fixture(769).unwrap();
        let v = base_set(769, 2).unwrap();
        let pts = base_points(&fx.curve, &v);
        let (rel, q) = planted(&fx, &pts, 3, Chart::G).unwrap();
        let bad = PrimePoint::affine((q.x + 1) % fx.curve.p, q.y);
        let sys = build(&fx, 3, Chart::Rcb, 2, bad).unwrap();
        let input = system_input(&sys);
        let enc = chart_point(&fx, &sys, 3, 2, &rel);
        assert!(rules_hold(&sys.ring, &enc));
        assert!(input.iter().any(|g| sys.ring.eval(g, &enc) != 0));
    }
}
