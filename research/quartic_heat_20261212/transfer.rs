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
    let hi = z * z / c + 1;
    let metric = 21 * z / 10;
    let g = 861_982_568i128;
    let root_poly = |x: i128| x.pow(4) + 4 * (x - z) * z.pow(3);
    assert!(root_poly(g) < 0 && root_poly(g + 1) > 0);
    let v = (c + 1) * (g + 1) / z + 1;
    assert!(c * g > 2_628_929_300 * z && v < 2_628_929_320);
    assert!(640 * 15 < 10000 - 14 * 15 && 675 * 30 > 20000 + 14 * 15);
    assert!(690 * 14 < 10000 - 13 * 14 && 730 * 14 > 10000 + 13 * 14);
    assert!(5 * hi < 4 * z && 5 * hi * v < 10 * z * z && 7 * v < 20 * z);
    assert!(
        (4 * z + s + 1) * v < 8 * metric * z && (4 * z + s + 1) * 2 * (c + 1) < 20 * metric * z
    );
    assert!((root(5) + 1 + z / 10) * 25 < 84 * z && 11 * 2 * (c + 1) < 75 * z);
    assert!(5 * hi + 8 * z < 10 * z && (5 * hi + 8 * z) * v * 10 < 5 * z * (17 * v + 10 * z));
    let triple = [
        6 * z - 2 * v - 270 * z / 1000,
        5 * z - 2 * v + 384 * z / 1000,
        5 * z - (17 * v + 9) / 10 - 405 * z / 1000,
    ];
    assert!(triple.iter().all(|&x| x > 0));
    assert!(2 * v - 128 * z / 1000 > 5 * z);
    println!("higher rank margins in billionths {triple:?}");
    let low = 14795792;
    for gain in [g, g + 1] {
        let den = 11 * z - gain;
        let u = den * 4 * z * 7 * 11 * 9 * 500000;
        let b = u / (2 * den) * 3 * z;
        let old_k = u / den * z;
        let k = u / den * (1077 * z / 1000);
        let log_drop = 77 * u / 1000;
        let seven = |y: i128| {
            assert_eq!(y % z, 0);
            (10 * z - gain) * (y / z)
        };
        assert_eq!(3 * u / 2 - seven(b), b);
        assert_eq!(u - old_k, seven(old_k));
        assert_eq!(u - k, seven(k) - log_drop);
        assert!(seven(old_k) - log_drop < u - old_k);
        assert!(seven(k) > u - k);
        let line = |shift: i128| (2 * shift - 154) * z;
        // Logarithmic power of the line count before decay, multiplied by 1000*v.
        assert_eq!(line(77), 0);
        assert!(line(78) > 0 && line(154) > 0);
        assert!(2 * 77 * z < 1000 * v);
        println!(
            "gain {gain}/{z}, balanced log exponent between {} and {} billionths",
            (u - k) * z / u,
            (u - k) * z / u + 1
        );
        assert!(low * u < b * 100000000 && b * 100000000 < (low + 1) * u);
        assert!(100000 * b > 14795 * u && 139 * u / 75 > 2 * u - b);
        assert!(90136138 * u < (u - old_k) * 100000000 && (u - old_k) * 100000000 < 90136139 * u);
        let near = 235 * u / 10000;
        let alpha = 16656 * u / 100000;
        assert!(3 * (u - 4 * alpha) > u && u > 6 * alpha && u / 2 > 2 * alpha);
        assert_eq!(u - 6 * alpha, 64 * u / 100000);
        assert!(676 * b > 100 * u && 3 * (100000 - 4 * 16667) < 100000);
        let t = 5;
        let e = 2;
        let beta = 862 * u / 1000;
        let eight = |x: i128| u - (6 * t - e) * (b - 333 * x / 250) / t - 25 * x / 3;
        let middle = |x: i128| 142 * u / 1000 - 85 * x / 100;
        let trans = u / 7 + 2 * near / 9;
        let short = 8 * alpha / 9;
        assert!(trans > b && short > b && 8 * 16421 * u / 900000 < b);
        for divisor in [100, 22] {
            for x in [0, near] {
                let y = b - 333 * x / 250;
                assert!(y > 7 * x / 9 && 675 * y * divisor < 10000 * u);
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
        println!("gain {gain}/{z}: margins in ppm, eight {}, bridge {}, intermediate mean {}, short {}, extreme {}",ppm(eight(near)),ppm(trans),ppm(middle(u/25)+u/25),ppm(short),ppm(4*beta/3-u));
    }
    println!("both lists pass, 0.14795792 < b < 0.14795793");
}
