//! Short Weierstrass elliptic curves over F_p, counted affine & batch-inverted
//! group law, certified prime-order ordinary curve selection, and matched
//! negation-map Pollard rho reference.

use crate::field::{is_prime_u64, mod_inv_u64, Fp, OpCounter};
use crate::sha256::FrozenRng;
use std::collections::HashMap;

#[derive(Clone, Copy, Debug, PartialEq, Eq, Hash)]
pub enum Point {
    Inf,
    Affine(u64, u64),
}

#[derive(Clone, Copy, Debug)]
pub struct Curve {
    pub fp: Fp,
    pub a: u64,
    pub b: u64,
    pub order: u64,
}

impl Curve {
    pub fn new(p: u64, a: u64, b: u64, order: u64) -> Self {
        let fp = Fp::new(p);
        let a = a % p;
        let b = b % p;
        let mut c = OpCounter::default();
        // Check non-singular: 4a^3 + 27b^2 != 0 mod p
        let a3 = fp.mul(fp.sqr(a, &mut c), a, &mut c);
        let b2 = fp.sqr(b, &mut c);
        let disc = fp.add(fp.mul(4 % p, a3, &mut c), fp.mul(27 % p, b2, &mut c), &mut c);
        assert!(disc != 0, "singular curve");
        Self { fp, a, b, order }
    }

    pub fn j_invariant(&self) -> u64 {
        let mut c = OpCounter::default();
        let p = self.fp.p;
        let a3 = self.fp.mul(self.fp.sqr(self.a, &mut c), self.a, &mut c);
        let b2 = self.fp.sqr(self.b, &mut c);
        let num = self.fp.mul(1728 % p, self.fp.mul(4 % p, a3, &mut c), &mut c);
        let den = self.fp.add(
            self.fp.mul(4 % p, a3, &mut c),
            self.fp.mul(27 % p, b2, &mut c),
            &mut c,
        );
        self.fp.mul(num, self.fp.inv(den, &mut c).unwrap(), &mut c)
    }

    #[inline]
    pub fn rhs(&self, x: u64, c: &mut OpCounter) -> u64 {
        let x2 = self.fp.sqr(x, c);
        let x3 = self.fp.mul(x2, x, c);
        let ax = self.fp.mul(self.a, x, c);
        let t = self.fp.add(x3, ax, c);
        self.fp.add(t, self.b, c)
    }

    pub fn is_on_curve(&self, pt: Point, c: &mut OpCounter) -> bool {
        match pt {
            Point::Inf => true,
            Point::Affine(x, y) => {
                if x >= self.fp.p || y >= self.fp.p {
                    return false;
                }
                self.fp.sqr(y, c) == self.rhs(x, c)
            }
        }
    }

    #[inline]
    pub fn neg(&self, pt: Point, c: &mut OpCounter) -> Point {
        match pt {
            Point::Inf => Point::Inf,
            Point::Affine(x, y) => Point::Affine(x, self.fp.neg(y, c)),
        }
    }

    pub fn add(&self, p1: Point, p2: Point, c: &mut OpCounter) -> Point {
        match (p1, p2) {
            (Point::Inf, q) => q,
            (q, Point::Inf) => q,
            (Point::Affine(x1, y1), Point::Affine(x2, y2)) => {
                if x1 == x2 {
                    if self.fp.add(y1, y2, c) == 0 {
                        return Point::Inf;
                    }
                    c.group_dbls += 1;
                    let x1_2 = self.fp.sqr(x1, c);
                    let num = self.fp.add(self.fp.mul(3 % self.fp.p, x1_2, c), self.a, c);
                    let den = self.fp.add(y1, y1, c);
                    let inv_den = self.fp.inv(den, c).unwrap();
                    let lam = self.fp.mul(num, inv_den, c);
                    let lam2 = self.fp.sqr(lam, c);
                    let x3 = self.fp.sub(self.fp.sub(lam2, x1, c), x2, c);
                    let y3 = self.fp.sub(self.fp.mul(lam, self.fp.sub(x1, x3, c), c), y1, c);
                    Point::Affine(x3, y3)
                } else {
                    c.group_adds += 1;
                    let num = self.fp.sub(y2, y1, c);
                    let den = self.fp.sub(x2, x1, c);
                    let inv_den = self.fp.inv(den, c).unwrap();
                    let lam = self.fp.mul(num, inv_den, c);
                    let lam2 = self.fp.sqr(lam, c);
                    let x3 = self.fp.sub(self.fp.sub(lam2, x1, c), x2, c);
                    let y3 = self.fp.sub(self.fp.mul(lam, self.fp.sub(x1, x3, c), c), y1, c);
                    Point::Affine(x3, y3)
                }
            }
        }
    }

