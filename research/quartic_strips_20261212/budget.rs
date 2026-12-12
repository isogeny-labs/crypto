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
    let t = 1000;
    assert!(12 * 273 * (c + 1) < 10 * t * z && 12 * 327 * c > 10 * t * z);
    assert!(327 * (c + 1) < t * z && 328 * c > t * z);
    assert!(250 < 302 && (root(5) + 1 + z / 10) * 25 < 84 * z);
    assert!(40 * lo > 13 * z && 151 * hi < 50 * z && 5 * hi < 4 * z);
    assert_eq!(80 - 3, 68 + 3 * 3);
    assert!(640 * 15 < 10000 - 14 * 15 && 678 * 30 > 20000 + 14 * 15);
    assert!(690 * 14 < 10000 - 13 * 14 && 730 * 14 > 10000 + 13 * 14);
    for (v, e, j, a, low) in [
        (2380, 273, 355, 1653, 14677624),
        (2500, 327, 410, 1659, 14734352),
    ] {
        assert!(4 * v <= 10 * t && 4 * 2501 > 10 * t && 7 * v < 20 * t);
        assert!(
            (4 * z + s + 1) * v < 8 * metric * t
                && (4 * z + s + 1) * e * (c + 1) < 4 * metric * t * z
        );
        assert!(93 * v * z + (40 * hi - 13 * z) * t < 240 * t * z && 352 * v < 906 * t);
        assert!(2 * e < t && v * hi < 2 * t * z);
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
            assert!(100000 * b > 14675 * u && 139 * u / 75 > 2 * u - b);
            if v == 2500 {
                assert!(90177098 * u < (u - k) * 100000000 && (u - k) * 100000000 < 90177099 * u);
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
                    assert!(y > 7 * x / 9 && 678 * y * divisor < 10000 * u);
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
            println!("v {v}/1000, delta {d}/{z}: margins in ppm, eight {}, bridge {}, intermediate mean {}, short {}, extreme {}",ppm(eight(near)),ppm(trans),ppm(middle(u/25)+u/25),ppm(short),ppm(4*beta/3-u));
        }
    }
    println!("both lists pass, endpoint 0.14734352 < b < 0.14734353");
}
