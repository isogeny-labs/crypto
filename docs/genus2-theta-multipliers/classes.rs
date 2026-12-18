// Synthetic line-divisor presentation over F_7[i], i^2 = -1.
// Keep only lines split over this field. No group-law routines are used.
use std::collections::BTreeSet;
use std::ops::{Add, Mul, Sub};

#[derive(Clone, Copy, Debug, PartialEq, Eq, PartialOrd, Ord)]
struct K(i32, i32);
const O: K = K(0, 0);
const I: K = K(1, 0);
impl K {
    fn new(x: i32, y: i32) -> Self {
        K(x.rem_euclid(7), y.rem_euclid(7))
    }
    fn bar(self) -> Self {
        Self::new(self.0, -self.1)
    }
}
impl Add for K {
    type Output = Self;
    fn add(self, u: Self) -> Self {
        Self::new(self.0 + u.0, self.1 + u.1)
    }
}
impl Sub for K {
    type Output = Self;
    fn sub(self, u: Self) -> Self {
        Self::new(self.0 - u.0, self.1 - u.1)
    }
}
impl Mul for K {
    type Output = Self;
    fn mul(self, u: Self) -> Self {
        Self::new(self.0 * u.0 - self.1 * u.1, self.0 * u.1 + self.1 * u.0)
    }
}
type Row = Vec<i128>;
type Points = Vec<(K, K)>;

// Incremental integer elimination by unimodular operations. Rows are
// expressed relative to the point at infinity, so its column is omitted.
fn insert(rows: &mut [Row], mut v: Row) {
    for (i, b) in rows.iter_mut().enumerate() {
        while v[i] != 0 {
            if b[i] == 0 {
                if v[i] < 0 {
                    for a in &mut v {
                        *a = -*a;
                    }
                }
                *b = v;
                return;
            }
            let q = v[i].div_euclid(b[i]);
            for j in i..v.len() {
                v[j] -= q * b[j];
            }
            if v[i] != 0 {
                std::mem::swap(&mut v, b);
            }
        }
    }
}
fn norm(rows: &[Row]) -> i128 {
    rows.iter().enumerate().map(|(i, r)| r[i]).product()
}
fn reduce(rows: &[Row], mut v: Row) -> Row {
    for (i, b) in rows.iter().enumerate() {
        let q = v[i].div_euclid(b[i]);
        for j in i..v.len() {
            v[j] -= q * b[j];
        }
    }
    v
}
// Membership in each cylinder is constant along one set of fibers.
// Evaluate addition in the line-relation quotient, without a chord formula.
fn cylinders(basis: &[Row], classes: &BTreeSet<Row>) {
    let zero = vec![0; basis.len()];
    let test = |pred: &dyn Fn(&Row, &Row) -> bool| {
        let first = classes
            .iter()
            .all(|x| classes.iter().all(|y| pred(x, y) == pred(x, &zero)));
        let second = classes
            .iter()
            .all(|y| classes.iter().all(|x| pred(x, y) == pred(&zero, y)));
        (first, second)
    };
    assert_eq!(test(&|x, _| *x != zero), (true, false));
    assert_eq!(test(&|_, y| *y != zero), (false, true));
    assert_eq!(test(&|_, _| true), (true, true));
    let sum =
        |x: &Row, y: &Row| reduce(basis, x.iter().zip(y).map(|(u, v)| u + v).collect()) != zero;
    assert_eq!(test(&sum), (false, false));
    for x in classes {
        assert_eq!(classes.iter().filter(|y| !sum(x, y)).count(), 1);
    }
}
// Enumerate the two charts separately and identify projective triples
// by cross products. No inverse or group law enters the reference.
fn overlaps(a: K, b: K, pts: &Points, field: &[K]) {
    let mut other = BTreeSet::new();
    for &w in field {
        for &v in field {
            if v == w * w * w + a * w * v * v + b * v * v * v {
                other.insert((w, v));
            }
        }
    }
    assert!(other.remove(&(O, O)));
    let mut seen = BTreeSet::new();
    for &(x, y) in pts {
        let matching: Vec<_> = other
            .iter()
            .copied()
            .filter(|&(w, v)| x * v == w && y * v == I)
            .collect();
        if y == O {
            assert!(matching.is_empty());
            continue;
        }
        assert_eq!(matching.len(), 1);
        let (w, v) = matching[0];
        assert!(seen.insert((w, v)));
        assert!(other.contains(&(O - w, O - v)));
        for ((u, t), target) in [((x, y), (w, v)), ((w, v), (x, y))] {
            let transition = |d| {
                field
                    .iter()
                    .copied()
                    .find(|&r| d * r == I)
                    .map(|r| (u * r, r))
            };
            assert_eq!(transition(t), Some(target));
            assert_ne!(transition(t + I), Some(target));
        }
    }
    assert_eq!(seen, other);
    assert!(!seen.is_empty());
}
// Recover the addition table from the line relations alone. Include
// infinity at index n. For A-B use the two lines (A,B-P) and (B,A-P).
// The raw determinants omit the factors making the y coefficients one.
fn translations(basis: &[Row], pts: &Points, field: &[K], ca: K) {
    let n = pts.len();
    let mut index = std::collections::BTreeMap::new();
    for i in 0..=n {
        let mut row = vec![0; n];
        if i < n {
            row[i] = 1;
        }
        assert!(index.insert(reduce(basis, row), i).is_none());
    }
    let mut sum = vec![vec![n; n + 1]; n + 1];
    for (u, &i) in &index {
        for (v, &j) in &index {
            let row = u.iter().zip(v).map(|(x, y)| x + y).collect();
            sum[i][j] = index[&reduce(basis, row)];
        }
    }
    let inv = |a: K| *field.iter().find(|&&b| a * b == I).unwrap();
    divisor_orders(&sum, pts, field, ca);
    let (a, b) = (0, n / 2);
    let mut table = vec![vec![None; n + 1]; n + 1];
    for p in 0..=n {
        let neg = sum[p].iter().position(|&r| r == n).unwrap();
        let (x, y) = (sum[a][neg], sum[b][neg]);
        assert_eq!(sum[a][y], sum[b][x]);
        if x == n || y == n {
            continue;
        }
        let det = |i: usize, j: usize, q: usize| {
            let (u, v) = pts[i];
            let (w, z) = pts[j];
            let (r, s) = pts[q];
            (w - u) * (s - v) - (z - v) * (r - u)
        };
        let (l, r) = (pts[y].0 - pts[a].0, pts[x].0 - pts[b].0);
        if l == O || r == O {
            continue;
        }
        for q in 0..=n {
            let (i, j) = if q == n {
                (l, r)
            } else {
                (det(a, y, q), det(b, x, q))
            };
            if i != O && j != O {
                let raw = i * inv(j);
                table[p][q] = Some((raw * r * inv(l), raw));
            }
        }
        assert_eq!(table[p][n].unwrap().0, I);
    }
    let (mut checked, mut bad, mut reversed) = (0, 0, 0);
    for p in 0..=n {
        for s in 0..=n {
            for q in 0..=n {
                if let [Some(u), Some(v), Some(w), Some(z)] = [
                    table[sum[p][s]][q],
                    table[p][s],
                    table[p][sum[s][q]],
                    table[s][q],
                ] {
                    assert_eq!(u.0 * v.0, w.0 * z.0);
                    checked += 1;
                    bad += usize::from(u.1 * v.1 != w.1 * z.1);
                    reversed += usize::from(u.0 * v.0 * z.0 != w.0);
                }
            }
        }
    }
    assert!(checked > bad && bad > 0 && reversed > 0);
    println!("cocycle={checked} raw={bad} reversed={reversed}");
}

