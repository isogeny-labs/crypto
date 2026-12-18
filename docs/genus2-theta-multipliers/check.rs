//! Finite checks for the endpoint c=p+1. Pure integer arithmetic.
#[cfg(test)]
mod classes;
#[cfg(test)]
mod model;

use std::collections::BTreeSet;

// Multiplication in the basis 1, tau, pi, tau*pi.
type Vec4 = [i64; 4];
fn add(a: Vec4, b: Vec4) -> Vec4 {
    std::array::from_fn(|i| a[i] + b[i])
}
fn times4(n: i64, a: Vec4) -> Vec4 {
    a.map(|x| x * n)
}
fn conj([a, b, c, d]: Vec4) -> Vec4 {
    [a, -b, -c, -d]
}
fn sigma([a, b, c, d]: Vec4) -> Vec4 {
    [a, -b, c, -d]
}
fn mul(a: Vec4, b: Vec4, p: i64) -> Vec4 {
    let mut z = [0; 4];
    for i in 0..4 {
        for j in 0..4 {
            let mut term = a[i] * b[j];
            if i & 2 != 0 && j & 1 != 0 {
                term = -term;
            }
            if i & j & 1 != 0 {
                term *= -3;
            }
            if i & j & 2 != 0 {
                term *= -p;
            }
            z[i ^ j] += term;
        }
    }
    z
}
type Mat = [[Vec4; 2]; 2];
fn product(a: Mat, b: Mat, p: i64) -> Mat {
    std::array::from_fn(|i| {
        std::array::from_fn(|j| add(mul(a[i][0], b[0][j], p), mul(a[i][1], b[1][j], p)))
    })
}
fn star(a: Mat) -> Mat {
    std::array::from_fn(|i| std::array::from_fn(|j| conj(a[j][i])))
}

fn mat(a: i64, b: i64) -> Mat {
    let f = |n| [n, 0, 0, 0];
    [[f(a), f(b)], [f(b), f(a)]]
}
fn adj(m: Mat, p: i64) -> Mat {
    let z = product(product(mat(2, 1), star(m), p), mat(2, -1), p);
    z.map(|r| {
        r.map(|v| {
            v.map(|i| {
                assert_eq!(i % 3, 0);
                i / 3
            })
        })
    })
}
fn integral([x, z, y, w]: Vec4) -> bool {
    x % 3 == 0 && y % 3 == 0 && (x / 3 - z) % 2 == 0 && (y / 3 - w) % 2 == 0 && (z - w) % 3 == 0
}
// Act on a lift from D[3] to D[9] before dividing the matrix by six.
fn act([x, z, y, w]: Vec4, [a, b]: [i64; 2], l: i64) -> [i64; 2] {
    [
        (x + l * y) * a + (z - l * w) * b,
        (x - l * y) * b - 3 * (z + l * w) * a,
    ]
    .map(|v| {
        assert_eq!(v % 3, 0);
        (2 * (v / 3)).rem_euclid(3)
    })
}
fn plane(m: Mat, p: i64) -> Option<i64> {
    let l = (1..9)
        .find(|&i| i % 3 == 1 && (i * i + p) % 9 == 0)
        .unwrap();
    let mut minus = 0;
    for a in 0..3 {
        for b in 0..3 {
            let [u, v] = m.map(|[x, y]| act(add(x, times4(-1, y)), [a, b], l));
            if (u[0] + v[0]) % 3 != 0 || (u[1] + v[1]) % 3 != 0 {
                return None;
            }
            if a == 1 && b == 0 {
                minus = u[1];
            }
        }
    }
    Some(minus)
}
fn lines(m: Mat, p: i64) {
    let l = (1..9)
        .find(|&i| i % 3 == 1 && (i * i + p) % 9 == 0)
        .unwrap();
    let n = plane(m, p).unwrap();
    assert_ne!(n, 0);
    for a in 0..3 {
        for b in 0..3 {
            let [x, y] = m[0];
            assert_eq!(act(add(x, times4(-1, y)), [a, b], l), [0, (n * a) % 3]);
        }
    }
}
fn pryms(p: i64) -> usize {
    let n = p + 1;
    let mut cols = Vec::new();
    let lim = (4 * n).isqrt();
    for x in -lim..=lim {
        for z in -lim..=lim {
            for y in -2..=2 {
                for w in -2..=2 {
                    let u = [3 * x, z, 3 * y, w];
                    if integral(u) && x * x + z * z + p * (y * y + w * w) == 4 * n {
                        cols.push(u);
                    }
                }
            }
        }
    }
    let mut pairs = BTreeSet::new();
    for &u in &cols {
        for &v in &cols {
            let m = [[u, v], [sigma(u), sigma(v)]];
            let gram = product(product(star(m), mat(2, -1), p), m, p);
            if gram != mat(72 * n, -36 * n) || plane(m, p).is_none() {
                continue;
            }
            let rev = adj(m, p);
            assert_eq!(rev.map(|r| r.map(sigma)), product(rev, mat(0, 1), p));
            assert!(rev.iter().flatten().all(|&x| integral(x)));
            assert_eq!(adj(rev, p), m);
            assert_eq!(product(product(star(rev), mat(2, -1), p), rev, p), gram);
            for (f, g) in [(m, rev), (rev, m)] {
                assert_eq!(product(f, g, p), mat(36 * n, 0));
                lines(f, p);
            }
            pairs.insert((u, v));
        }
    }
    let mut predicted = BTreeSet::new();
    for x in [-1, 1] {
        for y in [-1, 1] {
            for z in [-lim, lim].map(|v| v.signum() * (2 * p + 3).isqrt()) {
                if z * z != 2 * p + 3 {
                    continue;
                }
                let w = if z.rem_euclid(3) == 1 { 1 } else { -1 };
                let a = [-6 * x, 0, -6 * y, 0];
                let b = [3 * x, z, 3 * y, w];
                let c = [3 * x, -z, 3 * y, -w];
                predicted.extend([(a, b), (b, c), (c, a)]);
            }
        }
    }
    assert_eq!(pairs, predicted);
    pairs.len()
}

// Regular representation of the ordinary order. S²=3, theta²=S theta-(R+3)/4.
fn s([a, b, c, d]: Vec4) -> Vec4 {
    [3 * b, a, 3 * d, c]
}
fn prod([i, j, k, l]: Vec4, x: Vec4, r: i64) -> Vec4 {
    let [a, b, c, d] = x;
    let h = (r + 3) / 4;
    let t = [-h * c, -h * d, a + 3 * d, b + c];
    add(
        add(times4(i, x), times4(j, s(x))),
        add(times4(k, t), times4(l, s(t))),
    )
}
fn red(x: Vec4) -> Vec4 {
    x.map(|t| t.rem_euclid(3))
}
fn ordinary(p: i64, r: i64, m: i64, e: i64) -> (usize, usize) {
    let f = [0, (1 - m) / 2, m, 0];
    let frob = |x| red(prod(f, x, r));
    let all: Vec<Vec4> = (0..81)
        .map(|mut n| {
            std::array::from_fn(|_| {
                let t = n % 3;
                n /= 3;
                t
            })
        })
        .collect();
    let line: Vec<_> = all
        .iter()
        .copied()
        .filter(|&x| frob(x) == red(times4(-e, x)))
        .collect();
    let w: BTreeSet<_> = all
        .iter()
        .map(|&x| red(add(frob(x), times4(e, x))))
        .collect();
    assert_eq!((w.len(), line.len()), (27, 3));
    let mut count = (0, 0);
    let bound = 12 * (p + 1);
    let u = bound.isqrt();
    let v = (bound / 3).isqrt();
    let cl = (bound / r).isqrt();
    let dl = (bound / (3 * r)).isqrt();
    for c in -cl..=cl {
        for d in -dl..=dl {
            let al = (u + 3 * d.abs()) / 2;
            let bl = (v + c.abs()) / 2;
            for a in -al..=al {
                for b in -bl..=bl {
                    let t = [a, b, c, d];
                    if prod(t, [a + 3 * d, b + c, -c, -d], r) != [3 * (p + 1), 0, 0, 0] {
                        continue;
                    }
                    assert!(t.iter().all(|i| i % 2 == 0));
                    let act = |x| red(prod(t, x, r));
                    let ok = w.iter().all(|&x| line.contains(&act(x)));
                    let rho = e * m;
                    assert_eq!(ok, (a + rho * c) % 3 == 0 && (b - c + rho * d) % 3 == 0);
                    if !ok {
                        continue;
                    }
                    count.0 += 1;
                    let nonzero = line.iter().any(|&x| act(x) != [0; 4]);
                    assert_eq!(nonzero, (a - rho * c) % 3 != 0);
                    if nonzero {
                        assert!(4 * r <= 3 * (p + 1));
                        count.1 += 1;
                    }
                }
            }
        }
    }
    count
}
fn orders(q: i64) -> Vec<(i64, i64)> {
    let n = 4 * q - 3;
    (1..=n.isqrt())
        .step_by(2)
        .filter(|&m| n % (m * m) == 0)
        .map(|m| (n / (m * m), m))
        .collect()
}
fn check() {
    let (mut primes, mut pairs, mut inputs, mut nums, mut live) = (0, 0, 0, 0, 0);
    for p in (11..500i64).step_by(12) {
        if (2..=p.isqrt()).any(|i| p % i == 0) {
            continue;
        }
        primes += 1;
        let nb = pryms(p);
        if nb != 0 {
            println!("p={p} ordered pairs per direction={nb}");
        }
        pairs += nb;
        for q in [p, p * p * p] {
            if q < 17 {
                continue;
            }
            for (r, m) in orders(q) {
                inputs += 1;
                let k = ordinary(p, r, m, 1);
                assert_eq!(k, ordinary(p, r, m, -1));
                nums += k.0;
                if nb > 0 {
                    live += k.1;
                }
            }
        }
    }
    println!("primes={primes} ordered pairs={pairs} order cases={inputs} descending numerators={nums} matching nonzero line={live} (per direction)");
    assert_eq!(live, 0);
}
fn control() {
    for (p, r) in [(23, 17), (59, 41)] {
        let out = ordinary(p, r, 1, 1);
        assert_eq!(out, ordinary(p, r, 1, -1));
        assert!(out.1 > 0);
        println!("synthetic p={p} R={r} nonzero line={} per direction", out.1);
    }
}
fn at_2963() {
    let p = 2963;
    assert!((2..=54).all(|i| p % i != 0));
    assert_eq!(2 * p + 3, 77 * 77);
    assert_eq!(orders(p), [(11849, 1), (41, 17)]);
    assert_eq!(pryms(p), 24);
    for (r, m) in orders(p) {
        for e in [-1, 1] {
            assert_eq!(ordinary(p, r, m, e), (0, 0));
        }
    }
    let mut count = 0;
    for x in 0..169 {
        for y in 0..169 {
            if (x * x - 7 * y * y) % 13 == 0 {
                assert_eq!((x * x - 7 * y * y) % 169, 0);
                count += 1;
            }
        }
    }
    assert_eq!(count, 169);
    println!("p=2963 q=p ordered pairs=24 orders=2 descending numerators=0 per direction");
}
#[test]
fn retained_prime() {
    at_2963();
}

