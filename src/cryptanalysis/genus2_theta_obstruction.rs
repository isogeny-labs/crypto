//! Toy finite-field check for the genus-2 theta-divisor obstruction.
//!
//! For `C: y^2 = f(x)`, `deg f = 5`, over `F_p` (odd prime), reduced Mumford
//! coordinates represent `J(F_p)`.  Theta for the unique infinity consists of
//! degree < 2 divisors: `O` plus `[P - infinity]` for affine `P in C(F_p)`.
//! A hyperelliptic net vanishes on Theta, not on `O`; a large cyclic subgroup
//! therefore meets it many times.  This is the Rust replacement for the
//! imported `toy_theta_spurious.py` finite check.

fn trim(mut a: Vec<u64>, p: u64) -> Vec<u64> {
    for x in &mut a {
        *x %= p;
    }
    while a.len() > 1 && *a.last().unwrap() == 0 {
        a.pop();
    }
    if a.is_empty() {
        vec![0]
    } else {
        a
    }
}
fn padd(a: &[u64], b: &[u64], p: u64) -> Vec<u64> {
    let n = a.len().max(b.len());
    let mut c = vec![0u64; n];
    for i in 0..n {
        c[i] = (a.get(i).copied().unwrap_or(0) + b.get(i).copied().unwrap_or(0)) % p;
    }
    trim(c, p)
}
fn psub(a: &[u64], b: &[u64], p: u64) -> Vec<u64> {
    let n = a.len().max(b.len());
    let mut c = vec![0u64; n];
    for i in 0..n {
        let x = a.get(i).copied().unwrap_or(0);
        let y = b.get(i).copied().unwrap_or(0);
        c[i] = (x + p - y) % p;
    }
    trim(c, p)
}
fn pscale(a: &[u64], s: u64, p: u64) -> Vec<u64> {
    trim(a.iter().map(|x| x * s % p).collect(), p)
}
fn pmul(a: &[u64], b: &[u64], p: u64) -> Vec<u64> {
    if a == [0] || b == [0] {
        return vec![0];
    }
    let mut c = vec![0u64; a.len() + b.len() - 1];
    for (i, &x) in a.iter().enumerate() {
        if x == 0 {
            continue;
        }
        for (j, &y) in b.iter().enumerate() {
            if y != 0 {
                c[i + j] = (c[i + j] + x * y) % p;
            }
        }
    }
    trim(c, p)
}
fn powm(mut x: u64, mut e: u64, p: u64) -> u64 {
    x %= p;
    let mut r = 1;
    while e > 0 {
        if e & 1 == 1 {
            r = r * x % p;
        }
        x = x * x % p;
        e >>= 1;
    }
    r
}
fn pmonic(a: &[u64], p: u64) -> (Vec<u64>, u64) {
    let a = trim(a.to_vec(), p);
    if a == [0] {
        return (a, 0);
    }
    let lead = *a.last().unwrap();
    let inv = powm(lead, p - 2, p);
    (pscale(&a, inv, p), lead)
}
fn pdivmod(a: &[u64], b: &[u64], p: u64) -> (Vec<u64>, Vec<u64>) {
    let a = trim(a.to_vec(), p);
    let b = trim(b.to_vec(), p);
    assert!(b != [0]);
    if a.len() < b.len() {
        return (vec![0], a);
    }
    let inv = powm(*b.last().unwrap(), p - 2, p);
    let mut q = vec![0u64; a.len() - b.len() + 1];
    let mut r = a;
    while r.len() >= b.len() && r != [0] {
        let shift = r.len() - b.len();
        let coef = *r.last().unwrap() * inv % p;
        q[shift] = coef;
        for i in 0..b.len() {
            r[shift + i] = (r[shift + i] + p - coef * b[i] % p) % p;
        }
        r = trim(r, p);
    }
    (trim(q, p), trim(r, p))
}
fn pmod(a: &[u64], b: &[u64], p: u64) -> Vec<u64> {
    pdivmod(a, b, p).1
}
fn pdiv_exact(a: &[u64], b: &[u64], p: u64) -> Vec<u64> {
    let (q, r) = pdivmod(a, b, p);
    assert_eq!(r, vec![0]);
    q
}
fn pxgcd(a: &[u64], b: &[u64], p: u64) -> (Vec<u64>, Vec<u64>, Vec<u64>) {
    let mut a = trim(a.to_vec(), p);
    let mut b = trim(b.to_vec(), p);
    let (mut s0, mut s1) = (vec![1u64], vec![0u64]);
    let (mut t0, mut t1) = (vec![0u64], vec![1u64]);
    while b != [0] {
        let (q, r) = pdivmod(&a, &b, p);
        a = b;
        b = r;
        let ns = psub(&s0, &pmul(&q, &s1, p), p);
        s0 = s1;
        s1 = ns;
        let nt = psub(&t0, &pmul(&q, &t1, p), p);
        t0 = t1;
        t1 = nt;
    }
    if a == [0] {
        return (vec![1], vec![0], vec![1]);
    }
    let (g, lead) = pmonic(&a, p);
    let inv = powm(lead, p - 2, p);
    (g, pscale(&s0, inv, p), pscale(&t0, inv, p))
}
fn peval(a: &[u64], x: u64, p: u64) -> u64 {
    let mut v = 0u64;
    for &c in a.iter().rev() {
        v = (v * x + c) % p;
    }
    v
}

