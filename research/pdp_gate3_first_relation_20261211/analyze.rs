//! Native reducer and SVG renderer for PDP-gate 3 first-relation records.
//! Reads only `first-*.json` files written by `pdp_gate3 first`; no Python.
use serde_json::{Value, json};
use std::{collections::BTreeMap, env, fs, path::Path};

#[derive(Clone, Debug)]
struct Record {
    p: u64,
    t: u64,
    label: String,
    arm: String,
    status: String,
    work: u64,
    has_relation: bool,
}

fn u64_at(v: &Value, path: &[&str]) -> Option<u64> {
    let mut cur = v;
    for key in path {
        cur = cur.get(*key)?;
    }
    cur.as_u64()
}

fn str_at<'a>(v: &'a Value, path: &[&str]) -> Option<&'a str> {
    let mut cur = v;
    for key in path {
        cur = cur.get(*key)?;
    }
    cur.as_str()
}

fn read_record(path: &Path) -> Result<Record, String> {
    let text = fs::read_to_string(path).map_err(|e| format!("read {}: {e}", path.display()))?;
    let v: Value =
        serde_json::from_str(&text).map_err(|e| format!("parse {}: {e}", path.display()))?;
    Ok(Record {
        p: u64_at(&v, &["p"]).ok_or("missing p")?,
        t: u64_at(&v, &["t"]).ok_or("missing t")?,
        label: str_at(&v, &["label"]).ok_or("missing label")?.to_string(),
        arm: str_at(&v, &["arm"]).ok_or("missing arm")?.to_string(),
        status: str_at(&v, &["status"]).ok_or("missing status")?.to_string(),
        work: u64_at(&v, &["work", "total"]).ok_or("missing work.total")?,
        has_relation: !v.get("first").is_none_or(Value::is_null),
    })
}

fn label_number(label: &str) -> u64 {
    label
        .strip_prefix('k')
        .and_then(|s| s.parse().ok())
        .unwrap_or(u64::MAX)
}

fn slope(points: &[(u64, u64)]) -> Option<f64> {
    if points.len() < 4 || points.iter().any(|&(_, w)| w == 0) {
        return None;
    }
    let n = points.len() as f64;
    let sx: f64 = points.iter().map(|&(t, _)| t as f64).sum();
    let sy: f64 = points.iter().map(|&(_, w)| (w as f64).log2()).sum();
    let sxx: f64 = points.iter().map(|&(t, _)| (t * t) as f64).sum();
    let sxy: f64 = points
        .iter()
        .map(|&(t, w)| t as f64 * (w as f64).log2())
        .sum();
    let den = n * sxx - sx * sx;
    (den != 0.0).then_some((n * sxy - sx * sy) / den)
}

fn reduce(mut records: Vec<Record>) -> Value {
    records.sort_by(|a, b| {
        (
            a.p,
            a.t,
            a.arm.as_str(),
            label_number(&a.label),
            a.label.as_str(),
        )
            .cmp(&(
                b.p,
                b.t,
                b.arm.as_str(),
                label_number(&b.label),
                b.label.as_str(),
            ))
    });
    let mut groups: BTreeMap<(u64, u64, String), Vec<Record>> = BTreeMap::new();
    for record in records {
        groups
            .entry((record.p, record.t, record.arm.clone()))
            .or_default()
            .push(record);
    }
    let mut cells = Vec::new();
    let mut slopes: BTreeMap<(u64, String), (Vec<(u64, u64)>, Vec<(u64, u64)>)> = BTreeMap::new();
    for ((p, t, arm), rs) in groups {
        let complete = rs.iter().all(|r| r.status == "complete");
        let mut cold = 0u64;
        let mut cold_found = false;
        for r in &rs {
            cold = cold.saturating_add(r.work);
            if r.has_relation {
                cold_found = true;
                break;
            }
        }
        let total: u64 = rs.iter().map(|r| r.work).sum();
        let relations = rs.iter().filter(|r| r.has_relation).count() as u64;
        let batch = (relations != 0).then_some(total / relations);
        cells.push(json!({
            "p": p, "t": t, "arm": arm, "complete": complete,
            "cold_first": (complete && cold_found).then_some(cold),
            "batch_total": total, "relations": relations,
            "batch_amortized": batch,
            "targets": rs.len(),
        }));
        if complete {
            let entry = slopes.entry((p, arm)).or_default();
            if cold_found {
                entry.0.push((t, cold));
            }
            if let Some(batch) = batch {
                entry.1.push((t, batch));
            }
        }
    }
    let slope_json: Vec<Value> = slopes
        .into_iter()
        .map(|((p, arm), (cold, batch))| {
            json!({"p": p, "arm": arm, "cold_points": cold, "batch_points": batch,
                   "cold_slope": slope(&cold), "batch_slope": slope(&batch)})
        })
        .collect();
    json!({"schema": "pdp-gate3/summary/v1", "unit": "pdp-gate3-work/v1",
           "cells": cells, "slopes": slope_json})
}

