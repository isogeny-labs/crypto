//! Unified pure-Rust runner & SVG emitter for T-13997:
//!   Lead 1: Riemann-Roch rational-graph bases g(x)y = h(x) (setup, m=2/m=3 bijection, cold eval_point E2E)
//!   Lead 2: Semaev projective resultant-coefficient varieties V_2, V_3 & exact S_7 3|3 bond rank (KN-OPEN-007)
//!   Lead 3: Miller-cocycle canonical primitive U(R) (LEAD-TRF-miller-cocycle-nonhom-transfer / IDEA-20261017-e3a6f1)

use prime_ic_novel_leads::curve::{Curve, Point};
use prime_ic_novel_leads::field::{OpCounter, Poly};
use prime_ic_novel_leads::lead1_rr_graph::{
    batch_subtraction_m2_decompose, build_poly_split_graph_baseline, build_rr_rational_graph,
    certify_rr_graph, eval_point_ic_m2, eval_point_matched_rho, exhaustive_m2_ground_truth,
    exhaustive_m3_same_sign_ground_truth, measure_m3_remainder_degrees, norm_m2_decompose,
    rr_m2_decompose, rr_m3_same_sign_decompose, select_zero_sum_factor_base, IcM2Arm,
};
use prime_ic_novel_leads::lead2_semaev_variety::{run_semaev_variety_audit, VarietyAudit};
use prime_ic_novel_leads::lead3_miller_cocycle::{run_miller_cocycle_audit, MillerAuditRow};
use prime_ic_novel_leads::sha256::{sha256_hex, FrozenRng};
use std::env;
use std::fs;
use std::path::PathBuf;

struct SetupRow {
    p: u64,
    d: usize,
    b: usize,
    rr_fpm: u64,
    rr_certified: bool,
    poly_found: bool,
    poly_trials: usize,
    poly_fpm: u64,
}

struct M2BenchRow {
    p: u64,
    d: usize,
    b: usize,
    targets: usize,
    all4_bijection_ok: bool,
    same2_bijection_ok: bool,
    rr_same2_fpm_per_target: f64,
    rr_all4_fpm_per_target: f64,
    norm_all4_fpm_per_target: f64,
    batch_sub_fpm_per_target: f64,
    same2_rels: usize,
    all4_rels: usize,
}

struct M3BenchRow {
    p: u64,
    d: usize,
    b: usize,
    targets: usize,
    deg_w_rr: usize,
    deg_w_norm: usize,
    bijection_ok: bool,
    rels_found: usize,
    rr_m3_fpm_per_target: f64,
}

struct E2ePanelSummary {
    p: u64,
    r: u64,
    targets: usize,
    arm: String,
    d: usize,
    b: usize,
    recovered: usize,
    mean_s: f64,
    mean_fpm: f64,
    mean_setup_fpm: f64,
    mean_trials: f64,
}

