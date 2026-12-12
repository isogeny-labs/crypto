//! Exact truncated-ring ranks and finite factorization diagnostics.
use std::collections::BTreeSet;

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

type Poly = Vec<i64>;
type Matrix = Vec<Vec<Poly>>;

fn convolution(a: &[i64], b: &[i64], limit: usize, p: i64) -> Poly {
    let mut out = vec![0; limit];
    for (i, &x) in a.iter().take(limit).enumerate() {
        if x != 0 {
            for (j, &y) in b.iter().take(limit - i).enumerate() {
                out[i + j] = (out[i + j] + x * y) % p;
            }
        }
    }
    out
}

fn mul_matrix(a: &Matrix, b: &Matrix, limit: usize, p: i64) -> Matrix {
    let m = a.len();
    let mut out = vec![vec![vec![0; limit]; m]; m];
    for (i, row) in a.iter().enumerate() {
        for (j, cell) in out[i].iter_mut().enumerate() {
            for (value, other_row) in row.iter().zip(b) {
                for (v, c) in cell
                    .iter_mut()
                    .zip(convolution(value, &other_row[j], limit, p))
                {
                    *v = (*v + c) % p;
                }
            }
        }
    }
    out
}

fn series_inverse(f: &[i64], limit: usize, p: i64) -> Poly {
    let inv = pow(f[0], p - 2, p);
    assert_eq!(f[0] * inv % p, 1);
    let mut out = vec![inv];
    for n in 1..limit {
        let sum = (1..=n.min(f.len() - 1))
            .map(|j| f[j] * out[n - j])
            .sum::<i64>();
        out.push((-inv * (sum % p)).rem_euclid(p));
    }
    out
}

fn truncated_rank(matrix: &Matrix, t: usize, p: i64) -> usize {
    let mut rank = Rank::new(matrix.len() * t, p);
    for row in matrix {
        for d in 0..t {
            rank.add(
                row.iter()
                    .flat_map(|entry| (0..t).map(move |j| if j <= d { entry[d - j] } else { 0 }))
                    .collect(),
            );
        }
    }
    rank.count
}

fn trim(f: &mut Poly) {
    while f.last() == Some(&0) {
        f.pop();
    }
}

fn remainder(mut f: Poly, g: &[i64], p: i64) -> Poly {
    trim(&mut f);
    let inv = pow(*g.last().unwrap(), p - 2, p);
    while f.len() >= g.len() {
        let offset = f.len() - g.len();
        let c = *f.last().unwrap() * inv % p;
        for (i, &x) in g.iter().enumerate() {
            f[offset + i] = (f[offset + i] - c * x).rem_euclid(p);
        }
        trim(&mut f);
    }
    f
}

fn gcd(mut a: Poly, mut b: Poly, p: i64) -> Poly {
    trim(&mut a);
    trim(&mut b);
    while !b.is_empty() {
        let r = remainder(a, &b, p);
        a = b;
        b = r;
    }
    a
}

fn frobenius(mut a: Poly, f: &[i64], p: i64) -> Poly {
    let mut out = vec![1];
    let mut n = p;
    while n != 0 {
        if n % 2 != 0 {
            out = remainder(convolution(&out, &a, 2 * f.len() - 1, p), f, p);
        }
        n /= 2;
        if n != 0 {
            a = remainder(convolution(&a, &a, 2 * f.len() - 1, p), f, p);
        }
    }
    out
}

fn factor_degrees(f: &[i64], p: i64) -> Option<Vec<usize>> {
    let derivative = (1..f.len()).map(|j| j as i64 * f[j] % p).collect();
    if gcd(f.to_vec(), derivative, p).len() != 1 {
        return None;
    }
    let m = f.len() - 1;
    let mut factors = Vec::new();
    let mut x = vec![0, 1];
    for i in 1..=m {
        x = frobenius(x, f, p);
        let mut fixed = x.clone();
        fixed.resize(fixed.len().max(2), 0);
        fixed[1] = (fixed[1] - 1).rem_euclid(p);
        let degree = gcd(f.to_vec(), fixed, p).len() - 1;
        let known = factors
            .iter()
            .copied()
            .filter(|d| i % d == 0)
            .sum::<usize>();
        assert!(degree >= known && (degree - known) % i == 0);
        factors.extend(std::iter::repeat_n(i, (degree - known) / i));
    }
    assert_eq!(factors.iter().sum::<usize>(), m);
    Some(factors)
}

fn main() {
    println!("p,m,max_length,rank_checks,non_squarefree,factor_types,irreducible_count");
    for &(p, m, len) in &[(101, 3, 8), (101, 4, 8), (211, 5, 8), (211, 6, 8)] {
        let xi = if (m + 1) % 2 == 0 { (m - 1) / 2 } else { m - 1 };
        let mut u: Vec<_> = (1..=m).map(|v| v as i64).collect();
        let at = |u: &mut [i64], v| {
            u[xi] = v;
            norm(u, (0, 1), p)
        };
        let lo = at(&mut u, 0);
        let plus = at(&mut u, 1);
        let minus = at(&mut u, p - 1);
        assert!(
            lo[m] == 0 && lo[m - 1] != 0 && lo[0] != 0,
            "{p},{m}: {lo:?}"
        );
        let half = (p + 1) / 2;
        let q: Vec<_> = lo
            .iter()
            .zip(plus)
            .zip(minus)
            .map(|((&c, a), b)| {
                vec![
                    c,
                    ((a - b) * half).rem_euclid(p),
                    ((a + b) * half - c).rem_euclid(p),
                ]
            })
            .collect();
        let prec = 2 * len + 1;
        let inv = series_inverse(&q[0], prec, p);
        let mut b = vec![vec![vec![0; prec]; m]; m];
        let mut power = b.clone();
        for i in 0..m {
            power[i][i][0] = 1;
            if i + 1 < m {
                b[i][i + 1][0] = 1;
            }
            b[m - 1][i] = convolution(&q[m - i], &inv, prec, p);
            for v in &mut b[m - 1][i] {
                *v = (-*v).rem_euclid(p);
            }
        }
        for l in 1..=len {
            power = mul_matrix(&power, &b, prec, p);
            for t in [1, l, 2 * l, 2 * l + 1] {
                assert_eq!(m * t - truncated_rank(&power, t, p), t.min(2 * l));
            }
        }
        let mut types = BTreeSet::new();
        let mut irreducible = 0;
        let mut repeated = 0;
        for v in 1..p {
            let actual = at(&mut u, v);
            let predicted: Vec<_> = q
                .iter()
                .map(|q| (q[0] + v * q[1] + v * v * q[2]).rem_euclid(p))
                .collect();
            assert_eq!(actual, predicted);
            match factor_degrees(&actual, p) {
                Some(pattern) => {
                    irreducible += usize::from(pattern.len() == 1);
                    types.insert(pattern);
                }
                None => repeated += 1,
            }
        }
        assert!(types.len() > 1 && irreducible > 0);
        println!(
            "{p},{m},{len},{},{repeated},{},{irreducible}",
            4 * len,
            types.len()
        );
    }
}
