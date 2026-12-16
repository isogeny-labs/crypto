//! Driver for the algebraic Semaev-chain counting-oracle prototype.
//!
//! Runs a cross-check panel (Semaev vs DP vs brute force) and end-to-end toy
//! recoveries, writes `runs/raw-result.json`, and prints a compact report.

use prime_field_cube_root_leads::*;
use std::fmt::Write as _;

fn stats_json(s: &Stats) -> String {
    format!(
        "{{\"quadratic_solves\":{},\"roots_seen\":{},\"group_adds\":{},\"dp_transitions\":{},\"tuples_enumerated\":{},\"oracle_calls\":{},\"cache_hits\":{}}}",
        s.quadratic_solves, s.roots_seen, s.group_adds, s.dp_transitions, s.tuples_enumerated, s.oracle_calls, s.cache_hits
    )
}

fn main() {
    let mut report = String::new();
    let mut rows_json = Vec::new();
    let mut hard_ok = true;

    let curves = [
        (37, 2, 5),
        (101, 3, 7),
        (251, 1, 9),
        (1019, 5, 11),
        (4093, 7, 3),
    ];
    for (p, a, b) in curves {
        let c = Curve::new(p, a, b);
        for m in [2usize, 3] {
            let e = Engine::new(c, m);
            let pts: Vec<Pt> = (0..p).flat_map(|x| c.points_with_x(x)).collect();
            let mut rng = Rng(20261211 + p + m as u64);
            // A planted generic tuple supplies a full-prefix control.
            let mut planted_prefix = String::new();
            let mut planted_r = None;
            for _ in 0..100 {
                let mut tup = Vec::new();
                let mut sum: Option<Pt> = None;
                let mut good = true;
                for _ in 0..m {
                    let x = rng.below(e.b);
                    let Some(&pt) = e.by_x[x as usize].first() else {
                        good = false;
                        break;
                    };
                    if let Some(s) = sum {
                        if s.x == pt.x {
                            good = false;
                            break;
                        }
                    }
                    sum = c.add(sum, Some(pt));
                    tup.push(pt);
                }
                if good {
                    if let Some(r) = sum {
                        planted_prefix = e.encode_tuple(&tup);
                        planted_r = Some(r);
                        break;
                    }
                }
            }
            let mut targets: Vec<(Pt, String)> = Vec::new();
            for &r in pts.iter().take(4) {
                targets.push((r, String::new()));
                targets.push((r, "0".into()));
                targets.push((r, "01".into()));
            }
            if let Some(r) = planted_r {
                targets.push((r, planted_prefix));
            }
            for (r, pref) in targets {
                let prefix: Vec<bool> = pref.chars().map(|ch| ch == '1').collect();
                let (sc, ss) = if m == 2 {
                    e.count_m2_semaev(r, &prefix)
                } else {
                    e.count_m3_semaev(r, &prefix)
                };
                let (dc, ds) = e.count_dp(r, m, &prefix);
                let brute = if p <= 251 {
                    Some(e.count_brute(r, m, &prefix))
                } else {
                    None
                };
                let ok = sc == dc && brute.as_ref().map_or(true, |(bc, _)| sc == *bc);
                hard_ok &= ok;
                let _ = writeln!(
                    report,
                    "p={} m={} R=({},{}) prefix={} semaev={} dp={} brute={} {}",
                    p,
                    m,
                    r.x,
                    r.y,
                    if pref.is_empty() {
                        "<empty>".into()
                    } else {
                        pref.clone()
                    },
                    sc,
                    dc,
                    brute
                        .as_ref()
                        .map(|(bc, _)| bc.to_string())
                        .unwrap_or_else(|| "not_run".into()),
                    if ok { "OK" } else { "MISMATCH" }
                );
                rows_json.push(format!(
                    "{{\"p\":{},\"a\":{},\"b\":{},\"m\":{},\"R\":[{},{}],\"prefix\":\"{}\",\"semaev_count\":{},\"dp_count\":{},\"brute_count\":{},\"ok\":{},\"semaev_stats\":{},\"dp_stats\":{},\"brute_stats\":{}}}",
                    p, a, b, m, r.x, r.y, pref, sc, dc,
                    brute
                        .as_ref()
                        .map(|(bc, _)| bc.to_string())
                        .unwrap_or_else(|| "null".into()),
                    ok,
                    stats_json(&ss),
                    stats_json(&ds),
                    brute
                        .as_ref()
                        .map(|(_, bs)| stats_json(bs))
                        .unwrap_or_else(|| "null".into())
                ));
            }
        }
    }

    // Lead C: cross-prefix quadratic caching. A shared engine is reused across
    // targets; the reference creates a fresh engine (cold cache) per target.
    // The lexLeast strings must be identical.
    let mut cache_json = Vec::new();
    for p in [101u64, 251, 1019] {
        for m in [2usize, 3] {
            let c = Curve::new(p, if m == 2 { 3 } else { 3 }, 7);
            let mut shared = Engine::new(c, m);
            let pts: Vec<Pt> = (0..p).flat_map(|x| c.points_with_x(x)).collect();
            let mut cold = Stats::default();
            let mut warm = Stats::default();
            let mut same = true;
            for &r in pts.iter().take(4) {
                let (a, sa) = shared.lexleast(r, m, "semaev");
                warm.add(&sa);
                let fresh = Engine::new(c, m);
                let (b, sb) = fresh.lexleast(r, m, "semaev");
                cold.add(&sb);
                same &= a == b;
            }
            hard_ok &= same;
            let _ = writeln!(
                report,
                "cache p={} m={}: shared-cache fresh solves={} hits={} | cold-cache solves={} | identical lexLeast={}",
                p, m, warm.quadratic_solves, warm.cache_hits, cold.quadratic_solves, same
            );
            cache_json.push(format!(
                "{{\"p\":{},\"m\":{},\"shared_fresh_solves\":{},\"shared_cache_hits\":{},\"cold_solves\":{},\"identical\":{}}}",
                p, m, warm.quadratic_solves, warm.cache_hits, cold.quadratic_solves, same
            ));
        }
    }

    // Search-order lead: canonical lexLeast vs count-guided greedy, with
    // separate cold engines per arm. The greedy result is any valid
    // decomposition, not necessarily the lexicographic minimum.
    let mut search_json = Vec::new();
    for (p, a, b) in curves {
        let c = Curve::new(p, a, b);
        let pts: Vec<Pt> = (0..p).flat_map(|x| c.points_with_x(x)).collect();
        for m in [2usize, 3, 6] {
            for &r in pts.iter().take(2) {
                let e1 = Engine::new(c, m);
                let (canonical, sc) = e1.lexleast(r, m, "semaev");
                let e2 = Engine::new(c, m);
                let (greedy, gc) = e2.find_any_greedy(r, m);
                let mut ok = canonical.is_some() == greedy.is_some();
                if let Some((_, pts)) = &greedy {
                    let enc = e2.encode_tuple(pts);
                    let bits: Vec<bool> = enc.chars().map(|ch| ch == '1').collect();
                    ok &= e2.decode_complete(r, m, &bits).is_some();
                }
                hard_ok &= ok;
                let _ = writeln!(
                    report,
                    "search p={} m={} R=({},{}) canonical calls/adds={}/{} greedy calls/adds={}/{} valid={}",
                    p, m, r.x, r.y, sc.oracle_calls, sc.group_adds, gc.oracle_calls, gc.group_adds, ok
                );
                search_json.push(format!(
                    "{{\"p\":{},\"m\":{},\"R\":[{},{}],\"canonical_calls\":{},\"canonical_group_adds\":{},\"greedy_calls\":{},\"greedy_group_adds\":{},\"ok\":{}}}",
                    p, m, r.x, r.y, sc.oracle_calls, sc.group_adds, gc.oracle_calls, gc.group_adds, ok
                ));
            }
        }
    }

    // General-m panel: exact count equality with the DP and the candidate
    // chain's measured work at m=2..6. This is the enumeration-growth record
    // that any Lead-D compression must beat.
    let mut general_json = Vec::new();
    for (p, a, b) in curves {
        let c = Curve::new(p, a, b);
        let pts: Vec<Pt> = (0..p).flat_map(|x| c.points_with_x(x)).collect();
        for m in 2usize..=6 {
            let e = Engine::new(c, m);
            for &r in pts.iter().take(2) {
                let (g, gs) = e.count_general_semaev(r, m, &[]);
                let (d, ds) = e.count_dp(r, m, &[]);
                let ok = g == d;
                hard_ok &= ok;
                let _ = writeln!(
                    report,
                    "general p={} m={} R=({},{}) count={} dp={} quadratic_solves={} group_adds={} dp_transitions={} {}",
                    p, m, r.x, r.y, g, d, gs.quadratic_solves, gs.group_adds, ds.dp_transitions,
                    if ok { "OK" } else { "MISMATCH" }
                );
                general_json.push(format!(
                    "{{\"p\":{},\"m\":{},\"R\":[{},{}],\"count\":{},\"dp_count\":{},\"quadratic_solves\":{},\"group_adds\":{},\"dp_transitions\":{},\"ok\":{}}}",
                    p, m, r.x, r.y, g, d, gs.quadratic_solves, gs.group_adds, ds.dp_transitions, ok
                ));
            }
        }
    }

    // End-to-end recoveries on prime-order toy curves.
    let mut e2e_json = Vec::new();
    for p in [37u64, 101, 251, 1019] {
        let Some((c, n, g)) = prime_order_curve(p) else {
            let _ = writeln!(report, "e2e p={}: no prime-order curve in the scan", p);
            continue;
        };
        for m in [2usize, 3] {
            let (ok, msg) = solve_toy(&c, g, n, m, 20261211 + m as u64);
            hard_ok &= ok;
            let _ = writeln!(report, "e2e p={} n={} m={}: {} ({})", p, n, m, ok, msg);
            e2e_json.push(format!(
                "{{\"p\":{},\"n\":{},\"m\":{},\"ok\":{},\"detail\":\"{}\"}}",
                p, n, m, ok, msg
            ));
        }
        // The general-m algebraic chain at the cube-root arity, on the
        // smallest non-anomalous fixture only.
        if p == 37 {
            let (ok, msg) = solve_toy(&c, g, n, 6, 20261217);
            hard_ok &= ok;
            let _ = writeln!(report, "e2e p={} n={} m=6: {} ({})", p, n, ok, msg);
            e2e_json.push(format!(
                "{{\"p\":{},\"n\":{},\"m\":6,\"ok\":{},\"detail\":\"{}\"}}",
                p, n, ok, msg
            ));
        }
    }

    // Aggregate operation counts per (p, m) and fit descriptive log-log
    // exponents. These are measurements of this prototype's counters, not an
    // asymptotic claim.
    #[derive(Default)]
    struct Agg {
        sem_quad: u64,
        sem_roots: u64,
        sem_adds: u64,
        dp_adds: u64,
        dp_trans: u64,
        brute_tuples: u64,
    }
    // Recompute the aggregate in a second, structured pass over the same
    // frozen panel inputs (deterministic; no new measurements are hidden).
    let mut fit_inputs: std::collections::BTreeMap<usize, Vec<(f64, f64, f64, f64, f64)>> =
        Default::default();
    for (p, a, b) in curves {
        let c = Curve::new(p, a, b);
        for m in [2usize, 3] {
            let e = Engine::new(c, m);
            let pts: Vec<Pt> = (0..p).flat_map(|x| c.points_with_x(x)).collect();
            let mut rng = Rng(20261211 + p + m as u64);
            let mut planted_prefix = String::new();
            let mut planted_r = None;
            for _ in 0..100 {
                let mut tup = Vec::new();
                let mut sum: Option<Pt> = None;
                let mut good = true;
                for _ in 0..m {
                    let x = rng.below(e.b);
                    let Some(&pt) = e.by_x[x as usize].first() else {
                        good = false;
                        break;
                    };
                    if let Some(s) = sum {
                        if s.x == pt.x {
                            good = false;
                            break;
                        }
                    }
                    sum = c.add(sum, Some(pt));
                    tup.push(pt);
                }
                if good {
                    if let Some(r) = sum {
                        planted_prefix = e.encode_tuple(&tup);
                        planted_r = Some(r);
                        break;
                    }
                }
            }
            let mut targets: Vec<(Pt, String)> = Vec::new();
            for &r in pts.iter().take(4) {
                targets.push((r, String::new()));
                targets.push((r, "0".into()));
                targets.push((r, "01".into()));
            }
            if let Some(r) = planted_r {
                targets.push((r, planted_prefix));
            }
            let mut a = Agg::default();
            for (r, pref) in targets {
                let prefix: Vec<bool> = pref.chars().map(|ch| ch == '1').collect();
                let (_, ss) = if m == 2 {
                    e.count_m2_semaev(r, &prefix)
                } else {
                    e.count_m3_semaev(r, &prefix)
                };
                let (_, ds) = e.count_dp(r, m, &prefix);
                a.sem_quad += ss.quadratic_solves;
                a.sem_roots += ss.roots_seen;
                a.sem_adds += ss.group_adds;
                a.dp_adds += ds.group_adds;
                a.dp_trans += ds.dp_transitions;
                if p <= 251 {
                    let (_, bs) = e.count_brute(r, m, &prefix);
                    a.brute_tuples += bs.tuples_enumerated;
                }
            }
            let _ = writeln!(
                report,
                "agg p={} m={}: semaev quadratic_solves={} roots={} group_adds={} | dp group_adds={} transitions={} | brute tuples={}",
                p, m, a.sem_quad, a.sem_roots, a.sem_adds, a.dp_adds, a.dp_trans,
                if p <= 251 { a.brute_tuples.to_string() } else { "not_run".into() }
            );
            fit_inputs.entry(m).or_default().push((
                p as f64,
                a.sem_adds as f64,
                a.dp_adds as f64,
                a.sem_quad as f64,
                a.dp_trans as f64,
            ));
        }
    }
    let mut fits_json = Vec::new();
    for (m, rows) in fit_inputs {
        let n = rows.len() as f64;
        let lx: Vec<f64> = rows.iter().map(|r| r.0.ln()).collect();
        let mx = lx.iter().sum::<f64>() / n;
        let fit = |idx: usize| -> f64 {
            let ly: Vec<f64> = rows
                .iter()
                .map(|r| {
                    let v = match idx {
                        1 => r.1,
                        2 => r.2,
                        3 => r.3,
                        4 => r.4,
                        _ => r.1,
                    };
                    v.max(1.0).ln()
                })
                .collect();
            let my = ly.iter().sum::<f64>() / n;
            let mut num = 0.0;
            let mut den = 0.0;
            for i in 0..rows.len() {
                num += (lx[i] - mx) * (ly[i] - my);
                den += (lx[i] - mx) * (lx[i] - mx);
            }
            num / den
        };
        let sem_exp = fit(1);
        let dp_exp = fit(2);
        let sem_quad_exp = fit(3);
        let dp_trans_exp = fit(4);
        let _ = writeln!(report, "fit m={}: semaev group-add exponent {:.4}, DP group-add exponent {:.4}; semaev quadratic-solve exponent {:.4}, DP transition exponent {:.4} ({} sizes)", m, sem_exp, dp_exp, sem_quad_exp, dp_trans_exp, rows.len());
        fits_json.push(format!("{{\"m\":{},\"semaev_group_add_exponent\":{:.6},\"dp_group_add_exponent\":{:.6},\"semaev_quadratic_solve_exponent\":{:.6},\"dp_transition_exponent\":{:.6},\"sizes\":{}}}", m, sem_exp, dp_exp, sem_quad_exp, dp_trans_exp, rows.len()));
    }

    println!("{}", report);
    println!("HARD CHECKS: {}", if hard_ok { "PASS" } else { "FAIL" });

    let json = format!(
        "{{\n  \"schema\": \"prime-field-cube-root-leads/v1\",\n  \"tier\": \"toy\",\n  \"hard_ok\": {},\n  \"panel\": [{}],\n  \"end_to_end\": [{}],\n  \"fits\": [{}],\n  \"cache_panel\": [{}],\n  \"general_panel\": [{}],\n  \"search_panel\": [{}],\n  \"notes\": [\"algebraic Semaev-chain oracle vs partial-sum DP and brute force; exact counts and recovery only; no speed or asymptotic claim\"]\n}}\n",
        hard_ok,
        rows_json.join(",\n    "),
        e2e_json.join(",\n    "),
        fits_json.join(",\n    "),
        cache_json.join(",\n    "),
        general_json.join(",\n    "),
        search_json.join(",\n    ")
    );
    std::fs::create_dir_all("runs").expect("runs dir");
    std::fs::write("runs/raw-result.json", &json).expect("write raw result");
    std::fs::write("runs/run-output-20261211.txt", &report).expect("write report");
    println!(
        "wrote runs/raw-result.json ({} bytes) and runs/run-output-20261211.txt",
        json.len()
    );
    if !hard_ok {
        std::process::exit(1);
    }
}
