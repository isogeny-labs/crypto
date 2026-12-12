//! Exact evaluation ranks and norm checks for the seven frozen slices.
use std::collections::BTreeSet;

type Point = (i64, i64);

fn power(mut base: i64, mut exp: i64, p: i64) -> i64 {
    let mut result = 1;
    while exp > 0 {
        if exp % 2 != 0 {
            result = result * base % p;
        }
        base = base * base % p;
        exp /= 2;
    }
    result
}

fn neg((x, y): Point, p: i64) -> Point {
    (x, (-y).rem_euclid(p))
}

fn add(left: Option<Point>, right: Option<Point>, p: i64) -> Option<Point> {
    let (Some((x, y)), Some((u, v))) = (left, right) else {
        return left.or(right);
    };
    if x == u && (y + v) % p == 0 {
        return None;
    }
    let (numerator, denominator) = if x == u {
        (3 * x * x + 1, 2 * y)
    } else {
        (v - y, u - x)
    };
    let slope = numerator.rem_euclid(p) * power(denominator.rem_euclid(p), p - 2, p) % p;
    let w = (slope * slope - x - u).rem_euclid(p);
    Some((w, (slope * (x - w) - y).rem_euclid(p)))
}

fn eval((x, y): Point, m: usize, p: i64) -> Vec<i64> {
    (0..=(m + 1) / 2)
        .map(|i| power(x, i as i64, p))
        .chain((0..=(m - 2) / 2).map(|i| y * power(x, i as i64, p) % p))
        .collect()
}

fn eliminate(rows: &mut [Vec<i64>], p: i64) -> Vec<usize> {
    let mut pivots = Vec::new();
    for j in 0..rows[0].len() {
        let rank = pivots.len();
        let Some(k) = (rank..rows.len()).find(|&k| rows[k][j] != 0) else {
            continue;
        };
        rows.swap(rank, k);
        let scale = power(rows[rank][j], p - 2, p);
        for entry in &mut rows[rank][j..] {
            *entry = *entry * scale % p;
        }
        let (done, remaining) = rows.split_at_mut(rank + 1);
        for row in remaining {
            let factor = row[j];
            if factor != 0 {
                for (x, y) in row[j..].iter_mut().zip(&done[rank][j..]) {
                    *x = (*x - factor * y).rem_euclid(p);
                }
            }
        }
        pivots.push(j);
        if pivots.len() == rows.len() {
            break;
        }
    }
    pivots
}

fn section(prefix: &[Point], target: Point, m: usize, p: i64) -> Vec<i64> {
    let at_target = eval(neg(target, p), m, p);
    let mut rows: Vec<_> = prefix
        .iter()
        .map(|&point| {
            eval(point, m, p)[1..]
                .iter()
                .zip(&at_target[1..])
                .map(|(v, t)| (v - t).rem_euclid(p))
                .collect()
        })
        .collect();
    let pivots = eliminate(&mut rows, p);
    assert_eq!(pivots.len(), m - 1);
    let mut result = vec![0; m];
    result[(0..m).find(|j| !pivots.contains(j)).unwrap()] = 1;
    for (row, &pivot) in rows.iter().zip(&pivots).rev() {
        result[pivot] = (-row.iter().zip(&result).map(|(x, y)| x * y).sum::<i64>()).rem_euclid(p);
    }
    result
}

fn multiply(a: &[i64], b: &[i64], p: i64) -> Vec<i64> {
    let mut result = vec![0; a.len() + b.len() - 1];
    for (i, x) in a.iter().enumerate() {
        for (j, y) in b.iter().enumerate() {
            result[i + j] = (result[i + j] + x * y).rem_euclid(p);
        }
    }
    result
}

