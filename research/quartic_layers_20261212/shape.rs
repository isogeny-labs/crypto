fn main() {
    // Minus binary logs, scaled with p=2^200 and cover exponents rounded only for this finite grid.
    let mut cases = [[0usize; 3]; 3];
    let mut edges = 0;
    for (depth, split) in [(38, true), (42, false)] {
        let floor = 2 * depth;
        for j in 0..=floor {
            for s in 0..=j {
                for l in 0..=floor {
                    for r in 0..=floor {
                        if l.min(s).min(r) != 0 {
                            continue;
                        }
                        let a = l.min(j);
                        let b = r.min(s);
                        let c = l.min(s);
                        let m = a.max(b);
                        let d = l.max(j);
                        let e = r.max(s);
                        let x2 = d + j + s + e;
                        let w2 = 2 * (j + 2 * s + b) + l + a + c + r;
                        if w2 < 2 * depth {
                            continue;
                        }
                        let k2 = 2 * (m + s) + x2;
                        assert_eq!(w2, k2 + 2 * a.min(b) + b + c);
                        assert!(2 * x2 >= k2 && 9 * k2 >= 8 * w2);
                        let small = b.max(c);
                        let group = if !split {
                            2
                        } else if small >= 5 {
                            0
                        } else {
                            1
                        };
                        if split && small == 5 {
                            edges += 1
                        }
                        if group == 1 {
                            assert!(k2 >= 2 * depth - 5)
                        }
                        let q2 = 400 - x2;
                        assert!(q2 >= 60 && q2 * 45 <= 400 * 44);
                        let (t, h, v, branch) = if r <= j {
                            (e, j + s, d + j + s, 0)
                        } else {
                            let left = d + j + s;
                            let right = r + 2 * s;
                            let first = left.max(right);
                            let second = left.min(right);
                            assert!(second >= j + 2 * s);
                            assert_eq!(first + second, x2 + 2 * s);
                            (j, second - s, first, if left >= right { 1 } else { 2 })
                        };
                        assert!(2 * (200 - h) >= q2 && 2 * (300 - v) >= q2);
                        assert!(2 * (100 - t + 200 - h) * 44 >= 45 * q2);
                        cases[group][branch] += 1;
                    }
                }
            }
        }
    }
    assert!(edges > 0 && cases.iter().flatten().all(|&x| x > 0));
    println!("cluster, remaining and deep by center branch {cases:?} threshold equalities={edges}");
}