pub type Div = (Vec<u64>, Vec<u64>);

#[derive(Clone)]
pub struct Genus2 {
    pub p: u64,
    pub f: Vec<u64>,
}

impl Genus2 {
    pub fn new(p: u64, f: Vec<u64>) -> Self {
        Self { p, f: trim(f, p) }
    }
    pub fn is_squarefree(&self) -> bool {
        let fp: Vec<u64> = (1..self.f.len())
            .map(|i| (i as u64) * self.f[i] % self.p)
            .collect();
        let (g, _, _) = pxgcd(&self.f, &fp, self.p);
        g.len() == 1
    }
    fn reduce_div(&self, u: &[u64], v: &[u64]) -> Div {
        let p = self.p;
        let (mut u, lead) = pmonic(&trim(u.to_vec(), p), p);
        let mut v = if lead != 1 {
            pscale(v, lead, p)
        } else {
            trim(v.to_vec(), p)
        };
        while u.len() - 1 > 2 {
            let num = psub(&self.f, &pmul(&v, &v, p), p);
            let unew = pdiv_exact(&num, &u, p);
            let (unew, _lead2) = pmonic(&unew, p);
            let vnew = pmod(&pscale(&v, p - 1, p), &unew, p);
            u = unew;
            v = trim(vnew, p);
        }
        let (u, _lead) = pmonic(&u, p);
        let v = pmod(&v, &u, p);
        (u, v)
    }
    pub fn add(&self, d1: &Div, d2: &Div) -> Div {
        let p = self.p;
        let (u1, v1) = (&d1.0, &d1.1);
        let (u2, v2) = (&d2.0, &d2.1);
        let (d1g, e1, e2) = pxgcd(u1, u2, p);
        let (d, c1, c2) = pxgcd(&d1g, &padd(v1, v2, p), p);
        let s1 = pmul(&c1, &e1, p);
        let s2 = pmul(&c1, &e2, p);
        let s3 = c2;
        let d2p = pmul(&d, &d, p);
        let u0 = pdiv_exact(&pmul(u1, u2, p), &d2p, p);
        let term1 = pmul(&pmul(&s1, u1, p), v2, p);
        let term2 = pmul(&pmul(&s2, u2, p), v1, p);
        let term3 = pmul(&s3, &padd(&pmul(v1, v2, p), &self.f, p), p);
        let numv = padd(&padd(&term1, &term2, p), &term3, p);
        let v0 = pdiv_exact(&numv, &d, p);
        let v0 = pmod(&v0, &u0, p);
        let (u0, lead) = pmonic(&u0, p);
        let v0 = if lead != 1 { pscale(&v0, lead, p) } else { v0 };
        self.reduce_div(&u0, &v0)
    }
    pub fn identity(&self) -> Div {
        (vec![1], vec![0])
    }
    pub fn neg(&self, d: &Div) -> Div {
        let v = pmod(&psub(&vec![0], &d.1, self.p), &d.0, self.p);
        (d.0.clone(), v)
    }
    pub fn mul(&self, mut n: u64, d: &Div) -> Div {
        let mut r = self.identity();
        let mut b = d.clone();
        while n > 0 {
            if n & 1 == 1 {
                r = self.add(&r, &b);
            }
            b = self.add(&b, &b);
            n >>= 1;
        }
        r
    }
    pub fn is_theta(&self, d: &Div) -> bool {
        d.0.len() <= 2
    }
    pub fn enumerate_jacobian(&self) -> Vec<Div> {
        let p = self.p;
        let mut out = Vec::new();
        out.push(self.identity());
        for a in 0..p {
            let fa = peval(&self.f, a, p);
            for b in 0..p {
                if (b * b + p - fa) % p == 0 {
                    out.push((vec![(p - a) % p, 1], vec![b]));
                }
            }
        }
        for u0 in 0..p {
            for u1 in 0..p {
                let u = vec![u0, u1, 1];
                for v0 in 0..p {
                    for v1 in 0..p {
                        let v = vec![v0, v1];
                        let rem = pmod(&psub(&self.f, &pmul(&v, &v, p), p), &u, p);
                        if rem == [0] {
                            out.push((u.clone(), v));
                        }
                    }
                }
            }
        }
        out.sort();
        out.dedup();
        out
    }
    pub fn order_and_theta_hits(&self, d: &Div, group_size: usize) -> (u64, Vec<u64>) {
        let id = self.identity();
        let mut cur = id.clone();
        let mut order = None;
        for i in 1..=group_size + 2 {
            cur = self.add(&cur, d);
            if cur == id {
                order = Some(i as u64);
                break;
            }
        }
        let order = order.expect("finite group element");
        let mut hits = Vec::new();
        cur = id;
        for i in 1..order {
            cur = self.add(&cur, d);
            if self.is_theta(&cur) {
                hits.push(i);
            }
        }
        (order, hits)
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn count_curve(f: &Genus2) -> (usize, usize, usize) {
        let j = f.enumerate_jacobian();
        let theta = j.iter().filter(|d| f.is_theta(d)).count();
        let affine: usize = (0..f.p)
            .map(|a| {
                let fa = peval(&f.f, a, f.p);
                (0..f.p).filter(|b| (*b * *b + f.p - fa) % f.p == 0).count()
            })
            .sum();
        (j.len(), theta, affine)
    }

    #[test]
    fn four_curves_counts_and_theta_hits() {
        let cases: [(
            &str,
            u64,
            Vec<u64>,
            usize,
            usize,
            Vec<u64>,
            Vec<u64>,
            Vec<u64>,
        ); 4] = [
            (
                "A",
                5,
                vec![1, 1, 0, 0, 0, 1],
                36,
                6,
                vec![0, 1],
                vec![1],
                vec![1, 5],
            ),
            (
                "B",
                7,
                vec![1, 0, 1, 0, 0, 1],
                84,
                11,
                vec![1, 1],
                vec![1],
                vec![1, 9, 12, 16, 39, 45, 68, 72, 75, 83],
            ),
            (
                "C",
                7,
                vec![1, 2, 0, 1, 0, 1],
                39,
                7,
                vec![0, 1],
                vec![1],
                vec![1, 7, 11, 28, 32, 38],
            ),
            (
                "D",
                11,
                vec![1, 1, 0, 0, 1, 1],
                220,
                18,
                vec![0, 1],
                vec![1],
                vec![1, 15, 23, 28, 82, 87, 95, 109],
            ),
        ];
        for (name, p, fvec, n_j, n_theta, gen_u, gen_v, hits_d) in cases {
            let c = Genus2::new(p, fvec);
            assert!(c.is_squarefree(), "curve {name} squarefree");
            let (j, theta, affine) = count_curve(&c);
            assert_eq!(j, n_j, "curve {name} |J|");
            assert_eq!(theta, n_theta, "curve {name} |Theta|");
            assert_eq!(theta, affine + 1, "curve {name} theta = 1 + #C_aff");
            let d = (gen_u, gen_v);
            let (_order, hits) = c.order_and_theta_hits(&d, j);
            assert_eq!(hits, hits_d, "curve {name} theta hits");
            assert!(hits.len() > 1, "curve {name} must have >1 theta hit");
        }
    }
}
