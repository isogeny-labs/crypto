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
    // Eight uses T=(11/50) C log Y. The previous full Y^5 charge fails.
    assert!(12 * 11 * (c + 1) < 500 * z);
    assert!(11 * (4 * z + s + 1) * (c + 1) < 100 * metric * z);
    assert!(22 * c > 50 * z);
    // The stabilizer main term and error at Q ~ exp(3T/40).
    let mix = |q: i128| (80 - q).max(68 + 3 * q);
    assert_eq!(mix(3), 77);
    assert!(mix(2) > 77 && mix(4) > 77);
    assert!(40 * hi < 77 * z && 5 * hi < 2 * z && 151 * hi < 50 * z);
    // gcd loss would overwhelm the rank-three joint charge at the smaller decay.
    assert!(40 * lo > 13 * z);
    for v in [22000i128, 22017, 22060, 24900] {
        let t = 10000;
        assert!(7 * v > 15 * t);
        assert!(4 * v < 10 * t && (4 * z + s + 1) * v < 8 * metric * t && 7 * v < 20 * t);
        assert!(12 * v < 30 * t && (2 * 151 + 50) * v < 6 * 151 * t);
        if v <= 22017 {
            assert!(109 * v < 240 * t && 402 * v < 6 * 151 * t);
            assert!(lo * v * 14593 > (11 * 14593 - 150000) * z * t);
            assert!(3 * (v - t) > 40 * 685);
        } else {
            assert!(109 * v > 240 * t);
        }
        assert!(109 * 22019 > 240 * t);
        println!(
            "v={v}/{t} joint rank three and four slack in ppm: {}, {}",
            (30 * t - 12 * v) * 20,
            (6 * 151 * t - 352 * v) * 100 / 151
        );
    }
    assert!(640 * 15 < 10000 - 14 * 15 && 685 * 15 > 10000 + 14 * 15);
    assert!(1280 * 15 < 20000 - 14 * 15 && 1356 * 15 > 20000 + 14 * 15);
    for d in [lo, hi] {
        let gain = if d == lo {
            249 * d / 100
        } else {
            249 * d / 100 + 1
        };
        let den = 11 * z - gain;
        let b = 3 * z;
        let u = 2 * den;
        assert!(14729608 * u < b * 100000000 && b * 100000000 < 14729609 * u);
        assert!(10 * u < 69 * b && 685 * b > 100 * u && 678 * b < 100 * u);
        assert!(50 * u > 339 * b && 2 * u > 11 * b);
        assert!(90180260 * den < (den - z) * 100000000 && (den - z) * 100000000 < 90180262 * den);
    }
    for d in [lo, hi] {
        let gain = if d == lo {
            1103 * d / 500
        } else {
            1103 * d / 500 + 1
        };
        let den = 11 * z - gain;
        let u = den * 4 * z * 7 * 11 * 9 * 500000;
        let delta = u / z * d;
        let b = u / (2 * den) * 3 * z;
        let k = u / den * z;
        let seven = |y: i128| {
            assert_eq!(y % z, 0);
            (10 * z - gain) * (y / z)
        };
        assert!(delta < u && delta * 21 < 20 * u && 4 * delta < 3 * u);
        assert_eq!(3 * u / 2 - seven(b), b);
        assert_eq!(u - k, seven(k));
        assert!(seven(k) + 5 * delta / 4 > u - k);
        assert!(14596140 * u < b * 100000000 && b * 100000000 < 14596142 * u);
        assert!(90269239 * u < (u - k) * 100000000 && (u - k) * 100000000 < 90269240 * u);
        let near = 29 * u / 2000;
        let alpha = 16421 * u / 100000;
        assert!(u / 7 + 13 * u / 4500 < b && 8 * 41 * u / 2250 < b && 69 * b > 10 * u);
        let eight = |t: i128| u - 289 * (b - 333 * t / 250) / 50 - 25 * t / 3;
        assert_eq!((21 * 17 - 7 * 9 + 6 * 17) * u / 54, 22 * u / 3);
        assert!((15 * 7 - 21 + 6 * 7) * u / 18 <= 22 * u / 3);
        assert!(u / 2 - 2 * alpha == 17158 * u / 100000);
        assert!(u - 6 * (3 * u / 22 - 83 * alpha / 100) - 26 * alpha / 5 < b);
        for divisor in [22, 100] {
            for t in [0, near] {
                let y = b - 333 * t / 250;
                assert!(y > 7 * t / 9 && 685 * y * divisor < 10000 * u);
                assert_eq!(y + 4 * t / 3, b + t / 750);
                assert!(eight(t) > b + 11 * u / 10000);
                assert!(3 * u / 2 - seven(y) - 25 * t / 3 >= b + 3 * t);
                assert!(2 * u - 10 * y - 58 * t / 9 > b);
            }
            for t in [near, u / 25] {
                assert!(u / 7 + 2 * t / 9 > b);
            }
            for t in [u / 25, alpha] {
                let y = 3 * u / 22 - 8303 * t / 10000;
                assert!(y > u / 50000 && 73 * y * divisor < 1000 * u);
                assert!(
                    y + 11 * t / 10 > b
                        && u - 6 * y - 26 * t / 5 > b
                        && 3 * u / 2 - 10 * y - 26 * t / 5 > b
                );
            }
            assert!(u + alpha + 7 * u / divisor < 2 * u - b);
            assert!(u - 4 * alpha > 34 * u / 100 && u - 6 * alpha > 0 && u / 2 - 2 * alpha > 0);
            assert!(8 * alpha / 9 > b + 3 * u / 1000000);
            assert!(2 * u / 11 - 1091 * alpha / 5000 > b + 26 * u / 1000000);
            assert!(u - 4 * alpha == 34316 * u / 100000 && u - 6 * alpha == 1474 * u / 100000);
            for v in [
                139 * u / 75,
                18135 * u / 10000,
                1847 * u / 1000,
                1373 * u / 1000,
                885 * u / 1000,
            ] {
                assert!(v < 2 * u - b);
            }
        }
        println!(
            "delta bound {d}/{z} near eight, transition and short margins > {}, {}, {} ppm",
            (eight(near) - b) * 1000000 / u,
            (u / 7 + 2 * near / 9 - b) * 1000000 / u,
            (8 * alpha / 9 - b) * 1000000 / u
        );
    }
    println!("0.14596140 < b < 0.14596142; both lists and controls pass");
}
