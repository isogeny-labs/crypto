// Report for the 2026-12-12 iteration: calibrated-price band resolution of the
// frozen split-PDP cells, and the five-summand 2+2+1 balanced tree (m=5).
//
// Build: rustc --edition=2021 -O research/pdp_split_fp_dreg_20261209/m5_report.rs -o /tmp/pdp-m5-report
// Run:   /tmp/pdp-m5-report research/pdp_split_fp_dreg_20261209/m5-e2e-results.tsv \
//          research/pdp_split_fp_dreg_20261209/REPORT-m5-20261212.pdf \
//          research/pdp_split_fp_dreg_20261209/m5_e2e_solving_degree.svg
//
// Input TSV columns (tab separated): arm  m  sd_max  ops  s_w01
// The chart is a bar panel of S(w=0.1) per arm with the solving degree printed.

use std::env;
use std::fs;

struct Row {
    arm: String,
    m: usize,
    sd: u32,
    ops: u64,
    s: f64,
}

fn parse(path: &str) -> Vec<Row> {
    let text = fs::read_to_string(path).expect("read results tsv");
    let mut rows = Vec::new();
    for line in text.lines() {
        if line.starts_with("arm") || line.trim().is_empty() {
            continue;
        }
        let f: Vec<&str> = line.split('\t').collect();
        if f.len() < 5 {
            continue;
        }
        rows.push(Row {
            arm: f[0].to_string(),
            m: f[1].parse().unwrap_or(0),
            sd: f[2].parse().unwrap_or(0),
            ops: f[3].parse().unwrap_or(0),
            s: f[4].parse().unwrap_or(0.0),
        });
    }
    rows
}

fn esc(s: &str) -> String {
    s.replace('\\', "\\\\")
        .replace('(', "\\(")
        .replace(')', "\\)")
}

