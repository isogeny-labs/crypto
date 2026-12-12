use std::collections::BTreeSet;
type Z = i64;
type Mat = [Z; 4];
fn mul([a, b, c, d]: Mat, [x, y, z, w]: Mat, m: Z) -> Mat {
    [a * x + b * z, a * y + b * w, c * x + d * z, c * y + d * w].map(|v| v.rem_euclid(m))
}
fn det([a, b, c, d]: Mat) -> Z {
    a * d - b * c
}
fn graphs(n: Z) {
    let mats = |s: Z| {
        (0..n.pow(4))
            .map(|i| std::array::from_fn(|j| i / n.pow(j as u32) % n))
            .filter(move |&m| (det(m) - s) % n == 0)
            .collect::<BTreeSet<Mat>>()
    };
    let sp = mats(1);
    let anti = mats(-1);
    let base = [1 % n, 0, 0, (n - 1) % n];
    let mut orbit = BTreeSet::new();
    let mut todo = vec![base];
    while let Some(a) = todo.pop() {
        if orbit.insert(a) {
            for k in [[1, 1, 0, 1], [1, 0, 1, 1]] {
                todo.push(mul(k, a, n));
            }
        }
    }
    assert_eq!(orbit, anti);
    let count = sp
        .iter()
        .map(|&a| {
            sp.iter()
                .filter(|&&b| mul(b, base, n) == mul(base, a, n))
                .count()
        })
        .sum::<usize>();
    assert_eq!(sp.len() * sp.len(), count * orbit.len());
    let mut expected = n.pow(3);
    for p in [2, 3, 5, 7, 11, 13] {
        if n % p == 0 {
            expected = expected / (p * p) * (p * p - 1);
        }
    }
    assert_eq!(expected as usize, orbit.len());
    println!("d={n} graphs={} stabilizer={count}", orbit.len());
}
fn omega(x: Mat, y: Mat) -> Z {
    x[0] * y[1] - x[1] * y[0] + x[2] * y[3] - x[3] * y[2]
}
fn main() {
    for n in 1..=12 {
        graphs(n);
    }
    let e: [Mat; 4] = std::array::from_fn(|i| std::array::from_fn(|j| Z::from(i == j)));
    let (mut checks, mut weak, mut noncoprime) = (0, 0, 0);
    for d in 1..=12 {
        let u = e[0];
        let v = [0, d, 1, 0];
        assert_eq!(omega(u, v), d);
        for c in 1..=10 {
            for a in -12..=12 {
                for b in -12..=12 {
                    for scale in [1, c, d, c * d] {
                        let (x, y) = (a * scale, b * scale);
                        let block = [1 + x * y, x, y, 1];
                        assert_eq!(det(block), 1);
                        let diff = [x * y, x, y, 0];
                        let image = e.map(|z| {
                            let (s, t) = (omega(z, v), omega(u, z));
                            std::array::from_fn(|i| {
                                d * z[i]
                                    + u[i] * (diff[0] * s + diff[1] * t)
                                    + v[i] * (diff[2] * s + diff[3] * t)
                            })
                        });
                        for i in 0..4 {
                            for j in 0..4 {
                                assert_eq!(omega(image[i], image[j]), d * d * omega(e[i], e[j]));
                            }
                        }
                        let ambient = (0..4)
                            .all(|i| (0..4).all(|j| (image[i][j] - d * e[i][j]) % (c * d) == 0));
                        let strong = diff.iter().all(|s| s % (d * c) == 0);
                        assert_eq!(ambient, strong);
                        if ambient && x * y != 0 {
                            assert_eq!(x * y % (c * d).pow(2), 0);
                            if d % 2 == 0 && c % 2 == 0 {
                                noncoprime += 1;
                            }
                        }
                        if !ambient && x * y != 0 && diff.iter().all(|s| s % c == 0 && s % d == 0) {
                            weak += 1;
                        }
                        checks += 1;
                    }
                }
            }
        }
    }
    assert!(weak > 0 && noncoprime > 0);
    println!(
        "ambient comparisons={checks} shared factor successes={noncoprime} lcm failures={weak}"
    );
}
