// Independent dense replay of the sorted sparse implementation.
// Each nonzero row is defined only up to a scalar in this checker.
use std::collections::{BTreeMap, BTreeSet};
type E = [usize; 3];
type Form = BTreeMap<E, usize>;
type Pair = [Form; 2];
fn basis(n: usize) -> Vec<E> {
    let mut b = vec![];
    for x in (0..=n).rev() {
        for y in (0..=n - x).rev() {
            b.push([x, y, n - x - y]);
        }
    }
    b
}
fn choose(n: usize, k: usize) -> usize {
    (1..=k).fold(1, |a, i| a * (n + 1 - i) / i)
}
fn pow(x: usize, n: usize, p: usize) -> usize {
    (0..n).fold(1, |a, _| a * x % p)
}
fn get(f: &Form, e: E) -> usize {
    *f.get(&e).unwrap_or(&0)
}
fn put(f: &mut Form, e: E, x: usize, p: usize) {
    let v = (get(f, e) + x) % p;
    if v == 0 {
        f.remove(&e);
    } else {
        f.insert(e, v);
    }
}
fn combine(f: &Form, g: &Form, r: usize, p: usize) -> Form {
    let mut a = f.clone();
    for (&e, &x) in g {
        put(&mut a, e, x * r, p);
    }
    a
}
fn multinomial([x, y, z]: E) -> usize {
    choose(x + y + z, x) * choose(y + z, y)
}
fn source(d: usize, p: usize, grid: bool) -> Pair {
    let mut a = Form::from([([d, 0, 0], 1), ([0, 0, d], p - 1)]);
    let mut g: Form = basis(d)
        .into_iter()
        .map(|e| (e, multinomial(e) % p))
        .collect();
    if grid {
        put(&mut g, [0, 0, d], p - 1, p);
    } else {
        put(&mut a, [1, 0, d - 1], p - 1, p);
        for e in [[1, 0, d - 1], [0, 1, d - 1], [0, 0, d]] {
            put(&mut g, e, p - 1, p);
        }
        put(&mut g, [0, 0, d], p - 2, p);
    }
    [a, g]
}
fn lines(d: usize, p: usize) -> Result<Pair, usize> {
    let roots: Vec<_> = (0..p).filter(|&r| pow(r, d, p) != p - 1).take(d).collect();
    if roots.len() < d {
        return Err(roots.len());
    }
    let mut g = Form::new();
    // Elementary symmetric coefficients by subsets, d <= 11.
    for mask in 0usize..(1 << d) {
        let z = mask.count_ones() as usize;
        let mut v = 1;
        for (i, &r) in roots.iter().enumerate() {
            if mask >> i & 1 == 1 {
                v = v * (p - r) % p;
            }
        }
        put(&mut g, [0, d - z, z], v, p);
    }
    Ok([
        Form::from([([d, 0, 0], 1), ([0, d, 0], 1), ([0, 0, d], 1)]),
        g,
    ])
}
fn series(d: usize, p: usize) -> Vec<usize> {
    // Expand 2 + 4 sum B^i in t=y+z before splitting the powers of t.
    let mut s = vec![0; d - 1];
    s[0] = 2;
    let mut power = vec![0; d - 1];
    power[0] = 1;
    for _ in 1..=d - 2 {
        let last = power;
        power = vec![0; d - 1];
        for i in 1..=d - 2 {
            for j in 1..=i {
                power[i] = (power[i] + last[i - j] * choose(d, j)) % p;
            }
            s[i] = (s[i] + 4 * power[i]) % p;
        }
    }
    basis(d - 2)
        .into_iter()
        .map(|[_, y, z]| s[y + z] * choose(y + z, y) % p)
        .collect()
}
fn translate(f: &Form, [a, b]: [usize; 2], p: usize) -> Form {
    let mut out = Form::new();
    for (&[x, y, z], &v) in f {
        for e @ [i, j, k] in basis(y) {
            let c = v * multinomial(e) * pow(p - a, i, p) * pow(p - b, k, p);
            put(&mut out, [x + i, j, z + k], c, p);
        }
    }
    out
}

