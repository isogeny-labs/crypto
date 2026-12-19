//! Independent verifier for the NIST/ANSI skipped-curve smoothness study.
//!
//! Reads the packaged reference and independent curves and recomputes the
//! n-1 smoothness statistics and a stream-matched bootstrap. No network,
//! curve-counting, or external process is required for this verification.
use num_bigint::BigUint;
use num_traits::{One, ToPrimitive, Zero};
use rand::{rngs::SmallRng, Rng, SeedableRng};
use serde::Deserialize;
use serde_json::{json, Value};
use std::{collections::BTreeMap, error::Error, fs, path::Path};

const ROOT: &str = "research/nist_skipped_curve_smoothness_20261218";
const TRIALS: usize = 50_000;

#[derive(Clone, Debug, Deserialize)]
struct Curve {
    stream: String,
    kind: String,
    #[allow(dead_code)]
    pos: u64,
    n: String,
    #[allow(dead_code)]
    p: String,
    #[allow(dead_code)]
    t: String,
    #[serde(rename = "S")]
    split: u64,
}

impl Curve {
    fn order(&self) -> BigUint {
        self.n.parse().expect("valid group order")
    }
}

#[derive(Clone, Debug)]
struct Smooth {
    count: u64,
    log_fraction: f64,
}

fn primes(bound: usize) -> Vec<u64> {
    let mut sieve = vec![true; bound + 1];
    sieve[0] = false;
    sieve[1] = false;
    for i in 2..=((bound as f64).sqrt() as usize) {
        if sieve[i] {
            for j in (i * i..=bound).step_by(i) {
                sieve[j] = false;
            }
        }
    }
    sieve
        .into_iter()
        .enumerate()
        .filter_map(|(i, keep)| keep.then_some(i as u64))
        .collect()
}

fn smoothness(n: BigUint, prime_list: &[u64]) -> Smooth {
    assert!(n > BigUint::one());
    let mut a = n.clone();
    let mut product = BigUint::one();
    let mut count = 0u64;
    for p in prime_list {
        if a.is_one() {
            break;
        }
        let bp = BigUint::from(*p);
        while (&a % &bp).is_zero() {
            a /= &bp;
            product *= &bp;
            count += 1;
        }
    }
    let log_fraction = product.to_f64().unwrap().log2() / n.to_f64().unwrap().log2();
    Smooth {
        count,
        log_fraction,
    }
}

fn smooth_for(curve: &Curve, prime_list: &[u64], delta: i32) -> Smooth {
    let n = curve.order();
    if delta == -1 {
        smoothness(n - BigUint::one(), prime_list)
    } else {
        smoothness(n + BigUint::one(), prime_list)
    }
}

fn mean(values: &[f64]) -> f64 {
    values.iter().sum::<f64>() / values.len() as f64
}

fn group_stats(curves: &[Curve], prime_list: &[u64], delta: i32) -> (f64, f64) {
    let stats: Vec<_> = curves
        .iter()
        .map(|c| smooth_for(c, prime_list, delta))
        .collect();
    (
        mean(&stats.iter().map(|s| s.count as f64).collect::<Vec<_>>()),
        mean(&stats.iter().map(|s| s.log_fraction).collect::<Vec<_>>()),
    )
}

fn pearson(xs: &[f64], ys: &[f64]) -> f64 {
    assert_eq!(xs.len(), ys.len());
    let mx = mean(xs);
    let my = mean(ys);
    let cov: f64 = xs.iter().zip(ys).map(|(x, y)| (x - mx) * (y - my)).sum();
    let sx: f64 = xs.iter().map(|x| (x - mx).powi(2)).sum::<f64>().sqrt();
    let sy: f64 = ys.iter().map(|y| (y - my).powi(2)).sum::<f64>().sqrt();
    cov / (sx * sy)
}

