fn main() {
    // Finite differences of nonseparable, bounded functions on an expanding box.
    for r in [8i64, 16, 32, 64, 128, 256, 512] {
        let p = r * r;
        let q = r;
        let mut worst = 0;
        for k in [3i64, 7] {
            let field = |x: i64, y: i64| {
                (k * x * y + x * x + 2 * y * y + 3 * x - 5 * y).rem_euclid(101) - 50
            };
            let (mut dx, mut dy, mut abs, mut bad) = (0, 0, 0, 0);
            for x in p..p + r {
                for y in q..q + r {
                    let a = field(x + 1, y) - field(x, y);
                    let b = field(x, y + 1) - field(x, y);
                    dx += a;
                    dy += b;
                    abs += a.abs() + b.abs();
                    bad += (x + 1 - y) - (x - y);
                    assert!(y >= r && x - y >= r && y * r <= 2 * x);
                }
            }
            assert_eq!(
                dx,
                (q..q + r)
                    .map(|y| field(p + r, y) - field(p, y))
                    .sum::<i64>()
            );
            assert_eq!(
                dy,
                (p..p + r)
                    .map(|x| field(x, q + r) - field(x, q))
                    .sum::<i64>()
            );
            assert_eq!(bad, r * r);
            assert!(abs > 20 * r * r && dx.abs() <= 100 * r && dy.abs() <= 100 * r);
            worst = worst.max(dx.abs()).max(dy.abs());
        }
        println!(
            "side {r}, max signed numerator {worst}, area {}, linear control mean 1",
            r * r
        );
    }
}
