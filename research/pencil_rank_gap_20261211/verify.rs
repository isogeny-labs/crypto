// Standalone producer. Arithmetic is bounded by the frozen primes and degrees.
use std::collections::BTreeSet;
use std::fmt;
type Poly = Vec<usize>;
type Exp = [usize; 3];
type Pair = [Poly; 2];
type Fixture = (&'static str, usize, usize, usize);

const DEV: &[Fixture] = &[
    ("grid", 3, 7, 0),
    ("grid", 4, 7, 0),
    ("grid", 5, 11, 0),
    ("grid", 8, 11, 0),
    ("grid", 12, 17, 0),
    ("grid", 16, 19, 0),
    ("lines", 3, 7, 0),
    ("lines", 4, 11, 0),
    ("lines", 5, 13, 0),
    ("dense", 3, 11, 211),
    ("dense", 4, 13, 307),
    ("dense", 5, 17, 401),
];
const HOLDOUT: &[Fixture] = &[
    ("grid", 6, 13, 0),
    ("grid", 10, 17, 0),
    ("grid", 18, 23, 0),
    ("lines", 6, 17, 0),
    ("dense", 3, 17, 503),
    ("dense", 4, 19, 601),
    ("dense", 6, 23, 701),
];

fn width(n: usize) -> usize {
    (n + 1) * (n + 2) / 2
}
fn terms(n: usize) -> impl Iterator<Item = Exp> {
    (0..=n).flat_map(move |i| (0..=i).map(move |j| [n - i, i - j, j]))
}
fn index([_, y, z]: Exp) -> usize {
    (y + z) * (y + z + 1) / 2 + z
}
fn sum(a: Exp, b: Exp) -> Exp {
    std::array::from_fn(|i| a[i] + b[i])
}
fn inverse(x: usize, p: usize) -> usize {
    (1..p).find(|&y| x * y % p == 1).expect("nonzero pivot")
}

#[derive(Default, Debug, PartialEq)]
struct Work {
    add: usize,
    mul: usize,
    inv: usize,
    tests: usize,
}
impl fmt::Display for Work {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        write!(f, "{},{},{},{}", self.add, self.mul, self.inv, self.tests)
    }
}

// Substitute Y + c*axis, holding the other exponent fixed in each slice.
fn shift(form: &mut Poly, d: usize, axis: usize, c: usize, p: usize, work: &mut Work) {
    for k in 1..=d {
        let slot = |j| {
            let mut e = [0, j, 0];
            e[axis] = k - j;
            e[2 - axis] = d - k;
            index(e)
        };
        for i in (1..=k).rev() {
            for j in i..=k {
                form[slot(j - 1)] = (form[slot(j - 1)] + c * form[slot(j)]) % p;
                work.add += 1;
                work.mul += 1;
            }
        }
    }
}

fn transform(input: &Pair, d: usize, p: usize, policy: &str) -> (Pair, [usize; 2], Work) {
    let mut pair = input.clone();
    let mut work = Work::default();
    let mut offset = [0, 0];
    match policy {
        "given" => {}
        "center" => {
            let q = d * input[1][index([0, d, 0])] % p;
            work.mul += 1;
            work.tests += 1;
            if q == 0 {
                return (pair, offset, work);
            }
            let r = inverse(q, p);
            work.inv += 1;
            let mut backward = [0; 2];
            for (i, e) in [[1, d - 1, 0], [0, d - 1, 1]].into_iter().enumerate() {
                offset[i] = input[1][index(e)] * r % p;
                backward[i] = (p - offset[i]) % p;
                work.mul += 1;
                work.add += 1;
            }
            for (form, source) in pair.iter_mut().zip(input) {
                shift(form, d, 0, backward[0], p, &mut work);
                shift(form, d, 2, backward[1], p, &mut work);
                let mut restored = form.clone();
                shift(&mut restored, d, 2, offset[1], p, &mut work);
                shift(&mut restored, d, 0, offset[0], p, &mut work);
                work.tests += source.len();
                assert_eq!(restored, *source);
            }
        }
        "rebase" => {
            for j in 0..width(d) {
                pair[1][j] = (input[0][j] + input[1][j]) % p;
                assert_eq!((pair[1][j] + p - input[0][j]) % p, input[1][j]);
                work.add += 2;
                work.tests += 1;
            }
        }
        _ => unreachable!(),
    }
    (pair, offset, work)
}

