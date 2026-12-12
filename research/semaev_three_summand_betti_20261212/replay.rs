//! Compute minimal generators from exact homogeneous multiplication ranks.

#[allow(dead_code)]
#[path = "../semaev_three_summand_hilbert_20261212/replay.rs"]
mod hilbert_replay;

use hilbert_replay::{add, hilbert, monomials, norm_quadrics, order, Rank};
use std::collections::HashMap;

fn kernel_basis(q: &[Vec<(u64, i64)>], b: usize, e: usize, p: i64) -> Vec<Vec<i64>> {
    let terms = monomials(3, e);
    let products = monomials(3, e + 2);
    let index: HashMap<_, _> = products.iter().enumerate().map(|(i, &m)| (m, i)).collect();
    let width = (b + 1) * terms.len();
    let mut rank = Rank::new(width, p);
    for slot in 0..b - 2 {
        let mut rows = vec![vec![0; width]; products.len()];
        for (j, form) in q.iter().enumerate() {
            for (i, term) in terms.iter().enumerate() {
                for &(power, coefficient) in form {
                    rows[index[&(term + power)]][(slot + j) * terms.len() + i] = coefficient;
                }
            }
        }
        for row in rows {
            rank.add(row);
        }
        if rank.count == width {
            return Vec::new();
        }
    }
    let basis = rank.kernel();
    // Verify each returned vector against the original norm shifts.
    for vector in &basis {
        for slot in 0..b - 2 {
            let mut image = vec![0; products.len()];
            for (j, form) in q.iter().enumerate() {
                for (i, term) in terms.iter().enumerate() {
                    let entry = vector[(slot + j) * terms.len() + i];
                    for &(power, coefficient) in form {
                        let value = &mut image[index[&(term + power)]];
                        *value = (*value + entry * coefficient) % p;
                    }
                }
            }
            assert!(image.iter().all(|&value| value == 0));
        }
    }
    basis
}

fn multiplication_rank(previous: &[Vec<i64>], b: usize, e: usize, p: i64) -> usize {
    if previous.is_empty() {
        return 0;
    }
    let source = monomials(3, e - 1);
    let target = monomials(3, e);
    let index: HashMap<_, _> = target.iter().enumerate().map(|(i, &m)| (m, i)).collect();
    let mut rank = Rank::new((b + 1) * target.len(), p);
    for variable in [1, 1 << 6, 1 << 12] {
        let shift: Vec<_> = source
            .iter()
            .map(|&term| index[&(term + variable)])
            .collect();
        for vector in previous {
            let mut row = vec![0; (b + 1) * target.len()];
            for component in 0..=b {
                for (i, &j) in shift.iter().enumerate() {
                    row[component * target.len() + j] = vector[component * source.len() + i];
                }
            }
            rank.add(row);
        }
    }
    rank.count
}

fn main() {
    let arguments: Vec<_> = std::env::args().skip(1).collect();
    let sweep = match arguments.as_slice() {
        [] => None,
        [flag] if flag == "--square-sweep" => {
            Some(std::io::read_to_string(std::io::stdin()).unwrap())
        }
        _ => panic!("usage: semaev-betti [--square-sweep]"),
    };
    println!("p,a,curve_b,target_x,target_y,base_degree,translation_order,row_degree,dimension,multiplication_rank,generators,syzygies");
    let fixtures = include_str!("../semaev_three_summand_hilbert_20261212/fixtures.csv")
        .lines()
        .skip(1)
        .map(|line| (line, false))
        .chain(
            include_str!("extra-fixtures.csv")
                .lines()
                .skip(1)
                .map(|line| (line, true)),
        );
    let cases: Box<dyn Iterator<Item = (&str, bool)>> = if let Some(input) = &sweep {
        Box::new(input.lines().map(|line| (line, true)))
    } else {
        Box::new(fixtures)
    };
    for (line, extra) in cases {
        let values: Vec<_> = line.split(',').map(|v| v.parse::<i64>().unwrap()).collect();
        let [p, a, curve_b, x, y, b] = values[..6].try_into().unwrap();
        let expected_square_defect = if sweep.is_some() {
            assert_eq!(values.len(), 6);
            None
        } else if extra {
            Some(usize::try_from(values[6]).unwrap())
        } else {
            Some(0)
        };
        assert!(p > 3 && (2..).take_while(|d| d * d <= p).all(|d| p % d != 0));
        assert_ne!((4 * a * a * a + 27 * curve_b * curve_b).rem_euclid(p), 0);
        assert_eq!((y * y - x * x * x - a * x - curve_b).rem_euclid(p), 0);
        assert_ne!(y, 0);
        let b = b as usize;
        let r = b - 2;
        let n_order = order(add(Some((x, y)), Some((x, y)), a, p), a, p);
        let first = (4 * r - 2).div_ceil(3);
        let regularity_bound = (4 * r).div_ceil(3) + 1;
        let q = norm_quadrics(x, y, a, p);
        let mut previous = Vec::new();
        let mut h = [0_i64; 4];
        let last = if extra {
            assert_eq!(r % 3, 0);
            first + 1
        } else {
            regularity_bound + 1
        };
        for e in first..=last {
            let basis = kernel_basis(&q, b, e, p);
            let dimension = basis.len();
            let rank = multiplication_rank(&previous, b, e, p);
            assert_eq!(dimension, hilbert(r, e, n_order).0);
            let generators = dimension
                .checked_sub(rank)
                .expect("multiplication lands in kernel");
            if let Some(expected) = expected_square_defect {
                let defect = usize::from(r % 3 == 0 && e == first + 1) * expected;
                assert_eq!(
                    rank,
                    dimension.min(3 * previous.len()) - defect,
                    "{p},{a},{curve_b},{x},{y},{b},{e}"
                );
            }
            h.rotate_right(1);
            h[0] = dimension as i64;
            let numerator = h[0] - 3 * h[1] + 3 * h[2] - h[3];
            let syzygies = generators as i64 - numerator;
            assert!(syzygies >= 0);
            assert!(e <= regularity_bound || generators == 0);
            println!("{p},{a},{curve_b},{x},{y},{b},{n_order},{e},{dimension},{rank},{generators},{syzygies}");
            previous = basis;
        }
    }
}