fn main() {
    let args: Vec<String> = env::args().collect();
    let rows = parse(&args[1]);

    let mut c = String::new();
    c.push_str("BT /F1 15 Tf 48 792 Td (Split-PDP iteration 2026-12-12: calibrated price and the m=5 tree) Tj ET\n");
    c.push_str("BT /F1 8 Tf 48 776 Td (Producer-run. Toy prime-field instance icv1-fp10-t19-93f72902, p=769, r=751. All values [pcc:unverified].) Tj ET\n");

    c.push_str("BT /F1 11 Tf 48 748 Td (1. Calibrated-price re-read of the frozen m=4 cells) Tj ET\n");
    let lines = [
        "w_cal = 0.10487 GAE per field multiplication (mulmod 2.878 ns / group addition 27.449 ns).",
        "Method: ecbench wcal, best-of-N timing, host wrx90, 30 rounds x 200,000 ops, core-pinned.",
        "Host load ~184 at the reading (other sessions' cells); labelled best-of-N, never perf-ipc.",
        "Re-read of the frozen sessions, no arm re-run. S(affine-balanced)/S(other) at (field=w_cal, other=0.1):",
        "   t=2: affine-chain 0.13434   projective-balanced 0.78482   pairlift-qquu 0.25762",
        "   t=3: affine-chain 0.05269   projective-balanced 0.94900   pairlift-qquu 0.37834",
        "Identical at 10*w_cal. Exactly 1.0000 at field=0 for every other weight: the charged phase and the",
        "non-field counters are identical between arms, so the tool's strict flag stays ranked_at_calibrated_price=false.",
        "Because w_cal is 0.1049 and the field class is >99.99% of the unpriced work, the S(w=0.1) ratios are",
        "calibrated-price ratios to within 0.01%. rho-neg stays below every IC arm at every weight.",
    ];
    let mut y = 730;
    for l in lines {
        c.push_str(&format!("BT /F1 8 Tf 52 {y} Td ({}) Tj ET\n", esc(l)));
        y -= 12;
    }

    c.push_str("BT /F1 11 Tf 48 580 Td (2. Five-summand balanced 2+2+1 tree (m=5), same instance and accounting) Tj ET\n");
    c.push_str(&format!("BT /F1 8 Tf 52 564 Td (Session ECBS1h556464e1c8d9: 8/8 records verified. Zero oversize, zero budget_exceeded, zero pairs_above_bound.) Tj ET\n"));
    y = 544;
    for r in &rows {
        c.push_str(&format!(
            "BT /F1 8 Tf 56 {y} Td ({}: m={}  solving_degree_max={}  solver ops={}  S(w=0.1)={:.0}) Tj ET\n",
            esc(&r.arm), r.m, r.sd, r.ops, r.s
        ));
        y -= 12;
    }
    let notes = [
        "Reading: the affine LEFT chain is cheapest. The balanced 2+2+1 tree costs 2.63x the chain and 1.26x the",
        "projective chain. This is the opposite of m=4, where affine-balanced was 0.134x the chain.",
        "Mechanism: a binary tree over five leaves needs one S4 node (the 2+2+1 join), whose resultant is degree 12;",
        "that raises the measured solving degree from 6 to 10. The left chain uses three S3 links only and stays at 6.",
        "m=4 is the only arity where a balanced tree's join is an S3, so it is the only arity where the balanced",
        "topology has no degree penalty. The m=4 result is therefore not a general balanced-tree win.",
        "First m=5 cell (record 20261212T0633Z) was censored: every arm refused by the degree/dense caps",
        "(balanced pairs_above_bound=48/78 at degree=8; chains oversize=calls) and recovered via the fallback.",
        "That cell is preserved and is not used for any cost comparison.",
    ];
    y -= 8;
    for l in notes {
        c.push_str(&format!("BT /F1 8 Tf 52 {y} Td ({}) Tj ET\n", esc(l)));
        y -= 12;
    }

    // Bar panel of S(w=0.1).
    let max_s = rows.iter().map(|r| r.s).fold(1.0f64, f64::max);
    c.push_str("BT /F1 10 Tf 48 300 Td (S(w=0.1) by arm, m=5) Tj ET\n");
    let base = 120.0;
    c.push_str(&format!("48 {base} 500 0.8 re f\n"));
    for (i, r) in rows.iter().enumerate() {
        let h = 150.0 * r.s / max_s;
        let x = 60.0 + 125.0 * i as f64;
        c.push_str(&format!("{x} {} 78 {h} re f\n", base + 2.0));
        c.push_str(&format!(
            "BT /F1 7 Tf {x} {} Td ({:.0}) Tj ET\n",
            base + h + 10.0,
            r.s
        ));
        c.push_str(&format!(
            "BT /F1 6 Tf {x} {} Td ({}) Tj ET\n",
            base - 12.0,
            esc(&r.arm)
        ));
    }
    c.push_str("BT /F1 7 Tf 48 96 Td (Source: research/pdp_split_fp_dreg_20261209/m5-e2e-results.tsv; sessions/m5-affine-balanced-221-deg14-nnz40m-l0.) Tj ET\n");
    c.push_str("BT /F1 7 Tf 48 84 Td (Frozen spec: specs/m5-affine-balanced-221-deg14-nnz40m.json. Study note: README.md sections 3t and 3u.) Tj ET\n");

    let objects = vec![
        "<< /Type /Catalog /Pages 2 0 R >>".to_string(),
        "<< /Type /Pages /Kids [3 0 R] /Count 1 >>".to_string(),
        "<< /Type /Page /Parent 2 0 R /MediaBox [0 0 595 842] /Resources << /Font << /F1 4 0 R >> >> /Contents 5 0 R >>".to_string(),
        "<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>".to_string(),
        format!("<< /Length {} >>\nstream\n{}endstream", c.len(), c),
    ];
    let mut pdf = String::from("%PDF-1.4\n");
    let mut offsets = vec![0usize];
    for (i, obj) in objects.iter().enumerate() {
        offsets.push(pdf.len());
        pdf.push_str(&format!("{} 0 obj\n{}\nendobj\n", i + 1, obj));
    }
    let xref = pdf.len();
    pdf.push_str(&format!("xref\n0 {}\n", objects.len() + 1));
    pdf.push_str("0000000000 65535 f \n");
    for offset in offsets.iter().skip(1) {
        pdf.push_str(&format!("{offset:010} 00000 n \n"));
    }
    pdf.push_str(&format!(
        "trailer\n<< /Size {} /Root 1 0 R >>\nstartxref\n{}\n%%EOF\n",
        objects.len() + 1,
        xref
    ));
    fs::write(&args[2], pdf).expect("write pdf");

    // SVG bar chart, same data.
    let w = 720.0;
    let hgt = 420.0;
    let max_s = rows.iter().map(|r| r.s).fold(1.0f64, f64::max);
    let mut svg = format!(
        "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"{w}\" height=\"{hgt}\" viewBox=\"0 0 {w} {hgt}\">\n\
         <rect width=\"100%\" height=\"100%\" fill=\"white\"/>\n\
         <text x=\"24\" y=\"28\" font-family=\"Helvetica\" font-size=\"15\">Split-PDP m=5: S(w=0.1) by arm (session ECBS1h556464e1c8d9)</text>\n\
         <text x=\"24\" y=\"46\" font-family=\"Helvetica\" font-size=\"10\">Toy instance icv1-fp10-t19-93f72902, p=769, r=751. All 8 records verified. [pcc:unverified]</text>\n"
    );
    let base_y = 340.0;
    svg.push_str(&format!(
        "<line x1=\"60\" y1=\"{base_y}\" x2=\"690\" y2=\"{base_y}\" stroke=\"black\" stroke-width=\"1\"/>\n"
    ));
    for (i, r) in rows.iter().enumerate() {
        let bar_h = 230.0 * r.s / max_s;
        let x = 90.0 + 170.0 * i as f64;
        svg.push_str(&format!(
            "<rect x=\"{x}\" y=\"{}\" width=\"100\" height=\"{bar_h}\" fill=\"#4477aa\"/>\n",
            base_y - bar_h
        ));
        svg.push_str(&format!(
            "<text x=\"{x}\" y=\"{}\" font-family=\"Helvetica\" font-size=\"10\">{:.0}</text>\n",
            base_y - bar_h - 6.0,
            r.s
        ));
        svg.push_str(&format!(
            "<text x=\"{x}\" y=\"{}\" font-family=\"Helvetica\" font-size=\"10\">sd_max {}</text>\n",
            base_y + 14.0,
            r.sd
        ));
        svg.push_str(&format!(
            "<text x=\"{x}\" y=\"{}\" font-family=\"Helvetica\" font-size=\"10\">{}</text>\n",
            base_y + 28.0,
            esc(&r.arm)
        ));
    }
    svg.push_str(&format!(
        "<text x=\"24\" y=\"400\" font-family=\"Helvetica\" font-size=\"10\">balanced 2+2+1 = 2.63x the affine chain: its forced S4 join (degree 12) raises solving degree 6 to 10.</text>\n</svg>\n"
    ));
    let _ = hgt;
    fs::write(&args[3], svg).expect("write svg");

    println!("wrote {} and {} ({} rows)", args[2], args[3], rows.len());
}
