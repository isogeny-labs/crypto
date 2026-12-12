use std::collections::HashSet;
type Vec2 = [i64; 2];
type H = (Vec2, Vec2, i64);
fn det(x: Vec2, y: Vec2) -> i64 {
    x[0] * y[1] - x[1] * y[0]
}
fn add(x: Vec2, y: Vec2, p: i64) -> Vec2 {
    [(x[0] + y[0]) % p, (x[1] + y[1]) % p]
}
fn ell(x: Vec2, p: i64) -> Vec2 {
    [(x[0] + x[1]) % p, x[1]]
}
fn mul((u, v, z): H, (a, b, t): H, p: i64) -> H {
    (
        add(u, a, p),
        add(v, b, p),
        (z + t + det(v, a)).rem_euclid(p),
    )
}
fn act((u, v, z): H, s: Vec2, p: i64) -> (Vec2, i64) {
    (add(s, u, p), (z + det(v, s)).rem_euclid(p))
}
// Images of the two dual basis vectors. Ignore diagonal translations.
fn columns((u, v, z): H, p: i64) -> (Vec2, Vec2, i64, i64) {
    (u, v, z, (z + det(u, v)).rem_euclid(p))
}
fn heisenberg(p: i64, field: i64) {
    let mut orbit = HashSet::new();
    let mut mats = vec![];
    let vecs: Vec<_> = (0..p * p).map(|n| [n % p, n / p]).collect();
    for &u in &vecs {
        for &v in &vecs {
            mats.push((u, v, 0));
            for z in 0..p {
                let g = (u, v, z);
                let (a, b, c, d) = columns(g, p);
                assert_eq!((c - d + det(a, b)).rem_euclid(p), 0);
                orbit.insert((a, b, c, d));
            }
        }
    }
    assert_eq!(orbit.len() as i64, p.pow(5));
    let a = ([1, 0], [0, 0], 0);
    let b = ([0, 0], [0, 1], 0);
    assert_ne!(mul(a, b, p), mul(b, a, p));
    let pow = |x: i64, n: i64| (0..n).fold(1, |acc, _| acc * x % field);
    let root = (2..field).find(|&x| pow(x, p) == 1).unwrap();
    // The q^4 shift-modulation matrices are a basis of End by Fourier orthogonality.
    for &v in &vecs {
        let sum: i64 = vecs
            .iter()
            .map(|&s| pow(root, det(v, s).rem_euclid(p)))
            .sum();
        assert_eq!(sum % field, if v == [0, 0] { p * p % field } else { 0 });
    }
    for &g in &mats {
        for &s in &vecs {
            let (x, k) = act(g, s, p);
            assert_eq!(
                (ell(x, p), k),
                act((ell(g.0, p), ell(g.1, p), 0), ell(s, p), p)
            );
            for &h in &[a, b, ([1, 2], [2, 1], 1)] {
                let (y, l) = act(h, s, p);
                let (r, t) = act(g, y, p);
                assert_eq!(act(mul(g, h, p), s, p), (r, (l + t) % p));
            }
        }
    }
    println!(
        "H order={} splitting field={field} operator basis={}",
        orbit.len(),
        mats.len()
    );
}
fn main() {
    for (p, field) in [(3i64, 7), (5, 11)] {
        let mut lines = vec![];
        for i in 0..6 {
            for mut k in 0..p.pow(5 - i) {
                let mut x = [0; 6];
                x[i as usize] = 1;
                for z in &mut x[i as usize + 1..] {
                    *z = k % p;
                    k /= p;
                }
                lines.push(x);
            }
        }
        let mut counts = [[0i64; 3]; 3];
        let mut reps = counts;
        for a in &lines {
            for b in &lines {
                let mut m = 0;
                let mut canonical = true;
                for j in 0..2 {
                    if a[j + 4] != 0 {
                        m += 1;
                        canonical &= a[j] == 0;
                    } else if b[j + 4] != 0 {
                        m += 1;
                        canonical &= b[j] == 0;
                    }
                }
                let r = if m == 0 {
                    0
                } else if (a[4] * b[5] - a[5] * b[4]) % p == 0 {
                    1
                } else {
                    2
                };
                counts[r][m] += 1;
                reps[r][m] += i64::from(canonical);
            }
        }
        for r in 0..3 {
            for m in 0..3 {
                assert_eq!(counts[r][m], reps[r][m] * p.pow(m as u32));
            }
        }
        assert!(reps[0][0] > 0 && reps[1][1] > 0 && reps[1][2] > 0);
        assert_eq!(reps[2][2], (p + 1) * p * p * p.pow(5));
        let mut single = 0;
        let mut pairs = 0;
        for mut n in 0..p.pow(4) {
            let [a, b, c, d] = std::array::from_fn(|_| {
                let u = n % p;
                n /= p;
                u
            });
            if (a * d - b * c).rem_euclid(p) != 1 {
                continue;
            }
            let fixed = lines
                .iter()
                .filter(|x| {
                    let y = (a * x[0] + b * x[1]) % p;
                    let z = (c * x[0] + d * x[1]) % p;
                    if x[2..].iter().any(|&i| i != 0) {
                        y == x[0] && z == x[1]
                    } else {
                        (y * x[1] - z * x[0]) % p == 0
                    }
                })
                .count() as i64;
            single += fixed;
            pairs += fixed * fixed;
        }
        let size = p * (p * p - 1);
        let f = (p.pow(4) - 1) / (p - 1);
        assert_eq!(single, size * (2 * f + 1));
        assert_eq!(pairs, size * ((2 * p + 1) * f * f + 6 * f + 2));
        // -I on the second block fixes every first-block orbit on singles.
        let scalar = lines
            .iter()
            .filter(|x| x[..2] == [0, 0] || x[2..] == [0, 0, 0, 0])
            .count();
        assert!(scalar < lines.len());
        println!(
            "q={p} old={reps:?} block single={} pair={}",
            single / size,
            pairs / size
        );
        heisenberg(p, field);
    }
}
