fn main() {
    let mut total = 0;
    let mut poor = 0;
    for n in [8i64, 16, 32, 64, 128, 256] {
        for mode in 0..4 {
            let mut layers = vec![0i128; 2 * n as usize + 1];
            let mut hi = 1;
            for i in -2 * n..=2 * n {
                for j in -2 * n..=2 * n {
                    let r = i.abs().max(j.abs());
                    let h = match mode {
                        0 => 0,
                        1 => (i * j + 2 * i - j).rem_euclid(6),
                        2 => {
                            if r == 2 * n {
                                12
                            } else {
                                0
                            }
                        }
                        _ => r.isqrt(),
                    };
                    let val = 1i128 << h;
                    hi = hi.max(val);
                    layers[r as usize] += val;
                }
            }
            let mut mass = layers[0..=n as usize].iter().sum::<i128>();
            let initial = mass;
            let mut best = None;
            for &shell in &layers[n as usize + 1..] {
                mass += shell;
                if best.is_none_or(|(a, b)| shell * b < a * mass) {
                    best = Some((shell, mass));
                }
            }
            assert!(mass <= 4 * hi * initial);
            let (a, b) = best.unwrap();
            // sum of shell fractions <= log(total/initial), bounded by bit length
            assert!(a * n as i128 <= b * (2 + hi.ilog2() as i128));
            if layers[2 * n as usize] * 2 > mass {
                poor += 1;
            }
            total += 1;
        }
    }
    assert!(poor >= 6);
    println!("{total} nested-square controls, {poor} bad outer boundaries");
    for n in 1..=64i64 {
        let distance = |x: i64| x.abs() + x.abs().min(n);
        for i in -n..=n {
            for j in -n..=n {
                assert!(distance(i + j) <= distance(i) + distance(j));
            }
        }
        assert_eq!(distance(n), 2 * n);
        assert_eq!(distance(2 * n), 3 * n);
        assert_eq!(distance(100 * n), 101 * n);
    }
    println!("64 metric scales, changing-scale homogeneity rejected");
}
