//! Exact critical kernels and independently checked polynomial row bases.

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

fn monomials(n: usize, d: usize) -> Vec<u64> {
    assert!(n <= 10 && d < 64);
    fn visit(n: usize, d: usize, j: usize, value: u64, out: &mut Vec<u64>) {
        if j == n - 1 {
            out.push(value | ((d as u64) << (6 * j)));
            return;
        }
        for e in 0..=d {
            visit(n, d - e, j + 1, value | ((e as u64) << (6 * j)), out);
        }
    }
    let mut out = Vec::new();
    visit(n, d, 0, 0, &mut out);
    out
}

type Point = Option<(i64, i64)>;

fn add(left: Point, right: Point, a: i64, p: i64) -> Point {
    let (Some((x, y)), Some((u, v))) = (left, right) else {
        return left.or(right);
    };
    if x == u && (y + v) % p == 0 {
        return None;
    }
    let (num, den) = if x == u {
        (3 * x * x + a, 2 * y)
    } else {
        (v - y, u - x)
    };
    let slope = num.rem_euclid(p) * pow(den.rem_euclid(p), p - 2, p) % p;
    let out_x = (slope * slope - x - u).rem_euclid(p);
    Some((out_x, (slope * (x - out_x) - y).rem_euclid(p)))
}

fn order(point: Point, a: i64, p: i64) -> usize {
    let mut sum = None;
    for n in 1..=(2 * p + 2) as usize {
        sum = add(sum, point, a, p);
        if sum.is_none() {
            return n;
        }
    }
    panic!("point exceeded finite curve order bound");
}

fn multiply(a: &[i64], b: &[i64], p: i64) -> Vec<i64> {
    let mut out = vec![0; a.len() + b.len() - 1];
    for (i, &x) in a.iter().enumerate() {
        for (j, &y) in b.iter().enumerate() {
            out[i + j] = (out[i + j] + x * y) % p;
        }
    }
    out
}

fn norm_quadrics(t: i64, s: i64, a: i64, p: i64) -> Vec<Vec<(u64, i64)>> {
    // Work with Z=X-t and h=A2*Z^2+A1*Z+B*(y+s).
    let u = 1_u64;
    let v = 1_u64 << 6;
    let w = 1_u64 << 12;
    let c = 3 * t * t + a;
    let raw = vec![
        vec![(v + w, 2 * s), (w + w, -c)],
        vec![(v + v, 1), (u + w, 2 * s), (w + w, -3 * t)],
        vec![(u + v, 2), (w + w, -1)],
        vec![(u + u, 1)],
    ];
    let q: Vec<Vec<_>> = raw
        .into_iter()
        .map(|row| {
            row.into_iter()
                .map(|(e, c)| (e, c.rem_euclid(p)))
                .filter(|(_, c)| *c != 0)
                .collect()
        })
        .collect();
    // Independently check the polynomial chart against norm-and-divide.
    for sample in 1..=p.min(11) {
        let vars = [sample % p, (sample + 1) % p, (sample + 2) % p];
        let aa = multiply(
            &[s * vars[2] % p, vars[1], vars[0]],
            &[s * vars[2] % p, vars[1], vars[0]],
            p,
        );
        let ff = [s * s % p, c % p, 3 * t % p, 1, 0];
        for i in 0..=3 {
            let expected = (aa[i + 1] - ff[i + 1] * vars[2] * vars[2]).rem_euclid(p);
            let actual = q[i]
                .iter()
                .map(|&(e, c)| {
                    vars.iter().enumerate().fold(c, |r, (j, &x)| {
                        r * pow(x, ((e >> (6 * j)) & 63) as i64, p) % p
                    })
                })
                .sum::<i64>()
                % p;
            assert_eq!(actual, expected);
        }
    }
    q
}

fn kernel(q: &[Vec<(u64, i64)>], b: usize, e: usize, p: i64) -> (Vec<u64>, Vec<Vec<i64>>) {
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
                return (terms, Vec::new());
            }
        }
    }
    let mut basis = Vec::new();
    for (j, pivot) in rank.pivots.iter().enumerate() {
        if pivot.is_some() {
            continue;
        }
        let mut values = vec![0; width];
        values[j] = 1;
        for (i, pivot) in rank.pivots.iter().enumerate().rev() {
            if let Some(row) = pivot {
                let sum = row
                    .iter()
                    .zip(&values[i..])
                    .map(|(&x, &y)| x * y)
                    .sum::<i64>();
                values[i] = (-sum).rem_euclid(p);
            }
        }
        // Multiply the completed coefficient row back through every norm multiple.
        for slot in 0..=b - m {
            let mut product = std::collections::BTreeMap::<u64, i64>::new();
            for (j, form) in q.iter().enumerate() {
                for (&f, &c) in terms.iter().zip(&values[(slot + j) * terms.len()..]) {
                    for &(g, d) in form {
                        let v = product.entry(f + g).or_insert(0);
                        *v = (*v + c * d) % p;
                    }
                }
            }
            assert!(product.values().all(|&x| x == 0));
        }
        basis.push(values);
    }
    (terms, basis)
}

fn main() {
    let show_basis = std::env::args().nth(1).as_deref() == Some("--basis");
    if show_basis {
        println!("row,base_slot,exp_A2,exp_A1,exp_B,coefficient");
    } else {
        println!("p,a,curve_b,target_x,target_y,order,n,translation_order,critical_degree,p_divides_translation,dimension");
    }
    for line in include_str!("fixtures.csv").lines().skip(1) {
        let values: Vec<_> = line.split(',').map(|v| v.parse::<i64>().unwrap()).collect();
        let [p, a, curve_b, x, y, n]: [i64; 6] = values.try_into().unwrap();
        assert!(p > 3 && (2..).take_while(|d| d * d <= p).all(|d| p % d != 0));
        assert!((4 * a * a * a + 27 * curve_b * curve_b).rem_euclid(p) != 0);
        assert_eq!((y * y - x * x * x - a * x - curve_b).rem_euclid(p), 0);
        assert_ne!(y, 0);
        if show_basis && (p != 11 || a != 0 || curve_b != 1 || x != 5 || y != 4 || n != 2) {
            continue;
        }
        let point = Some((x, y));
        let ord = order(point, a, p);
        let ord2 = order(add(point, point, a, p), a, p);
        let n = n as usize;
        assert_eq!(ord2, ord / if ord % 2 == 0 { 2 } else { 1 });
        let dimension = if (2 * n) % ord2 == 0 { 1 + n / ord2 } else { 0 };
        let b = 3 * n + 1;
        let e = 4 * n - 2;
        let q = norm_quadrics(x, y, a, p);
        let (terms, basis) = kernel(&q, b, e, p);
        assert_eq!(basis.len(), dimension, "{p},{a},{curve_b},{x},{y},{n}");
        if show_basis {
            for (row, values) in basis.iter().enumerate() {
                for (slot, block) in values.chunks_exact(terms.len()).enumerate() {
                    for (&t, &v) in terms.iter().zip(block) {
                        if v != 0 {
                            println!(
                                "{row},{slot},{},{},{},{v}",
                                t & 63,
                                (t >> 6) & 63,
                                (t >> 12) & 63
                            );
                        }
                    }
                }
            }
        } else {
            println!(
                "{p},{a},{curve_b},{x},{y},{ord},{n},{ord2},{e},{},{dimension}",
                ord2 % (p as usize) == 0
            );
        }
    }
}
