//! Reconstruct the fixture-8 slot order and verify the submitted words.
use super::{num, read, u};
use std::collections::{BTreeMap, BTreeSet, HashSet};

fn decode(mut n: i64) -> [i64; 10] {
    let mut v = [0; 10];
    for x in v.iter_mut().rev() {
        *x = (n + 32).rem_euclid(64) - 32;
        n = (n - *x) / 64;
    }
    assert_eq!(n, 0);
    v
}
fn height(n: i64) -> i64 {
    let v = decode(n);
    let x = &v[..8];
    let r = v[8];
    let t = v[9];
    let s = x.iter().sum::<i64>();
    let a = 2 * (s * s + x.iter().map(|q| q * q).sum::<i64>())
        + 6 * ((2 * s - x[0]) * r - (x[0] + x[6] + x[7]) * t);
    assert_eq!(a % 9, 0);
    a / 9 + 4 * r * r + 8 * t * t + 2 * r * t
}
pub fn check() {
    let atoms: Vec<i64> = include_str!("../smoothness_k3_dictionary_20261211/records/atoms.tsv")
        .lines()
        .map(|line| {
            let v: Vec<i64> = line.split(',').map(|s| s.parse().unwrap()).collect();
            assert!(v.len() == 10 && v.iter().all(|q| q.abs() <= 3));
            // Even six summands fit within a balanced radix-64 digit.
            v.iter().fold(0, |acc, x| acc * 64 + x)
        })
        .collect();
    assert_eq!(atoms.len(), 272);
    assert!(atoms.iter().all(|&v| atoms.contains(&-v) && height(v) == 4));
    let mut short: HashSet<i64> = atoms.iter().copied().collect();
    short.insert(0);
    for a in &atoms {
        for b in &atoms {
            short.insert(a + b);
        }
    }
    let mut triples = BTreeSet::new();
    for (i, x) in atoms.iter().enumerate() {
        for (j, y) in atoms[i..].iter().enumerate() {
            for z in &atoms[i + j..] {
                let v = x + y + z;
                if v > 0 && !short.contains(&v) {
                    let h = height(v);
                    if h <= 16 {
                        triples.insert((h, v));
                    }
                }
            }
        }
    }
    let slots: Vec<_> = triples.into_iter().collect();
    assert_eq!(slots.len(), 21792);
    let allowed: BTreeSet<i64> =
        include_str!("../smoothness_k3_eight_min_20261212/records/witness")
            .split_whitespace()
            .map(|s| s.parse().unwrap())
            .collect();
    assert_eq!(allowed.len(), 13);
    let mut used = BTreeSet::new();
    let mut words = BTreeMap::new();
    for line in include_str!("../smoothness_k3_eight_min_20261212/records/selected.tsv")
        .lines()
        .skip(1)
    {
        let row: Vec<i64> = line
            .split_whitespace()
            .map(|s| s.parse().unwrap())
            .collect();
        let [s, x, y, h, _, a, b] = row[..] else {
            panic!("unexpected row")
        };
        let mut high = 0;
        let mut sum = 0;
        for id in [a, b] {
            let (cost, v) = slots[id.unsigned_abs() as usize - 10000];
            if cost == 16 {
                high += 1;
                used.insert(id.abs());
            }
            sum += id.signum() * v;
        }
        assert_eq!(high, 1);
        assert_eq!(height(sum), h);
        assert!(words.insert((s, x, y), sum).is_none());
    }
    assert_eq!(used, allowed);
    assert_eq!(words.len(), 776);
    for (&(s, x, y), &v) in &words {
        if y != 0 {
            assert_eq!(words[&(s, x, 8191 - y)], -v);
        }
    }
    assert_eq!(
        words
            .values()
            .map(|v| v.abs())
            .collect::<HashSet<_>>()
            .len(),
        349
    );
    println!("K3: {} verified word heights", words.len());
    let records = read("akg_barycentric_isogeny_etale_ic_20261213/records/SUMMARY.json");
    let mut count = 0;
    for blocks in records["pure_ic_six_rung_benchmark"]
        .as_object()
        .unwrap()
        .values()
    {
        for block in blocks.as_array().unwrap() {
            for arm in block["arms"].as_object().unwrap().values() {
                let walks = arm["per_rep_total_walks"].as_array().unwrap();
                assert_eq!(walks.len() as u64, u(&block["replicates"]));
                count += walks.len();
                assert!(
                    (walks.iter().map(num).sum::<f64>() / walks.len() as f64
                        - num(&arm["mean_total_walks"]))
                    .abs()
                        < 0.001
                );
                assert!(
                    (num(&arm["mean_poly_fp_muls"]) + num(&arm["mean_ec_fp_muls"])
                        - num(&arm["mean_cold_fp_muls"]))
                    .abs()
                        < 0.001
                );
            }
        }
    }
    assert_eq!(count, 240);
}
