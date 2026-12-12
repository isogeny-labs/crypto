fn gcd(a: i64, b: i64) -> i64 {
    if b == 0 {
        a.abs()
    } else {
        gcd(b, a % b)
    }
}
fn freq(q: i64, a: i64, b: i64) -> Vec<[i64; 3]> {
    let mut out = Vec::new();
    for z in 1..q {
        if gcd(z, q) != 1 {
            continue;
        }
        for y in 0..q {
            let hits: Vec<_> = (0..q)
                .filter(|x| ((x + a * y + b * z) * z - y * y) % q == 0)
                .collect();
            assert_eq!(hits.len(), 1);
            out.push([hits[0], y, z]);
        }
    }
    out
}
fn local(p: i64, shared: bool, u: i64, v: i64, w: i64) -> i64 {
    let det = u * w - v * v;
    if !shared {
        return i64::from(det % p == 0 && w % p != 0);
    }
    let mut total = 0;
    for s in 0..p {
        for z in 1..p {
            if (z - w) % p != 0 && (z * (u - 2 * s * v + s * s * w) - det) % p == 0 {
                total += 1
            }
        }
    }
    total
}
fn main() {
    let mut tally = [0i64; 10];
    for (q, r, a, b) in [
        (15, 7, 0, 0),
        (15, 21, 1, -1),
        (35, 15, -1, 1),
        (21, 35, 1, 1),
        (15, 15, 0, 0),
        (35, 35, -1, -1),
        (21, 21, 1, 0),
    ] {
        let d = gcd(q, r);
        let m = q * r / d;
        let h = m / d;
        let ps: Vec<_> = [3, 5, 7].into_iter().filter(|p| m % p == 0).collect();
        assert_eq!(m, ps.iter().product());
        let at = |x: i64, y: i64, z: i64| {
            ((x.rem_euclid(m) * m + y.rem_euclid(m)) * m + z.rem_euclid(m)) as usize
        };
        let mut bins = vec![0i64; m.pow(3) as usize];
        let left = freq(q, a, b);
        let right = freq(r, a, b);
        for x in &left {
            for y in &right {
                let get = |i: usize| x[i] * (r / d) - y[i] * (q / d);
                bins[at(get(0), get(1), get(2))] += 1;
            }
        }
        let mut near = 0;
        let mut layers = std::collections::BTreeSet::new();
        let half = m / 2;
        for x in -half..=half {
            for v in -half..=half {
                for w in -half..=half {
                    let u = x + a * v + b * w;
                    let count = bins[at(x, v, w)];
                    let crt = ps
                        .iter()
                        .map(|&p| local(p, d % p == 0, u, v, w))
                        .product::<i64>();
                    assert_eq!(count, crt);
                    if count == 0 {
                        continue;
                    }
                    let f = gcd(gcd(d, u), gcd(v, w));
                    assert!(count <= d * f);
                    let det = u * w - v * v;
                    assert_eq!(det % (h * f * f), 0);
                    if x.abs() * 9 > m || v.abs() * 4 > m || w.abs() * 4 > m {
                        continue;
                    }
                    assert!(q <= 9 * 4 && r <= 9 * 4);
                    let n = det / h;
                    assert!(4 * n.abs() <= q * r);
                    layers.insert(n);
                    near += count;
                    if n == 0 {
                        tally[0] += 1
                    } else if n > 0 {
                        tally[1] += 1
                    } else {
                        tally[2] += 1
                    }
                    if w == 0 {
                        assert_eq!(q, r);
                        if v == 0 {
                            assert_eq!(x, 0);
                            tally[3] += 1
                        } else {
                            tally[4] += 1
                        }
                    } else {
                        if u == 0 {
                            tally[5] += 1;
                            assert_eq!(v % h, 0)
                        }
                        if f > 1 {
                            tally[6] += 1;
                            if n != 0 {
                                tally[7] += 1
                            }
                        }
                        if count > d {
                            tally[8] += 1
                        }
                        if n != 0 && v == 0 {
                            tally[9] += 1
                        }
                    }
                    for e in 1..=d {
                        if f % e != 0 {
                            continue;
                        }
                        assert_eq!(n % (e * e), 0);
                        assert_eq!((u / e) * (w / e), (v / e).pow(2) + n / (e * e) * h);
                        assert!(4 * (w / e).abs() * e <= m && 4 * (v / e).abs() * e <= m);
                    }
                }
            }
        }
        println!(
            "{q} x {r} shear ({a},{b}) bins={} near pairs={near} layers={}",
            bins.len(),
            layers.len()
        );
    }
    println!("zero positive negative diagonal horizontal vanishing nonprimitive nonprimitive-layer excess vertical {tally:?}");
    assert!(tally.into_iter().all(|v| v > 0));
}
