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
    for (name, value) in [
        ("k", k),
        ("diffusion", diffusion),
        ("power", power),
        ("axis supremum", power * c),
        ("gap", (n(1) - power) * c),
    ] {
        value.report(name);
    }
    assert!(power.0 > 154126100000 && power.1 < 154126110000);
    assert!(diffusion.0 > 0 && v.0 > 0 && (z - w).sq().0 > U / 25);
    let jet = |p: I| k * v * (n(1) / p - n(1)) - i - n(2) * j * k - m * k.sq();
    assert!(jet(n(1541261) / n(10000000)).0 > 0 && jet(n(154127) / n(1000000)).1 < 0);
    assert!((z * w).sq().0 > 3 * U / 10);
    let trial = n(3) / n(20);
    assert!((trial / power).1 < U);
    let log = |p: I| n(1) - (n(1) + p / n(2)) / (n(11) - z);
    for (key, x) in [
        ("old log", n(0)),
        ("trial log", trial),
        ("limiting log", power),
    ] {
        log(x).report(key);
    }
    assert!(log(trial).1 < 894_000_000_000);
    assert!((n(233) / n(100) + n(48) / n(100) * n(625) / n(1000) - c * z).0 > U / 1000);
    assert!(2330000 + 480 * 629 > 2001000 + 1001 * 629 + 1000);
    println!("wall, pure, bridge and excessive-power controls pass");
}
