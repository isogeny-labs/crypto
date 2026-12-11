//! Enumerate dictionaries after necessary projection tests, then test exact words.
mod sieve;
mod words;
use std::collections::{BTreeSet, HashSet};
use std::fmt::Write;
use words::Words;
type V = [i32; 10];
fn add(a: V, b: V) -> V {
    std::array::from_fn(|i| a[i] + b[i])
}
fn neg(a: V) -> V {
    a.map(|x| -x)
}
fn h(v: V) -> i32 {
    let u = &v[..8];
    let a = u.iter().sum::<i32>();
    let b = u.iter().map(|x| x * x).sum::<i32>();
    let (r, j) = (v[8], v[9]);
    (2 * (a * a + b)
        + 6 * ((2 * a - u[0]) * r - (u[0] + u[6] + u[7]) * j)
        + 9 * (4 * r * r + 8 * j * j + 2 * r * j))
        / 9
}
fn file(s: &str) -> String {
    std::fs::read_to_string(format!(
        "../smoothness_k3_dictionary_20261211/records/{s}.tsv"
    ))
    .unwrap()
}
fn atoms(id: i32) -> Vec<V> {
    let mut a: Vec<V> = file("atoms")
        .lines()
        .map(|l| {
            l.split(',')
                .map(|f| f.parse().unwrap())
                .collect::<Vec<_>>()
                .try_into()
                .unwrap()
        })
        .collect();
    if id == 7 {
        let mut s = [0; 10];
        s[9] = 1;
        a.extend([s, neg(s)])
    }
    a
}
fn labels(id: i32) -> Vec<Vec<V>> {
    file(&format!("ties-{id}"))
        .lines()
        .skip(1)
        .map(|l| {
            l.split('\t')
                .last()
                .unwrap()
                .as_bytes()
                .chunks(10)
                .map(|c| std::array::from_fn(|i| (c[i] as char).to_digit(36).unwrap() as i32 - 18))
                .collect()
        })
        .collect()
}
fn pairs(a: &[V]) -> Vec<V> {
    let mut p = BTreeSet::new();
    for &x in a {
        for &y in a {
            let v = add(x, y);
            if v > [0; 10] {
                p.insert((h(v), v));
            }
        }
    }
    p.into_iter().map(|(_, v)| v).collect()
}

fn split(v: V, a: &[V]) -> (usize, usize) {
    for (i, &x) in a.iter().enumerate() {
        if let Some(j) = a.iter().position(|&y| y == add(v, neg(x))) {
            return (i, j);
        }
    }
    panic!("not a pair")
}
fn atom(i: usize) -> i32 {
    match i {
        272 => 1000,
        273 => -1000,
        _ => i as i32 + 1,
    }
}
fn csv(a: &[i32]) -> String {
    a.iter()
        .map(|x| x.to_string())
        .collect::<Vec<_>>()
        .join(",")
}
fn save(name: &str, data: String) {
    let dir = std::env::args().nth(1).expect("output directory");
    std::fs::write(format!("{dir}/{name}.tsv"), data).unwrap()
}

