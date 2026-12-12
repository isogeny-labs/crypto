//! Replays explicit chart remainder degrees and independent long division.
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

fn packed_monomials(n: usize, d: usize) -> Vec<u64> {
    fn visit(n: usize, d: usize, j: usize, acc: u64, out: &mut Vec<u64>) {
        if j == n - 1 {
            out.push(acc | ((d as u64) << (6 * j)));
            return;
        }
        for e in 0..=d {
            visit(n, d - e, j + 1, acc | ((e as u64) << (6 * j)), out);
        }
    }
    assert!(n <= 10 && d < 64);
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

fn remainders(base: &[i64], q: &[Poly], p: i64) -> Vec<Poly> {
    let m = q.len();
    let b = base.len() - 1;
    let a = b - m;
    let mut quot = vec![Poly::from([(0, 1)])];
    for j in 1..=a {
        let mut term = Poly::from([(0, base[b - j])]);
        for i in 1..=m.min(j) {
            add_terms(&mut term, &multiply(&q[m - i], &quot[j - i], p), -1, p);
        }
        quot.push(term);
    }
    (1..=m)
        .map(|s| {
            let mut term = Poly::from([(0, base[m - s])]);
            for i in s..=m.min(a + s) {
                add_terms(&mut term, &multiply(&q[m - i], &quot[a + s - i], p), -1, p);
            }
            term
        })
        .collect()
}

fn evaluate(poly: &Poly, x: &[i64], p: i64) -> i64 {
    poly.iter()
        .map(|(&e, &c)| c * eval_monomial(e, x, p))
        .sum::<i64>()
        % p
}

fn long_divide(mut base: Vec<i64>, q: &[i64], p: i64) -> Vec<i64> {
    let m = q.len() - 1;
    assert_eq!(q[m], 1);
    for j in (m..base.len()).rev() {
        let coefficient = base[j];
        for (i, &value) in q.iter().enumerate() {
            base[j - m + i] = (base[j - m + i] - coefficient * value).rem_euclid(p);
        }
    }
    base.truncate(m);
    base
}

fn group_hits(base: &[(i64, i64)], r: (i64, i64), m: usize, p: i64) -> usize {
    let mut hits = 0;
    for subset in selections(base.len(), m) {
        for mask in 0..(1_u64 << m) {
            let total = subset.iter().enumerate().fold(None, |acc, (i, &j)| {
                let (x, y) = base[j];
                add(
                    acc,
                    Some((x, if mask & (1 << i) == 0 { y } else { p - y })),
                    p,
                )
            });
            hits += usize::from(total == Some(r));
        }
    }
    hits
}

fn main() {
    println!("p,m,b,case,degree,leading_rank,leading_terms,group_hits");
    for line in include_str!("fixtures.csv").lines().skip(1) {
        let raw: Vec<_> = line
            .split(',')
            .map(|s| s.parse::<usize>().unwrap())
            .collect();
        let [p, m, b]: [usize; 3] = raw.try_into().unwrap();
        assert!(p <= 65537 && (2..).take_while(|d| d * d <= p).all(|d| p % d != 0));
        let p = p as i64;
        let limit: usize = (b - m + 1..=b).sum();
        let points = multiples(p, 2 * (limit + 1));
        let base = product_of_roots(points[..b].iter().map(|point| point.0), p);
        let expected = 2 * (b - m + 1);
        let packed = packed_monomials(m - 1, expected);
        let total_degree = |e: u64| {
            (0..m - 1)
                .map(|j| ((e >> (6 * j)) & 63) as usize)
                .sum::<usize>()
        };
        for (label, t) in [("hit", limit), ("miss", limit + 1)] {
            let r = points[t - 1];
            let (q, xi) = monic_norm_chart(m, r, p);
            let tail = remainders(&base, &q, p);
            let mut rank = Rank::new(packed.len(), p);
            let mut leading_count = 0;
            for row in &tail {
                assert!(row.keys().all(|e| total_degree(*e) <= expected));
                leading_count += row.keys().filter(|e| total_degree(**e) == expected).count();
                rank.add(packed.iter().map(|e| *row.get(e).unwrap_or(&0)).collect());
            }
            assert_eq!(rank.count, if m == 2 { 1 } else { m });
            // Fix m−1 signed witnesses solely for a polynomial evaluation check.
            let prefix = &points[b - m..b - 1];
            let mut u = section_for(prefix, r, p);
            assert_ne!(u[xi], 0);
            let inv = pow(u[xi], p - 2, p);
            for c in &mut u {
                *c = *c * inv % p;
            }
            let mut monic = norm(&u, r, p);
            let inv = pow(monic[m], p - 2, p);
            for c in &mut monic {
                *c = *c * inv % p;
            }
            u.remove(xi);
            let numeric = long_divide(base.clone(), &monic, p);
            let evaluated: Vec<_> = tail
                .iter()
                .rev()
                .map(|poly| evaluate(poly, &u, p))
                .collect();
            assert_eq!(numeric, evaluated);
            let hits = group_hits(&points[..b], r, m, p);
            assert_eq!(hits, usize::from(label == "hit"));
            assert_eq!(numeric.iter().all(|&x| x == 0), hits == 1);
            println!(
                "{p},{m},{b},{label},{expected},{},{leading_count},{hits}",
                rank.count
            );
        }
    }
}