    /// Compute R - P_i and R + P_i for a batch of points using ONE Montgomery batch inversion!
    /// Since x(R - P_i) and x(R + P_i) share the exact same denominator (x_R - x_i),
    /// each factor-base point costs only 1/B inversion + ~8 muls to test BOTH +P_i and -P_i!
    pub fn batch_add_sub_x(
        &self,
        r_pt: Point,
        pts: &[Point],
        c: &mut OpCounter,
    ) -> Vec<(Option<u64>, Option<u64>)> {
        let (rx, ry) = match r_pt {
            Point::Affine(x, y) => (x, y),
            Point::Inf => return vec![(None, None); pts.len()],
        };
        let mut dens = Vec::with_capacity(pts.len());
        for &pt in pts {
            match pt {
                Point::Affine(px, _) if px != rx => dens.push(self.fp.sub(rx, px, c)),
                _ => dens.push(0),
            }
        }
        let invs = self.fp.batch_inv(&dens, c);
        let mut out = Vec::with_capacity(pts.len());
        for (idx, &pt) in pts.iter().enumerate() {
            match (pt, invs[idx]) {
                (Point::Affine(px, py), Some(inv_d)) => {
                    c.group_adds += 2;
                    // R - P: slope = (ry + py) / (rx - px)
                    let lam_sub = self.fp.mul(self.fp.add(ry, py, c), inv_d, c);
                    let x_sub = self
                        .fp
                        .sub(self.fp.sub(self.fp.sqr(lam_sub, c), rx, c), px, c);
                    // R + P: slope = (ry - py) / (rx - px)
                    let lam_add = self.fp.mul(self.fp.sub(ry, py, c), inv_d, c);
                    let x_add = self
                        .fp
                        .sub(self.fp.sub(self.fp.sqr(lam_add, c), rx, c), px, c);
                    out.push((Some(x_sub), Some(x_add)));
                }
                _ => out.push((None, None)),
            }
        }
        out
    }

    pub fn scalar_mul(&self, mut k: u64, pt: Point, c: &mut OpCounter) -> Point {
        let mut acc = Point::Inf;
        let mut base = pt;
        while k > 0 {
            if k & 1 == 1 {
                acc = self.add(acc, base, c);
            }
            k >>= 1;
            if k > 0 {
                base = self.add(base, base, c);
            }
        }
        acc
    }

    pub fn lift_x(&self, x: u64, c: &mut OpCounter) -> Option<Point> {
        let rhs = self.rhs(x, c);
        self.fp.sqrt(rhs, c).map(|y| {
            let y_can = y.min(self.fp.p - y);
            Point::Affine(x, y_can)
        })
    }

    /// Exact point count #E(F_p) = p + 1 + sum_{x=0}^{p-1} (f(x) | p) for toy primes p <= 200_000.
    pub fn exact_point_count(p: u64, a: u64, b: u64) -> u64 {
        let fp = Fp::new(p);
        let mut c = OpCounter::default();
        let half = (p - 1) / 2;
        let mut total = 1i64; // point at infinity
        for x in 0..p {
            let x2 = ((x as u128 * x as u128) % p as u128) as u64;
            let x3 = ((x2 as u128 * x as u128) % p as u128) as u64;
            let ax = ((a as u128 * x as u128) % p as u128) as u64;
            let rhs = (x3 + ax + b) % p;
            if rhs == 0 {
                total += 1;
            } else if fp.pow(rhs, half, &mut c) == 1 {
                total += 2;
            }
        }
        total as u64
    }

    /// Deterministically find the smallest b >= 1 with a = 1 (ordinary, j != 0, 1728)
    /// giving a prime-order non-anomalous curve with gcd(order, p - 1) = 1.
    pub fn find_ordinary_prime_order(p: u64, require_coprime_pm1: bool) -> (Curve, Point) {
        let a = 1u64;
        for b in 1..p {
            let fp = Fp::new(p);
            let mut c = OpCounter::default();
            let disc = fp.add(4 % p, fp.mul(27 % p, fp.sqr(b, &mut c), &mut c), &mut c);
            if disc == 0 {
                continue;
            }
            let ord = Self::exact_point_count(p, a, b);
            if ord == p || !is_prime_u64(ord) {
                continue;
            }
            if require_coprime_pm1 && crate::field::gcd_u64(ord, p - 1) != 1 {
                continue;
            }
            let curve = Curve::new(p, a, b, ord);
            let j = curve.j_invariant();
            if j == 0 || j == (1728 % p) {
                continue;
            }
            // Find canonical generator G (smallest x >= 1 with affine point of exact order ord).
            for x in 1..p {
                if let Some(g) = curve.lift_x(x, &mut c) {
                    if curve.scalar_mul(ord, g, &mut c) == Point::Inf {
                        return (curve, g);
                    }
                }
            }
        }
        panic!("no ordinary prime-order curve found for p={p}");
    }
}

