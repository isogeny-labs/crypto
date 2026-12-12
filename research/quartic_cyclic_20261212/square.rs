fn terms(members: &[(usize, i128)], x: [i128; 7], bad_center: bool) -> [i128; 16] {
    let mut out = [0; 16];
    for &(m, w) in members {
        for (i, s) in out.iter_mut().enumerate() {
            if i & m != i {
                continue;
            }
            let mut t = w;
            for (j, xj) in x.into_iter().enumerate() {
                if m >> j & 1 != 0 {
                    t *= if i >> j & 1 != 0 || bad_center && j >= 4 {
                        xj
                    } else {
                        1 - xj
                    };
                }
            }
            *s += t;
        }
    }
    out
}
fn main() {
    let mut tested = 0;
    for seed in 0..=12usize {
        let list = (1..128usize)
            .filter(|m| (m & 15).count_ones() == 2 && (m * 13 + seed) % 17 < 11)
            .map(|m| (m, 8i128 >> (m >> 4).count_ones()))
            .collect::<Vec<_>>();
        let total: i128 = list.iter().map(|t| t.1).sum();
        let expected = 25 * 8 * total;
        let (mut exact, mut wrong) = (0, 0);
        for mask in 0..128usize {
            let x = std::array::from_fn(|j| if mask >> j & 1 != 0 { 3 } else { 0 });
            let weight = 2i128.pow(7 - mask.count_ones());
            for bad in [false, true] {
                let term = terms(&list, x, bad);
                let value: i128 = term.into_iter().map(|t| t * t).sum();
                if bad {
                    wrong += value * weight;
                } else {
                    exact += value * weight;
                }
            }
            tested += 1;
        }
        assert_eq!(exact, expected * 3i128.pow(7));
        assert_ne!(exact, wrong);
    }
    println!("{tested} exact mixed-square evaluations on 13 truncated families, all uncentered variants rejected");
    // Independent auxiliary bad-factor expansion for the full reciprocal product.
    let primes = [101, 103, 107, 109];
    let denominator: i128 = primes.iter().map(|q| 2 * q + 1).product();
    let mut worst = denominator;
    for mut code in 0..7usize.pow(4) {
        let x: [i128; 4] = std::array::from_fn(|_| {
            let y = code % 7;
            code /= 7;
            y as i128
        });
        let mut sum = 0;
        for d in 0..16 {
            let mut term = 1;
            for j in 0..4 {
                term *= if d >> j & 1 == 0 {
                    2 * primes[j]
                } else {
                    1 - x[j]
                };
            }
            sum += term;
        }
        let fact: i128 = (0..4).map(|j| 2 * primes[j] + 1 - x[j]).product();
        assert_eq!(sum, fact);
        worst = worst.min(sum);
    }
    assert!(worst * 8 > denominator * 7);
    // Identity on one plane, two copies of an irreducible determinant-one block.
    let mut small = 1;
    let mut big = 1;
    for q in primes {
        let trace = (0..q)
            .find(|a| (0..q).all(|t| (t * t - a * t + 1) % q != 0))
            .unwrap();
        assert!(trace < q);
        let x = (q * q - 1) / (q - 1);
        assert_eq!(q + 1 - x, 0);
        small *= 2 * q + 1 - x;
        big *= 2 * q + 1;
    }
    assert!(16 * small < big);
    println!("2401 bounded bad-factor patterns exceed 7/8 of total, four noncyclic blocks fall below 1/16");
    // Check the Cauchy step with a rare auxiliary and two bad core primes.
    let list = vec![
        (3, 202),
        (3 | 16, 1),
        (5, 202),
        (5 | 16, 1),
        (12, 202),
        (12 | 16, 1),
    ];
    let mut count = 0;
    for a in 0..=15 {
        for b in 0..=15 {
            for c in 0..=6 {
                let t = terms(&list, [a, b, 0, 0, c, 0, 0], false);
                let sum: i128 = t.iter().sum();
                assert_eq!(sum, 3 * (203 - c));
                assert!(4 * t.iter().map(|s| s * s).sum::<i128>() >= sum * sum);
                count += 1;
            }
        }
    }
    println!("{count} retained-subset and Cauchy comparisons");
}
