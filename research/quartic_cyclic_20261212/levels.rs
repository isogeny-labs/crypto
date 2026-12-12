fn divisors(mask: usize) -> impl Iterator<Item = usize> {
    (0..=mask).filter(move |i| i & mask == *i)
}
fn main() {
    let primes = [7, 11, 13, 17, 19, 23, 29, 31i128];
    let prod = |m: usize| {
        primes
            .iter()
            .enumerate()
            .filter(|(i, _)| m >> i & 1 == 1)
            .map(|(_, q)| q)
            .product::<i128>()
    };
    let max = (1 << primes.len()) - 1;
    let wt = |m: usize| prod(max ^ m) << (max ^ m).count_ones();
    let full = primes.iter().map(|q| 2 * q + 1).product::<i128>();
    assert_eq!(full, (0..=max).map(wt).sum::<i128>());
    let mut tests = 0;
    for bits in 5..=17 {
        let family = (0..=max)
            .filter(|&m| prod(m) <= 1 << bits)
            .collect::<Vec<_>>();
        let sum = family.iter().map(|&m| wt(m)).sum::<i128>();
        let moment = primes
            .iter()
            .map(|q| full / (2 * q + 1) * (128 - q.leading_zeros()) as i128)
            .sum::<i128>();
        assert!((full - sum) * bits <= moment);
        assert!(2 * sum > full);
        let mut by_div = 0;
        for e in 0..=max {
            let inc = family
                .iter()
                .filter(|&&m| e & m == e)
                .map(|&m| wt(m))
                .sum::<i128>();
            assert!(inc * (prod(e) << e.count_ones()) <= 2 * sum);
            let phi = primes
                .iter()
                .enumerate()
                .filter(|(j, _)| e >> j & 1 == 1)
                .map(|(_, q)| q - 1)
                .product::<i128>();
            by_div += inc * inc * phi;
            tests += 1;
        }
        let mut pairs = 0;
        for &m in &family {
            for &n in &family {
                pairs += prod(m & n) * wt(m) * wt(n);
            }
        }
        assert_eq!(by_div, pairs);
    }
    println!("13 truncated Euler sums and gcd moments, {tests} weighted divisor comparisons");
    let mut pairs = 0;
    for m in 0..=max {
        for n in 0..=max {
            let mut direct = 0;
            for a in divisors(m) {
                for b in divisors(n) {
                    let l = prod(a | b);
                    // ab/[a,b]^2=1/product of primes in the symmetric difference.
                    let num = prod(a) * prod(b);
                    assert_eq!(num * prod(a ^ b), l * l);
                    direct += prod(max) / prod(a ^ b);
                }
            }
            let local = primes
                .iter()
                .enumerate()
                .map(|(j, &q)| match ((m >> j) & 1) + ((n >> j) & 1) {
                    0 => q,
                    1 => q + 1,
                    _ => 2 * (q + 1),
                })
                .product::<i128>();
            assert_eq!(direct, local);
            pairs += 1;
        }
    }
    println!("{pairs} ordered pairs of radical sets, exact line sums including overlaps");
    let mut count = 0;
    for q in 7..=200i128 {
        for d in [4, 5] {
            let f = (q.pow(d + 1) - 1) / (q - 1);
            for copies in 1..=2 {
                let expanded = if copies == 1 {
                    f + 1
                } else {
                    f * f + 2 * f + 1
                };
                assert_eq!(expanded, (1 + f).pow(copies));
                assert!(q * expanded <= (q + 4) * q.pow(d * copies));
                if copies == 2 {
                    assert!(q * (4 * f * f) > (q + 4) * q.pow(d * copies));
                }
                count += 1;
            }
        }
    }
    println!("{count} exact local deletion bounds, naive factor four outside budget");
}