fn check_norm(section: &[i64], prefix: &[Point], target: Point, residual: Point, p: i64) {
    let m = section.len();
    let at_target = eval(neg(target, p), m, p);
    let constant = (-section
        .iter()
        .zip(&at_target[1..])
        .map(|(x, y)| x * y)
        .sum::<i64>())
    .rem_euclid(p);
    let mut h = vec![constant];
    h.extend_from_slice(section);
    let (a, b) = h.split_at((m + 1) / 2 + 1);
    let mut norm = multiply(a, a, p);
    norm.resize(m + 2, 0);
    for (x, y) in norm
        .iter_mut()
        .zip(multiply(&[1, 1, 0, 1], &multiply(b, b, p), p))
    {
        *x = (*x - y).rem_euclid(p);
    }
    let mut expected = vec![1];
    for (x, _) in prefix.iter().copied().chain([target, residual]) {
        expected = multiply(&expected, &[-x, 1], p);
    }
    let lead = norm[m + 1];
    assert_ne!(lead, 0);
    assert_eq!(
        norm,
        expected.iter().map(|c| c * lead % p).collect::<Vec<_>>()
    );
}

fn monomials(
    left: usize,
    first: usize,
    width: usize,
    path: &mut Vec<usize>,
    out: &mut Vec<Vec<usize>>,
) {
    if left == 0 {
        out.push(path.clone());
        return;
    }
    for j in first..width {
        path.push(j);
        monomials(left - 1, j, width, path, out);
        path.pop();
    }
}

fn choose(m: usize, n: usize) -> usize {
    (0..n).fold(1, |value, j| value * (m - j) / (j + 1))
}

fn main() {
    println!("p,m,points,direct_reg,lift_reg,lift_H");
    for line in include_str!("fixtures.txt").lines() {
        let values: Vec<i64> = line
            .split_whitespace()
            .map(|s| s.parse().unwrap())
            .collect();
        let p = values[0];
        assert!(p <= 65537 && p > 3 && (2..).take_while(|d| d * d <= p).all(|d| p % d != 0));
        let points: Vec<_> = values[1..].chunks_exact(2).map(|c| (c[0], c[1])).collect();
        let m = points.len();
        assert!((2..=8).contains(&m));
        let mut forbidden = BTreeSet::new();
        for &(x, y) in &points {
            assert_eq!((y * y - x * x * x - x - 1).rem_euclid(p), 0);
            assert_ne!(y, 0);
            assert!(forbidden.insert(x));
        }
        let target = points[m - 1];
        let count = 1 << (m - 1);
        let mut residuals = BTreeSet::new();
        let mut sections = Vec::new();
        for mask in 0..count {
            let prefix: Vec<_> = points[..m - 1]
                .iter()
                .copied()
                .enumerate()
                .map(|(j, point)| {
                    if mask & (1 << j) == 0 {
                        point
                    } else {
                        neg(point, p)
                    }
                })
                .collect();
            let residual = prefix
                .iter()
                .fold(Some(target), |r, &point| add(r, Some(neg(point, p)), p))
                .unwrap();
            assert_ne!(residual.1, 0);
            assert!(!forbidden.contains(&residual.0));
            assert!(residuals.insert(residual.0));
            let h = section(&prefix, target, m, p);
            check_norm(&h, &prefix, target, residual, p);
            sections.push(h);
        }
        for column_count in [count - 1, count] {
            let mut matrix: Vec<_> = residuals
                .iter()
                .map(|&x| (0..column_count).map(|d| power(x, d as i64, p)).collect())
                .collect();
            assert_eq!(eliminate(&mut matrix, p).len(), column_count);
        }
        let mut hilbert = Vec::new();
        for d in 0..=m / 2 {
            let mut terms = Vec::new();
            monomials(2 * d, 0, m, &mut Vec::new(), &mut terms);
            let mut matrix: Vec<_> = sections
                .iter()
                .map(|h| {
                    terms
                        .iter()
                        .map(|term| term.iter().fold(1, |v, &j| v * h[j] % p))
                        .collect()
                })
                .collect();
            let rank = eliminate(&mut matrix, p).len();
            assert_eq!(rank, (0..=d).map(|j| choose(m, 2 * j)).sum::<usize>());
            hilbert.push(rank.to_string());
        }
        println!(
            "{p},{m},{count},{},{},{}",
            count - 1,
            m / 2,
            hilbert.join(" ")
        );
    }
}
