//! Bounded, single-public-target integration. Timings/counters are diagnostics.
//! Production uses the unchanged qualified collector; tests inject responses.
use auxiliary_rr5_adapter::{AuxiliaryBase, Presentation};
use auxiliary_rr5_collector::{collect, Collection, Limits};
use auxiliary_two_isogeny::{Chain, Curve as ReplayCurve, Point as ReplayPoint};
use crypto_lib::cryptanalysis::f4_fp;
use prime31_algebraic_ic::{check_curve, Arithmetic, Curve, Point};
use prime31_four_summand::relation_adapter::RelationAdapter;
use serde::{Deserialize, Serialize};
use serde_json::{json, Value};
use std::collections::BTreeMap;
use std::io::{self, Read, Write};
use std::time::{Duration, Instant};

const SCHEMA: &str = "auxiliary-rr5-accounting/v1";
const DEPENDENCY: &str = env!("AUX_COLLECTOR_REVISION");
const INTEGRATION: &str = env!("AUX_INTEGRATION_REVISION");
const MAX_BYTES: u64 = 65_536;
// A single bounded system plus its assignments fits this output limit. The
// event is serialized before writing, so oversize output leaves a valid prefix.
const EVENT_CAP: usize = 32 << 20;
const PHASES: [&str; 8] = [
    "input_validation",
    "base_setup",
    "consumer_setup",
    "mask_generation",
    "collection",
    "consume_relations",
    "independent_replay",
    "record_emission",
];

#[derive(Clone, Debug, Deserialize, Serialize)]
#[serde(deny_unknown_fields)]
struct CurveInput {
    p: u64,
    a: u64,
    b: u64,
    n: u64,
    g: (u64, u64),
}
impl CurveInput {
    fn native(&self) -> Curve {
        Curve {
            p: self.p,
            a: self.a,
            b: self.b,
            n: self.n,
            g: self.g,
        }
    }
}
#[derive(Clone, Debug, Deserialize, Serialize)]
#[serde(deny_unknown_fields)]
struct AuxiliaryInput {
    generator: (u64, u64),
    anchor: (u64, u64),
    depth: usize,
}
#[derive(Clone, Copy, Debug, Deserialize, Serialize)]
#[serde(rename_all = "snake_case")]
enum Form {
    Dense,
    Chained,
}
impl Form {
    fn native(self) -> Presentation {
        match self {
            Self::Dense => Presentation::Dense,
            Self::Chained => Presentation::Chained,
        }
    }
}
#[derive(Clone, Debug, Deserialize, Serialize)]
#[serde(deny_unknown_fields)]
struct InputLimits {
    total_budget_ms: u64,
    query_budget_ms: u64,
    max_attempts: usize,
    max_terms: usize,
    max_assignments: usize,
}
#[derive(Clone, Debug, Deserialize, Serialize)]
#[serde(deny_unknown_fields)]
struct Request {
    schema: String,
    curve: CurveInput,
    auxiliary: AuxiliaryInput,
    #[serde(deserialize_with = "required_point")]
    target: Point,
    presentation: Form,
    seed: u64,
    limits: InputLimits,
}
fn required_point<'de, D: serde::Deserializer<'de>>(d: D) -> Result<Point, D::Error> {
    Option::deserialize(d)
}
fn read_request(reader: impl Read) -> Result<Request, String> {
    let mut bytes = Vec::new();
    reader
        .take(MAX_BYTES + 1)
        .read_to_end(&mut bytes)
        .map_err(|e| e.to_string())?;
    if bytes.len() as u64 > MAX_BYTES {
        return Err("request exceeds 65536 bytes".into());
    }
    serde_json::from_slice(&bytes).map_err(|e| format!("request JSON: {e}"))
}
fn validate(r: &Request) -> Result<Arithmetic, String> {
    // The pinned getter can silently become thread-local through this flag.
    // This driver promises isolated process-wide deltas, including worker work.
    if std::env::var("F4_FP_THREAD_OPS").as_deref() == Ok("1") {
        return Err("F4_FP_THREAD_OPS=1 is unsupported; process-wide F4 counters required".into());
    }
    if r.schema != "auxiliary-rr5-accounting-request/v1" {
        return Err("unsupported schema".into());
    }
    if !matches!(r.curve.p, 7 | 31 | 127 | 8191) {
        return Err("only public toy fields F7, F31, F127 and F8191 are supported".into());
    }
    let l = &r.limits;
    if !(1..=60_000).contains(&l.total_budget_ms)
        || !(1..=l.total_budget_ms).contains(&l.query_budget_ms)
        || !(1..=32).contains(&l.max_attempts)
        || !(1..=20_000).contains(&l.max_terms)
        || !(1..=256).contains(&l.max_assignments)
    {
        return Err("invalid bounded run limits".into());
    }
    let mut ar = Arithmetic::default();
    check_curve(r.curve.native(), &mut ar)?;
    if !ar.on_curve(r.curve.native(), r.target) {
        return Err("invalid public target".into());
    }
    Ok(ar)
}
fn base(r: &Request) -> Result<AuxiliaryBase, String> {
    let e = ReplayCurve::auxiliary(r.curve.p)?;
    let a = &r.auxiliary;
    let chain = Chain::new(r.curve.p, e.point(a.generator.0, a.generator.1)?, a.depth)?;
    let b = AuxiliaryBase::new(r.curve.native(), &chain, e.point(a.anchor.0, a.anchor.1)?)?;
    if b.points().is_empty() || b.points().len() > 16 {
        return Err("requires one through sixteen actual base points".into());
    }
    Ok(b)
}
fn independent_replay(c: Curve, q: Point, d: u64) -> Result<bool, String> {
    let e = ReplayCurve::new(c.p, 0, c.a as i64, c.b as i64)?;
    let q = match q {
        Some((x, y)) => e.point(x, y)?,
        None => ReplayPoint::infinity(),
    };
    Ok(d < c.n && e.multiply(d, e.point(c.g.0, c.g.1)?)? == q)
}