// Independent positive witness. Work in the regular basis on A[9].
const FIELD: i64 = 1_638_609_503;
const ORDER: i64 = 133_764_041;
fn mod9(v: Vec4) -> Vec4 {
    v.map(|x| x.rem_euclid(9))
}
fn component([a, b, c, d]: Vec4, e: i64) -> [i64; 2] {
    // Evaluate theta=(S+J)/2 on the J=-4e summand modulo nine.
    [
        (a + 5 * (3 * d - 4 * e * c)).rem_euclid(9),
        (b + 5 * (c - 4 * e * d)).rem_euclid(9),
    ]
}
fn coords(w: Vec4, e: i64) -> Option<[i64; 2]> {
    if w.iter().any(|i| i % 3 != 0) {
        return None;
    }
    let [a, _] = component(w, e);
    let [b, c] = component(w, -e);
    if b != 0 {
        return None;
    }
    Some([c / 3, a / 3])
}
// Test the construction in the regular order, before changing basis.
fn projected_basis(all: &[Vec4], e: i64, f: Vec4, num: Vec4) {
    let lam = [0, 0, 0, 1];
    let j = [0, -1, 2, 0];
    assert_eq!(add(prod(f, f, ORDER), [FIELD + 9, 0, 0, 0]), times4(7, lam));
    assert_eq!(add(add(times4(2, f), [0, 5, 0, 0]), times4(-4, s(lam))), j);
    assert_eq!(prod(j, j, ORDER), [-ORDER, 0, 0, 0]);
    let third = |x| mod9(times4(3, x));
    let choose = |sign: i64| {
        let mut count = std::collections::BTreeMap::new();
        for &x in all {
            let base = third(x);
            if component(base, sign) != [3, 0] || component(base, -sign) != [0, 0] {
                continue;
            }
            // The sign in component is the negative of the reduced J eigenvalue.
            let y = mod9(add(times4(-4, x), times4(sign, prod(j, x, ORDER))));
            assert_eq!(third(y), base);
            assert_eq!(mod9(prod(j, y, ORDER)), mod9(times4(-4 * sign, y)));
            *count.entry(y).or_insert(0) += 1;
        }
        assert_eq!(count.len(), 9);
        assert!(count.values().all(|&n| n == 9));
        *count.keys().next().unwrap()
    };
    let a = choose(e);
    let b = choose(-e);
    let read = |[i, k, l, m]: Vec4| {
        mod9(add(
            add(times4(i, a), times4(k, s(a))),
            add(times4(l, b), times4(m, s(b))),
        ))
    };
    let mut seen = BTreeSet::new();
    for &[i, k, l, m] in all {
        let x = read([i, k, l, m]);
        assert!(seen.insert(x));
        assert_eq!(mod9(s(x)), read([3 * k, i, 3 * m, l]));
        for sign in [-1, 1] {
            assert_eq!(
                mod9(times4(sign, prod(num, x, ORDER))),
                read([0, 0, 5 * sign * l, 5 * sign * m])
            );
        }
    }
    assert_eq!(seen.len(), 6561);
}

fn witness() {
    let p = FIELD;
    let r = ORDER;
    for n in [p, 17, 1873, 4201] {
        assert!((2..=n.isqrt()).all(|i| n % i != 0));
    }
    assert_eq!(p % 12, 11);
    assert_eq!(r, 17 * 1873 * 4201);
    assert_eq!(4 * p - 3, 49 * r);
    assert_eq!(orders(p), [(4 * p - 3, 1), (r, 7)]);
    assert_eq!(57247i64.pow(2), 2 * p + 3);
    let block = [
        [[-6, 0, -6, 0], [3, 57247, 3, 1]],
        [[-6, 0, -6, 0], [3, -57247, 3, -1]],
    ];
    let dual = adj(block, p);
    let t = [52684, 4, -8, 0];
    let dual_t = [52684, -4, 8, 0];
    assert_eq!(prod(t, dual_t, r), [3 * (p + 1), 0, 0, 0]);
    let f = [0, -3, 7, 0];
    assert_eq!(add(prod(f, f, r), [p, 0, 0, 0]), s(f));
    let all: Vec<Vec4> = (0..6561)
        .map(|mut n| {
            std::array::from_fn(|_| {
                let i = n % 9;
                n /= 9;
                i
            })
        })
        .collect();
    let v: Vec<_> = all
        .iter()
        .copied()
        .filter(|x| x.iter().all(|i| i % 3 == 0))
        .collect();
    let split: BTreeSet<_> = all
        .iter()
        .map(|&x| (component(x, -1), component(x, 1)))
        .collect();
    assert_eq!(split.len(), all.len());
    for (e, pr, op, num) in [(-1i64, block, dual, t), (1, dual, block, dual_t)] {
        projected_basis(&all, e, f, num);
        assert!(pr.iter().flatten().all(|&u| integral(u)));
        let swapped = if e == -1 {
            product(mat(0, 1), pr, p)
        } else {
            product(pr, mat(0, 1), p)
        };
        assert_eq!(swapped, pr.map(|row| row.map(sigma)));
        assert_eq!(
            product(product(star(pr), mat(2, -1), p), pr, p),
            mat(72 * (p + 1), -36 * (p + 1))
        );
        assert_eq!(product(pr, op, p), mat(36 * (p + 1), 0));
        lines(pr, p);
        assert_eq!(plane(pr, p), Some((-e).rem_euclid(3)));
        let w: BTreeSet<_> = v
            .iter()
            .map(|&x| mod9(add(prod(f, x, r), times4(e, x))))
            .collect();
        let ht: BTreeSet<_> = v
            .iter()
            .copied()
            .filter(|&x| mod9(prod(f, x, r)) == mod9(times4(-e, x)))
            .collect();
        assert_eq!((w.len(), ht.len()), (27, 3));
        // Work in the regular basis. Reduce each triple lift to the least
        // element of its W coset, without choosing J eigencoordinates.
        let class = |x| w.iter().map(|&u| mod9(add(x, u))).min().unwrap();
        let normalized = |x| mod9(times4(-e, prod(f, x, r)));
        // Synthetic rotation in the regular basis. Conjugation here
        // negates S and theta. Thus tau = S * conjugation squares to -3.
        let rot = |x: Vec4| {
            let [a, b, c, d] = x;
            let tau = s([a, -b, -c, d]);
            mod9(times4(5, add(tau, times4(-1, x))))
        };
        let diff = |x| mod9(add(rot(x), times4(-1, x)));
        let bar = |x| mod9(add(rot(rot(x)), times4(-1, x)));
        let mut fixed = 0;
        for &x in &all {
            let m = mod9(times4(3, x));
            assert_eq!(rot(rot(rot(x))), x);
            assert_eq!(bar(diff(x)), m);
            assert_eq!(diff(bar(x)), m);
            assert_eq!(normalized(rot(x)), rot(rot(normalized(x))));
            assert_eq!(w.contains(&diff(x)), ht.contains(&m));
            if ht.contains(&m) {
                fixed += 1;
            }
        }
        assert_eq!(fixed, 243);
        for &m in &ht {
            let mut transitions = BTreeSet::new();
            let mut count = 0;
            for &x in &all {
                if mod9(times4(3, x)) != m {
                    continue;
                }
                count += 1;
                let a = class(x);
                let b = class(normalized(x));
                assert_eq!(mod9(times4(3, b)), m);
                assert_eq!(a == b, m == [0; 4]);
                if m != [0; 4] {
                    assert_ne!(class(times4(-1, x)), a);
                    assert_ne!(class(times4(-1, x)), b);
                    assert_ne!(class(times4(-1, x)), class(normalized(b)));
                }
                assert_eq!(class(normalized(a)), b);
                assert_eq!(class(normalized(normalized(b))), a);
                transitions.insert((a, b));
            }
            assert_eq!((count, transitions.len()), (81, 3));
        }
        assert!(w.iter().all(|&x| ht.contains(&mod9(prod(num, x, r)))));
        let mut lifts = 0;
        let mut action = BTreeSet::new();
        for &x in &all {
            let sx = mod9(s(x));
            assert_eq!(w.contains(&sx), coords(sx, e).is_some());
            if !w.contains(&sx) {
                continue;
            }
            let input = coords(sx, e).unwrap();
            let output = coords(mod9(prod(num, x, r)), -e).unwrap();
            assert_eq!(output, [0, (-input[0]).rem_euclid(3)]);
            action.insert((input, output));
            lifts += 1;
        }
        assert_eq!((lifts, action.len()), (243, 9));
        let mut graphs = 0;
        for v in [-1, 1] {
            for u in [-1, 1] {
                for a in [-1, 1] {
                    for b in [-1, 1] {
                        let mut signs = vec![];
                        for sign in [-1, 1] {
                            if action.iter().all(|&([x, y], [h, k])| {
                                let left =
                                    [(sign * a * h).rem_euclid(3), (sign * b * k).rem_euclid(3)];
                                let [i, j] = pr[0];
                                act(
                                    add(i, times4(-1, j)),
                                    [(v * x).rem_euclid(3), (u * y).rem_euclid(3)],
                                    7,
                                ) == left
                            }) {
                                signs.push(sign);
                            }
                        }
                        assert_eq!(signs, [e * v * b]);
                        if v * u == -a * b {
                            assert_eq!(signs, [-e * a * u]);
                        }
                        graphs += 1;
                    }
                }
            }
        }
        println!(
            "witness p={p} source={e} lifts={lifts} intersection={} graphs={graphs} multiplier={}",
            action.len(),
            p + 1
        );
    }
}
#[test]
fn positive_witness() {
    witness();
}

fn main() {
    witness();
    at_2963();
    check();
    control();
}

// Evaluate Abel maps in the free degree-zero lattice with a moving
// origin. All nine point differences with that origin span the lattice.
#[test]
fn abel_origins() {
    type Vec9 = [i64; 9];
    fn unit(i: usize) -> Vec9 {
        std::array::from_fn(|j| i64::from(i == j))
    }
    fn diff(a: Vec9, b: Vec9) -> Vec9 {
        std::array::from_fn(|i| a[i] - b[i])
    }
    for d in [1usize, 2] {
        for n in 0..27 {
            let offset = [n % 3, n / 3 % 3, n / 9];
            let image = |i: usize| (i + 1) % 3 + 3 * ((offset[i % 3] + d * (i / 3)) % 3);
            let act = |x: Vec9| {
                let mut out = [0; 9];
                for (i, v) in x.into_iter().enumerate() {
                    out[image(i)] += v;
                }
                out
            };
            for origin in 0..9 {
                let abel = |i| diff(unit(i), unit(origin));
                let correction = abel(image(origin));
                assert_ne!(correction, [0; 9]);
                let mut wrong = 0;
                for i in 0..9 {
                    assert_eq!(diff(abel(image(i)), act(abel(i))), correction);
                    for j in 0..9 {
                        let expected = act(diff(abel(i), abel(j)));
                        assert_eq!(diff(abel(image(i)), abel(image(j))), expected);
                        // Misidentify one sheet's origin with its neighbour.
                        let bad = |t: usize| {
                            diff(unit(image(t)), unit((origin + usize::from(t >= 6)) % 9))
                        };
                        wrong += usize::from(diff(bad(i), bad(j)) != expected);
                    }
                }
                assert_eq!(wrong, 36);
            }
            // Forgetting the sheet commutes with the base permutation,
            // even for signed coefficients and nonconstant offsets.
            let push = |x: Vec9| [0, 1, 2].map(|i| x[i] + x[i + 3] + x[i + 6]);
            let x = [-5, 2, 1, 0, 7, -2, 3, -4, -2];
            let [a, b, c] = push(x);
            assert_eq!(a + b + c, 0);
            assert_eq!(push(act(x)), [c, a, b]);
        }
    }
}

