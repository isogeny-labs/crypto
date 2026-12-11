// Standalone producer. Arithmetic is bounded by the frozen primes and degrees.
use std::collections::BTreeSet;
use std::fmt;
type Poly = Vec<usize>;
type Exp = [usize; 3];
type Pair = [Poly; 2];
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

fn sites(pair: &Pair, d: usize, p: usize, [a, b]: [usize; 2], kind: &str, rebase: bool) -> Sites {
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
            let (s, t) = match kind {
                "mixed" => (s, (t + s * inverse(2, p)) % p),
                "reversed" => ((t + s * inverse(2, p)) % p, s),
                _ => (s, t),
            };
            let u = if rebase { (s + p - t) % p } else { s };
            // Euler's identity supplies the equation because p > d.
            if (0..3).all(|j| (u * f[j] + t * g[j]) % p == 0) {
                sites.singular.insert((param, point));
            }
        }
    }
    sites
}

// The binary shifts and ambient point enumerator above adapt #7831.
// The rank loop below never constructs a dense Macaulay row.
type Sparse = Vec<(Exp, usize)>;
type Row = Vec<(usize, usize)>;

#[derive(Default, Debug)]
struct Ledger {
    field: Work,
    keys: usize,
    probes: usize,
    shifts: usize,
    writes: usize,
    inserted: usize,
    deleted: usize,
    hits: [usize; 2],
    visits: [usize; 2],
    current: usize,
    live: usize,
    table: usize,
    dense: usize,
}
impl Ledger {
    fn print(&self, id: &str, policy: &str, stage: &str, dim: usize, pivots: &[(usize, usize)]) {
        let pattern = pivots
            .iter()
            .map(|(j, r)| format!("{j}:{r}"))
            .collect::<Vec<_>>()
            .join("|");
        println!(
            "{id},{policy},{stage},{},{},{},{},{},{},{},{},{},{},{},{},{},{},{},{dim},{pattern}",
            self.field,
            self.keys,
            self.probes,
            self.shifts,
            self.writes,
            self.inserted,
            self.deleted,
            self.hits[0],
            self.hits[1],
            self.visits[0],
            self.visits[1],
            self.current,
            self.live,
            self.table,
            self.dense
        );
    }
    fn cost(&self) -> usize {
        self.field.add + self.field.mul + self.field.inv
    }
}

fn merge(row: &Row, pivot: &Row, p: usize, w: &mut Ledger) -> Row {
    use std::cmp::Ordering::*;
    let mut out = Vec::with_capacity(row.len() + pivot.len());
    let (mut i, mut j) = (0, 0);
    while i < row.len() || j < pivot.len() {
        let order = if i == row.len() {
            Greater
        } else if j == pivot.len() {
            Less
        } else {
            w.keys += 1;
            row[i].0.cmp(&pivot[j].0)
        };
        if order == Less {
            out.push(row[i]);
            i += 1;
        } else {
            let (col, v) = pivot[j];
            j += 1;
            let before = if order == Equal {
                i += 1;
                row[i - 1].1
            } else {
                0
            };
            let after = (before + p - row[0].1 * v % p) % p;
            w.field.mul += 1;
            w.field.add += 1;
            w.field.tests += 1;
            if after == 0 {
                w.deleted += 1
            } else {
                if order == Greater {
                    w.inserted += 1
                }
                out.push((col, after));
            }
        }
    }
    w.writes += out.len();
    out
}

fn eliminate(pair: &[Sparse; 2], d: usize, n: usize, p: usize) -> (Ledger, Vec<(usize, usize)>) {
    let forms = pair[0].len() + pair[1].len();
    let mut w = Ledger {
        live: forms,
        ..Ledger::default()
    };
    if n < d {
        return (w, vec![]);
    }
    w.table = width(n);
    let mut table: Vec<Option<(usize, Row)>> = vec![None; w.table];
    let mut stored = forms;
    for (block, f) in pair.iter().enumerate() {
        for m in terms(n - d) {
            let mut row: Row = f.iter().map(|&(e, v)| (index(sum(e, m)), v)).collect();
            w.shifts += row.len();
            w.writes += row.len();
            loop {
                w.live = w.live.max(stored + row.len());
                w.current = w.current.max(row.len());
                let &(j, c) = row.first().expect("dependent row");
                w.probes += 1;
                if let Some((source, pivot)) = &table[j] {
                    w.hits[*source] += 1;
                    w.visits[*source] += pivot.len();
                    let out = merge(&row, pivot, p, &mut w);
                    w.live = w.live.max(stored + row.len() + out.len());
                    row = out;
                } else {
                    let r = inverse(c, p);
                    w.field.inv += 1;
                    for (_, v) in &mut row {
                        *v = *v * r % p;
                    }
                    w.field.mul += row.len();
                    w.writes += row.len();
                    stored += row.len();
                    table[j] = Some((block, row));
                    break;
                }
            }
        }
    }
    let mut pivots = vec![];
    for (j, slot) in table.iter().enumerate() {
        if let Some((_, r)) = slot {
            assert_eq!(r[0], (j, 1));
            assert!(r.windows(2).all(|a| a[0].0 < a[1].0));
            assert!(r[1..].iter().all(|&(_, v)| v != 0));
            w.keys += r.len();
            w.field.tests += r.len();
            pivots.push((j, r.len()));
        }
    }
    (w, pivots)
}

