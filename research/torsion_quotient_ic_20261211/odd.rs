// Odd-order torsion quotients: full Stage-1 identity with an explicitly computed target curve.
//
// For C = <T> of odd prime order k on E: y^2 = x^3 + a x^2 + b x + c, Velu's quotient map is
//   x'(P) = x + sum_{Q in C*} ( x(P+Q) - x_Q ),
//   y'(P) = y + sum_{Q in C*} ( y(P+Q) - y_Q ).
// x' is even under negation and C-invariant; y' is odd under negation (reindex Q -> -Q) and
// C-invariant. Both have poles only above C, of orders 2 and 3 at O, so the image satisfies a
// generalised Weierstrass equation y'^2 = x'^3 + a2 x'^2 + a4 x' + a6 (the x'^2 term is NOT
// forced to vanish). The three coefficients are fitted from three images with distinct x' and
// then VERIFIED on every point of E(F_p); the isogeny point-count identity #E' = #E and the
// homomorphism property are checked independently. No recalled Velu coefficient formula is used.

use std::collections::BTreeMap;
use std::io::Write;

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
    fn inv(&self, a: u64) -> u64 {
        assert!(a != 0);
        self.pow(a, self.p - 2)
    }
    fn div(&self, a: u64, b: u64) -> u64 {
        self.mul(a, self.inv(b))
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

// y^2 = x^3 + a x^2 + b x + c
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
            f.mul(y, y) == f.add(f.add(f.add(f.pow(x, 3), f.mul(e.a, f.mul(x, x))), f.mul(e.b, x)), e.c)
        }
    }
}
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
        if let Some(y) = f.sqrt(rhs) {
            v.push((x, y));
            let o = f.neg(y);
            if o != y {
                v.push((x, o));
            }
        }
    }
    v
}
fn count_points(f: &Fp, e: &WC) -> u64 {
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
// S_3(x1,x2,u) = A2 u^2 + A1 u + A0 for the generalised model (derived from
// e1 = lam^2 - a, e2 = b - 2 lam nu, e3 = nu^2 - c, so (e2-b)^2 = 4(e1+a)(e3+c)).
fn s3_quad(f: &Fp, e: &WC, x1: u64, x2: u64) -> (u64, u64, u64) {
    let s = f.add(x1, x2);
    let q = f.mul(x1, x2);
    let a2 = f.sub(f.mul(s, s), f.mul(4, q));
    let a1 = f.sub(f.sub(f.mul(f.mul(2, s), f.sub(q, e.b)), f.mul(f.mul(4, q), f.add(s, e.a))), f.mul(4, e.c));
    let a0 = f.sub(f.mul(f.sub(q, e.b), f.sub(q, e.b)), f.mul(f.mul(4, e.c), f.add(s, e.a)));
    (a2, a1, a0)
}

// Velu quotient image, both coordinates, computed with the group law only.
fn image(f: &Fp, e: &WC, torsion: &[Pt], pt: Pt) -> Pt {
    let (x, y) = pt?;
    let mut xp = x;
    let mut yp = y;
    for &q in torsion {
        let (xq, yq) = q?;
        let s = w_add(f, e, pt, q);
        let (sx, sy) = s?; // P + Q = O happens exactly when P in C
        xp = f.add(xp, f.sub(sx, xq));
        yp = f.add(yp, f.sub(sy, yq));
    }
    Some((xp, yp))
}

fn solve3(f: &Fp, m: [[u64; 3]; 3], rhs: [u64; 3]) -> Option<[u64; 3]> {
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
    Some([a[0][3], a[1][3], a[2][3]])
}

fn main() {
    for &k in &[3u64, 5, 7] {
        let mut done = false;
        'curves: for p in (300u64..1500).filter(|q| is_prime(*q)) {
            if done {
                break;
            }
            let f = Fp { p };
            for bb in 1..40u64 {
                let e = WC { a: 0, b: 1, c: bb };
                if f.add(4, f.mul(27, f.mul(bb, bb))) == 0 {
                    continue;
                }
                let n = count_points(&f, &e);
                if n % k != 0 || n < 150 {
                    continue;
                }
                let pts = w_points(&f, &e);
                assert_eq!(pts.len() as u64 + 1, n, "two point counts disagree");
                // k prime: a non-identity point with [k]P = O has exact order k
                let mut tgen: Pt = None;
                for &pt in &pts {
                    if w_mul(&f, &e, Some(pt), k).is_none() {
                        tgen = Some(pt);
                        break;
                    }
                }
                if tgen.is_none() {
                    continue;
                }
                let torsion: Vec<Pt> = (1..k).map(|j| w_mul(&f, &e, tgen, j)).collect();
                let mut imgs: Vec<(u64, u64)> = Vec::new();
                let mut skipped = 0u64;
                for &pt in &pts {
                    match image(&f, &e, &torsion, Some(pt)) {
                        Some(im) => imgs.push(im),
                        None => skipped += 1,
                    }
                }
                // fit y'^2 = x'^3 + a2 x'^2 + a4 x' + a6 from three images with distinct x'
                let mut chosen: Vec<(u64, u64)> = Vec::new();
                for &im in &imgs {
                    if chosen.iter().all(|c| c.0 != im.0) {
                        chosen.push(im);
                    }
                    if chosen.len() == 3 {
                        break;
                    }
                }
                if chosen.len() < 3 {
                    continue;
                }
                let mut m = [[0u64; 3]; 3];
                let mut rhs = [0u64; 3];
                for i in 0..3 {
                    let (x, y) = chosen[i];
                    m[i] = [f.mul(x, x), x, 1];
                    rhs[i] = f.sub(f.mul(y, y), f.pow(x, 3));
                }
                let sol = match solve3(&f, m, rhs) {
                    Some(s) => s,
                    None => continue,
                };
                let tgt = WC { a: sol[0], b: sol[1], c: sol[2] };
                let mut bad = 0u64;
                for im in &imgs {
                    if !w_on(&f, &tgt, &Some(*im)) {
                        bad += 1;
                    }
                }
                let n_target = w_points(&f, &tgt).len() as u64 + 1;
                println!(
                    "=== k={} p={} E: y^2 = x^3 + x + {} #E={} : fitted target {:?} ; images off target = {} of {} ({} kernel points skipped) ; #E'={} (point-count identity: {})",
                    k, p, bb, n, tgt, bad, imgs.len(), skipped, n_target, n_target == n
                );
                assert_eq!(bad, 0, "fitted target does not contain every image point");
                assert_eq!(n_target, n, "isogeny point-count identity failed");
                let mut hom_ok = true;
                for &a in pts.iter().take(30) {
                    for &b in pts.iter().take(30) {
                        let (pa, pb) = (Some(a), Some(b));
                        let lhs = image(&f, &e, &torsion, w_add(&f, &e, pa, pb));
                        let rhs2 = w_add(&f, &tgt, image(&f, &e, &torsion, pa), image(&f, &e, &torsion, pb));
                        if lhs != rhs2 {
                            hom_ok = false;
                        }
                    }
                }
                println!("[odd] k={} quotient map homomorphism on 900 pairs: {}", k, hom_ok);

                // exhaustive fibre identity: observed relation fibres versus S_3 of the target
                let mut fibres: BTreeMap<u64, Vec<Pt>> = BTreeMap::new();
                for &pt in &pts {
                    if let Some((tx, _)) = image(&f, &e, &torsion, Some(pt)) {
                        fibres.entry(tx).or_default().push(Some(pt));
                    }
                }
                let full = (2 * k) as usize;
                let generic: Vec<u64> = fibres
                    .iter()
                    .filter(|(_, v)| v.len() == full)
                    .map(|(t, _)| *t)
                    .collect();
                let mut checked = 0u64;
                let mut mismatch = 0u64;
                let mut hist: BTreeMap<usize, u64> = BTreeMap::new();
                let mut first = String::new();
                for i in 0..generic.len() {
                    for j in i..generic.len() {
                        let (t1, t2) = (generic[i], generic[j]);
                        let mut obs: Vec<u64> = Vec::new();
                        for p1 in &fibres[&t1] {
                            for p2 in &fibres[&t2] {
                                let p3 = w_neg(&f, w_add(&f, &e, *p1, *p2));
                                if let Some((t3, _)) = image(&f, &e, &torsion, p3) {
                                    if !obs.contains(&t3) {
                                        obs.push(t3);
                                    }
                                }
                            }
                        }
                        obs.sort();
                        let (a2, a1, a0) = s3_quad(&f, &tgt, t1, t2);
                        let mut pred: Vec<u64> = Vec::new();
                        if a2 == 0 {
                            if a1 != 0 {
                                pred.push(f.div(f.neg(a0), a1));
                            }
                        } else {
                            let disc = f.sub(f.mul(a1, a1), f.mul(f.mul(4, a2), a0));
                            if let Some(r) = f.sqrt(disc) {
                                let u1 = f.div(f.add(f.neg(a1), r), f.mul(2, a2));
                                let u2 = f.div(f.sub(f.neg(a1), r), f.mul(2, a2));
                                pred.push(u1);
                                if u2 != u1 {
                                    pred.push(u2);
                                }
                            }
                        }
                        pred.sort();
                        *hist.entry(obs.len()).or_default() += 1;
                        checked += 1;
                        if obs != pred {
                            mismatch += 1;
                            if first.is_empty() {
                                first = format!("t1={} t2={} obs={:?} pred={:?}", t1, t2, obs, pred);
                            }
                        }
                    }
                }
                println!(
                    "[fibre:odd k={}] generic_fibres={} (size {}) ramified={} pairs_checked={} mismatches={} |obs|_histogram={:?} {}",
                    k, generic.len(), full, fibres.len() - generic.len(), checked, mismatch, hist, first
                );
                let _ = std::io::stdout().flush();
                done = true;
                continue 'curves;
            }
        }
        if !done {
            println!("k={}: no toy curve found (cell not run)", k);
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
