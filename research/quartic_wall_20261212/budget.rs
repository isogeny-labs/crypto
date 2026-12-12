fn main() {
    let z = 1_000_000_000i128;
    let root = |n: i128| {
        let k = (n * z * z).isqrt();
        assert!(k * k < n * z * z && (k + 1) * (k + 1) > n * z * z);
        k
    };
    let s = root(2);
    let poly = |c: i128| {
        let w = c * (c - 2 * z);
        4 * w * w - 5 * w * z * z - 25 * z.pow(4)
    };
    let c = 3_049_863_657i128;
    assert!(poly(c) < 0 && poly(c + 1) > 0 && 3 * (c + 1) < 3 * z + root(39));
    assert!(3 * (c + 1) < 10 * z);
    let lo = z * z / (c + 1);
    let hi = z * z / c + 1;
    let metric = 21 * z / 10;
    let t = 10000;
    assert!(640 * 15 < 10000 - 14 * 15 && 676 * 30 > 20000 + 14 * 15);
    assert!(690 * 14 < 10000 - 13 * 14 && 730 * 14 > 10000 + 13 * 14);
    assert!(5 * hi < 4 * z && 151 * hi < 50 * z && 40 * lo > 13 * z);
    assert!((root(5) + 1 + z / 10) * 25 < 84 * z);
    for (v, e, j, a, low) in [
        (25700, 3500, 440, 1663, 14767646),
        (26088, 4000, 460, 1665, 14786166),
    ] {
        assert!(v * hi < 2 * t * z && e * 2 < t);
        assert!(
            (4 * z + s + 1) * v < 8 * metric * t
                && (4 * z + s + 1) * e * (c + 1) < 4 * metric * t * z
        );
        // Line at equality by choice of support v. Plane, line and higher unipotent range powers.
        assert!(2 * v > 5 * t);
        assert!(7 * v < 20 * t && 5 * hi * v < 10 * z * t);
        // Old common-multiple method at the trial radius, using E<=exp(.4T).
        let old = 93 * v * z + (40 * hi - 13 * z) * t < 240 * t * z && 352 * v < 906 * t;
        assert_eq!(old, v == 25700);
        assert_eq!(14 * e * (c + 1) < 15 * t * z, old);
        assert!(11 * e * (c + 1) < 15 * t * z);
        // Three exceptional primes. Use a common factor 5/4 on log U.
        assert!(5 * hi + 8 * z < 10 * z);
        assert!(5 * hi * v + 8 * z * v < 5 * z * (17 * v / 10 + t));
        assert!(2 * v + 4 * 676 < 6 * t);
        assert!(2 * v - 2 * 3 * 640 < 5 * t && (17 * v + 9) / 10 + 2 * 3 * 676 < 5 * t);
        assert!(2 * v - 2 * 640 > 5 * t);
        assert!(3 * (t - 4 * a) > t && t > 6 * a && t / 2 > 2 * a);
        assert!(t - 4 * a < 3400);
        println!(
            "axis {v}/{t}: small, triple main and triple error slacks {} {} {} ppm",
            (6 * t - 2 * v - 4 * 676) * 100,
            (5 * t - 2 * v + 6 * 640) * 100,
            (5 * t - (17 * v + 9) / 10 - 6 * 676) * 100
        );
        for d in [lo, hi] {
            let gain = if d == lo { v * d / t } else { v * d / t + 1 };
            let den = 11 * z - gain;
            let u = den * 4 * z * 7 * 11 * 9 * 500000;
            let b = u / (2 * den) * 3 * z;
            let k = u / den * z;
            let seven = |y: i128| {
                assert_eq!(y % z, 0);
                (10 * z - gain) * (y / z)
            };
            assert_eq!(3 * u / 2 - seven(b), b);
            assert_eq!(u - k, seven(k));
            assert!(low * u < b * 100000000 && b * 100000000 < (low + 1) * u);
            assert!(100000 * b > 14765 * u && 139 * u / 75 > 2 * u - b);
            if v == 26088 {
                assert!(90142555 * u < (u - k) * 100000000 && (u - k) * 100000000 < 90142556 * u);
            }
            let near = j * u / 20000;
            let alpha = a * u / 10000;
            let beta = 862 * u / 1000;
            let eight = |x: i128| u - (6 * t - e) * (b - 333 * x / 250) / t - 25 * x / 3;
            let middle = |x: i128| 142 * u / 1000 - 85 * x / 100;
            let trans = u / 7 + 2 * near / 9;
            let short = 8 * alpha / 9;
            assert!(trans > b && short > b && 8 * 16421 * u / 900000 < b);
            for divisor in [100, 22] {
                for x in [0, near] {
                    let y = b - 333 * x / 250;
                    assert!(y > 7 * x / 9 && 676 * y * divisor < 10000 * u);
                    assert_eq!(y + 4 * x / 3, b + x / 750);
                    assert!(
                        eight(x) > b
                            && 3 * u / 2 - seven(y) - 25 * x / 3 >= b + 3 * x
                            && 2 * u - 10 * y - 58 * x / 9 > b
                    );
                }
                for x in [near, u / 25] {
                    assert!(u / 7 + 2 * x / 9 > b);
                }
                for x in [u / 25, alpha] {
                    let y = middle(x);
                    assert!(y > 0 && 73 * y * divisor < 1000 * u);
                    assert!(y + x > b && u - 6 * y - 5 * x > b && 3 * u / 2 - 10 * y - 5 * x > b);
                }
                assert!(u + alpha + 7 * u / divisor < 2 * u - b);
                let h = 21 * u / 25;
                for x in [beta, h] {
                    for cost in [5 * u / 2 - 277 * x / 250, 2 * u - x / 2, 3 * u / 2] {
                        assert!(cost < 2 * u - b);
                    }
                }
                for cost in [
                    3 * u - 4 * beta / 3,
                    3 * u - 29 * h / 20 + 21 * 3 * u / 2000,
                    u + h + 7 * u / 1000,
                    u + beta + 7 * u / 1000 - u / 50,
                    u / 2 + beta + 13 * u / 1000,
                    beta + 25 * u / 1000,
                ] {
                    assert!(cost < 2 * u - b);
                }
            }
            let ppm = |x: i128| (x - b) * 1000000 / u;
            println!("v {v}/10000, delta {d}/{z}: margins in ppm, eight {}, bridge {}, intermediate mean {}, short {}, extreme {}",ppm(eight(near)),ppm(trans),ppm(middle(u/25)+u/25),ppm(short),ppm(4*beta/3-u));
        }
    }
    println!("both lists pass, endpoint 0.14786166 < b < 0.14786167");
}
