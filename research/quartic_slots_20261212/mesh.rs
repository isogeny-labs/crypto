fn main() {
    // Variables denote minus log base two. Overall shape maximum is one.
    let mut counts = [0u64; 3];
    let mut tight = 0;
    for floor in [1, 3, 9, 21, 50] {
        for g in 0..=floor {
            for s in 0..=g {
                for l in 0..=floor {
                    for r in 0..=floor {
                        if l.min(r).min(s) != 0 {
                            continue;
                        }
                        let a = l.min(g);
                        let b = r.min(s);
                        let c = l.min(s);
                        let m = a.max(b);
                        let d = l.max(g);
                        let e = r.max(s);
                        let q2 = d + g + s + e;
                        let k2 = q2 + 2 * (m + s);
                        let w2 = 2 * (g + 2 * s + b) + l + a + c + r;
                        assert_eq!(k2 + 2 * a.min(b) + b + c, w2);
                        assert!(2 * q2 >= k2);
                        assert!(k2 * 9 >= 8 * w2);
                        if 2 * q2 == k2 && k2 * 9 == 8 * w2 && k2 > 0 {
                            tight += 1
                        }
                        if r <= g {
                            counts[0] += 1;
                            assert!(d + g + s - e <= 2 * floor);
                            assert!(d + e >= g + s);
                        } else {
                            let left = d + g + s;
                            let right = r + 2 * s;
                            counts[if left >= right { 1 } else { 2 }] += 1;
                            let small = left.max(right);
                            let large = left.min(right);
                            assert_eq!(small + large, q2 + 2 * s);
                            assert!(large >= g + 2 * s);
                            assert!(2 * s + small - large <= 2 * floor);
                        }
                    }
                }
            }
        }
    }
    assert!(tight > 0 && counts.iter().all(|&x| x > 0));
    println!("translation and two shear orderings {counts:?}, simultaneous nontrivial equalities={tight}");
}
