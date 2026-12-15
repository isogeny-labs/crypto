use serde_json::Value;
use std::{collections::BTreeMap, fs};
fn json(path: &str) -> Value {
    serde_json::from_slice(&fs::read(path).unwrap()).unwrap()
}
fn median(mut values: Vec<f64>) -> f64 {
    values.sort_by(f64::total_cmp);
    let n = values.len();
    (values[n / 2] + values[(n - 1) / 2]) / 2.
}
fn main() {
    let seeds = [20261185, 20261221, 20261276];
    if std::env::args().nth(1).as_deref() == Some("plans") {
        for seed in seeds {
            let old = json(&format!("inputs/plan-{seed}.json"));
            let new = json(&format!("plan-{seed}.json"));
            for key in ["arms", "executions"] {
                assert_eq!(old[key], new[key], "{seed}: {key}");
            }
            assert_eq!(new["executions"].as_array().unwrap().len(), 448);
            for i in 0..8 {
                let a = &old["workloads"][i];
                let b = &new["workloads"][i];
                for key in ["target", "target_index", "target_seed", "workload_id"] {
                    assert_eq!(a[key], b[key]);
                }
                for key in ["slug", "r", "generator"] {
                    assert_eq!(a["curve"][key], b["curve"][key]);
                }
            }
            println!("{seed}: all 8 targets, arms and 448 executions match");
        }
        return;
    }
    println!("curve,arm,measured,verified,L2_or_better,median_method_ms,min_method_ms,median_solve_ms,median_process_and_audit_ms,mean_GAE,peak_KiB");
    let mut all = BTreeMap::<(u32, String), Vec<Value>>::new();
    for seed in seeds {
        let input = fs::read_to_string(format!("run-{seed}/records.jsonl")).unwrap();
        let plan = json(&format!("plan-{seed}.json"));
        let mut n = 0;
        for line in input.lines() {
            let v: Value = serde_json::from_str(line).unwrap();
            assert_eq!(v["seq"], n);
            let e = &plan["executions"][n];
            assert_eq!(v["warmup"], e["warmup"]);
            assert_eq!(
                v["arm"],
                plan["arms"][e["arm"].as_u64().unwrap() as usize]["name"]
            );
            assert_eq!(
                v["workload"]["workload_id"],
                plan["workloads"][e["workload"].as_u64().unwrap() as usize]["workload_id"]
            );
            n += 1;
            if v["warmup"] == true {
                continue;
            }
            for group in [seed, 0] {
                all.entry((group, v["arm"].as_str().unwrap().into()))
                    .or_default()
                    .push(v.clone());
            }
        }
        assert_eq!(n, 448);
    }
    for ((seed, arm), rows) in all {
        let count = rows.len();
        assert_eq!(count, if seed == 0 { 144 } else { 48 });
        let ok: Vec<_> = rows
            .iter()
            .filter(|r| {
                r["outcome"]["status"] == "verified" && r["outcome"]["matches_target"] == true
            })
            .collect();
        let l2 = ok
            .iter()
            .filter(|r| matches!(r["isolation"]["level"].as_str(), Some("L2" | "L3")))
            .count();
        print!("{seed},{arm},{count},{},{l2}", ok.len());
        if ok.len() != count {
            println!(",,,,,,");
            continue;
        }
        let times = |key: &str| {
            ok.iter()
                .map(|r| r["time"][key].as_f64().unwrap() / 1e6)
                .collect::<Vec<_>>()
        };
        let method = times("method_call_wall_ns");
        let min = method.iter().copied().fold(f64::INFINITY, f64::min);
        let gae = ok
            .iter()
            .map(|r| r["cost"]["total_gae"].as_f64().unwrap())
            .sum::<f64>()
            / count as f64;
        let peak = ok
            .iter()
            .map(|r| r["time"]["max_rss_kib"].as_u64().unwrap())
            .max()
            .unwrap();
        println!(
            ",{:.6},{min:.6},{:.6},{:.6},{gae:.4},{peak}",
            median(method),
            median(times("solve_wall_ns")),
            median(times("process_plus_parent_audit_ns"))
        );
    }
}
