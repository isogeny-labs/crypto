// Independent homogeneous-coordinate check of the explicit equation.
// No slopes, inverse witnesses or intermediate points from Lean are used.
use std::ops::{Add, Mul, Sub};

const P: i128 = 1_638_609_503;

#[derive(Copy, Clone, Debug, PartialEq, Eq)]
struct K(i128, i128);
const ZERO: K = K(0, 0);
const ONE: K = K(1, 0);

impl K {
    fn new(x: i128, y: i128) -> Self {
        Self(x.rem_euclid(P), y.rem_euclid(P))
    }
    fn bar(self) -> Self {
        Self::new(self.0, -self.1)
    }
    fn sq(self) -> Self {
        self * self
    }
    fn pow(self, mut n: i128) -> Self {
        let (mut x, mut y) = (self, ONE);
        while n > 0 {
            if n % 2 == 1 {
                y = y * x;
            }
            n /= 2;
            x = x.sq();
        }
        y
    }
}
impl Add for K {
    type Output = Self;
    fn add(self, b: Self) -> Self {
        Self::new(self.0 + b.0, self.1 + b.1)
    }
}
impl Sub for K {
    type Output = Self;
    fn sub(self, b: Self) -> Self {
        Self::new(self.0 - b.0, self.1 - b.1)
    }
}
impl Mul for K {
    type Output = Self;
    fn mul(self, b: Self) -> Self {
        Self::new(self.0 * b.0 - self.1 * b.1, self.0 * b.1 + self.1 * b.0)
    }
}

// Jacobian coordinates x=X/Z² and y=Y/Z³.
#[derive(Clone, Copy, Debug)]
struct Point(K, K, K);
const O: Point = Point(ONE, ONE, ZERO);

impl Point {
    fn same(self, other: Self) -> bool {
        let Point(x, y, z) = self;
        let Point(u, v, w) = other;
        if z == ZERO || w == ZERO {
            return z == w;
        }
        x * w.sq() == u * z.sq() && y * w.sq() * w == v * z.sq() * z
    }
    fn check(self, a: K, b: K) {
        let Point(x, y, z) = self;
        let w = z.sq();
        assert!(x != ZERO || y != ZERO || z != ZERO);
        assert_eq!(y.sq(), x.sq() * x + a * x * w.sq() + b * w.sq() * w);
    }
    fn double(self, a: K) -> Self {
        let Point(x, y, z) = self;
        if z == ZERO || y == ZERO {
            return O;
        }
        let m = K(3, 0) * x.sq() + a * z.sq().sq();
        let s = K(4, 0) * x * y.sq();
        let u = m.sq() - s - s;
        Point(u, m * (s - u) - K(8, 0) * y.sq().sq(), K(2, 0) * y * z)
    }
    fn plus(self, other: Self, a: K) -> Self {
        let Point(x, y, z) = self;
        let Point(u, v, w) = other;
        if z == ZERO {
            return other;
        }
        if w == ZERO {
            return self;
        }
        let (x1, x2) = (x * w.sq(), u * z.sq());
        let (y1, y2) = (y * w.sq() * w, v * z.sq() * z);
        if x1 == x2 {
            return if y1 == y2 { self.double(a) } else { O };
        }
        let (h, r) = (x2 - x1, y2 - y1);
        let new_x = r.sq() - (x1 + x2) * h.sq();
        Point(
            new_x,
            r * (x1 * h.sq() - new_x) - y1 * h.sq() * h,
            h * z * w,
        )
    }
    fn times(self, n: i128, a: K, b: K) -> Self {
        let mut out = O;
        for j in (0..64).rev() {
            out = out.double(a);
            if (n >> j) & 1 == 1 {
                out = out.plus(self, a);
            }
            out.check(a, b);
        }
        out
    }
}

#[test]
fn conjugate_models() {
    let a = K(821621176, 648831708);
    let b = K(1209143597, 866653227);
    let d = K(2, 1);
    let rows = [
        (7, K(1576156334, 1393464456), K(1479337033, 1552944400)),
        (7, K(475709923, 800091125), K(181649150, 76126901)),
        (23539, K(1523519624, 918362575), K(612795246, 1447082547)),
        (51673, K(11544326, 1582771834), K(651999460, 370723391)),
        (3, K(1277887161, 196886025), K(1191092751, 1618126125)),
    ];
    let t = 3 - 2 * P;
    assert!(7 * 23539 * 51673i128 > 4 * P);
    for conjugate in [false, true] {
        let twist = |u: K| if conjugate { u.bar() } else { u };
        let (a, b, d) = (twist(a), twist(b), twist(d));
        assert_ne!(K(4, 0) * a.sq() * a + K(27, 0) * b.sq(), ZERO);
        assert_eq!(d.pow((P * P - 1) / 2), ZERO - ONE);
        let mut basis = Vec::new();
        for (n, x, y) in rows {
            let (x, y) = (twist(x), twist(y));
            let r = if n == 3 { ONE } else { d };
            assert_eq!(r * y.sq(), x.sq() * x + a * x + b);
            // Map r y²=x³+ax+b to a monic twist by (x,y) ↦ (rx,r²y).
            let (aa, bb) = (a * r.sq(), b * r.sq() * r);
            let q = Point(r * x, r.sq() * y, ONE);
            q.check(aa, bb);
            assert!(!q.same(O));
            assert!(q.times(n, aa, bb).same(O));
            for m in 2..n {
                if m * m > n {
                    break;
                }
                assert_ne!(n % m, 0);
            }
            let sign = if n == 3 { 1 } else { -1 };
            let expected = P * P + 1 - sign * t;
            assert!(q.times(expected, aa, bb).same(O));
            assert!(!q.times(P * P + 1 + sign * t, aa, bb).same(O));
            if n == 7 {
                basis.push(q);
            }
        }
        let (aa, bb) = (a * d.sq(), b * d.sq() * d);
        let mut seen = Vec::new();
        for i in 0..7 {
            for j in 0..7 {
                let z = basis[0]
                    .times(i, aa, bb)
                    .plus(basis[1].times(j, aa, bb), aa);
                z.check(aa, bb);
                assert!(z.times(7, aa, bb).same(O));
                assert!(!seen.iter().any(|&other| z.same(other)));
                seen.push(z);
            }
        }
        assert_eq!(seen.len(), 49);
    }
}
