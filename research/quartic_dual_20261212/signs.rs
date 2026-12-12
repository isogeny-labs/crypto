use std::ops::{Add, Div, Mul, Sub};
const U: i128 = 1_000_000_000_000;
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
    let z = I(861982568268, 861982568271);
    assert!(root(I(z.0, z.0)).1 < 0 && root(I(z.1, z.1)).0 > 0);
    let c = n(1) + ((n(13) + n(5) * n(17).sqrt()) / n(8)).sqrt();
    let w = (n(2) - z) / (n(1) + z.sq());
    let rho = (n(4) - n(2) * z - z.sq()) / (n(2) + n(2) * z.sq() * z);
    let q = n(2) / z.sq();
    let x = z - rho;
    let l = q + z;
    let h = q + w;
    assert!((n(1) / q).0 > 3 * U / 10 && (n(1) / q).1 < 9 * U / 10);
    assert!(z.0 > 3 * U / 10 && z.1 < 9 * U / 10);
    assert!(rho.0 > 46 * U / 100 && rho.1 < 48 * U / 100);
    let i = (rho + w).sq() + (n(1) - rho * w).sq();
    let m = n(1) + z.sq();
    let j = z * (n(1) - rho * w) - rho - w;
    assert!((i * m - j.sq()).0 > 0 && j.1 < 0);
    let k = (i / m).sqrt();
    let d = k * x / h;
    let y = (w * x + h * d) / rho;
    let loss = (w * x.sq() - (z - w) * x * y + (n(1) - z) * y.sq()) / (l * h);
    assert!(loss.0 > 0 && d.0 > 0);
    let alpha = d / (d + loss);
    let sigma = loss / (d + loss);
    assert!(alpha.0 > 8 * U / 10 && alpha.1 < 9 * U / 10);
    assert!(sigma.0 > 15412610 * U / 100000000 && sigma.1 < 15412611 * U / 100000000);
    assert!((c * sigma).0 > 47006359 * U / 100000000 && (c * sigma).1 < 47006361 * U / 100000000);
    assert!((n(0) - w * x).1 < 0);
    for (name, v) in [
        ("x", x),
        ("y", y),
        ("diffusivity", d),
        ("loss", loss),
        ("alpha", alpha),
        ("sigma", sigma),
        ("axis", c * sigma),
    ] {
        v.report(name)
    }
    println!("strict endpoint signs and integrable tails, frozen q gives negative diffusivity");
}
