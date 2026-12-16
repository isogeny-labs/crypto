fn gcd(a: i64, b: i64) -> i64 {
    if b == 0 {
        a
    } else {
        gcd(b, a % b)
    }
}
fn frequencies(q: i64) -> Vec<[i64; 3]> {
    let mut v = Vec::new();
    for z in 1..q {
        if gcd(q, z) != 1 {
            continue;
        }
        for y in 0..q {
            let x = (0..q).find(|x| ((x + y) * z - y * y) % q == 0).unwrap();
            v.push([x, y, z])
        }
    }
    v
}
fn main() {
    let rows = [(77, 3), (91, 2), (95, 6)];
    let cap = 960;
    let mut diagonal = 0;
    let mut off = 0;
    let mut first = 0;
    let mut shared = 0;
    let mut coprime = 0;
    for (q, w) in rows {
        let left = frequencies(q);
        for (r, v) in rows {
            let right = frequencies(r);
            let d = gcd(q, r);
            let m = q * r / d;
            let mut hist = std::collections::BTreeMap::new();
            let mut count = 0;
            for x in &left {
                for y in &right {
                    let diff =
                        |i: usize| (x[i] * (r / d) - y[i] * (q / d) + m / 2).rem_euclid(m) - m / 2;
                    let z = diff(2);
                    if z.abs() * cap > m {
                        continue;
                    }
                    let b = diff(1);
                    if b.abs() * 3 * cap > m {
                        continue;
                    }
                    let a = diff(0);
                    if a.abs() * 3 * cap > m {
                        continue;
                    }
                    assert_eq!((a + b) * z, b * b);
                    assert_eq!(z == 0, q == r);
                    *hist.entry((a, b, z)).or_insert(0) += 1;
                    count += 1;
                }
            }
            assert!(hist.values().all(|&n| n <= d * d));
            if q == r {
                assert_eq!(count, left.len() as i64);
                diagonal += w * v * count
            } else {
                first += w * v * d;
                off += w * v * count;
                if d > 1 {
                    shared += count
                } else {
                    coprime += count
                }
            }
        }
    }
    assert!(shared > 0 && coprime > 0);
    assert!(diagonal < cap * cap * (3 * 3 + 2 * 2 + 6 * 6));
    assert!(off < cap * first * 40);
    println!("mass=11 weighted diagonal={diagonal} weighted off={off} weighted off gcd={first} shared={shared} coprime={coprime}");
}
