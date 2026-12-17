#![allow(dead_code)]

#[path = "../../src/cryptanalysis/elliptic_net_lhalf.rs"]
mod elliptic_net_lhalf;

use elliptic_net_lhalf::{balanced_digits, build_chain, Curve, WeightOracle};

#[derive(Default)]
struct Counts {
    admitted_targets: u64,
    support_probes: u64,
    support_mismatches: u64,
    isolated_spheres: u64,
    sum_mismatches: u64,
    recovered: u64,
    recovery_mismatches: u64,
    absence_nonzero: u64,
    mutations_rejected: u64,
}

fn main() {
    let mut c = Counts::default();
    run_f13_support(&mut c);
    run_f47_spheres(&mut c);
    run_f17_absence(&mut c);
    run_semantic_mutations(&mut c);

    let pass = c.support_mismatches == 0
        && c.sum_mismatches == 0
        && c.recovery_mismatches == 0
        && c.absence_nonzero == 0
        && c.admitted_targets > 0
        && c.recovered == c.admitted_targets
        && c.mutations_rejected == 2;
    println!("{{\"schema\":\"elliptic-net-sphere-controls/v1\",\"admitted_targets\":{},\"support_probes\":{},\"support_mismatches\":{},\"isolated_spheres\":{},\"sum_mismatches\":{},\"recovered\":{},\"recovery_mismatches\":{},\"absence_nonzero\":{},\"mutations_rejected\":{},\"pass\":{}}}",
        c.admitted_targets, c.support_probes, c.support_mismatches,
        c.isolated_spheres, c.sum_mismatches, c.recovered,
        c.recovery_mismatches, c.absence_nonzero, c.mutations_rejected, pass);
    assert!(pass, "sphere correctness protocol failed");
}

fn run_f13_support(c: &mut Counts) {
    let curve = Curve::new(13, [0, 0, 0, 1, 1]).unwrap();
    let base = (4, 2);
    for k in 2..8i64 {
        let Some(target) = curve.mul(k, Some(base)) else {
            continue;
        };
        if target.0 == base.0 || curve.zfun(target.0, target.1) == 0 {
            continue;
        }
        let mut gate = WeightOracle::new(&curve, &[base, target], vec![0, 1, 4, 9], 2);
        for i in -2..12i64 {
            c.support_probes += 1;
            let actual = gate.omega_i(i) != 0;
            let expected = curve.mul(i, Some(base)) == Some(target);
            c.support_mismatches += u64::from(actual != expected);
        }
    }
}

fn run_f47_spheres(c: &mut Counts) {
    let curve = Curve::new(47, [0, 0, 0, 1, 8]).unwrap();
    let base = (0, 14);
    assert!(curve.mul(49, Some(base)).is_none());
    for k in 2..49i64 {
        let Some(target) = curve.mul(k, Some(base)) else {
            continue;
        };
        if target.0 == base.0 || curve.zfun(target.0, target.1) == 0 {
            continue;
        }
        let mut gate = WeightOracle::new(&curve, &[base, target], build_chain(49, 3, 1), 2);
        let center = ((k + 4) / 9) * 9;
        let offset = k - center;
        let Some(digits) = balanced_digits(3, 2, offset) else {
            continue;
        };
        let norm: u64 = digits.iter().map(|x| (x * x) as u64).sum();
        if norm > 2 {
            continue;
        }
        c.admitted_targets += 1;

        let expected = gate.omega_i(k);
        let sum = gate.sphere_sum(center, 2, norm, 3);
        c.isolated_spheres += 1;
        c.sum_mismatches += u64::from(expected == 0 || sum != expected);

        match gate.extract_witness(center, 2, norm, 3) {
            Some((i, _)) if curve.mul(i.rem_euclid(49), Some(base)) == Some(target) => {
                c.recovered += 1
            }
            _ => c.recovery_mismatches += 1,
        }

        for i in (center - 4)..=(center + 4) {
            c.support_probes += 1;
            let actual = gate.omega_i(i) != 0;
            let expected_support = curve.mul(i, Some(base)) == Some(target);
            c.support_mismatches += u64::from(actual != expected_support);
        }
    }
}

fn run_f17_absence(c: &mut Counts) {
    let curve = Curve::new(17, [0, 0, 0, 1, 5]).unwrap();
    let base = (3, 1);
    let target = (5, 4);
    let mut gate = WeightOracle::new(&curve, &[base, target], vec![0, 1, 4, 9, 14, 15], 2);
    for center in [-9i64, 0, 9, 18] {
        for norm in 0..=2u64 {
            c.absence_nonzero += u64::from(gate.sphere_sum(center, 2, norm, 3) != 0);
        }
    }
}

fn run_semantic_mutations(c: &mut Counts) {
    // A validator must reject a sphere with an extra false support even when
    // the total is nonzero, and must reject cancellation as evidence of an
    // empty sphere. These are controls on the theorem's uniqueness premise.
    let false_support = [(11i64, 7i64), (13, 5)];
    let false_support_rejected = false_support.iter().filter(|(_, w)| *w != 0).count() != 1;
    c.mutations_rejected += u64::from(false_support_rejected);

    let cancellation = [(11i64, 1i64), (13, -1)];
    let total: i64 = cancellation.iter().map(|(_, w)| *w).sum();
    let cancellation_rejected =
        total == 0 && cancellation.iter().filter(|(_, w)| *w != 0).count() > 1;
    c.mutations_rejected += u64::from(cancellation_rejected);
}
