// AF-1: approximate sum-compatible filters versus the sub-MITM gap, prime-field ECDLP.
// Exact arithmetic mod p (Tonelli-Shanks, no sqrt tables, no full point storage).
// See PLAN_AF.md for the frozen predictions and the falsifier.

use std::collections::HashMap;

#[derive(Clone, Copy)]
struct Fp {
    p: u64,
}
impl Fp {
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
            if e & 1 == 1 {
                r = self.mul(r, a);
            }
            a = self.mul(a, a);
            e >>= 1;
        }
        r
    }
    fn legendre(&self, a: u64) -> u64 {
        self.pow(a, (self.p - 1) / 2)
    }
    fn sqrt(&self, n: u64) -> Option<u64> {
        if n == 0 {
            return Some(0);
        }
        if self.legendre(n) != 1 {
            return None;
        }
        if self.p % 4 == 3 {
            return Some(self.pow(n, (self.p + 1) / 4));
        }
        let mut q = self.p - 1;
        let mut s = 0u32;
        while q % 2 == 0 {
            q /= 2;
            s += 1;
        }
        let mut z = 2u64;
        while self.legendre(z) != self.p - 1 {
            z += 1;
        }
        let mut c = self.pow(z, q);
        let mut x = self.pow(n, (q + 1) / 2);
        let mut t = self.pow(n, q);
        let mut m = s;
        while t != 1 {
            let mut i = 1u32;
            let mut t2 = self.mul(t, t);
            while t2 != 1 {
                t2 = self.mul(t2, t2);
                i += 1;
                if i >= m {
                    return None;
                }
            }
            let b = self.pow(c, 1u64 << (m - i - 1));
            let b2 = self.mul(b, b);
            x = self.mul(x, b);
            t = self.mul(t, b2);
            c = b2;
            m = i;
        }
        Some(x)
    }
}

