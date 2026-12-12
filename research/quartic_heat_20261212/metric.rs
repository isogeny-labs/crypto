type Pair = (i32, i32);
fn cartan((a, b): Pair) -> Pair {
    (a.abs().max(b.abs()), a.abs().min(b.abs()))
}
fn order((x, y): Pair, offset: bool) -> (i128, usize) {
    // 4 * 2^(2F) for the surrogate. Axis 2X + log2 max(1,sqrt X,|Y-X/2|).
    let scale = 4.max(4 * x).max((2 * y - x).pow(2)) as i128;
    let axis = (scale << (4 * x)) * if offset { 16 } else { 1 };
    let other = 4i128 << (3 * (x + y));
    let cap = 4i128 << (3 * x * 2);
    let uncapped = axis.max(other);
    let branch = if cap < uncapped {
        0
    } else if axis >= other {
        1
    } else {
        2
    };
    (cap.min(uncapped), branch)
}
fn main() {
    let mut counts = [0usize; 3];
    let (mut mixed, mut failed, mut all, mut line) = (0, 0, 0, 0);
    for x in 0..=8 {
        for y in 0..=x {
            for u in 0..=x {
                for v in 0..=u {
                    for (i, j) in [(u, v), (v, u)] {
                        for a in [-1, 1] {
                            for b in [-1, 1] {
                                let target = cartan((x + a * i, y + b * j));
                                assert!((target.0 - x).abs() <= u && (target.1 - y).abs() <= u);
                                let (l, p) = order((x, y), true);
                                let (r, q) = order((u, v), true);
                                let (t, h) = order(target, true);
                                assert!(4 * t <= l * r);
                                counts[h] += 1;
                                all += 1;
                                if p != q {
                                    mixed += 1;
                                }
                                if target.0 > 0 && target.1 == 0 {
                                    line += 1;
                                }
                                if 4 * order(target, false).0
                                    > order((x, y), false).0 * order((u, v), false).0
                                {
                                    failed += 1;
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    assert!(failed > 0 && mixed > 0 && line > 0 && counts.iter().all(|&k| k > 0));
    println!("{all} products, output cap/axis/other {counts:?}, mixed inputs {mixed}, line profiles {line}");
    println!("intercept-free triangle failures {failed}");
    // Exact conjugated unipotents in one symplectic pair. The moving Gram
    // polynomial is X^2 - (2+u²) X + 1 for the shear of parameter u.
    let mut n = 0;
    for a in -9..=9i128 {
        for b in -9..=9i128 {
            for t in 1..=20i128 {
                if a == 0 && b == 0 {
                    continue;
                }
                let (p, q, r, s) = (1 - t * a * b, t * a * a, -t * b * b, 1 + t * a * b);
                assert_eq!(p * s - q * r, 1);
                assert_eq!((p - 1) * (s - 1) - q * r, 0);
                assert_eq!(
                    p * p + q * q + r * r + s * s,
                    2 + t * t * (a * a + b * b).pow(2)
                );
                n += 1;
            }
        }
    }
    println!("{n} transvections with one nontrivial singular pair");
}
