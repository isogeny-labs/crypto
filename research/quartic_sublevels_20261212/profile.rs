fn main() {
    // D in (.117,.119), rho in (.46,.48), C sigma < 1, 2.62 < v < 2.64.
    // Bound pi between 3 and 22/7. sqrt(4 pi D) between 1 and 2.
    assert!(4 * 3 * 117 > 1000 && 4 * 22 * 119 < 4 * 7 * 1000);
    assert!(4 * 117 * 3 > 1000);
    assert!(46_i128.pow(2) * 100 > 4 * 119 * 3 * 10);
    assert!(46_i128.pow(4) * 100 > 100_i128.pow(4));
    assert!(233 * 100 + 48 * 48 < 262 * 100);
    assert!(2001 * 100 + 1001 * 48 < 2620 * 100);
    assert!(151 * 148 < 262 * 100);
    // e^(-u) >= 1-u on the central unit interval, e^u >= u^4/24 outside.
    let mut failed = 0;
    for j in 10..=30 {
        let x = 1i128 << j;
        assert!(4 * 117 * (x + 1) > 2 * 1000);
        let far = 100 + 2 * 24 * 10i128.pow(4);
        let near_sq_den = 64 * (1 + x);
        assert!(far * near_sq_den < x.pow(4));
        // Cap cannot rescue triangle: log(64(1+X)) < X by exp(X) >= X²/2.
        assert!(x * x > 2 * near_sq_den);
        assert!(2 * 264 + 100 < 20 * 100);
        failed += 1;
    }
    println!("{failed} certified triangle failures on the actual capped domain");
    // d^j (1+t²)^(-2) = P_j(t) / (1+t²)^(2+j)
    let mut coeff = [0i128; 6];
    coeff[0] = 1;
    for j in 0..4 {
        let mut next = [0; 6];
        for (i, a) in coeff.into_iter().take(j + 1).enumerate() {
            if i > 0 {
                next[i - 1] += i as i128 * a;
            }
            next[i + 1] += (i as i128 - 2 * (2 + j as i128)) * a;
        }
        coeff = next;
    }
    assert_eq!(coeff, [72, 0, -1008, 0, 840, 0]);
    // (log X/X)^(3/2) <= X^(-5/4) when log X <= X^(1/6).
    // For X in [2^j,2^(j+1)], log X <= j+1.
    let mut decay = 0;
    for j in 36..=120u32 {
        assert!((j as u128 + 1).pow(6) <= 1u128 << j);
        decay += 1;
    }
    assert!(38i128.pow(6) < 2 * 37i128.pow(6));
    println!("four profile derivatives, {decay} dyadic integrability comparisons");
    // Heat power cancellation and wavenumber optimum with denominators cleared.
    let (mut count, mut wrong, mut missing) = (0, 0, 0);
    for i in 1..=12i128 {
        for n in 1..=12i128 {
            for b in -3..=3i128 {
                if i * n <= b * b {
                    continue;
                }
                for k in 1..=8i128 {
                    let cost = i + 2 * b * k + n * k * k;
                    let v = 7;
                    let lam = 11;
                    let num = k * v;
                    let den = num + cost;
                    for h in -3..=3i128 {
                        for j in -3..=3i128 {
                            // lam*ell = k*v*(j+(1-sigma)/sigma*h^2)
                            let heat = k * v * (num * j + (den - num) * h * h);
                            assert_eq!(heat, num * (k * v * j + cost * h * h));
                            wrong += usize::from(
                                heat != num * (k * v * j + (i - 2 * b * k + n * k * k) * h * h),
                            );
                            missing += usize::from(
                                heat != num * (k * v * j + cost * h * h - k * v * (j - h * h)),
                            );
                            assert_eq!(
                                lam * (cost - 2 * b * k).pow(2) - 4 * lam * i * n * k * k,
                                lam * (i - n * k * k).pow(2)
                            );
                            count += 1;
                        }
                    }
                }
            }
        }
    }
    assert!(wrong > 0 && missing > 0);
    println!("{count} powered stress substitutions, {wrong} wrong mixed signs, {missing} omitted derivative failures");
}