// Compare a point permutation with the sum of cyclic translates of the
// first sheet. The three base points can have unrelated offsets.
#[test]
fn signed_sheets() {
    type Row = [i64; 3];
    type Div = [Row; 3];
    fn rotate([a, b, c]: Div) -> Div {
        [b, c, a]
    }
    fn sum(a: Div, b: Div) -> Div {
        std::array::from_fn(|j| std::array::from_fn(|i| a[j][i] + b[j][i]))
    }
    fn total(x: Div) -> i64 {
        x.into_iter().flatten().sum()
    }
    for d in [1usize, 2] {
        for off in 0usize..27 {
            let offsets = [off % 3, off / 3 % 3, off / 9];
            let direct = |x: Div| {
                let mut out = [[0; 3]; 3];
                for (j, row) in x.into_iter().enumerate() {
                    for (i, v) in row.into_iter().enumerate() {
                        out[(offsets[i] + d * j) % 3][(i + 1) % 3] += v;
                    }
                }
                out
            };
            let first = |a| direct([a, [0; 3], [0; 3]]);
            let transport = |[a, b, c]: Div| {
                let (b, c) = if d == 1 { (c, b) } else { (b, c) };
                sum(first(a), sum(rotate(first(b)), rotate(rotate(first(c)))))
            };
            let mut images = BTreeSet::new();
            for j in 0..9 {
                let mut x = [[0; 3]; 3];
                x[j / 3][j % 3] = 1;
                let y = transport(x);
                images.insert(y);
                assert_eq!(y, direct(x));
                assert_eq!(total(y), 1);
                let (right, wrong) = (rotate(y), rotate(rotate(y)));
                let target = transport(rotate(x));
                assert_eq!(target, if d == 1 { right } else { wrong });
                assert_ne!(target, if d == 1 { wrong } else { right });
            }
            assert_eq!(images.len(), 9);
            let diag = [[-3, 1, 2]; 3];
            let y = transport(diag);
            assert_eq!(y, [[2, -3, 1]; 3]);
            assert_eq!(total(y), 0);
        }
    }
}

#[cfg(test)]
mod constants_121 {
    pub(super) type C = [i64; 2];
    pub(super) fn mul([a, b]: C, [x, y]: C) -> C {
        [
            (a * x - b * y).rem_euclid(11),
            (a * y + b * x).rem_euclid(11),
        ]
    }
    pub(super) fn pow(x: C, n: usize) -> C {
        (0..n).fold([1, 0], |a, _| mul(a, x))
    }
}

// Two actions on the projective line over F_121. The cubic deck
// generator multiplies by a primitive cube root. Inversion after
// Frobenius reverses its sign once more. Zero and infinity test orders,
// including at the two ramified points of the toy map X -> X^3.
#[test]
fn local_orders() {
    use constants_121::{mul, pow, C};
    const ZERO: C = [0, 0];
    const ONE: C = [1, 0];
    type Poly = Vec<C>; // Low degree first.
    fn add(x: C, y: C) -> C {
        [(x[0] + y[0]).rem_euclid(11), (x[1] + y[1]).rem_euclid(11)]
    }
    fn linear(f: &[C], x: C) -> Poly {
        let mut out = vec![ZERO; f.len() + 1];
        for (i, &a) in f.iter().enumerate() {
            out[i + 1] = a;
            out[i] = add(out[i], mul(a, [-x[0], -x[1]]));
        }
        out
    }
    fn order(f: &[C], x: Option<C>) -> i64 {
        let deg = f.iter().rposition(|&v| v != ZERO).unwrap();
        let Some(t) = x else {
            return -(deg as i64);
        };
        // Repeated synthetic division, independent of the input factors.
        let mut a = f[..=deg].to_vec();
        let mut n = 0;
        while a.len() > 1 {
            let mut b = a.pop().unwrap();
            for v in a.iter_mut().rev() {
                let next = add(*v, mul(b, t));
                *v = b;
                b = next;
            }
            if b != ZERO {
                break;
            }
            n += 1;
        }
        n
    }
    fn image(x: Option<C>, invert: bool) -> Option<C> {
        match (x, invert) {
            (x, false) => x.map(|v| pow(v, 11)),
            (None, true) => Some(ZERO),
            (Some(ZERO), true) => None,
            (Some(v), true) => Some(pow(v, 109)), // -11 mod 120
        }
    }
    fn transform(f: &[C], invert: bool) -> Poly {
        let mut y: Poly = f.iter().map(|&a| [a[0], (-a[1]).rem_euclid(11)]).collect();
        if invert {
            y.resize(4, ZERO); // Clear X^3 in both numerator and denominator.
            y.reverse();
        }
        y
    }
    let field: Vec<C> = (0..121).map(|n| [n / 11, n % 11]).collect();
    let zeta = *field
        .iter()
        .find(|&&t| t != ONE && pow(t, 3) == ONE)
        .unwrap();
    let points: Vec<_> = field.iter().copied().map(Some).chain([None]).collect();
    for invert in [false, true] {
        let char = if invert { zeta } else { mul(zeta, zeta) };
        for &t in &points {
            assert_eq!(
                image(t.map(|v| mul(zeta, v)), invert),
                image(t, invert).map(|v| mul(char, v))
            );
        }
        // For either primitive root z, points move by z and functions by X/z.
        let z = char;
        let inv = mul(z, z);
        let substitute = |f: &[C]| -> Poly {
            f.iter()
                .enumerate()
                .map(|(k, &c)| mul(c, pow(inv, k)))
                .collect()
        };
        let mut reversed = 0;
        let mut wrong = 0;
        for &a in &field {
            let b = add(a, ONE);
            let c = add(b, ONE);
            let num = linear(&linear(&linear(&[ONE], a), a), b);
            let den = linear(&linear(&[ONE], c), b);
            let top = transform(&num, invert);
            let bot = transform(&den, invert);
            let (sn, sd) = (substitute(&num), substitute(&den));
            let mut degree = 0;
            for &x in &points {
                let v = order(&num, x) - order(&den, x);
                let expected =
                    2 * i64::from(x == Some(a)) - i64::from(x == Some(c)) - i64::from(x.is_none());
                assert_eq!(v, expected);
                degree += v;
                let deck = |u| {
                    let y = x.map(|t| mul(u, t));
                    order(&sn, y) - order(&sd, y)
                };
                assert_eq!(deck(z), expected);
                reversed += usize::from(deck(inv) != expected);
                let at = |y| order(&top, y) - order(&bot, y);
                assert_eq!(at(image(x, invert)), v);
                wrong += usize::from(at(image(x, !invert)) != v);
            }
            assert_eq!(degree, 0);
        }
        assert_eq!(wrong, 708);
        assert_eq!(reversed, 478);
    }
    // Substitution X -> X² preserves regularity at zero and infinity
    // but its pullback has only even orders there.
    for n in 0..=4 {
        let mut t = vec![ZERO; n + 1];
        t[n] = ONE;
        let mut square = vec![ZERO; 2 * n + 1];
        square[2 * n] = ONE;
        for x in [Some(ZERO), None] {
            let (a, b) = (order(&t, x), order(&square, x));
            assert_eq!(a >= 0, b >= 0);
            assert_eq!(2 * a, b);
            assert_eq!(a == b, n == 0);
        }
    }
}

// Character descent on three geometric sheets. Use F_11[i], i² = -1,
// for the constants. The action raises values to the 11th power and
// either preserves or reverses the sheet labels.
#[test]
fn pullback_characters() {
    use constants_121::{mul, pow, C};
    fn fixed([a, b, c]: [C; 3]) -> bool {
        a == b && b == c
    }
    let units: Vec<C> = (1..121).map(|n| [n / 11, n % 11]).collect();
    // Principal divisors of polynomials aX+b are unchanged by nonzero
    // scalar factors. Compare all 122 classes after coefficient Frobenius.
    let mut reps = vec![[[0, 0], [1, 0]]];
    reps.extend((0..121).map(|i| [[1, 0], [i / 11, i % 11]]));
    let mut images = BTreeSet::new();
    let mut count = 0;
    for f in reps {
        let image = f.map(|x| pow(x, 11));
        assert!(images.insert(image));
        for &c in &units {
            let transformed = f.map(|x| pow(mul(c, x), 11));
            let ratio = if image[0] == [0, 0] {
                transformed[1]
            } else {
                transformed[0]
            };
            assert_eq!(transformed, image.map(|x| mul(ratio, x)));
            assert_eq!(pow(ratio, 11), c);
            count += 1;
        }
    }
    assert_eq!((images.len(), count), (122, 14640));
    let roots: Vec<_> = units
        .iter()
        .copied()
        .filter(|&c| pow(c, 3) == [1, 0])
        .collect();
    assert_eq!(roots.len(), 3);
    for d in [1usize, 2] {
        let mut bad = 0;
        for &c in &roots {
            for &x in &units {
                let u = [x, mul(c, x), mul(pow(c, 2), x)];
                let v = [0, 1, 2].map(|j| pow(u[(d * j) % 3], 11));
                let product = |e| [0, 1, 2].map(|j| mul(pow(u[j], e), v[j]));
                assert!(fixed(product(d)));
                assert_eq!(fixed(product(3 - d)), c == [1, 0]);
                bad += usize::from(!fixed(product(3 - d)));
            }
        }
        assert_eq!(bad, 240);
    }
}

// Build the image independently by evaluating F - d on every vector.
// The opposite character should select a different 27-element plane.
#[test]
fn ordinary_projection() {
    let red = |x: Vec4| x.map(|a| a.rem_euclid(3));
    let points: Vec<_> = (0..81)
        .map(|n| [n % 3, n / 3 % 3, n / 9 % 3, n / 27])
        .collect();
    for d in [-1, 1] {
        let f = |[i, j, l, k]: Vec4| red([-d * i, -d * j + 2 * i, d * l, d * k + 2 * l]);
        let image: BTreeSet<_> = points
            .iter()
            .map(|&x| red(add(f(x), times4(-d, x))))
            .collect();
        let selected = |sign| -> BTreeSet<_> {
            points
                .iter()
                .copied()
                .filter(|&x| {
                    let y = red(add(f(f(x)), times4(-1, x)));
                    f(y) == red(times4(sign, y))
                })
                .collect()
        };
        assert_eq!(image.len(), 27);
        assert_eq!(image, selected(-d));
        assert_eq!(selected(d).len(), 27);
        assert_eq!(image.intersection(&selected(d)).count(), 9);
    }
}

