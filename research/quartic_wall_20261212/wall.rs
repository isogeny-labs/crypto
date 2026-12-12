fn main() {
    let z = 1_000_000i128;
    let (c, u) = (3_049_863i128, 780776i128);
    let poly = |x: i128| {
        let w = x * (x - 2 * z);
        4 * w * w - 5 * w * z * z - 25 * z.pow(4)
    };
    assert!(poly(c) < 0 && poly(c + 1) > 0);
    assert!((4 * u + z).pow(2) < 17 * z * z && (4 * (u + 1) + z).pow(2) > 17 * z * z);
    // Cross terms expressed via a=tanh(X/2), b=tanh(Y/2).
    // Compare the root formula with the simplified expression after clearing denominators.
    let mut count = 0;
    for i in 2..100i128 {
        for j in 0..i {
            let n = 100;
            let plus = (i * z + j * u) * (n * n + i * j) * (i - j);
            let minus = (i * z - j * u) * (n * n - i * j) * (i + j);
            let den = 2 * n * n * (i * i - j * j);
            assert_eq!(
                plus + minus - den * z,
                2 * j * j * (n * n - i * i) * (z - u)
            );
            for (k, w) in [(i, z), (j, u)] {
                assert_eq!(w * (n * n - k * k) + w * (n * n + k * k), 2 * w * n * n);
            }
            // Cross partials of the radial components vanish. Scaling the second
            // velocity alone must not replace its disk bulk by b*u.
            if j == 0 {
                assert_ne!(j * u, n * u);
            }
            count += 1;
        }
    }
    println!("{count} disk pairs including the wall, exact cross residual");
    let det = |x: i128, y: i128, w: i128, b: i128, h: i128| {
        4 * w * (h - x) * (h - y) * z - (x * b + y * z).pow(2) - (x * z + w * (y - h)).pow(2)
    };
    for x in [2_570_000, 2_608_800] {
        let mut min = i128::MAX;
        for b in [0, u + 1] {
            let q = [x * z - u * c, x * z - (u + 1) * (c + 1)]
                .map(i128::abs)
                .into_iter()
                .max()
                .unwrap();
            let lower = 4 * u * (c - x) * c * z - (x * b).pow(2) - q.pow(2);
            assert!(lower > z.pow(4) / 2500);
            min = min.min(lower);
        }
        assert!(det(x, 0, z, z, c + 1) < 0);
        assert!(x < 3 * z && x * 10 < 27 * z);
        println!(
            "axis {x}/{z}, determinant slack > {} ppm, reference fails",
            min * 1_000_000 / z.pow(4)
        );
    }
    let x = 2_609_000;
    let q = x * z - (u + 1) * (c + 1);
    assert!(q > 0);
    assert!(4 * (u + 1) * (c + 1 - x) * (c + 1) * z - (x * u).pow(2) - q.pow(2) < -z.pow(4) / 1000);
    let y = 1_510_000;
    for (a, b) in [(u, u + 1), (z, z)] {
        let q = [y * z + a * (y - c), y * z + b * (y - c - 1)]
            .map(i128::abs)
            .into_iter()
            .max()
            .unwrap();
        assert!(4 * a * (c - y).pow(2) * z - (y * (b + z)).pow(2) - q * q > z.pow(4) * 7 / 100);
    }
    let n1 = 2 * (z * z + u * u) + c * u;
    let n2 = (z * z + u * u) * z + c * u * (2 * z - u);
    assert!(
        n1 > 5 * z * z
            && n1 + 20 * z < 6 * z * z
            && n2 > 4 * z.pow(3)
            && n2 + 20 * z * z < 5 * z.pow(3)
    );
    assert!(10 * n2 > 7 * (n1 + 20 * z) * z && 10 * (n2 + 20 * z * z) < 9 * n1 * z);
    assert!(2_001_000 + 100_100 < 2_570_000 && 100 * 2_001_000 + 98 * 1_001_000 < 198 * y);
    assert!(302 * z < 100 * c && 25095 * (z + (7 * z * z).isqrt() + 1) < 30000 * c);
    println!("diagonal, disk contact cone and fallback pass, axis 2.609 rejected");
}
