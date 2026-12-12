//! Fixed synthetic fixture replay, using degree Macaulay ranks for m <= 6.
use std::collections::{BTreeMap, HashMap};

type Point = Option<(i64, i64)>;
type Poly = BTreeMap<u64, i64>;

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

fn slot_forms(points: &[(i64, i64)], (t, y): (i64, i64), m: usize, p: i64) -> Vec<Poly> {
    let target = eval_basis((t, p - y), m, p);
    points
        .iter()
        .map(|&(x, y)| {
            let linear = |point| {
                eval_basis(point, m, p)
                    .iter()
                    .zip(&target)
                    .enumerate()
                    .map(|(j, (w, t))| (1 << (4 * j), (w - t).rem_euclid(p)))
                    .collect()
            };
            // The scalar 1/(x-t) is a unit and does not affect the membership ideal.
            assert_ne!(x, t);
            multiply(&linear((x, y)), &linear((x, p - y)), p)
        })
        .collect()
}

fn eval_poly(poly: &Poly, x: &[i64], p: i64) -> i64 {
    poly.iter()
        .map(|(&e, &c)| eval_monomial(e, x, p) * c)
        .sum::<i64>()
        % p
}

fn eval_monomial(e: u64, x: &[i64], p: i64) -> i64 {
    x.iter().enumerate().fold(1, |c, (j, &x)| {
        c * pow(x, ((e >> (4 * j)) & 15) as i64, p) % p
    })
}

fn support(m: usize, b: usize, points: &[(i64, i64)], target: usize, p: i64) -> Vec<Vec<i64>> {
    let mut coefficients = Vec::new();
    let mut hits = 0;
    for subset in selections(b, m) {
        let hit = (0..(1_u64 << m)).any(|mask| {
            let sum = subset
                .iter()
                .enumerate()
                .map(|(j, &i)| {
                    if mask & (1 << j) == 0 {
                        i as i64 + 1
                    } else {
                        -(i as i64 + 1)
                    }
                })
                .sum::<i64>();
            sum == target as i64
        });
        if hit {
            assert_eq!(subset, (b - m..b).collect::<Vec<_>>());
            hits += 1;
            continue;
        }
        let mut poly = vec![1];
        for i in subset {
            let mut next = vec![0; poly.len() + 1];
            for (j, &c) in poly.iter().enumerate() {
                next[j] = (next[j] - points[i].0 * c).rem_euclid(p);
                next[j + 1] = c;
            }
            poly = next;
        }
        coefficients.push(poly);
    }
    assert_eq!(hits, 1);
    coefficients
}

fn miss_regularities(m: usize, b: usize, misses: &[Vec<i64>], p: i64) -> usize {
    let a = b - m;
    for d in 0..=a {
        let terms = packed_monomials(m + 1, d);
        let mut rows = Rank::new(terms.len(), p);
        for x in misses {
            rows.add(terms.iter().map(|&e| eval_monomial(e, x, p)).collect());
        }
        if rows.count == misses.len() {
            return d;
        }
    }
    panic!("miss Hilbert function exceeded the a bound");
}

fn lifted_hilbert(m: usize, a: usize, forms: &[Poly], p: i64) -> Vec<usize> {
    let generators: Vec<_> = selections(forms.len(), a + 1)
        .iter()
        .map(|indices| {
            indices.iter().fold(Poly::from([(0, 1)]), |poly, &i| {
                multiply(&poly, &forms[i], p)
            })
        })
        .collect();
    (0..=a + m / 2 + 1)
        .map(|d| {
            let width = choose(m + 2 * d - 1, m - 1);
            if d <= a {
                return width;
            }
            let columns: HashMap<_, _> = packed_monomials(m, 2 * d)
                .into_iter()
                .enumerate()
                .map(|(index, term)| (term, index))
                .collect();
            let multipliers = packed_monomials(m, 2 * (d - a - 1));
            let mut rows = Rank::new(width, p);
            'generators: for g in &generators {
                for &shift in &multipliers {
                    let mut row = vec![0; width];
                    for (&term, &coefficient) in g {
                        row[columns[&(term + shift)]] = coefficient;
                    }
                    rows.add(row);
                    if rows.count == width - 1 {
                        // A known signed witness keeps the quotient nonzero.
                        break 'generators;
                    }
                }
            }
            width - rows.count
        })
        .collect()
}

fn main() {
    println!("p,m,b,support,miss_reg,direct_raw_reg,lift_raw_reg,lift_proven_upper,direct_sat_reg,lift_sat_reg,lift_hilbert");
    for fixture in include_str!("fixtures.csv").lines().skip(1) {
        let parts: Vec<_> = fixture
            .split(',')
            .map(|s| s.parse::<usize>().unwrap())
            .collect();
        let [p, m, b]: [usize; 3] = parts.try_into().unwrap();
        assert!((2..).take_while(|d| d * d <= p).all(|d| p % d != 0));
        let target: usize = (b - m + 1..=b).sum();
        let powers = multiples(p as i64, 2 * target);
        let points = &powers[..b];
        let r = powers[target - 1];
        let misses = support(m, b, points, target, p as i64);
        assert_eq!(misses.len() + 1, choose(b, m));
        let mr = miss_regularities(m, b, &misses, p as i64);
        let d = 1 << (m - 1);
        let a = b - m;
        assert_eq!(mr, a);
        let direct = d + mr - 1;
        let s = a + m / 2;
        let forms = slot_forms(points, r, m, p as i64);
        // Recover the section from all selected signed points by a linear kernel.
        let mut rows = Rank::new(m, p as i64);
        let at_target = eval_basis((r.0, p as i64 - r.1), m, p as i64);
        for &point in &points[b - m..] {
            rows.add(
                eval_basis(point, m, p as i64)
                    .iter()
                    .zip(&at_target)
                    .map(|(x, y)| (x - y).rem_euclid(p as i64))
                    .collect(),
            );
        }
        assert_eq!(rows.count, m - 1);
        let mut witness = vec![0; m];
        witness[rows.pivots.iter().position(Option::is_none).unwrap()] = 1;
        for (j, pivot) in rows.pivots.iter().enumerate().rev() {
            if let Some(pivot) = pivot {
                witness[j] = (-pivot
                    .iter()
                    .zip(&witness[j..])
                    .map(|(x, y)| x * y)
                    .sum::<i64>())
                .rem_euclid(p as i64);
            }
        }
        assert_eq!(
            forms
                .iter()
                .filter(|q| eval_poly(q, &witness, p as i64) == 0)
                .count(),
            m
        );
        if m <= 6 {
            let h = lifted_hilbert(m, a, &forms, p as i64);
            assert_eq!(h[s + 1], 1);
            assert!(h.iter().all(|&n| n >= 1));
            let reg = h.iter().rposition(|&n| n > 1).unwrap_or(0);
            assert!(reg <= s);
            println!(
                "{p},{m},{b},{},{mr},{direct},{reg},{s},0,0,{}",
                misses.len() + 1,
                h.iter().map(usize::to_string).collect::<Vec<_>>().join(" ")
            );
        } else {
            println!("{p},{m},{b},{},{mr},{direct},,{s},0,0,", misses.len() + 1);
        }
    }
}
