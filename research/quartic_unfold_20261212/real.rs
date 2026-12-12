type Z = i64;
type V = [Z; 4];
fn dot(a: V, b: V) -> Z {
    (0..4).map(|i| a[i] * b[i]).sum()
}
fn omega(a: V, b: V) -> Z {
    dot(a, [b[1], -b[0], b[3], -b[2]])
}
fn real() {
    let basis: [V; 4] = std::array::from_fn(|i| std::array::from_fn(|j| Z::from(i == j)));
    let vectors: Vec<V> = (0..625)
        .map(|n| std::array::from_fn(|j| n / 5i64.pow(j as u32) % 5 - 2))
        .collect();
    let (mut n, mut tilted) = (0, 0);
    for &u in &vectors {
        for &v in &vectors {
            let p = omega(u, v);
            if p <= 0 {
                continue;
            }
            let minor = |i: usize, j: usize| u[i] * v[j] - u[j] * v[i];
            let [a, b, c, d, e, f] = [
                minor(0, 1),
                minor(0, 2),
                minor(0, 3),
                minor(1, 2),
                minor(1, 3),
                minor(2, 3),
            ];
            let pos = (b - e).pow(2) + (c + d).pow(2);
            let neg = (a - f).pow(2) + (b + e).pow(2) + (c - d).pow(2);
            assert_eq!(a * f - b * e + c * d, 0);
            assert_eq!(neg - pos, p * p);
            let area = dot(u, u) * dot(v, v) - dot(u, v).pow(2);
            assert_eq!(pos + p * p, area);
            let project =
                |x: V| -> V { std::array::from_fn(|i| u[i] * omega(x, v) + v[i] * omega(u, x)) };
            let cols = basis.map(project);
            for i in 0..4 {
                let x = cols[i];
                assert_eq!(project(x), x.map(|t| p * t));
                for j in 0..4 {
                    let gram: Z = cols.iter().map(|w| w[i] * w[j]).sum();
                    let orth = dot(v, v) * u[i] * u[j] + dot(u, u) * v[i] * v[j]
                        - dot(u, v) * (u[i] * v[j] + v[i] * u[j]);
                    assert_eq!(gram, orth);
                }
            }
            let frob: Z = cols.iter().map(|&w| dot(w, w)).sum();
            assert_eq!(frob, 2 * area);
            if area > p * p {
                assert_ne!(frob, 2 * p * p);
                tilted += 1;
            }
            n += 1;
        }
    }
    println!("positive frames={n} nonorthogonal={tilted}");
}
fn cusp() {
    let (mut cases, mut lower, mut upper) = (0, 0, 0);
    // T=[[1,j/2],[0,y]], det-one normalization cancels in conjugation.
    for j in -1i64..=1 {
        for y in 1i64..=4 {
            for r in 2i64..=5 {
                for m in 1i64..=4 {
                    let bound = 2 * r;
                    let good = |a: Z, b: Z, c: Z, d: Z| {
                        if a + d == 0 || [a, b, c, d].iter().any(|x| x % m != 0) {
                            return false;
                        }
                        let height = [
                            (4 * a + 2 * j * c) * y,
                            4 * b + 2 * j * (d - a) - j * j * c,
                            4 * y * y * c,
                            (4 * d - 2 * j * c) * y,
                        ];
                        height.iter().all(|x| x.abs() <= 4 * y * r)
                    };
                    let mut direct = [0, 0];
                    let mut completion = [0, 0];
                    for c in -r..=r {
                        for a in -bound..=bound {
                            for d in -bound..=bound {
                                let product = (1 + a) * (1 + d) - 1;
                                let idx = usize::from(c != 0);
                                let window = (y + 3) * r;
                                for b in -window..=window {
                                    if b * c == product && good(a, b, c, d) {
                                        direct[idx] += 1;
                                    }
                                }
                                if c != 0 && product % c == 0 && good(a, product / c, c, d) {
                                    completion[1] += 1;
                                }
                            }
                        }
                    }
                    if m <= 2 {
                        completion[0] = 2 * (y * r / m) + 1;
                    }
                    assert_eq!(direct, completion);
                    upper += direct[0];
                    lower += direct[1];
                    cases += 1;
                }
            }
        }
    }
    assert!(lower > 0 && upper > 0);
    // Negative repeated diagonal at level 2. Count upper shifts in each dyadic height strip.
    for power in 1..=12 {
        let y = 1i64 << power;
        let moves = (-3 * y..=3 * y)
            .filter(|b| b % 2 == 0 && b.abs() <= 2 * y)
            .count() as Z;
        assert!(moves > 2 * y);
    }
    println!("reduced boxes={cases} nonzero lower={lower} triangular={upper}");
}
fn main() {
    real();
    cusp();
}