// On F_3[lambda]/lambda², pi = 1 + lambda. Compute the two
// generalized eigenspaces directly from F³, independently of mix.
#[test]
fn ordinary_orbits() {
    fn red(x: Vec4) -> Vec4 {
        x.map(|v| v.rem_euclid(3))
    }
    fn f([a, b, c, d]: Vec4) -> Vec4 {
        red([c, c + d, a, b])
    }
    fn s([a, _, c, _]: Vec4) -> Vec4 {
        [0, c, 0, a]
    }
    fn point(n: i64) -> Vec4 {
        [n % 3, n / 3 % 3, n / 9 % 3, n / 27]
    }
    for axis in [0, 1] {
        let proj = |v: Vec4| std::array::from_fn(|i| if i / 2 == axis { v[i] } else { 0 });
        let moved = |x| f(f(x)) != x;
        for q in (0..81).map(point).filter(|&x| moved(x)) {
            assert!(moved(proj(q)) || moved(proj(f(q))));
        }
        let mut valid = 0;
        let mut fixed = 0;
        for x in (0..81).map(point).filter(|&x| proj(x) == x) {
            let gen = |d: i64| red(add(x, times4(-d, f(f(f(x))))));
            let chart = |d: i64, [i, j, l, k]: Vec4| {
                let u = gen(d);
                let v = gen(-d);
                red(add(
                    add(times4(i, u), times4(j, s(u))),
                    add(times4(l, v), times4(k, s(v))),
                ))
            };
            for d in [-1, 1] {
                let mut seen = BTreeSet::new();
                let mut no_swap = 0;
                for z @ [i, j, l, k] in (0..81).map(point) {
                    let y = chart(d, z);
                    seen.insert(y);
                    let next = red([-d * i, -d * j + 2 * i, d * l, d * k + 2 * l]);
                    assert_eq!(f(y), chart(d, next));
                    assert_eq!(y, chart(-d, [l, k, i, j]));
                    no_swap += usize::from(y == chart(-d, z));
                }
                if moved(x) {
                    assert_eq!(seen.len(), 81);
                    assert_eq!(no_swap, 9);
                    valid += 1;
                } else {
                    assert_eq!(seen.len(), if x == [0; 4] { 1 } else { 9 });
                    fixed += 1;
                }
            }
        }
        assert_eq!((valid, fixed), (12, 6));
    }
}

// Independent regular representations of the conjugate factors, with
// F(x,y)=(πy,x) and V(x,y)=(py,π̄x/p). Test both ordinary projectors.
#[test]
fn conjugate_axes() {
    type Point = [i128; 4];
    let p = i128::from(FIELD);
    let d = 401292123;
    let norm = 100323033;
    for n in [2i128, 3, 7, 9, 49, 343] {
        let inv = (1..n).find(|i| (i * p) % n == 1).unwrap();
        let red = |x: Point| x.map(|v| v.rem_euclid(n));
        let add = |x: Point, y: Point| red(std::array::from_fn(|i| x[i] + y[i]));
        let mul = |a: i128, x: Point| red(x.map(|v| v * a));
        let sub = |x, y| add(x, mul(-1, y));
        let lam = |[x, y, z, w]: Point| red([-norm * y, x + 3 * y, -norm * w, z + 3 * w]);
        let bar = |x| sub(mul(3, x), lam(x));
        let pi = |x| sub(mul(7, lam(x)), mul(p + 9, x));
        let f = |x: Point| [pi(x)[2], pi(x)[3], x[0], x[1]];
        let v = |x: Point| {
            let y = mul(inv, sub(mul(3 - 2 * p, x), pi(x)));
            red([p * x[2], p * x[3], y[0], y[1]])
        };
        let s = |x| add(f(x), v(x));
        let h = |x| add(mul(2, x), s(x));
        let delta = |x| sub(f(f(x)), v(v(x)));
        let pairing = |x: Point, y: Point| {
            (x[0] * y[1] - x[1] * y[0] + p * (x[2] * y[3] - x[3] * y[2])).rem_euclid(n)
        };
        let theta = |x, y| pairing(x, h(y));
        let basis: [Point; 4] =
            std::array::from_fn(|i| std::array::from_fn(|j| i128::from(i == j)));
        for axis in [0, 1] {
            let proj = |x: Point| std::array::from_fn(|i| if i / 2 == axis { x[i] } else { 0 });
            let mut wrong = false;
            for x in basis {
                assert_eq!(f(f(x)), pi(x));
                assert_eq!(v(f(x)), mul(p, x));
                assert_eq!(f(v(x)), mul(p, x));
                assert_eq!(s(s(x)), mul(3, x));
                assert_eq!(sub(mul(2, h(x)), s(h(x))), x);
                assert_eq!(proj(f(x)), sub(f(x), f(proj(x))));
                for y in basis {
                    assert_eq!(pairing(proj(x), y), pairing(x, proj(y)));
                    wrong |= theta(proj(x), y) != theta(x, proj(y));
                    assert_eq!(theta(f(x), y), theta(x, v(y)));
                    assert_eq!(theta(lam(x), y), theta(x, bar(y)));
                }
            }
            assert!(wrong);
            for b in -7..=7 {
                let a = 5;
                let u = |x| proj(add(mul(a, x), mul(b, lam(x))));
                let w = |x| proj(add(mul(a, x), mul(b, bar(x))));
                let t = 2 * a + 3 * b;
                let trace = 7 * (3 * a + (9 - 2 * norm) * b) - (p + 9) * t;
                let residue = (3 - 2 * p) * t - 2 * trace;
                assert_eq!(residue, 7 * d * b);
                let coeff = (0..49).find(|j| (j * residue - 7) % 49 == 0);
                assert_eq!(coeff.is_some(), b % 7 != 0);
                for x in basis {
                    assert_eq!(add(u(x), w(x)), mul(t, proj(x)));
                    assert_eq!(add(u(f(f(x))), w(v(v(x)))), mul(trace, proj(x)));
                    for y in basis {
                        assert_eq!(pairing(u(x), y), pairing(x, w(y)));
                    }
                    let Some(j) = coeff else { continue };
                    let k = (7 - j * residue) / 49;
                    let g = |y| add(mul(j * d, sub(u(y), w(y))), mul(k, proj(delta(y))));
                    assert_eq!(mul(7, g(x)), proj(delta(x)));
                    let root = add(
                        sub(g(x), f(g(v(x)))),
                        mul((p + 1) / 7, sub(delta(x), proj(delta(x)))),
                    );
                    // Compare the actual value even when seven is not invertible.
                    assert_eq!(root, sub(mul(2, lam(x)), mul(3, x)));
                    let out = sub(add(mul(4, root), mul(12, x)), add(f(f(x)), mul(p + 9, x)));
                    assert_eq!(out, lam(x));
                }
            }
        }
    }
}

// Reduce a+bλ modulo d and test integrality directly by trace and norm.
// On the representative square the only possible integral traces are 0..4.
#[test]
fn ordinary_conductor() {
    let norm = |a: i64, b: i64| a * a + 3 * a * b + 100323033 * b * b;
    assert_eq!(norm(-FIELD - 9, 7), FIELD * FIELD);
    for d in (1..=49).chain([1873, 4201]) {
        let mut good = Vec::new();
        for b in 0..d {
            for t in 0..5 {
                let twice = d * t - 3 * b;
                if (0..2 * d).contains(&twice) && twice % 2 == 0 {
                    let a = twice / 2;
                    if norm(a, b) % (d * d) == 0 {
                        good.push((a, b));
                    }
                }
            }
        }
        assert_eq!(good, vec![(0, 0)]);
    }
    // Subgroups in the quotient by the Frobenius order.
    let closed: Vec<_> = (1..128i32)
        .filter(|&mask| {
            let contains = |i: i32| mask & (1 << i) != 0;
            contains(0)
                && (0..7)
                    .all(|i| (0..7).all(|j| !contains(i) || !contains(j) || contains((i + j) % 7)))
        })
        .collect();
    assert_eq!(closed, vec![1, 127]);
}

#[test]
fn actual_orders() {
    check();
}
#[test]
fn positive_controls() {
    control();
}

