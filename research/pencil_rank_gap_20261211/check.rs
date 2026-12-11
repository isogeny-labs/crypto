// Read-only evidence check. No imports from the producer.
use std::collections::{BTreeMap, BTreeSet};
use std::str::Lines;
type Powers = [usize; 3];
type Sparse = BTreeMap<Powers, usize>;
type Pair = [Sparse; 2];

const DEVELOPMENT:&str="grid-3-7-0 grid-4-7-0 grid-5-11-0 grid-8-11-0 grid-12-17-0 grid-16-19-0 lines-3-7-0 lines-4-11-0 lines-5-13-0 dense-3-11-211 dense-4-13-307 dense-5-17-401";
const HOLDOUT:&str="grid-6-13-0 grid-10-17-0 grid-18-23-0 lines-6-17-0 dense-3-17-503 dense-4-19-601 dense-6-23-701";

fn basis(n: usize) -> impl Iterator<Item = Powers> {
    (0..=n)
        .rev()
        .flat_map(move |x| (0..=n - x).rev().map(move |y| [x, y, n - x - y]))
}
fn power(x: usize, n: usize, p: usize) -> usize {
    (0..n).fold(1, |v, _| v * x % p)
}
fn choose(n: usize, k: usize) -> usize {
    (1..=k).fold(1, |v, i| v * (n + 1 - i) / i)
}
fn add(row: &mut Sparse, key: Powers, value: usize, p: usize) {
    let c = (row.get(&key).copied().unwrap_or(0) + value) % p;
    if c == 0 {
        row.remove(&key);
    } else {
        row.insert(key, c);
    }
}

fn read_input(line: &str, id: &str, d: usize, p: usize) -> Pair {
    let prefix = format!("input {id} ");
    let data = line.strip_prefix(&prefix).unwrap();
    let mut numbers = data
        .split(|c: char| !c.is_ascii_digit())
        .filter(|s| !s.is_empty())
        .map(|x| x.parse::<usize>().unwrap());
    let forms: Pair = std::array::from_fn(|_| {
        basis(d)
            .filter_map(|e| {
                let v = numbers.next().unwrap();
                assert!(v < p);
                (v != 0).then_some((e, v))
            })
            .collect()
    });
    assert_eq!(numbers.next(), None);
    if id.starts_with("dense") {
        let mut seed: usize = id.rsplit('-').next().unwrap().parse().unwrap();
        for h in &forms {
            for key in basis(d) {
                seed = seed * 48271 % 2147483647;
                assert_eq!(h[&key], 1 + seed % (p - 1));
            }
        }
    } else if id.starts_with("grid") {
        assert_eq!(forms[0], Sparse::from([([d, 0, 0], 1), ([0, 0, d], p - 1)]));
        for [x, y, z] in basis(d) {
            let v = if z == d {
                0
            } else {
                choose(d, x) * choose(d - x, y) % p
            };
            assert_eq!(forms[1].get(&[x, y, z]).copied().unwrap_or(0), v);
        }
    } else {
        assert_eq!(
            forms[0],
            Sparse::from([([d, 0, 0], 1), ([0, d, 0], 1), ([0, 0, d], 1)])
        );
        assert!(forms[1].keys().all(|e| e[0] == 0));
        assert_eq!(forms[1][&[0, d, 0]], 1);
        let roots: Vec<_> = (0..p)
            .filter(|&x| power(x, d, p) != p - 1)
            .take(d)
            .collect();
        assert_eq!(roots.len(), d);
        for r in roots {
            assert_eq!(
                forms[1]
                    .iter()
                    .map(|(e, v)| v * power(r, e[1], p))
                    .sum::<usize>()
                    % p,
                0
            );
        }
    }
    forms
}

fn expand(h: &Sparse, a: usize, b: usize, p: usize) -> Sparse {
    let mut out = Sparse::new();
    for (&[x, y, z], &c) in h {
        for i in 0..=y {
            for j in 0..=y - i {
                let v = c * choose(y, i) * choose(y - i, j) % p * power(p - a, i, p) % p
                    * power(p - b, j, p)
                    % p;
                add(&mut out, [x + i, y - i - j, z + j], v, p);
            }
        }
    }
    out
}