// Euclidean computation, ascending coefficients. Return degree of gcd.
fn gcd_degree(c: usize, d: usize, p: usize) -> usize {
    let mut f = vec![0; d + 1];
    f[0] = p - c;
    f[1] = p - 1;
    f[d] = 1;
    let mut g = vec![0; d];
    g[0] = p - 1;
    g[d - 1] = d;
    while !g.is_empty() {
        let r = inverse(*g.last().unwrap(), p);
        while f.len() >= g.len() {
            let a = f.last().unwrap() * r % p;
            let offset = f.len() - g.len();
            for (j, v) in g.iter().enumerate() {
                f[offset + j] = (f[offset + j] + p - a * v % p) % p
            }
            while f.last() == Some(&0) {
                f.pop();
            }
        }
        std::mem::swap(&mut f, &mut g);
    }
    f.len() - 1
}

// All quotient entries through degree d-2 by triangular division.
fn quotient([f, g]: &Pair, d: usize, p: usize) -> Poly {
    let mut q = vec![0; width(d - 2)];
    for e @ [_, y, z] in terms(d - 2) {
        let mut v = g[index(e)];
        for u @ [_, b, c] in terms(d - 2).skip(1) {
            if b <= y && c <= z {
                v = (v + p - f[index(u)] * q[index([0, y - b, z - c])] % p) % p;
            }
        }
        q[index(e)] = v * inverse(f[0], p) % p;
    }
    q
}

fn study(kind: &str, input: Pair, d: usize, p: usize, expected: &Sites) {
    let id = format!("{kind}-{d}-{p}");
    eprintln!("input {id} {input:?}");
    let q = if kind == "mixed" {
        let a = quotient(&input, d, p);
        eprintln!("quotient {id} {a:?}");
        a
    } else {
        vec![]
    };
    let mut reference = vec![];
    for policy in ["given", "center", "rebase"] {
        let (pair, offset, field) = transform(&input, d, p, policy);
        let mut setup = Ledger {
            field,
            ..Ledger::default()
        };
        setup.dense = (4 + usize::from(policy == "center" && setup.field.inv == 1)) * width(d);
        let sparse = pair.each_ref().map(|f| {
            terms(d)
                .zip(f.iter().copied())
                .filter(|&(_, x)| x != 0)
                .collect::<Sparse>()
        });
        setup.field.tests += 2 * width(d);
        setup.live = sparse[0].len() + sparse[1].len();
        setup.writes = setup.live;
        setup.print(&id, policy, "setup", 0, &[]);
        let actual = sites(&pair, d, p, offset, kind, policy == "rebase");
        assert_eq!(expected, &actual, "{id} {policy}");
        eprintln!("frame {id} {policy} {offset:?} {actual:?}");
        if kind == "grid" && policy == "rebase" {
            let wrong = sites(&pair, d, p, offset, kind, false);
            let witness = expected
                .singular
                .symmetric_difference(&wrong.singular)
                .next()
                .unwrap();
            eprintln!("rejected {id} {witness:?}");
        }
        let mut cost = setup.cost();
        for n in 0..=2 * d - 2 {
            let (w, pivots) = eliminate(&sparse, d, n, p);
            let b = if n < d { 0 } else { width(n - d) };
            assert_eq!(pivots.len(), 2 * b);
            let cols: Vec<_> = pivots.iter().map(|&(j, _)| j).collect();
            if policy == "given" {
                reference.push(cols)
            } else if policy == "rebase" {
                assert_eq!(reference[n], cols)
            }
            if kind == "mixed" && n >= d {
                if policy == "given" {
                    let k = n - d;
                    let hits: usize = (0..=k)
                        .map(|a| (k - a + 1) * q[..width(a)].iter().filter(|&&v| v != 0).count())
                        .sum();
                    assert_eq!(w.hits[0], hits);
                    assert_eq!(w.visits[0], hits * sparse[0].len());
                    assert!(pivots[..b].iter().all(|&(_, l)| l == sparse[0].len()));
                }
                if policy == "center" {
                    assert_eq!(w.hits, [0; 2]);
                }
            }
            cost += w.cost();
            w.print(&id, policy, &n.to_string(), width(n) - 2 * b, &pivots);
        }
        if kind == "mixed" && policy == "center" {
            assert_eq!(
                cost,
                16 * ((d + 2) * (d + 1) * d / 6) + 6 + 9 * ((d + 1) * d * (d - 1) / 6)
            );
        }
    }
}

