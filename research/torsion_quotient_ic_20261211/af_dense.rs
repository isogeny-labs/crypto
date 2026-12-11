// AF-1 dense-regime instrument check: arity-4 collector with B = N^(1/3), so that
// B^4/N = N^(1/3) representations per target (Wagner/HGJ need this density to amplify).
// Retention of a label-filtered two-level tree is compared with delta^2 = 1/M^2 and with
// plain MITM cost per relation on the same targets.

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
#[derive(Clone, Copy)]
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

fn main() {
    for b in [12u32, 16] {
        let mut found: Option<(u64, WC, u64)> = None;
        'search: for p in ((1u64 << (b - 1))..=(1u64 << b)).rev().filter(|q| is_prime(*q)) {
            let f = Fp { p };
            for &(aa, bb) in &[(0u64, 1u64), (0, 2), (1, 1), (1, 2), (2, 3), (0, 7), (1, 7), (3, 5), (2, 11), (4, 9)] {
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
        let (p, e, n) = found.unwrap();
        let f = Fp { p };
        let bits = 64 - p.leading_zeros();
        let bbase = (n as f64).cbrt().round() as usize; // dense: B = N^(1/3)
        let mut rng = Rng(0x777_000 + b as u64);
        let mut base: Vec<(u64, u64)> = Vec::with_capacity(bbase);
        while base.len() < bbase {
            let pt = rand_point(&f, &e, &mut rng);
            if !base.contains(&pt) {
                base.push(pt);
            }
        }
        let mut table: HashMap<(u64, u64), u64> = HashMap::new();
        for &p1 in &base {
            for &p2 in &base {
                if let Some(s) = w_add(&f, &e, Some(p1), Some(p2)) {
                    *table.entry(s).or_default() += 1;
                }
            }
        }
        let ntargets = 40;
        let targets: Vec<(u64, u64)> = (0..ntargets).map(|_| rand_point(&f, &e, &mut rng)).collect();
        let mut plain_ops = 0u64;
        let mut plain_rel = 0u64;
        for &r in &targets {
            for (&s, &mult) in &table {
                let need = w_add(&f, &e, Some(r), w_neg(&f, Some(s)));
                plain_ops += 2;
                if let Some((x, y)) = need {
                    if let Some(&m2) = table.get(&(x, y)) {
                        plain_rel += mult * m2;
                    }
                    plain_ops += 1;
                }
            }
        }
        println!(
            "=== dense b={} p={} N={} B={} (B^4/N = {:.1} representations/target) ===",
            b, p, n, bbase,
            (bbase as f64).powi(4) / n as f64
        );
        println!(
            "[dense] plain: ops/target={} relations={} cost/relation={:.2}",
            plain_ops / ntargets as u64,
            plain_rel,
            plain_ops as f64 / plain_rel.max(1) as f64
        );
        for nu in [1u32, 2, 3] {
            let m = 1u64 << nu;
            let shift = bits - nu;
            let chi = move |pt: (u64, u64)| pt.0 >> shift;
            let mut lists: Vec<Vec<usize>> = vec![Vec::new(); m as usize];
            for (i, &pt) in base.iter().enumerate() {
                lists[chi(pt) as usize].push(i);
            }
            let mut ops = 0u64;
            let mut rel = 0u64;
            for &r in &targets {
                let chi_r = chi(r);
                let mut left: HashMap<(u64, u64), u64> = HashMap::new();
                for &p1 in &base {
                    let want = (m - chi(p1)) % m;
                    for &j in &lists[want as usize] {
                        if let Some(s) = w_add(&f, &e, Some(p1), Some(base[j])) {
                            *left.entry(s).or_default() += 1;
                            ops += 2;
                        }
                    }
                }
                for &p3 in &base {
                    let want = (chi_r + m - chi(p3)) % m;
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
                "[dense] top{}bits M={}: ops/target={} relations={} retention={:.5} (delta^2 null {:.5}) cost/relation={:.2} (plain {:.2}) gain M*delta^2/retention={:.3}",
                nu, m, ops / ntargets as u64, rel,
                rel as f64 / plain_rel.max(1) as f64,
                1.0 / (m * m) as f64,
                if rel > 0 { ops as f64 / rel as f64 } else { f64::INFINITY },
                plain_ops as f64 / plain_rel.max(1) as f64,
                (rel as f64 / plain_rel.max(1) as f64) * (m * m) as f64
            );
        }
    }
}
