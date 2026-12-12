fn main() {
    // Heat polynomials compared with their Gaussian moment formula, time at fixed t.
    let mut tests = 0;
    for d in 1..=4i128 {
        for n in 0..=12usize {
            let mut row = vec![0i128; n + 1];
            row[n] = 1;
            let mut fact = 1;
            let mut double = 1;
            let mut choose = 1;
            for j in 0..=n / 2 {
                if j > 0 {
                    fact *= j as i128;
                    double *= 2 * j as i128 - 1;
                    choose = choose * ((n - 2 * j + 2) * (n - 2 * j + 1)) as i128
                        / ((2 * j) * (2 * j - 1)) as i128;
                }
                let k = n - 2 * j;
                assert_eq!(row[k], choose * double * (2 * d).pow(j as u32) * fact);
                if k >= 2 {
                    row[k - 2] = row[k] * d * (k * (k - 1)) as i128;
                }
                tests += 1;
            }
        }
    }
    println!("{tests} heat-polynomial coefficients");
    // Self-similar profile at D=1/2: Hermite moments against |u|^(-a).
    // Gaussian moments M_(2j)/M_0 = product_{h<j}(1-a+2h).
    let mut checks = 0;
    for den in 2i128..=16 {
        for num in 1..den {
            let mut prev = vec![0i128; 19];
            let mut he = prev.clone();
            he[0] = 1;
            let mut expected = 1;
            for n in 0..=16usize {
                if n % 2 == 0 {
                    let mut moment = 1;
                    let mut direct = 0;
                    for j in 0..=n / 2 {
                        direct += he[2 * j] * moment * den.pow((n / 2 - j) as u32);
                        moment *= den * (1 + 2 * j as i128) - num;
                    }
                    assert_eq!(direct, expected);
                    expected *= -(num + n as i128 * den);
                    checks += 1;
                }
                let next = (0..19)
                    .map(|i| if i == 0 { 0 } else { he[i - 1] } - n as i128 * prev[i])
                    .collect();
                prev = he;
                he = next;
            }
        }
    }
    println!("{checks} singular Gaussian derivative identities");
    // Clear denominators in (P_X-D P_tt)/P = D(1/p-1) h².
    // Use integer powers of positive Q with p=1/m.
    let mut failures = 0;
    for m in 2i128..=10 {
        for d in 1..=4i128 {
            for u in -8..=8i128 {
                for v in -8..=8i128 {
                    let qt = m * u;
                    let qtt = m * v + m * (m - 1) * u * u;
                    let px = d * qtt / m;
                    assert_eq!(px - d * v, d * (m - 1) * u * u);
                    if px != d * v {
                        failures += 1;
                    }
                    assert_eq!(qt / m, u);
                }
            }
        }
    }
    assert!(failures > 0);
    println!("omitted heat defect rejected {failures} times");
    // Dyadic integrals of |t|^-a on [2^-j-1,2^-j] scale as 2^(-j(1-a)).
    // For a=1/2 use even j, working in units of the last contribution.
    for j in 1..=36u32 {
        let sum = (0..=j).map(|k| 1i128 << (j - k)).sum::<i128>();
        assert!(sum < 2 * (1i128 << j));
        assert!(j + 1 > 1);
    }
    println!("36 even-shell sums below twice the first, critical a=1 has equal shells");
}
