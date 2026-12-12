use std::collections::BTreeMap;
fn trees(s: &[u32], t: &mut Vec<u32>, hist: &mut BTreeMap<(usize, u32, u32), usize>) {
    if t.len() >= 3 {
        let mut empty = 0;
        let mut ends = 0;
        let mut max = 0;
        for v in t.iter().copied().chain([255]) {
            let children: Vec<_> = t
                .iter()
                .copied()
                .filter(|&x| {
                    x != v
                        && x & v == x
                        && !t
                            .iter()
                            .any(|&y| x != y && y != v && x & y == x && y & v == y)
                })
                .collect();
            let degree = children.len() as u32 + u32::from(v != 255);
            let marks = v.count_ones() - children.iter().map(|x| x.count_ones()).sum::<u32>();
            assert!(degree + marks >= 3 && marks % 2 == 0);
            if marks == 0 {
                empty += 1;
            }
            if degree == 1 && marks == 2 {
                ends += 1;
            }
            max = max.max(degree);
        }
        assert!(ends >= 2);
        assert!(empty <= 1);
        *hist.entry((t.len(), empty, max)).or_default() += 1;
        if t.len() == 4 {
            return;
        }
    }
    for (i, &v) in s.iter().enumerate() {
        if t.iter().all(|&w| v & w == 0 || v & w == v || v & w == w) {
            t.push(v);
            trees(&s[i + 1..], t, hist);
            t.pop();
        }
    }
}
fn rank(mut m: Vec<Vec<i64>>, p: i64) -> usize {
    let mut k = 0;
    for j in 0..m[0].len() {
        if let Some(i) = (k..m.len()).find(|&i| m[i][j] % p != 0) {
            m.swap(i, k);
            for r in k + 1..m.len() {
                let c = m[r][j];
                for l in j..m[r].len() {
                    m[r][l] = (m[k][j] * m[r][l] - c * m[k][l]).rem_euclid(p);
                }
            }
            k += 1;
        }
    }
    k
}
type Mat = [[i64; 3]; 3];
fn shear(t: usize, [a, b, c, d]: [i64; 4]) -> Mat {
    match t {
        0 => [[a, 0, 0], [0, b, 0], [0, 0, c]],
        1 => [[a, c, 0], [c, b, 0], [0, 0, 0]],
        2 => [[a, c, 0], [c, b, 0], [0, 0, d]],
        3 => [[a, d, d], [d, b, d], [d, d, c]],
        _ => [[a, c, d], [c, b, 0], [d, 0, 0]],
    }
}
// Count orbits without a fixed-point sum: fix the lower coordinates,
// then divide the upper vector space by the translations on that fiber.
fn direct(t: usize, p: i64, e: usize) -> i64 {
    let mut v = vec![];
    for i in 0..6u32 {
        for mut n in 0..p.pow(5 - i) {
            let mut l = [0; 6];
            l[i as usize] = 1;
            for a in &mut l[i as usize + 1..] {
                *a = n % p;
                n /= p;
            }
            v.push([l[3], l[4], l[5]]);
        }
    }
    let mut hist = BTreeMap::new();
    for x in v {
        *hist.entry(x).or_insert(0i64) += 1;
    }
    let apply = |x: &[i64; 3]| {
        (0..3)
            .map(|i| {
                (0..4)
                    .map(|j| {
                        let mut c = [0; 4];
                        c[j] = 1;
                        shear(t, c)[i].iter().zip(x).map(|(u, v)| u * v).sum()
                    })
                    .collect::<Vec<i64>>()
            })
            .collect::<Vec<_>>()
    };
    let mut sum = 0;
    // Projective normalization may change with translation. Each stabilizer
    // index is invariant under independent rescaling of the lower columns.
    for (x, n) in &hist {
        let a = apply(x);
        if e == 1 {
            sum += n * p.pow(4 - rank(a, p) as u32);
        } else {
            for (y, m) in &hist {
                let mut b = a.clone();
                b.extend(apply(y));
                sum += n * m * p.pow(4 - rank(b, p) as u32);
            }
        }
    }
    assert_eq!(sum % p.pow(4), 0);
    sum / p.pow(4)
}
fn cochains() {
    // Each punctured torus retracts to two loops with elementary shear matrices.
    let d = [[0i64, 1], [0, 0], [0, 0], [1, 0]];
    // Commutator of I+E12 and I+E21 has trace 3 and no fixed vector.
    let comm_minus_one = vec![vec![2, -1], vec![1, -1]];
    assert_eq!(rank(comm_minus_one, 5), 2);
    let mut a = vec![vec![0; 4]; 16];
    let mut b = vec![vec![0; 16]; 16];
    for i in 0..4 {
        for j in 0..2 {
            for k in 0..2 {
                a[i * 2 + k][j * 2 + k] = d[i][j];
                a[8 + k * 4 + i][k * 2 + j] = d[i][j];
            }
        }
        for j in 0..4 {
            for k in 0..2 {
                b[i * 4 + j][i * 2 + k] = -d[j][k];
                b[i * 4 + j][8 + k * 4 + j] = d[i][k];
            }
        }
    }
    for row in &b {
        for col in 0..4 {
            assert_eq!((0..16).map(|i| row[i] * a[i][col]).sum::<i64>(), 0);
        }
    }
    assert_eq!((rank(a, 5), rank(b, 5)), (4, 12));
    for m in [4i64, 6, 8, 10] {
        let mut v = BTreeMap::<_, i64>::new();
        for x in 0..m {
            for y in 0..m {
                *v.entry(((x + y) % m, (x - y).rem_euclid(m))).or_insert(0) += 1;
            }
        }
        assert!(v.values().all(|&n| n == 2));
        assert_eq!(v[&(0, 0)].pow(2u32), 4);
    }
    println!("torus product ranks=4,12 H1=0 sum-difference kernel=4");
}
fn main() {
    let s: Vec<_> = (1u32..128).filter(|x| x.count_ones() % 2 == 0).collect();
    let mut h = BTreeMap::new();
    trees(&s, &mut vec![], &mut h);
    assert_eq!(h.len(), 5);
    println!("even trees (edges,empty,max degree)={h:?}");
    for p in [3i64, 5, 7, 11] {
        for t in 0..5 {
            let size = p.pow(if t < 2 { 3 } else { 4 });
            let mut hist = [0i64; 4];
            for mut n in 0..size {
                let c = std::array::from_fn(|_| {
                    let a = n % p;
                    n /= p;
                    a
                });
                let r = rank(shear(t, c).iter().map(|row| row.to_vec()).collect(), p);
                hist[r] += 1;
            }
            let orbits = |e| {
                hist.iter()
                    .enumerate()
                    .map(|(r, n)| n * ((p.pow(6 - r as u32) - 1) / (p - 1)).pow(e))
                    .sum::<i64>()
                    / size
            };
            if p <= 5 {
                for e in 1..=2 {
                    assert_eq!(orbits(e), direct(t, p, e as usize));
                }
            }
            if t == 1 {
                assert!(orbits(1) >= p.pow(3));
            }
            if t == 0 {
                assert!(orbits(2) >= p.pow(7));
            }
            if t >= 2 {
                assert!(hist[1] <= 3 * p * p && hist[2] <= 3 * p.pow(3));
            }
            println!(
                "q={p} type={t} ranks={hist:?} orbits={},{}",
                orbits(1),
                orbits(2)
            );
        }
    }
    cochains();
}
