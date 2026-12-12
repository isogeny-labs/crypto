type Z = i64;
type Mat = [[Z; 2]; 2];
fn mul(a: Mat, b: Mat) -> Mat {
    std::array::from_fn(|i| std::array::from_fn(|j| a[i][0] * b[0][j] + a[i][1] * b[1][j]))
}
fn det(a: Mat) -> Z {
    a[0][0] * a[1][1] - a[0][1] * a[1][0]
}
fn ceil(a: Z, b: Z) -> Z {
    -(-a).div_euclid(b)
}
fn plane() {
    let (mut cases, mut removed, mut shear) = (0, 0, 0);
    let mut accepted = [0, 0];
    for h in 1i64..=3 {
        for k in 1..=h {
            for j in -1i64..=1 {
                for c in 1..=3 {
                    for e in 2..=4 {
                        for area in e..=e * e {
                            let m = [[2 * k, -j * k], [0, 2 * h]];
                            let mt = [[2 * k, 0], [-j * k, 2 * h]];
                            let div = (2 * h * k).pow(2);
                            let lim = area * (h * k).pow(2) / (c * c);
                            let mut direct = [0, 0];
                            let mut interval = [0, 0];
                            let bound = e * h * h / c;
                            for d in -(e * k * k / c)..=e * k * k / c {
                                let idx = usize::from(d != 0);
                                for b in -2 * (bound + 1)..=2 * (bound + 1) {
                                    // x=j/2. First intersect the shear strip with the determinant band.
                                    if (2 * b - j * d).abs() * c <= 2 * e * h * k {
                                        let offset = 4 * j * b - j * j * d;
                                        let mut low = ceil(c * offset - 4 * e * h * h, 4 * c);
                                        let mut high =
                                            (c * offset + 4 * e * h * h).div_euclid(4 * c);
                                        if d == 0 {
                                            if b != 0 && b * b <= lim {
                                                interval[idx] += (high - low + 1).max(0);
                                            }
                                        } else {
                                            let center = d.signum() * b * b;
                                            low = low.max(ceil(center - lim, d.abs()));
                                            high = high.min((center + lim).div_euclid(d.abs()));
                                            let singular = b * b / d;
                                            let hit = b * b % d == 0
                                                && low <= singular
                                                && singular <= high;
                                            interval[idx] += (high - low + 1).max(0) - Z::from(hit);
                                        }
                                    }
                                    // Independent box. With |x|<=1/2, h>=k, the entry cuts force
                                    // |b|<=1.5*(bound+1) and |a|<=2.25*(bound+1).
                                    for a in -4 * (bound + 1)..=4 * (bound + 1) {
                                        let s = [[a * c, b * c], [b * c, d * c]];
                                        let w = mul(mul(m, s), mt);
                                        if w.iter().flatten().any(|x| x.abs() > e * div)
                                            || det(w) == 0
                                        {
                                            continue;
                                        }
                                        if det(w).abs() > area * div * div {
                                            removed += 1;
                                            continue;
                                        }
                                        assert_eq!(det(w), det(s) * det(m).pow(2));
                                        direct[idx] += 1;
                                        if a.abs() * c > e * h * h || b.abs() * c > e * h * k {
                                            shear += 1;
                                        }
                                    }
                                }
                            }
                            assert_eq!(direct, interval);
                            for i in 0..2 {
                                accepted[i] += direct[i];
                            }
                            cases += 1;
                        }
                    }
                }
            }
        }
    }
    assert!(accepted.iter().all(|&i| i > 0) && removed > 0 && shear > 0);
    println!("plane cases={cases} zero and nonzero corner={accepted:?} minor cuts={removed} lost without shear={shear}");
}
fn rank(x: Mat, p: Z) -> u32 {
    if det(x) % p != 0 {
        2
    } else {
        u32::from(x.iter().flatten().any(|a| a % p != 0))
    }
}
fn levels() {
    let factors = [1, 3, 5, 7, 15, 21, 35, 105];
    let mut seen = [0; 5];
    let mut trace_zero = 0;
    for a in factors {
        for b in factors {
            for x in factors {
                for y in factors {
                    for t in [-y, y] {
                        let block = |a, b| [[a * b, a], [b, 0]];
                        let m = block(a, b);
                        let n = block(x, t);
                        let tr = a * b + x * t;
                        let determinant = det(m) * det(n);
                        let mut d = 1;
                        let mut id = 1;
                        let mut bad = 1;
                        let mut weight = 1;
                        for p in [3, 5, 7] {
                            let r = rank(m, p) + rank(n, p);
                            seen[r as usize] += 1;
                            if r <= 2 {
                                bad *= p;
                            }
                            if r <= 1 {
                                d *= p;
                            }
                            if r == 0 {
                                id *= p;
                            }
                            weight *= p.pow(3 - r.min(3));
                        }
                        assert_eq!(weight, bad * d * id);
                        assert_eq!(tr % (d * id), 0);
                        assert_eq!(determinant % (d * id).pow(2), 0);
                        if tr == 0 && id > 1 {
                            assert_ne!(determinant, 0);
                            trace_zero += 1;
                        }
                    }
                }
            }
        }
    }
    assert!(trace_zero > 0 && seen.iter().all(|&n| n > 0));
    println!("modular ranks={seen:?} vanishing trace with identity prime={trace_zero}");
}
fn main() {
    plane();
    levels();
}