fn presentation(forms: &Pair, d: usize, p: usize, policy: &str) -> (Pair, [usize; 4], [usize; 2]) {
    let l = choose(d + 2, 2);
    match policy {
        "center" => {
            let g = &forms[1];
            let coef = |e| g.get(&e).copied().unwrap_or(0);
            let q = d * coef([0, d, 0]) % p;
            if q == 0 {
                return (forms.clone(), [0, 1, 0, 1], [0, 0]);
            }
            let r = power(q, p - 2, p);
            let a = coef([1, d - 1, 0]) * r % p;
            let b = coef([0, d - 1, 1]) * r % p;
            let steps = 8 * choose(d + 2, 3);
            (
                forms.each_ref().map(|h| expand(h, a, b, p)),
                [steps + 2, steps + 3, 1, 2 * l + 1],
                [a, b],
            )
        }
        "rebase" => {
            let mut out = forms.clone();
            for (&e, &c) in &forms[0] {
                add(&mut out[1], e, c, p);
            }
            (out, [2 * l, 0, 0, l], [0, 0])
        }
        "given" => (forms.clone(), [0; 4], [0, 0]),
        _ => unreachable!(),
    }
}

// Do not normalize pivot rows. Only update their nonzero entries, reconstructing
// the lengths of the producer's dense suffixes from each collision and final pivot.
fn replay(forms: &Pair, d: usize, p: usize, n: usize) -> (Vec<Powers>, [usize; 7]) {
    sparse_rank(&[(d, &forms[0]), (d, &forms[1])], p, n)
}

fn sparse_rank(forms: &[(usize, &Sparse)], p: usize, n: usize) -> (Vec<Powers>, [usize; 7]) {
    let columns: BTreeMap<_, _> = basis(n).enumerate().map(|(j, e)| (e, j)).collect();
    let width = columns.len();
    let mut pivots = BTreeMap::<Powers, Sparse>::new();
    let mut subtractions = 0;
    let mut collisions = 0;
    let mut first = 0;
    let mut dependent = 0;
    let mut slots = 0;
    for &(d, h) in forms {
        if n < d {
            continue;
        }
        for multiplier in basis(n - d) {
            slots = slots.max(width * (pivots.len() + 1));
            let mut row: Sparse = h
                .iter()
                .map(|(e, &c)| (std::array::from_fn(|i| e[i] + multiplier[i]), c))
                .collect();
            loop {
                let Some((&lead, &lc)) = row.last_key_value() else {
                    dependent += 1;
                    break;
                };
                let Some(pivot) = pivots.get(&lead) else {
                    pivots.insert(lead, row);
                    break;
                };
                collisions += 1;
                if lead[0] >= d {
                    first += 1;
                }
                subtractions += width - columns[&lead];
                let factor = (p - lc) * power(pivot[&lead], p - 2, p) % p;
                for (&e, &v) in pivot {
                    add(&mut row, e, factor * v, p);
                }
            }
        }
    }
    let rank = pivots.len();
    let suffix: usize = pivots.keys().map(|e| width - columns[e]).sum();
    // A row reducing to zero scans every column but has no pivot to check.
    let tests = 2 * (rank * (width + 1) - suffix) + dependent * width;
    (
        pivots.into_keys().collect(),
        [
            subtractions,
            subtractions + suffix,
            rank,
            tests,
            collisions,
            first,
            slots,
        ],
    )
}

fn partial(form: &Sparse, axis: usize, p: usize) -> Sparse {
    let mut result = Sparse::new();
    for (&powers, &coefficient) in form {
        let mut exponents = powers;
        let exponent = exponents[axis];
        if exponent > 0 {
            exponents[axis] -= 1;
            add(&mut result, exponents, coefficient * exponent, p);
        }
    }
    result
}

