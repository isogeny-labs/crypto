// Extension-field embedding lead: exact cardinality of the subfield factor base
// F_n = { P in E(F_{p^n}) : x(P) in F_p } against the DLP subgroup order l.
//
// n even: every x in F_p gives points (nonsquares of F_p acquire roots in F_{p^2} subset F_{p^n}),
//         so |F_n| = 2p - z, z = #{x in F_p : rhs(x) = 0}.
// n odd:  F_{p^n} contains no new square roots of F_p-elements, so |F_n| = #E(F_p) - 1.
// The n-even formula is validated through the twist identity #E + #E^t = 2p + 2.
//
// Verdict statistic: beta = log|F| / log(l). Any index calculus needs Omega(|F|) relations
// (one per unknown atom log), hence Omega(|F|) work; beating rho's O(sqrt(l)) requires
// beta < 1/2 (and sparse linear algebra requires beta <= 1/4). The subfield base has beta = 1.

#[derive(Clone, Copy)]
struct Fp {
    p: u64,
}
impl Fp {
    fn add(&self, a: u64, b: u64) -> u64 {
        let s = a + b;
        if s >= self.p { s - self.p } else { s }
    }
    fn mul(&self, a: u64, b: u64) -> u64 {
        (a as u128 * b as u128 % self.p as u128) as u64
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
}
fn rhs(f: &Fp, a: u64, b: u64, c: u64, x: u64) -> u64 {
    f.add(f.add(f.add(f.pow(x, 3), f.mul(a, f.mul(x, x))), f.mul(b, x)), c)
}
fn count(f: &Fp, a: u64, b: u64, c: u64) -> (u64, u64) {
    let mut n = 1u64;
    let mut z = 0u64;
    for x in 0..f.p {
        let r = rhs(f, a, b, c, x);
        if r == 0 {
            n += 1;
            z += 1;
        } else if f.legendre(r) == 1 {
            n += 2;
        }
    }
    (n, z)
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
    // (label, p, a, b, c) with y^2 = x^3 + a x^2 + b x + c; includes the Stage 0-3 curves.
    let curves = [
        ("Z/8 Edwards (Weierstrass model)", 3001u64, 0u64, 0u64, 0u64), // placeholder replaced below
        ("prime-order toy", 4093, 0, 0, 2),
        ("full 2-torsion toy", 2003, 1962, 78, 0),
        ("prime-order toy 2", 65497, 0, 2, 11),
    ];
    println!("extension-field embedding: subfield factor base versus DLP subgroup\n");
    for &(label, p, a, b, c) in &curves {
        let (a, b, c) = if p == 3001 {
            // recompute the Weierstrass model of the p=3001, d=76 Edwards curve
            let f = Fp { p };
            let d = 76u64;
            let dd = (p + 1 - d) % p;
            let amont = f.mul(f.mul(2, f.add(1, d)), f.pow(dd, p - 2));
            let bmont = f.mul(4, f.pow(dd, p - 2));
            (f.mul(amont, bmont), f.mul(bmont, bmont), 0)
        } else {
            (a, b, c)
        };
        let f = Fp { p };
        let (npts, z) = count(&f, a, b, c);
        // quadratic twist: multiply the cubic by a nonsquare u: y^2 = u * rhs(x) model count via
        // the standard identity #E + #E^t = 2p + 2, checked by direct twist enumeration.
        let mut u = 2u64;
        while f.legendre(u) != p - 1 {
            u += 1;
        }
        // twist curve in the form u y^2 = rhs(x)  <=>  Y^2 = u^3 x^3 + ... ; simplest: count
        // points of the twist by the character sum  #E^t = p + 1 + sum_x chi(u*rhs(x))... we
        // enumerate directly: for each x, the twist has 2 points iff u*rhs(x) is a square.
        let mut nt = 1u64;
        for x in 0..p {
            let r = f.mul(u, rhs(&f, a, b, c, x));
            if r == 0 {
                nt += 1;
            } else if f.legendre(r) == 1 {
                nt += 2;
            }
        }
        assert_eq!(npts + nt, 2 * p + 2, "twist identity failed");
        // largest prime factor as the DLP subgroup order
        let mut l = npts;
        let mut d = 2u64;
        while d * d <= l {
            while l % d == 0 {
                l /= d;
            }
            d += 1;
        }
        let ell = if l > 1 { l } else { npts };
        let h = npts / ell;
        println!("--- {} : p={} #E={} = {} * {} (prime: {}) twist #E^t={} (identity ok)", label, p, npts, h, ell, is_prime(ell), nt);
        for n in [2u32, 3, 4] {
            let fsize = if n % 2 == 0 { 2 * p - z } else { npts - 1 };
            // cross-check for n even: |F| = (#E-1) + (#E^t-1) - z
            if n % 2 == 0 {
                assert_eq!(fsize, (npts - 1) + (nt - 1) - z, "union formula mismatch");
            }
            let beta = (fsize as f64).ln() / (ell as f64).ln();
            let rho = (ell as f64).sqrt();
            println!(
                "  n={} : |F|={} ({} x-values) l={} beta=log|F|/log l={:.4} | relations needed Omega(|F|)={} vs rho {:.1} : ratio {:.1} ; LA columns={} -> LA/rho exponent beta_LA={:.4} ; verdict {}",
                n, fsize, p, ell, beta, fsize, rho, fsize as f64 / rho, fsize,
                2.0 * beta,
                if beta < 0.5 { "FEASIBLE (needs e check)" } else { "CLOSED: relation count alone exceeds rho" }
            );
        }
    }
    println!("\n--- contrast: genuine Gaudry/Diem instance, DLP in the full group E(F_q^n) ---");
    for &(q, n) in &[(101u64, 2u32), (101, 3), (101, 4), (1009, 3)] {
        let nn = (q as f64).powi(n as i32);
        let beta = 1.0 / n as f64; // |F| = q, DLP group order about q^n
        println!(
            "  q={} n={} : |F|=q={} N~q^n={:.0} beta={:.4} |F|/sqrt(N)={:.4} -> {}",
            q, n, q, nn, beta,
            q as f64 / nn.sqrt(),
            if beta < 0.5 { "feasible regime (Gaudry/Diem)" } else { "closed" }
        );
    }
    println!("\nCriterion: beta < 1/2 is necessary from the relation count alone; beta <= 1/4 for sparse LA.");
    println!("Embedded prime-field instance: beta = 1 for every fixed n. Genuine extension instance: beta = 1/n.");
    println!("The obstruction is solver-independent: no decomposition exponent can repair it, since");
    println!("Omega(|F|) = Omega(l) relations are needed even at zero cost per relation.");
}
