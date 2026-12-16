//! Finite checks for the endpoint c=p+1. Pure integer arithmetic.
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
fn main() {
    at_2963();
    check();
    control();
}
#[test]
fn actual_orders() {
    check();
}
#[test]
fn positive_controls() {
    control();
}