// Field counters followed by comparisons, probes, shifts, writes, insertions,
// deletions, hits by block, visits by block, row/live peaks, table and setup.
const COLS:&str="add,mul,inv,tests,keys,probes,shifts,writes,inserted,deleted,hits1,hits2,visits1,visits2,current,live,table,dense";
type Work = [usize; 18];
fn prepare(pair: &Pair, d: usize, p: usize, arm: &str) -> (Pair, [usize; 2], Work) {
    let mut result = pair.clone();
    let mut w = [0; 18];
    let mut shift = [0, 0];
    let size = choose(d + 2, 2);
    w[17] = 4 * size;
    if arm == "rebase" {
        result[1] = combine(&pair[1], &pair[0], 1, p);
        w[0] = 2 * size;
        w[3] = size;
    } else if arm == "center" {
        let q = d * get(&pair[1], [0, d, 0]) % p;
        w[1] = 1;
        w[3] = 1;
        if q != 0 {
            shift = [[1, d - 1, 0], [0, d - 1, 1]].map(|e| get(&pair[1], e) * pow(q, p - 2, p) % p);
            result = pair.each_ref().map(|f| translate(f, shift, p));
            let t = 8 * choose(d + 2, 3);
            w[..4].copy_from_slice(&[t + 2, t + 3, 1, 1 + 2 * size]);
            w[17] += size;
        }
    }
    w[3] += 2 * size;
    w[7] = result[0].len() + result[1].len();
    w[15] = w[7];
    (result, shift, w)
}
fn count(row: &[usize]) -> usize {
    row.iter().filter(|&&x| x != 0).count()
}
fn eliminate(forms: &Pair, d: usize, n: usize, p: usize) -> (Work, Vec<(usize, usize)>) {
    let mut w = [0; 18];
    let mut live = forms[0].len() + forms[1].len();
    w[15] = live;
    if n < d {
        return (w, vec![]);
    }
    let order = basis(n);
    let indices: BTreeMap<_, _> = order
        .iter()
        .copied()
        .enumerate()
        .map(|(j, e)| (e, j))
        .collect();
    w[16] = order.len();
    let mut copies = 0usize;
    let mut piv: BTreeMap<usize, (usize, Vec<usize>)> = BTreeMap::new();
    for (block, f) in forms.iter().enumerate() {
        for [x, y, z] in basis(n - d) {
            let mut r = vec![0; order.len()];
            for (&[a, b, c], &v) in f {
                r[indices[&[x + a, y + b, z + c]]] = v;
            }
            w[6] += f.len();
            w[7] += f.len();
            for col in 0..order.len() {
                if r[col] == 0 {
                    continue;
                }
                let len = count(&r);
                w[14] = w[14].max(len);
                w[15] = w[15].max(live + len);
                w[5] += 1;
                if let Some((source, u)) = piv.get(&col) {
                    let m = count(u);
                    w[10 + source] += 1;
                    w[12 + source] += m;
                    w[0] += m;
                    w[1] += m;
                    w[3] += m;
                    // A two-way merge compares each union key through the
                    // smaller last key, then copies the remaining tail.
                    let tail = |x: &[usize]| x.iter().rposition(|&v| v != 0).unwrap();
                    let stop = tail(&r).min(tail(u));
                    let pivot = r[col];
                    for j in 0..order.len() {
                        let old = r[j];
                        copies += usize::from(old != 0 && u[j] == 0);
                        w[4] += usize::from(j <= stop && (old != 0 || u[j] != 0));
                        r[j] = (old * u[col] + p - pivot * u[j] % p) % p;
                        w[8] += usize::from(old == 0 && r[j] != 0);
                        w[9] += usize::from(old != 0 && r[j] == 0);
                    }
                    let out = count(&r);
                    w[7] += out;
                    w[15] = w[15].max(live + len + out);
                } else {
                    w[1] += len;
                    w[2] += 1;
                    w[7] += len;
                    w[3] += len;
                    w[4] += len;
                    live += len;
                    piv.insert(col, (block, r));
                    break;
                }
            }
        }
    }
    assert_eq!(piv.len(), 2 * choose(n - d + 2, 2));
    // Accounting checks independent of the producer and CSV formatting.
    let normalized: usize = piv.values().map(|(_, row)| count(row)).sum();
    let visits = w[12] + w[13];
    assert_eq!(w[0], visits);
    assert_eq!(w[1], visits + normalized);
    assert_eq!(w[6] + w[8], normalized + w[9]);
    assert_eq!(w[7] + w[9], w[6] + normalized + visits + copies);
    assert!(w[15] >= live);
    (
        w,
        piv.into_iter().map(|(j, (_, r))| (j, count(&r))).collect(),
    )
}

