use std::ops::{Add, Div, Mul, Sub};
const U: i128 = 1_000_000_000_000_000;
#[derive(Clone, Copy)]
struct I(i128, i128);
impl Add for I {
    type Output = I;
    fn add(self, b: I) -> I {
        I(self.0 + b.0, self.1 + b.1)
    }
}
impl Sub for I {
    type Output = I;
    fn sub(self, b: I) -> I {
        I(self.0 - b.1, self.1 - b.0)
    }
}
fn hull(a: I, b: I, div: bool) -> I {
    let mut l = i128::MAX;
    let mut h = i128::MIN;
    for x in [a.0, a.1] {
        for y in [b.0, b.1] {
            let (n, d) = if div { (x * U, y) } else { (x * y, U) };
            assert!(d > 0);
            l = l.min(n.div_euclid(d));
            h = h.max(-(-n).div_euclid(d));
        }
    }
    I(l, h)
}
impl Mul for I {
    type Output = I;
    fn mul(self, b: I) -> I {
        hull(self, b, false)
    }
}
impl Div for I {
    type Output = I;
    fn div(self, b: I) -> I {
        hull(self, b, true)
    }
}
impl I {
    fn sq(self) -> Self {
        self * self
    }
    fn sqrt(self) -> Self {
        assert!(self.0 >= 0);
        I((self.0 * U).isqrt(), (self.1 * U).isqrt() + 1)
    }
    fn report(self, key: &str) {
        println!("{key} [{},{}] / {U}", self.0, self.1);
    }
}
fn n(x: i128) -> I {
    I(x * U, x * U)
}
fn main() {
    let root = |x: I| x.sq().sq() + n(4) * x - n(4);
    let mut z = I(86 * U / 100, 87 * U / 100);
    while z.1 - z.0 > 5 {
        let mid = (z.0 + z.1) / 2;
        let r = root(I(mid, mid));
        if r.0 > 0 {
            z.1 = mid;
        } else if r.1 < 0 {
            z.0 = mid;
        } else {
            z = I(mid - 2, mid + 2);
        }
    }
    assert!(root(I(z.0, z.0)).1 < 0 && root(I(z.1, z.1)).0 > 0);
    let c = n(1) + ((n(13) + n(5) * n(17).sqrt()) / n(8)).sqrt();
    let w = (n(2) - z) / (n(1) + z.sq());
    let rho = (n(4) - n(2) * z - z.sq()) / (n(2) + n(2) * z.sq() * z);
    let a = n(2) * (z + w);
    let b = n(2) * z * w;
    let v = n(4) - a - rho * b;
    let l = a + b * w;
    let i = (rho + w).sq() + (n(1) - rho * w).sq();
    let j = z * (n(1) - rho * w) - (rho + w);
    let m = n(1) + z.sq();
    let k = (i / m).sqrt();
    let diffusion = k * v / l;
    let power = v / (v + n(2) * (j + (i * m).sqrt()));

    let slope = c * z;
    assert!(rho.0 > 46 * U / 100 && rho.1 < 48 * U / 100);
    assert!(diffusion.0 > 117 * U / 1000 && diffusion.1 < 119 * U / 1000);
    assert!(slope.0 > 262 * U / 100 && slope.1 < 264 * U / 100);
    let shift = c * power / n(2);
    let den = n(11) - z;
    let base = n(3) / (n(2) * den);
    let kappa = (n(1) + power / n(2)) / den;
    let exponent = n(1) - kappa;
    let prior = n(1) - (n(1) + n(77) / n(1000)) / den;
    let seven = |u: I| (n(10) - z) * u - power / n(2);
    let overlaps = |r: I| r.0 <= 0 && r.1 >= 0;
    assert!(overlaps(seven(kappa) - exponent));
    assert!(overlaps(n(3) / n(2) - (n(10) - z) * base - base));
    assert!(overlaps((n(2) * shift - c * power) / slope));
    assert!(((n(2) * (shift + n(1) / n(1000000)) - c * power) / slope).0 > 0);
    assert!((seven(kappa + n(1) / n(1000000)) - exponent).0 > 0);
    assert!((prior - exponent).0 > U / 200000);
    assert!(
        exponent.0 > 89375999216 * U / 100000000000 && exponent.1 < 89375999217 * U / 100000000000
    );
    for (name, t) in [
        ("z", z),
        ("D", diffusion),
        ("sigma", power),
        ("shift", shift),
        ("b", base),
        ("kappa", kappa),
        ("log", exponent),
        ("log improvement at .154", prior - exponent),
    ] {
        t.report(name);
    }
    println!("balanced, excessive radius and excessive kappa rejected");
}