fn emit(id: i32, d: &[V], a: &[V], l: &[Vec<V>]) {
    let mut data = String::from("slot\theight\tpair\tlabel\n");
    for (i, &x) in d.iter().enumerate() {
        let (u, v) = split(x, a);
        writeln!(
            data,
            "{}\t{}\t{},{}\t{}",
            1001 + i,
            h(x),
            atom(u),
            atom(v),
            csv(&x)
        )
        .unwrap();
    }
    save(&format!("gens-{id}"), data);
    let mut out = String::from("s\tx\ty\theight\ttie\tword\n");
    let mut hist = [0; 5];
    let mut repeats = 0;
    let mut mixed = 0;
    if !l.is_empty() {
        let words = Words::new(a, d.len());
        let input = file(&format!("ties-{id}"));
        for (r, line) in l.iter().zip(input.lines().skip(1)) {
            let (c, v, mut u) = words.hits(d, r).unwrap();
            let tie = r.iter().position(|&x| x == v).unwrap();
            let mut letters = vec![];
            for (i, e) in c.iter().enumerate() {
                for _ in 0..e.abs() {
                    letters.push((1001 + i as i32) * e.signum())
                }
            }
            let fields = line.split('\t').collect::<Vec<_>>();
            let mult = if fields[2] == "0" { 1 } else { 2 };
            hist[letters.len()] += mult;
            if c.iter().any(|x| x.abs() > 1) {
                repeats += mult
            }
            if c.iter().filter(|&&x| x != 0).count() > 1 {
                mixed += mult
            }
            for j in (0..4 - letters.len()).rev() {
                if u == [0; 10] {
                    break;
                }
                let i = a
                    .iter()
                    .position(|&x| words.balls[j].contains(&add(u, neg(x))))
                    .unwrap();
                letters.push(atom(i));
                u = add(u, neg(a[i]));
            }
            assert_eq!(u, [0; 10]);
            writeln!(out, "{}\t{tie}\t{}", fields[..4].join("\t"), csv(&letters)).unwrap();
        }
    }
    println!("WORDS id={id} by_new_count={hist:?} mixed={mixed} repeated={repeats}");
    save(&format!("lookup-{id}"), out)
}

fn main() {
    for id in [4, 5, 7, 8] {
        let a = atoms(id);
        let p = pairs(&a);
        let l = labels(id);
        println!(
            "MODEL id={id} atoms={} pairs={} orbits={}",
            a.len(),
            p.len(),
            l.len()
        );
        let mut best = vec![];
        if id == 4 {
            let filters = sieve::requirements(&a, &p, &l);
            for (cap, k) in [(16, 3), (10, 4)] {
                let n = p.partition_point(|&x| h(x) <= cap);
                let words = Words::new(&a, k);
                let mut records = vec![];
                sieve::filter(&filters, n, k, |path| {
                    let mut ids = path.to_vec();
                    ids.sort_unstable();
                    let d = ids.iter().map(|&i| p[i]).collect::<Vec<_>>();
                    let first = words.check(&d, &l);
                    if first == l.len() {
                        assert!(best.is_empty() && k == 4);
                        best = d
                    }
                    records.push((ids, first))
                });
                records.sort_unstable();
                let mut data = String::from("dictionary\tfirst_miss\n");
                for (ids, i) in &records {
                    writeln!(
                        data,
                        "{}\t{i}",
                        csv(&ids.iter().map(|&x| x as i32).collect::<Vec<_>>())
                    )
                    .unwrap();
                }
                save(&format!("survivors-{k}"), data);
                println!(
                    "EXACT k={k} forms={} tested_rows={} winners={}",
                    words.forms.len(),
                    records
                        .iter()
                        .map(|(_, x)| (*x + 1).min(l.len()))
                        .sum::<usize>(),
                    records.iter().filter(|(_, x)| *x == l.len()).count()
                );
            }
        } else if !l.is_empty() {
            let words = Words::new(&a, 1);
            let mut count = std::collections::BTreeMap::new();
            for &v in &p {
                let z = count.entry(h(v)).or_insert((0, 0));
                z.0 += 1;
                if words.check(&[v], &l) == l.len() {
                    z.1 += 1;
                    if best.is_empty() {
                        best.push(v)
                    }
                }
            }
            println!("SINGLE id={id} total_and_wins={count:?}");
        }
        println!(
            "SOLUTION id={id} size={} cap={} indices={:?}",
            best.len(),
            best.iter().copied().map(h).max().unwrap_or(0),
            best.iter()
                .map(|v| p.iter().position(|x| x == v).unwrap())
                .collect::<Vec<_>>()
        );
        emit(id, &best, &a, &l);
    }
}
