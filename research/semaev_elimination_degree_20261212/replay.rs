//! Exact transverse-line support checks and independent small-arity resultants.
use std::collections::BTreeSet;

type Point = Option<(i64, i64)>;

fn pow(mut x: i64, mut n: i64, p: i64) -> i64 {
    let mut y = 1;
    while n > 0 {
        if n % 2 == 1 {
            y = y * x % p;
        }
        x = x * x % p;
        n /= 2;
    }
    y
}

fn add(left: Point, right: Point, p: i64) -> Point {
    let (Some((x, y)), Some((v, w))) = (left, right) else {
        return left.or(right);
    };
    if x == v && (y + w) % p == 0 {
        return None;
    }
    let (num, den) = if x == v {
        (3 * x * x + 1, 2 * y)
    } else {
        (w - y, v - x)
    };
    let slope = num.rem_euclid(p) * pow(den.rem_euclid(p), p - 2, p) % p;
    let z = (slope * slope - x - v).rem_euclid(p);
    Some((z, (slope * (x - z) - y).rem_euclid(p)))
}

fn multiples(p: i64, through: usize) -> Vec<(i64, i64)> {
    // Deterministically select the first point whose first 2S multiples exclude O.
    for x in 0..p {
        let rhs = (x * x * x + x + 1) % p;
        if let Some(y) = (1..p).find(|y| y * y % p == rhs) {
            let g = Some((x, y));
            let powers: Vec<_> = std::iter::successors(g, |&point| add(Some(point), g, p))
                .take(through)
                .collect();
            if powers.len() == through {
                return powers;
            }
        }
    }
    panic!("fixture field did not yield its required point");
}

fn choose(n: usize, k: usize) -> usize {
    (0..k).fold(1, |c, j| c * (n - j) / (j + 1))
}

fn selections(n: usize, k: usize) -> Vec<Vec<usize>> {
    (0..(1_u64 << n))
        .filter(|v| v.count_ones() as usize == k)
        .map(|v| (0..n).filter(|&j| v & (1 << j) != 0).collect())
        .collect()
}

fn product_of_roots(xs: impl Iterator<Item = i64>, p: i64) -> Vec<i64> {
    xs.fold(vec![1], |f, x| {
        let mut out = vec![0; f.len() + 1];
        for (j, &c) in f.iter().enumerate() {
            out[j] = (out[j] - c * x).rem_euclid(p);
            out[j + 1] = c;
        }
        out
    })
}

fn multiply(a: &[i64], b: &[i64], p: i64) -> Vec<i64> {
    let mut values = vec![0; a.len() + b.len() - 1];
    for (i, &x) in a.iter().enumerate() {
        for (j, &y) in b.iter().enumerate() {
            values[i + j] = (values[i + j] + x * y).rem_euclid(p);
        }
    }
    values
}

fn scale(poly: &[i64], constant: i64, p: i64) -> Vec<i64> {
    poly.iter().map(|x| (constant * x).rem_euclid(p)).collect()
}

fn subtract(left: &[i64], right: &[i64], p: i64) -> Vec<i64> {
    assert_eq!(left.len(), right.len());
    left.iter()
        .zip(right)
        .map(|(x, y)| (x - y).rem_euclid(p))
        .collect()
}

fn s3(a: i64, b: i64, p: i64) -> [i64; 3] {
    let ab = a * b % p;
    [
        ((ab - 1) * (ab - 1) - 4 * (a + b)).rem_euclid(p),
        (-2 * ((a + b) * (ab + 1) + 2)).rem_euclid(p),
        ((a - b) * (a - b)).rem_euclid(p),
    ]
}