fn admission(forms: &Pair, d: usize, p: usize) -> (String, bool) {
    let derivatives: [Sparse; 3] = std::array::from_fn(|i| partial(&forms[0], i, p));
    let (smooth, smooth_work) =
        sparse_rank(&derivatives.each_ref().map(|h| (d - 1, h)), p, 3 * d - 5);

    // Expand each determinant directly from pairs of input monomials.
    let minors = [(0, 1), (0, 2), (1, 2)].map(|(i, j)| {
        let mut minor = Sparse::new();
        for (a, u) in &forms[0] {
            for (b, v) in &forms[1] {
                let det = (a[i] * b[j] + p - a[j] * b[i] % p) % p;
                if det != 0 {
                    let mut e = std::array::from_fn(|k| a[k] + b[k]);
                    e[i] -= 1;
                    e[j] -= 1;
                    add(&mut minor, e, u * v * det, p);
                }
            }
        }
        minor
    });
    let mut system = vec![(d, &forms[0]), (d, &forms[1])];
    system.extend(minors.iter().map(|minor| (2 * d - 2, minor)));
    let (base, base_work) = sparse_rank(&system, p, 4 * d - 4);
    let a = choose(3 * d - 3, 2);
    let b = choose(4 * d - 2, 2);
    let mut symmetries = 0;
    for i in 0..3 {
        for j in 0..3 {
            if i == j || (i, j) == (0, 1) {
                continue;
            }
            if forms.iter().all(|h| {
                h.iter()
                    .all(|(e, c)| h.get(&[e[i], e[j], e[3 - i - j]]) == Some(c))
            }) {
                symmetries += 1;
            }
        }
    }
    let work = |[add, mul, inv, tests, _, _, _]: [usize; 7]| format!("{add},{mul},{inv},{tests}");
    let record = format!(
        "certificate smooth={}/{a} base={}/{b} symmetries={symmetries} smooth_rank_work={} base_rank_work={}",
        smooth.len(), base.len(), work(smooth_work), work(base_work)
    );
    (record, smooth.len() == a && base.len() == b)
}

fn jet(h: &Sparse, point: Powers, p: usize) -> [usize; 4] {
    std::array::from_fn(|j| {
        h.iter()
            .map(|(&e, &v)| {
                let mut term = v;
                for i in 0..3 {
                    let diff = usize::from(i + 1 == j);
                    if e[i] < diff {
                        return 0;
                    }
                    if diff == 1 {
                        term = term * e[i] % p;
                    }
                    term = term * power(point[i], e[i] - diff, p) % p;
                }
                term
            })
            .sum::<usize>()
            % p
    })
}

fn check_sites(forms: &Pair, p: usize, id: &str, line: &str) {
    let mut base = BTreeSet::new();
    let mut singular = BTreeSet::new();
    for x in 0..=1 {
        for y in 0..p {
            for z in 0..p {
                let point = [x, y, z];
                if point.iter().find(|&&v| v != 0) != Some(&1) {
                    continue;
                }
                let [u, v] = forms.each_ref().map(|h| jet(h, point, p));
                if u[0] == 0 && v[0] == 0 {
                    base.insert(point);
                }
                for [s, t] in (0..p).map(|t| [1, t]).chain([[0, 1]]) {
                    if (0..4).all(|j| (s * u[j] + t * v[j]) % p == 0) {
                        singular.insert(([s, t], point));
                    }
                }
            }
        }
    }
    assert_eq!(
        line,
        format!("sites {id} Sites {{ base: {base:?}, singular: {singular:?} }}")
    );
}

