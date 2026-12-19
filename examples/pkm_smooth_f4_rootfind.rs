//! **Smoother auxiliary curve for F4, and our rootfind oracle on the same
//! factor base.**
//!
//! For one `m = 2` PKM relation system on a mixed-degree Vélu chain at a
//! fixed composed degree `S ≈ p^{1/2}` (the PKM density condition), measure
//! (1) what the generic F4 does with the smoother chain (`∏ deg L_j = S`,
//! degrees = primes ≤ B, so `n_0 ≈ log_B(S)` tower levels — the lever of
//! `research/pkm_paper_faithful_20261124/B_LADDER.md`), and (2) what the
//! rootfind decomposition oracle (`rootfind-floor`, `m = 2`) does on the
//! same factor base (the tower's `V` lifted to the instance curve): charged
//! group additions per target, hit rate, exact witnesses.
//!
//! Usage:
//! ```text
//! pkm_smooth_f4_rootfind DEGREES XR DEGREE_BOUND BUDGET_S NTARGETS [SEED]
//! ```
//! e.g. `pkm_smooth_f4_rootfind 7,11,13 777777 24 120 16 1`
//! Prints one JSON object on stdout.

use crypto_lib::cryptanalysis::f4_fp::{self, F4Options, Ordering, Poly};
use crypto_lib::cryptanalysis::ic_boundary::{
    prime_instance_for, CountedGroup, FactorBase, GroupOps, OracleCounters, PrimeInstance,
    PrimePoint,
};
use crypto_lib::cryptanalysis::ic_framework::rootfind_floor::RootfindFloorOracle;
use crypto_lib::cryptanalysis::ic_framework::stages::{
    DecompositionOracle, InstanceCtx, Params,
};
use crypto_lib::cryptanalysis::pkm_smooth_tower as st;
use std::time::{Duration, Instant};

fn lift_abscissae(inst: &PrimeInstance, xs: &[u64]) -> Result<FactorBase<PrimePoint>, String> {
    let curve = &inst.curve;
    let p = curve.p;
    let (mut points, mut col_of, mut coef_of) = (Vec::new(), Vec::new(), Vec::new());
    let mut columns = 0usize;
    for &x in xs {
        let rhs = curve.rhs(x);
        if curve.legendre(rhs) < 0 {
            continue;
        }
        let Some(y) = curve.sqrt(rhs) else { continue };
        let pt = PrimePoint::affine(x, y.min(if y == 0 { 0 } else { p - y }));
        let neg = curve.neg(pt);
        points.push(pt);
        col_of.push(columns);
        coef_of.push(1);
        if neg != pt {
            points.push(neg);
            col_of.push(columns);
            coef_of.push(inst.r - 1);
        }
        columns += 1;
    }
    if columns == 0 {
        return Err("no abscissa of the tower carries a point".into());
    }
    FactorBase::from_column_map(
        format!("mixed PKM tower V lifted to the curve, {columns} columns"),
        points,
        col_of,
        coef_of,
        columns,
        |q| curve.key(q),
        |q| curve.key(&curve.neg(*q)),
        |q| q.x,
    )
}

