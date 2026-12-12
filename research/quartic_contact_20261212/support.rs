fn main() {
    let d = 1_000_000_000i128;
    let (c, z) = (3_049_863_657i128, 861_982_568i128);
    let poly = |x: i128| {
        let a = x * (x - 2 * d);
        4 * a * a - 5 * a * d * d - 25 * d.pow(4)
    };
    let root = |x: i128| x.pow(4) + 4 * (x - d) * d.pow(3);
    assert!(root(z) < 0 && root(z + 1) > 0 && poly(c) < 0 && poly(c + 1) > 0);
    let u = 780_776_406i128;
    assert!((4 * u + d).pow(2) < 17 * d * d && (4 * u + 4 + d).pow(2) > 17 * d * d);
    let low = |a: i128| (2 * d - a) * d * d / (d * d + a * a);
    let (w, h) = (low(z + 1), low(z) + 1);
    let (v, j) = (z * c / d, (z + 1) * (c + 1) / d + 1);
    assert!(v > 2628929300 && j < 2628929320);
    assert!(w > 652902070 && h < 652902090);
    println!("scale {d}, v in ({v},{j}), w in ({w},{h})");
    // Coarser bounds keep determinant products inside i128.
    let m = 1_000_000i128;
    let l = c / 1000;
    let det = |x: i128, y: i128, a: i128, b: i128| {
        let q = (x * m + a * (y - l))
            .abs()
            .max((x * m + b * (y - l - 1)).abs());
        4 * a * (l - x) * (l - y) * m - (x * b + y * m).pow(2) - q * q
    };
    for (a, b) in [(w / 1000, h / 1000 + 1), (u / 1000, u / 1000 + 1)] {
        let delta = det(2330000, 480000, a, b);
        assert!(delta * 100 > 38 * m.pow(4));
        println!("transition slack > {} ppm", delta / m.pow(3));
    }
    assert!(det(1510000, 1510000, u / 1000, u / 1000 + 1) * 100 > 7 * m.pow(4));
    let axis = v / 1000;
    let old = u / 1000;
    assert!(4 * (old + 1) * (l + 1 - axis) * (l + 1) * m - (axis * old).pow(2) < 0);
    let f = |t: i128| 2330_000_000 + 480_000 * t;
    for t in [625, 629] {
        let disk = 2_001_000_000 + 1_001_000 * t;
        let diagonal = 1_510_000 * (1000 + t);
        let slack = f(t) - j.max(disk).max(diagonal);
        assert!(slack > 1_000_000);
        println!("ratio {t}/1000, support slack > {} ppm", slack / 1000);
    }
    assert!(f(620) < v && f(640) < 2 * d + 640_000_000);
    assert!(f(700) < 2 * d + 700_000_000 && j < 2 * d + 700_000_000);
    assert!(f(980) < 1510000 * 1980 && j < 1510000 * 1980);
    assert!(2_001_000_000i128 + 1_001_000 * 980 < 1510000 * 1980);
    println!("misplaced switches and old velocity rejected");
}