struct Ledger {
    start: Instant,
    phases: BTreeMap<&'static str, u64>,
}
impl Ledger {
    fn new() -> Self {
        Self {
            start: Instant::now(),
            phases: PHASES.into_iter().map(|p| (p, 0)).collect(),
        }
    }
    fn measure<T>(&mut self, phase: &'static str, f: impl FnOnce() -> T) -> T {
        let t = Instant::now();
        let result = f();
        *self.phases.get_mut(phase).expect("declared phase") += nanos(t.elapsed());
        result
    }
    fn finish(&self) -> Value {
        let total = nanos(self.start.elapsed());
        let attributed: u64 = self.phases.values().sum();
        json!({"phase_ns":self.phases, "unattributed_ns":total.checked_sub(attributed).expect("disjoint phases"),
            "total_to_summary_ns":total, "kind":"diagnostic_wall_time",
            "excludes":"input reading/parsing, final summary serialization, process teardown; external receipt required"})
    }
}
fn nanos(d: Duration) -> u64 {
    d.as_nanos().try_into().expect("bounded interval")
}
fn emit(writer: &mut impl Write, value: &Value) -> Result<(), String> {
    let mut bytes = serde_json::to_vec(value).map_err(|e| e.to_string())?;
    bytes.push(b'\n');
    if bytes.len() > EVENT_CAP {
        return Err("event exceeds 32 MiB; output prefix retained".into());
    }
    writer
        .write_all(&bytes)
        .and_then(|_| writer.flush())
        .map_err(|e| format!("output: {e}"))
}
fn event(ledger: &mut Ledger, writer: &mut impl Write, value: Value) -> Result<(), String> {
    ledger.measure("record_emission", || emit(writer, &value))
}

