//! Increment-5 gate runner: runs the T1-T6 battery (`g3_p2_gate`, the Smith
//! first control) at the requested p, checks the expected verdicts per
//! `research/g3_p2_toy_gate_20261206/PROTOCOL.md`, and emits one receipt JSON
//! with exit code 0 (all gates as expected) or 1.
//!
//! Expected verdicts: genuine.T2T3T5.pass == true (kernel, additivity,
//! annihilated, nonzero images); genuine.T1T4.image_is_pic_class == true
//! (realisation + well-definedness); genuine.T6.pass == true with
//! recovered == planted_k (end-to-end kill test); fakeF.verdict == "REJECT"
//! with t1_pass == false (T1 kills Fake F); fakeFpp.verdict starts with
//! "REJECT" (cost gate).
//!
//! The Route A slot (the frozen affine instance, theta route) is recorded as
//! pending until the section/series bridge closes; the frozen septic is
//! structurally NOT Smith-positive (no Galois-stable 4-pair partition for the
//! 7-orbit + infinity configuration), so the two controls run on different
//! curves at the same p - the battery is per-control by design.
use serde_json::{json, Value};
use std::process::Command;

fn parse_jsonl(text: &str) -> Vec<Value> {
    text.lines()
        .filter_map(|l| serde_json::from_str::<Value>(l).ok())
        .collect()
}

fn main() {
    let p: u64 = std::env::args()
        .nth(1)
        .and_then(|s| s.parse().ok())
        .unwrap_or(47);
    let exe = std::env::current_exe().expect("current exe");
    let gate = exe.parent().expect("exe dir").join("g3_p2_gate");
    if !gate.exists() {
        println!("{}", json!({"rec":"gate_runner","error":"g3_p2_gate bin not found - build it first","gate":gate.display().to_string()}));
        std::process::exit(1);
    }
    let out = Command::new(&gate)
        .arg(p.to_string())
        .output()
        .expect("run g3_p2_gate");
    if !out.status.success() {
        println!("{}", json!({"rec":"gate_runner","error":"battery exited non-zero","p":p}));
        std::process::exit(1);
    }
    let text = String::from_utf8_lossy(&out.stdout);
    let recs = parse_jsonl(&text);
    let find = |rec: &str| recs.iter().find(|v| v["rec"].as_str() == Some(rec)).cloned();

    let mut checks = serde_json::Map::new();
    let mut ok = true;

    match find("genuine.T2T3T5") {
        Some(v) => {
            let pass = v["pass"].as_bool() == Some(true);
            checks.insert("T2T3T5".into(), json!({"pass": pass}));
            ok &= pass;
        }
        None => {
            checks.insert("T2T3T5".into(), json!({"pass": false, "error": "missing record"}));
            ok = false;
        }
    }
    match find("genuine.T1T4") {
        Some(v) => {
            let pass = v["image_is_pic_class"].as_bool() == Some(true);
            checks.insert("T1T4".into(), json!({"pass": pass}));
            ok &= pass;
        }
        None => {
            checks.insert("T1T4".into(), json!({"pass": false, "error": "missing record"}));
            ok = false;
        }
    }
    match find("genuine.T6") {
        Some(v) => {
            let pass = v["pass"].as_bool() == Some(true);
            let recovered = v["recovered"].as_u64();
            let planted = v["planted_k"].as_u64();
            let kill = pass && recovered.is_some() && recovered == planted;
            checks.insert("T6".into(), json!({"pass": kill, "recovered": recovered, "planted_k": planted}));
            ok &= kill;
        }
        None => {
            checks.insert("T6".into(), json!({"pass": false, "error": "missing record"}));
            ok = false;
        }
    }
    match find("fakeF") {
        Some(v) => {
            let rej = v["verdict"].as_str() == Some("REJECT") && v["t1_pass"].as_bool() == Some(false);
            checks.insert("fakeF".into(), json!({"reject_at_T1": rej}));
            ok &= rej;
        }
        None => {
            checks.insert("fakeF".into(), json!({"reject_at_T1": false, "error": "missing record"}));
            ok = false;
        }
    }
    match find("fakeFpp") {
        Some(v) => {
            let rej = v["verdict"].as_str().map_or(false, |s| s.starts_with("REJECT"));
            checks.insert("fakeFpp".into(), json!({"reject_on_cost": rej}));
            ok &= rej;
        }
        None => {
            checks.insert("fakeFpp".into(), json!({"reject_on_cost": false, "error": "missing record"}));
            ok = false;
        }
    }

    let verdict = if ok { "PASS" } else { "FAIL" };
    println!(
        "{}",
        json!({
            "rec": "gate_runner",
            "p": p,
            "control": "smith_first (discovered Smith-positive curve at p)",
            "checks": checks,
            "verdict": verdict,
            "route_a": "pending (frozen instance; section/series bridge in progress)",
        })
    );
    std::process::exit(if ok { 0 } else { 1 });
}
