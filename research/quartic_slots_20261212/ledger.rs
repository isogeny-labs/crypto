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
        let ratio = q(self.1, b.1);
        q(self.0 * ratio.1 + b.0 * ratio.0, self.1 * ratio.1)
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
        let x = q(self.0, b.1);
        let y = q(b.0, self.1);
        q(x.0 * y.0, x.1 * y.1)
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

    let u0 = q(1, 40);
    let loss = n(2) * u0;
    let ranks = [
        q(19, 2),
        n(6) + plane * v,
        n(6) + flag * v,
        q(442, 100) + n(2) * v,
        n(5) + n(2) * v - q(38, 100),
        n(5) + q(17, 10) * v + q(42, 100),
    ];
    let eight = [n(4) + plane * q(2, 5) * c, n(3) + q(11, 5) * q(2, 5) * c];
    for x in ranks {
        assert!(x + loss < n(10) - q(6, 100))
    }
    for x in eight {
        assert!(x + loss < n(6))
    }
    assert!(lambda * (n(2) / v - delta) > q(1, 2));
    assert!(lambda * delta < q(1, 2));
    assert!(n(2) + lambda * delta - lambda * n(2) < n(0));
    assert!(n(2) + lambda * delta - lambda * (q(17, 10) + n(1) / v) < n(0));
    println!(
        "strict rank margins ppm {:?} {:?}",
        ranks.map(|r| (n(10) - r - loss).ppm()),
        eight.map(|r| (n(6) - r - loss).ppm())
    );
    let near = q(47, 2000);
    let mid = q(1, 25);
    let cap = q(16665, 100000);
    let cut = q(21, 25);
    let end = q(862, 1000);
    let intercept = q(147958, 1000000);
    let slope = q(1333, 10000);
    let tilt = q(148, 10000);
    let mesh = |u: Q| q(18530, 100000) + q(133, 1000) * u;
    let tiny = |u: Q| q(8, 9) * mesh(u) * (n(1) + u / n(2)) - u;
    assert!(q(8, 9) * (q(133, 1000) * (n(1) + u0 / n(2)) + mesh(u0) / n(2)) + slope < n(1));
    for z in [q(861982568, 1000000000), q(861982569, 1000000000)] {
        let h = n(11) - z;
        let b = q(3, 2) / h;
        let d = b * (n(1) - n(1) / h);
        assert!(b < intercept && d > slope && b / (h - u0) < tilt);
        let beta = |u: Q| q(3, 2) / (h - u);
        let target = |u: Q| beta(u) * (n(1) - u);
        assert!(tiny(q(1, 39)) < target(q(1, 39)));
        assert!(q(8, 9) * q(16656, 100000) - u0 < target(u0));
        assert!(q(8, 9) * mesh(u0) - u0 < target(u0));
        assert!(n(1) - n(6) * mesh(u0) < n(0));
        for u in [n(0), u0] {
            let bound = intercept - slope * u;
            let largest = intercept + tilt * u;
            let actual = target(u);
            assert!(actual <= bound && largest >= beta(u));
            assert_eq!(actual, b - d * u / (n(1) - u / h));
            assert_eq!(actual, q(3, 2) - (n(10) - z) * beta(u));
            let bump = q(1, 100000);
            assert!((beta(u) - bump) * (n(1) - u) < actual);
            assert!(q(3, 2) - (n(10) - z) * (beta(u) + bump) < actual);
            let check = |x: Q| {
                assert!(x > bound);
                (x - bound).ppm()
            };
            let mut gaps = Vec::new();
            for t in [n(0), near] {
                let y = largest - q(4, 3) * t;
                assert!(b - q(4, 3) * t > q(7, 9) * t);
                assert!(q(4, 3) * (n(10) - z) > q(25, 3));
                gaps.push(check(
                    n(1) - q(28, 5) * y - u * (intercept + tilt * u0 - q(4, 3) * t) - q(25, 3) * t,
                ));
                gaps.push(check(n(2) - n(10) * y - q(58, 9) * t));
            }
            for t in [near, mid] {
                let y = q(1, 7) - q(10, 9) * t;
                assert!(y > q(7, 9) * t);
                let bridge = q(1, 7) + q(2, 9) * t - u * y;
                assert_eq!(bridge, y * (n(1) - u) + q(4, 3) * t);
                assert_eq!(bridge, n(1) - (n(6) + u) * y - q(58, 9) * t);
                gaps.push(check(bridge));
                gaps.push(check(q(3, 2) - q(19, 2) * y - q(31, 3) * t));
                gaps.push(check(n(2) - n(10) * y - q(58, 9) * t));
            }
            for (t, r) in [(mid, mid), (cap, cap), (mesh(u), cap)] {
                let y = (n(1) - n(6) * r) / n(7);
                assert!(y >= q(1, 70000));
                let sav = (n(1) - u) * y + n(2) * r - t;
                assert_eq!(sav, n(1) - (n(6) + u) * y - n(4) * r - t);
                gaps.push(check(sav));
                gaps.push(check(q(3, 2) - n(10) * y - n(4) * r - t));
            }
            assert!(n(1) - n(4) * mesh(u) > q(24, 100));
            gaps.push(check(tiny(u)));
            for cost in [
                n(1) + mesh(u) + q(7, 1000),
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
                gaps.push(check(n(2) - cost));
            }
            println!("z={z:?} u={u:?} first order={} ppm target={} ppm smallest strict gap={} ppm box gap={} ppm",d.ppm(),actual.ppm(),gaps.iter().min().unwrap(),(tiny(u)-actual).ppm());
        }
    }
    println!("rejected g=39, unscaled box loss, old mesh, both balance shifts");
}