fn check_case(id: &str, rows: &mut Lines, log: &mut Lines) {
    let parts: Vec<_> = id.split('-').collect();
    let d = parts[1].parse::<usize>().unwrap();
    let p = parts[2].parse::<usize>().unwrap();
    let input = read_input(log.next().unwrap(), id, d, p);
    if parts[0] == "dense" {
        let (certificate, accepted) = admission(&input, d, p);
        assert_eq!(log.next().unwrap(), certificate, "{id} admission");
        if !accepted {
            assert_eq!(
                log.next().unwrap(),
                format!("excluded {id} inconclusive_certificate")
            );
            eprintln!("excluded {id}");
            return;
        }
    }
    check_sites(&input, p, id, log.next().unwrap());
    let mut reference = Vec::new();
    for policy in ["given", "center", "rebase"] {
        let (pair, setup, offset) = presentation(&input, d, p, policy);
        if parts[0] == "grid" && policy == "rebase" {
            assert_eq!(
                log.next().unwrap(),
                format!("rejected {id} ([0, 1], [1, {}, 0])", p - 1)
            );
        }
        let failed = policy == "center" && setup[2] == 0;
        assert_eq!(
            log.next().unwrap(),
            format!("frame {id} {policy} {offset:?} failed_selection={failed}")
        );
        let [a, m, i, z] = setup;
        assert_eq!(
            rows.next().unwrap(),
            format!("{id},{policy},setup,{a},{m},{i},{z},0,0,0,0,0")
        );
        let mut totals = setup;
        let mut peak = 0;
        let mut changes = 0;
        let mut cheap = 16 * choose(d + 2, 3) + 6;
        let mut lower = 0;
        for n in 0..=2 * d - 2 {
            let (pivots, counts) = replay(&pair, d, p, n);
            let [a, m, i, z, hits, first, slots] = counts;
            if policy == "given" {
                reference.push(pivots.clone());
            }
            let changed = usize::from(pivots != reference[n]);
            let w = choose(n + 2, 2);
            let b = if n < d { 0 } else { choose(n - d + 2, 2) };
            assert_eq!(pivots.len(), 2 * b);
            let dim = w - 2 * b;
            assert_eq!(
                rows.next().unwrap(),
                format!("{id},{policy},{n},{a},{m},{i},{z},{hits},{first},{slots},{dim},{changed}")
            );
            if parts[0] == "grid" && n >= d {
                let k = n - d;
                lower += 2 * (w - b + 1) * choose(k + 4, 4);
                for [x, _, z] in basis(k) {
                    cheap += 2 + 2 * w - choose(n - x - d + 1, 2) - choose(n - x + 1, 2) - 2 * z;
                }
            }
            changes += changed;
            peak = peak.max(slots);
            for j in 0..4 {
                totals[j] += counts[j];
            }
        }
        let [adds, muls, inv, tests] = totals;
        let total = adds + muls + inv;
        if parts[0] == "grid" {
            if policy == "given" {
                assert!(total >= lower);
            }
            if policy == "center" {
                assert_eq!(total, cheap);
            }
        }
        println!("{id},{policy},{adds},{muls},{inv},{total},{tests},{peak},{changes}");
    }
}

fn main() {
    let cohort = std::env::args().nth(1).expect("development or holdout");
    let ids = match cohort.as_str() {
        "development" => DEVELOPMENT,
        "holdout" => HOLDOUT,
        _ => panic!("unknown cohort"),
    };
    let csv = std::fs::read_to_string(format!("{cohort}.csv")).unwrap();
    let audit = std::fs::read_to_string(format!("{cohort}.txt")).unwrap();
    let mut log = audit.lines();
    let mut rows = csv.lines();
    assert_eq!(
        rows.next(),
        Some("case,policy,degree,add,mul,inv,tests,hits,first_block,rank_slots,dimension,changed")
    );
    println!("case,policy,add,mul,inv,total,tests,peak_rank_slots,changed_degrees");
    for id in ids.split_whitespace() {
        check_case(id, &mut rows, &mut log);
    }
    assert!(rows.next().is_none());
    if let Some(last) = log.next() {
        assert!(last.starts_with("VmHWM:"));
    }
    assert!(log.next().is_none());
}

#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn dependent_certificate_row_has_a_full_scan_and_no_pivot() {
        let h = Sparse::from([([1, 0, 0], 1)]);
        let (pivots, counts) = sparse_rank(&[(1, &h), (1, &h)], 5, 1);
        assert_eq!(pivots, [[1, 0, 0]]);
        assert_eq!(counts, [3, 6, 1, 5, 1, 1, 6]);
    }
    #[test]
    fn check_inclusive_cost_with_nonunit_pivots() {
        let f = Sparse::from([([1, 0, 0], 2)]);
        let g = Sparse::from([([1, 0, 0], 4), ([0, 0, 1], 3)]);
        let (_, counts) = replay(&[f, g], 1, 5, 1);
        assert_eq!(counts, [3, 7, 2, 8, 1, 1, 6]);
    }
}
