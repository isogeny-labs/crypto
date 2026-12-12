use std::ops::{Add, Mul, Sub};
#[derive(Clone, Copy, Debug, PartialEq)]
struct R([i128; 4], i128);
fn gcd(a: i128, b: i128) -> i128 {
    if b == 0 {
        a.abs()
    } else {
        gcd(b, a % b)
    }
}
impl R {
    fn reduce(self) -> Self {
        let d = self.0.into_iter().fold(self.1, gcd);
        R(self.0.map(|x| x / d), self.1 / d)
    }
    fn sq(self) -> Self {
        self * self
    }
}
impl Add for R {
    type Output = Self;
    fn add(self, b: Self) -> Self {
        R(
            std::array::from_fn(|i| self.0[i] * b.1 + b.0[i] * self.1),
            self.1 * b.1,
        )
        .reduce()
    }
}
impl Sub for R {
    type Output = Self;
    fn sub(self, b: Self) -> Self {
        self + R(b.0.map(|x| -x), b.1)
    }
}
impl Mul for R {
    type Output = Self;
    fn mul(self, b: Self) -> Self {
        let mut a = [0; 7];
        for i in 0..4 {
            for j in 0..4 {
                a[i + j] += self.0[i] * b.0[j]
            }
        }
        for j in (4..7).rev() {
            a[j - 4] += 4 * a[j];
            a[j - 3] -= 4 * a[j]
        }
        R([a[0], a[1], a[2], a[3]], self.1 * b.1).reduce()
    }
}
fn c(n: i128) -> R {
    R([n, 0, 0, 0], 1)
}
fn main() {
    let z = R([0, 1, 0, 0], 1);
    let q = R([4, 0, 1, 1], 2);
    let w = R([2, -1, 2, 1], 5);
    let r = R([-12, 94, 25, -4], 182);
    let d = R([-6, 18, -2, 21], 182);
    let a = R([8, -5, 10, -1], 19);
    let b = R([46, -24, 10, -1], 38);
    let x = z - r;
    let l = z + q;
    let h = q + w;
    let m = c(2) * z * w;
    let lam = c(2) * (z + w) + m * w;
    let v = c(4) - c(2) * (z + w) - r * m;
    assert_eq!(z.sq() * q, c(2));
    assert_eq!((c(1) + z.sq()) * w, c(2) - z);
    assert_eq!((c(2) + c(2) * z.sq() * z) * r, c(4) - c(2) * z - z.sq());
    assert_eq!(lam * d, v);
    assert_eq!(r * a, w * x);
    assert_eq!(r * b, h * d);
    assert_eq!(z * q * l, q.sq() + c(1));
    assert_eq!(z * q, w * l);
    assert_eq!(z * (l + q), c(2) * q);
    assert_eq!(r * q, c(1) + w * x);
    let i = (r + w).sq() + (c(1) - r * w).sq();
    let j = z * (c(1) - r * w) - r - w;
    let n = c(1) + z.sq();
    let det = i * n - j.sq();
    assert_eq!(det, (z * (r + w) + c(1) - r * w).sq());
    // Equality of quadratics follows already at three distinct k.
    let mut rejected = 0;
    for s in -7..=7 {
        let k = c(s);
        let y = a + b * k;
        assert_eq!(r * y - w * x, h * d * k);
        let loss = w * x.sq() - (z - w) * x * y + (c(1) - z) * y.sq();
        let left = c(4) * lam * det * loss;
        let factor = v.sq() * l * h;
        assert_eq!(left, factor * (i - c(2) * j * k + n * k.sq()));
        if left != factor * (i + c(2) * j * k + n * k.sq()) {
            rejected += 1
        }
        // gap after multiplying the dual and primal quadratics
        let product = (i - c(2) * j * k + n * k.sq()) * (i + c(2) * j * k + n * k.sq());
        assert_eq!(product - c(4) * det * k.sq(), (i - n * k.sq()).sq());
    }
    assert_eq!(rejected, 14);
    println!("contact, row cancellation, slope and diffusivity exact modulo z^4+4z-4");
    println!("15 quadratic and product identities, {rejected} wrong mixed signs rejected");
}
