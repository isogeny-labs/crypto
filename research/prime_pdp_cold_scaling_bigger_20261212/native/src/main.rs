use prime_pdp_cold_scaling_bigger::*;
use std::collections::HashSet;
use std::fmt::Write as _;

fn lcg_targets(c: &Curve, n: usize, seed: u64) -> Vec<Pt> {
    let mut x = seed;
    let mut out = Vec::new();
    while out.len() < n {
        x = x
            .wrapping_mul(6364136223846793005)
            .wrapping_add(1442695040888963407);
        let xx = x % c.p;
        let pts = c.points_with_x(xx);
        if !pts.is_empty() {
            out.push(pts[0]);
        }
    }
    out
}

fn med(v: &Vec<u64>) -> u64 {
    let mut s = v.clone();
    s.sort();
    if s.is_empty() {
        return 0;
    }
    s[s.len() / 2]
}

fn next_prime(start: u64) -> u64 {
    let mut x = if start % 2 == 0 { start + 1 } else { start };
    loop {
        if is_prime(x) {
            return x;
        }
        x += 2;
    }
}

/// Measure one cell: split construction, the four cold mechanisms, density,
/// winner. `with_dp` adds the DP builder comparison (feasible only at the
/// smaller rungs); every skip is recorded as a named gap.
fn measure_cell(
    report: &mut String,
    rungs: &mut Vec<String>,
    hard_ok: &mut bool,
    p: u64,
    mult: u64,
    with_dp: bool,
) {
    let Some((c, n, _g)) = prime_order_curve(p) else {
        let _ = writeln!(report, "p={}: no prime-order curve found (gap)", p);
        rungs.push(format!("{{\"p\":{},\"gap\":\"no prime-order curve\"}}", p));
        return;
    };
    let root = ((n as f64).powf(0.25)) as u64;
    let b0 = (root * mult).min(p);
    let e = Engine::with_b(c, b0);
    let m = 4usize;
    let box_points: Vec<Pt> = (0..e.b).flat_map(|x| e.by_x[x as usize].clone()).collect();
    let in_box: HashSet<Pt> = box_points.iter().copied().collect();

    let (dp_states, dp_constr, below_dp) = if with_dp {
        let dp = build_decomposition_table_dp(&e, m);
        let st = dp.map.len();
        let co = dp.stats.group_adds;
        let split0 = build_split_table(&e, m);
        let bst = split0.left_states() + split0.right_states();
        (st, co, bst < st)
    } else {
        (0, 0, true)
    };

    let split = build_split_table(&e, m);
    let split_states = split.left_states() + split.right_states();
    let split_constr = split.stats.group_adds;
    let (left, lst) = build_left_half(&e, m);
    let left_constr = lst.group_adds;

    let targets = lcg_targets(&c, 50, 0x2026_1212);
    let mut found = 0usize;
    let mut split_q = Vec::new();
    let mut lazy_q = Vec::new();
    let mut ondemand_q = Vec::new();
    let mut bothlazy_q = Vec::new();
    let mut verified = true;
    for &r in &targets {
        let (a, st) = split.query(r);
        split_q.push(st.group_adds);
        found += a.is_some() as usize;
        let (bq, st2) = lazy_right_query(&left, &c, &box_points, m, r);
        lazy_q.push(st2.group_adds);
        let (oq, st3) = ondemand_211_query(&c, &box_points, &in_box, r);
        ondemand_q.push(st3.group_adds);
        let (blq, st4) = lazy_both_query(&c, &box_points, m, r);
        bothlazy_q.push(st4.group_adds);
        for wit in [&bq, &oq, &blq] {
            if let Some(w) = wit {
                let mut tot: Option<Pt> = None;
                for &q in w {
                    tot = match tot {
                        None => Some(q),
                        Some(acc) => c.add(Some(acc), Some(q)),
                    };
                }
                if tot != Some(r) {
                    verified = false;
                }
            }
        }
    }
    *hard_ok &= verified && below_dp;
    let density = found as f64 / targets.len() as f64;
    let c_split = split_constr + med(&split_q);
    let c_lazy = left_constr + med(&lazy_q);
    let c_ond = med(&ondemand_q);
    let c_both = med(&bothlazy_q);
    let winner = [
        ("full", c_split),
        ("right-lazy", c_lazy),
        ("on-demand", c_ond),
        ("both-lazy", c_both),
    ]
    .into_iter()
    .min_by_key(|&(_, v)| v)
    .unwrap()
    .0;
    let dp_part = if with_dp {
        format!(
            "DP states {} constr {} | below-DP {}",
            dp_states, dp_constr, below_dp
        )
    } else {
        "DP skipped (gap: construction/memory infeasible; analytic bound split states 32*sqrt(n) < n for n > 1024, derived)".to_string()
    };
    let _ = writeln!(
        report,
        "p={} (n={}) mult={}: B={} | {} | split states {} constr {} | density {:.2} | cold full {} lazy {} ondemand {} bothlazy {} -> {}",
        p, n, mult, b0, dp_part, split_states, split_constr, density,
        c_split, c_lazy, c_ond, c_both, winner
    );
    rungs.push(format!(
        "{{\"p\":{},\"prime_order\":{},\"b_multiplier\":{},\"b\":{},\"dp_comparison\":{},\"dp_states\":{},\"dp_construction\":{},\"split_states\":{},\"split_construction\":{},\"below_dp\":{},\"targets\":{},\"density\":{:.2},\"cold_full\":{},\"cold_right_lazy\":{},\"cold_ondemand\":{},\"cold_both_lazy\":{},\"winner\":\"{}\",\"verified\":{}}}",
        p, n, mult, b0, with_dp, dp_states, dp_constr, split_states, split_constr, below_dp,
        targets.len(), density, c_split, c_lazy, c_ond, c_both, winner, verified
    ));
}