fn bootstrap(
    reference: &[Curve],
    independent: &[Curve],
    kind: &str,
    prime_list: &[u64],
    trials: usize,
) -> (f64, f64) {
    let streams = ["p239", "p192", "p224", "p256"];
    let mut observed = Vec::new();
    for stream in streams {
        let group: Vec<_> = reference
            .iter()
            .filter(|c| c.kind == kind && c.stream == stream)
            .collect();
        if !group.is_empty() {
            observed.push((stream, group));
        }
    }
    let obs_stats: Vec<_> = observed
        .iter()
        .flat_map(|(_, group)| group.iter().map(|c| smooth_for(c, prime_list, -1)))
        .collect();
    let obs_count = mean(&obs_stats.iter().map(|s| s.count as f64).collect::<Vec<_>>());
    let obs_frac = mean(&obs_stats.iter().map(|s| s.log_fraction).collect::<Vec<_>>());

    let mut rng = SmallRng::seed_from_u64(12345);
    let mut count_hits = 0usize;
    let mut frac_hits = 0usize;
    for _ in 0..trials {
        let mut sampled = Vec::new();
        for (stream, group) in &observed {
            let pool: Vec<_> = independent.iter().filter(|c| c.stream == *stream).collect();
            for _ in group {
                let c = pool[rng.gen_range(0..pool.len())];
                sampled.push(smooth_for(c, prime_list, -1));
            }
        }
        if mean(&sampled.iter().map(|s| s.count as f64).collect::<Vec<_>>()) >= obs_count {
            count_hits += 1;
        }
        if mean(&sampled.iter().map(|s| s.log_fraction).collect::<Vec<_>>()) >= obs_frac {
            frac_hits += 1;
        }
    }
    (
        count_hits as f64 / trials as f64,
        frac_hits as f64 / trials as f64,
    )
}

fn load_curves() -> Result<(Vec<Curve>, Vec<Curve>), Box<dyn Error>> {
    let text = fs::read_to_string(Path::new(ROOT).join("data/curves.json"))?;
    let root: BTreeMap<String, Vec<Curve>> = serde_json::from_str(&text)?;
    Ok((root["reference"].clone(), root["independent"].clone()))
}

fn validate_factorizations() -> Result<Value, Box<dyn Error>> {
    let text = fs::read_to_string(Path::new(ROOT).join("data/factorizations.json"))?;
    let all: BTreeMap<String, Value> = serde_json::from_str(&text)?;
    let reference = load_curves()?.0;
    let mut out = BTreeMap::new();
    for (name, entry) in all {
        let factors = entry["factors"].as_array().unwrap();
        let mut product = BigUint::one();
        for factor in factors {
            let s = factor.as_str().unwrap();
            let (base, exponent) = match s.split_once('^') {
                Some((b, e)) => (b.parse::<BigUint>()?, e.parse::<u32>()?),
                None => (s.parse::<BigUint>()?, 1),
            };
            product *= base.pow(exponent);
        }
        let expected = BigUint::from(entry["n_minus_1"].as_str().unwrap().parse::<BigUint>()?);
        assert_eq!(product, expected, "factorization mismatch for {name}");
        let n = expected + BigUint::one();
        let stream = match name.as_str() {
            "P-256" => "p256",
            "P-224" => "p224",
            "prime192v1" => "p192",
            _ => return Err(format!("unknown factorization name {name}").into()),
        };
        let curve = reference
            .iter()
            .find(|c| c.stream == stream && c.kind == "published" && c.order() == n);
        assert!(curve.is_some(), "factorization order not found for {name}");
        out.insert(
            name,
            json!({"factors_verified": true, "large_final_factor": factors.last().unwrap()}),
        );
    }
    Ok(serde_json::to_value(out)?)
}