fn normalize<const N: usize>(x: [usize; N], p: usize) -> [usize; N] {
    let a = *x.iter().find(|&&v| v != 0).unwrap();
    x.map(|v| v * pow(a, p - 2, p) % p)
}
fn jet(f: &Form, x: E, p: usize) -> [usize; 4] {
    let mut values = [0; 4];
    for (&e, &v) in f {
        for (j, val) in values.iter_mut().enumerate() {
            let mut h = e;
            let mut term = v;
            if j != 0 {
                if h[j - 1] == 0 {
                    continue;
                }
                term *= h[j - 1];
                h[j - 1] -= 1;
            }
            for i in 0..3 {
                term = term * pow(x[i], h[i], p) % p;
            }
            *val = (*val + term) % p;
        }
    }
    values
}
type Witness = ([usize; 2], E);
#[derive(Debug, Default, PartialEq)]
struct Sites {
    base: BTreeSet<E>,
    singular: BTreeSet<Witness>,
}
fn audit(pair: &Pair, p: usize, [a, b]: [usize; 2], family: &str, rebase: bool) -> Sites {
    // Enumerate in the *new* frame and transport the results back.
    let mut result = Sites::default();
    for i in 1..p * p * p {
        let point @ [x, y, z] = [i / (p * p), i / p % p, i % p];
        if point.iter().find(|&&v| v != 0) != Some(&1) {
            continue;
        }
        let old = normalize([x, (y + 2 * p - a * x % p - b * z % p) % p, z], p);
        let [f, g] = pair.each_ref().map(|h| jet(h, point, p));
        if f[0] == 0 && g[0] == 0 {
            result.base.insert(old);
        }
        for [s, t] in (0..p).map(|s| [s, 1]).chain([[1, 0]]) {
            if !(0..4).all(|j| (s * f[j] + t * g[j]) % p == 0) {
                continue;
            }
            let mut u = if rebase { (s + t) % p } else { s };
            let mut v = t;
            if family == "reversed" {
                std::mem::swap(&mut u, &mut v);
            }
            if family == "mixed" || family == "reversed" {
                v = (v + p - u * ((p + 1) / 2) % p) % p;
            }
            result.singular.insert((normalize([u, v], p), old));
        }
    }
    result
}

