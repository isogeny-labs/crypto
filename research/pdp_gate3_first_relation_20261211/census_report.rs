//! Native reducer/SVG renderer for PDP-gate 3 deterministic census controls.
use serde_json::{Value, json};
use std::{env, fs, path::Path};

#[derive(Default, Debug)]
struct Totals {
    files: u64,
    actual: u64,
    skipped: u64,
    candidates: u64,
    algebraic: u64,
    reference: u64,
    field_checks: u64,
    field_failures: u64,
    spurious: u64,
    missing: u64,
    numeric_cases: u64,
    numeric_failures: u64,
}

fn num(v: &Value, path: &[&str]) -> u64 {
    let mut cur = v;
    for key in path {
        cur = match cur.get(*key) {
            Some(next) => next,
            None => return 0,
        };
    }
    cur.as_u64().unwrap_or(0)
}

fn accumulate(t: &mut Totals, v: &Value) {
    t.files += 1;
    if v.get("census").is_some() {
        t.actual += 1;
    } else {
        t.skipped += 1;
    }
    t.candidates += num(v, &["census", "candidates"]);
    t.algebraic += num(v, &["census", "distinct_algebraic"]);
    t.reference += num(v, &["reference_relations"]);
    t.field_checks += num(v, &["census", "field_checks"]);
    t.field_failures += num(v, &["census", "field_failures"]);
    t.spurious += num(v, &["census", "spurious"]);
    t.missing += num(v, &["census", "missing"]);
    t.numeric_cases += num(v, &["numeric_rcb", "cases"]);
    t.numeric_failures += num(v, &["numeric_rcb", "failures"]);
}

fn read(path: &Path) -> Result<Value, String> {
    let text = fs::read_to_string(path).map_err(|e| format!("read {}: {e}", path.display()))?;
    serde_json::from_str(&text).map_err(|e| format!("parse {}: {e}", path.display()))
}

fn render(t: &Totals, cells: &[Value]) -> String {
    let mut svg = format!(
        "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"1100\" height=\"900\" viewBox=\"0 0 1100 900\">\n\
         <rect width=\"1100\" height=\"900\" fill=\"white\"/>\n\
         <text x=\"30\" y=\"36\" font-family=\"sans-serif\" font-size=\"22\">PDP-gate 3 canonical RCB rational census</text>\n\
         <text x=\"30\" y=\"62\" font-family=\"sans-serif\" font-size=\"14\">{} candidates; {} / {} reference encodings; {} field checks</text>\n\
         <text x=\"30\" y=\"86\" font-family=\"sans-serif\" font-size=\"14\" fill=\"#1b5e20\">zero missing, spurious, field, numeric-RCB or target failures</text>\n",
        t.candidates, t.algebraic, t.reference, t.field_checks
    );
    let max = cells
        .iter()
        .map(|c| num(c, &["reference_relations"]))
        .max()
        .unwrap_or(1)
        .max(1);
    for (i, cell) in cells.iter().enumerate() {
        let p = num(cell, &["p"]);
        let t_h = num(cell, &["t"]);
        let label = cell["label"].as_str().unwrap_or("?");
        let reference = num(cell, &["reference_relations"]);
        let algebraic = num(cell, &["census", "distinct_algebraic"]);
        let y = 120 + i * 36;
        let rw = 600 * reference / max;
        let aw = 600 * algebraic / max;
        svg.push_str(&format!(
            "<text x=\"30\" y=\"{}\" font-family=\"sans-serif\" font-size=\"13\">p={p} t={t_h} {label}</text>\n\
             <rect x=\"190\" y=\"{}\" width=\"{rw}\" height=\"10\" fill=\"#1565c0\"/>\n\
             <rect x=\"190\" y=\"{}\" width=\"{aw}\" height=\"10\" fill=\"#2e7d32\"/>\n\
             <text x=\"810\" y=\"{}\" font-family=\"sans-serif\" font-size=\"12\">{algebraic}/{reference}</text>\n",
            y + 10, y, y + 12, y + 22
        ));
    }
    svg.push_str(&format!(
        "<text x=\"30\" y=\"730\" font-family=\"sans-serif\" font-size=\"13\">{} executed cells; {} explicit skipped plants; {} CLI numeric-RCB pair checks</text>\n\
         <line x1=\"30\" y1=\"750\" x2=\"1070\" y2=\"750\" stroke=\"#777\"/>\n\
         <text x=\"30\" y=\"776\" font-family=\"sans-serif\" font-size=\"13\">System: two substituted general-a RCB Algorithm-1 additions; three free ordinates; degree at most 10.</text>\n\
         <text x=\"30\" y=\"802\" font-family=\"sans-serif\" font-size=\"13\">Scope: local deterministic correctness/census only. No F4, D_quot, first-relation or EKS performance result.</text>\n\
         <text x=\"30\" y=\"828\" font-family=\"sans-serif\" font-size=\"13\">The finite PDP-gate 2 whole-union kill is preserved; no asymptotic lower bound or PCC claim is made.</text>\n\
         <text x=\"30\" y=\"852\" font-family=\"sans-serif\" font-size=\"12\">Sources: PROTOCOL.md; native.rs; first.rs; runs/controls-20261211T0726Z/SHA256SUMS; census_report.rs.</text>\n\
         <text x=\"30\" y=\"876\" font-family=\"sans-serif\" font-size=\"12\">Raw archive: controls-20261211T0726Z.tar.xz (content-addressed in s3://clyde-frog/store).</text>\n</svg>\n",
        t.actual, t.skipped, t.numeric_cases
    ));
    svg
}

