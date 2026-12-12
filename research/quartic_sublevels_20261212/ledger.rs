use std::ops::{Add, Div, Mul, Sub};
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
struct Q(i128, i128);
fn q(a: i128, b: i128) -> Q {
    assert!(b > 0);
    let (mut x, mut y) = (a.abs(), b);
    while y > 0 {
        (x, y) = (y, x % y)
    }
    Q(a / x, b / x)
}
fn n(a: i128) -> Q {
    q(a, 1)
}
impl PartialOrd for Q {
    fn partial_cmp(&self, b: &Q) -> Option<std::cmp::Ordering> {
        (self.0 * b.1).partial_cmp(&(b.0 * self.1))
    }
}
impl Add for Q {
    type Output = Self;
    fn add(self, b: Self) -> Self {
        q(self.0 * b.1 + b.0 * self.1, self.1 * b.1)
    }
}
impl Sub for Q {
    type Output = Self;
    fn sub(self, b: Self) -> Self {
        self + Q(-b.0, b.1)
    }
}
impl Mul for Q {
    type Output = Self;
    fn mul(self, b: Self) -> Self {
        q(self.0 * b.0, self.1 * b.1)
    }
}
impl Div for Q {
    type Output = Self;
    fn div(self, b: Self) -> Self {
        self * q(b.1, b.0)
    }
}
impl Q {
    fn ppm(self) -> i128 {
        (self.0 * 1_000_000).div_euclid(self.1)
    }
}
fn main() {
    let v = q(2628930, 1000000);
    let c = q(3049864, 1000000);
    let delta = q(327884, 1000000);
    let lambda = q(5, 4);
    assert!(lambda * delta < n(1) && delta < n(2) / v);
    let a = q(21, 10);
    let s = q(1414213, 1000000);
    let t = q(2236068, 1000000);
    assert!(s * s < n(2) && t * t > n(5));
    let plane = (n(2) + n(1) / s) / a;
    let flag = (t + q(1, 10)) / a;
    let rank = [
        q(19, 2),
        n(6) + plane * v,
        n(6) + flag * v,
        q(427, 100) + n(2) * v,
        n(5) + n(2) * v - q(384, 1000),
        n(5) + q(17, 10) * v + q(405, 1000),
    ];
    for r in rank {
        assert!(r < n(10))
    }
    for rate in [n(2), q(17, 10) + n(1) / v] {
        assert!(n(2) + lambda * delta - lambda * rate < n(0));
    }
    assert!(q(7, 2) / v > delta && n(1) > delta);
    assert!(n(4) + plane * q(2, 5) * c < n(6));
    assert!(n(3) + q(11, 5) * q(2, 5) * c < n(6));
    println!("rank margins in ppm {:?}", rank.map(|r| (n(10) - r).ppm()));
    // Prime completion stays strictly inside each band with room for the log(2) window.
    for (d, eps, lo, hi) in [
        (15, q(1, 20000), q(64, 1000), q(675, 10000)),
        (14, q(1, 10000), q(69, 1000), q(73, 1000)),
    ] {
        let center = q(1, d);
        assert!(center - n(d - 1) * eps > lo && center + n(d - 1) * eps < hi);
        assert!(n(d - 1) * hi < n(2));
    }
    // Tail of fractional divisor moment with h^theta, theta<=1/2,
    // over [2^(2i),2^(2i+2)) is bounded by 4*2^-i.
    assert!(lambda * delta < q(1, 2));
    let sum = (0..=60).fold(n(0), |s, i| s + q(4, 1i128 << i));
    assert!(sum < n(8));
    let near = q(47, 2000);
    let mid = q(1, 25);
    let small = q(16656, 100000);
    let cut = q(21, 25);
    let end = q(862, 1000);
    assert!(n(1) - n(6) * small == q(64, 100000));
    assert!(n(1) - n(4) * small > q(1, 3));
    assert!(q(1, 2) > n(2) * small);
    assert!(q(2, 2001) < q(1, 1000));
    for z in [q(861982568, 1000000000), q(861982569, 1000000000)] {
        let b = q(3, 2) / (n(11) - z);
        for list in [100, 22] {
            let check = |r: Q| {
                assert!(r > b);
                (r - b).ppm()
            };
            for x in [n(0), near] {
                let y = b - q(333, 250) * x;
                assert!(y > q(7, 9) * x && y * q(675, 10000) < q(1, list));
                assert_eq!(y + q(4, 3) * x, b + x / n(750));
                assert!(q(3, 2) - (n(10) - z) * y - q(25, 3) * x >= b + n(3) * x);
                check(n(1) - q(28, 5) * y - q(25, 3) * x);
                check(n(2) - n(10) * y - q(58, 9) * x);
            }
            let mut margins = vec![
                check(q(1, 7) + q(2, 9) * near),
                check(q(8, 9) * small),
                check(n(1) - small - q(7, list)),
            ];
            for x in [mid, small] {
                let y = q(142, 1000) - q(85, 100) * x;
                assert!(y > n(0) && q(73, 1000) * y < q(1, list));
                for saving in [
                    y + x,
                    n(1) - n(6) * y - n(5) * x,
                    q(3, 2) - n(10) * y - n(5) * x,
                ] {
                    margins.push(check(saving));
                }
            }
            for cost in [
                n(3) - q(4, 3) * end,
                q(5, 2) - q(277, 250) * cut,
                n(2) - cut / n(2),
                q(3, 2),
                n(1) + cut + q(7, 1000),
                n(3) - q(29, 20) * cut + q(21, 40) * q(3, 50),
                n(1) + end + q(7, 1000) - q(1, 50),
                q(1, 2) + end + q(13, 1000),
                end + q(25, 1000),
            ] {
                margins.push(check(n(2) - cost));
            }
            assert!(q(676, 10000) * b > q(1, 100));
            println!(
                "list 1/{list} at {z:?}, smallest tested off-range margin {} ppm",
                margins.iter().min().unwrap()
            );
        }
    }
}
