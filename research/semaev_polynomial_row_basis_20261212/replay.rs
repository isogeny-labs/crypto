//! Root-free row reduction with exact pencil and certificate checks.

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

type Poly = Vec<i64>;
type Matrix = Vec<Vec<Poly>>;

fn evaluate(poly: &[i64], x: i64, p: i64) -> i64 {
    poly.iter().rev().fold(0, |acc, &c| (acc * x + c) % p)
}

fn multiply(a: &[i64], b: &[i64], p: i64) -> Poly {
    if a.is_empty() || b.is_empty() {
        return Vec::new();
    }
    let mut c = vec![0; a.len() + b.len() - 1];
    for (i, &x) in a.iter().enumerate() {
        for (j, &y) in b.iter().enumerate() {
            c[i + j] = (c[i + j] + x * y) % p;
        }
    }
    trim(&mut c);
    c
}

fn add_multiple(to: &mut Poly, from: &[i64], factor: i64, shift: usize, p: i64) {
    if from.is_empty() {
        return;
    }
    to.resize(to.len().max(from.len() + shift), 0);
    for (&x, y) in from.iter().zip(&mut to[shift..]) {
        *y = (*y + factor * x).rem_euclid(p);
    }
    trim(to);
}

fn remainder_map(q: &[Poly], b: usize, p: i64) -> Matrix {
    let m = q.len() - 1;
    assert_eq!(q[m], [1]);
    let mut old = vec![Vec::new(); m];
    old[0] = vec![1];
    let mut rows = vec![Vec::new(); m];
    for _ in 0..=b {
        for (row, value) in rows.iter_mut().zip(&old) {
            row.push(value.clone());
        }
        let last = old[m - 1].clone();
        let mut next = Vec::new();
        for (j, qj) in q[..m].iter().enumerate() {
            let mut v = if j == 0 { vec![] } else { old[j - 1].clone() };
            add_multiple(&mut v, &multiply(qj, &last, p), -1, 0, p);
            next.push(v);
        }
        old = next;
    }
    rows
}

fn degrees(r: &Matrix) -> Vec<usize> {
    r.iter()
        .map(|row| row.iter().map(Vec::len).max().unwrap() - 1)
        .collect()
}

fn dependency(r: &Matrix, d: &[usize], p: i64) -> Option<(usize, Vec<i64>)> {
    let m = r.len();
    let mut order: Vec<_> = (0..m).collect();
    order.sort_by_key(|&i| d[i]);
    let mut pivots = Vec::<(usize, Vec<i64>, Vec<i64>)>::new();
    for i in order {
        let mut head: Vec<_> = r[i]
            .iter()
            .map(|poly| *poly.get(d[i]).unwrap_or(&0))
            .collect();
        let mut transform = vec![0; m];
        transform[i] = 1;
        for (col, row, values) in &pivots {
            let c = head[*col];
            if c != 0 {
                for (x, y) in head.iter_mut().zip(row) {
                    *x = (*x - c * y).rem_euclid(p);
                }
                for (x, y) in transform.iter_mut().zip(values) {
                    *x = (*x - c * y).rem_euclid(p);
                }
            }
        }
        let Some(col) = head.iter().position(|&x| x != 0) else {
            return Some((i, transform));
        };
        let inv = pow(head[col], p - 2, p);
        for x in &mut head {
            *x = *x * inv % p;
        }
        for x in &mut transform {
            *x = *x * inv % p;
        }
        pivots.push((col, head, transform));
    }
    None
}

fn row_reduce(mut r: Matrix, p: i64) -> (Matrix, usize) {
    let mut steps = 0;
    loop {
        let degree = degrees(&r);
        let Some((i, relation)) = dependency(&r, &degree, p) else {
            return (r, steps);
        };
        assert_eq!(relation[i], 1);
        let mut replacement = r[i].clone();
        for (j, &c) in relation.iter().enumerate() {
            if i != j && c != 0 {
                for (to, from) in replacement.iter_mut().zip(&r[j]) {
                    add_multiple(to, from, c, degree[i] - degree[j], p);
                }
            }
        }
        assert!(replacement.iter().map(Vec::len).max().unwrap() <= degree[i]);
        r[i] = replacement;
        steps += 1;
    }
}

