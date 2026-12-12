//! Exact full-chart homogeneous kernels for the complete three-summand Hilbert function.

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

pub(crate) struct Rank {
    pivots: Vec<Option<Vec<i64>>>,
    pub(crate) count: usize,
    p: i64,
}

impl Rank {
    pub(crate) fn new(width: usize, p: i64) -> Self {
        Self {
            pivots: vec![None; width],
            count: 0,
            p,
        }
    }

    pub(crate) fn add(&mut self, mut row: Vec<i64>) {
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

    #[allow(dead_code)]
    pub(crate) fn kernel(&self) -> Vec<Vec<i64>> {
        let width = self.pivots.len();
        let mut basis = Vec::with_capacity(width - self.count);
        for free in 0..width {
            if self.pivots[free].is_some() {
                continue;
            }
            let mut vector = vec![0; width];
            vector[free] = 1;
            for col in (0..free).rev() {
                if let Some(row) = &self.pivots[col] {
                    let tail = row[1..]
                        .iter()
                        .zip(&vector[col + 1..])
                        .fold(0, |sum, (a, b)| (sum + a * b) % self.p);
                    vector[col] = (-tail).rem_euclid(self.p);
                }
            }
            basis.push(vector);
        }
        basis
    }
}

pub(crate) fn monomials(n: usize, d: usize) -> Vec<u64> {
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

type Point = Option<(i64, i64)>;

pub(crate) fn add(left: Point, right: Point, a: i64, p: i64) -> Point {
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

pub(crate) fn order(point: Point, a: i64, p: i64) -> usize {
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

pub(crate) fn norm_quadrics(t: i64, s: i64, a: i64, p: i64) -> Vec<Vec<(u64, i64)>> {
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

pub(crate) fn hilbert(r: usize, e: usize, n_order: usize) -> (usize, &'static str) {
    let slope2 = 3 * e as i64 + 2 - 4 * r as i64;
    if slope2 < 0 {
        return (0, "negative");
    }
    if slope2 > 1 {
        let chi = 3 * ((e + 2) * (e + 1) / 2) as i64 - (r * (2 * e + 5)) as i64;
        return (chi.try_into().unwrap(), "positive");
    }
    let n = if slope2 == 0 {
        (r + 1) / 3
    } else {
        (r + 2) / 3
    };
    let exceptional = (2 * n) % n_order == 0;
    if slope2 == 0 {
        (if exceptional { 1 + n / n_order } else { 0 }, "zero")
    } else {
        (
            n + 1
                + if exceptional {
                    n / n_order - usize::from(n % n_order == 0)
                } else {
                    0
                },
            "half",
        )
    }
}

fn main() {
    println!("p,a,curve_b,target_x,target_y,order,translation_order,base_degree,row_degree,regime,dimension");
    for line in include_str!("fixtures.csv").lines().skip(1) {
        let values: Vec<_> = line.split(',').map(|v| v.parse::<i64>().unwrap()).collect();
        let [p, a, curve_b, x, y, b, e_min, e_max]: [i64; 8] = values.try_into().unwrap();
        assert!(p > 3 && (2..).take_while(|d| d * d <= p).all(|d| p % d != 0));
        assert!((4 * a * a * a + 27 * curve_b * curve_b).rem_euclid(p) != 0);
        assert_eq!((y * y - x * x * x - a * x - curve_b).rem_euclid(p), 0);
        assert_ne!(y, 0);
        let r = b as usize - 2;
        let point = Some((x, y));
        let ord = order(point, a, p);
        let ord2 = order(add(point, point, a, p), a, p);
        let q = norm_quadrics(x, y, a, p);
        for e in e_min as usize..=e_max as usize {
            let (expected, regime) = hilbert(r, e, ord2);
            let dimension = kernel_dimension(&q, b as usize, e, p);
            assert_eq!(expected, dimension, "{p},{a},{curve_b},{x},{y},{b},{e}");
            println!("{p},{a},{curve_b},{x},{y},{ord},{ord2},{b},{e},{regime},{dimension}");
        }
    }
}
