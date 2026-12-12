use std::collections::BTreeSet;
type V = [i64; 3];
fn dot(x: V, y: V) -> i64 {
    (0..3).map(|i| x[i] * y[i]).sum()
}
fn main() {
    for n in 1..=96i64 {
        let mut a = vec![0i64; 2 * n as usize + 1];
        for i in 0..n {
            for j in 0..n {
                a[(1 + i + j) as usize] += 1;
            }
        }
        assert_eq!(
            a.iter().map(|x| x * x).sum::<i64>(),
            (2 * n * n * n + n) / 3
        );
        assert_eq!(
            a.windows(2).map(|v| (v[0] - v[1]).pow(2)).sum::<i64>(),
            2 * n
        );
    }
    assert!(2 * 1591i64.pow(3) > 1600i64.pow(3));
    let mut roots = vec![];
    for i in 0..3 {
        let mut e = [0; 3];
        e[i] = 2;
        roots.push(e);
        for j in i + 1..3 {
            for s in [-1, 1] {
                e[i] = 1;
                e[j] = s;
                roots.push(e);
                e[j] = 0;
            }
        }
    }
    assert_eq!(roots.len(), 9);
    let mut orbit = BTreeSet::new();
    for i in -3i64..=3 {
        for j in -3i64..=3 {
            for k in -3i64..=3 {
                let mut p = [i.abs(), j.abs(), k.abs()];
                p.sort();
                if p == [1, 2, 3] {
                    orbit.insert([i, j, k]);
                }
            }
        }
    }
    assert_eq!(orbit.len(), 48);
    let mut support = BTreeSet::new();
    let mut degrees = vec![];
    for &r in &roots {
        let deg = roots.iter().filter(|&&s| dot(r, s) != 0).count();
        assert_eq!(deg, if dot(r, r) == 4 { 5 } else { 7 });
        degrees.push(deg);
        for &w in &orbit {
            for k in -64..=64 {
                let mut v: V = std::array::from_fn(|i| (w[i] + k * r[i]).abs());
                v.sort();
                if v[0] > 0 && v[0] < v[1] && v[1] < v[2] {
                    assert_eq!(v.iter().sum::<i64>() % 2, 0);
                    support.insert(v);
                }
            }
        }
    }
    // Units of 1/9 in tau powers.
    let (strip, core, mean) = (6, 4, 18);
    assert_eq!(strip * 3, mean);
    assert!(4 > 3);
    for (base, power) in [(18, 0), (18 - 2 * strip, 3), (0, 5)] {
        assert!(base + power * core >= mean && power < 6);
    }
    assert!(4 * core < mean && 18 - 2 * strip + 3 * (core - 1) < mean);
    assert_eq!(15 * strip - mean, 2 * 9 * 4);
    assert_eq!(21 * core - mean, 2 * 9 * 11 / 3);
    println!(
        "96 kernels, {} regular dominant shifts at bandwidth 64, degrees {degrees:?}",
        support.len()
    );
    println!("mean 2, costs 4 and 11/3, squared core tail insufficient");
}