fn pencil(m: usize, p: i64) -> (Vec<i64>, Vec<i64>, Vec<Poly>) {
    let xi = if (m + 1) % 2 == 0 { (m - 1) / 2 } else { m - 1 };
    let mut left: Vec<_> = (1..=m).map(|v| v as i64).collect();
    left[xi] = 1;
    let q0 = norm(&left, (0, 1), p);
    let right = (2..p)
        .map(|t| {
            let mut u: Vec<_> = (1..=m).map(|i| pow(t, i as i64, p)).collect();
            u[xi] = 0;
            u
        })
        .find(|u| {
            let q = norm(u, (0, 1), p);
            q[m - 1] != 0 && gcd(q0.clone(), q, p).len() == 1
        })
        .unwrap();
    let eps = q0[m];
    assert!(eps == 1 || eps == p - 1);
    let at = |z: i64| {
        norm(
            &left
                .iter()
                .zip(&right)
                .map(|(x, y)| (x + z * y) % p)
                .collect::<Vec<_>>(),
            (0, 1),
            p,
        )
    };
    let half = (p + 1) / 2;
    let mut q: Vec<_> = q0
        .iter()
        .zip(at(1))
        .zip(at(p - 1))
        .map(|((&c, a), b)| {
            vec![
                c * eps % p,
                ((a - b) * half * eps).rem_euclid(p),
                (((a + b) * half - c) * eps).rem_euclid(p),
            ]
        })
        .collect();
    for f in &mut q {
        trim(f);
    }
    (left, right, q)
}

fn product(xs: impl Iterator<Item = i64>, p: i64) -> Poly {
    xs.fold(vec![1], |f, x| multiply(&f, &[(-x).rem_euclid(p), 1], p))
}

fn check_evaluations(
    original: &Matrix,
    reduced: &Matrix,
    q: &[Poly],
    b: usize,
    p: i64,
) -> (usize, usize) {
    let m = q.len() - 1;
    let mut used = 0;
    let mut exact = 0;
    for z in 0..p {
        let values = |matrix: &Matrix| {
            matrix
                .iter()
                .map(|row| {
                    row.iter()
                        .map(|poly| evaluate(poly, z, p))
                        .collect::<Vec<_>>()
                })
                .collect::<Vec<_>>()
        };
        let before = values(original);
        let after = values(reduced);
        let mut rank = Rank::new(m, p);
        for row in &after {
            rank.add(row[..m].to_vec());
        }
        assert_eq!(rank.count, m);
        for i in 0..m {
            for j in 0..=b {
                let dot = after[i][..m]
                    .iter()
                    .zip(&before)
                    .map(|(x, row)| x * row[j])
                    .sum::<i64>()
                    % p;
                assert_eq!(dot, after[i][j]);
            }
        }
        exact += 1;
        let f: Poly = q.iter().map(|c| evaluate(c, z, p)).collect();
        let roots: Vec<_> = (0..p).filter(|&x| evaluate(&f, x, p) == 0).collect();
        if roots.len() != m {
            continue;
        }
        let other: Vec<_> = (0..p)
            .filter(|x| !roots.contains(x))
            .take(b - m + 1)
            .collect();
        let hit = product(
            roots.iter().copied().chain(other[..b - m].iter().copied()),
            p,
        );
        let miss = product(
            roots[..m - 1].iter().copied().chain(other.iter().copied()),
            p,
        );
        for (input, expected) in [(hit, true), (miss, false)] {
            let zero = after
                .iter()
                .all(|row| row.iter().zip(&input).map(|(x, c)| x * c).sum::<i64>() % p == 0);
            assert_eq!(zero, expected);
            assert_eq!(remainder(input, &f, p).is_empty(), expected);
        }
        used += 1;
    }
    assert!(used > 0, "no split line member for test");
    (exact, used)
}