// SplitMix64 is a reproducible public mask generator, not secret randomness.
// Rejection sampling avoids modulo bias; every generated word is retained.
struct Masks {
    state: u64,
}
impl Masks {
    fn word(&mut self) -> u64 {
        self.state = self.state.wrapping_add(0x9e3779b97f4a7c15);
        let mut z = self.state;
        z = (z ^ (z >> 30)).wrapping_mul(0xbf58476d1ce4e5b9);
        z = (z ^ (z >> 27)).wrapping_mul(0x94d049bb133111eb);
        z ^ (z >> 31)
    }
    fn pair(&mut self, n: u64) -> Result<Mask, String> {
        let mut words = Vec::new();
        let mut values = Vec::new();
        let threshold = n.wrapping_neg() % n;
        for _ in 0..128 {
            let w = self.word();
            words.push(w);
            if w >= threshold {
                values.push(w % n);
            }
            if values.len() == 2 {
                return Ok(Mask {
                    a: values[0],
                    b: values[1],
                    words,
                });
            }
        }
        // Valid toy moduli have rejection probability < 2^-50; a bounded
        // failure is still an error, never a biased replacement sample.
        Err(format!("mask rejection cap; raw words={words:?}"))
    }
}
#[derive(Serialize)]
struct Mask {
    a: u64,
    b: u64,
    words: Vec<u64>,
}

fn coverage() -> Value {
    json!({"unit":"bitop/v1", "complete":false, "total":null, "native_price_band":null,
      "known_uncounted":["input_validation_integer_work", "auxiliary_chain_and_base_setup", "mask_rng_and_field_additions",
        "f4_pair_selection_matrix_assembly_sorting", "collector_equation_build_and_replay", "consumer_uncounted_arithmetic",
        "independent_scalar_replay", "runtime_setup_and_teardown"],
      "counter_semantics":"diagnostics only; consumer setup is a subset of consumer total; group/inversion events overlap expanded products; F4 report counters overlap global snapshots; do not add these families",
      "separate_diagnostics":["memory_not_measured", "control_and_allocation_not_measured", "instruction_audit_not_run"],
      "runtime_provenance_complete":false,
      "parameter_setup":"generator and anchor are supplied public parameters; any search/selection cost needs an external charged receipt"})
}
fn f4_counts() -> [Option<u64>; 3] {
    [
        Some(f4_fp::field_ops_total()),
        Some(f4_fp::native_ops_total()),
        // A disabled optional counter is unknown, not a measured zero.
        crypto_lib::cryptanalysis::jv_bitops::enabled().then(f4_fp::norm_ops_total),
    ]
}

