type Z = i64;
type Mat = [Z; 4];
fn det([a, b, c, d]: Mat) -> Z {
    a * d - b * c
}
fn diff([a, b, c, d]: Mat) -> Mat {
    [a - 1, b, c, d - 1]
}
fn trace(a: Mat) -> Z {
    a[0] + a[3]
}
fn rank(a: Mat, q: Z) -> u32 {
    if det(a) % q != 0 {
        2
    } else {
        u32::from(a.iter().any(|x| x % q != 0))
    }
}
fn gcd(mut a: Z, mut b: Z) -> Z {
    while b != 0 {
        (a, b) = (b, a % b);
    }
    a
}
fn main() {
    let blocks = |x: Z, y: Z| [1 + x * y, x, y, 1];
    let mut cases = [0, 0];
    let mut pairs = 0;
    let mut weak = 0;
    let mut fixed = 0;
    let mut drops = 0;
    let mut sharp = 0;
    for a in [1, 2, 3, 5, 7, 15, 21, 35, 105] {
        for b in [1, -1, 2, 3, 5, 7, 15, 21, 35, 105] {
            for t in [1, 3, 5, 7, 15, 21, 35, 105] {
                for f in [0, 1, -1, 3, 5, 15, 105] {
                    let g = blocks(a, b);
                    let h = blocks(t, f);
                    assert_eq!((det(g), det(h)), (1, 1));
                    let (u, v) = (diff(g), diff(h));
                    let tr = trace(u) + trace(v);
                    let determinant = det(u) * det(v);
                    let three = determinant == 0;
                    if three {
                        assert!(tr != 0 && u != [0; 4] && v != [0; 4]);
                    }
                    cases[usize::from(three)] += 1;
                    let mut levels = [(1, 1); 8];
                    for (bit, p) in [3i64, 5, 7].into_iter().enumerate() {
                        let r = rank(u, p) + rank(v, p);
                        let count = (1..p.pow(4))
                            .filter(|&n| {
                                let mut x = n;
                                let mut good = true;
                                for m in [u, v] {
                                    let (i, j) = (x % p, x / p % p);
                                    x /= p * p;
                                    good &= (m[0] * i + m[1] * j) % p == 0
                                        && (m[2] * i + m[3] * j) % p == 0;
                                }
                                good
                            })
                            .count() as Z;
                        assert_eq!(count, p.pow(4 - r) - 1);
                        if three {
                            assert!(count >= p - 1);
                            if count == p - 1 {
                                sharp += 1;
                            } else {
                                drops += 1;
                            }
                        } else if count == 0 {
                            fixed += 1;
                        }
                        for (mask, level) in levels.iter_mut().enumerate() {
                            if mask & (1 << bit) != 0 {
                                level.0 *= p;
                                level.1 *= p.pow(2 - r.min(2));
                            }
                        }
                    }
                    for (m, x) in levels {
                        for (n, y) in levels {
                            let overlap = gcd(x, y);
                            let common = x * y / overlap;
                            let d = gcd(m, n);
                            assert_eq!(d * d % overlap, 0);
                            if three {
                                assert_eq!(tr % common, 0);
                                assert!(x * y <= tr.abs() * d * d);
                            } else {
                                assert_eq!(determinant % (common * common), 0);
                                assert!((x * y).pow(2) <= determinant.abs() * d.pow(4));
                            }
                            if overlap > d && x * y > common * d {
                                weak += 1;
                            }
                            pairs += 1;
                        }
                    }
                }
            }
        }
    }
    assert!(weak > 0 && fixed > 0 && drops > 0 && sharp > 0);
    println!("rank 4 and 3={cases:?} pairs={pairs} one-gcd failures={weak}");
    println!("minimum rank-three fixed count attained={sharp} rank drops={drops} no fixed rank-four vectors={fixed}");
}