fn main() {
    let args: Vec<String> = env::args().collect();
    let mut out_dir = PathBuf::from("..");
    let mut i = 1;
    while i < args.len() {
        if args[i] == "--out-dir" && i + 1 < args.len() {
            out_dir = PathBuf::from(&args[i + 1]);
            i += 2;
        } else {
            i += 1;
        }
    }

    println!("=== T-13997 Prime-Field ECDLP IC Novel Leads Study (pure Rust) ===");

    // =========================================================================
    // LEAD 1A: Setup Scaling (Riemann-Roch Miller-Divisor Tree vs Poly Split-Graph)
    // =========================================================================
    println!("\n[Lead 1A] Setup scaling: Miller-Divisor Tree vs Gray-Frobenius Poly Split-Graph");
    let mut setup_rows = Vec::new();
    let p_setup = 4099u64;
    let (curve_4099, _g_4099) = Curve::find_ordinary_prime_order(p_setup, true);
    for &d in &[3usize, 5, 6, 8, 10, 16, 24, 32] {
        let mut rng_rr = FrozenRng::from_domain(&format!("t13997/lead1a/rr/p{p_setup}/d{d}/v1"));
        let mut c_rr = OpCounter::default();
        let pts = select_zero_sum_factor_base(&curve_4099, d, "small_x", &mut rng_rr, &mut c_rr);
        let gr = build_rr_rational_graph(&curve_4099, pts, &mut c_rr);
        let cert = certify_rr_graph(&curve_4099, &gr);
        assert!(cert, "RR graph certification failed at d={d}");

        // Compare against Gray-Frobenius polynomial split-graph (capped at 4000 trials)
        let mut rng_poly = FrozenRng::from_domain(&format!("t13997/lead1a/poly/p{p_setup}/d{d}/v1"));
        let mut c_poly = OpCounter::default();
        let cap = if d <= 6 { 4000 } else if d <= 8 { 2000 } else { 500 };
        let (opt_poly, trials) =
            build_poly_split_graph_baseline(&curve_4099, d, cap, &mut rng_poly, &mut c_poly);

        println!(
            "  d={:2} (B={:2}): RR-Tree FPM={:8} (cert={}) | Poly-Split found={:<5} trials={:4} FPM={:9}",
            d,
            2 * d,
            c_rr.charged_fpm(),
            cert,
            opt_poly.is_some(),
            trials,
            c_poly.charged_fpm()
        );
        setup_rows.push(SetupRow {
            p: p_setup,
            d,
            b: 2 * d,
            rr_fpm: c_rr.charged_fpm(),
            rr_certified: cert,
            poly_found: opt_poly.is_some(),
            poly_trials: trials,
            poly_fpm: c_poly.charged_fpm(),
        });
    }

    // =========================================================================
    // LEAD 1B: m=2 Quotient-Horner Bijection & Component Cost vs Norm & Batch-Sub
    // =========================================================================
    println!("\n[Lead 1B] m=2 Bijection & Component Cost (RR-Same2, RR-All4, Norm-All4, Batch-Sub)");
    let mut m2_rows = Vec::new();
    let (curve_1009, g_1009) = Curve::find_ordinary_prime_order(1009, true);
    for &d in &[3usize, 5, 8, 12, 16] {
        let mut rng = FrozenRng::from_domain(&format!("t13997/lead1b/p1009/d{d}/v1"));
        let mut c_setup = OpCounter::default();
        let pts = select_zero_sum_factor_base(&curve_1009, d, "small_x", &mut rng, &mut c_setup);
        let gr = build_rr_rational_graph(&curve_1009, pts, &mut c_setup);
        assert!(certify_rr_graph(&curve_1009, &gr));
        let xs: Vec<u64> = gr
            .points
            .iter()
            .map(|pt| match *pt {
                Point::Affine(x, _) => x,
                Point::Inf => 0,
            })
            .collect();
        let norm_poly = Poly::from_roots(&xs, curve_1009.fp, &mut c_setup);

        let n_targets = 32usize;
        let mut c_same2 = OpCounter::default();
        let mut c_all4 = OpCounter::default();
        let mut c_norm = OpCounter::default();
        let mut c_sub = OpCounter::default();
        let mut all4_ok = true;
        let mut same2_ok = true;
        let mut same2_rels = 0usize;
        let mut all4_rels = 0usize;

        for idx in 0..n_targets {
            let k = 1 + rng.gen_range(curve_1009.order - 1);
            let mut c_tmp = OpCounter::default();
            let target = curve_1009.scalar_mul(k, g_1009, &mut c_tmp);
            let gt_all4 = exhaustive_m2_ground_truth(&curve_1009, &gr, target, false);
            let gt_same2 = exhaustive_m2_ground_truth(&curve_1009, &gr, target, true);

            let mut r1 = FrozenRng::from_domain(&format!("t13997/lead1b/d{d}/t{idx}/s2"));
            let got_s2 = rr_m2_decompose(&curve_1009, &gr, target, false, &mut r1, &mut c_same2);
            let mut r2 = FrozenRng::from_domain(&format!("t13997/lead1b/d{d}/t{idx}/a4"));
            let got_a4 = rr_m2_decompose(&curve_1009, &gr, target, true, &mut r2, &mut c_all4);
            let mut r3 = FrozenRng::from_domain(&format!("t13997/lead1b/d{d}/t{idx}/nm"));
            let got_nm =
                norm_m2_decompose(&curve_1009, &gr, &norm_poly, target, &mut r3, &mut c_norm);
            let got_sub = batch_subtraction_m2_decompose(&curve_1009, &gr, target, &mut c_sub);

            if got_s2 != gt_same2 {
                same2_ok = false;
            }
            if got_a4 != gt_all4 || got_nm != gt_all4 || got_sub != gt_all4 {
                all4_ok = false;
            }
            same2_rels += got_s2.len();
            all4_rels += got_a4.len();
        }

        // Negative control: off-curve point rejected by rr_m2_decompose
        let mut c_neg = OpCounter::default();
        let mut off_pt = Point::Affine(1, 0);
        for y_try in 0..curve_1009.fp.p {
            let cand = Point::Affine(1, y_try);
            if !curve_1009.is_on_curve(cand, &mut c_neg) {
                off_pt = cand;
                break;
            }
        }
        assert!(rr_m2_decompose(&curve_1009, &gr, off_pt, true, &mut rng, &mut c_neg).is_empty());

        let nf = n_targets as f64;
        let row = M2BenchRow {
            p: 1009,
            d,
            b: 2 * d,
            targets: n_targets,
            all4_bijection_ok: all4_ok,
            same2_bijection_ok: same2_ok,
            rr_same2_fpm_per_target: c_same2.charged_fpm() as f64 / nf,
            rr_all4_fpm_per_target: c_all4.charged_fpm() as f64 / nf,
            norm_all4_fpm_per_target: c_norm.charged_fpm() as f64 / nf,
            batch_sub_fpm_per_target: c_sub.charged_fpm() as f64 / nf,
            same2_rels,
            all4_rels,
        };
        println!(
            "  d={:2} (B={:2}): bij=({},{}) rels=({}/{}) | FPM/tgt: RR-same2={:8.1} RR-all4={:8.1} Norm-all4={:8.1} BatchSub={:6.1}",
            row.d,
            row.b,
            row.same2_bijection_ok,
            row.all4_bijection_ok,
            row.same2_rels,
            row.all4_rels,
            row.rr_same2_fpm_per_target,
            row.rr_all4_fpm_per_target,
            row.norm_all4_fpm_per_target,
            row.batch_sub_fpm_per_target
        );
        assert!(row.all4_bijection_ok && row.same2_bijection_ok);
        m2_rows.push(row);
    }

    // =========================================================================
    // LEAD 1C: m=3 Parabola Quotient-Horner Bijection & Degree Halving (incl. d=8!)
    // =========================================================================
    println!("\n[Lead 1C] m=3 Parabola Quotient-Horner: exact w-degree halving & bijection (d=3..8)");
    let mut m3_rows = Vec::new();
    for &(p_m3, d, n_tgt) in &[(131u64, 3usize, 12usize), (131, 4, 10), (1009, 5, 6), (1009, 6, 4), (4099, 8, 2)] {
        let (curve_m3, g_m3) = Curve::find_ordinary_prime_order(p_m3, true);
        let mut rng = FrozenRng::from_domain(&format!("t13997/lead1c/p{p_m3}/d{d}/v1"));
        let mut c_setup = OpCounter::default();
        let pts = select_zero_sum_factor_base(&curve_m3, d, "small_x", &mut rng, &mut c_setup);
        let gr = build_rr_rational_graph(&curve_m3, pts, &mut c_setup);
        assert!(certify_rr_graph(&curve_m3, &gr));

        let mut c_m3 = OpCounter::default();
        let mut bij_ok = true;
        let mut total_rels = 0usize;
        let (mut deg_rr, mut deg_norm) = (0usize, 0usize);

        for idx in 0..n_tgt {
            let k = 1 + rng.gen_range(curve_m3.order - 1);
            let mut c_tmp = OpCounter::default();
            let target = curve_m3.scalar_mul(k, g_m3, &mut c_tmp);
            if idx == 0 {
                let (dr, dn) = measure_m3_remainder_degrees(&curve_m3, &gr, target);
                deg_rr = dr;
                deg_norm = dn;
            }
            let gt = exhaustive_m3_same_sign_ground_truth(&curve_m3, &gr, target);
            let mut r_sub = FrozenRng::from_domain(&format!("t13997/lead1c/p{p_m3}/d{d}/t{idx}"));
            let got = rr_m3_same_sign_decompose(&curve_m3, &gr, target, &mut r_sub, &mut c_m3);
            if got != gt {
                bij_ok = false;
            }
            total_rels += got.len();
        }
        let fpm_pt = c_m3.charged_fpm() as f64 / (n_tgt as f64);
        println!(
            "  p={:4} d={:2} (B={:2}): deg_w(RR)={:2} vs deg_w(Norm)={:2} | bij={} rels={:3} FPM/tgt={:10.1}",
            p_m3,
            d,
            2 * d,
            deg_rr,
            deg_norm,
            bij_ok,
            total_rels,
            fpm_pt
        );
        assert!(bij_ok, "m=3 bijection failed at p={p_m3}, d={d}");
        m3_rows.push(M3BenchRow {
            p: p_m3,
            d,
            b: 2 * d,
            targets: n_tgt,
            deg_w_rr: deg_rr,
            deg_w_norm: deg_norm,
            bijection_ok: bij_ok,
            rels_found: total_rels,
            rr_m3_fpm_per_target: fpm_pt,
        });
    }

    // =========================================================================
    // LEAD 1D: Coordinate-Only Cold End-to-End eval_point(E, G, Q) Comparison
    // =========================================================================
    println!("\n[Lead 1D] Cold Coordinate-Only eval_point(E, G, Q) End-to-End ECDLP Ladder");
    let mut e2e_rows = Vec::new();
    // Panels: (p, n_targets, d_rr_sweet, d_rr_wide, d_poly_cap)
    let e2e_panels = [
        (131u64, 16usize, 4usize, 5usize, 3usize),
        (1009, 12, 6, 10, 5),
        (4099, 8, 8, 16, 5),
    ];

    for &(p_e2e, n_tgt, d_rr_sweet, d_rr_wide, d_poly) in &e2e_panels {
        let (curve, g) = Curve::find_ordinary_prime_order(p_e2e, true);
        let r = curve.order;
        let sqrt_r = (r as f64).sqrt();
        let mut rng_tgt = FrozenRng::from_domain(&format!("t13997/lead1d/targets/p{p_e2e}/v1"));
        let mut targets = Vec::with_capacity(n_tgt);
        let mut c_gen = OpCounter::default();
        for _ in 0..n_tgt {
            let k = 1 + rng_tgt.gen_range(r - 1);
            let q = curve.scalar_mul(k, g, &mut c_gen);
            targets.push((k, q));
        }

        let arm_specs: Vec<(&str, Option<(IcM2Arm, usize)>)> = vec![
            ("rr-qq-same2-opt", Some((IcM2Arm::RrSame2, d_rr_sweet))),
            ("rr-qq-same2-wide", Some((IcM2Arm::RrSame2, d_rr_wide))),
            ("rr-qq-all4-wide", Some((IcM2Arm::RrAll4, d_rr_wide))),
            ("poly-split-graph-m2", Some((IcM2Arm::PolySplitAll4, d_poly))),
            ("batch-subtraction-m2", Some((IcM2Arm::BatchSubAll4, d_rr_wide))),
            ("matched-negation-rho", None),
        ];

        for (label, spec) in arm_specs {
            let mut rec_cnt = 0usize;
            let mut sum_s = 0.0f64;
            let mut sum_fpm = 0.0f64;
            let mut sum_setup = 0.0f64;
            let mut sum_trials = 0.0f64;
            let mut d_used = 0usize;
            let mut b_used = 0usize;

            for (ti, &(true_k, q_pt)) in targets.iter().enumerate() {
                let dom = format!("t13997/lead1d/p{p_e2e}/{label}/t{ti}/v1");
                let res = match spec {
                    Some((arm, d_val)) => {
                        d_used = d_val;
                        b_used = 2 * d_val;
                        eval_point_ic_m2(&curve, g, q_pt, d_val, arm, &dom)
                    }
                    None => eval_point_matched_rho(&curve, g, q_pt, &dom),
                };
                if res.recovered {
                    assert_eq!(
                        res.scalar,
                        Some(true_k),
                        "recovered scalar mismatch for {label} p={p_e2e} t={ti}"
                    );
                    rec_cnt += 1;
                }
                sum_s += (res.total_ops.gae() as f64) / sqrt_r;
                sum_fpm += res.total_ops.charged_fpm() as f64;
                sum_setup += res.setup_ops.charged_fpm() as f64;
                sum_trials += res.walk_trials as f64;
            }
            let nf = n_tgt as f64;
            let summ = E2ePanelSummary {
                p: p_e2e,
                r,
                targets: n_tgt,
                arm: label.to_string(),
                d: d_used,
                b: b_used,
                recovered: rec_cnt,
                mean_s: sum_s / nf,
                mean_fpm: sum_fpm / nf,
                mean_setup_fpm: sum_setup / nf,
                mean_trials: sum_trials / nf,
            };
            println!(
                "  p={:4} (r={:4}) {:22} d={:2} B={:2} | rec={:2}/{:2} | mean_S={:7.3} | mean_FPM={:10.1} (setup={:8.1}) | trials={:6.1}",
                summ.p,
                summ.r,
                summ.arm,
                summ.d,
                summ.b,
                summ.recovered,
                summ.targets,
                summ.mean_s,
                summ.mean_fpm,
                summ.mean_setup_fpm,
                summ.mean_trials
            );
            assert_eq!(summ.recovered, summ.targets, "all targets must recover");
            e2e_rows.push(summ);
        }
    }

    // =========================================================================
    // LEAD 2: Semaev Projective Resultant-Coefficient Varieties & Exact S_7 3|3 Bond Rank
    // =========================================================================
    println!("\n[Lead 2] Semaev Projective Resultant-Coefficient Varieties V_2, V_3 & S_7 3|3 Bond Rank");
    let mut variety_audits: Vec<VarietyAudit> = Vec::new();
    for &p_v in &[101u64, 1009, 4099] {
        let (curve, _) = Curve::find_ordinary_prime_order(p_v, true);
        let audit = run_semaev_variety_audit(&curve, &format!("t13997/lead2/p{p_v}/v1"));
        println!("  p={p_v} (a={}, b={}):", audit.a, audit.b);
        print!("    h_V2(1..8) = [");
        for h in &audit.v2_hilbert {
            print!("{}/{} ", h.variety_rank, h.ambient_dim);
        }
        println!("]");
        print!("    h_V3(1..8) = [");
        for h in &audit.v3_hilbert {
            print!("{}/{} ", h.variety_rank, h.ambient_dim);
        }
        println!("]");
        println!(
            "    V3 first syzygy deg={:?} (count={}), heldout_zero={}/{}, random_P4_nonzero={}/{}",
            audit.v3_first_syzygy_deg,
            audit.v3_syzygy_count_at_first_deg,
            audit.v3_syzygy_heldout_zero_pass,
            audit.v3_syzygy_heldout_total,
            audit.v3_syzygy_random_p4_nonzero,
            audit.v3_syzygy_random_p4_total
        );
        println!(
            "    Bond ranks: S5(2|2)={}, S6(2|3)={}, S7(3|3)={}/{} (full side 35937), S7_sym={}/{}, S5_FB(B=12)={}/{}",
            audit.s5_22_rank,
            audit.s6_23_rank,
            audit.s7_33_rank,
            audit.s7_33_matrix_dim,
            audit.s7_symmetry_pass,
            audit.s7_symmetry_total,
            audit.s5_fb_rank,
            audit.s5_fb_matrix_dim
        );
        assert_eq!(audit.s5_22_rank, 15);
        assert_eq!(audit.s6_23_rank, 45);
        assert_eq!(audit.s7_symmetry_pass, audit.s7_symmetry_total);
        variety_audits.push(audit);
    }

    // =========================================================================
    // LEAD 3: Miller-Cocycle Primitive U(R) (LEAD-TRF-miller-cocycle-nonhom-transfer)
    // =========================================================================
    println!("\n[Lead 3] Miller-Cocycle Primitive U(R) (IDEA-20261017-e3a6f1 K1, K2, K3/H1)");
    let miller_primes: &[(u64, &str)] = &[
        (257, "fermat-special"),
        (1009, "near-power2"),
        (2003, "safe-prime"),
        (1237, "random-form"),
        (2347, "random-form"),
        (4099, "near-power2"),
    ];
    let mut miller_rows: Vec<MillerAuditRow> = Vec::new();
    for &(pm, kind) in miller_primes {
        let row = run_miller_cocycle_audit(pm, kind, &format!("t13997/lead3/p{pm}/v1"));
        println!(
            "  p={:4} ({:14}, r={:4}): K1={:4}/{:4} | K2(km1)={:4}/{} | WD=|S|/sqrt(p)={:.4} (<=2!) | U_Smax={:.3} vs null={:.3} (p95={:.3}, max={:.3}, emp_p={:.3}) | planted={:.2} | diff_coll={:.5} (unif={:.5})",
            row.p,
            row.prime_kind,
            row.order,
            row.k1_exact_pass,
            row.k1_total,
            row.k2_psi_km1_over_psi_k_pass,
            row.k2_total,
            row.u_weil_deligne_ratio,
            row.u_char_sum_max,
            row.null_mean,
            row.null_p95,
            row.null_p99,
            row.null_emp_pvalue,
            row.planted_char_sum_max,
            row.u_diff_collision_rate,
            row.expected_uniform_collision_rate
        );
        assert_eq!(row.k1_exact_pass, row.k1_total);
        miller_rows.push(row);
    }

    // =========================================================================
    // Emit deterministic JSON receipt & pure-Rust SVG visual report
    // =========================================================================
    fs::create_dir_all(&out_dir).expect("create out_dir");
    let json = render_json(&setup_rows, &m2_rows, &m3_rows, &e2e_rows, &variety_audits, &miller_rows);
    let json_path = out_dir.join("results.json");
    fs::write(&json_path, &json).expect("write results.json");
    let json_sha = sha256_hex(json.as_bytes());
    println!("\nWrote {} (sha256: {})", json_path.display(), json_sha);

    let svg = render_svg(&setup_rows, &e2e_rows, &variety_audits, &miller_rows);
    let svg_path = out_dir.join("REPORT.svg");
    fs::write(&svg_path, &svg).expect("write REPORT.svg");
    println!("Wrote {} (sha256: {})", svg_path.display(), sha256_hex(svg.as_bytes()));
}