fn main() {
    if std::env::args().nth(1).as_deref() == Some("--global") {
        global_controls();
        return;
    }
    println!("p,m,b,d,reduced_degrees,steps,affine_checks,split_hit_miss_pairs");
    for &(p, m) in &[(101, 3), (211, 4), (1009, 5), (1009, 6)] {
        let (_, _, q) = pencil(m, p);
        for b in m..=m + 8 {
            let d = 2 * (b - m + 1);
            let original = remainder_map(&q, b, p);
            assert_eq!(degrees(&original).into_iter().max(), Some(d));
            let (reduced, steps) = row_reduce(original.clone(), p);
            let mut degree = degrees(&reduced);
            degree.sort_unstable();
            assert_eq!(degree.iter().sum::<usize>(), d);
            assert!(*degree.last().unwrap() <= 2 * b / m);
            let (checked, split) = check_evaluations(&original, &reduced, &q, b, p);
            println!(
                "{p},{m},{b},{d},{},{steps},{checked},{split}",
                degree
                    .iter()
                    .map(usize::to_string)
                    .collect::<Vec<_>>()
                    .join(" ")
            );
        }
    }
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

fn global_controls() {
    println!("p,m,b,average,monomials,kernel_dimension,sampled_largest_row_rank");
    for &(p, m, b) in &[(101, 3, 5), (101, 3, 8), (211, 4, 5), (211, 4, 7)] {
        let d = 2 * (b - m + 1);
        assert_eq!(d % m, 0);
        let e = d / m;
        let terms = monomials(m, e);
        let products = monomials(m, e + 2);
        let q = homogeneous_norm(m, p);
        let width = (b + 1) * terms.len();
        let mut constraints = Rank::new(width, p);
        for slot in 0..=b - m {
            for monomial in &products {
                let mut row = vec![0; width];
                for (j, form) in q.iter().enumerate() {
                    for (i, term) in terms.iter().enumerate() {
                        for &(a, c) in form {
                            if a + term == *monomial {
                                row[(slot + j) * terms.len() + i] = c;
                            }
                        }
                    }
                }
                constraints.add(row);
            }
        }
        let free: Vec<_> = constraints
            .pivots
            .iter()
            .enumerate()
            .filter(|(_, v)| v.is_none())
            .map(|(j, _)| j)
            .collect();
        let mut kernel = Vec::new();
        for i in free {
            let mut solution = vec![0; width];
            solution[i] = 1;
            for (j, pivot) in constraints.pivots.iter().enumerate().rev() {
                if let Some(row) = pivot {
                    solution[j] = (-row
                        .iter()
                        .zip(&solution[j..])
                        .map(|(x, y)| x * y)
                        .sum::<i64>())
                    .rem_euclid(p);
                }
            }
            kernel.push(solution);
        }
        let mut maximal = 0;
        for sample in 1..=12 {
            let u: Vec<_> = (0..m)
                .map(|j| pow(sample + j as i64, j as i64 + 1, p))
                .collect();
            let powers: Vec<_> = terms
                .iter()
                .map(|&t| {
                    u.iter().enumerate().fold(1, |acc, (i, &x)| {
                        acc * pow(x, ((t >> (4 * i)) & 15) as i64, p) % p
                    })
                })
                .collect();
            let mut rank = Rank::new(b + 1, p);
            for source in &kernel {
                rank.add(
                    source
                        .chunks_exact(terms.len())
                        .map(|part| part.iter().zip(&powers).map(|(x, y)| x * y).sum::<i64>() % p)
                        .collect(),
                );
            }
            maximal = maximal.max(rank.count);
        }
        assert!(maximal < m);
        println!("{p},{m},{b},{e},{},{},{maximal}", terms.len(), kernel.len());
    }
}
