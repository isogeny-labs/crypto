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

type Rows = [(i128, K, K); 5];
fn fixture() -> (K, K, K, Rows) {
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
    (a, b, d, rows)
}

#[test]
fn conjugate_models() {
    let (a, b, d, rows) = fixture();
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

// Compare homogeneous addition with the line restriction, including
// repeated roots. Check the entire polynomial at four different inputs.
fn affine(Point(x, y, z): Point) -> (K, K) {
    assert_ne!(z, ZERO);
    let iz = z.pow(P * P - 2);
    assert_eq!(iz * z, ONE);
    (x * iz.sq(), y * iz.sq() * iz)
}

fn restriction(a: K, b: K, left: Point, right: Point, sum: Point) -> bool {
    if left.same(O) || right.same(O) {
        return sum.same(if left.same(O) { right } else { left });
    }
    let (x, y) = affine(left);
    let (u, v) = affine(right);
    let poly = |t: K| t.sq() * t + a * t + b;
    let inputs = [ZERO, ONE, ZERO - ONE, K(2, 0)];
    if x == u && y + v == ZERO {
        return sum.same(O)
            && inputs
                .iter()
                .all(|&t| t.sq() - poly(x) == (t - y) * (t - v));
    }
    if sum.same(O) {
        return false;
    }
    let (z, w) = affine(sum);
    let (m, d) = if x == u {
        (K(3, 0) * x.sq() + a, y + y)
    } else {
        (v - y, u - x)
    };
    let line = |t: K| m * (t - x) + d * y;
    d != ZERO
        && line(u) == d * v
        && line(z) + d * w == ZERO
        && inputs
            .iter()
            .all(|&t| d.sq() * poly(t) - line(t).sq() == d.sq() * (t - x) * (t - u) * (t - z))
}

#[test]
fn sections_and_associativity() {
    let (a, b, d, rows) = fixture();
    for conjugate in [false, true] {
        let twist = |u: K| if conjugate { u.bar() } else { u };
        let (a, b, d) = (twist(a), twist(b), twist(d));
        // The point of order three has a triple intersection with its tangent.
        let (_, x, y) = rows[4];
        let flex = Point(twist(x), twist(y), ONE);
        let neg = |Point(x, y, z): Point| Point(x, ZERO - y, z);
        for p in [flex, neg(flex)] {
            assert!(p.double(a).same(neg(p)));
            assert!(restriction(a, b, p, p, neg(p)));
            assert!(!restriction(a, b, p, p, p));
        }
        let (a, b) = (a * d.sq(), b * d.sq() * d);
        let base = |(_, x, y)| Point(d * twist(x), d.sq() * twist(y), ONE);
        let (p, q) = (base(rows[0]), base(rows[1]));
        let mut points = vec![];
        for i in 0..7 {
            for j in 0..7 {
                points.push(p.times(i, a, b).plus(q.times(j, a, b), a));
            }
        }
        for &x in &points {
            for &y in &points {
                let z = x.plus(y, a);
                assert!(restriction(a, b, x, y, z));
                assert!(!restriction(a, b, x, y, z.plus(p, a)));
                assert!(neg(x).plus(z, a).same(y));
                for &w in &points {
                    assert!(z.plus(w, a).same(x.plus(y.plus(w, a), a)));
                }
            }
        }
    }
}

// A second model for the field calculation, over K[r] with r² = 2 + S i.
// It computes the power map by exponentiation, independently of the sign
// description. Affine inversion uses the relative norm to K.
#[derive(Copy, Clone, Debug, PartialEq, Eq)]
struct L<const S: i128>(K, K);

impl<const S: i128> Add for L<S> {
    type Output = Self;
    fn add(self, v: Self) -> Self {
        Self(self.0 + v.0, self.1 + v.1)
    }
}
impl<const S: i128> Sub for L<S> {
    type Output = Self;
    fn sub(self, v: Self) -> Self {
        Self(self.0 - v.0, self.1 - v.1)
    }
}
impl<const S: i128> Mul for L<S> {
    type Output = Self;
    fn mul(self, v: Self) -> Self {
        Self(
            self.0 * v.0 + K::new(2, S) * self.1 * v.1,
            self.1 * v.0 + self.0 * v.1,
        )
    }
}
const Q: i128 = P * P;
impl<const S: i128> L<S> {
    fn inv(self) -> Self {
        let norm = self.0.sq() - K::new(2, S) * self.1.sq();
        assert_ne!(norm, ZERO);
        let t = norm.pow(Q - 2);
        let out = Self(self.0 * t, ZERO - self.1 * t);
        assert_eq!(self * out, Self(ONE, ZERO));
        out
    }
    fn power(self) -> Self {
        self.pow(Q)
    }
    fn pow(self, n: i128) -> Self {
        assert!((0..(1i128 << 62)).contains(&n));
        let mut out = Self(ONE, ZERO);
        for j in (0..62).rev() {
            out = out * out;
            if (n >> j) & 1 == 1 {
                out = out * self;
            }
        }
        out
    }
}

type Aff<const S: i128> = Option<(L<S>, L<S>)>;

// Recover a polynomial independently by Lagrange interpolation. Form the
// common monic product, divide out each node, and weight by its derivative.
fn interpolate<const S: i128>(raw: &[(L<S>, L<S>)]) -> impl Fn(L<S>) -> L<S> {
    let zero = L::<S>(ZERO, ZERO);
    let mut prod = vec![L::<S>(ONE, ZERO)];
    for &(x, _) in raw {
        prod.push(zero);
        for j in (1..prod.len()).rev() {
            prod[j] = prod[j - 1] - x * prod[j];
        }
        prod[0] = zero - x * prod[0];
    }
    let n = raw.len();
    let mut c = vec![zero; n];
    let mut q = vec![zero; n];
    for &(x, y) in raw {
        let mut b = prod[n];
        let mut d = zero;
        for j in (0..n).rev() {
            q[j] = b;
            d = x * d + b;
            b = x * b + prod[j];
        }
        assert_eq!(b, zero);
        let t = y * d.inv();
        for j in 0..n {
            c[j] = c[j] + t * q[j];
        }
    }
    move |x| c.iter().rev().fold(zero, |s, &t| s * x + t)
}

fn check_recovery<const S: i128>(raw: &[(L<S>, L<S>)], moved: &[(L<S>, L<S>)]) {
    let eval = interpolate(raw);
    for &(x, y) in moved {
        assert_eq!(eval(x), y);
    }
    assert_ne!(raw[0].0, moved[0].0);
    assert!(raw.iter().zip(moved).any(|(&(x, _), &(_, y))| eval(x) != y));
}

// Check the two conjugates over their quartic models.
fn over_extension<const S: i128>() {
    let (a, b, d, rows) = fixture();
    let twist = |v: K| if S == 1 { v } else { v.bar() };
    assert_eq!(twist(d), K::new(2, S));
    assert_eq!(twist(d).pow((Q - 1) / 2), ZERO - ONE);
    let base = |v| L::<S>(twist(v), ZERO);
    let (a, b, zero) = (base(a), base(b), base(ZERO));
    let check = |x: L<S>, y: L<S>, a: L<S>, b: L<S>| {
        assert_eq!(y * y, x * x * x + a * x + b);
        Some((x, y))
    };
    let on_curve = |x, y| check(x, y, a, b);
    let sum = |left: Aff<S>, right: Aff<S>, a: L<S>, b: L<S>| {
        let Some((x, y)) = left else { return right };
        let Some((u, v)) = right else { return left };
        let m = if x != u {
            (v - y) * (u - x).inv()
        } else if y + v == zero {
            return None;
        } else {
            (x * x + x * x + x * x + a) * (y + y).inv()
        };
        let z = m * m - x - u;
        check(z, m * (x - z) - y, a, b)
    };
    let neg = |p: Aff<S>| p.map(|(x, y)| (x, zero - y));
    let add = |x, y| sum(x, y, a, b);
    let multiple = |mut pt: Aff<S>, n: i128, a: L<S>, b: L<S>| {
        let mut k = n.abs();
        let mut out = None;
        while k != 0 {
            if k & 1 == 1 {
                out = sum(out, pt, a, b);
            }
            pt = sum(pt, pt, a, b);
            k /= 2;
        }
        if n < 0 {
            neg(out)
        } else {
            out
        }
    };
    let scale = |x, n| multiple(x, n, a, b);
    let (ac, bc) = (a.pow(P), b.pow(P));
    assert_eq!((ac, bc), (L(a.0.bar(), ZERO), L(b.0.bar(), ZERO)));
    // Read both charts from homogeneous representatives with a nontrivial
    // scale. Invalid charts are distinct from the valid (0,0) at infinity.
    let charts = |pt: Aff<S>| {
        let s = L(ONE, ONE);
        let (x, y, z) = match pt {
            None => (zero, s, zero),
            Some((x, y)) => (x * s, y * s, s),
        };
        let on = |u: L<S>, v: L<S>, t: L<S>| (t != zero).then(|| (u * t.inv(), v * t.inv()));
        [on(x, y, z), on(x, z, y)]
    };
    assert_eq!(charts(None), [None, Some((zero, zero))]);
    let raised = |pt| charts(pt).map(|e| e.map(|(x, y)| (x.pow(P), y.pow(P))));
    let forward = |pt: Aff<S>| pt.and_then(|(x, y)| check(x.pow(P), y.pow(P), ac, bc));
    let backward = |pt: Aff<S>| pt.and_then(|(x, y)| check(x.pow(P), y.pow(P), a, b));
    // Raising to p^3 inverts the p-power map on the quartic field.
    let pull = |pt| scale(backward(forward(backward(pt))), P);
    let pull_other = |pt| multiple(forward(backward(forward(pt))), P, ac, bc);
    let phi = |p: Aff<S>| p.and_then(|(x, y)| on_curve(x.power(), y.power()));
    // Over this quartic field phi is its own inverse.
    let dual = |p| scale(phi(p), Q);
    let fixed = on_curve(base(rows[4].1), base(rows[4].2));
    assert_eq!(phi(fixed), fixed);
    assert_ne!(neg(fixed), fixed);
    // The fixed point has order three, so [7] fixes it. Translate its full
    // fiber in two independent ways, then transport the second coordinate.
    let generator = |i: usize| on_curve(base(rows[i].1), L(ZERO, twist(rows[i].2)));
    let mut kernel = Vec::new();
    for i in 0..7 {
        for j in 0..7 {
            kernel.push(add(scale(generator(0), i), scale(generator(1), j)));
        }
    }
    let fiber = |origin| {
        let mut all = Vec::new();
        for &w in &kernel {
            let z = add(origin, w);
            assert_eq!(scale(z, 7), fixed);
            assert_eq!(multiple(forward(z), 7, ac, bc), forward(fixed));
            assert!(!all.contains(&z));
            all.push(z);
        }
        all
    };
    // Compare the ordinate identity using two independent computations of [6].
    let origin = generator(2);
    let target = scale(origin, 7);
    let (big_x, big_y) = target.unwrap();
    assert_ne!(big_y, zero);
    assert!(scale(target, 6).is_some());
    assert!(scale(fixed, 6).is_none());
    assert_eq!(quotient::sixth(fixed.unwrap().0 .0, a.0, b.0).1, ZERO);
    let mut unique = std::collections::BTreeSet::new();
    let mut numerators = Vec::new();
    let mut denominators = Vec::new();
    let omit = add(origin, kernel[1]).unwrap().0;
    for &delta in &kernel {
        let q = add(origin, delta);
        assert_eq!(scale(q, 7), target);
        let (x, y) = q.unwrap();
        assert_eq!(x.1, ZERO);
        assert_ne!(x, big_x);
        assert!(unique.insert((x.0 .0, x.0 .1)));
        let (num, den) = quotient::sixth(x.0, a.0, b.0);
        assert_ne!(den, ZERO);
        let sixth = scale(q, 6).unwrap().0;
        let den = L::<S>(den, ZERO);
        let num = L::<S>(num, ZERO);
        assert_eq!(sixth * den, num);
        let diff = big_x - x;
        let left = (big_y + big_y) * y;
        let sum = big_y * big_y + y * y;
        let expected = (num + (big_x + x) * den) * diff * diff;
        assert_eq!((left + sum) * den, expected);
        assert_ne!((sum - left) * den, expected);
        assert_ne!((left + sum) * den, (num + (big_x + x) * den) * diff);
        // The same cutoff kills both entries on one sheet. On all the
        // others their quotient is the target ordinate.
        let cutoff = x - omit;
        numerators.push((x, (expected - sum * den) * cutoff));
        denominators.push((x, (y + y) * den * cutoff));
    }
    assert_eq!(unique.len(), 49);
    let marked = origin.unwrap().0;
    let den = interpolate(&denominators);
    assert_eq!(den(omit), zero);
    assert_ne!(den(marked), zero);
    {
        let num = interpolate(&numerators);
        for at in [marked, omit, big_x] {
            assert_eq!(num(at), big_y * den(at));
        }
    }
    // A single bad sheet is invisible at the marked lift, but changes
    // every off-grid evaluation of the interpolant.
    numerators[2].1 = numerators[2].1 + base(ONE);
    let bad = interpolate(&numerators);
    assert_eq!(bad(marked), big_y * den(marked));
    assert_ne!(bad(big_x), big_y * den(big_x));
    println!("sign={S}, ordinate=49, negated=49, missing_factor=49, excluded=1, bad_sheet=1");

    let lifts = fiber(fixed);
    let moved = fiber(add(fixed, kernel[13]));
    let moved_second = fiber(add(fixed, kernel[29]));
    let permutation = |w| lifts.iter().position(|&t| t == w).unwrap();
    let mut raw = Vec::new();
    let mut permuted = Vec::new();
    let slope = L(K(3, 1), ONE);
    let mut keys = std::collections::BTreeSet::new();
    let mut dropped = std::collections::BTreeSet::new();
    let key = |z: L<S>| (z.0 .0, z.0 .1, z.1 .0, z.1 .1);
    for (i, &l) in lifts.iter().enumerate() {
        let (x, y) = l.unwrap();
        for (j, &t) in lifts.iter().enumerate() {
            let (u, v) = forward(t).unwrap();
            let node = x + slope * u;
            assert!(keys.insert(key(node)));
            dropped.insert(key(x));
            raw.push((node, y * v + x + u));
            let (m, n) = moved[i].unwrap();
            let (r, s) = forward(moved_second[j]).unwrap();
            permuted.push((m + slope * r, n * s + m + r));
        }
    }
    assert_eq!(keys.len(), 2401);
    assert_eq!(dropped.len(), 49);
    for i in 0..49 {
        for j in 0..49 {
            assert_eq!(
                permuted[49 * i + j],
                raw[49 * permutation(moved[i]) + permutation(moved_second[j])]
            );
        }
    }
    check_recovery(&raw, &permuted);

    for &(order, x, y) in &rows[..4] {
        let signed = on_curve(base(x), L(ZERO, twist(y)));
        assert_eq!(scale(signed, order), None);
        assert_eq!(phi(signed), neg(signed));
        for t in [signed, neg(signed)] {
            let mixed = add(t, fixed);
            assert_ne!(phi(mixed), mixed);
            assert_ne!(phi(mixed), neg(mixed));
            assert_eq!(phi(mixed), add(neg(t), fixed));
            assert_eq!(phi(phi(mixed)), mixed);
            let conjugate = forward(mixed);
            for pt in [None, t, mixed, conjugate, add(t, t), add(t, neg(t))] {
                let [affine, origin] = charts(pt);
                let change = |q: Aff<S>, offset| {
                    q.and_then(|(u, v)| {
                        let d = v + offset;
                        (d != zero).then(|| (u * d.inv(), d.inv()))
                    })
                };
                assert_eq!(change(affine, zero), origin.filter(|&(_, v)| v != zero));
                assert_eq!(change(origin, zero), affine.filter(|&(_, y)| y != zero));
                if affine.is_some() && origin.is_some() {
                    assert_ne!(change(affine, base(ONE)), origin);
                    assert_ne!(change(origin, base(ONE)), affine);
                }
                assert_eq!(
                    charts(neg(pt)),
                    [
                        affine.map(|(x, y)| (x, zero - y)),
                        origin.map(|(w, v)| (zero - w, zero - v))
                    ]
                );
            }
            // Compare the exchange in transported chart coordinates with
            // the two relative power maps on the actual equations.
            for x in [None, t, mixed] {
                for y in [None, fixed, mixed] {
                    let pair = (charts(x), charts(forward(y)));
                    let swap = (charts(phi(y)), charts(forward(x)));
                    assert_eq!(swap, (raised(forward(y)), raised(x)));
                    assert_eq!(charts(backward(forward(y))), swap.0);
                    let proj = (charts(x), charts(forward(None)));
                    assert_eq!(proj, (pair.0, [None, Some((zero, zero))]));
                    if y == mixed {
                        assert_ne!(swap.0, pair.1);
                        assert_ne!(swap.0, charts(y));
                        assert_ne!(proj, pair);
                    }
                }
            }
            assert_eq!(backward(conjugate), phi(mixed));
            assert_eq!(pull(conjugate), scale(mixed, P));
            assert_eq!(forward(pull(conjugate)), multiple(conjugate, P, ac, bc));
            assert_eq!(
                pull_other(backward(conjugate)),
                multiple(conjugate, P, ac, bc)
            );
            assert_eq!(backward(pull_other(mixed)), scale(mixed, P));
            assert_eq!(pull(pull_other(mixed)), dual(mixed));
            assert_ne!(pull(conjugate), scale(backward(conjugate), P));
            assert_ne!(pull_other(mixed), multiple(forward(mixed), P, ac, bc));
            assert_ne!(pull(conjugate), scale(mixed, P + 1));
            assert_eq!(phi(dual(mixed)), scale(mixed, Q));
            assert_eq!(dual(phi(mixed)), scale(mixed, Q));

            // Evaluate the two numerators using separate relative pullbacks.
            // Both formulas must be independent of the chosen seventh.
            let generator_num = |z| add(phi(z), scale(z, P + 9));
            let adjoint_num = |z| add(pull(pull_other(z)), scale(z, P + 9));
            let seven = scale(mixed, 7);
            let g = generator_num(mixed);
            let adj = adjoint_num(mixed);
            assert_eq!(adj, add(scale(seven, 3), neg(g)));
            assert_eq!(g, add(scale(seven, 3), neg(adj)));
            assert_ne!(adj, add(scale(seven, 2), neg(g)));
            assert_ne!(g, add(scale(seven, 2), neg(adj)));
            for &delta in &kernel {
                let z = add(mixed, delta);
                assert_eq!(scale(z, 7), seven);
                assert_eq!(generator_num(z), g);
                assert_eq!(adjoint_num(z), adj);
            }

            // In transported coordinates F(x,y)=(phi(y),x). Compute V using
            // inverse relative Frobenius and the two actual pullbacks.
            if order > 7 {
                let plus = |[x, y]: [Aff<S>; 2], [u, v]: [Aff<S>; 2]| [add(x, u), add(y, v)];
                let times = |[x, y]: [Aff<S>; 2], n| [scale(x, n), scale(y, n)];
                let f = |[x, y]: [Aff<S>; 2]| [backward(forward(y)), x];
                let v = |[x, y]: [Aff<S>; 2]| {
                    [pull(forward(y)), backward(forward(backward(pull_other(x))))]
                };
                let change = |z, sign| plus(times(z, 2), times(plus(f(z), v(z)), sign));
                let h = |z| change(z, 1);
                let hi = |z| change(z, -1);
                let first = |[x, _]: [Aff<S>; 2]| [x, None];
                let full = |[x, y]: [Aff<S>; 2]| [generator_num(x), generator_num(y)];
                let bar = |[x, y]: [Aff<S>; 2]| [adjoint_num(x), adjoint_num(y)];
                let u = |z| first(full(z));
                let w = |z| bar(first(z));
                // Expanding (2-S)proj(2+S) gives diagonal 4,-3
                // and off-diagonal 2s*, -2s.
                let tilted = |[x, y]: [Aff<S>; 2]| {
                    let upper = add(phi(y), scale(y, P));
                    let lower = add(x, scale(phi(x), P));
                    [
                        add(scale(x, 4), scale(upper, 2)),
                        add(scale(y, -3), scale(lower, -2)),
                    ]
                };
                for z in [[mixed, fixed], [fixed, mixed], [mixed, neg(mixed)]] {
                    let zf = plus(z, f(z));
                    let pulled = plus(zf, v(zf));
                    assert_eq!(pulled, plus(h(z), times(z, P - 1)));
                    assert_ne!(pulled, plus(h(z), times(z, P)));
                    assert_eq!(hi(h(z)), z);
                    assert_eq!(h(hi(z)), z);
                    assert_ne!(h(h(z)), z);
                    assert_eq!(h(v(z)), v(h(z)));

                    // Work in both orders. Form the two polynomials directly,
                    // without using the product F(1+S) on the left.
                    let clear = |x| plus(plus(f(x), f(f(x))), times(x, P));
                    let return_map = |x| plus(plus(v(x), v(v(x))), times(x, P));
                    let target = times(h(z), 2 * P);
                    assert_eq!(return_map(clear(z)), target);
                    assert_eq!(clear(return_map(z)), target);
                    assert_ne!(times(hi(z), 2 * P), target);
                    assert_ne!(times(h(z), P), target);
                    let s = plus(f(z), v(z));
                    assert_eq!(clear(z), f(plus(z, s)));
                    assert_eq!(return_map(z), v(plus(z, s)));
                    // Test on [7]z using z as a lift, and H(z)
                    // as the corresponding lift after changing the line.
                    assert_eq!(times(h(z), 7), h(times(z, 7)));
                    assert_eq!(bar(h(z)), h(bar(z)));
                    assert_eq!(full(h(z)), h(full(z)));
                    assert_eq!(h(bar(tilted(z))), w(h(z)));
                    assert_eq!(h(tilted(full(z))), u(h(z)));
                    assert_ne!(h(w(z)), w(h(z)));
                    assert_ne!(h(u(z)), u(h(z)));
                }
            }

            for n in [P, 1 - P] {
                let degree = Q + n * n + n * (3 - 2 * P);
                let shift = add(phi(mixed), scale(mixed, n));
                let out = add(dual(shift), scale(shift, n));
                assert_eq!(out, scale(mixed, degree));
                assert_ne!(out, scale(mixed, degree + 1));
                let wrong = scale(mixed, (1 + n) * (Q + n));
                assert_ne!(out, wrong);
            }
        }
    }
}
#[test]
fn quartic_frobenius() {
    over_extension::<1>();
    over_extension::<-1>();
}

mod quotient {
    use super::*;

    // Compare x(nP) on the quotient by negation with Jacobian addition.
    // The third and seventh multiples have input differences equal to P.

    type Pair = (K, K);
    fn double((x, z): Pair, a: K, b: K) -> Pair {
        let f = x.sq() * x + a * x * z.sq() + b * z.sq() * z;
        (
            (x.sq() - a * z.sq()).sq() - K(8, 0) * b * x * z.sq() * z,
            K(4, 0) * z * f,
        )
    }
    fn join((x, z): Pair, (u, w): Pair, t: K, a: K, b: K) -> Pair {
        let d = (x * w - u * z).sq();
        (
            K(2, 0) * (x * u + a * z * w) * (x * w + u * z) + K(4, 0) * b * (z * w).sq() - t * d,
            d,
        )
    }
    pub(super) fn sixth(x: K, a: K, b: K) -> Pair {
        let t = (x, ONE);
        double(join(double(t, a, b), t, x, a, b), a, b)
    }
    fn agrees((x, z): Pair, q: Point) -> bool {
        (x != ZERO || z != ZERO) && x * q.2.sq() == q.0 * z
    }
    fn verify(q: Point, a: K, b: K) {
        q.check(a, b);
        let t = affine(q).0;
        let one = (t, ONE);
        let two = double(one, a, b);
        let three = join(two, one, t, a, b);
        let four = double(two, a, b);
        let seven = join(four, three, t, a, b);
        for (i, pair) in [(2, two), (3, three), (4, four), (7, seven)] {
            let reference = q.times(i, a, b);
            assert!(agrees(pair, reference));
            assert_eq!(pair.1 == ZERO, reference.same(O));
            assert!(!agrees((ZERO, ZERO), reference));
            let shifted = if pair.1 == ZERO {
                (pair.0, ONE)
            } else {
                (pair.0 + pair.1, pair.1)
            };
            assert!(!agrees(shifted, reference));
        }
    }
    #[test]
    fn quotient_tripling_and_seven() {
        assert!(agrees(double((ONE, ZERO), ONE, ZERO), O));
        let (a, b, d, rows) = fixture();
        for conjugate in [false, true] {
            let tw = |u: K| if conjugate { u.bar() } else { u };
            let (a, b, d) = (tw(a), tw(b), tw(d));
            let fixed = Point(tw(rows[4].1), tw(rows[4].2), ONE);
            verify(fixed, a, b);
            verify(fixed.double(a), a, b);
            let (a, b) = (a * d.sq(), b * d.sq() * d);
            let at = |i: usize| Point(d * tw(rows[i].1), d.sq() * tw(rows[i].2), ONE);
            for i in 0..7 {
                for j in 0..7 {
                    let q = at(0).times(i, a, b).plus(at(1).times(j, a, b), a);
                    if !q.same(O) {
                        verify(q, a, b);
                    }
                    verify(q.plus(at(2), a), a, b);
                    verify(q.plus(at(3), a), a, b);
                }
            }
        }
        // A vertical tangent and two order-four points on the synthetic
        // equation with a=1, b=0. The latter have x=1 and y²=2.
        verify(Point(ZERO, ZERO, ONE), ONE, ZERO);
        let y = K(2, 0).pow((P + 1) / 4);
        assert_eq!(y.sq(), K(2, 0));
        for v in [y, ZERO - y] {
            let q = Point(ONE, v, ONE);
            assert!(q.double(ONE).same(Point(ZERO, ZERO, ONE)));
            verify(q, ONE, ZERO);
        }
    }

    // Check a leading term by ordinary forward differences, without
    // using the Horner representation from Lean.
    fn leading(mut values: Vec<K>, degree: usize, coefficient: K) {
        assert!(values.len() > degree + 1);
        let mut top = coefficient;
        for i in 1..=degree {
            top = top * K(i as i128, 0);
            values = values.windows(2).map(|w| w[1] - w[0]).collect();
        }
        assert!(values.iter().all(|&x| x == top));
        assert_ne!(top, ZERO);
    }

    fn polynomial(roots: &[K]) -> Vec<K> {
        let mut out = vec![K::new(-7, 0)];
        for &r in roots {
            let mut next = vec![ZERO; out.len() + 1];
            for (i, &c) in out.iter().enumerate() {
                next[i] = next[i] - r * c;
                next[i + 1] = next[i + 1] + c;
            }
            out = next;
        }
        out
    }
    fn eval_at(poly: &[K], x: K) -> K {
        poly.iter().rev().fold(ZERO, |t, &c| t * x + c)
    }

    #[test]
    fn torsion_abscissas() {
        let (a, b, d, rows) = fixture();
        for conjugate in [false, true] {
            let tw = |x: K| if conjugate { x.bar() } else { x };
            let (a, b, d) = (tw(a), tw(b), tw(d));
            let fixed = tw(rows[4].1);
            let check = |x: K| {
                let (u, w) = double((x, ONE), a, b);
                u - x * w
            };
            assert_eq!(check(fixed), ZERO);
            leading((0..6).map(|i| check(K(i, 0))).collect(), 4, K::new(-3, 0));
            let (a, b) = (a * d.sq(), b * d.sq() * d);
            let at = |i: usize| Point(d * tw(rows[i].1), d.sq() * tw(rows[i].2), ONE);
            let mut roots = Vec::new();
            let mut points = Vec::new();
            for i in 0..7 {
                for j in 0..7 {
                    let p = at(0).times(i, a, b).plus(at(1).times(j, a, b), a);
                    if p.same(O) {
                        continue;
                    }
                    let (x, y) = affine(p);
                    if !roots.contains(&x) {
                        roots.push(x);
                    }
                    points.push((x, y));
                }
            }
            assert_eq!(roots.len(), 24);
            for &x in &roots {
                let ys: Vec<_> = points
                    .iter()
                    .filter_map(|&(u, v)| (u == x).then_some(v))
                    .collect();
                assert_eq!(ys.len(), 2);
                assert_ne!(ys[0], ys[1]);
                assert_eq!(ys[0] + ys[1], ZERO);
            }
            let full = polynomial(&roots);
            let short = polynomial(&roots[1..]);
            assert_ne!(eval_at(&short, roots[0]), ZERO);
            let coordinates = |t: K| {
                let two = double((t, ONE), a, b);
                let three = join(two, (t, ONE), t, a, b);
                let four = double(two, a, b);
                let seven = join(four, three, t, a, b);
                let gap = four.0 * three.1 - three.0 * four.1;
                assert_eq!(gap, eval_at(&full, t));
                assert_eq!(seven.1, gap.sq());
                [two, three, four, seven]
            };
            for &x in &roots {
                assert_eq!(coordinates(x)[3].1, ZERO);
            }
            let samples: Vec<_> = (0..51).map(|i| coordinates(K(i, 0))).collect();
            for (idx, n) in [2usize, 3, 4, 7].into_iter().enumerate() {
                leading(samples.iter().map(|s| s[idx].0).collect(), n * n, ONE);
                leading(
                    samples.iter().map(|s| s[idx].1).collect(),
                    n * n - 1,
                    K((n * n) as i128, 0),
                );
            }
        }
    }
}

type Triple = [K; 3];
fn biq(a: K, b: K, p: Point, q: Point) -> Triple {
    let (x, z) = (p.0, p.2.sq());
    let (u, w) = (q.0, q.2.sq());
    let s = x * w + u * z;
    [
        (x * u - a * z * w).sq() - K(4, 0) * b * z * w * s,
        K(2, 0) * (x * u + a * z * w) * s + K(4, 0) * b * (z * w).sq(),
        (x * w - u * z).sq(),
    ]
}
fn products(a: K, p: Point, q: Point) -> Triple {
    let plus = p.plus(q, a);
    let minus = p.plus(Point(q.0, ZERO - q.1, q.2), a);
    [
        plus.0 * minus.0,
        plus.0 * minus.2.sq() + plus.2.sq() * minus.0,
        (plus.2 * minus.2).sq(),
    ]
}
fn proportional(x: Triple, y: Triple) -> bool {
    x != [ZERO; 3] && y != [ZERO; 3] && (0..3).all(|i| (0..3).all(|j| x[i] * y[j] == x[j] * y[i]))
}
fn compare(points: &[Point], a: K, b: K) {
    let (mut bad_sign, mut dropped, mut zeros) = (0, 0, 0);
    for &p in points {
        p.check(a, b);
        for &q in points {
            let expect = products(a, p, q);
            let coeff = biq(a, b, p, q);
            assert!(proportional(coeff, expect));
            if coeff[2] == ZERO {
                zeros += 1;
            }
            if !proportional(biq(a, ZERO - b, p, q), expect) {
                bad_sign += 1;
            }
            if !proportional([coeff[0], ZERO, coeff[2]], expect) {
                dropped += 1;
            }
            assert!(!proportional([ZERO; 3], expect));
        }
    }
    println!(
        "pairs={} zero_cross={zeros} rejected_sign={bad_sign} rejected_omission={dropped}",
        points.len() * points.len()
    );
    assert!(zeros >= points.len());
    if b != ZERO {
        assert!(bad_sign > 0);
    }
    assert!(dropped > 0);
}
#[test]
fn symmetric_pairs() {
    let (a, b, d, rows) = fixture();
    for conjugate in [false, true] {
        let tw = |x: K| if conjugate { x.bar() } else { x };
        let (a, b, d) = (tw(a), tw(b), tw(d));
        let flex = Point(tw(rows[4].1), tw(rows[4].2), ONE);
        compare(&[O, flex, flex.double(a)], a, b);
        let (a, b) = (a * d.sq(), b * d.sq() * d);
        let at = |i: usize| Point(d * tw(rows[i].1), d.sq() * tw(rows[i].2), ONE);
        let mut points = vec![];
        for i in 0..7 {
            for j in 0..7 {
                points.push(at(0).times(i, a, b).plus(at(1).times(j, a, b), a));
            }
        }
        compare(&points, a, b);
    }
    let y = K(2, 0).pow((P + 1) / 4);
    compare(
        &[
            O,
            Point(ZERO, ZERO, ONE),
            Point(ONE, y, ONE),
            Point(ONE, ZERO - y, ONE),
        ],
        ONE,
        ZERO,
    );
}

// Count points directly over F_q and F_q[i] with i² = -1, q = 3 mod 4.
// Here q is a small synthetic field size independent of the large fixture.
// The two kernels are counted separately from the full quadratic field.
#[test]
fn degree_products_by_counting() {
    for q in [7_i64, 11] {
        let field = (0..q)
            .flat_map(|x| (0..q).map(move |y| (x, y)))
            .collect::<Vec<_>>();
        let mul = |(x, y): (i64, i64), (u, v): (i64, i64)| {
            ((x * u - y * v).rem_euclid(q), (x * v + y * u).rem_euclid(q))
        };
        let mut roots = vec![vec![0_i64; q as usize]; q as usize];
        for &y in &field {
            let (u, v) = mul(y, y);
            roots[u as usize][v as usize] += 1;
        }
        let mut smooth = 0;
        let mut nonzero = 0;
        for a in 0..q {
            for b in 0..q {
                if (4 * a * a * a + 27 * b * b) % q == 0 {
                    continue;
                }
                smooth += 1;
                let rhs = |x: i64| (x * x * x + a * x + b) % q;
                let mut minus = 1;
                let mut plus = 1;
                for x in 0..q {
                    for y in 0..q {
                        if y * y % q == rhs(x) {
                            minus += 1;
                        }
                        if (-y * y).rem_euclid(q) == rhs(x) {
                            plus += 1;
                        }
                    }
                }
                let mut total = 1;
                for &(x, y) in &field {
                    let (u, v) = mul(mul((x, y), (x, y)), (x, y));
                    total += roots[((u + a * x + b) % q) as usize][((v + a * y) % q) as usize];
                }
                let t = q + 1 - minus;
                assert_eq!(plus, q + 1 + t);
                assert_eq!(total, minus * plus);
                assert_eq!(total, (q + 1) * (q + 1) - t * t);
                assert_ne!(total, (q + 1) * (q + 1) - (t + 1) * (t + 1));
                if t != 0 {
                    nonzero += 1;
                    assert_ne!(total, minus * minus);
                    assert_ne!(total, plus * plus);
                }
            }
        }
        assert_eq!(smooth, q * (q - 1));
        assert!(0 < nonzero && nonzero < smooth);
        println!("q={q} smooth={smooth} nonzero_trace={nonzero}");
    }
}

// Expand the actual projective chart w=X/Y, z=Z/Y directly, independently
// of the reciprocal substitution used in PicardInfinity.
mod local_poles {
    use super::*;

    const LENGTH: usize = 20;
    type Series = [K; LENGTH];

    fn monomial(n: usize) -> Series {
        let mut p = [ZERO; LENGTH];
        p[n] = ONE;
        p
    }
    fn add_scaled(mut x: Series, c: K, y: Series) -> Series {
        for (i, t) in y.into_iter().enumerate() {
            x[i] = x[i] + c * t;
        }
        x
    }
    fn mul(x: Series, y: Series) -> Series {
        let mut p = [ZERO; LENGTH];
        for (i, s) in x.into_iter().enumerate() {
            for (j, t) in y.iter().take(LENGTH - i).enumerate() {
                p[i + j] = p[i + j] + s * *t;
            }
        }
        p
    }
    fn order(x: Series) -> usize {
        x.iter().position(|&c| c != ZERO).unwrap_or(LENGTH)
    }
    fn chart(a: K, b: K) -> Series {
        let step = |z| {
            let square = mul(z, z);
            add_scaled(
                add_scaled(monomial(3), a, mul(monomial(1), square)),
                b,
                mul(z, square),
            )
        };
        let mut z = [ZERO; LENGTH];
        for _ in 0..LENGTH {
            z = step(z);
        }
        assert_eq!(step(z), z);
        assert_eq!(order(z), 3);
        assert_eq!(z[7], a);
        assert_eq!(z[9], b);
        // Clear z^4 from A(w/z) + B(w/z)/z, deg A <= 4 and deg B <= 3.
        let mut basis = Vec::new();
        for j in 0..=1 {
            for i in 0..=4 - j {
                let mut value = monomial(i);
                for _ in 0..(4 - i - j) {
                    value = mul(value, z);
                }
                basis.push((2 * i + 3 * j, value));
            }
        }
        let den_order = order(mul(mul(z, z), mul(z, z)));
        assert_eq!(den_order, 12);
        for mask in 0..(1 << basis.len()) {
            let mut value = [ZERO; LENGTH];
            let mut weight = 0;
            for (index, &(pole, term)) in basis.iter().enumerate() {
                if mask & (1 << index) != 0 {
                    value = add_scaled(value, K((index + 1) as i128, 0), term);
                    weight = weight.max(pole);
                }
            }
            if mask != 0 {
                assert_eq!(order(value) + weight, den_order);
            }
            let regular = order(mul(monomial(1), value)) >= den_order;
            assert_eq!(regular, mask <= 1);
        }
        // Incorrectly allowing a double pole would accept x.
        assert!(order(mul(monomial(2), basis[1].1)) >= den_order);
        z
    }
    #[test]
    fn simple_at_infinity() {
        let (a, b, _, _) = fixture();
        let direct = chart(a, b);
        let reverse = chart(a.bar(), b.bar());
        assert_eq!(reverse, direct.map(K::bar));
        assert_ne!(reverse, direct);
        assert_ne!(chart(a, ZERO - b), direct);
    }
    #[test]
    fn ramified_denominator() {
        // At (0,0) of y²=x³+x, use y itself as parameter. The numerator
        // of y/x vanishes at the point but the quotient still has a pole.
        let y = monomial(1);
        let square = mul(y, y);
        let mut x = [ZERO; LENGTH];
        for _ in 0..LENGTH {
            x = add_scaled(square, ZERO - ONE, mul(x, mul(x, x)));
        }
        assert_eq!(add_scaled(x, ONE, mul(x, mul(x, x))), square);
        assert_eq!((order(y), order(x)), (1, 2));
        assert!(order(y) < order(x));
        assert_eq!(order(square), order(x));
        assert_eq!(mul(x, add_scaled(monomial(0), ONE, mul(x, x))), square);
    }
}

// Compare all valid local formulas against the independent Jacobian group.
// The Y chart of a Jacobian triple (X,Y,Z) reads (XZ/Y, Z³/Y).
mod local_addition {
    use super::*;

    fn inv(x: K) -> K {
        assert_ne!(x, ZERO);
        let t = x.pow(Q - 2);
        assert_eq!(x * t, ONE);
        t
    }
    fn origin_chart(Point(x, y, z): Point, w: K, s: K) -> bool {
        y != ZERO && w * y == x * z && s * y == z * z * z
    }
    fn mixed(p: Point, q: Point, a: K) -> Option<Point> {
        if p.1 == ZERO || q.same(O) {
            return None;
        }
        let (u, v) = affine(q);
        let w = p.0 * p.2 * inv(p.1);
        let s = p.2 * p.2 * p.2 * inv(p.1);
        let den = ONE - v * s;
        if den == ZERO {
            return None;
        }
        let r = (w - u * s) * inv(den);
        let t = s * inv(den);
        let c = r * (K(3, 0) * u * u + a) - K(2, 0) * v;
        let e = ONE - K(3, 0) * u * r * r - c * t;
        if e == ZERO {
            return None;
        }
        let d = c * inv(e);
        Some(Point(u + r * d, ZERO - v - d, ONE))
    }
    #[derive(Debug, Default)]
    struct Counts {
        direct: usize,
        reciprocal: usize,
        mixed: usize,
        both: usize,
        tangent_sign: usize,
        denominator: usize,
        vertical_tangent: usize,
    }
    fn compare(p: Point, q: Point, shift: Point, a: K, counts: &mut Counts) {
        let expected = p.plus(q, a);
        let mut hits = 0;
        for (l, r) in [(p, q), (q, p)] {
            if let Some(t) = mixed(l, r, a) {
                assert!(t.same(expected));
                hits += 1;
                counts.mixed += 1;
            }
        }
        let (p, q) = if p.same(O) && q.same(O) {
            counts.both += 1;
            (
                mixed(p, shift, a).unwrap(),
                mixed(q, Point(shift.0, ZERO - shift.1, shift.2), a).unwrap(),
            )
        } else if p.same(O) || q.same(O) {
            assert_eq!(hits, 1);
            return;
        } else {
            (p, q)
        };
        let (x, y) = affine(p);
        let (u, v) = affine(q);
        let mut lines = 0;
        for (n, d) in [(y - v, x - u), (x * x + x * u + u * u + a, y + v)] {
            if d != ZERO {
                let at = |m: K| {
                    let z = m * m - x - u;
                    Point(z, m * (u - z) - v, ONE)
                };
                let m = n * inv(d);
                assert!(at(m).same(expected));
                counts.direct += 1;
                lines += 1;
                if x == u && !at(ZERO - m).same(expected) {
                    counts.tangent_sign += 1;
                }
            }
            if n != ZERO {
                let r = d * inv(n);
                let b = ONE - (x + u) * r * r;
                let e = u * r * r - b - v * r * r * r;
                if e != ZERO {
                    assert!(origin_chart(expected, r * b * inv(e), r * r * r * inv(e)));
                    lines += 1;
                    counts.reciprocal += 1;
                    if x == u && y == ZERO && v == ZERO {
                        assert!(expected.same(O));
                        counts.vertical_tangent += 1;
                    }
                    if e + ONE != ZERO && r != ZERO {
                        assert!(!origin_chart(
                            expected,
                            r * b * inv(e + ONE),
                            r * r * r * inv(e + ONE)
                        ));
                        counts.denominator += 1;
                    }
                }
            }
        }
        assert!(lines > 0);
    }
    #[test]
    fn chart_sums() {
        let (a, b, d, rows) = fixture();
        for conjugate in [false, true] {
            let twist = |x: K| if conjugate { x.bar() } else { x };
            let (a, b, d) = (twist(a), twist(b), twist(d));
            let (aa, bb) = (a * d * d, b * d * d * d);
            let point = |i: usize| Point(d * twist(rows[i].1), d * d * twist(rows[i].2), ONE);
            let mut pts = Vec::new();
            for i in 0..7 {
                for j in 0..7 {
                    let p = point(0)
                        .times(i, aa, bb)
                        .plus(point(1).times(j, aa, bb), aa);
                    p.check(aa, bb);
                    pts.push(p);
                }
            }
            let mut counts = Counts::default();
            for &p in &pts {
                for &q in &pts {
                    compare(p, q, point(0), aa, &mut counts);
                }
            }
            assert!(counts.tangent_sign > 0 && counts.denominator > 0);
            assert_eq!(counts.both, 1);
            assert!(counts.mixed > 96);
            // Also check the base equation and a separate nonsingular cubic
            // with a rational two-point, since the seven-grid lacks one.
            let t = Point(twist(rows[4].1), twist(rows[4].2), ONE);
            t.check(a, b);
            for p in [O, t, t.double(a)] {
                for q in [O, t, t.double(a)] {
                    compare(p, q, t, a, &mut counts);
                }
            }
            let ram = Point(ZERO, ZERO, ONE);
            assert_ne!(a, ZERO);
            ram.check(a, ZERO);
            for p in [O, ram] {
                for q in [O, ram] {
                    compare(p, q, ram, a, &mut counts);
                }
            }
            assert_eq!(counts.vertical_tangent, 2);
            println!("conjugate={conjugate} {counts:?}");
        }
    }
}