/// Injected backends and masks are private test seams; the public CLI selects
/// only the qualified native collector and the seed-bound mask stream.
fn run_with(
    r: &Request,
    check_only: bool,
    writer: &mut impl Write,
    backend: &'static str,
    mut oracle: impl FnMut(&AuxiliaryBase, Point, Presentation, Limits) -> Collection,
    mut next_mask: impl FnMut(u64) -> Result<Mask, String>,
) -> Result<u8, String> {
    let mut ledger = Ledger::new();
    let deadline = ledger.start + Duration::from_millis(r.limits.total_budget_ms.min(60_000));
    event(
        &mut ledger,
        writer,
        json!({"schema":SCHEMA,"event":"begin","dependency_revision":DEPENDENCY,
        "integration_revision":INTEGRATION,"request":r,"backend":backend,"check_only":check_only}),
    )?;
    let validation = ledger.measure("input_validation", || validate(r))?;
    let base = ledger.measure("base_setup", || base(r))?;
    event(
        &mut ledger,
        writer,
        json!({"schema":SCHEMA,"event":"base","points":base.points(),
        "full_fiber_polynomial":base.full_fiber_polynomial(),"target_lifted_polynomial":base.base_polynomial(),
        "target_order_check":"prime_full_group_by_generator_order_and_hasse_uniqueness",
        "validation_arithmetic":validation.counts}),
    )?;
    if check_only {
        let timing = ledger.finish();
        emit(
            writer,
            &json!({"schema":SCHEMA,"event":"summary","status":"input_checked",
            "attempts":0,"engine_calls":0,"work":coverage(),"timing":timing}),
        )?;
        return Ok(0);
    }
    let curve = r.curve.native();
    let mut consumer = ledger
        .measure("consumer_setup", || {
            RelationAdapter::new(curve, base.points().to_vec(), r.target)
        })
        .map_err(|e| e.to_string())?;
    let mut mask_arithmetic = Arithmetic::default();
    let (mut attempts, mut calls, mut rejected, mut incomplete) = (0, 0, 0, 0);
    let mut stop = "attempt_limit";
    for index in 1..=r.limits.max_attempts {
        if consumer.scalar().is_some() {
            stop = "recovered";
            break;
        }
        if Instant::now() >= deadline {
            stop = "deadline";
            break;
        }
        let mask = ledger.measure("mask_generation", || next_mask(curve.n))?;
        if mask.a >= curve.n || mask.b >= curve.n {
            return Err("noncanonical mask".into());
        }
        let residual = ledger.measure("mask_generation", || {
            let ag = mask_arithmetic.scalar(curve, mask.a, Some(curve.g));
            let bq = mask_arithmetic.scalar(curve, mask.b, r.target);
            mask_arithmetic.add(curve, ag, bq)
        });
        attempts = index;
        event(
            &mut ledger,
            writer,
            json!({"schema":SCHEMA,"event":"mask","index":index,
            "mask":mask,"residual":residual,"rank_before":consumer.rank()}),
        )?;
        let remaining = deadline.saturating_duration_since(Instant::now());
        if remaining.is_zero() {
            event(
                &mut ledger,
                writer,
                json!({"schema":SCHEMA,"event":"attempt_end","index":index,
                "status":"deadline_before_collection","rank_after":consumer.rank(),"engine_calls":0}),
            )?;
            stop = "deadline";
            break;
        }
        let limits = Limits {
            budget: remaining.min(Duration::from_millis(r.limits.query_budget_ms)),
            max_terms: r.limits.max_terms,
            max_assignments: r.limits.max_assignments,
        };
        let before = f4_counts();
        let result = ledger.measure("collection", || {
            oracle(&base, residual, r.presentation.native(), limits)
        });
        let after = f4_counts();
        let deltas = after
            .iter()
            .zip(before)
            .map(|(a, b)| (*a).zip(b).and_then(|(a, b)| a.checked_sub(b)))
            .collect::<Vec<_>>();
        calls += result.engine_calls;
        incomplete += usize::from(!result.is_complete());
        // Flush the original response before consumption; even an incomplete
        // traversal may contain a validated prefix. Never filter it to wins.
        event(
            &mut ledger,
            writer,
            json!({"schema":SCHEMA,"event":"collection","index":index,
            "budget_ns":nanos(limits.budget),"result":result,
            "f4_global_counter_delta":{"field_ops":deltas[0],"native_ops":deltas[1],"norm_ops":deltas[2],
                "norm_ops_available":before[2].is_some() && after[2].is_some(),
                "normalization_note":"null when the optional jv_bitops counter is disabled or the counter decreased",
                "scope":"isolated process only; overlapping diagnostic counters"}}),
        )?;
        let mut receipts = Vec::new();
        ledger.measure("consume_relations", || {
            for relation in &result.relations {
                let before = consumer.rank();
                match consumer.accept(relation, mask.a, mask.b) {
                    Ok(receipt) => receipts
                        .push(json!({"terms":relation.terms,"accepted":true,"receipt":receipt})),
                    Err(e) => {
                        rejected += 1;
                        receipts.push(json!({"terms":relation.terms,"accepted":false,
                        "error":e.to_string(),"rank_before":before,"rank_after":consumer.rank()}));
                    }
                }
            }
        });
        event(
            &mut ledger,
            writer,
            json!({"schema":SCHEMA,"event":"attempt_end","index":index,
            "receipts":receipts,"rank_after":consumer.rank(),"recovered_scalar":consumer.scalar(),
            "collection_complete":result.is_complete()}),
        )?;
    }
    let scalar = consumer.scalar();
    let (replay, replay_error) = ledger.measure("independent_replay", || match scalar {
        None => (None, None),
        Some(d) => match independent_replay(curve, r.target, d) {
            Ok(ok) => (Some(ok), None),
            Err(e) => (Some(false), Some(e)),
        },
    });
    if scalar.is_some() {
        stop = if replay == Some(true) {
            "recovered"
        } else {
            "replay_failed"
        };
    }
    let overran_deadline = Instant::now() >= deadline;
    if overran_deadline && stop == "recovered" {
        stop = "recovered_after_deadline";
    }
    let timing = ledger.finish();
    emit(
        writer,
        &json!({"schema":SCHEMA,"event":"summary","status":stop,
        "attempts":attempts,"engine_calls":calls,"incomplete_collections":incomplete,"rejected_rows":rejected,
        "overran_cooperative_deadline":overran_deadline,
        "rank":consumer.rank(),"recovered_scalar":scalar,"independent_scalar_replay":replay,
        "independent_replay_error":replay_error,"mask_arithmetic":mask_arithmetic.counts,
        "consumer_setup_arithmetic_subset":consumer.setup_arithmetic_counts(),
        "consumer_total_arithmetic_including_setup":consumer.arithmetic_counts(),"consumer_work":consumer.work(),
        "work":coverage(),"timing":timing}),
    )?;
    Ok(
        if replay == Some(true) && rejected == 0 && !overran_deadline {
            0
        } else {
            3
        },
    )
}