// Synthetic three-torsion diagram. The first six coordinates of the
// codomain are three copies of the plane, cycled by the deck group.
// Reflection negates and exchanges the last two copies. The last two
// scalars record the complementary ordinary coordinates.
#[test]
fn cover_diagram() {
    type Point = [i64; 8];
    fn reduce(p: Point) -> Point {
        p.map(|x| x.rem_euclid(3))
    }
    // Input (k,i,j,l,b,c) with b,c plane vectors. The ordinary pullback
    // repeats (k,i) and sends (j,l) to (3j,l). The Prym columns are the
    // two cyclic translates of (0,z,-z).
    fn theta_z([k, i, j, l, x, y, u, v]: Point) -> Point {
        [k - x + u, i - y + v, k - u, i - v, k + x, i + y, 3 * j, l]
    }
    fn adjoint_z([a, b, c, d, f, g, h, t]: Point) -> Point {
        [a + c + f, b + d + g, h, 3 * t, f - a, g - b, a - c, b - d]
    }
    fn back_z(z: Point) -> Point {
        let [k, i, j, l, x, y, u, v] = adjoint_z(z);
        [k, i, j, l, 2 * x + u, 2 * y + v, x + 2 * u, y + 2 * v]
    }
    // The ordinary coordinate order is (k,i,j,l). S sends i to j
    // and l to k. Its square is three on the integral lattice.
    fn chart_z([k, i, j, l, x, y, u, v]: Point) -> Point {
        theta_z([l, 3 * j, i, 3 * k, 6 * x, 6 * y, 6 * u, 6 * v])
    }
    fn return_z(z: Point) -> Point {
        let [k, i, j, l, x, y, u, v] = back_z(z);
        [2 * l, 6 * j, 2 * i, 6 * k, x, y, u, v]
    }
    let mut exact = false;
    for i in 0..8 {
        let axis = std::array::from_fn(|j| i64::from(i == j));
        let multiple = axis.map(|x| 18 * x);
        let lift = return_z(axis);
        assert_eq!(chart_z(lift), multiple);
        assert_eq!(return_z(chart_z(axis)), multiple);
        let zero = |z: Point| z.iter().all(|x| x.rem_euclid(18) == 0);
        assert!(zero(chart_z(lift)));
        exact |= (1..18).all(|n| !zero(lift.map(|x| n * x)));
    }
    assert!(exact);
    fn theta(p: Point) -> Point {
        reduce(theta_z(p))
    }
    fn adjoint(p: Point) -> Point {
        reduce(adjoint_z(p))
    }
    fn product_frob([k, i, j, l, x, y, u, v]: Point, e: i64) -> Point {
        let [x, y, u, v] = if e == 1 { [u, v, x, y] } else { [x, y, u, v] };
        reduce([-e * k + 2 * l, e * i, e * j + 2 * i, -e * l, x, -y, u, -v])
    }
    fn jac_frob([a, b, c, d, f, g, h, t]: Point, e: i64) -> Point {
        let [c, d, f, g] = if e == 1 { [f, g, c, d] } else { [c, d, f, g] };
        reduce([
            -e * a + 2 * t,
            e * b,
            -e * c + 2 * t,
            e * d,
            -e * f + 2 * t,
            e * g,
            e * h + 2 * (b + d + g),
            -e * t,
        ])
    }
    fn deck([a, b, c, d, f, g, h, t]: Point) -> Point {
        [f, g, a, b, c, d, h, t]
    }
    fn diff(x: Point, y: Point) -> Point {
        reduce(std::array::from_fn(|i| x[i] - y[i]))
    }
    // Check both composite matrices on the integral basis, then reduce
    // intermediate results modulo nine on every two-coordinate input.
    let red9 = |z: Point| z.map(|x| x.rem_euclid(9));
    let mut witness = false;
    for i in 0..8 {
        let mut p = [0; 8];
        p[i] = 1;
        let triple = p.map(|x| 3 * x);
        assert_eq!(back_z(theta_z(p)), triple);
        assert_eq!(theta_z(back_z(p)), triple);
        witness |= theta_z(adjoint_z(p)) != triple;
        for j in i + 1..8 {
            for a in 0..9 {
                for b in 0..9 {
                    let mut z = [0; 8];
                    z[i] = a;
                    z[j] = b;
                    let t = red9(z.map(|x| 3 * x));
                    assert_eq!(red9(back_z(red9(theta_z(z)))), t);
                    assert_eq!(red9(theta_z(red9(back_z(z)))), t);
                }
            }
        }
    }
    assert!(witness);
    for e in [-1, 1] {
        let mut image_w = BTreeSet::new();
        let mut drift = BTreeSet::new();
        let mut killed = BTreeSet::new();
        let mut ordinary = BTreeSet::new();
        let mut anti = BTreeSet::new();
        let mut wrong_sign = 0;
        let (mut direct, mut dual, mut composite) = (0, 0, 0);
        let mut projected = BTreeSet::new();
        let mut kernel = BTreeSet::new();
        for n in 0..3_i64.pow(8) {
            let p: Point = std::array::from_fn(|i| (n / 3_i64.pow(i as u32)) % 3);
            let [k, i, j, l, x, y, u, v] = p;
            // Compare the two possible generator actions on every Jacobian point.
            let fp = jac_frob(p, e);
            let (right, wrong) = if e == 1 {
                (deck(deck(fp)), deck(fp))
            } else {
                (deck(fp), deck(deck(fp)))
            };
            assert_eq!(jac_frob(deck(p), e), right);
            assert_eq!(wrong != right, deck(p) != p);
            wrong_sign += usize::from(wrong != right);
            if [x, y, u, v] == [0; 4] {
                let f = product_frob(p, e);
                assert_eq!(f[3], (-e * l).rem_euclid(3));
                let w = diff(f, p.map(|a| -e * a));
                assert_eq!(w[3], 0);
                image_w.insert((w[1], w[2], w[0]));
                if l == 0 {
                    drift.insert(diff(product_frob(f, e), p));
                }
                if theta(p) == [0; 8] {
                    killed.insert(p);
                }
                ordinary.insert(theta(p));
            }
            if [k, i, j, l] == [0; 4] && (x + u) % 3 == 0 && (y + v) % 3 == 0 {
                assert_eq!(deck(theta(p)), theta(p));
                anti.insert(theta(p));
            }
            let image = theta(p);
            assert_eq!(reduce(back_z(jac_frob(p, e))), product_frob(back_z(p), e));
            assert_eq!(theta(product_frob(p, e)), jac_frob(image, e));
            assert_eq!(adjoint(jac_frob(p, e)), product_frob(adjoint(p), e));
            let gram = adjoint(image);
            assert_eq!(
                gram,
                reduce([
                    3 * k,
                    3 * i,
                    3 * j,
                    3 * l,
                    2 * x - u,
                    2 * y - v,
                    2 * u - x,
                    2 * v - y
                ])
            );
            if image == [0; 8] {
                direct += 1;
                assert!(kernel.insert(p));
                assert_eq!(l, 0);
                assert_eq!(reduce([x + k, y + i, u - k, v - i, 0, 0, 0, 0]), [0; 8]);
                assert!(projected.insert((i, j, k)));
            }
            if adjoint(p) == [0; 8] {
                dual += 1;
            }
            if gram == [0; 8] {
                composite += 1;
            }
        }
        assert_eq!(wrong_sign, 6561 - 81);
        assert_eq!(image_w, projected);
        assert_eq!(drift, killed);
        assert_eq!(killed, (0..3).map(|j| [0, 0, j, 0, 0, 0, 0, 0]).collect());
        assert_eq!(anti.len(), 9);
        assert!(anti.is_subset(&ordinary));
        // Pick one lift of each plane coordinate, then translate by
        // the ordinary kernel. Compare with the full zero set.
        let mut translates = BTreeSet::new();
        for x in 0..3 {
            for y in 0..3 {
                let a = kernel.iter().find(|p| p[4] == x && p[5] == y).unwrap();
                for b in &killed {
                    assert!(translates.insert(diff(*a, *b)));
                }
            }
        }
        assert_eq!(translates, kernel);
        assert_eq!(
            (direct, dual, composite, projected.len()),
            (27, 27, 729, 27)
        );
    }
}

// At 23 this matrix has multiplier 18 on the product. It fails to
// preserve the intersection needed by a map of the full Jacobians.
#[test]
fn intersection_is_essential() {
    let p = 23;
    let k = 18;
    let a = [18, 6, 0, 0];
    let b = [-15, -1, 3, -1];
    let m = [[a, b], [sigma(a), sigma(b)]];
    assert!(k < p);
    assert!(m.iter().flatten().all(|&x| integral(x)));
    assert_eq!(m.map(|row| row.map(sigma)), product(mat(0, 1), m, p));
    let gram = product(product(star(m), mat(2, -1), p), m, p);
    assert_eq!(gram, mat(72 * k, -36 * k));
    let ell = (1..9)
        .find(|&i| i % 3 == 1 && (i * i + p) % 9 == 0)
        .unwrap();
    let image = |z| m.map(|[u, v]| act(add(u, times4(-1, v)), z, ell));
    assert_eq!(image([1, 0]), [[2, 2], [2, 1]]);
    let mut failures = 0;
    for i in 0..3 {
        for j in 0..3 {
            let [x, y] = image([i, j]);
            if (x[0] + y[0]) % 3 != 0 || (x[1] + y[1]) % 3 != 0 {
                failures += 1;
            }
        }
    }
    assert_eq!(failures, 6);
    assert_eq!(plane(m, p), None);
}

// Over F7 the polynomial T^3-2 has no root. Test both generators of
// Gal(F343/F7) and brute-force the equation independently of the trace.
#[test]
fn cyclic_descent() {
    type El = [i64; 3];
    const ONE: El = [1, 0, 0];
    const ZERO: El = [0; 3];
    fn mul([a, b, c]: El, [d, e, f]: El) -> El {
        [
            a * d + 2 * (b * f + c * e),
            a * e + b * d + 2 * c * f,
            a * f + b * e + c * d,
        ]
        .map(|x| x % 7)
    }
    assert!((0..7).all(|i| i * i * i % 7 != 2));
    let elems: Vec<El> = (1..343).map(|i| [i % 7, i / 7 % 7, i / 49]).collect();
    for exponent in [7, 49] {
        let deck = |x| (0..exponent).fold(ONE, |y, _| mul(y, x));
        let table: Vec<_> = elems.iter().map(|&x| (x, deck(x))).collect();
        // Same divisor implies the cross-product identity. For every
        // nonzero moved argument the first identity admits six nonzero
        // answers. Testing the translate by one leaves only the argument.
        let plus_one = |[a, b, c]: El| [(a + 1) % 7, b, c];
        let mut moved = 0;
        for &(u, su) in &table {
            let mut singles = 0;
            let mut doubles = 0;
            for &(v, sv) in &table {
                if mul(su, v) != mul(u, sv) {
                    continue;
                }
                singles += 1;
                if mul(plus_one(su), plus_one(v)) == mul(plus_one(u), plus_one(sv)) {
                    doubles += 1;
                    assert!(u == v || su == u);
                }
            }
            assert_eq!(singles, 6);
            if su != u {
                moved += 1;
                assert_eq!(doubles, 1);
            } else {
                assert_eq!(doubles, 6);
            }
        }
        assert_eq!(moved, 336);
        let mut success = 0;
        let mut fallback = 0;
        for &(f, sf) in &table {
            let ssf = deck(sf);
            assert_eq!(deck(ssf), f);
            let norm = mul(mul(f, sf), ssf);
            let sols: BTreeSet<_> = table
                .iter()
                .filter_map(|&(u, su)| (u == mul(f, su)).then_some(u))
                .collect();
            if norm != ONE {
                assert!(sols.is_empty());
                continue;
            }
            success += 1;
            assert_eq!(sols.len(), 6);
            let mut seen = false;
            for a in [ONE, [0, 1, 0], [0, 0, 1]] {
                let sa = deck(a);
                let b = mul(f, sa);
                let c = mul(mul(f, sf), deck(sa));
                let u = std::array::from_fn(|i| (a[i] + b[i] + c[i]) % 7);
                if u != ZERO {
                    assert!(sols.contains(&u));
                    seen = true;
                } else if a == ONE {
                    fallback += 1;
                }
            }
            assert!(seen);
            if f == [2, 0, 0] || f == [4, 0, 0] {
                assert!(sols.iter().all(|&u| deck(u) != u));
            }
        }
        assert_eq!((success, fallback), (57, 8));
    }
}

// The quotient of the product's 9-torsion by the graph at 3.
// The first four coordinates are i,j,l,k in the two S bases.
#[test]
fn frobenius_images() {
    type P = [i64; 8];
    fn lin(a: i64, x: P, b: i64, y: P) -> P {
        std::array::from_fn(|i| (a * x[i] + b * y[i]).rem_euclid(9))
    }
    fn glue(i: i64, j: i64, k: i64) -> P {
        [3 * i, 3 * j, 0, 3 * k, 3 * k, 3 * i, -3 * k, -3 * i].map(|x| x.rem_euclid(9))
    }
    fn class(x: P) -> P {
        lin(1, x, -1, glue(x[0] / 3, x[1] / 3, x[3] / 3))
    }
    fn frob(d: i64, [i, j, l, k, a, b, c, h]: P) -> P {
        let [a, b, c, h] = if d == 1 { [a, b, c, h] } else { [c, h, a, b] };
        [
            5 * (3 * j + 28 * d * i),
            5 * (i + 28 * d * j),
            5 * (3 * k - 28 * d * l),
            5 * (l - 28 * d * k),
            7 * a,
            2 * b,
            7 * c,
            2 * h,
        ]
        .map(|x| x.rem_euclid(9))
    }
    for d in [-1, 1] {
        let f = |x| frob(d, x);
        let shift = |x| lin(1, f(f(x)), FIELD % 9, x);
        let ordinary = |x| shift(shift(x));
        let prym = |x| lin(3, f(f(x)), -1, ordinary(x));
        // A map defined only on this finite quotient can commute with
        // Frobenius and still carry an ordinary point outside its factor.
        let mixed = |e: i64, x: P| {
            let v = 3 * (x[0] % 3);
            let (u, v) = if d == 1 { (0, v) } else { (v, 0) };
            if e == 1 {
                [0, 0, 0, 0, u, v, 0, 0]
            } else {
                [0, 0, 0, 0, u, v, u, v]
            }
        };
        for i in 0..3 {
            for j in 0..3 {
                for k in 0..3 {
                    let v = glue(i, j, k);
                    assert_eq!(class(f(v)), [0; 8]);
                    for e in [-1, 1] {
                        assert_eq!(mixed(e, v), [0; 8]);
                    }
                }
            }
        }
        let mut a_img = BTreeSet::new();
        let mut d_img = BTreeSet::new();
        let mut full_a = BTreeSet::new();
        for n in 0..6561 {
            let [i, j, l, k] = std::array::from_fn(|u| n / 9i64.pow(u as u32) % 9);
            let x = [i, j, l, k, 0, 0, 0, 0];
            let y = [0, 0, 0, 0, i, j, l, k];
            let triple = |x| lin(3, f(f(x)), 0, x);
            assert_eq!(ordinary(x), triple(x));
            assert_eq!(prym(x), [0; 8]);
            assert_eq!(ordinary(y), [0; 8]);
            assert_eq!(prym(y), triple(y));
            let z = class(lin(1, x, 1, y));
            assert_eq!(class(ordinary(z)), class(triple(x)));
            assert_eq!(class(prym(z)), class(triple(y)));
            for e in [-1, 1] {
                assert_eq!(mixed(e, f(z)), frob(e, mixed(e, z)));
            }
            a_img.insert(class(ordinary(z)));
            d_img.insert(class(prym(z)));
            full_a.insert(class(x));
        }
        assert_eq!(
            (a_img.len(), d_img.len(), a_img.intersection(&d_img).count()),
            (27, 81, 9)
        );
        let e = [1, 0, 0, 0, 0, 0, 0, 0];
        assert!(full_a.contains(&class(e)));
        assert!(full_a.iter().all(|&a| class(lin(3, a, 0, a)) != class(e)));
        for target in [-1, 1] {
            assert!(!full_a.contains(&class(mixed(target, e))));
        }
    }
}

