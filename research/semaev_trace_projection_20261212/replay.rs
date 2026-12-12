//! Exact tests of residue-dual certificates and sharp boundary pivots.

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

type Poly = Vec<i64>;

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

fn dot_times_x(q: &[i64], f: &[i64], p: i64) -> Poly {
    let m = q.len() - 1;
    assert_eq!(q[m], 1);
    let tail = f[m - 1];
    (0..m)
        .map(|j| {
            let shifted = if j > 0 { f[j - 1] } else { 0 };
            (shifted - tail * q[j]).rem_euclid(p)
        })
        .collect()
}

fn moments(q: &[i64], m_input: &[i64], p: i64) -> (bool, bool) {
    let m = q.len() - 1;
    let mut rem = remainder(m_input.to_vec(), q, p);
    rem.resize(m, 0);
    let derivative: Poly = (1..=m).map(|j| j as i64 * q[j] % p).collect();
    let mut trace_zero = true;
    let mut residue_zero = true;
    for _ in 0..m {
        let mut col = rem.clone();
        let mut trace = 0;
        for j in 0..m {
            trace = (trace + col[j]) % p;
            col = dot_times_x(q, &col, p);
        }
        let weighted = remainder(convolution(&derivative, &rem, 2 * m - 1, p), q, p);
        assert_eq!(trace, *weighted.get(m - 1).unwrap_or(&0));
        trace_zero &= trace == 0;
        residue_zero &= rem[m - 1] == 0;
        rem = dot_times_x(q, &rem, p);
    }
    (residue_zero, trace_zero)
}

fn shift(series: &[i64], amount: usize, n: usize) -> Poly {
    (0..n)
        .map(|i| {
            i.checked_sub(amount)
                .and_then(|j| series.get(j))
                .copied()
                .unwrap_or(0)
        })
        .collect()
}

fn scaled_columns(q: &[Poly], b: usize, p: i64) -> Vec<Vec<Poly>> {
    let m = q.len() - 1;
    let d = 2 * (b - m + 1);
    let n = d + 1;
    let sign = q[m][2];
    assert!(sign == 1 || sign == p - 1);
    assert_eq!(q[m], [0, 0, sign]);
    let mut powers: Vec<Vec<Poly>> = (0..m)
        .map(|j| {
            (0..m)
                .map(|i| {
                    let mut coordinate = vec![0; n];
                    coordinate[0] = i64::from(i == j);
                    coordinate
                })
                .collect()
        })
        .collect();
    for _ in m..=b {
        let v = powers.last().unwrap();
        let mut next = Vec::new();
        for i in 0..m {
            let product = convolution(&q[i], &v[m - 1], n, p);
            let shifted = if i > 0 {
                shift(&v[i - 1], 2, n)
            } else {
                vec![0; n]
            };
            next.push(
                shifted
                    .iter()
                    .zip(product)
                    .map(|(x, y)| (x - sign * y).rem_euclid(p))
                    .collect(),
            );
        }
        powers.push(next);
    }
    for (j, v) in powers.iter_mut().enumerate() {
        let order = 2 * j.saturating_sub(m - 1);
        for entry in v {
            *entry = shift(entry, d - order, n);
        }
    }
    powers
}

fn check_pivot(q: &[Poly], b: usize, p: i64) -> (usize, Vec<(usize, usize, usize)>) {
    let m = q.len() - 1;
    let d = 2 * (b - m + 1);
    let n = d + 1;
    let columns = scaled_columns(q, b, p);
    let pivot = &columns[b];
    assert_ne!(pivot[m - 1][0], 0);
    let inv = series_inverse(&pivot[m - 1], n, p);
    for i in 0..m - 1 {
        let factor = convolution(&pivot[i], &inv, n, p);
        for column in &columns {
            let product = convolution(&factor, &column[m - 1], n, p);
            assert!(column[i][..d]
                .iter()
                .zip(&product[..d])
                .all(|(x, y)| x == y));
        }
    }
    let mut frontier = Vec::new();
    for e in [0, 1, d / 2, d, d + 1] {
        let scale = d.saturating_sub(e);
        let scaled = shift(&pivot[m - 1], scale, n);
        // The row operation has determinant one. This scaling is its only determinant contribution.
        assert_eq!(scaled.iter().position(|&v| v != 0), Some(scale));
        let order = scaled.iter().position(|&v| v != 0).unwrap();
        assert_eq!(d - order, d.min(e));
        frontier.push((e, order, d - order));
    }
    (d, frontier)
}

