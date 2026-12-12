fn main() {
    let u = 1_000_000i128;
    let (a, b, c, d) = (1_414_213i128, 1_414_214i128, 2_236_067i128, 2_236_068i128);
    assert!(a * a < 2 * u * u && b * b > 2 * u * u && c * c < 5 * u * u && d * d > 5 * u * u);
    // U=2+1/sqrt(2) and A=1+2sqrt(5).
    assert!(4 * u + b < u + 2 * c);
    // Odd quotient with displacement at sqrt(2)/10 times log M.
    assert!(b * (2 * d + 2 * u) < 10 * u * u);
    // delta = sqrt(2)/A. Rational enclosures for both radicals.
    assert!(a * 10000 > 2584 * (u + 2 * d) && b * 10000 < 2585 * (u + 2 * c));
    for n in [2584i128, 2585] {
        let m = 10000;
        let den = 11 * m - 2 * n;
        // b0=3m/(2den), kappa=(m-2n)/den. Exact affine balances.
        let unit = 2 * den;
        let power = 3 * m;
        let log = 2 * (m - 2 * n);
        assert_eq!(power * den, 3 * unit * m / 2);
        assert_eq!(log * den, unit * (m - 2 * n));
        assert!(7 * power > unit);
        assert!(1000 * unit > 6900 * power && 2 * unit > 11 * power);
        assert!(power * 100000 > 14307 * unit && power * 100000 < 14309 * unit);
        assert!(log > 0 && log < unit);
        assert!(2 * n < m && 4 * n > m);
        // 1 - b*(6-1/10)>b and raising b fails the weight-seven inequality.
        assert!(10 * unit > 69 * power);
        assert!((power + 1) * den > 3 * unit * m / 2);
        // Simultaneous 4 beta/3 >= 1 + b and beta <= 1 - b.
        assert!(3 * (unit + power) > 4 * (unit - power));
    }
    assert!(
        69 * 100 < 7 * 1000 && 64 * 15 * 10 + 14 * 15 < 10000 && 69 * 15 * 10 - 14 * 15 > 10000
    );
    println!("delta in (0.2584,0.2585), b in (0.14307,0.14309)");
    let primes = [7u128, 11, 13, 17, 19];
    let fam: Vec<_> = (0u32..32).filter(|n| n.count_ones() == 2).collect();
    let mut terms = 0;
    let mut diagonal = 0;
    for &s in &fam {
        for &t in &fam {
            let prod = |x: u32| {
                primes
                    .iter()
                    .enumerate()
                    .filter(|(i, _)| x & (1 << i) != 0)
                    .map(|(_, p)| *p)
                    .product::<u128>()
            };
            let (one, two) = (prod(s ^ t), prod(s & t));
            let r = prod(s | t);
            assert_eq!(one * two, r);
            assert_eq!(prod(s) * prod(t), r * two);
            let old = one.pow(3) * two.pow(7);
            let first = one.pow(2) * two.pow(7);
            let second = one.pow(3) * two.pow(6);
            assert_eq!(first * second * r, old * old);
            assert!(first.min(second).pow(2) * r <= old.pow(2));
            if s == t {
                diagonal += two;
                assert!(prod(s) * prod(t) > r);
                assert!(old > (prod(s) * prod(t)).pow(3));
            }
            for i in 0..32 {
                if i & !(s & t) != 0 {
                    continue;
                }
                for x in 0..32 {
                    if x & !(s ^ i) != 0 {
                        continue;
                    }
                    for y in 0..32 {
                        if y & !(t ^ i) != 0 {
                            continue;
                        }
                        let mut high = 1u128;
                        for (j, &p) in primes.iter().enumerate() {
                            let e = 2 * ((i >> j) & 1) + ((x >> j) & 1) + ((y >> j) & 1);
                            if e != 0 {
                                high *= p.pow(4 * e - 1);
                            }
                            // Local inequality after multiplying all exponents by ten.
                            let full = ((s >> j) & 1) + ((t >> j) & 1);
                            let cost = |k: u32| if k == 0 { 0 } else { 40 * k - 11 };
                            assert!(cost(e) <= cost(full));
                            assert_eq!(cost(full), 29 * full + 11 * u32::from(full == 2));
                        }
                        assert!(high <= old);
                        terms += 1;
                    }
                }
            }
        }
    }
    println!("pairs=100 monomials={terms} diagonal gcd sum={diagonal}");
}