#[derive(Default)]
struct Rank {
    work: Work,
    pivots: Vec<usize>,
    hits: usize,
    first: usize,
    slots: usize,
}

// Stream rows one at a time. No use of the expected dimensions to skip work.
fn eliminate(forms: &[(usize, &Poly)], n: usize, p: usize) -> Rank {
    let w = width(n);
    let mut table: Vec<Option<Poly>> = vec![None; w];
    let mut rank = Rank::default();
    for &(d, form) in forms {
        assert_eq!(form.len(), width(d));
        for m in terms(n - d) {
            let mut row = vec![0; w];
            rank.slots = rank.slots.max(w * (rank.pivots.len() + 1));
            for (term, &c) in terms(d).zip(form) {
                row[index(sum(m, term))] = c;
            }
            for j in 0..w {
                let factor = row[j];
                rank.work.tests += 1;
                if factor == 0 {
                    continue;
                }
                if let Some(u) = &table[j] {
                    rank.hits += 1;
                    if j < width(n - d) {
                        rank.first += 1;
                    }
                    for i in j..w {
                        row[i] = (row[i] + p - factor * u[i] % p) % p;
                    }
                    rank.work.add += w - j;
                    rank.work.mul += w - j;
                } else {
                    let r = inverse(factor, p);
                    rank.work.inv += 1;
                    for x in &mut row[j..] {
                        *x = *x * r % p;
                    }
                    rank.work.mul += w - j;
                    table[j] = Some(row);
                    rank.pivots.push(j);
                    break;
                }
            }
        }
    }
    rank.pivots.sort_unstable();
    for &j in &rank.pivots {
        let row = table[j].as_ref().unwrap();
        assert!(row[..j].iter().all(|&v| v == 0));
        assert_eq!(row[j], 1);
        rank.work.tests += j + 1;
    }
    rank
}

fn product(f: &Poly, d: usize, g: &Poly, e: usize, p: usize) -> Poly {
    let mut out = vec![0; width(d + e)];
    for (a, &u) in terms(d).zip(f) {
        for (b, &v) in terms(e).zip(g) {
            let j = index(sum(a, b));
            out[j] = (out[j] + u * v) % p;
        }
    }
    out
}

fn fixture((family, d, p, mut seed): Fixture) -> Pair {
    let mut f = vec![0; width(d)];
    let mut g = f.clone();
    f[0] = 1;
    match family {
        "grid" => {
            f[index([0, 0, d])] = p - 1;
            g = vec![1];
            for k in 0..d {
                g = product(&g, k, &vec![1, 1, 1], 1, p);
            }
            g[index([0, 0, d])] = 0;
        }
        "lines" => {
            f[index([0, d, 0])] = 1;
            f[index([0, 0, d])] = 1;
            g = vec![1];
            let mut i = 0;
            for k in 0..d {
                while (1 + (0..d).fold(1, |a, _| a * i % p)) % p == 0 {
                    i += 1;
                }
                assert!(i < p);
                g = product(&g, k, &vec![0, 1, (p - i) % p], 1, p);
                i += 1;
            }
        }
        "dense" => {
            for c in f.iter_mut().chain(&mut g) {
                seed = 48271 * seed % 2147483647;
                *c = 1 + seed % (p - 1);
            }
        }
        _ => unreachable!(),
    }
    [f, g]
}

fn gradient(form: &Poly, d: usize, p: usize) -> [Poly; 3] {
    std::array::from_fn(|i| {
        let mut out = vec![0; width(d - 1)];
        for (mut e, &c) in terms(d).zip(form) {
            if e[i] > 0 {
                let v = c * e[i] % p;
                e[i] -= 1;
                out[index(e)] = v;
            }
        }
        out
    })
}

