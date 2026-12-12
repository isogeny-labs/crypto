use std::collections::BTreeMap;
fn gcd(a: i64, b: i64) -> i64 {
    if b == 0 {
        a
    } else {
        gcd(b, a % b)
    }
}
fn part(mut x: i64) -> i64 {
    for i in 2..=x {
        while x % (i * i) == 0 {
            x /= i * i;
        }
    }
    x
}
fn main() {
    let (q, r) = (129, 141);
    let d = gcd(q, r);
    let m = q * r / d;
    let scale = 10 * r;
    let width = 3 * scale;
    assert!(4 * scale * scale <= width * width);
    let mut lifts = BTreeMap::new();
    for x in 0..q {
        for y in 0..r {
            let k = (x * (r / d) - y * (q / d) + m / 2).rem_euclid(m) - m / 2;
            lifts.entry(k).or_insert_with(Vec::new).push((x, y));
        }
    }
    assert_eq!(lifts.len() as i64, m);
    assert!(lifts.values().all(|v| v.len() as i64 == d));
    let first = |y: i64, z: i64, p: i64| {
        (0..p)
            .find(|&x| ((x + y + z) * z - y * y) % p == 0)
            .unwrap()
    };
    let (mut close, mut shear) = (0, 0);
    for (&w, zs) in &lifts {
        if w.abs() * width > m || w == 0 {
            continue;
        }
        for (&v, ys) in &lifts {
            if v.abs() * width > m {
                continue;
            }
            let mut count = 0;
            for &(z, t) in zs {
                if gcd(z, q) != 1 || gcd(t, r) != 1 {
                    continue;
                }
                for &(y, s) in ys {
                    let u = (first(y, z, q) * (r / d) - first(s, t, r) * (q / d) + m / 2)
                        .rem_euclid(m)
                        - m / 2;
                    let det = (u + v + w) * w - v * v;
                    assert_eq!(det % (q * r / (d * d)), 0);
                    if u.abs() * width <= m {
                        assert_eq!(det, 0);
                        count += 1;
                        shear += usize::from(u * w != v * v);
                    }
                }
            }
            assert!(count <= d * d);
            close += count;
        }
    }
    assert!(shear > 0);
    let mut exact = 0;
    for x in 1..=120 {
        for z in 1..=80 {
            let square = (x * z as i64).isqrt().pow(2) == x * z;
            assert_eq!(square, part(x) == part(z));
            exact += i64::from(square);
        }
    }
    assert_eq!(
        exact,
        (1..=80)
            .filter(|&s| part(s) == s)
            .map(|s| (120 / s).isqrt() * (80 / s).isqrt())
            .sum::<i64>()
    );
    // With a huge shear the centered difference (0,1,1) can satisfy only modular vanishing.
    let a = 1 + q * r / (d * d);
    assert!(a * scale * scale > width * width && (a - 1) % (q * r / (d * d)) == 0 && a != 1);
    let k = 2001i64;
    assert!(2 * 1000 < k && (k - 1) * 5 < 10 * k * k);
    assert!(10 * k - (k - 1) > 5 * k && 10 * k + (k - 1) < 20 * k);
    for t in [1653, 1659] {
        assert!(3 * (10000 - 4 * t) > 10000 && 5000 > 2 * t && 10000 > 6 * t);
    }
    assert!(3 * (10000 - 4 * 1659) < 3 * 3400);
    println!("gcd {d}, {close} close lifts with W nonzero, {shear} require shear");
    println!("{exact} positive square products, 2001-factor band, widths and cutoff pass");
}