// Compare the quotient divisor with D minus its pullback under translation.
// Use every pair of finite representatives, including equal points.
fn divisor_orders(sum: &[Vec<usize>], pts: &Points, field: &[K], ca: K) {
    let n = pts.len();
    let inv = |a: K| *field.iter().find(|&&b| a * b == I).unwrap();
    let mut seen = BTreeSet::new();
    let mut pairs = 0usize;
    let mut split = 0usize;
    let mut wrong = 0usize;
    let mut tang = 0usize;
    let mut drop_root = 0usize;
    let mut minimum = n;
    let neg = |x: usize| sum[x].iter().position(|&r| r == n).unwrap();
    // Collect multiplicities by evaluating the equation and its derivatives.
    let mut line = vec![vec![None; n]; n];
    for i in 0..n {
        for j in 0..n {
            let (x, y) = pts[i];
            let (u, v) = pts[j];
            if x == u {
                continue;
            }
            let m = (v - y) * inv(u - x);
            let c = y - m * x;
            let mut roots = vec![0i32; n];
            for (k, &(r, s)) in pts.iter().enumerate() {
                if s == m * r + c {
                    roots[k] = 1;
                    if K(2, 0) * s * m == K(3, 0) * r * r + ca {
                        roots[k] += 1;
                        if K(3, 0) * r == m * m {
                            roots[k] += 1;
                        }
                    }
                }
            }
            assert_eq!(roots.iter().sum::<i32>(), 3);
            line[i][j] = Some(roots);
        }
    }
    for a in 0..n {
        for b in 0..n {
            let mut good = 0;
            for p in 0..=n {
                let x = sum[a][neg(p)];
                let y = sum[b][neg(p)];
                if x == n || y == n {
                    continue;
                }
                let (Some(l), Some(r)) = (&line[a][y], &line[b][x]) else {
                    continue;
                };
                let mut centers = 0;
                let mut flipped = false;
                let mut drop = false;
                for k in 0..n {
                    let d = i32::from(k == a) - i32::from(k == b);
                    let tr = i32::from(sum[p][k] == a) - i32::from(sum[p][k] == b);
                    assert_eq!(l[k] - r[k], d - tr);
                    if d == 0 && tr == 0 && r[k] == 0 {
                        assert_eq!(l[k], 0);
                        centers += 1;
                    }
                    flipped |= l[k] - r[k] != tr - d;
                    drop |= l[k].min(1) - r[k].min(1) != d - tr;
                }
                assert!(centers > 0);
                wrong += usize::from(flipped);
                drop_root += usize::from(drop);
                tang += usize::from(l.contains(&2) || r.contains(&2));
                split += 1;
                good += 1;
            }
            assert!(good > 0);
            minimum = minimum.min(good);
            pairs += 1;
            seen.insert(sum[a][neg(b)]);
        }
    }
    assert_eq!(seen.len(), n + 1);
    assert!(wrong > 0 && drop_root > 0);
    println!("pairs={pairs} lines={split} classes={} sign={wrong} tangent={tang} drop={drop_root} min={minimum}",seen.len());
}