fn list(w: &Work) -> String {
    w.iter().map(usize::to_string).collect::<Vec<_>>().join(",")
}
fn record(lines: &mut std::str::Lines, expected: String) {
    let actual = lines.next();
    if actual != Some(expected.as_str()) {
        eprintln!("expected={expected}");
        eprintln!("observed={}", actual.unwrap_or("<missing>"));
        panic!("record differs");
    }
}
struct Review<'a> {
    rows: std::str::Lines<'a>,
    log: std::str::Lines<'a>,
}
impl Review<'_> {
    fn case(&mut self, id: &str, d: usize, p: usize, pair: Pair, original: &Sites) {
        let case = format!("{id}-{d}-{p}");
        let input = pair
            .each_ref()
            .map(|f| basis(d).into_iter().map(|e| get(f, e)).collect::<Vec<_>>());
        record(&mut self.log, format!("input {case} {input:?}"));
        let q = series(d, p);
        if id == "mixed" {
            record(&mut self.log, format!("quotient {case} {q:?}"));
        }
        let mut reference = vec![];
        for arm in ["given", "center", "rebase"] {
            let (forms, shift, mut sum) = prepare(&pair, d, p, arm);
            let label = format!("{case},{arm}");
            record(&mut self.rows, format!("{label},setup,{},0,", list(&sum)));
            let check = audit(&forms, p, shift, id, arm == "rebase");
            assert_eq!(original, &check);
            record(
                &mut self.log,
                format!("frame {case} {arm} {shift:?} {check:?}"),
            );
            if arm == "rebase" && id == "grid" {
                let bad = audit(&forms, p, shift, id, false);
                let pt = check
                    .singular
                    .symmetric_difference(&bad.singular)
                    .next()
                    .unwrap();
                record(&mut self.log, format!("rejected {case} {pt:?}"));
            }
            let mut changes = 0;
            for n in 0..=2 * d - 2 {
                let (work, piv) = eliminate(&forms, d, n, p);
                let pattern = piv
                    .iter()
                    .map(|(j, r)| format!("{j}:{r}"))
                    .collect::<Vec<_>>()
                    .join("|");
                let dim = choose(n + 2, 2) - piv.len();
                record(
                    &mut self.rows,
                    format!("{label},{n},{},{dim},{pattern}", list(&work)),
                );
                let cols = piv.iter().map(|&(j, _)| j).collect::<Vec<_>>();
                if arm == "given" {
                    reference.push(cols)
                } else {
                    changes += usize::from(cols != reference[n]);
                }
                if n >= d && id == "mixed" && arm == "given" {
                    let k = n - d;
                    let hits: usize = basis(d - 2)
                        .iter()
                        .zip(&q)
                        .filter_map(|(&[_, y, z], &v)| {
                            if v != 0 && y + z <= k {
                                Some(choose(k - y - z + 2, 2))
                            } else {
                                None
                            }
                        })
                        .sum();
                    assert_eq!(work[10], hits);
                    assert_eq!(work[12], hits * forms[0].len());
                    if q.iter().all(|&a| a != 0) {
                        assert_eq!(hits, choose(k + 4, 4));
                    }
                }
                for j in 0..18 {
                    if j < 14 {
                        sum[j] += work[j]
                    } else {
                        sum[j] = sum[j].max(work[j]);
                    }
                }
            }
            let cost: usize = sum[..3].iter().sum();
            if arm == "rebase" {
                assert_eq!(changes, 0);
            }
            let b = choose(d, 2);
            if id == "mixed" && arm == "given" {
                assert!(sum[15] >= b * (b + 1));
            }
            if id == "mixed" && arm == "center" {
                assert_eq!(sum[15], 7 * (b + 1));
                assert_eq!(&sum[10..14], &[0; 4]);
                assert_eq!(cost, 16 * choose(d + 2, 3) + 6 + 9 * choose(d + 1, 3));
            }
            println!("{label},{},{cost},{changes}", list(&sum));
        }
    }
    fn group(&mut self, d: usize, p: usize) {
        let mut ok = true;
        for c in [1, 2] {
            let r = (p - d * c % p) * pow(d - 1, p - 2, p) % p;
            let root = (pow(r, d, p) == (r + c) % p && d * pow(r, d - 1, p) % p == 1).then_some(r);
            // h''(r) != 0 at a multiple root, so the gcd has degree one.
            record(
                &mut self.log,
                format!("gcd {d} {p} {c} {} {root:?}", usize::from(root.is_some())),
            );
            ok &= root.is_none();
        }
        if ok {
            let a = source(d, p, false);
            let org = audit(&a, p, [0, 0], "unmixed", false);
            let f = combine(&a[0], &a[1], (p - 1) / 2, p);
            let g = a[1].clone();
            self.case("mixed", d, p, [f.clone(), g.clone()], &org);
            self.case("unmixed", d, p, a, &org);
            self.case("reversed", d, p, [g, f], &org);
        }
        match lines(d, p) {
            Ok(pair) => {
                let org = audit(&pair, p, [0, 0], "lines", false);
                self.case("lines", d, p, pair, &org);
            }
            Err(k) => record(&mut self.log, format!("short {d} {p} {k}")),
        }
    }
}
fn main() {
    let mut args = std::env::args().skip(1);
    let cohort = args.next().expect("cohort");
    let rows = std::fs::read_to_string(args.next().expect("ledger")).unwrap();
    let log = std::fs::read_to_string(args.next().expect("diagnostic log")).unwrap();
    assert!(args.next().is_none());
    let mut r = Review {
        rows: rows.lines(),
        log: log.lines(),
    };
    record(
        &mut r.rows,
        format!("case,policy,degree,{COLS},dimension,pivots"),
    );
    println!("case,policy,{COLS},total,changed_degrees");
    match cohort.as_str() {
        "development" => {
            for (d, p) in [(3, 5), (4, 17), (5, 19), (7, 23), (8, 29)] {
                r.group(d, p);
            }
            for (d, p) in [(3, 7), (6, 13)] {
                let pair = source(d, p, true);
                let org = audit(&pair, p, [0, 0], "grid", false);
                r.case("grid", d, p, pair, &org);
            }
        }
        "holdout" => {
            for (d, p) in [(4, 23), (6, 29), (7, 31), (9, 37), (11, 41)] {
                r.group(d, p);
            }
        }
        _ => panic!("unknown cohort"),
    }
    if let Some(line) = r.log.next() {
        let fields = line.split_whitespace().collect::<Vec<_>>();
        assert_eq!(fields.len(), 3);
        assert_eq!(fields[0], "VmHWM:");
        assert_eq!(fields[2], "kB");
        assert!(fields[1].parse::<usize>().unwrap() > 0);
    }
    assert_eq!(r.log.next(), None);
    assert_eq!(r.rows.next(), None);
}
#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn unnormalized_replay() {
        let f = Form::from([([1, 0, 0], 2), ([0, 0, 1], 1)]);
        let g = Form::from([([1, 0, 0], 3), ([0, 1, 0], 1)]);
        let (w, cols) = eliminate(&[f, g], 1, 1, 5);
        assert_eq!(cols, [(0, 2), (1, 2)]);
        assert_eq!(w, [2, 6, 2, 6, 6, 3, 4, 10, 1, 1, 1, 0, 2, 0, 2, 10, 3, 0]);
    }
    #[test]
    #[should_panic(expected = "record differs")]
    fn reject_changed_entry() {
        record(&mut "1,0".lines(), "1,1".to_string());
    }
    #[test]
    #[should_panic(expected = "record differs")]
    fn reject_missing_row() {
        record(&mut "".lines(), "missing".to_string());
    }
}

#[cfg(test)]
mod support_tests {
    use super::*;
    #[test]
    fn nonpivot_copies_and_insertions_are_separate() {
        // Cancel X² and Y², preserve XY and YZ and insert Z².
        let f = Form::from([([2, 0, 0], 1), ([0, 2, 0], 1), ([0, 0, 2], 1)]);
        let g = Form::from([
            ([2, 0, 0], 1),
            ([1, 1, 0], 1),
            ([0, 2, 0], 1),
            ([0, 1, 1], 1),
        ]);
        let (w, _) = eliminate(&[f, g], 2, 2, 5);
        let copies = w[7] + w[9] - w[6] - w[1];
        assert_eq!((copies, w[8], w[9]), (2, 1, 2));
    }
}
