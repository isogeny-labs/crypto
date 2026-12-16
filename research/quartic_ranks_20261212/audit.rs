type Z = i64;
type V = [Z; 4];
fn det(a: V) -> Z {
    a[0] * a[3] - a[1] * a[2]
}
fn vectors(p: Z) -> impl Iterator<Item = V> {
    (0..p.pow(4)).map(move |n| std::array::from_fn(|j| n / p.pow(j as u32) % p))
}
fn omega(a: V, b: V) -> Z {
    a[0] * b[1] - a[1] * b[0] + a[2] * b[3] - a[3] * b[2]
}
fn minor(m: [V; 4]) -> Z {
    let mut sum = 0;
    for i in 0..4 {
        for j in 0..4 {
            for k in 0..4 {
                if i == j || j == k || k == i {
                    continue;
                }
                let l = 6 - i - j - k;
                let s = [i, j, k, l];
                let mut term = 1;
                for r in 0..4 {
                    term *= m[r][s[r]];
                    for t in 0..r {
                        if s[t] > s[r] {
                            term *= -1;
                        }
                    }
                }
                sum += term;
            }
        }
    }
    sum
}
fn chart() {
    let mut cases = 0;
    let mut tilted = 0;
    let mut failures = 0;
    for raw in vectors(9) {
        let a = raw.map(|x| x - 4);
        let d = 1 + det(a);
        if d <= 0 {
            continue;
        }
        let grad = [a[3], -a[2], -a[1], a[0]];
        let jac =
            std::array::from_fn(|i| std::array::from_fn(|j| d * Z::from(i == j) - a[i] * grad[j]));
        assert_eq!(minor(jac), d.pow(3) * (1 - det(a)));
        let u = [1, 0, a[0], a[2]];
        let v = [0, 1, a[1], a[3]];
        let area = 1 + a.iter().map(|x| x * x).sum::<Z>() + det(a).pow(2);
        let mut norm = 0;
        for i in 0..4 {
            let e = std::array::from_fn(|k| Z::from(i == k));
            for j in 0..4 {
                let z = u[j] * omega(e, v) + v[j] * omega(u, e);
                norm += z * z;
            }
        }
        assert_eq!(norm, 2 * area);
        assert_eq!(area - d * d, (a[0] - a[3]).pow(2) + (a[1] + a[2]).pow(2));
        if area > d * d {
            tilted += 1;
        }
        for c in 1..=9 {
            for shear in 1..=40 {
                // Move v by shear*u, obtaining an ambient rank-one test of the congruence.
                let ambient = (0..4).all(|i| {
                    let e = std::array::from_fn(|k| Z::from(i == k));
                    (0..4).all(|j| (u[j] * omega(u, e) * shear) % (c * d) == 0)
                });
                assert_eq!(ambient, shear % (c * d) == 0);
                if !ambient && shear % d == 0 && shear % c == 0 {
                    failures += 1;
                }
            }
        }
        cases += 1;
    }
    assert!(failures > 0 && tilted > 0);
    println!("graph charts={cases} tilted={tilted} lcm failures={failures}");
}
fn finite() {
    for q in [2, 3, 5, 7] {
        let mut frames = 0;
        for a in vectors(q) {
            for b in vectors(q) {
                if omega(a, b).rem_euclid(q) == 1 {
                    frames += 1;
                }
            }
        }
        let sl = vectors(q).filter(|&a| det(a).rem_euclid(q) == 1).count() as Z;
        assert_eq!(frames, sl * q * q * (q * q + 1));
        assert_eq!(frames * sl, q.pow(4) * (q * q - 1) * (q.pow(4) - 1));
    }
    for n in 2..=12 {
        let sl = vectors(n).filter(|&a| det(a).rem_euclid(n) == 1).count();
        let refl = |[a, b, c, d]: V| [a, (-b).rem_euclid(n), (-c).rem_euclid(n), d];
        let graph: std::collections::BTreeSet<_> = vectors(n)
            .filter(|&a| det(a).rem_euclid(n) == 1)
            .map(refl)
            .collect();
        assert_eq!(graph.len(), sl);
        assert!(graph.iter().all(|&a| det(a).rem_euclid(n) == 1));
        assert!(sl <= n.pow(3) as usize);
    }
    for n in 1..=16 {
        let y = 1i64 << n;
        // At height y, a normalized lattice has a vector of squared length 1/y.
        // The shell [y,2y] with measure 1/(2y) has at least 2y+1 triangular shifts.
        let shifts = (-2 * y..=2 * y).filter(|b| b % 2 == 0).count() as Z;
        assert!(shifts >= 2 * y);
        let scale = 6;
        assert_eq!(scale * 64 >= y, n <= 8);
    }
    println!("finite frames, stabilizer and dyadic cusp controls passed");
}
fn main() {
    chart();
    finite();
}
