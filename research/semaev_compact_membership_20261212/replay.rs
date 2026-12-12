//! Exact bounded-degree closure over the Segre–Veronese ring.
use std::collections::HashMap;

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

fn packed_monomials(n: usize, d: usize) -> Vec<u64> {
    fn visit(n: usize, d: usize, j: usize, acc: u64, out: &mut Vec<u64>) {
        if j == n - 1 {
            out.push(acc | ((d as u64) << (4 * j)));
            return;
        }
        for e in 0..=d {
            visit(n, d - e, j + 1, acc | ((e as u64) << (4 * j)), out);
        }
    }
    assert!(n <= 16 && d < 16);
    let mut out = Vec::new();
    visit(n, d, 0, 0, &mut out);
    out
}

struct Rank {
    pivots: Vec<Option<Vec<i64>>>,
    count: usize,
    p: i64,
}

impl Rank {
    fn new(width: usize, p: i64) -> Self {
        Self {
            pivots: vec![None; width],
            count: 0,
            p,
        }
    }

    fn add(&mut self, mut row: Vec<i64>) {
        for col in 0..row.len() {
            let factor = row[col];
            if factor == 0 {
                continue;
            }
            if let Some(pivot) = &self.pivots[col] {
                let p = self.p;
                for (x, &y) in row[col..].iter_mut().zip(pivot) {
                    let residue = (*x - factor * y) % p;
                    *x = if residue < 0 { residue + p } else { residue };
                }
            } else {
                let inv = pow(factor, self.p - 2, self.p);
                for x in &mut row[col..] {
                    *x = *x * inv % self.p;
                }
                self.pivots[col] = Some(row.split_off(col));
                self.count += 1;
                break;
            }
        }
    }
}

fn eval_basis((x, y): (i64, i64), m: usize, p: i64) -> Vec<i64> {
    (1..=(m + 1) / 2)
        .map(|j| pow(x, j as i64, p))
        .chain((0..=(m - 2) / 2).map(|j| y * pow(x, j as i64, p) % p))
        .collect()
}

fn eval_monomial(e: u64, x: &[i64], p: i64) -> i64 {
    x.iter().enumerate().fold(1, |c, (j, &x)| {
        c * pow(x, ((e >> (4 * j)) & 15) as i64, p) % p
    })
}

type ProductTerm = (u64, u64);