fn s4(a: i64, b: i64, r: i64, p: i64) -> Vec<i64> {
    let [c, b, a] = s3(a, b, p);
    // Coefficients of S3(R,X,Z) in Z, represented as polynomials in X.
    let g2 = [r * r % p, (-2 * r).rem_euclid(p), 1];
    let g1 = [
        (-2 * (r + 2)).rem_euclid(p),
        (-2 * (r * r + 1)).rem_euclid(p),
        (-2 * r).rem_euclid(p),
    ];
    let g0 = [
        (1 - 4 * r).rem_euclid(p),
        (-2 * r - 4).rem_euclid(p),
        r * r % p,
    ];
    let u = subtract(&scale(&g0, a, p), &scale(&g2, c, p), p);
    let v = subtract(&scale(&g1, a, p), &scale(&g2, b, p), p);
    let w = subtract(&scale(&g0, b, p), &scale(&g1, c, p), p);
    // Res(aZ²+bZ+c, dZ²+eZ+f) = (af-cd)² - (ae-bd)(bf-ce).
    subtract(&multiply(&u, &u, p), &multiply(&v, &w, p), p)
}

fn main() {
    println!("p,m,b,line_degree,distinct_roots,checked_with_resultant,full_width,full_rows");
    for line in include_str!("fixtures.csv").lines().skip(1) {
        let parameters: Vec<usize> = line.split(',').map(|v| v.parse().unwrap()).collect();
        let [p, m, b]: [usize; 3] = parameters.try_into().unwrap();
        assert!(p <= 65537 && (2..).take_while(|d| d * d <= p).all(|d| p % d != 0));
        let p = p as i64;
        let target = 3_usize.pow((b - 1) as u32);
        let points = multiples(p, 3 * target);
        let r = points[target - 1];
        let prefix: Vec<_> = (0..b - 1)
            .map(|i| points[3_usize.pow(i as u32) - 1])
            .collect();
        let prefix_x: BTreeSet<_> = prefix.iter().map(|point| point.0).collect();
        assert_eq!(prefix_x.len(), b - 1);
        let mut residuals = BTreeSet::new();
        let mut product = vec![1];
        for indices in selections(b - 1, m - 1) {
            let mut section_roots = BTreeSet::new();
            for mask in 0..(1_u64 << (m - 1)) {
                let residual = indices
                    .iter()
                    .enumerate()
                    .fold(Some(r), |point, (bit, &i)| {
                        let (x, y) = prefix[i];
                        let negative_sign = mask & (1 << bit) == 0;
                        let y = if negative_sign { p - y } else { y };
                        add(point, Some((x, y)), p)
                    })
                    .unwrap();
                assert_ne!(residual.1, 0);
                assert!(!prefix_x.contains(&residual.0));
                assert!(section_roots.insert(residual.0));
                assert!(residuals.insert(residual.0));
            }
            if m <= 3 {
                let direct = if m == 2 {
                    s3(prefix[indices[0]].0, r.0, p).to_vec()
                } else {
                    s4(prefix[indices[0]].0, prefix[indices[1]].0, r.0, p)
                };
                assert_eq!(direct.len(), section_roots.len() + 1);
                let leading = *direct.last().unwrap();
                assert_ne!(leading, 0);
                let curve_poly = product_of_roots(section_roots.iter().copied(), p);
                assert_eq!(direct, scale(&curve_poly, leading, p));
                product = multiply(&product, &direct, p);
            }
        }
        let degree = (1 << (m - 1)) * choose(b - 1, m - 1);
        assert_eq!(residuals.len(), degree);
        if m <= 3 {
            let leading = *product.last().unwrap();
            assert_eq!(
                product,
                scale(&product_of_roots(residuals.iter().copied(), p), leading, p)
            );
        }
        let a = b - m;
        let d = 1 + b - ((m + 1) / 2).max(a + 1);
        let width = choose(m + 2 * d - 1, m - 1) * choose(a + d, d);
        let rows = b * choose(m + 2 * d - 3, m - 1) * choose(a + d - 1, d - 1);
        println!(
            "{p},{m},{b},{degree},{},{},{width},{rows}",
            residuals.len(),
            m <= 3
        );
    }
}
