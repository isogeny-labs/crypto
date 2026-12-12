type Mat = [[i64; 4]; 4];
fn basis() -> [Mat; 6] {
    let mut a = [[[0; 4]; 4]; 6];
    for (i, (r, c)) in [(0, 0), (0, 1), (1, 1)].into_iter().enumerate() {
        for (x, y) in [(r, c), (c, r)] {
            a[i][x][y] = 1;
            a[i][x + 2][y + 2] = -1;
            a[i + 3][x][y + 2] = 1;
            a[i + 3][x + 2][y] = 1;
        }
    }
    a
}
fn bracket(a: Mat, b: Mat) -> Mat {
    std::array::from_fn(|i| {
        std::array::from_fn(|j| (0..4).map(|k| a[i][k] * b[k][j] - b[i][k] * a[k][j]).sum())
    })
}
// Each word is an ordered pair of exterior multiplication / contraction operations.
fn act(mask: usize, k: usize, wedge: bool) -> (usize, i64) {
    let bit = 1 << k;
    if ((mask & bit) != 0) == wedge {
        return (mask, 0);
    }
    (
        mask ^ bit,
        if (mask & (bit - 1)).count_ones() % 2 == 0 {
            1
        } else {
            -1
        },
    )
}
fn mixed(m: &[Mat; 6]) -> usize {
    let mut nonzero = 0;
    for i in 0..6 {
        for mask in 0..64 {
            for v in 0..4 {
                let mut dst = [[0i64; 4]; 64];
                for (j, a) in m.iter().enumerate() {
                    for reverse in [false, true] {
                        for adj in [false, true] {
                            let (mut x, mut y) = ((i, adj), (j, !adj));
                            if reverse {
                                std::mem::swap(&mut x, &mut y);
                            }
                            let (mid, h) = act(mask, x.0, x.1);
                            let (out, k) = act(mid, y.0, y.1);
                            for t in 0..4 {
                                dst[out][t] += h * k * if adj { a[v][t] } else { -a[t][v] };
                            }
                        }
                    }
                }
                if dst.iter().flatten().any(|&x| x != 0) {
                    nonzero += 1;
                }
            }
        }
    }
    nonzero
}
fn main() {
    let mut a = basis();
    assert_eq!(mixed(&a), 0);
    for i in 0..3 {
        for j in 0..3 {
            assert_eq!(bracket(a[i], a[j]), bracket(a[i + 3], a[j + 3]));
            assert_eq!(bracket(a[i + 3], a[j]), bracket(a[j + 3], a[i]));
        }
    }
    a[0][0][1] = 1;
    let bad = mixed(&a);
    assert!(bad > 0);
    println!("mixed columns=1536 nonzero=0, after perturbation={bad}, complex pairs=9");
    let mut smallest = i32::MAX;
    let mut checks = 0;
    for x in 0i32..=20 {
        for y in 0..=x {
            for (a, b) in [(x + 2, y + 1), (y + 1, x + 2)] {
                for s in [-1, 1] {
                    for t in [-1, 1] {
                        for twice in [2 * s * a, s * a + t * b] {
                            assert_ne!(twice, 0);
                            if twice < 0 {
                                smallest = smallest.min(-twice);
                            }
                            checks += 1;
                        }
                    }
                }
            }
        }
    }
    assert_eq!(smallest, 1);
    // Power numerators, with common denominator 4^n. Dyadic shift for a half-grid gap.
    for diag in [2i128, 4] {
        let mut v = [0i128; 8];
        v[7] = 1;
        for n in 1..=32u32 {
            let prev = v;
            for i in 0..8 {
                v[i] = diag * prev[i] + prev.get(i + 1).copied().unwrap_or(0);
            }
            let mut binom = 1i128;
            for k in 0..=7.min(n) {
                assert_eq!(v[7 - k as usize], binom * diag.pow(n - k));
                binom = binom * (n - k) as i128 / (k + 1) as i128;
            }
        }
        assert_eq!(v.iter().sum::<i128>() < 4i128.pow(32), diag == 2);
    }
    println!("split exponents={checks} min decay=1/2, triangular powers=64");
}
