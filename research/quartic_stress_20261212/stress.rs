type Z = i128;
type Form = [[Z; 6]; 6];
fn e(i: usize, j: usize) -> Form {
    let mut a = [[0; 6]; 6];
    a[i][j] = 1;
    a[j][i] = -1;
    a
}
fn add(mut a: Form, b: Form, t: Z) -> Form {
    for i in 0..6 {
        for j in 0..6 {
            a[i][j] += t * b[i][j];
        }
    }
    a
}
fn dot(a: &[Z; 6], b: &[Z; 6]) -> Z {
    a.iter().zip(b).map(|(x, y)| x * y).sum()
}
fn inner(a: &Form, b: &Form) -> Z {
    a.iter().zip(b).map(|(x, y)| dot(x, y)).sum::<Z>() / 2
}
fn tensor(a: &Form, b: &Form) -> Form {
    let h = inner(a, b);
    std::array::from_fn(|i| {
        std::array::from_fn(|j| {
            (if i == j { h } else { 0 }) - dot(&a[i], &b[j]) - dot(&a[j], &b[i])
        })
    })
}
fn determinant(m: &[Vec<Z>]) -> Z {
    let mut v = vec![0; 1 << m.len()];
    v[0] = 1;
    for bits in 0usize..v.len() - 1 {
        let row = bits.count_ones() as usize;
        for j in 0..m.len() {
            if bits & (1 << j) == 0 {
                let s = if (bits >> (j + 1)).count_ones() % 2 == 0 {
                    1
                } else {
                    -1
                };
                v[bits | (1 << j)] += s * v[bits] * m[row][j];
            }
        }
    }
    *v.last().unwrap()
}
fn jets() {
    let mut tests = 0;
    for i in 0..6 {
        for j in 0..6 {
            for k in 0..6 {
                if i == j || j == k || i == k {
                    continue;
                }
                let mut t = [[[0; 6]; 6]; 6];
                // (x_i dx_j+x_j dx_i) wedge dx_k, with an independent diagonal jet
                t[i] = add(e(j, k), e(i, k), 2);
                t[j] = add(e(i, k), e(j, k), -2);
                let base = add(e(i, k), e(j, k), 3);
                let div = |t: &[Form; 6], b: usize| {
                    (0..6).map(|a| 2 * tensor(&t[a], &base)[a][b]).sum::<Z>()
                };
                for a in 0..6 {
                    for b in 0..6 {
                        for c in 0..6 {
                            assert_eq!(t[a][b][c] + t[b][c][a] + t[c][a][b], 0);
                        }
                    }
                    assert_eq!((0..6).map(|b| t[b][b][a]).sum::<Z>(), 0);
                    assert_eq!(div(&t, a), 0);
                }
                t[i] = add(t[i], e(i, k), 1);
                assert_ne!(div(&t, i), 0);
                tests += 1;
            }
        }
    }
    println!("divergence jets={tests}, missing co-closure rejected");
}
fn main() {
    jets();
    let mut p = vec![add(e(0, 1), e(4, 5), -1), add(e(2, 3), e(4, 5), -1)];
    let mut a = vec![];
    for i in [0, 2] {
        for j in (i + 2..6).step_by(2) {
            for (v, sign) in [(&mut p, 1), (&mut a, -1)] {
                v.push(add(e(i, j), e(i + 1, j + 1), sign));
                v.push(add(e(i, j + 1), e(i + 1, j), -sign));
            }
        }
    }
    let w = add(add(e(0, 1), e(2, 3), 1), e(4, 5), 1);
    let s = tensor(&w, &w);
    for i in 0..6 {
        for j in 0..6 {
            assert_eq!(s[i][j], Z::from(i == j));
        }
    }
    let mut cases = 0;
    for (x, y) in [(200, 100), (151, 151), (220, 0)] {
        for u in [15, 16, 17, 18, 20] {
            for basis in [&p, &a] {
                let gram: Vec<Vec<_>> = basis
                    .iter()
                    .map(|i| basis.iter().map(|j| inner(i, j)).collect())
                    .collect();
                let denom = determinant(&gram);
                assert!(denom > 0);
                for l in -2..=6 {
                    let pencil: Vec<Vec<_>> = basis
                        .iter()
                        .map(|i| {
                            basis
                                .iter()
                                .map(|j| {
                                    let s = tensor(i, j);
                                    let bulk = 50
                                        * (40 * s[1][1]
                                            + 2 * u * s[3][3]
                                            + (20 + u) * s[4][4]
                                            + (20 - u) * s[5][5]);
                                    let edge = x * (20 * s[0][0] + u * s[0][2])
                                        + y * (20 * s[2][0] + u * s[2][2]);
                                    l * bulk - edge
                                })
                                .collect()
                        })
                        .collect();
                    let c = 2000 * l;
                    let q = x * 20 + u * (y - 100 * l);
                    let pure = 4 * (c - 20 * x) * (u * (100 * l - y)) - (x * u + 20 * y).pow(2);
                    let middle = pure - q * q;
                    let prod = (c * pure / 4).pow(2);
                    let got = determinant(&pencil);
                    if basis.len() == 8 {
                        assert_eq!(3 * got, denom * middle * prod);
                    } else {
                        assert_eq!(got, denom * prod);
                    }
                    cases += 1;
                }
            }
        }
    }
    println!("generalized determinants={cases} trace stress=identity");
}