fn main() -> std::process::ExitCode {
    let args = std::env::args().skip(1).collect::<Vec<_>>();
    let check = match args.as_slice() {
        [a] if a == "--check" => true,
        [a] if a == "--collect" => false,
        _ => {
            eprintln!("usage: auxiliary-rr5-accounting (--check|--collect) < request.json");
            return 2.into();
        }
    };
    let mut stdout = io::stdout().lock();
    let result = read_request(io::stdin().lock()).and_then(|r| {
        let mut masks = Masks { state: r.seed };
        run_with(&r, check, &mut stdout, "qualified_native", collect, |n| {
            masks.pair(n)
        })
    });
    match result {
        Ok(code) => code.into(),
        Err(error) => {
            if error.starts_with("output:") {
                eprintln!("{error}");
                return 1.into();
            }
            match emit(
                &mut stdout,
                &json!({"schema":SCHEMA,"event":"error","error":error,
                "prefix_complete":false,"work":coverage()}),
            ) {
                Ok(()) => 2.into(),
                Err(e) => {
                    eprintln!("{e}");
                    1.into()
                }
            }
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use prime31_four_summand::{extractor::Status, relation_adapter::SignedRelation};
    fn request() -> Request {
        serde_json::from_str(include_str!("../fixture-f127.json")).unwrap()
    }
    fn response(status: Status, rows: Vec<SignedRelation>) -> Collection {
        Collection {
            status,
            reason: "injected software control".into(),
            input: None,
            assignments: vec![],
            relations: rows,
            rejected_assignments: 0,
            validated_assignments: 0,
            unreplayed_assignments: 0,
            duplicate_relations: 0,
            refused_fallbacks: 0,
            engine_calls: 0,
            engine_error: None,
            replay_errors: vec![],
            traversal: None,
        }
    }
    fn events(bytes: &[u8]) -> Vec<Value> {
        std::str::from_utf8(bytes)
            .unwrap()
            .lines()
            .map(|s| serde_json::from_str(s).unwrap())
            .collect()
    }
    fn run(
        r: &Request,
        oracle: impl FnMut(&AuxiliaryBase, Point, Presentation, Limits) -> Collection,
        masks: impl FnMut(u64) -> Result<Mask, String>,
    ) -> (u8, Vec<Value>) {
        let mut bytes = Vec::new();
        let code = run_with(r, false, &mut bytes, "injected_test", oracle, masks).unwrap();
        (code, events(&bytes))
    }
    #[test]
    fn strict_inputs_and_prime_group_metadata() {
        let r = request();
        validate(&r).unwrap();
        let mut bad = serde_json::to_value(&r).unwrap();
        bad["scalar_hint"] = json!(1);
        assert!(serde_json::from_value::<Request>(bad).is_err());
        let mut bad = serde_json::to_value(&r).unwrap();
        bad.as_object_mut().unwrap().remove("target");
        assert!(serde_json::from_value::<Request>(bad).is_err());
        let mut bad = r.clone();
        bad.curve.n = 108;
        assert!(validate(&bad).is_err());
        bad = r.clone();
        bad.target = Some((1, 1));
        assert!(validate(&bad).is_err());
        bad = r.clone();
        bad.curve.p = 2147483647;
        assert!(validate(&bad).is_err());
        bad = r;
        bad.limits.max_attempts = 33;
        assert!(validate(&bad).is_err());
        assert!(read_request(vec![b' '; 65_537].as_slice()).is_err());
    }
    #[test]
    fn partial_prefix_recovery_uses_one_consumer_and_replays() {
        let mut r = request();
        r.target = Some(r.curve.g);
        let (code, e) = run(
            &r,
            |_, q, _, _| {
                assert_eq!(q, None);
                response(Status::Deadline, vec![SignedRelation { terms: vec![] }])
            },
            |n| {
                Ok(Mask {
                    a: n - 1,
                    b: 1,
                    words: vec![],
                })
            },
        );
        assert_eq!(code, 0);
        let s = e.last().unwrap();
        assert_eq!(s["attempts"], 1);
        assert_eq!(s["rank"], 1);
        assert_eq!(s["recovered_scalar"], 1);
        assert_eq!(s["independent_scalar_replay"], true);
        assert_eq!(s["incomplete_collections"], 1);
        assert_eq!(s["engine_calls"], 0);
        assert_eq!(s["work"]["complete"], false);
        assert!(s["work"]["total"].is_null());
        assert_eq!(e[3]["event"], "collection");
        assert_eq!(e[4]["event"], "attempt_end");
        let t = &s["timing"];
        let phases: u64 = t["phase_ns"]
            .as_object()
            .unwrap()
            .values()
            .map(|v| v.as_u64().unwrap())
            .sum();
        assert_eq!(
            phases + t["unattributed_ns"].as_u64().unwrap(),
            t["total_to_summary_ns"].as_u64().unwrap()
        );
    }
    #[test]
    fn failure_rows_and_attempt_cap_are_retained() {
        let mut r = request();
        r.limits.max_attempts = 2;
        let (code, e) = run(
            &r,
            |_, _, _, _| response(Status::Inconclusive, vec![SignedRelation { terms: vec![] }]),
            |_| {
                Ok(Mask {
                    a: 1,
                    b: 0,
                    words: vec![],
                })
            },
        );
        assert_eq!(code, 3);
        let s = e.last().unwrap();
        assert_eq!(s["status"], "attempt_limit");
        assert_eq!(s["attempts"], 2);
        assert_eq!(s["rejected_rows"], 2);
        assert_eq!(s["rank"], 0);
        assert!(s["recovered_scalar"].is_null());
        assert_eq!(e.iter().filter(|v| v["event"] == "collection").count(), 2);
    }
    #[test]
    fn actual_chart_refusal_has_no_engine_call() {
        let mut r = request();
        r.limits.max_attempts = 1;
        let (code, e) = run(&r, collect, |_| {
            Ok(Mask {
                a: 0,
                b: 0,
                words: vec![],
            })
        });
        assert_eq!(code, 3);
        assert_eq!(e[3]["result"]["status"], "UnsupportedChart");
        assert_eq!(e[3]["f4_global_counter_delta"]["norm_ops_available"], false);
        assert!(e[3]["f4_global_counter_delta"]["norm_ops"].is_null());
        assert_eq!(e.last().unwrap()["engine_calls"], 0);
    }
    #[test]
    fn consumer_state_survives_between_attempts() {
        let mut r = request();
        r.target = Some((3, 52));
        r.limits.max_attempts = 2;
        let (code, e) = run(
            &r,
            |_, _, _, _| {
                response(
                    Status::Complete,
                    vec![SignedRelation {
                        terms: vec![(0, 1)],
                    }],
                )
            },
            |_| {
                Ok(Mask {
                    a: 0,
                    b: 1,
                    words: vec![],
                })
            },
        );
        assert_eq!(code, 3);
        let s = e.last().unwrap();
        assert_eq!(s["rank"], 1);
        assert_eq!(s["consumer_work"]["submitted"], 2);
        assert_eq!(s["consumer_work"]["independent"], 1);
        assert_eq!(s["consumer_work"]["duplicates"], 1);
        assert!(s["recovered_scalar"].is_null());
    }
    #[test]
    fn dense_chained_bind_identical_base_masks_and_target() {
        let r = request();
        let mut c = r.clone();
        c.presentation = Form::Dense;
        let execute = |r: &Request| {
            let mut rng = Masks { state: r.seed };
            run(
                r,
                |_, _, _, _| response(Status::Empty, vec![]),
                |n| rng.pair(n),
            )
            .1
        };
        let a = execute(&r);
        let b = execute(&c);
        assert_eq!(a[1]["points"], b[1]["points"]);
        assert_eq!(
            a[1]["target_lifted_polynomial"],
            b[1]["target_lifted_polynomial"]
        );
        assert_eq!(
            a.iter()
                .filter(|v| v["event"] == "mask")
                .collect::<Vec<_>>(),
            b.iter()
                .filter(|v| v["event"] == "mask")
                .collect::<Vec<_>>()
        );
    }
    #[test]
    fn identity_input_checks_and_output_failure_do_not_call_oracle() {
        let mut r = request();
        r.target = None;
        let (code, e) = run(
            &r,
            |_, _, _, _| panic!("no collector"),
            |_| panic!("no mask"),
        );
        assert_eq!(code, 0);
        assert_eq!(e.last().unwrap()["recovered_scalar"], 0);
        let mut out = Vec::new();
        run_with(
            &r,
            true,
            &mut out,
            "injected_test",
            |_, _, _, _| panic!(),
            |_| panic!(),
        )
        .unwrap();
        assert_eq!(events(&out).last().unwrap()["status"], "input_checked");
        struct Broken;
        impl Write for Broken {
            fn write(&mut self, _: &[u8]) -> io::Result<usize> {
                Err(io::Error::other("injected sink failure"))
            }
            fn flush(&mut self) -> io::Result<()> {
                Ok(())
            }
        }
        let err = run_with(
            &r,
            false,
            &mut Broken,
            "injected_test",
            |_, _, _, _| panic!(),
            |_| panic!(),
        )
        .unwrap_err();
        assert!(err.starts_with("output:"));
    }
    #[test]
    fn splitmix_reference_and_raw_words_are_stable() {
        let mut m = Masks { state: 0 };
        assert_eq!(m.word(), 0xe220a8397b1dcdaf);
        let mask = m.pair(109).unwrap();
        assert_eq!(mask.words.len(), 2);
        assert_eq!(mask.a, mask.words[0] % 109);
        assert_eq!(mask.b, mask.words[1] % 109);
    }
}
