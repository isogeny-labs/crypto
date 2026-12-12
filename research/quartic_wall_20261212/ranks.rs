type V = [i64; 4];
fn pair(a: V, b: V) -> i64 {
    (a[0] * b[1] - a[1] * b[0] + a[2] * b[3] - a[3] * b[2]).rem_euclid(3)
}
fn main() {
    let vs: Vec<V> = (0..81)
        .map(|i| std::array::from_fn(|k| i / 3i64.pow(k as u32) % 3))
        .collect();
    let mut ell = vec![];
    for &a in &vs {
        if a[2] != 0 || a[3] != 0 {
            continue;
        }
        for &b in &vs {
            if b[2] != 0 || b[3] != 0 || pair(a, b) != 1 {
                continue;
            }
            ell.push([1, 2].map(|s| {
                vs.iter()
                    .filter(|x| {
                        x[2] == 0
                            && x[3] == 0
                            && (0..2).all(|k| (x[0] * a[k] + x[1] * b[k] - s * x[k]) % 3 == 0)
                    })
                    .count() as i64
            }));
        }
    }
    assert_eq!(ell.len(), 24);
    let mut stats = [0; 3];
    let mut neg = 0;
    let mut failed = 0;
    for &a in &vs {
        for &b in &vs {
            if pair(a, b) != 1 {
                continue;
            }
            let rest: Vec<V> = vs
                .iter()
                .copied()
                .filter(|&x| pair(x, a) == 0 && pair(x, b) == 0)
                .collect();
            for &c in &rest {
                for &d in &rest {
                    if pair(c, d) != 1 {
                        continue;
                    }
                    let g = [a, b, c, d];
                    let f = [1, 2].map(|s| {
                        vs.iter()
                            .filter(|x| {
                                (0..4).all(|i| {
                                    ((0..4).map(|j| x[j] * g[j][i]).sum::<i64>() - s * x[i]) % 3
                                        == 0
                                })
                            })
                            .count() as i64
                    });
                    let r = (f[0] + f[1] - 2) / 2;
                    let ty = match *f.iter().max().unwrap() {
                        81 => 2,
                        27 => 1,
                        _ => 0,
                    };
                    assert!(r <= [8, 13, 40][ty]);
                    stats[ty] += 1;
                    if f[1] == 27 && f[0] == 1 {
                        neg += 1;
                    }
                    let mut single = 0;
                    let mut double = 0;
                    for h in &ell {
                        let lines = (f[0] * h[0] + f[1] * h[1] - 2) / 2;
                        single += lines;
                        double += lines * lines;
                    }
                    assert_eq!((single % 24, double % 24), (0, 0));
                    assert_eq!(single / 24, 2 * r + 1);
                    assert!(double / 24 <= 7 * r * r + 6 * r + 2);
                    if ty == 0 && single / 24 > 12 {
                        failed += 1;
                    }
                    for (deleted, bound) in [
                        (1, 1),
                        (single / 24, 6 * 3i64.pow(1 + ty as u32)),
                        (double / 24, 19 * 3i64.pow(3 + 2 * ty as u32)),
                    ] {
                        assert!(deleted <= bound);
                    }
                }
            }
        }
    }
    assert_eq!(stats.iter().sum::<i32>(), 51840);
    assert!(neg > 0 && failed > 0);
    println!("rejected single cap 12 on {failed} actions");
    println!("Sp4(3) ordinary, exceptional nonscalar and scalar {stats:?}, negative rank-one cases {neg}");
    let qs = [3i64, 5, 7];
    let m = qs.iter().product::<i64>();
    // For the transvection x -> x+y, fixed vectors have y=0.
    let mut count = 0;
    for x in 0..m {
        for z in 0..m {
            for t in 0..m {
                if qs.iter().all(|q| x % q != 0 || z % q != 0 || t % q != 0) {
                    count += 1;
                }
            }
        }
    }
    let predicted = qs.iter().map(|q| q.pow(3) - 1).product::<i64>();
    let index = qs.iter().map(|q| q.pow(4) - 1).product::<i64>();
    assert_eq!(count, predicted);
    assert!(2 * count > m.pow(3) && index < m.pow(4) && index < 2 * m * count);
    let mixed = (0..m)
        .find(|x| x % 3 == 1 && x % 5 == 4 && x % 7 == 1)
        .unwrap();
    assert_eq!(mixed * mixed % m, 1);
    assert!(mixed != 1 && mixed != m - 1);
    println!("modulus {m}, primitive fixed {count}, index {index}, mixed scalar {mixed}");
}