fn certify(pair: &Pair, d: usize, p: usize) -> bool {
    let [f, g] = pair.each_ref().map(|form| gradient(form, d, p));
    let partials = f.each_ref().map(|h| (d - 1, h));
    let smooth = eliminate(&partials, 3 * d - 5, p);
    let minors = [(0, 1), (0, 2), (1, 2)].map(|(i, j)| {
        let mut a = product(&f[i], d - 1, &g[j], d - 1, p);
        let b = product(&f[j], d - 1, &g[i], d - 1, p);
        for (x, y) in a.iter_mut().zip(b) {
            *x = (*x + p - y) % p;
        }
        a
    });
    let mut system = vec![(d, &pair[0]), (d, &pair[1])];
    system.extend(minors.iter().map(|m| (2 * d - 2, m)));
    let base = eliminate(&system, 4 * d - 4, p);
    let mut symmetries = 0;
    for perm in [[0, 2, 1], [1, 0, 2], [1, 2, 0], [2, 0, 1], [2, 1, 0]] {
        if pair
            .iter()
            .all(|h| terms(d).all(|e| h[index(e)] == h[index(perm.map(|j| e[j]))]))
        {
            symmetries += 1;
        }
    }
    eprintln!(
        "certificate smooth={}/{} base={}/{} symmetries={} smooth_rank_work={} base_rank_work={}",
        smooth.pivots.len(),
        width(3 * d - 5),
        base.pivots.len(),
        width(4 * d - 4),
        symmetries,
        smooth.work,
        base.work
    );
    smooth.pivots.len() == width(3 * d - 5) && base.pivots.len() == width(4 * d - 4)
}

#[derive(PartialEq, Debug, Default)]
struct Sites {
    base: BTreeSet<Exp>,
    singular: BTreeSet<([usize; 2], Exp)>,
}

fn evaluate(h: &Poly, d: usize, powers: &[Vec<usize>; 3], p: usize) -> usize {
    terms(d).zip(h).fold(0, |acc, ([x, y, z], &c)| {
        (acc + c * powers[0][x] * powers[1][y] * powers[2][z]) % p
    })
}

fn sites(pair: &Pair, d: usize, p: usize, [a, b]: [usize; 2], rebase: bool) -> Sites {
    let partials = pair.each_ref().map(|form| gradient(form, d, p));
    let mut sites = Sites::default();
    let points = (0..p)
        .flat_map(|y| (0..p).map(move |z| [1, y, z]))
        .chain((0..p).map(|z| [0, 1, z]))
        .chain([[0, 0, 1]]);
    for point @ [x, y, z] in points {
        let powers = [x, (y + a * x + b * z) % p, z].map(|c| {
            let mut out = vec![1];
            for i in 1..=d {
                out.push(out[i - 1] * c % p);
            }
            out
        });
        if pair.iter().all(|h| evaluate(h, d, &powers, p) == 0) {
            sites.base.insert(point);
        }
        let [f, g] = partials
            .each_ref()
            .map(|grad| grad.each_ref().map(|h| evaluate(h, d - 1, &powers, p)));
        for param @ [s, t] in (0..p).map(|t| [1, t]).chain([[0, 1]]) {
            let u = if rebase { (s + p - t) % p } else { s };
            // Euler's identity supplies the equation because p > d.
            if (0..3).all(|j| (u * f[j] + t * g[j]) % p == 0) {
                sites.singular.insert((param, point));
            }
        }
    }
    sites
}