fn main() {
    let a: Vec<String> = std::env::args().collect();
    if a.len() < 6 {
        eprintln!(
            "usage: pkm_smooth_f4_rootfind DEGREES XR DEGREE_BOUND BUDGET_S NTARGETS [SEED]"
        );
        std::process::exit(2);
    }
    let degrees: Vec<u64> = a[1]
        .split(',')
        .map(|x| x.parse().expect("degree"))
        .collect();
    let xr: u64 = a[2].parse().expect("xr");
    let deg_bound: u32 = a[3].parse().expect("degree_bound");
    let budget: u64 = a[4].parse().expect("budget_s");
    let ntargets: usize = a[5].parse().expect("ntargets");
    let seed: u64 = a.get(6).map(|s| s.parse().expect("seed")).unwrap_or(1);

    let inst = prime_instance_for(20, seed);
    let p = inst.curve.p;
    let s: u64 = degrees.iter().product();
    let n0 = degrees.len();

    // 1. auxiliary curve + mixed-degree Vélu tower (uncharged by the caller;
    //    the search count is recorded).
    let t_search = Instant::now();
    let found = st::search_aux_exact(p, s, seed, 400_000).expect("aux search");
    let search_s = t_search.elapsed().as_secs_f64();
    let tower = st::isogeny_tower_on(
        found.aux,
        found.order,
        found.q,
        &degrees,
        seed,
        found.curves_tried,
    )
    .expect("tower build");
    tower.verify().expect("tower verify");

    // 2. F4 on the PKM m=2 relation system.
    let target = st::Curve {
        p,
        a: inst.curve.a,
        b: inst.curve.b,
    };
    let (polys, n_vars) = st::relation_system_polys(&target, &tower, 2, xr);
    let input: Vec<Poly> = polys
        .iter()
        .map(|t| f4_fp::normalise(t, p, Ordering::Grevlex))
        .filter(|f| !f.is_empty())
        .collect();
    let opts = F4Options::new(Ordering::Grevlex, deg_bound)
        .with_budget(Duration::from_secs(budget));
    let t0 = Instant::now();
    let rep = f4_fp::f4(&input, n_vars, p, &opts);
    let f4_wall = t0.elapsed().as_secs_f64();
    let pure = |k: usize| {
        rep.basis.iter().any(|f| {
            f.first()
                .map(|(e, _)| e.iter().enumerate().all(|(i, &x)| (i == k) == (x > 0)))
                .unwrap_or(false)
        })
    };
    let zero_dim = rep.inconsistent || (0..n_vars).all(pure);

    // 3. Rootfind oracle on the same factor base: V lifted to the curve.
    let mut xs = tower.v.clone();
    xs.sort_unstable();
    let fb = lift_abscissae(&inst, &xs).expect("lift factor base");
    let ctx = InstanceCtx {
        group: &inst.curve,
        generator: inst.generator_point(),
        target: inst.generator_point(),
        r: inst.r,
        cofactor: inst.cofactor,
        group_order: inst.group_order,
        name: inst.name.clone(),
        field_degree: None,
    };
    let (_, params) = Params::parse_spec("rootfind-floor:m=2").unwrap();
    let mut oracle = RootfindFloorOracle::new(2, &inst);
    let mut prep_ops = GroupOps::default();
    oracle.prepare(&ctx, &fb, &params, &mut prep_ops).expect("rootfind prepare");
    let columns = fb.columns;
    let abscissae = fb.abscissae;
    let npoints = fb.points.len();

    let mut state: u64 = 0x9E37_79B9_7F4A_7C15 ^ seed.wrapping_mul(0x1047_29);
    let mut hits = 0u64;
    let mut adds_total = 0u64;
    let mut lookups_total = 0u64;
    let mut adds_max = 0u64;
    let mut witnesses_ok = true;
    for _ in 0..ntargets {
        state = state.wrapping_mul(6364136223846793005).wrapping_add(1442695040888963407);
        let k = 1 + state % (inst.r - 1);
        let mut scratch = GroupOps::default();
        let t = inst.curve.mul(&mut scratch, inst.generator_point(), k);
        let mut ops = GroupOps::default();
        let mut counters = OracleCounters::default();
        let w = oracle.decompose(&ctx, &fb, &mut ops, &mut counters, t);
        adds_total += ops.adds;
        adds_max = adds_max.max(ops.adds);
        lookups_total += counters.lookups;
        if let Some(idx) = w {
            hits += 1;
            let mut chk = GroupOps::default();
            let sum = inst.curve.add(&mut chk, fb.points[idx[0]], fb.points[idx[1]]);
            if sum != t {
                witnesses_ok = false;
            }
        }
    }

    println!(
        "{{\"p\":{p},\"r\":{},\"degrees\":\"{}\",\"S\":{s},\"n0\":{n0},\"n_vars\":{n_vars},\
\"degree_bound\":{deg_bound},\"solving_degree_max\":{},\"degree_reached\":{},\
\"max_cols\":{},\"max_rows\":{},\"steps\":{},\"inconsistent\":{},\"timed_out\":{},\
\"pairs_above_bound\":{},\"zero_dim\":{},\"basis_len\":{},\"f4_field_ops\":{},\"f4_ms\":{:.1},\"f4_wall_s\":{f4_wall:.2},\
\"aux_curves_tried\":{},\"aux_order\":{},\"search_s\":{search_s:.2},\
\"fb_columns\":{columns},\"fb_abscissae\":{abscissae},\"fb_points\":{npoints},\
\"rf_targets\":{ntargets},\"rf_hits\":{hits},\"rf_adds_total\":{adds_total},\
\"rf_adds_max\":{adds_max},\"rf_lookups_total\":{lookups_total},\
\"rf_witnesses_ok\":{witnesses_ok}}}",
        inst.r,
        a[1],
        rep.solving_degree_max,
        rep.degree_reached,
        rep.max_cols,
        rep.max_rows,
        rep.steps,
        rep.inconsistent,
        rep.timed_out,
        rep.pairs_above_bound,
        zero_dim,
        rep.basis.len(),
        rep.field_ops,
        rep.ms,
        found.curves_tried,
        found.order,
    );
}
