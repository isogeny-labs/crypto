fn main() {
    for p in [3i64, 5, 7, 11, 13, 17, 19, 23, 29] {
        let mut cone = Vec::new();
        for x in 0..p {
            for y in 0..p {
                for z in 1..p {
                    if (x * z - y * y) % p == 0 {
                        cone.push([x, y, z])
                    }
                }
            }
        }
        assert_eq!(cone.len() as i64, p * (p - 1));
        let idx = |x: i64, y: i64, z: i64| {
            ((x.rem_euclid(p) * p + y.rem_euclid(p)) * p + z.rem_euclid(p)) as usize
        };
        let mut table = vec![0i64; (p * p * p) as usize];
        for a in &cone {
            for b in &cone {
                table[idx(a[0] - b[0], a[1] - b[1], a[2] - b[2])] += 1;
            }
        }
        let mut iso = 0;
        let mut mx = 0;
        for u in 0..p {
            for v in 0..p {
                for w in 0..p {
                    let det = u * w - v * v;
                    let mut count = 0;
                    for s in 0..p {
                        let poly = u - 2 * s * v + s * s * w;
                        for z in 1..p {
                            if z != w && (z * poly - det) % p == 0 {
                                count += 1
                            }
                        }
                    }
                    assert_eq!(count, table[idx(u, v, w)]);
                    if u + v + w == 0 {
                        assert_eq!(count, p * (p - 1));
                        assert!(count > p)
                    } else {
                        if det % p == 0 {
                            iso += 1;
                            assert_eq!(count, if w == 0 { 0 } else { p - 2 })
                        }
                        assert!(count <= p);
                        mx = mx.max(count)
                    }
                }
            }
        }
        println!(
            "prime={p} differences={} nonzero isotropic={iso} peak excluding origin={mx} origin={}",
            p.pow(3),
            table[0]
        );
    }
}