fn study(case: Fixture) {
    let (family, d, p, seed) = case;
    let input = fixture(case);
    let id = format!("{family}-{d}-{p}-{seed}");
    eprintln!("input {id} {:?} {:?}", input[0], input[1]);
    if family == "dense" && !certify(&input, d, p) {
        eprintln!("excluded {id} inconclusive_certificate");
        return;
    }
    let reference = sites(&input, d, p, [0, 0], false);
    eprintln!("sites {id} {reference:?}");
    let mut baseline = Vec::new();
    for policy in ["given", "center", "rebase"] {
        let (pair, offset, setup) = transform(&input, d, p, policy);
        if policy != "given" {
            assert_eq!(
                sites(&pair, d, p, offset, policy == "rebase"),
                reference,
                "{id} {policy}"
            );
        }
        if family == "grid" && policy == "rebase" {
            let wrong = sites(&pair, d, p, offset, false);
            let witness = reference
                .singular
                .symmetric_difference(&wrong.singular)
                .next()
                .expect("planted mismatch escaped");
            eprintln!("rejected {id} {witness:?}");
        }
        eprintln!(
            "frame {id} {policy} {offset:?} failed_selection={}",
            policy == "center" && setup.inv == 0
        );
        println!("{id},{policy},setup,{setup},0,0,0,0,0");
        for n in 0..=2 * d - 2 {
            let result = if n < d {
                Rank::default()
            } else {
                eliminate(&[(d, &pair[0]), (d, &pair[1])], n, p)
            };
            let dimension = width(n) - result.pivots.len();
            assert_eq!(
                dimension,
                if n < d {
                    width(n)
                } else {
                    width(n) - 2 * width(n - d)
                },
                "{id} {policy} degree {n}"
            );
            if policy == "given" {
                baseline.push(result.pivots.clone());
            }
            let changed = usize::from(result.pivots != baseline[n]);
            if policy == "rebase" {
                assert_eq!(changed, 0);
            }
            if family == "grid" && n >= d {
                let k = n - d;
                if policy == "given" {
                    assert_eq!(result.first, (k + 1) * (k + 2) * (k + 3) * (k + 4) / 24);
                }
                if policy == "center" {
                    assert_eq!(result.hits, 0);
                    assert_eq!(changed, 1);
                }
            }
            println!(
                "{id},{policy},{n},{},{},{},{},{dimension},{changed}",
                result.work, result.hits, result.first, result.slots
            );
        }
    }
}

fn main() {
    let cases = match std::env::args().nth(1).as_deref() {
        Some("development") => DEV,
        Some("holdout") => HOLDOUT,
        _ => panic!("expected development or holdout"),
    };
    println!("case,policy,degree,add,mul,inv,tests,hits,first_block,rank_slots,dimension,changed");
    for &case in cases {
        study(case);
    }
    if let Ok(status) = std::fs::read_to_string("/proc/self/status") {
        if let Some(line) = status.lines().find(|l| l.starts_with("VmHWM:")) {
            eprintln!("{line}");
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn quadratic_translation_round_trip() {
        let mut f = vec![0, 0, 0, 1, 0, 0];
        let mut work = Work::default();
        shift(&mut f, 2, 0, 2, 7, &mut work);
        assert_eq!(f, [4, 4, 0, 1, 0, 0]);
        shift(&mut f, 2, 0, 5, 7, &mut work);
        assert_eq!(f, [0, 0, 0, 1, 0, 0]);
        assert_eq!(work.add, 8);
        assert_eq!(work.mul, 8);
    }
    #[test]
    fn attempted_centering_charges_failure() {
        let input = [vec![1, 1, 0], vec![0, 0, 1]];
        let (pair, offset, work) = transform(&input, 1, 7, "center");
        assert_eq!(pair, input);
        assert_eq!(offset, [0, 0]);
        assert_eq!(
            work,
            Work {
                mul: 1,
                tests: 1,
                ..Work::default()
            }
        );
    }
    #[test]
    fn occupied_pivot_charges_inclusive_suffix() {
        let a = vec![1, 0, 0];
        let b = vec![1, 1, 0];
        let rank = eliminate(&[(1, &a), (1, &b)], 1, 5);
        assert_eq!(rank.pivots, [0, 1]);
        assert_eq!(
            rank.work,
            Work {
                add: 3,
                mul: 8,
                inv: 2,
                tests: 6
            }
        );
    }
}
