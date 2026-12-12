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
    // At eight T=(C/5) log Y. General and signed unipotent costs.
    assert!(12 * (c + 1) < 50 * z);
    assert!(10 * (4 * z + s + 1) * (c + 1) < 10 * 10 * metric * z);
    assert!(4 * c > 10 * z); // previous Y^5 majorant cannot absorb e^(2T)
    assert!(640 * 15 < 10000 - 14 * 15 && 685 * 15 > 10000 + 14 * 15);
    assert!(100 * 5 < 2 * 151 * 2);
    // Gluing index d^3 and block count (M/(cd))^3 cancel in d.
    let orbit = 3;
    let entries = 3;
    let terms = orbit - entries + 1;
    assert_eq!((2 * entries + terms, entries + terms), (7, 4));
    assert!(entries + terms - 2 > 1);
    assert!(hi * 5 < 4 * z && hi < z);
    for v in [21200i128, 21428] {
        let t = 10000;
        assert!(97 * v > 200 * t);
        assert!(4 * v < 10 * t); // line
        assert!((4 * z + s + 1) * v < 8 * metric * t); // higher unipotents
        assert!(7 * v < 20 * t); // rank two
        assert!(14 * v < 30 * t && 14 * 21429 > 30 * t); // higher ranks
        assert!(lo * v * 14550 > (11 * 14550 - 150000) * z * t);
        println!(
            "radius {v}/{t} rank two and higher slack in ppm: {}, {}",
            (20 * t - 7 * v) * 20,
            (30 * t - 14 * v) * 20
        );
    }
    for d in [lo, hi] {
        let gain = if d == lo {
            5357 * d / 2500
        } else {
            5357 * d / 2500 + 1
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
        assert!(14566767 * u < b * 100000000 && b * 100000000 < 14566769 * u);
        assert!(90288821 * u < (u - k) * 100000000 && (u - k) * 100000000 < 90288822 * u);
        let near = 13 * u / 1000;
        let alpha = 41 * u / 250;
        assert!(u / 7 + 14 * u / 5625 < b && 8 * 327 * u / 18000 < b && 69 * b > 10 * u);
        let eight = |t: i128| u - 29 * (b - 333 * t / 250) / 5 - 25 * t / 3;
        assert_eq!((21 * 17 - 7 * 9 + 6 * 17) * u / 54, 22 * u / 3);
        assert!((15 * 7 - 21 + 6 * 7) * u / 18 <= 22 * u / 3);
        for divisor in [22, 100] {
            for t in [0, near] {
                let y = b - 333 * t / 250;
                assert!(y > 7 * t / 9 && 685 * y * divisor < 10000 * u);
                assert_eq!(y + 4 * t / 3, b + t / 750);
                assert!(eight(t) > b + 15 * u / 10000);
                assert!(3 * u / 2 - seven(y) - 25 * t / 3 >= b + 3 * t);
                assert!(2 * u - 10 * y - 58 * t / 9 > b);
            }
            for t in [near, u / 25] {
                assert!(u / 7 + 2 * t / 9 > b);
            }
            for t in [u / 25, alpha] {
                let y = 3 * u / 22 - 83 * t / 100;
                assert!(y > 0 && 73 * y * divisor < 1000 * u);
                assert!(
                    y + 11 * t / 10 > b
                        && u - 6 * y - 26 * t / 5 > b
                        && 3 * u / 2 - 10 * y - 26 * t / 5 > b
                );
            }
            assert!(u + alpha + 7 * u / divisor < 2 * u - b);
            assert!(u - 4 * alpha > 34 * u / 100 && u - 6 * alpha > 0 && u / 2 - 2 * alpha > 0);
            assert!(8 * alpha / 9 > b);
            assert!(2 * u / 11 - 11 * alpha / 50 > b + 7 * u / 100000);
            assert!(u - 4 * alpha == 344 * u / 1000 && u - 6 * alpha == 16 * u / 1000);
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
    println!("0.14566767 < b < 0.14566769; both lists and controls pass");
}