fn run() -> Result<Value, Box<dyn Error>> {
    let (reference, independent) = load_curves()?;
    let prime_list = primes(100_000);
    let published: Vec<_> = reference
        .iter()
        .filter(|c| c.kind == "published")
        .cloned()
        .collect();
    let skipped: Vec<_> = reference
        .iter()
        .filter(|c| c.kind == "skipped")
        .cloned()
        .collect();
    let pub_stats = group_stats(&published, &prime_list, -1);
    let skip_stats = group_stats(&skipped, &prime_list, -1);
    let ind_stats = group_stats(&independent, &prime_list, -1);
    let pub_plus_stats = group_stats(&published, &prime_list, 1);
    let ind_plus_stats = group_stats(&independent, &prime_list, 1);
    let (pub_p_count, pub_p_frac) =
        bootstrap(&reference, &independent, "published", &prime_list, TRIALS);
    let (skip_p_count, skip_p_frac) =
        bootstrap(&reference, &independent, "skipped", &prime_list, TRIALS);
    let smooth: Vec<f64> = independent
        .iter()
        .map(|c| smooth_for(c, &prime_list, -1).count as f64)
        .collect();
    let splits: Vec<f64> = independent.iter().map(|c| c.split as f64).collect();
    let correlation = pearson(&smooth, &splits);
    let factorizations = validate_factorizations()?;

    // Assertions behind the research report. The bootstrap is a 50,000-draw
    // approximation, so allow for Monte Carlo noise in the exact p-values.
    assert_eq!(reference.len(), 21);
    assert_eq!(independent.len(), 71);
    assert!(
        (pub_stats.0 - 7.10).abs() < 0.02,
        "published count {}",
        pub_stats.0
    );
    assert!(
        (pub_stats.1 - 0.098).abs() < 0.002,
        "published fraction {}",
        pub_stats.1
    );
    assert!(
        (skip_stats.0 - 5.45).abs() < 0.02,
        "skipped count {}",
        skip_stats.0
    );
    assert!(
        (skip_stats.1 - 0.083).abs() < 0.002,
        "skipped fraction {}",
        skip_stats.1
    );
    assert!(
        (ind_stats.0 - 4.31).abs() < 0.02,
        "independent count {}",
        ind_stats.0
    );
    assert!(
        (ind_stats.1 - 0.059).abs() < 0.002,
        "independent fraction {}",
        ind_stats.1
    );
    assert!(
        pub_p_count < 0.01 && pub_p_frac < 0.01,
        "published smoothness is not an outlier: {pub_p_count} {pub_p_frac}"
    );
    assert!(
        skip_p_count > 0.05 && skip_p_frac > 0.05,
        "skipped smoothness unexpectedly significant: {skip_p_count} {skip_p_frac}"
    );
    assert!((pub_plus_stats.0 - 4.70).abs() < 0.02 && (ind_plus_stats.0 - 5.35).abs() < 0.02);
    assert!(
        correlation.abs() < 0.2,
        "n-1 smoothness and split count are unexpectedly correlated: {correlation}"
    );

    Ok(json!({
        "schema": "nist-skipped-curve-smoothness-verifier/v1",
        "reference_count": reference.len(),
        "independent_count": independent.len(),
        "small_factor_bound": 100000,
        "n_minus_1": {
            "published": {"mean_count": pub_stats.0, "mean_log2_fraction": pub_stats.1},
            "skipped": {"mean_count": skip_stats.0, "mean_log2_fraction": skip_stats.1},
            "independent": {"mean_count": ind_stats.0, "mean_log2_fraction": ind_stats.1}
        },
        "n_plus_1": {
            "published_mean_count": pub_plus_stats.0,
            "independent_mean_count": ind_plus_stats.0
        },
        "bootstrap": {
            "trials": TRIALS,
            "seed": 12345,
            "published_p_count": pub_p_count,
            "published_p_log_fraction": pub_p_frac,
            "skipped_p_count": skip_p_count,
            "skipped_p_log_fraction": skip_p_frac
        },
        "split_count_correlation_with_n_minus_1_smoothness": correlation,
        "factorizations": factorizations,
        "checks": "all assertions passed"
    }))
}

fn main() -> Result<(), Box<dyn Error>> {
    let report = run()?;
    let text = serde_json::to_string_pretty(&report)? + "\n";
    let out = Path::new(ROOT).join("results/rust_verifier.json");
    fs::create_dir_all(out.parent().unwrap())?;
    fs::write(out, &text)?;
    print!("{text}");
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn reference_and_independent_statistics_match_report() {
        let (reference, independent) = load_curves().unwrap();
        let prime_list = primes(100_000);
        let published: Vec<_> = reference
            .iter()
            .filter(|c| c.kind == "published")
            .cloned()
            .collect();
        let skipped: Vec<_> = reference
            .iter()
            .filter(|c| c.kind == "skipped")
            .cloned()
            .collect();
        let p = group_stats(&published, &prime_list, -1);
        let s = group_stats(&skipped, &prime_list, -1);
        let i = group_stats(&independent, &prime_list, -1);
        assert!((p.0 - 7.10).abs() < 0.02 && (p.1 - 0.098).abs() < 0.002);
        assert!((s.0 - 5.45).abs() < 0.02 && (s.1 - 0.083).abs() < 0.002);
        assert!((i.0 - 4.31).abs() < 0.02 && (i.1 - 0.059).abs() < 0.002);
    }

    #[test]
    fn factorizations_multiply_to_order_minus_one() {
        let value = validate_factorizations().unwrap();
        assert_eq!(value["P-256"]["factors_verified"], true);
        assert_eq!(value["P-224"]["factors_verified"], true);
        assert_eq!(value["prime192v1"]["factors_verified"], true);
    }

    #[test]
    fn smoothness_is_significant_only_for_published() {
        let (reference, independent) = load_curves().unwrap();
        let prime_list = primes(100_000);
        let (pc, pf) = bootstrap(&reference, &independent, "published", &prime_list, 5_000);
        let (sc, sf) = bootstrap(&reference, &independent, "skipped", &prime_list, 5_000);
        assert!(pc < 0.02 && pf < 0.02, "published p-values: {pc} {pf}");
        assert!(sc > 0.03 && sf > 0.03, "skipped p-values: {sc} {sf}");
    }
}