fn monic(mut q: Poly, p: i64) -> Poly {
    let lead = *q.last().unwrap();
    assert_ne!(lead, 0);
    let inv = pow(lead, p - 2, p);
    for c in &mut q {
        *c = *c * inv % p;
    }
    q
}

fn repeated_controls() {
    let p = 101;
    // Q = (x-1)^2(x-2). Input = xQ + (x-1)(x-2), squarefree.
    let q = vec![p - 2, 5, p - 4, 1];
    let input = vec![2, p - 5, 6, p - 4, 1];
    let derivative = (1..input.len()).map(|j| j as i64 * input[j] % p).collect();
    assert_eq!(gcd(input.clone(), derivative, p).len(), 1);
    assert_eq!(moments(&q, &input, p), (false, true));
    let hit = convolution(&q, &[3, 1], 5, p);
    assert_eq!(moments(&q, &hit, p), (true, true));
    // In characteristic five the regular trace of k[x]/((x-1)^5) vanishes.
    assert_eq!(moments(&[4, 0, 0, 0, 0, 1], &[0, 1], 5), (false, true));
}

fn main() {
    repeated_controls();
    println!("p,m,base_min,base_max,pivot_caps,largest_pole,hit_checks,miss_checks,cap_det_pole");
    for &(p, m) in &[(101, 3), (101, 4), (211, 5), (211, 6)] {
        let xi = if (m + 1) % 2 == 0 { (m - 1) / 2 } else { m - 1 };
        let mut u: Vec<_> = (1..=m).map(|v| v as i64).collect();
        let at = |u: &mut [i64], v| {
            u[xi] = v;
            norm(u, (0, 1), p)
        };
        let lo = at(&mut u, 0);
        let plus = at(&mut u, 1);
        let minus = at(&mut u, p - 1);
        assert!(lo[m] == 0 && lo[m - 1] != 0 && lo[0] != 0);
        let half = (p + 1) / 2;
        let quadrics: Vec<_> = lo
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
        let mut biggest = 0;
        let mut frontier = Vec::new();
        let mut hit_checks = 0;
        let mut miss_checks = 0;
        for b in m..=m + 6 {
            (biggest, frontier) = check_pivot(&quadrics, b, p);
            let limit: usize = (b - m + 1..=b).sum();
            let points = multiples(p, 2 * (limit + 1));
            let base = product_of_roots(points[..b].iter().map(|point| point.0), p);
            let prefix = &points[b - m..b - 1];
            for (hit, t) in [(true, limit), (false, limit + 1)] {
                let r = points[t - 1];
                let section = section_for(prefix, r, p);
                let q = monic(norm(&section, r, p), p);
                let derivative = (1..q.len()).map(|j| j as i64 * q[j] % p).collect();
                assert_eq!(gcd(q.clone(), derivative, p).len(), 1);
                assert_eq!(moments(&q, &base, p), (hit, hit));
                hit_checks += usize::from(hit);
                miss_checks += usize::from(!hit);
            }
        }
        println!(
            "{p},{m},{m},{},{},{biggest},{hit_checks},{miss_checks},{}",
            m + 6,
            7 * 5,
            frontier
                .iter()
                .map(|(e, d, p)| format!("{e}:{d}:{p}"))
                .collect::<Vec<_>>()
                .join(" ")
        );
    }
}