fn model(a: K, b: K) -> (Points, BTreeSet<Row>) {
    assert_ne!(K(4, 0) * a * a * a + K(27, 0) * b * b, O);
    let field: Vec<K> = (0..7).flat_map(|x| (0..7).map(move |y| K(x, y))).collect();
    let mut pts: Points = Vec::new();
    for &x in &field {
        for &y in &field {
            if y * y == x * x * x + a * x + b {
                pts.push((x, y));
            }
        }
    }
    jets(a, b, &pts, &field);
    overlaps(a, b, &pts, &field);
    let n = pts.len();
    let mut lines = BTreeSet::new();
    for &x in &field {
        let v: Row = pts
            .iter()
            .map(|&(u, y)| {
                if u != x {
                    0
                } else if y == O {
                    2
                } else {
                    1
                }
            })
            .collect();
        if v.iter().sum::<i128>() == 2 {
            lines.insert(v);
        }
    }
    for &m in &field {
        for &c in &field {
            let v: Row = pts
                .iter()
                .map(|&(x, y)| {
                    if y != m * x + c {
                        0
                    } else if K(3, 0) * x * x + a != K(2, 0) * m * y {
                        1
                    } else if K(3, 0) * x != m * m {
                        2
                    } else {
                        3
                    }
                })
                .collect();
            if v.iter().sum::<i128>() == 3 {
                lines.insert(v);
            }
        }
    }
    let mut basis = vec![vec![0; n]; n];
    for row in &lines {
        insert(&mut basis, row.clone());
    }
    let size = norm(&basis);
    assert_eq!(size, n as i128 + 1);
    let mut classes = BTreeSet::new();
    classes.insert(vec![0; n]);
    for j in 0..n {
        let mut v = vec![0; n];
        v[j] = 1;
        assert!(classes.insert(reduce(&basis, v)));
    }
    cylinders(&basis, &classes);
    translations(&basis, &pts, &field, a);
    let mut bad = 0;
    let mut sign = 0;
    let mut flex = 0;
    let mut ram = 0;
    for row in &lines {
        assert_eq!(reduce(&basis, row.clone()), vec![0; n]);
        if let Some(j) = row.iter().position(|&x| x >= 2) {
            let mut v = row.clone();
            v[j] -= 1;
            let mut broken = basis.clone();
            insert(&mut broken, v);
            assert!(norm(&broken) < size);
            bad += 1;
            if row[j] == 3 {
                flex += 1;
            }
            if pts[j].1 == O {
                ram += 1;
            }
        }
        if let Some(j) = (0..n).find(|&j| row[j] > 0 && pts[j].1 != O) {
            let mut v = row.clone();
            v[j] -= 2;
            let mut broken = basis.clone();
            insert(&mut broken, v);
            assert!(norm(&broken) < size);
            sign += 1;
        }
    }
    println!("a={a:?} b={b:?} points={size} distinct_classes={} lines={} flex={flex} ramification={ram} lost_multiplicity={bad} wrong_sign={sign}",classes.len(),lines.len());
    assert!(bad > ram && ram > 0 && sign > 0);
    (pts, lines)
}
// Independent restrictions of decomposable classes over the split-line quotient.
// The permutation maps source affine indices to the conjugate target.
// The origin is fixed and its coefficient is implicit in each row.
fn pull_check(src: &BTreeSet<Row>, dst: &BTreeSet<Row>, perm: &[usize]) {
    let n = perm.len();
    let zero = vec![0; n];
    let lattice = |lines: &BTreeSet<Row>| {
        let mut m = vec![zero.clone(); n];
        for v in lines {
            insert(&mut m, v.clone());
        }
        m
    };
    let s = lattice(src);
    let t = lattice(dst);
    let pull = |row: &Row, mult| reduce(&s, perm.iter().map(|&j| row[j] * mult).collect());
    let point = |i: usize| (0..n).map(|j| i128::from(i == j)).collect::<Row>();
    let mut changed = 0;
    let mut invisible = 0;
    for (i, &j) in perm.iter().enumerate() {
        let w = point(j);
        let expected = reduce(&s, point(i).iter().map(|t| t * 7).collect());
        assert_eq!(pull(&w, 7), expected);
        let six = reduce(&t, w.iter().map(|x| x * 6).collect());
        assert_eq!(pull(&w, 1) == expected, six == zero);
        if pull(&w, 1) == expected {
            invisible += 1;
        } else {
            changed += 1;
        }
    }
    assert!(changed > 0 && invisible > 0);
    // Translate the two points of each based divisor by every possible
    // offset. Use the split-line lattice for the whole addition table.
    let reps: Vec<Row> = (0..=n).map(|i| reduce(&s, point(i))).collect();
    let index: std::collections::BTreeMap<_, _> = reps
        .iter()
        .cloned()
        .enumerate()
        .map(|(i, r)| (r, i))
        .collect();
    assert_eq!(index.len(), n + 1);
    let mut wrong = 0;
    for i in 0..=n {
        for j in 0..=n {
            let translate = |i: usize| {
                let sum = reps[i].iter().zip(&reps[j]).map(|(a, b)| a + b).collect();
                index[&reduce(&s, sum)]
            };
            let plus = translate(i);
            let minus = translate(n);
            let restrict = |u: usize, v: usize| {
                reduce(
                    &s,
                    point(u).iter().zip(point(v)).map(|(x, y)| x - y).collect(),
                )
            };
            assert_eq!(restrict(plus, minus), reps[i]);
            if restrict(minus, plus) != reps[i] {
                wrong += 1;
            }
        }
    }
    assert!(wrong > 0);

    // Move [P]-[O] to [P+Q]-[Q] with both points off the origin.
    // Thus both axes meet the new divisors properly. A constant factor
    // contributes zero, even if the old representative contained the axis.
    let move_away = |basis: &[Row], idx: usize| {
        for q in 0..n {
            let mut w = point(idx);
            w[q] += 1;
            let shifted = reduce(basis, w);
            if shifted == zero {
                continue;
            }
            let p = (0..n)
                .find(|&u| reduce(basis, point(u)) == shifted)
                .unwrap();
            let mut row = vec![0; n + 1];
            row[p] += 1;
            row[q] -= 1;
            return row;
        }
        panic!("no proper representative");
    };
    for i in 0..n {
        let j = (i + 1) % n;
        let vertical = move_away(&s, i);
        let horizontal = move_away(&t, perm[j]);
        let coeff = |x: usize, y: usize| vertical[x] + horizontal[y];
        let along_x: Row = (0..n).map(|x| coeff(x, n)).collect();
        let along_y: Row = (0..n).map(|y| coeff(n, y)).collect();
        assert_eq!(coeff(n, n), 0);
        assert_eq!(along_x.iter().sum::<i128>(), 0);
        assert_eq!(along_y.iter().sum::<i128>(), 0);
        assert_eq!(reduce(&s, along_x.clone()), reps[i]);
        assert_eq!(reduce(&t, along_y.clone()), reduce(&t, point(perm[j])));
        // Exchange the restrictions, transporting indices between the curves.
        assert_ne!(pull(&along_y, 1), reps[i]);
        let mut wrong_axis = vec![0; n];
        for (x, &y) in perm.iter().enumerate() {
            wrong_axis[y] = along_x[x];
        }
        assert_ne!(reduce(&t, wrong_axis), reduce(&t, point(perm[j])));
    }
    for (i, line) in dst.iter().enumerate() {
        let w = point(i % n);
        let alt: Row = w.iter().zip(line).map(|(x, y)| x + y).collect();
        assert_eq!(reduce(&t, w.clone()), reduce(&t, alt.clone()));
        assert_eq!(pull(&w, 7), pull(&alt, 7));
    }
    println!(
        "restrictions={} changed={} invisible={} representatives={}",
        n,
        changed,
        invisible,
        dst.len()
    );
}
fn check(a: K) -> usize {
    let b = O - I - a;
    let (p, l) = model(a, b);
    let (q, r) = model(a.bar(), b.bar());
    let perm: Vec<usize> = p
        .iter()
        .map(|&(x, y)| q.iter().position(|&t| t == (x.bar(), y.bar())).unwrap())
        .collect();
    assert_ne!(perm, (0..p.len()).collect::<Vec<_>>());
    let image: BTreeSet<Row> = l
        .iter()
        .map(|v| {
            let mut w = vec![0; p.len()];
            for i in 0..p.len() {
                w[perm[i]] = v[i];
            }
            w
        })
        .collect();
    assert_eq!(image, r);
    pull_check(&l, &r, &perm);
    let mut rev = vec![0; perm.len()];
    for (i, &j) in perm.iter().enumerate() {
        rev[j] = i;
    }
    pull_check(&r, &l, &rev);
    assert_ne!(l, r);
    l.iter().filter(|row| row.contains(&3)).count()
}
#[test]
fn divisor_classes() {
    let flex: usize = (0..7).map(|r| check(K(r, 1))).sum();
    assert!(flex > 0);
}