// Start from arbitrary linear maps in the Eisenstein basis. Reconstruct
// their sixfold multiples using only conjugation, traces and the two axes.
#[test]
fn elliptic_traces() {
    for (n, root) in [(7_i64, 1), (19, 7)] {
        let red = |x: Vec4| x.map(|v| v.rem_euclid(n));
        let prod = |[a, b, c, d]: Vec4, [e, f, g, h]: Vec4| {
            red([a * e + b * g, a * f + b * h, c * e + d * g, c * f + d * h])
        };
        let id = [1, 0, 0, 1];
        let bar = [1, -1, 0, -1];
        let tau = [1, -2, 2, -1];
        for k in [root, -root] {
            let pi = times4(k, bar);
            assert_eq!(prod(pi, pi), red(times4(-FIELD, id)));
            let lin = |i, j| red(add(times4(i, id), times4(j, pi)));
            let trace = |v: Vec4| (v[0] + v[3]) % n;
            let coords = |v: Vec4| {
                assert_eq!(prod(pi, v), prod(v, pi));
                let i = trace(v) * ((n + 1) / 2) % n;
                let s = trace(prod(pi, v));
                let j = (0..n)
                    .find(|&j| (-2 * FIELD * j).rem_euclid(n) == s)
                    .unwrap();
                assert_eq!(lin(i, j), v);
                (i, j)
            };
            let mut fixed = 0;
            for r in 0..n.pow(4) {
                let u = [r % n, r / n % n, r / n / n % n, r / n / n / n];
                let twist = prod(bar, prod(u, bar));
                assert_eq!(prod(twist, pi), prod(pi, u));
                if u == twist {
                    fixed += 1;
                }
                let (i, j) = coords(red(add(u, twist)));
                let (l, m) = coords(prod(tau, add(u, times4(-1, twist))));
                let rebuilt = red(add(lin(3 * i, 3 * j), prod(tau, lin(-l, -m))));
                assert_eq!(rebuilt, red(times4(6, u)));
            }
            assert_eq!(fixed, n * n);
        }
    }
}

// At a finite level the projection onto an image may miss a translate.
// Compare the actual labels, then lift one level in each direction.
#[test]
fn level_translates() {
    for k in [2, 3] {
        let n = 6 * k;
        for [a, b] in [[k, 1], [1, k]] {
            let f = |[x, y]: [i64; 2]| [(a * x) % n, (b * y) % n];
            let g = |[x, y]: [i64; 2]| [(b * x) % n, (a * y) % n];
            let points: Vec<_> = (0..n * n).map(|i| [i % n, i / n]).collect();
            let image: BTreeSet<_> = points.iter().copied().map(f).collect();
            let labels: BTreeSet<_> = points.iter().copied().filter(|&x| f(x) == [0, 0]).collect();
            assert_eq!(labels.len(), k as usize);
            assert!(labels.iter().all(|x| x.iter().all(|v| v * k % n == 0)));
            let mut grid = BTreeSet::new();
            for &[x, y] in &points {
                let z = [x, y];
                let [u, v] = f(z);
                assert_eq!(g(f(z)), [k * x % n, k * y % n]);
                assert_eq!(f(g(z)), g(f(z)));
                let label = [x - u / a, y - v / b];
                assert!(labels.contains(&label));
                for i in 0..k {
                    let shift = if a == k { [i, 0] } else { [0, i] };
                    assert!(grid.insert(([(u + shift[0]) % n, (v + shift[1]) % n], label)));
                }
                // Embed z into k*n torsion and check a preimage there.
                let lift = [b * x, a * y];
                assert_eq!(
                    [a * lift[0] % (k * n), b * lift[1] % (k * n)],
                    [k * x, k * y]
                );
            }
            assert_eq!(grid.len(), points.len() * labels.len());
            assert_eq!(image.len() * labels.len(), points.len());
            let missed = if a == k { [1, 0] } else { [0, 1] };
            assert!(!image.contains(&missed));
            assert!(!points.iter().any(|p| p.map(|v| k * v % n) == missed));
        }
    }
}

// Synthetic geometric torsion in the basis 1, alpha with alpha²+alpha+1=0.
// Frobenius is -7 times conjugation. No diagonalization is used to evaluate it.
#[test]
fn elliptic_frames() {
    type Point = [i64; 2];
    let forward = [
        [[-6, 0, -6, 0], [3, 57247, 3, 1]],
        [[-6, 0, -6, 0], [3, -57247, 3, -1]],
    ];
    let mut entries = vec![[1, 0, 0, 0], [0, 1, 0, 0], [0, 0, 1, 0], [0, 0, 0, 1]];
    for m in [forward, adj(forward, FIELD)] {
        for [x, y] in m {
            entries.extend([x, y, add(x, times4(-1, y))]);
        }
    }
    for n in [2i64, 9] {
        let red = |p: Point| p.map(|i| i.rem_euclid(n));
        let plus = |[a, b]: Point, [c, d]: Point| red([a + c, b + d]);
        let scale = |k: i64, x: Point| red(x.map(|i| k * i));
        let alpha = |[a, b]: Point| red([-b, a - b]);
        let pi = |[a, b]: Point| scale(-7, [a - b, -b]);
        let tau = |x| plus(x, scale(2, alpha(x)));
        let eval = |[a, b, c, d]: Vec4, x| {
            plus(
                plus(scale(a, x), scale(b, tau(x))),
                plus(scale(c, pi(x)), scale(d, tau(pi(x)))),
            )
        };
        let points: Vec<_> = (0..n * n).map(|i| [i % n, i / n]).collect();
        for &x in &points {
            for &q in &entries {
                assert_eq!(pi(eval(q, x)), eval(sigma(q), pi(x)));
                let norm = mul(conj(q), q, FIELD);
                assert!(norm[0] > 0);
                assert_eq!(&norm[1..], &[0, 0, 0]);
                for &r in &entries {
                    assert_eq!(eval(mul(q, r, FIELD), x), eval(q, eval(r, x)));
                }
            }
            // A nonzero integer can vanish at either finite level.
            assert_eq!(eval([n, 0, 0, 0], x), [0, 0]);
            assert_eq!(plus(plus(alpha(alpha(x)), alpha(x)), x), [0, 0]);
            assert_eq!(pi(alpha(x)), alpha(alpha(pi(x))));
            assert_eq!(pi(pi(x)), scale(-FIELD, x));
            assert_eq!(tau(tau(x)), scale(-3, x));
        }
        if n == 2 {
            for &r in points.iter().filter(|&&x| pi(x) != x) {
                let basis = |[i, j]: Point| plus(scale(i, r), scale(j, pi(r)));
                assert_eq!(
                    points
                        .iter()
                        .copied()
                        .map(basis)
                        .collect::<BTreeSet<_>>()
                        .len(),
                    4
                );
                for &[a, b, c, d] in &entries {
                    assert_eq!(eval([a, b, c, d], r), basis([a + b, c + d]));
                }
            }
            continue;
        }
        let mut lifts = 0;
        let mut projected = BTreeSet::new();
        for &x in points.iter().filter(|&&x| scale(3, x) == [3, 0]) {
            let v = plus(pi(x), scale(-7, x));
            lifts += 1;
            projected.insert(v);
            assert_eq!(scale(3, v), [3, 0]);
            assert_eq!(pi(v), scale(-7, v));
            let basis = |[i, j]: Point| plus(scale(i, tau(v)), scale(j, v));
            assert_eq!(
                points
                    .iter()
                    .copied()
                    .map(basis)
                    .collect::<BTreeSet<_>>()
                    .len(),
                81
            );
            for &[i, j] in &points {
                for &q @ [a, b, c, d] in &entries {
                    let y = eval(q, basis([i, j]));
                    assert_eq!(
                        y,
                        basis([
                            (a + 7 * c) * i + (b - 7 * d) * j,
                            -3 * (b + 7 * d) * i + (a - 7 * c) * j
                        ])
                    );
                    if integral(q) {
                        assert_eq!(scale(2, y), scale(3, basis(act(q, [i, j], 7))));
                    }
                }
            }
        }
        assert_eq!((lifts, projected.len()), (9, 3));
    }
}

