//! Exhaustive checkpoint patterns with independent degree and witness checks.
use std::collections::BTreeMap;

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

fn selections(n: usize, k: usize) -> Vec<Vec<usize>> {
    (0..(1_u64 << n))
        .filter(|v| v.count_ones() as usize == k)
        .map(|v| (0..n).filter(|&j| v & (1 << j) != 0).collect())
        .collect()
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
        c * pow(x, ((e >> (6 * j)) & 63) as i64, p) % p
    })
}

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

fn section_for(signed: &[(i64, i64)], r: (i64, i64), p: i64) -> Vec<i64> {
    let m = signed.len() + 1;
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

type Poly = BTreeMap<u64, i64>;

fn add_terms(to: &mut Poly, from: &Poly, scalar: i64, p: i64) {
    for (&term, &c) in from {
        let coefficient = to.entry(term).or_insert(0);
        *coefficient = (*coefficient + scalar * c).rem_euclid(p);
    }
    to.retain(|_, c| *c != 0);
}

fn multiply(left: &Poly, right: &Poly, p: i64) -> Poly {
    let mut result = Poly::new();
    for (&e, &x) in left {
        for (&f, &y) in right {
            let c = result.entry(e + f).or_insert(0);
            *c = (*c + x * y) % p;
        }
    }
    result.retain(|_, c| *c != 0);
    result
}

fn monic_norm_chart(m: usize, target: (i64, i64), p: i64) -> (Vec<Poly>, usize) {
    let xi = if (m + 1) % 2 == 0 { (m - 1) / 2 } else { m - 1 };
    let variables: Vec<_> = (0..m)
        .map(|i| {
            if i == xi {
                0
            } else {
                1_u64 << (6 * (i - usize::from(i > xi)))
            }
        })
        .collect();
    let mut q = vec![Poly::new(); m + 1];
    for i in 0..m {
        for j in i..m {
            let mut u = vec![0; m];
            u[i] = 1;
            let a = norm(&u, target, p);
            let row = if i == j {
                a
            } else {
                u[j] = 1;
                let ab = norm(&u, target, p);
                u[i] = 0;
                let b = norm(&u, target, p);
                ab.iter()
                    .zip(a)
                    .zip(b)
                    .map(|((c, a), b)| (c - a - b).rem_euclid(p))
                    .collect()
            };
            let monomial = variables[i] + variables[j];
            for (poly, c) in q.iter_mut().zip(row) {
                if c != 0 {
                    let old = poly.insert(monomial, c);
                    assert!(old.is_none());
                }
            }
        }
    }
    let sign = if (m + 1) % 2 == 0 { 1 } else { p - 1 };
    assert_eq!(q.pop().unwrap(), Poly::from([(0, sign)]));
    for row in &mut q {
        for c in row.values_mut() {
            *c = *c * sign % p;
        }
    }
    (q, xi)
}

fn evaluate(poly: &Poly, x: &[i64], p: i64) -> i64 {
    poly.iter()
        .map(|(&e, &c)| c * eval_monomial(e, x, p))
        .sum::<i64>()
        % p
}

type Expression = BTreeMap<usize, Poly>;

fn add_multiple(out: &mut Expression, multiplier: &Poly, expression: &Expression, p: i64) {
    for (&checkpoint, coefficient) in expression {
        add_terms(
            out.entry(checkpoint).or_default(),
            &multiply(multiplier, coefficient, p),
            -1,
            p,
        );
    }
}

fn keep(index: usize, mask: usize) -> bool {
    mask & (1 << (index - 1)) != 0
}

fn expand(base: &[i64], q: &[Poly], mask: usize, p: i64) -> Vec<Expression> {
    let m = q.len();
    let a = base.len() - 1 - m;
    let mut coeffs = vec![Expression::from([(0, Poly::from([(0, 1)]))])];
    let mut equations = Vec::new();
    for j in 1..=base.len() - 1 {
        let mut rhs = Expression::from([(0, Poly::from([(0, base[base.len() - 1 - j])]))]);
        for i in j.saturating_sub(a).max(1)..=m.min(j) {
            add_multiple(&mut rhs, &q[m - i], &coeffs[j - i], p);
        }
        if j > a {
            equations.push(rhs);
        } else if keep(j, mask) {
            rhs.entry(j).or_default().insert(0, p - 1);
            equations.push(rhs);
            coeffs.push(Expression::from([(j, Poly::from([(0, 1)]))]));
        } else {
            coeffs.push(rhs);
        }
    }
    equations
}

fn expression_degree(rows: &[Expression], variables: usize) -> usize {
    rows.iter()
        .flat_map(|row| row.iter())
        .flat_map(|(&index, poly)| {
            poly.iter()
                .filter(|(_, coefficient)| **coefficient != 0)
                .map(move |(&e, _)| {
                    (0..variables)
                        .map(|j| ((e >> (6 * j)) & 63) as usize)
                        .sum::<usize>()
                        + usize::from(index != 0)
                })
        })
        .max()
        .unwrap_or(0)
}

fn predicted_degree(a: usize, m: usize, mask: usize) -> usize {
    if a == 0 {
        return 2;
    }
    let mut degree = if mask == 0 { 0 } else { 3 };
    let mut previous = 0;
    let mut group_size = 0;
    let mut start = 0;
    for j in (1..=a).filter(|&i| !keep(i, mask)) {
        if group_size != 0 && j - previous > m {
            degree = degree.max(2 * (group_size + 1) + usize::from(start != 1));
            group_size = 0;
        }
        if group_size == 0 {
            start = j;
        }
        group_size += 1;
        previous = j;
    }
    if group_size != 0 {
        degree = degree.max(2 * (group_size + 1) + usize::from(start != 1));
    }
    degree
}

fn divide(mut f: Vec<i64>, q: &[i64], p: i64) -> (Vec<i64>, Vec<i64>) {
    let m = q.len() - 1;
    assert_eq!(q[m], 1);
    let mut quotient = Vec::new();
    for j in (m..f.len()).rev() {
        let c = f[j];
        quotient.push(c);
        for (i, &term) in q.iter().enumerate() {
            f[j - m + i] = (f[j - m + i] - term * c).rem_euclid(p);
        }
    }
    f.truncate(m);
    (quotient, f)
}

fn chart_value(rows: &[Expression], u: &[i64], carry: &[i64], p: i64) -> Vec<i64> {
    rows.iter()
        .map(|row| {
            row.iter()
                .map(|(index, poly)| carry[*index] * evaluate(poly, u, p))
                .sum::<i64>()
                % p
        })
        .collect()
}

fn signed_support(base: &[(i64, i64)], m: usize, r: (i64, i64), p: i64) -> Vec<Vec<(i64, i64)>> {
    let mut hits = Vec::new();
    for subset in selections(base.len(), m) {
        for mask in 0..(1 << m) {
            let signed: Vec<_> = subset
                .iter()
                .enumerate()
                .map(|(i, &j)| {
                    let (x, y) = base[j];
                    (x, if mask & (1 << i) == 0 { y } else { p - y })
                })
                .collect();
            if signed
                .iter()
                .fold(None, |acc, &point| add(acc, Some(point), p))
                == Some(r)
            {
                hits.push(signed);
            }
        }
    }
    hits
}

fn witness_values(
    prefix: &[(i64, i64)],
    r: (i64, i64),
    xi: usize,
    base: &[i64],
    p: i64,
) -> (Vec<i64>, Vec<i64>, Vec<i64>) {
    let mut u = section_for(prefix, r, p);
    assert_ne!(u[xi], 0);
    let inverse = pow(u[xi], p - 2, p);
    for v in &mut u {
        *v = *v * inverse % p;
    }
    let mut q = norm(&u, r, p);
    let inverse = pow(*q.last().unwrap(), p - 2, p);
    for v in &mut q {
        *v = *v * inverse % p;
    }
    let (quotient, remainder) = divide(base.to_vec(), &q, p);
    u.remove(xi);
    (u, quotient, remainder)
}

fn main() {
    println!("p,m,b,case,masks,group_hits,min_checkpoints_by_degree");
    for line in include_str!("fixtures.csv").lines().skip(1) {
        let parts: Vec<_> = line
            .split(',')
            .map(|v| v.parse::<usize>().unwrap())
            .collect();
        let [p, m, b]: [usize; 3] = parts.try_into().unwrap();
        assert!(p <= 65537 && (2..).take_while(|d| d * d <= p).all(|d| p % d != 0));
        let p = p as i64;
        let a = b - m;
        let limit: usize = (b - m + 1..=b).sum();
        let points = multiples(p, 2 * (limit + 1));
        let base = product_of_roots(points[..b].iter().map(|x| x.0), p);
        let mut cases = vec![("hit", limit), ("miss", limit + 1)];
        if a >= 2 && limit - 2 > b {
            cases.push(("multi", limit - 2));
        }
        for (label, target) in cases {
            let r = points[target - 1];
            let hits = signed_support(&points[..b], m, r, p);
            match label {
                "hit" => assert_eq!(hits.len(), 1),
                "miss" => assert!(hits.is_empty()),
                _ => assert!(hits.len() > 1),
            }
            let (q, xi) = monic_norm_chart(m, r, p);
            let controls: Vec<_> = if hits.is_empty() {
                vec![witness_values(&points[b - m..b - 1], r, xi, &base, p)]
            } else {
                hits.iter()
                    .map(|hit| witness_values(&hit[..m - 1], r, xi, &base, p))
                    .collect()
            };
            let mut minimum = vec![usize::MAX; 2 * (a + 1) + 2];
            for mask in 0..(1_usize << a) {
                let rows = expand(&base, &q, mask, p);
                let degree = expression_degree(&rows, m - 1);
                assert_eq!(
                    degree,
                    predicted_degree(a, m, mask),
                    "{p},{m},{b},{label},{mask}"
                );
                let k = mask.count_ones() as usize;
                for value in &mut minimum[degree..] {
                    *value = (*value).min(k);
                }
                for (u, carry, remainder) in &controls {
                    let values = chart_value(&rows, u, carry, p);
                    assert!(values[..k].iter().all(|&c| c == 0));
                    assert_eq!(
                        &values[k..],
                        remainder.iter().rev().copied().collect::<Vec<_>>()
                    );
                    assert_eq!(remainder.iter().all(|&x| x == 0), !hits.is_empty());
                    if k != 0 {
                        let mut changed = carry.clone();
                        changed[1 + mask.trailing_zeros() as usize] =
                            (changed[1 + mask.trailing_zeros() as usize] + 1) % p;
                        assert_ne!(chart_value(&rows, u, &changed, p)[0], 0);
                    }
                }
            }
            let mut observed = Vec::new();
            for (d, &res) in minimum.iter().enumerate().skip(2) {
                let theory = (0..=a).find(|&k| {
                    if d == 2 {
                        return a == 0;
                    }
                    let h0 = d / 2 - 1;
                    let h = (d - 1) / 2 - 1;
                    a - k <= h0 + h * (k / m)
                });
                assert_eq!(theory.unwrap_or(usize::MAX), res);
                if res != usize::MAX {
                    observed.push(format!("{d}:{res}"));
                }
            }
            println!(
                "{p},{m},{b},{label},{},{},{}",
                1_usize << a,
                hits.len(),
                observed.join(" ")
            );
        }
    }
}