fn norm(u: &[i64], r: (i64, i64), p: i64) -> Vec<i64> {
    fn convolution(a: &[i64], b: &[i64], p: i64) -> Vec<i64> {
        let mut out = vec![0; a.len() + b.len() - 1];
        for (i, &x) in a.iter().enumerate() {
            for (j, &y) in b.iter().enumerate() {
                out[i + j] = (out[i + j] + x * y).rem_euclid(p);
            }
        }
        out
    }
    let m = u.len();
    let target = eval_basis((r.0, p - r.1), m, p);
    let mut section = vec![(-u.iter().zip(&target).map(|(x, y)| x * y).sum::<i64>()).rem_euclid(p)];
    section.extend(u);
    let (a, b) = section.split_at((m + 1) / 2 + 1);
    let mut n = convolution(a, a, p);
    n.resize(m + 2, 0);
    for (x, y) in n
        .iter_mut()
        .zip(convolution(&[1, 1, 0, 1], &convolution(b, b, p), p))
    {
        *x = (*x - y).rem_euclid(p);
    }
    let mut q = vec![0; m + 1];
    for i in (0..=m).rev() {
        q[i] = n[i + 1];
        n[i] = (n[i] + r.0 * q[i]).rem_euclid(p);
    }
    assert_eq!(n[0], 0);
    q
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

fn columns(m: usize, a: usize, d: usize) -> Vec<ProductTerm> {
    let w = packed_monomials(a + 1, d);
    packed_monomials(m, 2 * d)
        .into_iter()
        .flat_map(|u| w.iter().map(move |&w| (u, w)))
        .collect()
}

fn product_constraints(
    m: usize,
    a: usize,
    r: (i64, i64),
    base_poly: &[i64],
    p: i64,
) -> Vec<Vec<(ProductTerm, i64)>> {
    let b = m + a;
    let mut rows = vec![Vec::new(); b];
    for i in 0..m {
        for j in i..m {
            // Polarize the explicit norm map to obtain its coefficient of ui*uj.
            let mut u = vec![0; m];
            u[i] = 1;
            let qi = norm(&u, r, p);
            let q = if j == i {
                qi
            } else {
                u[j] = 1;
                let qij = norm(&u, r, p);
                u[i] = 0;
                let qj = norm(&u, r, p);
                qij.iter()
                    .zip(&qi)
                    .zip(&qj)
                    .map(|((q, qi), qj)| (q - qi - qj).rem_euclid(p))
                    .collect()
            };
            for k in 0..=a {
                let e = (1_u64 << (4 * i)) + (1_u64 << (4 * j));
                let f = 1_u64 << (4 * k);
                for (n, row) in rows.iter_mut().enumerate() {
                    let mut coefficient = if (k..=k + m).contains(&n) {
                        q[n - k]
                    } else {
                        0
                    };
                    if k == a {
                        coefficient = (coefficient - q[m] * base_poly[n]).rem_euclid(p);
                    }
                    if coefficient != 0 {
                        row.push(((e, f), coefficient));
                    }
                }
            }
        }
    }
    rows
}

fn section_for(signed: &[(i64, i64)], r: (i64, i64), p: i64) -> Vec<i64> {
    let m = signed.len();
    let mut rank = Rank::new(m, p);
    let at_target = eval_basis((r.0, p - r.1), m, p);
    for &point in signed {
        rank.add(
            eval_basis(point, m, p)
                .iter()
                .zip(&at_target)
                .map(|(x, y)| (x - y).rem_euclid(p))
                .collect(),
        );
    }
    assert_eq!(rank.count, m - 1);
    let mut u = vec![0; m];
    u[rank.pivots.iter().position(Option::is_none).unwrap()] = 1;
    for (j, pivot) in rank.pivots.iter().enumerate().rev() {
        if let Some(row) = pivot {
            u[j] = (-row.iter().zip(&u[j..]).map(|(x, y)| x * y).sum::<i64>()).rem_euclid(p);
        }
    }
    u
}

fn curve_witnesses(
    base: &[(i64, i64)],
    m: usize,
    target: usize,
    r: (i64, i64),
    p: i64,
) -> Vec<(Vec<i64>, Vec<i64>)> {
    let mut witnesses = Vec::new();
    for subset in selections(base.len(), m) {
        for mask in 0..(1_u64 << m) {
            let mut scalar_sum = 0;
            let signed: Vec<_> = subset
                .iter()
                .enumerate()
                .map(|(j, &i)| {
                    let (x, y) = base[i];
                    let sign = if mask & (1 << j) == 0 { 1 } else { -1 };
                    scalar_sum += sign * (i as i64 + 1);
                    (x, (sign * y).rem_euclid(p))
                })
                .collect();
            let sum = signed
                .iter()
                .fold(None, |acc, &point| add(acc, Some(point), p));
            assert_eq!(sum == Some(r), scalar_sum == target as i64);
            if sum != Some(r) {
                continue;
            }
            let u = section_for(&signed, r, p);
            let q = norm(&u, r, p);
            let expected = product_of_roots(signed.iter().map(|point| point.0), p);
            assert_ne!(q[m], 0);
            assert_eq!(q, expected.iter().map(|c| c * q[m] % p).collect::<Vec<_>>());
            let quotient = product_of_roots(
                base.iter()
                    .enumerate()
                    .filter(|(i, _)| !subset.contains(i))
                    .map(|(_, point)| point.0),
                p,
            );
            witnesses.push((u, quotient));
        }
    }
    witnesses
}

fn check_degree(
    m: usize,
    a: usize,
    d: usize,
    constraints: &[Vec<(ProductTerm, i64)>],
    witnesses: &[(Vec<i64>, Vec<i64>)],
    p: i64,
) -> (usize, usize) {
    let terms = columns(m, a, d);
    let width = terms.len();
    let index: HashMap<_, _> = terms
        .iter()
        .copied()
        .enumerate()
        .map(|(i, t)| (t, i))
        .collect();
    let mut evaluation = Rank::new(width, p);
    for (u, w) in witnesses {
        assert!(constraints.iter().all(|row| row
            .iter()
            .map(|&((e, f), c)| eval_monomial(e, u, p) * eval_monomial(f, w, p) % p * c)
            .sum::<i64>()
            % p
            == 0));
        evaluation.add(
            terms
                .iter()
                .map(|&(e, f)| eval_monomial(e, u, p) * eval_monomial(f, w, p) % p)
                .collect(),
        );
    }
    assert_eq!(evaluation.count, witnesses.len());
    let mut macaulay = Rank::new(width, p);
    let shifts = columns(m, a, d - 1);
    'complete: for constraint in constraints {
        for &(hh, jj) in &shifts {
            let mut row = vec![0; width];
            for &((e, f), c) in constraint {
                row[index[&(e + hh, f + jj)]] = c;
            }
            macaulay.add(row);
            if macaulay.count + evaluation.count == width {
                break 'complete;
            }
        }
    }
    assert_eq!(macaulay.count + evaluation.count, width);
    (width, macaulay.count)
}

fn main() {
    println!("p,m,b,case,affine_coordinates,degree,columns,rank,signed_witnesses");
    for line in include_str!("fixtures.csv").lines().skip(1) {
        let values: Vec<usize> = line
            .split(',')
            .take(3)
            .map(|x| x.parse().unwrap())
            .collect();
        let [p, m, b]: [usize; 3] = values.try_into().unwrap();
        assert!(p <= 65537 && (2..).take_while(|d| d * d <= p).all(|d| p % d != 0));
        let p = p as i64;
        let a = b - m;
        let d = 1 + b - ((m + 1) / 2).max(a + 1);
        let limit: usize = (b - m + 1..=b).sum();
        let powers = multiples(p, 2 * (limit + 1));
        let base = &powers[..b];
        let poly = product_of_roots(base.iter().map(|point| point.0), p);
        let mut cases = vec![("hit", limit), ("miss", limit + 1)];
        if a >= 2 && limit - 2 > b {
            cases.push(("multi", limit - 2));
        }
        for (label, target) in cases {
            let r = powers[target - 1];
            let constraints = product_constraints(m, a, r, &poly, p);
            let witnesses = curve_witnesses(base, m, target, r, p);
            match label {
                "hit" => assert_eq!(witnesses.len(), 1),
                "miss" => assert!(witnesses.is_empty()),
                _ => assert!(witnesses.len() > 1),
            }
            let (width, rank) = check_degree(m, a, d, &constraints, &witnesses, p);
            let coordinates = choose(m + 1, 2) * (a + 1) - 1;
            println!(
                "{p},{m},{b},{label},{coordinates},{d},{width},{rank},{}",
                witnesses.len()
            );
        }
    }
}
