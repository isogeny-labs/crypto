use prime_pdp_cold_2_24::*;
use std::fmt::Write as _;

/// Next prime at or above `start` (trial division; toy-tier sizes only).
fn next_prime(start: u64) -> u64 {
    let mut x = if start % 2 == 0 { start + 1 } else { start };
    loop {
        if is_prime(x) {
            return x;
        }
        x += 2;
    }
}

fn med(v: &Vec<u64>) -> u64 {
    let mut s = v.clone();
    s.sort();
    s[s.len() / 2]
}

/// Crossover: smallest N with construction + cumulative arm queries below
/// rho's cumulative. Measured on cumulative sums, not modeled.
fn crossover(constr: u64, arm: &Vec<u64>, rho: &Vec<u64>) -> Option<usize> {
    let mut cum_arm = constr;
    let mut cum_rho = 0u64;
    for (i, (&a, &rq)) in arm.iter().zip(rho).enumerate() {
        cum_arm += a;
        cum_rho += rq;
        if cum_arm < cum_rho {
            return Some(i + 1);
        }
    }
    None
}

fn main() {
    let mut report = String::new();
    let mut hard_ok = true;

    // ---- curve at 2^24 (exact order counting, ~83s) -----------------------
    let Some((c, n, g)) = prime_order_curve(next_prime(1u64 << 24)) else {
        let _ = writeln!(report, "no prime-order curve at 2^24 (gap)");
        println!("{}", report);
        std::process::exit(1);
    };
    let _ = writeln!(report, "curve: p={} prime order n={}", c.p, n);

    // ---- box + split table (density-1 regime) -----------------------------
    let root = ((n as f64).powf(0.25)) as u64;
    let b0 = (root * 4).min(c.p);
    let e = Engine::with_b(c, b0);
    let m = 4usize;
    let split = build_split_table(&e, m);
    let constr_adds = split.stats.group_adds;
    let box_points: Vec<Pt> = (0..e.b).flat_map(|x| e.by_x[x as usize].clone()).collect();
    let _ = writeln!(
        report,
        "box b={} cols={} table construction adds={}",
        b0,
        box_points.len(),
        constr_adds
    );

    // ---- cold single target: both table arms vs rho -----------------------
    let t1 = c.mul(1, Some(g)).unwrap();
    let budget = 200_000_000u64;
    let (ans, st) = split.query(t1);
    let cold_split = constr_adds + st.group_adds;
    let cold_split_found = ans.is_some();
    let (ans2, st2) = lazy_both_query(&c, &box_points, m, t1, budget, 60_000_000);
    let cold_lazy = constr_adds + st2.group_adds;
    let cold_lazy_found = ans2.is_some();
    let (rho_opt, rho_st) = rho_dlog(&c, g, t1, n);
    let cold_rho = rho_st.group_adds;
    let cold_rho_ok = rho_opt.is_some();
    hard_ok &= cold_split_found && cold_lazy_found && cold_rho_ok;
    let _ = writeln!(
        report,
        "cold single target: split {} (found={}) lazy {} (found={}) vs rho {} (solved={})",
        cold_split, cold_split_found, cold_lazy, cold_lazy_found, cold_rho, cold_rho_ok
    );

    // ---- batch: both table arms vs rho on the same targets ----------------
    let mut x = 0x2026_1213u64;
    let mut targets: Vec<Pt> = Vec::new();
    while targets.len() < 300 {
        x = x
            .wrapping_mul(6364136223846793005)
            .wrapping_add(1442695040888963407);
        let xx = x % c.p;
        let pts = c.points_with_x(xx);
        if !pts.is_empty() {
            targets.push(pts[0]);
        }
    }
    let mut split_q_adds = Vec::new();
    let mut lazy_q_adds = Vec::new();
    let mut rho_q_adds = Vec::new();
    let mut s_found = 0usize;
    let mut l_found = 0usize;
    let mut r_found = 0usize;
    for &r in &targets {
        let (a, st) = split.query(r);
        split_q_adds.push(st.group_adds);
        s_found += a.is_some() as usize;
        let (b, st3) = lazy_both_query(&c, &box_points, m, r, budget, 60_000_000);
        lazy_q_adds.push(st3.group_adds);
        l_found += b.is_some() as usize;
        let (opt, st2) = rho_dlog(&c, g, r, n);
        rho_q_adds.push(st2.group_adds);
        r_found += opt.is_some() as usize;
    }
    let split_per = med(&split_q_adds);
    let lazy_per = med(&lazy_q_adds);
    let rho_per = med(&rho_q_adds);
    let _ = writeln!(
        report,
        "batch medians: split query {} lazy query {} rho {} (found {}/{}, {}/{}, {}/{})",
        split_per,
        lazy_per,
        rho_per,
        s_found,
        targets.len(),
        l_found,
        targets.len(),
        r_found,
        targets.len()
    );

    let cx_split = crossover(constr_adds, &split_q_adds, &rho_q_adds);
    let cx_lazy = crossover(constr_adds, &lazy_q_adds, &rho_q_adds);
    let _ = writeln!(
        report,
        "crossover: split arm N={:?} | lazy arm N={:?} (within 300 targets)",
        cx_split, cx_lazy
    );
    // The split arm must cross within the window (its per-target query is
    // below rho's); the lazy arm's crossing is reported, not required.
    hard_ok &= cx_split.is_some();

    println!("{}", report);
    println!("HARD CHECKS: {}", if hard_ok { "PASS" } else { "FAIL" });

    let json = format!(
        "{{\n  \"schema\": \"prime-pdp-cold-2-24/v1\",\n  \"tier\": \"mid\",\n  \"hard_ok\": {},\n  \"p\": {},\n  \"prime_order\": {},\n  \"b\": {},\n  \"table_construction\": {},\n  \"cold_split\": {},\n  \"cold_lazy\": {},\n  \"cold_rho\": {},\n  \"batch_split_query_median\": {},\n  \"batch_lazy_query_median\": {},\n  \"batch_rho_median\": {},\n  \"crossover_split_n\": {},\n  \"crossover_lazy_n\": {},\n  \"notes\": [\"cold single-target PDP at 2^24: both table arms vs matched rho\", \"crossovers measured on cumulative sums, not modeled\", \"every decomposition re-checked by exact group law\", \"group-addition units only\"]\n}}\n",
        hard_ok,
        c.p, n, b0, constr_adds, cold_split, cold_lazy, cold_rho,
        split_per, lazy_per, rho_per,
        cx_split.unwrap_or(0), cx_lazy.unwrap_or(0)
    );
    std::fs::create_dir_all("runs").unwrap();
    std::fs::write("runs/raw-result.json", json).unwrap();
    if !hard_ok {
        std::process::exit(1);
    }
}