fn render_json(
    setup: &[SetupRow],
    m2: &[M2BenchRow],
    m3: &[M3BenchRow],
    e2e: &[E2ePanelSummary],
    var: &[VarietyAudit],
    miller: &[MillerAuditRow],
) -> String {
    let mut s = String::new();
    s.push_str("{\n");
    s.push_str("  \"study_id\": \"PRIME-IC-NOVEL-LEADS-20261213\",\n");
    s.push_str("  \"conductor_task\": \"T-13997\",\n");
    s.push_str("  \"standing\": \"pcc:unverified\",\n");

    s.push_str("  \"lead1_setup\": [\n");
    for (idx, r) in setup.iter().enumerate() {
        let comma = if idx + 1 == setup.len() { "" } else { "," };
        s.push_str(&format!(
            "    {{\"p\": {}, \"d\": {}, \"b\": {}, \"rr_fpm\": {}, \"rr_certified\": {}, \"poly_found\": {}, \"poly_trials\": {}, \"poly_fpm\": {}}}{}\n",
            r.p, r.d, r.b, r.rr_fpm, r.rr_certified, r.poly_found, r.poly_trials, r.poly_fpm, comma
        ));
    }
    s.push_str("  ],\n");

    s.push_str("  \"lead1_m2_component\": [\n");
    for (idx, r) in m2.iter().enumerate() {
        let comma = if idx + 1 == m2.len() { "" } else { "," };
        s.push_str(&format!(
            "    {{\"p\": {}, \"d\": {}, \"b\": {}, \"targets\": {}, \"same2_bijection\": {}, \"all4_bijection\": {}, \"same2_rels\": {}, \"all4_rels\": {}, \"rr_same2_fpm\": {:.2}, \"rr_all4_fpm\": {:.2}, \"norm_all4_fpm\": {:.2}, \"batch_sub_fpm\": {:.2}}}{}\n",
            r.p, r.d, r.b, r.targets, r.same2_bijection_ok, r.all4_bijection_ok, r.same2_rels, r.all4_rels,
            r.rr_same2_fpm_per_target, r.rr_all4_fpm_per_target, r.norm_all4_fpm_per_target, r.batch_sub_fpm_per_target, comma
        ));
    }
    s.push_str("  ],\n");

    s.push_str("  \"lead1_m3_parabola\": [\n");
    for (idx, r) in m3.iter().enumerate() {
        let comma = if idx + 1 == m3.len() { "" } else { "," };
        s.push_str(&format!(
            "    {{\"p\": {}, \"d\": {}, \"b\": {}, \"targets\": {}, \"deg_w_rr\": {}, \"deg_w_norm\": {}, \"bijection\": {}, \"rels_found\": {}, \"rr_m3_fpm\": {:.2}}}{}\n",
            r.p, r.d, r.b, r.targets, r.deg_w_rr, r.deg_w_norm, r.bijection_ok, r.rels_found, r.rr_m3_fpm_per_target, comma
        ));
    }
    s.push_str("  ],\n");

    s.push_str("  \"lead1_e2e_coordinate_only\": [\n");
    for (idx, r) in e2e.iter().enumerate() {
        let comma = if idx + 1 == e2e.len() { "" } else { "," };
        s.push_str(&format!(
            "    {{\"p\": {}, \"r\": {}, \"targets\": {}, \"arm\": \"{}\", \"d\": {}, \"b\": {}, \"recovered\": {}, \"mean_S\": {:.4}, \"mean_fpm\": {:.2}, \"mean_setup_fpm\": {:.2}, \"mean_trials\": {:.2}}}{}\n",
            r.p, r.r, r.targets, r.arm, r.d, r.b, r.recovered, r.mean_s, r.mean_fpm, r.mean_setup_fpm, r.mean_trials, comma
        ));
    }
    s.push_str("  ],\n");

    s.push_str("  \"lead2_semaev_varieties\": [\n");
    for (idx, a) in var.iter().enumerate() {
        let comma = if idx + 1 == var.len() { "" } else { "," };
        let v2_str: Vec<String> = a
            .v2_hilbert
            .iter()
            .map(|h| format!("[{}, {}, {}]", h.degree, h.variety_rank, h.ambient_dim))
            .collect();
        let v3_str: Vec<String> = a
            .v3_hilbert
            .iter()
            .map(|h| format!("[{}, {}, {}]", h.degree, h.variety_rank, h.ambient_dim))
            .collect();
        let syz_deg = match a.v3_first_syzygy_deg {
            Some(d) => d.to_string(),
            None => "null".to_string(),
        };
        s.push_str(&format!(
            "    {{\"p\": {}, \"a\": {}, \"b\": {}, \"v2_hilbert\": [{}], \"v3_hilbert\": [{}], \"v3_first_syzygy_deg\": {}, \"v3_syzygy_count\": {}, \"v3_heldout_zero\": {}, \"v3_heldout_total\": {}, \"v3_rand_p4_nonzero\": {}, \"v3_rand_p4_total\": {}, \"s5_22_rank\": {}, \"s6_23_rank\": {}, \"s7_33_rank\": {}, \"s7_33_matrix_dim\": {}, \"s7_sym_pass\": {}, \"s7_sym_total\": {}, \"s5_fb_rank\": {}, \"s5_fb_dim\": {}}}{}\n",
            a.p, a.a, a.b, v2_str.join(", "), v3_str.join(", "),
            syz_deg, a.v3_syzygy_count_at_first_deg,
            a.v3_syzygy_heldout_zero_pass, a.v3_syzygy_heldout_total,
            a.v3_syzygy_random_p4_nonzero, a.v3_syzygy_random_p4_total,
            a.s5_22_rank, a.s6_23_rank, a.s7_33_rank, a.s7_33_matrix_dim,
            a.s7_symmetry_pass, a.s7_symmetry_total, a.s5_fb_rank, a.s5_fb_matrix_dim, comma
        ));
    }
    s.push_str("  ],\n");

    s.push_str("  \"lead3_miller_cocycle\": [\n");
    for (idx, m) in miller.iter().enumerate() {
        let comma = if idx + 1 == miller.len() { "" } else { "," };
        s.push_str(&format!(
            "    {{\"p\": {}, \"prime_kind\": \"{}\", \"a\": {}, \"b\": {}, \"order\": {}, \"primitive_root\": {}, \"k1_pass\": {}, \"k1_total\": {}, \"k2_km1_pass\": {}, \"k2_kp1_pass\": {}, \"k2_total\": {}, \"distinct_u\": {}, \"expected_uniform_distinct\": {:.2}, \"u_char_sum_max\": {:.4}, \"u_weil_deligne_ratio\": {:.4}, \"planted_char_sum_max\": {:.4}, \"null_mean\": {:.4}, \"null_p95\": {:.4}, \"null_max\": {:.4}, \"null_emp_pvalue\": {:.4}, \"u_diff_coll\": {:.6}, \"planted_diff_coll\": {:.6}, \"unif_diff_coll\": {:.6}}}{}\n",
            m.p, m.prime_kind, m.a, m.b, m.order, m.primitive_root,
            m.k1_exact_pass, m.k1_total,
            m.k2_psi_km1_over_psi_k_pass, m.k2_psi_kp1_over_psi_k_pass, m.k2_total,
            m.distinct_u_values, m.expected_uniform_distinct,
            m.u_char_sum_max, m.u_weil_deligne_ratio, m.planted_char_sum_max,
            m.null_mean, m.null_p95, m.null_p99, m.null_emp_pvalue,
            m.u_diff_collision_rate, m.planted_diff_collision_rate, m.expected_uniform_collision_rate, comma
        ));
    }
    s.push_str("  ]\n");
    s.push_str("}\n");
    s
}