fn unit(d: usize, p: usize, replica: bool) {
    let mut a = vec![0; width(d)];
    a[0] = 1;
    a[width(d) - 1] = p - 1;
    let mut g = vec![1];
    for k in 0..d {
        g = product(&g, k, &vec![1, 1, 1], 1, p);
    }
    g[width(d) - 1] = 0;
    if replica {
        let pair = [a, g];
        let expected = sites(&pair, d, p, [0, 0], "grid", false);
        study("grid", pair, d, p, &expected);
        return;
    }
    a[index([1, 0, d - 1])] = p - 1;
    // Start with U^d-Z^d, then subtract U Z^(d-1) and Z^d.
    for j in [[1, 0, d - 1], [0, 1, d - 1], [0, 0, d], [0, 0, d]] {
        g[index(j)] = (g[index(j)] + p - 1) % p;
    }
    let mut admitted = true;
    for c in 1..=2 {
        let deg = gcd_degree(c, d, p);
        let root = if deg == 0 {
            None
        } else {
            admitted = false;
            Some((p - d * c % p) * inverse(d - 1, p) % p)
        };
        eprintln!("gcd {d} {p} {c} {deg} {root:?}");
    }
    if admitted {
        let f: Poly = a
            .iter()
            .zip(&g)
            .map(|(&v, &u)| (v + p - u * inverse(2, p) % p) % p)
            .collect();
        let base = [a, g.clone()];
        let expected = sites(&base, d, p, [0, 0], "unmixed", false);
        study("mixed", [f.clone(), g.clone()], d, p, &expected);
        study("unmixed", base, d, p, &expected);
        study("reversed", [g, f], d, p, &expected);
    }
    let mut lines = vec![1];
    let mut k = 0;
    for i in 0..p {
        if (0..d).fold(1, |v, _| v * i % p) == p - 1 {
            continue;
        }
        lines = product(&lines, k, &vec![0, 1, (p - i) % p], 1, p);
        k += 1;
        if k == d {
            break;
        }
    }
    if k < d {
        eprintln!("short {d} {p} {k}");
        return;
    }
    let mut fermat = vec![0; width(d)];
    for j in [0, index([0, d, 0]), width(d) - 1] {
        fermat[j] = 1
    }
    let pair = [fermat, lines];
    let expected = sites(&pair, d, p, [0, 0], "lines", false);
    study("lines", pair, d, p, &expected);
}

fn main() {
    let cohort = std::env::args().nth(1).expect("development or holdout");
    println!("case,policy,degree,add,mul,inv,tests,keys,probes,shifts,writes,inserted,deleted,hits1,hits2,visits1,visits2,current,live,table,dense,dimension,pivots");
    let cases = match cohort.as_str() {
        "development" => [(3, 5), (4, 17), (5, 19), (7, 23), (8, 29)],
        "holdout" => [(4, 23), (6, 29), (7, 31), (9, 37), (11, 41)],
        _ => panic!("unknown cohort"),
    };
    for (d, p) in cases {
        unit(d, p, false)
    }
    if cohort == "development" {
        unit(3, 7, true);
        unit(6, 13, true);
    }
    if let Ok(s) = std::fs::read_to_string("/proc/self/status") {
        if let Some(line) = s.lines().find(|s| s.starts_with("VmHWM:")) {
            eprintln!("{line}")
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn merge_copies_inserts_and_deletes() {
        let mut w = Ledger::default();
        let r = merge(
            &vec![(0, 2), (1, 4), (3, 1)],
            &vec![(0, 1), (2, 4), (3, 3), (4, 2)],
            5,
            &mut w,
        );
        assert_eq!(r, [(1, 4), (2, 2), (4, 1)]);
        assert_eq!((w.keys, w.inserted, w.deleted, w.writes), (4, 2, 2, 3));
        assert_eq!((w.field.add, w.field.mul, w.field.tests), (4, 4, 4));
    }
    #[test]
    fn pivot_support_and_overlap_storage() {
        let f = vec![([1, 0, 0], 2), ([0, 0, 1], 1)];
        let g = vec![([1, 0, 0], 3), ([0, 1, 0], 1)];
        let (w, pivots) = eliminate(&[f, g], 1, 1, 5);
        assert_eq!(pivots, [(0, 2), (1, 2)]);
        assert_eq!(w.hits, [1, 0]);
        assert_eq!(w.visits, [2, 0]);
        assert_eq!((w.live, w.current, w.writes), (10, 2, 10));
        assert_eq!(
            (w.field.add, w.field.mul, w.field.inv, w.field.tests),
            (2, 6, 2, 6)
        );
    }
    #[test]
    fn failed_selector_pays_before_conversion() {
        let input = [vec![1, 0, 0], vec![0, 0, 1]];
        let (pair, offset, w) = transform(&input, 1, 5, "center");
        assert_eq!(input, pair);
        assert_eq!(offset, [0, 0]);
        assert_eq!(w.to_string(), "0,1,0,1");
    }
}