/// Canonical representative under negation {P, -P}: pick smaller y.
#[inline]
pub fn canonical_neg(pt: Point, p: u64) -> (Point, bool) {
    match pt {
        Point::Inf => (Point::Inf, false),
        Point::Affine(x, y) => {
            let ny = if y == 0 { 0 } else { p - y };
            if y <= ny {
                (Point::Affine(x, y), false)
            } else {
                (Point::Affine(x, ny), true)
            }
        }
    }
}

/// Matched Teske r-adding negation-map Pollard rho solver (coordinate-only Q input!).
/// Charges setup of the 16-branch r-adding table + all walk steps + verification.
pub fn negation_pollard_rho_solve(
    curve: &Curve,
    g: Point,
    q: Point,
    seed_domain: &str,
) -> (Option<u64>, OpCounter, u64) {
    let mut c = OpCounter::default();
    let r = curve.order;
    let mut rng = FrozenRng::from_domain(seed_domain);

    // 16-branch Teske r-adding walk table (charged cold!).
    let m = 16usize;
    let mut step_a = Vec::with_capacity(m);
    let mut step_b = Vec::with_capacity(m);
    let mut step_pts = Vec::with_capacity(m);
    for _ in 0..m {
        let a = 1 + rng.gen_range(r - 1);
        let b = 1 + rng.gen_range(r - 1);
        let p_a = curve.scalar_mul(a, g, &mut c);
        let p_b = curve.scalar_mul(b, q, &mut c);
        step_a.push(a);
        step_b.push(b);
        step_pts.push(curve.add(p_a, p_b, &mut c));
    }

    let mut total_steps = 0u64;
    for attempt in 0..16u64 {
        let mut a = 1 + rng.gen_range(r - 1);
        let mut b = 1 + rng.gen_range(r - 1);
        let pa = curve.scalar_mul(a, g, &mut c);
        let pb = curve.scalar_mul(b, q, &mut c);
        let (mut cur, flipped) = canonical_neg(curve.add(pa, pb, &mut c), curve.fp.p);
        if flipped {
            a = (r - a) % r;
            b = (r - b) % r;
        }
        let mut visited: HashMap<u64, (u64, u64)> = HashMap::new();
        let max_steps = (12.0 * (r as f64).sqrt()).ceil() as u64 + 64;
        for _ in 0..max_steps {
            match cur {
                Point::Inf => {
                    if b != 0 {
                        if let Some(inv_b) = mod_inv_u64(b, r) {
                            let d = (((r - a) % r) as u128 * inv_b as u128 % r as u128) as u64;
                            if curve.scalar_mul(d, g, &mut c) == q {
                                return (Some(d), c, total_steps);
                            }
                        }
                    }
                    break;
                }
                Point::Affine(x, _) => {
                    if let Some(&(oa, ob)) = visited.get(&x) {
                        // cur == +- old_cur, try both signs!
                        for &sgn in &[1i64, -1i64] {
                            let (da, db) = if sgn == 1 {
                                ((a + r - oa) % r, (ob + r - b) % r)
                            } else {
                                ((a + oa) % r, (r - ((b + ob) % r)) % r)
                            };
                            if db != 0 {
                                if let Some(inv_db) = mod_inv_u64(db, r) {
                                    let d = ((da as u128 * inv_db as u128) % r as u128) as u64;
                                    if curve.scalar_mul(d, g, &mut c) == q {
                                        return (Some(d), c, total_steps);
                                    }
                                }
                            }
                        }
                        break; // fruitless cycle or degenerate collision -> retry
                    }
                    visited.insert(x, (a, b));
                    let idx = ((x.wrapping_mul(0x9e37_79b9_7f4a_7c15) ^ attempt) as usize) % m;
                    let next_raw = curve.add(cur, step_pts[idx], &mut c);
                    total_steps += 1;
                    let mut na = (a + step_a[idx]) % r;
                    let mut nb = (b + step_b[idx]) % r;
                    let (ncan, fl) = canonical_neg(next_raw, curve.fp.p);
                    if fl {
                        na = (r - na) % r;
                        nb = (r - nb) % r;
                    }
                    cur = ncan;
                    a = na;
                    b = nb;
                }
            }
        }
    }
    (None, c, total_steps)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn curve_and_rho_verify() {
        let (curve, g) = Curve::find_ordinary_prime_order(131, true);
        let mut c = OpCounter::default();
        assert_eq!(curve.scalar_mul(curve.order, g, &mut c), Point::Inf);
        let k = 73u64 % curve.order;
        let q = curve.scalar_mul(k, g, &mut c);
        let (rec, _, _) = negation_pollard_rho_solve(&curve, g, q, "test/rho");
        assert_eq!(rec, Some(k));
    }
}