// Finite alternating forms. These computations do not use quaternion
// multiplication to evaluate a map or to form its two pullbacks.
#[test]
fn adjoint_forms() {
    let forward = [
        [[-6, 0, -6, 0], [3, 57247, 3, 1]],
        [[-6, 0, -6, 0], [3, -57247, 3, -1]],
    ];
    let reverse = [
        [[-3, -57247, 3, -1], [-3, 57247, 3, 1]],
        [[0, -114494, 0, -2], [0, 114494, 0, 2]],
    ];
    // pi is u times conjugation in the Eisenstein module. Norm u = -p.
    for (n, u) in [(5i64, [3, 1]), (9, [-7, 0])] {
        type Pt = [i64; 2];
        let reduce = |x: Vec4| x.map(|i| i.rem_euclid(n));
        let scale = |k, x| reduce(times4(k, x));
        let plus = |x: Pt, y: Pt| [(x[0] + y[0]).rem_euclid(n), (x[1] + y[1]).rem_euclid(n)];
        let times = |k: i64, x: Pt| x.map(|i| (i * k).rem_euclid(n));
        let tau = |[i, j]: Pt| [i - 2 * j, 2 * i - j];
        let pi = |[i, j]: Pt| {
            let [a, b] = u;
            [a * (i - j) + b * j, b * i - a * j]
        };
        let entry = |[a, b, c, d]: Vec4, x: Pt| {
            plus(
                plus(times(a, x), times(b, tau(x))),
                plus(times(c, pi(x)), times(d, tau(pi(x)))),
            )
        };
        let apply = |m: Mat, [a, b, c, d]: Vec4| {
            let [[i, j], [k, l]] = m.map(|[q, r]| plus(entry(q, [a, b]), entry(r, [c, d])));
            [i, j, k, l]
        };
        let symp =
            |[a, b, c, d]: Vec4, [i, j, k, l]: Vec4| (a * j - b * i + c * l - d * k).rem_euclid(n);
        let weight = |[a, b, c, d]: Vec4| reduce([2 * a - c, 2 * b - d, 2 * c - a, 2 * d - b]);
        // Coefficient of S theta in bar(x)y for the ordinary order.
        let ord = |[a, b, c, d]: Vec4, y: Vec4| {
            prod([a + 3 * d, b + c, -c, -d], y, ORDER)[3].rem_euclid(n)
        };
        let act_ord = |q, x| reduce(prod(q, x, ORDER));
        let frob = [0, -3, 7, 0];
        let j = [0, -1, 2, 0];
        let axes = [[1, 0, 0, 0], [0, 1, 0, 0], [0, 0, 1, 0], [0, 0, 0, 1]];
        for (m, t) in [(forward, [52684, 4, -8, 0]), (reverse, [52684, -4, 8, 0])] {
            let transpose: Mat = std::array::from_fn(|i| std::array::from_fn(|j| m[j][i]));
            let mut rejected = 0;
            for mut k in 0..n.pow(4) {
                let x = std::array::from_fn(|_| {
                    let a = k % n;
                    k /= n;
                    a
                });
                let mx = apply(m, x);
                let tx = act_ord(t, x);
                let fx = act_ord(frob, x);
                for y in axes {
                    let my = apply(m, y);
                    let lhs = symp(mx, y);
                    assert_eq!(lhs, symp(x, apply(star(m), y)));
                    if lhs != symp(x, apply(transpose, y)) {
                        rejected += 1;
                    }
                    assert_eq!(
                        symp(mx, weight(my)),
                        ((FIELD + 1) * symp(scale(6, x), weight(scale(6, y)))).rem_euclid(n)
                    );
                    assert_eq!(
                        ord(fx, y),
                        ord(x, reduce(add(s(y), times4(-1, act_ord(frob, y)))))
                    );
                    assert_eq!(ord(act_ord(j, x), y), ord(x, scale(-1, act_ord(j, y))));
                    for sign in [-1, 1] {
                        assert_eq!(
                            (3 * ord(scale(sign, tx), scale(sign, act_ord(t, y)))).rem_euclid(n),
                            (3 * (FIELD + 1) * ord(reduce(s(x)), reduce(s(y)))).rem_euclid(n)
                        );
                    }
                }
            }
            assert!(rejected > 0);
        }
    }
}

// On the synthetic level-54 Eisenstein module, [6] has 36 preimages
// per point of level nine. Compute each candidate on every preimage.
#[test]
fn sixfold_descent() {
    type Pt = [i64; 2];
    let forward = [
        [[-6, 0, -6, 0], [3, 57247, 3, 1]],
        [[-6, 0, -6, 0], [3, -57247, 3, -1]],
    ];
    let reverse = adj(forward, FIELD);
    assert_eq!((25 * 25 + FIELD) % 54, 0);
    let pi = |[a, b]: Pt| [-25 * (a - b), 25 * b];
    let tau = |[a, b]: Pt| [a - 2 * b, 2 * a - b];
    let pi9 = |x| pi(x).map(|i| i.rem_euclid(9));
    let raw = |[a, b, c, d]: Vec4, x: Pt| -> Pt {
        std::array::from_fn(|i| {
            (a * x[i] + b * tau(x)[i] + c * pi(x)[i] + d * tau(pi(x))[i]).rem_euclid(54)
        })
    };
    // Test all residues using the original Eisenstein basis. The
    // three-torsion alone misses a nondivisible numerator.
    let kills = |q, n| {
        [[1, 0], [0, 1]]
            .iter()
            .all(|&x| raw(q, x).iter().all(|v| v % n == 0))
    };
    let mut zeros = BTreeSet::new();
    for k in 0..9i64.pow(4) {
        let q = [k % 9, k / 9 % 9, k / 81 % 9, k / 729];
        if kills(q, 9) {
            assert!(q.iter().all(|x| x % 3 == 0));
            zeros.insert(q);
        }
    }
    assert_eq!(
        zeros,
        BTreeSet::from([[0, 0, 0, 0], [0, 3, 0, 3], [0, 6, 0, 6]])
    );
    assert!(kills([0, 1, 0, 1], 3));
    assert!(!kills([0, 1, 0, 1], 9));
    let index = |[a, b]: Pt| (a.rem_euclid(9) + 9 * b.rem_euclid(9)) as usize;
    let ninth: Vec<_> = (0..81).map(|k| [k % 9, k / 9]).collect();
    let chart3 = |[i, j]: Pt| [(3 * (i + j)) % 9, (6 * i) % 9];
    let add9 = |x: Pt, y: Pt| std::array::from_fn(|i| (x[i] + y[i]).rem_euclid(9));
    for (m, split) in [(forward, true), (reverse, false)] {
        let entries = m.map(|row| {
            row.map(|q| {
                let mut table = [[0, 0]; 81];
                let mut count = [0; 81];
                for k in 0..54 * 54 {
                    let x = [k % 54, k / 54];
                    let v = raw(q, x).map(|i| {
                        assert_eq!(i % 6, 0);
                        i / 6
                    });
                    let slot = index(x);
                    if count[slot] != 0 {
                        assert_eq!(v, table[slot]);
                    }
                    table[slot] = v;
                    count[slot] += 1;
                }
                assert_eq!(count, [36; 81]);
                // Adding the identity breaks constancy already over zero.
                assert_ne!(raw(add(q, [1, 0, 0, 0]), [9, 0]), [0, 0]);
                for i in 0..3 {
                    for j in 0..3 {
                        assert_eq!(table[index(chart3([i, j]))], chart3(act(q, [i, j], 7)));
                    }
                }
                for &x in &ninth {
                    for &y in &ninth {
                        assert_eq!(
                            table[index(add9(x, y))],
                            add9(table[index(x)], table[index(y)])
                        );
                    }
                }
                table
            })
        });
        let map = |[x, y]: [Pt; 2]| entries.map(|[a, b]| add9(a[index(x)], b[index(y)]));
        let exchange = |[x, y]: [Pt; 2]| [y, x];
        let mut rejected = 0;
        for &x in &ninth {
            for &y in &ninth {
                let v = [x, y];
                let out = map(v).map(pi9);
                let input = v.map(pi9);
                if split {
                    assert_eq!(exchange(out), map(input));
                } else {
                    assert_eq!(out, map(exchange(input)));
                }
                if out != map(input) {
                    rejected += 1;
                }
            }
        }
        assert!(rejected > 0);
    }
}

// Local section tests over F_5[r]/(r²-2). The two geometric points
// r and -r of the fiber are interchanged by fifth-power Frobenius.
#[test]
fn section_descent() {
    type K = [i64; 2];
    let red = |x: K| x.map(|i| i.rem_euclid(5));
    let add = |[a, b]: K, [c, d]: K| red([a + c, b + d]);
    let mul = |[a, b]: K, [c, d]: K| red([a * c + 2 * b * d, a * d + b * c]);
    let frob = |x| {
        let y = mul(x, x);
        mul(mul(y, y), x)
    };
    let all: Vec<K> = (0..25).map(|x| [x % 5, x / 5]).collect();
    let r = [0, 1];
    let roots = [r, frob(r)];
    assert_ne!(roots[0], roots[1]);
    assert!(roots.iter().all(|&x| mul(x, x) == [2, 0]));
    let mut pairs = BTreeSet::new();
    let mut singular = BTreeSet::new();
    let (mut constant, mut fixed) = (0, 0);
    for &a in &all {
        for &b in &all {
            let eval = |x| add(a, mul(b, x));
            let values = roots.map(eval);
            assert!(pairs.insert(values));
            assert_eq!(values[0] == values[1], b == [0, 0]);
            if values[0] == values[1] {
                assert_eq!(values[0], a);
                constant += 1;
            }
            let descends = roots.iter().all(|&x| frob(eval(x)) == eval(frob(x)));
            assert_eq!(descends, a[1] == 0 && b[1] == 0);
            fixed += usize::from(descends);
            // Over a repeated root, point evaluations lose the linear coefficient.
            singular.insert([[0, 0], [0, 0]].map(eval));
        }
    }
    assert_eq!(
        (pairs.len(), constant, fixed, singular.len()),
        (625, 25, 25, 25)
    );
}

// A formal Weierstrass chart, independent of the integer lattice tests.
// In z=-x/y, w=-1/y the cubic reads w=z³+Azw²+Bw³. Work modulo z^11.
// Chords and tangents use the same polynomial divided difference.
#[test]
fn local_seven() {
    const N: usize = 11;
    type Jet = [i128; N];
    let mut one = [0; N];
    one[0] = 1;
    let mut t = [0; N];
    t[1] = 1;
    for p in [i128::from(FIELD), 7] {
        let add = |x: Jet, y: Jet| -> Jet { std::array::from_fn(|i| (x[i] + y[i]).rem_euclid(p)) };
        let mul = |x: Jet, y: Jet| -> Jet {
            std::array::from_fn(|i| (0..=i).map(|j| x[j] * y[i - j]).sum::<i128>().rem_euclid(p))
        };
        let scale = |c: i128, x: Jet| x.map(|a| (a * c).rem_euclid(p));
        let compose = |x: Jet, y: Jet| {
            x.into_iter()
                .rev()
                .fold([0; N], |w, c| add(mul(w, y), scale(c, one)))
        };
        let order = |x: Jet| x.iter().position(|&c| c != 0).unwrap_or(N);
        for (a, b) in [(1, 1), (2, -1)] {
            let equation = |z: Jet, w: Jet| {
                add(
                    mul(mul(z, z), z),
                    mul(mul(w, w), add(scale(a, z), scale(b, w))),
                )
            };
            let w = (0..N).fold([0; N], |w, _| equation(t, w));
            assert_eq!(w, equation(t, w));
            let sum = |x: Jet, y: Jet| {
                let mut line = [0; N];
                let mut divided = [0; N];
                let mut power = one;
                for &c in &w[1..] {
                    divided = add(mul(x, divided), power);
                    line = add(line, scale(c, divided));
                    power = mul(power, y);
                }
                let intercept = add(compose(w, x), scale(-1, mul(x, line)));
                assert_eq!(add(mul(y, line), intercept), compose(w, y));
                // The third intersection follows from the sum of the
                // three roots of the cubic after substituting w=Lz+C.
                let lead = add(
                    one,
                    mul(mul(line, line), add(scale(a, one), scale(b, line))),
                );
                let coeff = mul(
                    mul(line, intercept),
                    add(scale(2 * a, one), scale(3 * b, line)),
                );
                let tail = add(one, scale(-1, lead));
                let inv = (0..N).fold(one, |acc, _| add(one, mul(tail, acc)));
                assert_eq!(mul(inv, lead), one);
                let third = scale(-1, add(add(x, y), mul(coeff, inv)));
                let last = add(mul(third, line), intercept);
                assert_eq!(last, equation(third, last));
                scale(-1, third)
            };
            let mut points = [[0; N]; 8];
            for n in 1..=7 {
                points[n] = sum(points[n - 1], t);
            }
            for n in 0..=7 {
                assert_eq!(sum(points[n], points[7 - n]), points[7]);
                assert_eq!(points[n][1], n as i128 % p);
            }
            let seven = points[7];
            assert_eq!(order(seven), if p == 7 { 7 } else { 1 });
            for (projection, chart) in [(seven, t), (t, seven)] {
                assert_eq!(compose(projection, chart), seven);
                assert_eq!(compose(chart, projection), seven);
                let broken = mul(projection, projection);
                assert_ne!(compose(broken, chart), seven);
                assert_ne!(compose(chart, broken), seven);
            }
        }
    }
}