// Lift the local equations through t^7, solving one coefficient at a
// time. Use x-x0 or y as parameter, and w=X/Y at infinity.
type Jet = [K; 8];

fn mul(x: Jet, y: Jet) -> Jet {
    std::array::from_fn(|d| (0..=d).fold(O, |s, i| s + x[i] * y[d - i]))
}
fn order(x: Jet) -> usize {
    x.iter().position(|&c| c != O).unwrap_or(x.len())
}
fn seventh(x: Jet) -> Jet {
    let s = mul(x, x);
    mul(mul(s, s), mul(s, x))
}
fn lift(mut x: Jet, field: &[K], eval: impl Fn(Jet) -> Jet) -> Jet {
    assert_eq!(eval(x)[0], O);
    for i in 1..8 {
        let mut choices = field.iter().copied().filter(|&c| {
            let mut v = x;
            v[i] = c;
            eval(v)[i] == O
        });
        let found = choices.next().unwrap();
        assert!(choices.next().is_none());
        x[i] = found;
    }
    assert_eq!(eval(x), [O; 8]);
    x
}
fn pulled(mut t: Jet) {
    let c = t[0];
    t[0] = O;
    assert_eq!(order(t), 1);
    t[0] = c;
    let mut q = seventh(t);
    assert_eq!(q[0], c.bar());
    q[0] = O;
    assert_eq!(order(q), 7);
    assert_eq!(q[7], I);
}
fn jets(a: K, b: K, pts: &Points, field: &[K]) {
    let mut t = [O; 8];
    t[1] = I;
    let err = |x: Jet, y: Jet| {
        let yy = mul(y, y);
        let xxx = mul(mul(x, x), x);
        std::array::from_fn(|i| yy[i] - xxx[i] - a * x[i] - if i == 0 { b } else { O })
    };
    for &(u, v) in pts {
        let mut x = [O; 8];
        x[0] = u;
        let mut y = [O; 8];
        y[0] = v;
        if v == O {
            y = t;
            x = lift(x, field, |s| err(s, y));
            pulled(y);
        } else {
            x[1] = I;
            y = lift(y, field, |s| err(x, s));
            pulled(x);
        }
        x[0] = O;
        y[0] = O;
        assert_eq!(order(x), if v == O { 2 } else { 1 });
        for &m in field {
            let line = std::array::from_fn(|i| y[i] - m * x[i]);
            let expect = if K(3, 0) * u * u + a != K(2, 0) * m * v {
                1
            } else if K(3, 0) * u != m * m {
                2
            } else {
                3
            };
            assert_eq!(order(line), expect);
        }
    }
    let z = lift([O; 8], field, |z| {
        let cube = mul(mul(t, t), t);
        let wz2 = mul(t, mul(z, z));
        let z3 = mul(z, mul(z, z));
        std::array::from_fn(|i| z[i] - cube[i] - a * wz2[i] - b * z3[i])
    });
    pulled(t);
    assert_eq!(order(z), 3);
    assert_eq!(order(t) + 2, order(z));
    assert_eq!(order(seventh(z)), 8); // all coefficients through degree seven vanish
}