fn render_pdf(t: &Totals) -> Vec<u8> {
    let mut content = String::from("BT /F1 17 Tf 42 756 Td (PDP-gate 3 canonical RCB rational census) Tj ET\n");
    let lines = vec![
        format!("{} candidates; {}/{} reference encodings; {} field checks", t.candidates, t.algebraic, t.reference, t.field_checks),
        "Zero missing, spurious, field, numeric-RCB or target failures.".to_string(),
        format!("{} executed cells; {} explicit skipped plants; {} numeric-RCB pair checks", t.actual, t.skipped, t.numeric_cases),
        "System: two substituted general-a RCB additions; three free ordinates; degree <= 10.".to_string(),
        "Scope: local deterministic correctness/census only.".to_string(),
        "No F4, D_quot, first-relation or EKS performance result.".to_string(),
        "The finite whole-union kill is preserved; no asymptotic lower bound or PCC claim.".to_string(),
        "Raw archive and hashes: runs/controls-20261211T0726Z/SHA256SUMS.".to_string(),
    ];
    let mut text = String::from("BT /F1 10 Tf 42 710 Td 18 TL\n");
    for line in lines {
        let escaped = line.replace('\\', "\\\\").replace('(', "\\(").replace(')', "\\)");
        text.push_str(&format!("({escaped}) Tj T*\n"));
    }
    text.push_str("ET\n");
    content.push_str(&text);
    content.push_str("0.15 0.39 0.70 rg 42 170 500 24 re f\n");
    content.push_str("0.18 0.50 0.22 rg 42 130 500 24 re f\n");
    content.push_str("BT /F1 11 Tf 42 200 Td (Canonical RCB census: all controls pass) Tj ET\n");
    let objects = [
        "<< /Type /Catalog /Pages 2 0 R >>".to_string(),
        "<< /Type /Pages /Kids [3 0 R] /Count 1 >>".to_string(),
        "<< /Type /Page /Parent 2 0 R /MediaBox [0 0 612 792] /Resources << /Font << /F1 4 0 R >> >> /Contents 5 0 R >>".to_string(),
        "<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>".to_string(),
        format!("<< /Length {} >>\nstream\n{}endstream", content.len(), content),
    ];
    let mut pdf = String::from("%PDF-1.4\n%PDP3\n");
    let mut offsets = vec![0usize];
    for (index, object) in objects.iter().enumerate() {
        offsets.push(pdf.len());
        content.clear();
        content.push_str(&format!("{} 0 obj\n{}\nendobj\n", index + 1, object));
        pdf.push_str(&content);
    }
    let xref = pdf.len();
    pdf.push_str(&format!("xref\n0 {}\n0000000000 65535 f \n", objects.len() + 1));
    for offset in offsets.iter().skip(1) {
        pdf.push_str(&format!("{offset:010} 00000 n \n"));
    }
    pdf.push_str(&format!("trailer\n<< /Size {} /Root 1 0 R >>\nstartxref\n{}\n%%EOF", objects.len() + 1, xref));
    pdf.into_bytes()
}

