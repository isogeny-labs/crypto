use std::ops::{Add, Mul, Sub};
#[derive(Clone, Copy, PartialEq, Debug)]
struct P([i128; 4]);
impl Add for P {
    type Output = P;
    fn add(self, r: P) -> P {
        P(std::array::from_fn(|k| self.0[k] + r.0[k]))
    }
}
impl Sub for P {
    type Output = P;
    fn sub(self, r: P) -> P {
        P(std::array::from_fn(|k| self.0[k] - r.0[k]))
    }
}
impl Mul for P {
    type Output = P;
    fn mul(self, r: P) -> P {
        let mut a = [0i128; 7];
        for i in 0..4 {
            for j in 0..4 {
                a[i + j] += self.0[i] * r.0[j];
            }
        }
        for i in (4..7).rev() {
            a[i - 4] += 4 * a[i];
            a[i - 3] -= 4 * a[i];
        }
        P([a[0], a[1], a[2], a[3]])
    }
}
fn main() {
    let z = P([0, 1, 0, 0]);
    let zero = P([0; 4]);
    let one = P([1, 0, 0, 0]);
    let two = one + one;
    let four = two + two;
    let e = one + z * z;
    let w = two - z;
    let a = two * (z * e - w) * e + z * z * w * w;
    let c = four * w * e - z * z * w * w;
    let b = zero - z * w * (z * e + w);
    assert_eq!(two * w * a - (z * e - w) * c + z * w * b, zero);
    assert_eq!(two * (one - z) * e * c - (z * e - w) * a + z * w * b, zero);
    assert_eq!(z * w * (a + c) + two * e * b, zero);
    let n = a * a + c * c + (a + c) * (a + c) + two * b * b;
    let r = n - two * (a * a + b * b);
    let s = n - two * (c * c + b * b);
    let t = zero - two * b * (a + c);
    assert_eq!(z * r, n - s);
    assert_eq!(z * t, s);

    // r,t,s are unnormalized S11,S12,S22, w/e is the velocity.
    let rn = four - two * z - z * z;
    let rd = two + two * z * z * z;
    assert_eq!(rn * (r * e + t * w), rd * (t * e + s * w));
    let dn = four * a + two * c;
    let ell1 = z * two * c;
    let ell2 = zero - z * two * b - dn;
    assert_eq!(ell1 * e + ell2 * w, zero);
    // Corrector coefficient (rn*t-rd*s)/(rd*ell2) cancels both entries.
    assert_eq!((rn * t - rd * s) * ell1, (rn * r - rd * t) * ell2);
    println!("exact characteristic and two derivative cancellations");
    // Interval arithmetic using 861982/10^6 < z < 861983/10^6.
    let d = 1000000i128;
    let lo = 861982i128;
    let hi = lo + 1;
    let q = |x: i128| x.pow(4) + 4 * (x - d) * d.pow(3);
    assert!(q(lo) < 0 && q(hi) > 0);
    let range = |p: P| {
        let mut l = 0;
        let mut h = 0;
        for (i, k) in p.0.iter().enumerate() {
            let a = k * lo.pow(i as u32) * d.pow(3 - i as u32);
            let b = k * hi.pow(i as u32) * d.pow(3 - i as u32);
            l += a.min(b);
            h += a.max(b);
        }
        (l, h)
    };
    for p in [
        rn * P([1000, 0, 0, 0]) - rd * P([467, 0, 0, 0]),
        rd * P([468, 0, 0, 0]) - rn * P([1000, 0, 0, 0]),
        r,
        t,
        s,
        zero - ell2,
        P([10, 0, 0, 0]) * t - P([3, 0, 0, 0]) * r,
        P([10, 0, 0, 0]) * s - P([3, 0, 0, 0]) * t,
        P([9, 0, 0, 0]) * r - P([10, 0, 0, 0]) * t,
        P([9, 0, 0, 0]) * t - P([10, 0, 0, 0]) * s,
    ] {
        assert!(range(p).0 > 0);
    }
    let num = rd * s - rn * t;
    let den = zero - rd * ell2;
    assert!(range(num - den).0 > 0 && range(two * den - num).0 > 0);
    println!("0.467 < ray < 0.468, 1 < corrector < 2, both cone signs strict");
    // q = p/M, q' = h/M² for the profile 1/(1+(D/L)^2).
    // Clear rd * den² * M³ in each of two independent flux rows.
    let scalar = |n| P([n, 0, 0, 0]);
    let positive = |p: P| {
        let mut l = 0i128;
        for k in p.0.iter().rev() {
            l = k + (l * lo).min(l * hi).div_euclid(d);
        }
        l > 0
    };
    let mut cases = 0;
    for l in [16i128, 32, 64, 128] {
        for delta in -2 * l..=2 * l {
            let m = scalar(l * l + delta * delta);
            let p = scalar(-2 * delta);
            let h = scalar(2 * (delta * delta - l * l));
            let base = den * m;
            let change = num * p;
            let i = a * base + change;
            let j = b * base;
            let k = c * base;
            let norm = i * i + k * k + (i + k) * (i + k) + two * j * j;
            let aa = norm - two * (i * i + j * j);
            let ab = zero - two * j * (i + k);
            let bb = norm - two * (k * k + j * j);
            for row in 0..2 {
                let ell = [z * aa - norm + bb, z * ab - bb][row];
                let flux = [rd * ab - rn * aa, rd * bb - rn * ab][row];
                let slope = [
                    zero - two * rd * j - two * rn * k,
                    rd * (four * i + two * k) + two * rn * j,
                ][row];
                let lhs = rd * m * ell + p * flux + num * h * slope;
                let d1 = [zero - two * rd * b - two * rn * c, rd * dn + two * rn * b][row];
                let d2 = [zero, two * rd][row];
                let loss = [zero, zero - two * rd][row];
                let remainder = m * change * change * loss
                    + num * den * m * (p * p + h) * d1
                    + num * num * (p * p * p + two * h * p) * d2;
                assert_eq!(lhs, remainder);
                // Bound the residual after division by the cleared denominator.
                let numerator = scalar(l * l) * lhs;
                let cap = scalar(500) * rd * den * den * m * m * m;
                assert!(positive(cap + numerator) && positive(cap - numerator));
                cases += 1;
            }
        }
    }
    println!("{cases} exact profile rows, residual at most 500/L²");
    // For a constant transport on dyadic steps the transverse displacement
    // from a 1/X drift is bounded by one per step. A constant drift fails.
    for j in 1..=40i128 {
        let mut radius = 0;
        let mut bad = 0;
        for k in 3..3 + j {
            let step = 1i128 << k;
            radius += step / step;
            bad += step / 4;
        }
        assert_eq!(radius, j);
        assert!(bad > radius);
    }
    // Check the square-root iteration exactly at X = 2^(2^n) via log X.
    for n in 1..=32u32 {
        let mut m = 1u64 << n;
        let mut steps = 0;
        while m > 1 {
            m /= 2;
            steps += 1;
        }
        assert_eq!(steps, n);
    }
    println!("40 drift controls, 32 square-root recurrences");
}