// A two-axis pairing check. Use the first Frobenius arrow to identify
// the axes, so the second has matrix pi and the pairing weight is p.
// Each test vector lives on one axis. Bilinearity reduces the other
// argument to the four basis vectors of the full product.
#[test]
fn projected_duals() {
    type V = [i128; 2];
    let p = i128::from(FIELD);
    let det = |x: V, y: V| x[0] * y[1] - x[1] * y[0];
    for m in [7i128, 21, 49, 63] {
        let red = |x: V| x.map(|c| c.rem_euclid(m));
        let scale = |n: i128, x: V| red(x.map(|c| n * c));
        let sub = |x: V, y: V| red([x[0] - y[0], x[1] - y[1]]);
        let inv = (1..m).find(|a| (a * p) % m == 1).unwrap();
        for f in [1i128, 7] {
            let a = |x: V| red([f * x[0], x[1]]);
            let at = |x: V| red([x[0], f * x[1]]);
            let q = |x: V| red([7 / f * x[0], 7 * x[1]]);
            let qt = |x: V| red([7 * x[0], 7 / f * x[1]]);
            // Enumerate every preimage of every m-torsion point at
            // level 7m. Accumulate divisor sums independently of at.
            let mut sums = vec![(0i128, [0i128; 2]); (m * m) as usize];
            for i in 0..7 * m {
                for j in 0..7 * m {
                    let u = (f * i) % (7 * m);
                    if u % 7 == 0 && j % 7 == 0 {
                        let (count, sum) = &mut sums[(u / 7 * m + j / 7) as usize];
                        *count += 1;
                        sum[0] += i;
                        sum[1] += j;
                    }
                }
            }
            for conjugate in [false, true] {
                let lambda = |x: V| {
                    let y = red([-100323033 * x[1], x[0] + 3 * x[1]]);
                    if conjugate {
                        sub(scale(3, x), y)
                    } else {
                        y
                    }
                };
                let pi = |x| sub(scale(7, lambda(x)), scale(p + 9, x));
                let original = |x: V| {
                    let y = red([-7 * f * 100323033 * x[1], 7 / f * x[0] + 21 * x[1]]);
                    let b = if conjugate { sub(scale(21, x), y) } else { y };
                    sub(b, scale(p + 9, x))
                };
                for axis in [0, 1] {
                    let forward = |x| if axis == 0 { x } else { pi(x) };
                    let backward = |x| {
                        if axis == 0 {
                            scale(p, x)
                        } else {
                            scale(inv, sub(scale(3 - 2 * p, x), pi(x)))
                        }
                    };
                    let weight = [1, p];
                    let pairing = |i: usize, j: usize, x, y| {
                        if i == j {
                            (weight[i] * det(x, y)).rem_euclid(m)
                        } else {
                            0
                        }
                    };
                    let (mut bad_weight, mut bad_sign, mut missing) = (0, 0, 0);
                    let mut image = BTreeSet::new();
                    let mut kernel = BTreeSet::new();
                    for i in 0..m {
                        for j in 0..m {
                            let x = [i, j];
                            let y = forward(x);
                            assert_eq!(a(pi(x)), original(a(x)));
                            assert_eq!(q(original(x)), pi(q(x)));
                            assert_eq!(backward(y), scale(p, x));
                            assert_eq!(forward(backward(x)), scale(p, x));
                            assert_eq!(at(a(x)), scale(f, x));
                            assert_eq!(q(a(x)), scale(7, x));
                            assert_eq!(at(qt(x)), scale(7, x));
                            image.insert(at(a(x)));
                            if a(x) == [0, 0] {
                                kernel.insert(y);
                                assert_eq!(a(y), [0, 0]);
                                assert_eq!(scale(-1, backward(y)), x);
                                bad_sign += usize::from(backward(y) != x);
                            }
                            let (count, sum) = sums[(i * m + j) as usize];
                            assert_eq!(count, f);
                            let diff: V =
                                std::array::from_fn(|k| (sum[k] - sums[0].1[k]).rem_euclid(7 * m));
                            assert_eq!(diff, at(x).map(|c| 7 * c));
                            let lift = [7 / f * i, 7 / f * j];
                            let returned = [(f * lift[0]) % (7 * m), (f * lift[1]) % (7 * m)];
                            assert_eq!(returned, [7 * i, 7 * j]);
                            let mut changed = false;
                            for side in [0, 1] {
                                for b in [[1, 0], [0, 1]] {
                                    let lhs = pairing(1 - axis, side, y, b);
                                    let v = if side == 1 - axis {
                                        backward(b)
                                    } else {
                                        [0, 0]
                                    };
                                    assert_eq!(lhs, pairing(axis, axis, x, v));
                                    let cross = |u, w| pairing(axis, side, u, w);
                                    assert_eq!(cross(a(x), b), cross(x, at(b)));
                                    assert_eq!(cross(q(x), b), cross(x, qt(b)));
                                    assert_eq!(
                                        cross(lambda(x), b),
                                        cross(x, sub(scale(3, b), lambda(b)))
                                    );
                                    // Double the image pairing on the second
                                    // axis only and keep the claimed adjoint.
                                    changed |= ((2 - axis as i128) * lhs
                                        - (axis as i128 + 1) * pairing(axis, axis, x, v))
                                    .rem_euclid(m)
                                        != 0;
                                }
                            }
                            bad_weight += usize::from(changed);
                        }
                    }
                    for i in 0..m {
                        for j in 0..m {
                            missing += usize::from(!image.contains(&[i, j]));
                        }
                    }
                    assert_eq!(kernel.len(), f as usize);
                    assert_eq!(bad_sign, f as usize - 1);
                    assert_eq!(bad_weight, (m * m - 1) as usize);
                    assert_eq!(missing, (m * m - (m / f) * (m / f)) as usize);
                }
            }
        }
    }
}

// Compare the image of (7,N) to the maximal lattice in coordinates
// (1,λ). Input uses (1,fλ). Both embeddings of the quadratic order are
// tested. A preimage of an m-torsion point may live at level 7m.
#[test]
fn seven_image() {
    type V = [i128; 2];
    let p = i128::from(FIELD);
    let n = 100323033i128;
    let scale = |k: i128, x: V| [k * x[0], k * x[1]];
    let minus = |x: V, y: V| [x[0] - y[0], x[1] - y[1]];
    let det = |x: V, y: V| x[0] * y[1] - x[1] * y[0];
    let trace = |g: &dyn Fn(V) -> V| g([1, 0])[0] + g([0, 1])[1];
    for f in [1i128, 7] {
        for conjugate in [false, true] {
            // Multiplication by fλ in the input basis.
            let u = |[a, b]: V| {
                let w = [-n * f * f * b, a + 3 * f * b];
                if conjugate {
                    minus([3 * f * a, 3 * f * b], w)
                } else {
                    w
                }
            };
            let num = |x: V| scale(7 / f, u(x));
            let pi = |x: V| minus(num(x), scale(p + 9, x));
            let l = |[a, b]: V| {
                if conjugate {
                    [3 * a + n * b, -a]
                } else {
                    [-n * b, a + 3 * b]
                }
            };
            let bar = |z| minus(scale(3, z), l(z));
            let q = |[a, b]: V| if f == 1 { [7 * a, 7 * b] } else { [a, 7 * b] };
            let down = |[a, b]: V| [f * a, b];
            let embed = |z: V| (down(z), down(l(z)));
            let companion = |(a, b): (V, V)| (b, minus(scale(3, b), scale(n, a)));
            let t = trace(&u);
            let s = trace(&|x| u(pi(x)));
            assert_eq!((t, s), (3 * f, -6320350935 * f));
            assert_eq!(
                ((3 - 2 * p) * t - 2 * s).rem_euclid(49),
                if f == 1 { 7 } else { 0 }
            );
            for x in [[1, 0], [0, 1]] {
                for y in [[1, 0], [0, 1]] {
                    assert_eq!(det(l(x), y), det(x, bar(y)));
                }
            }
            for m in [7i128, 21, 49, 63] {
                let red = |z: V| z.map(|a| a.rem_euclid(m));
                let pair = |(a, b): (V, V)| (red(a), red(b));
                let mut image = BTreeSet::new();
                let mut labels = BTreeSet::new();
                let (mut kernel, mut seven, mut rational, mut lost, mut wrong) = (0, 0, 0, 0, 0);
                for a in 0..m {
                    for b in 0..m {
                        let x = [a, b];
                        let y = q(x);
                        let w = (scale(7, x), num(x));
                        assert_eq!(w, embed(y));
                        assert_eq!(companion(w), embed(l(y)));
                        assert_eq!(q(pi(x)), minus(scale(7, l(y)), scale(p + 9, y)));
                        let key = pair(w);
                        image.insert(key);
                        assert!(labels.insert(pair(embed(x))));
                        assert_eq!(key == ([0, 0], [0, 0]), red(y) == [0, 0]);
                        kernel += i128::from(red(y) == [0, 0]);
                        if red(scale(7, x)) == [0, 0] {
                            seven += 1;
                            let fixed = red(pi(pi(x))) == x;
                            assert_eq!(fixed, red(num(x)) == [0, 0]);
                            rational += i128::from(fixed);
                            assert_eq!(
                                red(minus(scale(7, l(x)), scale(p + 9, x))),
                                red(scale(-1, x))
                            );
                        }
                        // Lift x at level m to x at level 7m. Applying N
                        // before the image map gives the companion on w.
                        let nx = num(x);
                        let (c, d) = companion(w);
                        assert_eq!(scale(7, nx), scale(7, c));
                        assert_eq!(num(nx), scale(7, d));
                        if red(scale(3, x)) == [0, 0] {
                            assert_eq!(red(scale(7, x)), x);
                            assert_eq!(red(y), x);
                        }
                        wrong += i128::from(red(l(x)) != red(bar(x)));
                    }
                }
                for &key in &image {
                    lost += i128::from(!image.contains(&pair(companion(key))));
                }
                assert_eq!(seven, 49);
                assert_eq!(rational, 49 / f);
                assert_eq!(kernel, 49 / f);
                assert_eq!(image.len() as i128 * kernel, m * m);
                assert_eq!(labels.len() as i128, m * m);
                // At f=7, membership in q at this level requires the second
                // coordinate to vanish modulo seven. The wrong adjoint
                // differs by a primitive matrix of determinant 401292123.
                assert_eq!(lost, if f == 7 { 6 * m * m / 49 } else { 0 });
                assert_eq!(wrong, m * m - if m % 3 == 0 { 3 } else { 1 });
            }
        }
    }
}