fn render_svg(summary: &Value) -> String {
    let cells = summary["cells"].as_array().cloned().unwrap_or_default();
    let mut points: BTreeMap<(u64, String, String), Vec<(u64, u64)>> = BTreeMap::new();
    for cell in cells {
        let Some(p) = cell["p"].as_u64() else {
            continue;
        };
        let Some(t) = cell["t"].as_u64() else {
            continue;
        };
        let arm = cell["arm"].as_str().unwrap_or("").to_string();
        for (kind, key) in [("cold", "cold_first"), ("batch", "batch_amortized")] {
            if let Some(w) = cell[key].as_u64().filter(|&w| w != 0) {
                points
                    .entry((p, arm.clone(), kind.to_string()))
                    .or_default()
                    .push((t, w));
            }
        }
    }
    let mut max_log = 1.0f64;
    for series in points.values() {
        for &(_, w) in series {
            max_log = max_log.max((w as f64).log2());
        }
    }
    let mut svg = String::from(
        "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"1000\" height=\"560\" viewBox=\"0 0 1000 560\">\n\
         <rect width=\"1000\" height=\"560\" fill=\"white\"/>\n\
         <text x=\"30\" y=\"34\" font-family=\"sans-serif\" font-size=\"22\">PDP-gate 3 first-relation counted work</text>\n\
         <text x=\"30\" y=\"58\" font-family=\"sans-serif\" font-size=\"13\">log2(pdp-gate3-work/v1); solid=cold-first, dashed=batch-amortized</text>\n\
         <line x1=\"80\" y1=\"470\" x2=\"950\" y2=\"470\" stroke=\"black\"/>\n\
         <line x1=\"80\" y1=\"90\" x2=\"80\" y2=\"470\" stroke=\"black\"/>\n\
         <text x=\"500\" y=\"520\" font-family=\"sans-serif\" font-size=\"15\">tower height t</text>\n\
         <text x=\"20\" y=\"280\" font-family=\"sans-serif\" font-size=\"15\" transform=\"rotate(-90 20 280)\">log2 work</text>\n",
    );
    for t in 2..=5 {
        let x = 80.0 + (t - 2) as f64 * 870.0 / 3.0;
        svg.push_str(&format!("<line x1=\"{x}\" y1=\"470\" x2=\"{x}\" y2=\"475\" stroke=\"black\"/><text x=\"{}\" y=\"495\" font-family=\"sans-serif\" font-size=\"14\">{t}</text>\n", x - 4.0));
    }
    let colors = ["#1565c0", "#c62828", "#2e7d32", "#6a1b9a"];
    for (idx, ((p, arm, kind), mut series)) in points.into_iter().enumerate() {
        series.sort_by_key(|&(t, _)| t);
        let color = colors[idx % colors.len()];
        let dash = if kind == "batch" {
            " stroke-dasharray=\"8 5\""
        } else {
            ""
        };
        let coords: Vec<String> = series
            .iter()
            .map(|&(t, w)| {
                let x = 80.0 + (t - 2) as f64 * 870.0 / 3.0;
                let y = 470.0 - (w as f64).log2() / max_log * 360.0;
                format!("{x:.2},{y:.2}")
            })
            .collect();
        svg.push_str(&format!(
            "<polyline points=\"{}\" fill=\"none\" stroke=\"{color}\" stroke-width=\"2\"{dash}/>\n",
            coords.join(" ")
        ));
        for &(t, w) in &series {
            let x = 80.0 + (t - 2) as f64 * 870.0 / 3.0;
            let y = 470.0 - (w as f64).log2() / max_log * 360.0;
            svg.push_str(&format!(
                "<circle cx=\"{x:.2}\" cy=\"{y:.2}\" r=\"4\" fill=\"{color}\"/>\n"
            ));
        }
        let y = 90.0 + idx as f64 * 22.0;
        svg.push_str(&format!("<line x1=\"650\" y1=\"{y}\" x2=\"690\" y2=\"{y}\" stroke=\"{color}\" stroke-width=\"2\"{dash}/><text x=\"700\" y=\"{}\" font-family=\"sans-serif\" font-size=\"13\">p={p} {arm} {kind}</text>\n", y + 4.0));
    }
    svg.push_str("</svg>\n");
    svg
}