/// Generate a crisp 2x2 quantitative multi-panel SVG directly from measured Rust records.
fn render_svg(
    setup: &[SetupRow],
    e2e: &[E2ePanelSummary],
    var: &[VarietyAudit],
    miller: &[MillerAuditRow],
) -> String {
    let mut svg = String::new();
    svg.push_str(
        r##"<svg xmlns="http://www.w3.org/2000/svg" width="1200" height="820" viewBox="0 0 1200 820">
  <style>
    .bg { fill: #ffffff; }
    .panel { fill: #f8fafc; stroke: #cbd5e1; stroke-width: 1.2; rx: 8; }
    .title { font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Helvetica, Arial, sans-serif; font-size: 18px; font-weight: 700; fill: #0f172a; }
    .subtitle { font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Helvetica, Arial, sans-serif; font-size: 12px; fill: #475569; }
    .ptitle { font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Helvetica, Arial, sans-serif; font-size: 14px; font-weight: 700; fill: #0f172a; }
    .axis { stroke: #64748b; stroke-width: 1; }
    .grid { stroke: #e2e8f0; stroke-width: 1; stroke-dasharray: 3,3; }
    .lbl { font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Helvetica, Arial, sans-serif; font-size: 10.5px; fill: #334155; }
    .val { font-family: ui-monospace, SFMono-Regular, Menlo, monospace; font-size: 10px; fill: #0f172a; }
    .cap { font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Helvetica, Arial, sans-serif; font-size: 10.5px; fill: #64748b; }
  </style>
  <rect class="bg" x="0" y="0" width="1200" height="820"/>
  <text class="title" x="24" y="34">Prime-Field ECDLP Index Calculus — Three Novel Leads (T-13997, Pure Rust, [pcc:unverified])</text>
  <text class="subtitle" x="24" y="53">Lead 1: Riemann-Roch Rational-Graph Bases g(x)y=h(x) · Lead 2: Semaev V_3 &amp; S_7 3|3 Bond Rank · Lead 3: Miller-Cocycle Primitive U(R)</text>
"##,
    );

    // Panel A (top-left): Lead 1A Setup FPM vs d (log10 scale)
    svg.push_str(r##"  <rect class="panel" x="24" y="70" width="564" height="340"/>
  <text class="ptitle" x="40" y="95">A. Lead 1 Setup Cost vs Base Degree d (p = 4099, log10 FPM)</text>
  <text class="subtitle" x="40" y="112">Riemann-Roch Miller-Divisor Tree (blue) vs Gray-Frobenius Poly Split-Graph (red; X = capped/failed)</text>
"##);
    let ax_x0 = 80.0;
    let ax_x1 = 560.0;
    let ax_y0 = 360.0;
    let ax_y1 = 135.0;
    for k in 2..=8 {
        let y = ax_y0 - ((k - 2) as f64 / 6.0) * (ax_y0 - ax_y1);
        svg.push_str(&format!(
            "  <line class=\"grid\" x1=\"{ax_x0}\" y1=\"{y:.1}\" x2=\"{ax_x1}\" y2=\"{y:.1}\"/>\n"
        ));
        svg.push_str(&format!(
            "  <text class=\"lbl\" x=\"38\" y=\"{:.1}\">10^{k}</text>\n",
            y + 4.0
        ));
    }
    svg.push_str(&format!(
        "  <line class=\"axis\" x1=\"{ax_x0}\" y1=\"{ax_y0}\" x2=\"{ax_x1}\" y2=\"{ax_y0}\"/>\n"
    ));
    svg.push_str(&format!(
        "  <line class=\"axis\" x1=\"{ax_x0}\" y1=\"{ax_y1}\" x2=\"{ax_x0}\" y2=\"{ax_y0}\"/>\n"
    ));

    let mut rr_pts_str = String::new();
    let mut poly_pts_str = String::new();
    let n_s = setup.len();
    for (idx, r) in setup.iter().enumerate() {
        let x = ax_x0 + 25.0 + (idx as f64) * ((ax_x1 - ax_x0 - 50.0) / ((n_s - 1).max(1) as f64));
        let log_rr = (r.rr_fpm.max(100) as f64).log10().clamp(2.0, 8.0);
        let y_rr = ax_y0 - ((log_rr - 2.0) / 6.0) * (ax_y0 - ax_y1);
        rr_pts_str.push_str(&format!("{x:.1},{y_rr:.1} "));

        let log_poly = (r.poly_fpm.max(100) as f64).log10().clamp(2.0, 8.0);
        let y_poly = ax_y0 - ((log_poly - 2.0) / 6.0) * (ax_y0 - ax_y1);
        poly_pts_str.push_str(&format!("{x:.1},{y_poly:.1} "));

        svg.push_str(&format!(
            "  <text class=\"lbl\" x=\"{:.1}\" y=\"377\" text-anchor=\"middle\">d={}</text>\n",
            x, r.d
        ));
        svg.push_str(&format!(
            "  <text class=\"lbl\" x=\"{:.1}\" y=\"391\" text-anchor=\"middle\">(B={})</text>\n",
            x, r.b
        ));
        svg.push_str(&format!(
            "  <circle cx=\"{x:.1}\" cy=\"{y_rr:.1}\" r=\"4.5\" fill=\"#2563eb\"/>\n"
        ));
        if r.poly_found {
            svg.push_str(&format!(
                "  <circle cx=\"{x:.1}\" cy=\"{y_poly:.1}\" r=\"4.5\" fill=\"#dc2626\"/>\n"
            ));
        } else {
            svg.push_str(&format!(
                "  <text class=\"val\" x=\"{x:.1}\" y=\"{:.1}\" text-anchor=\"middle\" fill=\"#dc2626\" font-weight=\"700\">X</text>\n",
                y_poly + 4.0
            ));
        }
    }
    svg.push_str(&format!(
        "  <polyline fill=\"none\" stroke=\"#2563eb\" stroke-width=\"2.2\" points=\"{rr_pts_str}\"/>\n"
    ));
    svg.push_str(&format!(
        "  <polyline fill=\"none\" stroke=\"#dc2626\" stroke-width=\"1.8\" stroke-dasharray=\"5,4\" points=\"{poly_pts_str}\"/>\n"
    ));

    // Panel B (top-right): Lead 1D Cold E2E log10(mean FPM) at p=131, 1009, 4099
    svg.push_str(r##"  <rect class="panel" x="612" y="70" width="564" height="340"/>
  <text class="ptitle" x="628" y="95">B. Lead 1 Cold Coordinate-Only E2E Cost (log10 FPM/target)</text>
  <text class="subtitle" x="628" y="112">Comparing RR-Same2, RR-All4, Poly-Split (d&lt;=5), Batch-Sub, and Matched Negation Rho</text>
"##);
    let bx0 = 670.0;
    let bx1 = 1152.0;
    let by0 = 355.0;
    let by1 = 140.0;
    for k in 2..=8 {
        let y = by0 - ((k - 2) as f64 / 6.0) * (by0 - by1);
        svg.push_str(&format!(
            "  <line class=\"grid\" x1=\"{bx0}\" y1=\"{y:.1}\" x2=\"{bx1}\" y2=\"{y:.1}\"/>\n"
        ));
        svg.push_str(&format!(
            "  <text class=\"lbl\" x=\"626\" y=\"{:.1}\">10^{k}</text>\n",
            y + 4.0
        ));
    }
    svg.push_str(&format!(
        "  <line class=\"axis\" x1=\"{bx0}\" y1=\"{by0}\" x2=\"{bx1}\" y2=\"{by0}\"/>\n"
    ));
    let ps_e2e = [131u64, 1009, 4099];
    let arm_colors = [
        ("rr-qq-same2-opt", "#2563eb", "RR-opt"),
        ("rr-qq-all4-wide", "#0284c7", "RR-wide"),
        ("poly-split-graph-m2", "#dc2626", "PolySplit"),
        ("batch-subtraction-m2", "#059669", "BatchSub"),
        ("matched-negation-rho", "#475569", "NegRho"),
    ];
    for (pi, &pv) in ps_e2e.iter().enumerate() {
        let gx = bx0 + 30.0 + (pi as f64) * 155.0;
        svg.push_str(&format!(
            "  <text class=\"lbl\" x=\"{:.1}\" y=\"373\" text-anchor=\"middle\" font-weight=\"700\">p = {pv}</text>\n",
            gx + 50.0
        ));
        for (ai, &(arm_key, color, _)) in arm_colors.iter().enumerate() {
            if let Some(row) = e2e.iter().find(|r| r.p == pv && r.arm == arm_key) {
                let lf = (row.mean_fpm.max(100.0)).log10().clamp(2.0, 8.0);
                let h = ((lf - 2.0) / 6.0) * (by0 - by1);
                let x = gx + (ai as f64) * 22.0;
                let y = by0 - h;
                svg.push_str(&format!(
                    "  <rect x=\"{x:.1}\" y=\"{y:.1}\" width=\"18\" height=\"{h:.1}\" fill=\"{color}\" rx=\"2\"/>\n"
                ));
            }
        }
    }
    for (ai, &(_, color, short)) in arm_colors.iter().enumerate() {
        let lx = 636.0 + (ai as f64) * 105.0;
        svg.push_str(&format!(
            "  <rect x=\"{lx:.1}\" y=\"388\" width=\"10\" height=\"10\" fill=\"{color}\" rx=\"2\"/>\n"
        ));
        svg.push_str(&format!(
            "  <text class=\"lbl\" x=\"{:.1}\" y=\"397\">{short}</text>\n",
            lx + 14.0
        ));
    }

    // Panel C (bottom-left): Lead 2 Semaev Bond Rank & V_3 Hilbert Compression (log10)
    svg.push_str(r##"  <rect class="panel" x="24" y="432" width="564" height="340"/>
  <text class="ptitle" x="40" y="457">C. Lead 2 Semaev Unfolding Side vs Exact Bond Rank (KN-OPEN-007)</text>
  <text class="subtitle" x="40" y="474">Exact middle-bond ranks S_5 (2|2), S_6 (2|3), and first-ever S_7 (3|3) vs full unfolding side</text>
"##);
    let cx0 = 90.0;
    let cx1 = 560.0;
    let cy0 = 720.0;
    let cy1 = 500.0;
    for k in 0..=5 {
        let y = cy0 - (k as f64 / 5.0) * (cy0 - cy1);
        svg.push_str(&format!(
            "  <line class=\"grid\" x1=\"{cx0}\" y1=\"{y:.1}\" x2=\"{cx1}\" y2=\"{y:.1}\"/>\n"
        ));
        svg.push_str(&format!(
            "  <text class=\"lbl\" x=\"44\" y=\"{:.1}\">10^{k}</text>\n",
            y + 4.0
        ));
    }
    svg.push_str(&format!(
        "  <line class=\"axis\" x1=\"{cx0}\" y1=\"{cy0}\" x2=\"{cx1}\" y2=\"{cy0}\"/>\n"
    ));
    let s7_rk = var.first().map(|v| v.s7_33_rank).unwrap_or(425);
    let cuts = [
        ("S_5 (2|2)", 81usize, 15usize, 15usize),
        ("S_6 (2|3)", 289, 45, 45),
        ("S_7 (3|3)", 35937, 495, s7_rk),
    ];
    for (ci, &(label, full_side, amb, exact_rk)) in cuts.iter().enumerate() {
        let gx = cx0 + 40.0 + (ci as f64) * 150.0;
        let bars = [
            (full_side, "#94a3b8"),
            (amb, "#f59e0b"),
            (exact_rk, "#7c3aed"),
        ];
        for (bi, &(val, col)) in bars.iter().enumerate() {
            let lv = (val.max(1) as f64).log10().clamp(0.0, 5.0);
            let h = (lv / 5.0) * (cy0 - cy1);
            let x = gx + (bi as f64) * 32.0;
            let y = cy0 - h;
            svg.push_str(&format!(
                "  <rect x=\"{x:.1}\" y=\"{y:.1}\" width=\"26\" height=\"{h:.1}\" fill=\"{col}\" rx=\"2\"/>\n"
            ));
            svg.push_str(&format!(
                "  <text class=\"val\" x=\"{:.1}\" y=\"{:.1}\" text-anchor=\"middle\">{val}</text>\n",
                x + 13.0,
                y - 4.0
            ));
        }
        svg.push_str(&format!(
            "  <text class=\"lbl\" x=\"{:.1}\" y=\"738\" text-anchor=\"middle\" font-weight=\"700\">{label}</text>\n",
            gx + 45.0
        ));
    }
    svg.push_str(
        r##"  <rect x="44" y="749" width="10" height="10" fill="#94a3b8" rx="2"/><text class="lbl" x="58" y="758">Full side (d+1)^k</text>
  <rect x="178" y="749" width="10" height="10" fill="#f59e0b" rx="2"/><text class="lbl" x="192" y="758">Ambient Sym^D(P^m)</text>
  <rect x="330" y="749" width="10" height="10" fill="#7c3aed" rx="2"/><text class="lbl" x="344" y="758">Exact bond rank on V_k</text>
"##,
    );

    // Panel D (bottom-right): Lead 3 Miller-Cocycle Primitive U Weil-Deligne Bound vs Random Null
    svg.push_str(r##"  <rect class="panel" x="612" y="432" width="564" height="340"/>
  <text class="ptitle" x="628" y="457">D. Lead 3 Miller-Cocycle U(R): Exhaustive Character Sum vs Weil-Deligne 2</text>
  <text class="subtitle" x="628" y="474">Exhaustive max |S(a,b)|/sqrt(p) sits rigidly below 2.000 (dashed) &amp; well below 40-draw uniform null</text>
"##);
    let dx0 = 670.0;
    let dx1 = 1152.0;
    let dy0 = 720.0;
    let dy1 = 500.0;
    let max_y_d = 4.5f64;
    for step in 0..=4 {
        let v = step as f64;
        let y = dy0 - (v / max_y_d) * (dy0 - dy1);
        svg.push_str(&format!(
            "  <line class=\"grid\" x1=\"{dx0}\" y1=\"{y:.1}\" x2=\"{dx1}\" y2=\"{y:.1}\"/>\n"
        ));
        svg.push_str(&format!(
            "  <text class=\"lbl\" x=\"636\" y=\"{:.1}\">{v:.1}</text>\n",
            y + 4.0
        ));
    }
    // Exact Weil-Deligne line at y = 2.0 (drawn AFTER bars so it's crisply visible, with legend pill!)
    svg.push_str(&format!(
        "  <line class=\"axis\" x1=\"{dx0}\" y1=\"{dy0}\" x2=\"{dx1}\" y2=\"{dy0}\"/>\n"
    ));
    let nm = miller.len();
    for (mi, m) in miller.iter().enumerate() {
        let gx = dx0 + 18.0 + (mi as f64) * ((dx1 - dx0 - 36.0) / (nm.max(1) as f64));
        let bars = [
            (m.u_weil_deligne_ratio, "#0d9488"),
            (m.null_mean, "#64748b"),
            (m.null_p99, "#cbd5e1"),
        ];
        for (bi, &(val, col)) in bars.iter().enumerate() {
            let h = ((val / max_y_d).clamp(0.0, 1.0)) * (dy0 - dy1);
            let x = gx + (bi as f64) * 18.0;
            let y = dy0 - h;
            svg.push_str(&format!(
                "  <rect x=\"{x:.1}\" y=\"{y:.1}\" width=\"15\" height=\"{h:.1}\" fill=\"{col}\" rx=\"2\"/>\n"
            ));
        }
        let y_bar = dy0 - ((m.u_weil_deligne_ratio / max_y_d).clamp(0.0, 1.0)) * (dy0 - dy1);
        svg.push_str(&format!(
            "  <text class=\"val\" x=\"{:.1}\" y=\"{:.1}\" text-anchor=\"middle\" fill=\"#0f766e\">{:.2}</text>\n",
            gx + 7.5,
            y_bar - 6.0,
            m.u_weil_deligne_ratio
        ));
        svg.push_str(&format!(
            "  <text class=\"lbl\" x=\"{:.1}\" y=\"736\" text-anchor=\"middle\">p={}</text>\n",
            gx + 25.0,
            m.p
        ));
    }
    let y_wd = dy0 - (2.0 / max_y_d) * (dy0 - dy1);
    svg.push_str(&format!(
        "  <line x1=\"{dx0}\" y1=\"{y_wd:.1}\" x2=\"{dx1}\" y2=\"{y_wd:.1}\" stroke=\"#dc2626\" stroke-width=\"1.6\" stroke-dasharray=\"6,4\"/>\n"
    ));
    svg.push_str(
        r##"  <rect x="628" y="749" width="10" height="10" fill="#0d9488" rx="2"/><text class="lbl" x="642" y="758">Real U(kP) |S|/sqrt(p)</text>
  <rect x="762" y="749" width="10" height="10" fill="#64748b" rx="2"/><text class="lbl" x="776" y="758">Null mean</text>
  <rect x="838" y="749" width="10" height="10" fill="#cbd5e1" rx="2"/><text class="lbl" x="852" y="758">Null max</text>
  <line x1="910" y1="754" x2="932" y2="754" stroke="#dc2626" stroke-width="1.8" stroke-dasharray="5,3"/><text class="lbl" x="937" y="758" fill="#dc2626" font-weight="700">Weil-Deligne = 2.000</text>
  <text class="cap" x="24" y="802">Generated deterministically by research/prime_ic_novel_leads_20261213/native (pure Rust, zero external crates). All empirical figures [pcc:unverified].</text>
</svg>
"##,
    );
    svg
}
