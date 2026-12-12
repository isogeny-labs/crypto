//! Exact full-chart homogeneous kernels near the elliptic slope bounds.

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

fn monomials(n: usize, d: usize) -> Vec<u64> {
    fn visit(n: usize, d: usize, j: usize, value: u64, out: &mut Vec<u64>) {
        if j == n - 1 {
            out.push(value | ((d as u64) << (4 * j)));
            return;
        }
        for e in 0..=d {
            visit(n, d - e, j + 1, value | ((e as u64) << (4 * j)), out);
        }
    }
    let mut out = Vec::new();
    visit(n, d, 0, 0, &mut out);
    out
}

fn homogeneous_norm(m: usize, p: i64) -> Vec<Vec<(u64, i64)>> {
    let mut q = vec![Vec::new(); m + 1];
    for i in 0..m {
        for j in i..m {
            let mut u = vec![0; m];
            u[i] = 1;
            let left = norm(&u, (0, 1), p);
            let raw = if i == j {
                left
            } else {
                u[j] = 1;
                let both = norm(&u, (0, 1), p);
                u[i] = 0;
                let right = norm(&u, (0, 1), p);
                both.iter()
                    .zip(left)
                    .zip(right)
                    .map(|((c, a), b)| (c - a - b).rem_euclid(p))
                    .collect()
            };
            for (row, c) in q.iter_mut().zip(raw) {
                if c != 0 {
                    row.push(((1_u64 << (4 * i)) + (1_u64 << (4 * j)), c));
                }
            }
        }
    }
    q
}

fn kernel_dimension(q: &[Vec<(u64, i64)>], b: usize, e: usize, p: i64) -> usize {
    let m = q.len() - 1;
    let terms = monomials(m, e);
    let products = monomials(m, e + 2);
    let width = (b + 1) * terms.len();
    let mut rank = Rank::new(width, p);
    for slot in 0..=b - m {
        for &monomial in &products {
            let mut row = vec![0; width];
            for (j, form) in q.iter().enumerate() {
                for (i, term) in terms.iter().enumerate() {
                    for &(a, c) in form {
                        if a + term == monomial {
                            row[(slot + j) * terms.len() + i] = c;
                        }
                    }
                }
            }
            rank.add(row);
            if rank.count == width {
                return 0;
            }
        }
    }
    width - rank.count
}

fn main() {
    println!("p,m,b,lower,upper,first_nonzero,tested_degrees_and_dimensions");
    for line in include_str!("fixtures.csv").lines().skip(1) {
        let raw: Vec<_> = line
            .split(',')
            .map(|x| x.parse::<usize>().unwrap())
            .collect();
        let [p, m, b]: [usize; 3] = raw.try_into().unwrap();
        assert!(p >= 5 && (2..).take_while(|d| d * d <= p).all(|d| p % d != 0));
        let p = p as i64;
        let r = b - m + 1;
        let lower = (2 * (m - 1) * r - 2).div_ceil(m);
        let upper = ((m - 1) * (2 * r + m - 2) / m).min(2 * r);
        let q = homogeneous_norm(m, p);
        let mut first = None;
        let mut dimensions = Vec::new();
        for e in lower.saturating_sub(1)..=upper {
            let dimension = kernel_dimension(&q, b, e, p);
            dimensions.push(format!("{e}:{dimension}"));
            if e < lower {
                assert_eq!(dimension, 0);
            }
            if e == upper {
                assert_ne!(dimension, 0);
            }
            if dimension != 0 && first.is_none() {
                first = Some(e);
            }
        }
        println!(
            "{p},{m},{b},{lower},{upper},{},{}",
            first.unwrap(),
            dimensions.join(" ")
        );
    }
}
