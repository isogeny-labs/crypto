fn residues(q: i64, p: i64, a: i64, d: i64, critical: bool) -> u64 {
    let mut bits = 0;
    for t in 1..q {
        if (t * t - p) % q == 0 {
            continue;
        }
        let w = t + p * (1..q).find(|i| i * t % q == 1).unwrap();
        if critical && (3 * w * w + 2 * a * w + d) % q == 0 {
            continue;
        }
        let e = (-w * (w * w + a * w + d)).rem_euclid(q);
        bits |= 1 << e;
    }
    bits
}
fn direct(q: i64, p: i64, a: i64, d: i64) -> u64 {
    let mut bits = 0;
    for e in 0..q {
        let b = d + 3 * p;
        for t in 1..q {
            let (mut v, mut deriv) = (1, 0);
            for c in [a, b, e + 2 * p * a, p * b, p * p * a, p * p * p] {
                deriv = (deriv * t + v) % q;
                v = (v * t + c) % q;
            }
            if v == 0 && deriv != 0 && (t * t - p) % q != 0 {
                bits |= 1 << e;
                break;
            }
        }
    }
    bits
}
fn gaps() {
    let mut orders = 0;
    let mut equality = 0;
    for mut k in 0..256 {
        let mut prefix = 0usize;
        let mut seen = Vec::new();
        for _ in 0..4 {
            let i = k % 4;
            k /= 4;
            if seen.contains(&i) {
                break;
            }
            seen.push(i);
        }
        if seen.len() != 4 {
            continue;
        }
        orders += 1;
        for (j, &i) in seen.iter().take(3).enumerate() {
            prefix |= 1 << i;
            let mut pair = 0;
            let mut end = 0;
            for l in 0..4 {
                for r in l + 1..=4 {
                    let support = (1 << r) - (1 << l);
                    if support & prefix == support {
                        if l == 0 || r == 4 {
                            end += 1;
                        } else {
                            pair += 1;
                        }
                    }
                }
            }
            let slack = 3 * (j + 1 + pair) - 4 * pair - 2 * end;
            let mut sum = 0;
            let mut z = 0;
            while z < 4 {
                if (prefix >> z) & 1 == 0 {
                    z += 1;
                    continue;
                }
                let start = z;
                while z < 4 && (prefix >> z) & 1 == 1 {
                    z += 1;
                }
                let n = z - start;
                sum += n * (if start == 0 || z == 4 { 3 } else { 5 } - n);
            }
            assert_eq!(2 * slack, sum);
            if slack == 0 {
                assert!(j == 2 && (prefix == 7 || prefix == 14));
                assert!(300 * (j + 1 + pair) < 401 * pair + 200 * end);
                equality += 1;
            }
        }
    }
    assert_eq!((orders, equality), (24, 12));
    println!("gap orders={orders} critical prefixes={equality}");
}
fn main() {
    let mut tests = 0;
    let mut false_hits = 0;
    for q in [11, 13, 17, 19] {
        for p in 1..q {
            for a in 0..q {
                for d in 0..q {
                    let b = residues(q, p, a, d, true);
                    assert_eq!(direct(q, p, a, d), b);
                    assert!(6 * b.count_ones() as i64 >= q - 7);
                    false_hits += (residues(q, p, a, d, false) & !b).count_ones();
                    tests += 1;
                }
            }
        }
    }
    assert!(false_hits > 0);
    println!("parameter triples={tests} spurious residue hits={false_hits}");
    let mut miss = 1;
    let mut second = 1;
    let mut amp = vec![1i64; 143];
    let mut absent = vec![true; 143];
    for q in [11, 13] {
        let mask = residues(q, 7, 0, 0, true);
        let h = mask.count_ones() as i64;
        miss *= q - h;
        second *= q * h * (q - h);
        for i in 0..143 {
            let hit = (mask >> (i as i64 % q)) & 1 != 0;
            absent[i] &= !hit;
            amp[i] *= if hit { q - h } else { -h };
        }
    }
    assert_eq!(amp.iter().sum::<i64>(), 0);
    assert_eq!(amp.iter().map(|v| v * v).sum::<i64>(), second);
    assert_eq!(absent.iter().filter(|&&b| b).count() as i64, miss);
    println!("CRT misses={miss} centered product second sum={second}");
    gaps();
}
