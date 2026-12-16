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
    let axis = 5 * z / 2;
    let area = 151 * z / 100;
    let metric = 21 * z / 10;
    // The plane exponents use E^2 sqrt(D), ED, the flag uses the metric.
    assert!(2 * area > axis && 2 * axis < 4 * area);
    assert!(2 * axis * area + axis * axis / 2 < 3 * axis * area);
    assert!(axis + area < 3 * area);
    assert!((root(5) + 1 + z / 10) * axis < 4 * metric * z);
    assert!((2 * z + s / 2) * axis > 3 * metric * z); // isotropic plane bound fails
    assert!(326 * (c + 1) < 1000 * z);
    assert!(640 * 15 < 10000 - 14 * 15 && 685 * 15 > 10000 + 14 * 15);
    for (v, split) in [(20600i128, 2460i128), (20618, 2474)] {
        let t = 10000;
        let excess = 2 * v - 4 * t;
        assert!(excess > 0 && 2 * excess < split);
        assert!(3 * v > 10 * (excess + 2 * split));
        assert!(8 * 640 > excess);
        assert!(v < 21 * t / 10 && v * 2 < 5 * t);
        assert!((4 * z + s + 1) * v < 8 * metric * t);
        // A nonunipotent full-rank exception can cost at most E per member.
        assert!(2 * (5 * t - 2 * v) > 5 * excess);
        assert!(2 * 640 > excess && 640 < excess);
        assert!(t / 5 > excess && 3 * v > 10 * (excess + t / 5));
        assert!(4 * v < 21 * t / 2);
        assert!(4 * hi < 3 * z && 10 * hi < 7 * z);
        assert!(lo * v * 14528 > (11 * 14528 - 150000) * z * t);
        assert!(v * 97 < 200 * t && 20619 * 97 > 200 * t);
        assert!(v < 4 * (excess + 2 * split)); // old mixing bound
        assert!(12 * split < 55 * excess); // old net
        println!(
            "v={v}/{t} principal slack in ppm: tail {}, mixing {}",
            (split - 2 * excess) * 50,
            (3 * v - 10 * (excess + 2 * split)) * 10
        );
    }
    for d in [lo, hi] {
        let gain = if d == lo {
            10309 * d / 5000
        } else {
            10309 * d / 5000 + 1
        };
        let den = 11 * z - gain;
        let u = den * 4 * z * 7 * 11 * 9 * 100000;
        let delta = u / z * d;
        let b = u / (2 * den) * 3 * z;
        let k = u / den * z;
        let seven = |y: i128| (10 * z - gain) * y / z;
        assert!(delta < u && delta * 21 < 20 * u && 4 * delta < 3 * u);
        assert_eq!(3 * u / 2 - seven(b), b);
        assert_eq!(u - k, seven(k));
        assert!(seven(k) + 5 * delta / 4 > u - k);
        assert!(14529294 * u < b * 100000000 && b * 100000000 < 14529295 * u);
        assert!(90313803 * u < (u - k) * 100000000 && (u - k) * 100000000 < 90313804 * u);
        let near = 7 * u / 625;
        let alpha = 327 * u / 2000;
        assert!(u / 7 + 7 * u / 3000 < b && 8 * 163 * u / 9000 < b && 69 * b > 10 * u);
        let eight = |t: i128| u - 5837 * (b - 333 * t / 250) / 1000 - 25 * t / 3;
        assert_eq!((21 * 17 - 7 * 9 + 6 * 17) * u / 54, 22 * u / 3);
        assert!((15 * 7 - 21 + 6 * 7) * u / 18 <= 22 * u / 3);
        for divisor in [22, 100] {
            for t in [0, near] {
                let y = b - 333 * t / 250;
                assert!(y > 7 * t / 9 && 685 * y * divisor < 10000 * u);
                assert_eq!(y + 4 * t / 3, b + t / 750);
                assert!(eight(t) > b + u / 3000);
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
    println!("0.14529294 < b < 0.14529295; both lists and controls pass");
}
