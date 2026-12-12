fn main() {
    let d = 100i128;
    let (mut yes, mut no, mut tests) = (0, 0, 0);
    for x in 0..=d {
        for y in 0..=x {
            let r = x * x + y * y;
            let m = x * x + (d - y) * (d - y);
            let l = (2 * d - x - 2 * y) * d;
            assert_eq!(r * m, (r - y * d).pow(2) + x * x * d * d);
            let ok = l >= 0 && l * l >= r * m;
            let (a, b) = if l < m { (l, m) } else { (1, 1) };
            let optimal = -r * b * b + 2 * l * a * b - m * a * a;
            assert_eq!(ok, a > 0 && optimal >= 0);
            if ok {
                yes += 1
            } else {
                no += 1
            }
            for j in 1..=40i128 {
                let k = 20;
                let q = x * k + j * (y - d);
                let p = x * j + y * k;
                let det = 4 * j * k * (d - x) * (d - y) - p * p - q * q;
                assert_eq!(det, -r * k * k + 2 * l * j * k - m * j * j);
                assert_eq!(m * det, (l * l - r * m) * k * k - (m * j - l * k).pow(2));
                if det >= 0 {
                    assert!(ok);
                }
                let aa = 2 * j * (d - y);
                let cc = 2 * k * (d - x);
                let full = aa * (cc * 2 * d * k - p * p)
                    + q * (-q * 2 * d * k - p * p)
                    + p * (-q * p - cc * p);
                assert_eq!(full, 2 * d * k * det);
                tests += 1;
            }
        }
    }
    assert!(862i128.pow(4) + 4 * 862 * 1000i128.pow(3) > 4 * 1000i128.pow(4));
    println!("{tests} determinants, {yes} feasible gradients, {no} excluded");
    // The transverse term reduces the available axis slope.
    let (x, y, d) = (85i128, 5i128, 100i128);
    assert!(x.pow(4) + 4 * x * d.pow(3) < 4 * d.pow(4));
    assert!(((2 * d - x - 2 * y) * d).pow(2) < (x * x + y * y) * (x * x + (d - y).pow(2)));
    println!("axis-only control fails at (0.85,0.05)");
}