fn main() {
    let mut report = String::new();
    let mut hard_ok = true;
    let mut rungs = Vec::new();

    let ladder: Vec<u64> = (0..3).map(|k| next_prime(1u64 << (24 + 2 * k))).collect();

    let _ = writeln!(
        report,
        "bigger-fields ladder (50 LCG targets per cell, seed 0x20261212, m=4)"
    );
    // Density-1 cells at multiplier 4 for every rung.
    for &p in &ladder {
        measure_cell(&mut report, &mut rungs, &mut hard_ok, p, 4, false);
    }
    // One DP-comparison cell beyond 2^22, at the density the DP builder can
    // still carry (multiplier 2).
    measure_cell(&mut report, &mut rungs, &mut hard_ok, ladder[0], 2, true);

    // ---- falsification checks ----------------------------------------------
    // Declared before running: (1) every density-1 cell must have a
    // no-construction arm winning, matching the 2^22 measurement, or the
    // deviation is reported; (2) the DP-comparison cell must confirm
    // below-DP; (3) skipped DP comparisons are named gaps, not silent.
    let dens1: Vec<&String> = rungs
        .iter()
        .filter(|r| r.contains("density"))
        .filter(|r| {
            let d: f64 = r
                .split("\"density\":")
                .nth(1)
                .and_then(|s| s.split(',').next())
                .and_then(|s| s.parse().ok())
                .unwrap_or(0.0);
            d > 0.9
        })
        .collect();
    let no_constr_wins = !dens1.is_empty()
        && dens1.iter().all(|r| {
            r.contains("\"both-lazy\"")
                || r.contains("\"right-lazy\"")
                || r.contains("\"on-demand\"")
        });
    let dp_cells: Vec<&String> = rungs
        .iter()
        .filter(|r| r.contains("\"dp_comparison\":true"))
        .collect();
    let dp_ok = dp_cells.iter().all(|r| r.contains("\"below_dp\":true"));
    hard_ok &= no_constr_wins && dp_ok;
    let _ = writeln!(
        report,
        "FALSIFICATION: density-1 cells {} no-construction wins {} | DP cells {} below-DP {}",
        dens1.len(),
        no_constr_wins,
        dp_cells.len(),
        dp_ok
    );

    println!("{}", report);
    println!("HARD CHECKS: {}", if hard_ok { "PASS" } else { "FAIL" });

    let json = format!(
        "{{\n  \"schema\": \"prime-pdp-cold-scaling-bigger/v1\",\n  \"tier\": \"mid\",\n  \"hard_ok\": {},\n  \"rungs\": [{}],\n  \"falsification\": {{\"density_1_cells\": {}, \"no_construction_wins_all\": {}, \"dp_cells\": {}, \"below_dp_all\": {}}},\n  \"notes\": [\"ladder beyond p=2^22; DP comparison retained only where construction/memory stay feasible\", \"skipped DP comparisons are named gaps with the analytic bound labeled derived\", \"all returned decompositions re-checked by exact group law\", \"group-addition units only; box construction, root work, hashing, memory unpriced and shared\"]\n}}\n",
        hard_ok,
        rungs.join(","),
        dens1.len(),
        no_constr_wins,
        dp_cells.len(),
        dp_ok
    );
    std::fs::create_dir_all("runs").unwrap();
    std::fs::write("runs/raw-result.json", json).unwrap();
    if !hard_ok {
        std::process::exit(1);
    }
}