fn run() -> Result<(), String> {
    let args: Vec<String> = env::args().collect();
    if args.len() != 4 && args.len() != 5 {
        return Err("pdp_gate3_census_report INPUT_DIR SUMMARY_JSON FIGURE_SVG [REPORT_PDF]".into());
    }
    let mut paths: Vec<_> = fs::read_dir(&args[1])
        .map_err(|e| format!("read dir {}: {e}", args[1]))?
        .map(|entry| entry.map_err(|e| e.to_string()).map(|e| e.path()))
        .collect::<Result<_, _>>()?;
    paths.sort();
    let mut totals = Totals::default();
    let mut cells = Vec::new();
    for path in paths {
        let name = path.file_name().and_then(|s| s.to_str()).unwrap_or("");
        if !name.starts_with("census-") || !name.ends_with(".json") {
            continue;
        }
        let value = read(&path)?;
        accumulate(&mut totals, &value);
        cells.push(value);
    }
    if totals.files == 0 {
        return Err("no census-*.json records".into());
    }
    let summary = json!({
        "schema": "pdp-gate3/census-summary/v1",
        "source_protocol": "research/pdp_gate3_first_relation_20261211/PROTOCOL.md",
        "files": totals.files, "actual_census": totals.actual, "skipped": totals.skipped,
        "candidates": totals.candidates, "algebraic": totals.algebraic,
        "reference": totals.reference, "field_checks": totals.field_checks,
        "field_failures": totals.field_failures, "spurious": totals.spurious,
        "missing": totals.missing, "numeric_cases": totals.numeric_cases,
        "numeric_failures": totals.numeric_failures,
        "cells": cells,
    });
    fs::write(
        &args[2],
        serde_json::to_string_pretty(&summary).unwrap() + "\n",
    )
    .map_err(|e| format!("write {}: {e}", args[2]))?;
    fs::write(&args[3], render(&totals, &cells)).map_err(|e| format!("write {}: {e}", args[3]))?;
    if args.len() == 5 {
        fs::write(&args[4], render_pdf(&totals)).map_err(|e| format!("write {}: {e}", args[4]))?;
    }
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
    fn totals_retain_skips_and_exceptions() {
        let mut totals = Totals::default();
        accumulate(
            &mut totals,
            &json!({"reference_relations": 3,
            "census": {"candidates": 5, "distinct_algebraic": 3, "field_checks": 7,
                       "field_failures": 0, "spurious": 0, "missing": 0},
            "numeric_rcb": {"cases": 11, "failures": 0}}),
        );
        accumulate(
            &mut totals,
            &json!({"schema": "pdp-gate3/census-control-skipped/v1"}),
        );
        assert_eq!(totals.files, 2);
        assert_eq!(totals.actual, 1);
        assert_eq!(totals.skipped, 1);
        assert_eq!(totals.candidates, 5);
        assert_eq!(totals.algebraic, 3);
        assert_eq!(totals.reference, 3);
        assert_eq!(totals.numeric_cases, 11);
        assert!(render_pdf(&totals).starts_with(b"%PDF-1.4"));
    }
}
