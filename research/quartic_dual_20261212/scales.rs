fn main() {
    let mut examples = 0;
    for d in 2..=32i128 {
        for b in 1..=32i128 {
            let mut prev = None;
            for a in 0..=b {
                // diag(d,1/d) R diag(d,1/d), clear by d^2 (a^2+b^2).
                let (u, v, h) = (b * b - a * a, 2 * a * b, b * b + a * a);
                let (p, q, r, s) = (d.pow(4) * u, -d * d * v, d * d * v, u);
                let den = d * d * h;
                assert_eq!(p * s - q * r, den * den);
                let trace = p * p + q * q + r * r + s * s;
                assert_eq!(trace - 2 * den * den, (d.pow(4) - 1).pow(2) * u * u);
                if a == 0 {
                    assert_eq!(trace, (d.pow(8) + 1) * h * h)
                }
                if a == b {
                    assert_eq!(trace, 2 * den * den)
                }
                if let Some((n, m)) = prev {
                    assert!(n * den * den > trace * m * m)
                }
                prev = Some((trace, den));
                examples += 1;
            }
        }
    }
    println!("{examples} rational second-disk rotations, endpoints and strict ordering");
    // On log2 scale the map S -> 4S² doubles log2(4S).
    let mut cases = 0;
    for initial in 4..=40i128 {
        for loss in 1..=8i128 {
            let (mut t, mut mass) = (initial, loss + 1);
            for depth in 0..=32 {
                let scale = 1i128 << depth;
                assert_eq!(t + 2, scale * (initial + 2));
                assert_eq!(mass - loss, scale);
                assert!((mass - loss) * 2 * (initial + 2) >= t + 2);
                if depth > 0 {
                    assert_ne!(t, initial * scale)
                }
                t = 2 * t + 2;
                mass = 2 * mass - loss;
                cases += 1;
            }
        }
    }
    println!("{cases} recurrence checks with fixed losses, doubled scale and corrected argument");
    // M(A/2)^2 A^(-sigma) on a width-A band, K increment A^(-alpha).
    for alpha in 81..=89 {
        let sigma = 100 - alpha;
        assert_eq!(100 - alpha - sigma, 0);
        assert!(100 - alpha > 0);
        assert!(100 - 2 * alpha < 0);
    }
}