#[derive(Clone, Copy, Debug)]
struct WC {
    a: u64,
    b: u64,
    c: u64,
}
type Pt = Option<(u64, u64)>;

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
                f.mul(num, f.pow(f.mul(2, y1), f.p - 2))
            } else {
                f.mul(f.sub(y2, y1), f.pow(f.sub(x2, x1), f.p - 2))
            };
            let x3 = f.sub(f.sub(f.sub(f.mul(lam, lam), e.a), x1), x2);
            let y3 = f.sub(f.mul(lam, f.sub(x1, x3)), y1);
            Some((x3, y3))
        }
    }
}
fn w_neg(f: &Fp, p: Pt) -> Pt {
    p.map(|(x, y)| (x, f.neg(y)))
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
fn w_count(f: &Fp, e: &WC) -> u64 {
    let mut n = 1u64;
    for x in 0..f.p {
        let rhs = f.add(f.add(f.add(f.pow(x, 3), f.mul(e.a, f.mul(x, x))), f.mul(e.b, x)), e.c);
        if rhs == 0 {
            n += 1;
        } else if f.legendre(rhs) == 1 {
            n += 2;
        }
    }
    n
}
struct Rng(u64);
impl Rng {
    fn next(&mut self) -> u64 {
        self.0 = self.0.wrapping_mul(6364136223846793005).wrapping_add(1442695040888963407);
        self.0 >> 16
    }
}
fn rand_point(f: &Fp, e: &WC, rng: &mut Rng) -> (u64, u64) {
    loop {
        let x = rng.next() % f.p;
        let rhs = f.add(f.add(f.add(f.pow(x, 3), f.mul(e.a, f.mul(x, x))), f.mul(e.b, x)), e.c);
        if let Some(y) = f.sqrt(rhs) {
            return (x, y);
        }
    }
}
fn is_prime(n: u64) -> bool {
    if n < 2 {
        return false;
    }
    let mut d = 2u64;
    while d * d <= n {
        if n % d == 0 {
            return false;
        }
        d += 1;
    }
    true
}

struct Filter {
    name: String,
    m: u64,
    f: Box<dyn Fn((u64, u64)) -> u64>,
}

fn main() {
    let args: Vec<String> = std::env::args().collect();
    let maxb: u32 = args.get(1).and_then(|s| s.parse().ok()).unwrap_or(24);
    let samples: usize = 100_000;

    println!("AF-1 approximate-filter battery; samples per filter per size = {}", samples);
    println!("delta = Pr[chi(P+Q) = chi(P)+chi(Q) mod M]; null = 1/M\n");

    for b in [12u32, 16, 20, 24] {
        if b > maxb {
            continue;
        }
        // find a prime-order curve with N near 2^b
        let mut found: Option<(u64, WC, u64)> = None;
        'search: for p in ((1u64 << (b - 1))..=(1u64 << b)).rev().filter(|q| is_prime(*q)) {
            let f = Fp { p };
            for &(aa, bb) in &[(0u64, 1u64), (0, 2), (1, 1), (1, 2), (2, 3), (0, 7), (1, 7), (3, 5), (2, 11), (4, 9), (0, 11), (5, 3), (1, 13), (2, 19), (6, 7), (0, 13), (7, 11), (3, 17), (8, 5), (9, 2)] {
                if aa >= p || bb >= p {
                    continue;
                }
                let e = WC { a: 0, b: aa, c: bb };
                if f.add(f.mul(4, f.pow(aa, 3)), f.mul(27, f.mul(bb, bb))) == 0 {
                    continue;
                }
                let n = w_count(&f, &e);
                if is_prime(n) {
                    found = Some((p, e, n));
                    break 'search;
                }
            }
        }
        let (p, e, n) = match found {
            Some(v) => v,
            None => {
                println!("b={}: no prime-order curve found (cell not run)", b);
                continue;
            }
        };
        let f = Fp { p };
        let bits = 64 - p.leading_zeros();
        println!("=== b={} : p={} N={} (prime) curve y^2 = x^3 + {} x + {} ===", b, p, n, e.b, e.c);

        // one shared sample of pairs (paired comparison across filters)
        let mut rng = Rng(0x1234_5678_9abc + b as u64);
        let mut pairs: Vec<((u64, u64), (u64, u64), Pt)> = Vec::with_capacity(samples);
        while pairs.len() < samples {
            let p1 = rand_point(&f, &e, &mut rng);
            let p2 = rand_point(&f, &e, &mut rng);
            let s = w_add(&f, &e, Some(p1), Some(p2));
            pairs.push((p1, p2, s));
        }
        let mut filters: Vec<Filter> = Vec::new();
        for nu in [1u32, 2, 3, 4] {
            let m = 1u64 << nu;
            let shift = bits - nu;
            filters.push(Filter {
                name: format!("top{}bits", nu),
                m,
                f: Box::new(move |pt: (u64, u64)| pt.0 >> shift),
            });
        }
        filters.push(Filter { name: "low4bits".into(), m: 16, f: Box::new(|pt| pt.0 & 15) });
        filters.push(Filter { name: "x mod 7".into(), m: 7, f: Box::new(|pt| pt.0 % 7) });
        filters.push(Filter {
            name: "random-null".into(),
            m: 8,
            f: Box::new(|pt| (pt.0.wrapping_mul(0x9E37_79B9_7F4A_7C15) >> 61) & 7),
        });
        for fl in &filters {
            let mut compat = 0u64;
            let mut valid = 0u64;
            for &(p1, p2, s) in &pairs {
                if let Some(sp) = s {
                    let lhs = (fl.f)(sp);
                    let rhs = ((fl.f)(p1) + (fl.f)(p2)) % fl.m;
                    if lhs == rhs {
                        compat += 1;
                    }
                    valid += 1;
                }
            }
            let delta = compat as f64 / valid as f64;
            let null = 1.0 / fl.m as f64;
            let se = (delta * (1.0 - delta) / valid as f64).sqrt();
            println!(
                "[delta] b={} filter={:12} M={:2} delta={:.5} null={:.5} se={:.5} delta/null={:.3} z={:+.2}",
                b, fl.name, fl.m, delta, null, se, delta / null, (delta - null) / se
            );
        }

        // arity-4 collector: plain MITM versus label-filtered two-level tree (a = 0)
        let bbase = (n as f64).sqrt().sqrt().round() as usize;
        let mut base: Vec<(u64, u64)> = Vec::with_capacity(bbase);
        while base.len() < bbase {
            let pt = rand_point(&f, &e, &mut rng);
            if !base.contains(&pt) {
                base.push(pt);
            }
        }
        // pair-sum table with multiplicities (ordered pairs)
        let mut table: HashMap<(u64, u64), u64> = HashMap::new();
        for &p1 in &base {
            for &p2 in &base {
                if let Some(s) = w_add(&f, &e, Some(p1), Some(p2)) {
                    *table.entry(s).or_default() += 1;
                }
            }
        }
        let ntargets = 100;
        let mut plain_ops = 0u64;
        let mut plain_rel = 0u64;
        let mut targets: Vec<(u64, u64)> = Vec::new();
        for _ in 0..ntargets {
            targets.push(rand_point(&f, &e, &mut rng));
        }
        for &r in &targets {
            for (&s, &mult) in &table {
                let need = w_add(&f, &e, Some(r), w_neg(&f, Some(s)));
                plain_ops += 2; // addition + negation
                if let Some((x, y)) = need {
                    if let Some(&m2) = table.get(&(x, y)) {
                        plain_rel += mult * m2;
                    }
                    plain_ops += 1; // lookup
                }
            }
        }
        println!(
            "[collector] b={} B={} targets={} plain: ops/target={} relations={} cost/relation={:.1}",
            b, bbase, ntargets, plain_ops / ntargets as u64, plain_rel,
            plain_ops as f64 / plain_rel.max(1) as f64
        );
        for fl in &filters {
            if fl.m > 16 {
                continue;
            }
            let mut lists: Vec<Vec<usize>> = vec![Vec::new(); fl.m as usize];
            for (i, &pt) in base.iter().enumerate() {
                lists[(fl.f)(pt) as usize].push(i);
            }
            let mut ops = 0u64;
            let mut rel = 0u64;
            for &r in &targets {
                let chi_r = (fl.f)(r);
                // left list: chi(P1)+chi(P2) = 0
                let mut left: HashMap<(u64, u64), u64> = HashMap::new();
                for (i, &p1) in base.iter().enumerate() {
                    let want = (fl.m - (fl.f)(p1)) % fl.m;
                    for &j in &lists[want as usize] {
                        if let Some(s) = w_add(&f, &e, Some(p1), Some(base[j])) {
                            *left.entry(s).or_default() += 1;
                            ops += 2; // addition + insert
                        }
                    }
                    let _ = i;
                }
                // right side: chi(P3)+chi(P4) = chi(R), match R - (P3+P4) against left
                for &p3 in &base {
                    let want = (chi_r + fl.m - (fl.f)(p3)) % fl.m;
                    for &j in &lists[want as usize] {
                        if let Some(s) = w_add(&f, &e, Some(p3), Some(base[j])) {
                            let need = w_add(&f, &e, Some(r), w_neg(&f, Some(s)));
                            ops += 3;
                            if let Some((x, y)) = need {
                                if let Some(&m1) = left.get(&(x, y)) {
                                    rel += m1;
                                }
                                ops += 1;
                            }
                        }
                    }
                }
            }
            println!(
                "[collector] b={} filter={:12} M={:2} ops/target={} relations={} retention={:.4} (null {:.4}) cost/relation={:.1} (plain {:.1})",
                b, fl.name, fl.m, ops / ntargets as u64, rel,
                rel as f64 / plain_rel.max(1) as f64, 1.0 / fl.m as f64,
                if rel > 0 { ops as f64 / rel as f64 } else { f64::INFINITY },
                plain_ops as f64 / plain_rel.max(1) as f64
            );
        }
        println!();
    }

    // ---------- torsion arms on the Z/8 cofactor curve (positive control + t-filter) ----------
    // p = 3001, d = 76, #E = 3032 = 8*379; Weierstrass model has T2 at (0,0).
    let p = 3001u64;
    let f = Fp { p };
    let d = 76u64;
    let dd = f.sub(1, d);
    let amont = f.mul(f.mul(2, f.add(1, d)), f.pow(dd, p - 2));
    let bmont = f.mul(4, f.pow(dd, p - 2));
    let e = WC { a: f.mul(amont, bmont), b: f.mul(bmont, bmont), c: 0 };
    let n = w_count(&f, &e);
    println!("=== torsion arms: p={} #E={} (= 8 * 379) ===", p, n);
    assert_eq!(n, 3032);
    // order-8 generator of the cofactor subgroup: [379] of a random point, kept if exact order 8
    let mut rng = Rng(0xfeed_42);
    let mut q8: Pt = None;
    for _ in 0..200 {
        let pt = rand_point(&f, &e, &mut rng);
        let cand = w_mul(&f, &e, Some(pt), 379);
        if cand.is_some() && w_mul(&f, &e, cand, 8).is_none() && w_mul(&f, &e, cand, 4).is_some() {
            q8 = cand;
            break;
        }
    }
    let q8: Pt = Some(q8.expect("no order-8 cofactor point"));
    let mut cofac_table: HashMap<(u64, u64), u64> = HashMap::new();
    for j in 0..8u64 {
        if let Some(pt) = w_mul(&f, &e, q8, j) {
            cofac_table.insert(pt, j);
        }
    }
    let cofac = |pt: (u64, u64)| -> u64 {
        let h = w_mul(&f, &e, Some(pt), 379);
        match h {
            None => 0,
            Some(key) => *cofac_table.get(&key).expect("cofactor label"),
        }
    };
    // torsion-quotient coordinate for k = 2 on this model: t = x + b/x (kernel (0,0))
    let b2 = e.b;
    let tcoord = move |pt: (u64, u64)| -> u64 {
        if pt.0 == 0 {
            return 0;
        }
        f.add(pt.0, f.mul(b2, f.pow(pt.0, p - 2)))
    };
    let bits = 64 - p.leading_zeros();
    let shift = bits - 3;
    let mut rng2 = Rng(0x99aa_bbcc);
    let mut compat_cofac = 0u64;
    let mut compat_t = 0u64;
    let mut compat_null = 0u64;
    let mut valid = 0u64;
    for _ in 0..samples {
        let p1 = rand_point(&f, &e, &mut rng2);
        let p2 = rand_point(&f, &e, &mut rng2);
        if let Some(sp) = w_add(&f, &e, Some(p1), Some(p2)) {
            valid += 1;
            if cofac(sp) == (cofac(p1) + cofac(p2)) % 8 {
                compat_cofac += 1;
            }
            if (tcoord(sp) >> shift) == ((tcoord(p1) >> shift) + (tcoord(p2) >> shift)) % 8 {
                compat_t += 1;
            }
            let rnd = |pt: (u64, u64)| (pt.0.wrapping_mul(0x9E37_79B9_7F4A_7C15) >> 61) & 7;
            if rnd(sp) == (rnd(p1) + rnd(p2)) % 8 {
                compat_null += 1;
            }
        }
    }
    println!(
        "[delta] cofactor homomorphism (M=8): delta={:.5} (positive control, must be 1)",
        compat_cofac as f64 / valid as f64
    );
    println!(
        "[delta] top3bits of torsion-quotient coordinate t (M=8): delta={:.5} null=0.12500",
        compat_t as f64 / valid as f64
    );
    println!(
        "[delta] random null on same sample (M=8): delta={:.5}",
        compat_null as f64 / valid as f64
    );
}