fn run() -> Result<(), String> {
    let args: Vec<String> = env::args().collect();
    if args.len() != 4 {
        return Err("pdp_gate3_analyze INPUT_DIR SUMMARY_JSON FIGURE_SVG".into());
    }
    let mut records = Vec::new();
    for entry in fs::read_dir(&args[1]).map_err(|e| format!("read dir {}: {e}", args[1]))? {
        let path = entry.map_err(|e| e.to_string())?.path();
        let name = path.file_name().and_then(|s| s.to_str()).unwrap_or("");
        if name.starts_with("first-") && name.ends_with(".json") {
            records.push(read_record(&path)?);
        }
    }
    if records.is_empty() {
        return Err("no first-*.json records".into());
    }
    let summary = reduce(records);
    fs::write(
        &args[2],
        serde_json::to_string_pretty(&summary).unwrap() + "\n",
    )
    .map_err(|e| format!("write {}: {e}", args[2]))?;
    fs::write(&args[3], render_svg(&summary)).map_err(|e| format!("write {}: {e}", args[3]))?;
    println!("wrote {} and {}", args[2], args[3]);
    Ok(())
}

fn main() {
    if let Err(e) = run() {
        eprintln!("error: {e}");
        std::process::exit(2);
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn slope_requires_four_nonzero_points() {
        assert!(slope(&[(2, 4), (3, 8), (4, 16)]).is_none());
        let got = slope(&[(2, 4), (3, 8), (4, 16), (5, 32)]).unwrap();
        assert!((got - 1.0).abs() < 1e-12);
    }

    #[test]
    fn reducer_charges_failed_targets_before_first_relation() {
        let rs = vec![
            Record {
                p: 769,
                t: 2,
                label: "k1".into(),
                arm: "old".into(),
                status: "complete".into(),
                work: 7,
                has_relation: false,
            },
            Record {
                p: 769,
                t: 2,
                label: "k2".into(),
                arm: "old".into(),
                status: "complete".into(),
                work: 11,
                has_relation: true,
            },
            Record {
                p: 769,
                t: 2,
                label: "k3".into(),
                arm: "old".into(),
                status: "complete".into(),
                work: 13,
                has_relation: false,
            },
        ];
        let summary = reduce(rs);
        assert_eq!(summary["cells"][0]["cold_first"], 18);
        assert_eq!(summary["cells"][0]["batch_total"], 31);
        assert_eq!(summary["cells"][0]["batch_amortized"], 31);
    }
}
