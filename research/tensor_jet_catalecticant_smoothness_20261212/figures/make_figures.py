#!/usr/bin/env python3
"""
Pure-stdlib SVG + <64 KiB PNG generator for Arithmetic Tensor-Jet & Catalecticant Smoothness (ATJCS)
across 12..52 bits (strictly ordinary prime-field curves j != 0, 1728, 100% Pure Index Calculus).
"""

import json
import math
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DATA_DIR = ROOT / "data"
FIG_DIR = ROOT / "figures"


def esc(s: str) -> str:
    return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")


def render_png(svg_path: Path, png_path: Path, width: int = 840) -> None:
    rsvg = "/opt/homebrew/bin/rsvg-convert"
    if not Path(rsvg).exists():
        rsvg = "rsvg-convert"
    subprocess.run([rsvg, "-w", str(width), "-o", str(png_path), str(svg_path)], check=True)
    for py_bin in ("/usr/bin/python3", "/opt/homebrew/bin/python3"):
        if Path(py_bin).exists():
            subprocess.run(
                [
                    py_bin,
                    "-c",
                    "import sys\ntry:\n from PIL import Image\n p=sys.argv[1]\n"
                    " im=Image.open(p).convert('RGB').quantize(colors=64, method=Image.Quantize.MEDIANCUT)\n"
                    " im.save(p, optimize=True)\nexcept Exception:\n pass",
                    str(png_path),
                ],
                check=False,
            )
            if png_path.stat().st_size < 60000:
                break
    for w_try in (720, 620, 520):
        if png_path.stat().st_size < 60000:
            break
        subprocess.run([rsvg, "-w", str(w_try), "-o", str(png_path), str(svg_path)], check=True)
    assert png_path.stat().st_size < 65536, f"{png_path} is {png_path.stat().st_size} B (>= 64 KiB)"


def build_scaling_svg(m4: dict, m5: dict) -> str:
    w, h = 880, 410
    out = [
        f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w} {h}" width="{w}" height="{h}" font-family="Helvetica, Arial, sans-serif">',
        '<rect width="100%" height="100%" fill="#ffffff"/>',
        '<text x="440" y="24" text-anchor="middle" font-size="13.5" font-weight="bold" fill="#111827">'
        'ATJCS Pure-IC Scaling Across Strictly Ordinary Prime-Field Curves (12..52 Bits, j != 0, 1728) [pcc:unverified]</text>',
        '<text x="440" y="41" text-anchor="middle" font-size="10.5" fill="#4b5563">'
        'Cold end-to-end F_p + F_r operations &amp; 14-core wall time up to p = 2,251,799,813,685,269 (2.25-Quadrillion r, OLS exp = 0.7128 &lt; 0.75)</text>',
    ]

    def draw_log_panel(x0, y0, pw, ph, title, xlab, ylab, x_min, x_max, y_log_min, y_log_max, xticks, series):
        out.append(f'<rect x="{x0}" y="{y0}" width="{pw}" height="{ph}" fill="#fbfcfd" stroke="#cbd5e1" stroke-width="1"/>')
        out.append(f'<text x="{x0 + pw/2:.1f}" y="{y0 - 8}" text-anchor="middle" font-size="11.5" font-weight="bold" fill="#1e293b">{esc(title)}</text>')
        out.append(f'<text x="{x0 + pw/2:.1f}" y="{y0 + ph + 32}" text-anchor="middle" font-size="10.5" fill="#334155">{esc(xlab)}</text>')
        out.append(f'<text x="{x0 - 38}" y="{y0 + ph/2:.1f}" text-anchor="middle" font-size="10.5" fill="#334155" transform="rotate(-90 {x0 - 38} {y0 + ph/2:.1f})">{esc(ylab)}</text>')

        def px(xv):
            return x0 + (xv - x_min) / (x_max - x_min) * pw

        def py(yv):
            ly = math.log10(max(yv, 1e-9))
            return y0 + ph - (ly - y_log_min) / (y_log_max - y_log_min) * ph

        for xt in xticks:
            xx = px(xt)
            out.append(f'<line x1="{xx:.1f}" y1="{y0}" x2="{xx:.1f}" y2="{y0+ph}" stroke="#e2e8f0" stroke-dasharray="3,3"/>')
            out.append(f'<text x="{xx:.1f}" y="{y0+ph+15}" text-anchor="middle" font-size="9.5" fill="#475569">{xt}</text>')

        for e in range(int(math.ceil(y_log_min)), int(math.floor(y_log_max)) + 1):
            yy = y0 + ph - (e - y_log_min) / (y_log_max - y_log_min) * ph
            out.append(f'<line x1="{x0}" y1="{yy:.1f}" x2="{x0+pw}" y2="{yy:.1f}" stroke="#e2e8f0" stroke-dasharray="3,3"/>')
            out.append(f'<text x="{x0-6}" y="{yy+3:.1f}" text-anchor="end" font-size="9" fill="#475569">10^{e}</text>')

        leg_y = y0 + 16
        for name, color, dash, pts in series:
            if not pts:
                continue
            coords = " ".join(f"{px(bx):.1f},{py(vy):.1f}" for bx, vy in pts)
            d_attr = f' stroke-dasharray="{dash}"' if dash else ""
            out.append(f'<polyline fill="none" stroke="{color}" stroke-width="2.1"{d_attr} points="{coords}"/>')
            for bx, vy in pts:
                out.append(f'<circle cx="{px(bx):.1f}" cy="{py(vy):.1f}" r="3.1" fill="{color}"/>')
            out.append(f'<line x1="{x0+10}" y1="{leg_y-3}" x2="{x0+28}" y2="{leg_y-3}" stroke="{color}" stroke-width="2.2"{d_attr}/>')
            out.append(f'<circle cx="{x0+19}" cy="{leg_y-3}" r="2.6" fill="{color}"/>')
            out.append(f'<text x="{x0+34}" y="{leg_y}" font-size="9.2" fill="#1e293b">{esc(name)}</text>')
            leg_y += 15

    # Panel A: 12..36b Single-Thread F_p ops
    sa = m4["showdown_12_32b_1thread"]
    ea = m4["extended_34_36b_1thread"]
    p8_pts = [(r["bits"], r["probe8_fp_ops"]) for r in sa]
    p5_pts = [(r["bits"], r["pillar5_fp_ops"]) for r in sa] + [(r["bits"], r["pillar5_fp_ops"]) for r in ea]
    at1_pts = [(r["bits"], r["atjcs_fp_ops"]) for r in sa] + [(r["bits"], r["atjcs_fp_ops"]) for r in ea]
    draw_log_panel(
        62, 74, 355, 285,
        "A. 12..36-Bit Matched 1-Thread Pure-IC Ops",
        "Prime Bit-Length (log2 p)", "Cold F_p + F_r Operations",
        11, 37, 3.6, 9.6, [12, 16, 20, 24, 28, 32, 36],
        [
            ("Probe 8 (Semaev S_3 + 1LP)", "#64748b", "5,3", p8_pts),
            ("Pillar V (Bipartite Vieta)", "#d97706", "3,2", p5_pts),
            ("ATJCS Rank-1 Hasse Jet (1T)", "#1d4ed8", "", at1_pts),
        ],
    )

    # Panel B: 32..52b 14-Core Wall Time (seconds)
    sb = m4["showdown_32_46b_14threads"]
    p7_w = [(r["bits"], r["pillar7_wall_ms"] / 1000.0) for r in sb if "pillar7_wall_ms" in r]
    p8_w = [(r["bits"], r["pillar8_wall_ms"] / 1000.0) for r in sb if "pillar8_wall_ms" in r]
    s1_w = [(r["bits"], r["atjcs_b1_wall_ms"] / 1000.0) for r in sb] + [
        (r["bits"], r["result"]["total_wall_ms"] / 1000.0) for r in m4["frontiers_48_and_50b"]
    ]
    s2_w = [(46, m5["matched_46b_stage2_ablation"]["stage2_b1_M64"]["total_wall_ms"] / 1000.0)] + [
        (r["bits"], r["result"]["total_wall_ms"] / 1000.0) for r in m5["stage2_frontiers_48_50_52b"]
    ]
    draw_log_panel(
        495, 74, 355, 285,
        "B. 32..52-Bit 14-Core Pure-IC Wall Time (s)",
        "Prime Bit-Length (log2 p, to 52b = 2.25e15)", "Cold Wall Time (seconds)",
        31, 53, -2.0, 2.7, [32, 36, 40, 44, 48, 52],
        [
            ("Pillar VII (14T B=7)", "#7e22ce", "5,3", p7_w),
            ("Pillar VIII (14T B=4 Arity 1..3)", "#dc2626", "4,2", p8_w),
            ("ATJCS Stage-I (M=32, 32..50b)", "#1d4ed8", "", s1_w),
            ("ATJCS Stage-II (M=64, to 52b @ 5.39 Gops/s)", "#047857", "", s2_w),
        ],
    )

    out.append("</svg>")
    return "\n".join(out)


def build_vojta_homology_svg(m2: dict, m3: dict) -> str:
    w, h = 860, 390
    out = [
        f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w} {h}" width="{w}" height="{h}" font-family="Helvetica, Arial, sans-serif">',
        '<rect width="100%" height="100%" fill="#ffffff"/>',
        '<text x="430" y="24" text-anchor="middle" font-size="13.5" font-weight="bold" fill="#111827">'
        'Vojta / abc Truncated-Radical Quality &amp; Zero-Degeneracy 2-Core Homology Collapse [pcc:unverified]</text>',
        '<text x="430" y="41" text-anchor="middle" font-size="10.5" fill="#4b5563">'
        'Stepanov-Hasse osculating multiplicity k concentrates ramification into one fiber above x(P_0) and eliminates Delta k = 0 cycles (0/5,000)</text>',
    ]

    # Left Panel: Vojta Radical Quality
    x0, y0, pw, ph = 62, 72, 345, 270
    out.append(f'<rect x="{x0}" y="{y0}" width="{pw}" height="{ph}" fill="#fbfcfd" stroke="#cbd5e1"/>')
    out.append(f'<text x="{x0+pw/2:.1f}" y="{y0-8}" text-anchor="middle" font-size="11.5" font-weight="bold" fill="#1e293b">A. Vojta Truncated Radical Quality D / (N_1 + 1)</text>')
    out.append(f'<text x="{x0+pw/2:.1f}" y="{y0+ph+32}" text-anchor="middle" font-size="10.5" fill="#334155">Stepanov-Hasse Multiplicity k</text>')
    out.append(f'<text x="{x0-36}" y="{y0+ph/2:.1f}" text-anchor="middle" font-size="10.5" fill="#334155" transform="rotate(-90 {x0-36} {y0+ph/2:.1f})">Vojta Radical Quality</text>')

    v_rows = m3["part_a_vojta_radical_and_twist_filtering"]["vojta_radical_quality_progression"]
    def px_l(kv): return x0 + (kv / 34.0) * pw
    def py_l(qv): return y0 + ph - (qv / 18.5) * ph

    for yt in [0, 4, 8, 12, 16]:
        yy = py_l(yt)
        out.append(f'<line x1="{x0}" y1="{yy:.1f}" x2="{x0+pw}" y2="{yy:.1f}" stroke="#e2e8f0" stroke-dasharray="3,3"/>')
        out.append(f'<text x="{x0-6}" y="{yy+3:.1f}" text-anchor="end" font-size="9" fill="#475569">{yt}</text>')
    for xt in [1, 4, 8, 16, 32]:
        xx = px_l(xt)
        out.append(f'<text x="{xx:.1f}" y="{y0+ph+15}" text-anchor="middle" font-size="9.2" fill="#475569">{xt}</text>')

    pts_osc = " ".join(f"{px_l(r['multiplicity_k']):.1f},{py_l(r['osculating_radical_quality']):.1f}" for r in v_rows)
    pts_sqf = " ".join(f"{px_l(r['multiplicity_k']):.1f},{py_l(r['squarefree_radical_quality']):.1f}" for r in v_rows)
    out.append(f'<polyline fill="none" stroke="#047857" stroke-width="2.3" points="{pts_osc}"/>')
    out.append(f'<polyline fill="none" stroke="#b91c1c" stroke-width="1.9" stroke-dasharray="5,3" points="{pts_sqf}"/>')
    for r in v_rows:
        out.append(f'<circle cx="{px_l(r["multiplicity_k"]):.1f}" cy="{py_l(r["osculating_radical_quality"]):.1f}" r="3.4" fill="#047857"/>')
        out.append(f'<circle cx="{px_l(r["multiplicity_k"]):.1f}" cy="{py_l(r["squarefree_radical_quality"]):.1f}" r="3.0" fill="#b91c1c"/>')
    out.append(f'<text x="{x0+14}" y="{y0+20}" font-size="9.3" fill="#047857" font-weight="bold">Osculating Hasse Jet: (k+2)/2 -&gt; 17.0 at k=32</text>')
    out.append(f'<text x="{x0+14}" y="{y0+36}" font-size="9.3" fill="#b91c1c">Squarefree Semaev: (k+2)/(k+1) -&gt; 1.03 at k=32</text>')

    # Right Panel: Homology Collapse Bar Chart
    rx0, ry0, rpw, rph = 478, 72, 350, 270
    out.append(f'<rect x="{rx0}" y="{ry0}" width="{rpw}" height="{rph}" fill="#fbfcfd" stroke="#cbd5e1"/>')
    out.append(f'<text x="{rx0+rpw/2:.1f}" y="{ry0-8}" text-anchor="middle" font-size="11.5" font-weight="bold" fill="#1e293b">B. Mean Raw LP Hits / sqrt(|L|) for Full Rank</text>')
    out.append(f'<text x="{rx0-34}" y="{ry0+rph/2:.1f}" text-anchor="middle" font-size="10.5" fill="#334155" transform="rotate(-90 {rx0-34} {ry0+rph/2:.1f})">Threshold K / sqrt(|L|)</text>')

    th = m2["part_b_zero_degeneracy_and_homology_collapse"]["mean_K_over_sqrtL_thresholds"]
    bars = [
        ("Pillar VII", "(B=7, C=24)", th["PillarVII_B7_C24"], "#7e22ce"),
        ("Pillar VIII", "(B=4, C=16)", th["PillarVIII_B4_C16"], "#dc2626"),
        ("ATJCS-B2", "(B=2, C=3)", th["ATJCS_B2_C3"], "#1d4ed8"),
        ("ATJCS-B1", "(B=1, C=2)", th["ATJCS_B1_C2"], "#047857"),
    ]
    for yt in [0, 2, 4, 6, 8]:
        yy = ry0 + rph - (yt / 8.0) * rph
        out.append(f'<line x1="{rx0}" y1="{yy:.1f}" x2="{rx0+rpw}" y2="{yy:.1f}" stroke="#e2e8f0" stroke-dasharray="3,3"/>')
        out.append(f'<text x="{rx0-6}" y="{yy+3:.1f}" text-anchor="end" font-size="9" fill="#475569">{yt}</text>')

    bw = 54
    for idx, (lbl1, lbl2, val, col) in enumerate(bars):
        bx = rx0 + 24 + idx * 80
        bh = (val / 8.0) * rph
        by = ry0 + rph - bh
        out.append(f'<rect x="{bx}" y="{by:.1f}" width="{bw}" height="{bh:.1f}" fill="{col}" rx="2"/>')
        out.append(f'<text x="{bx+bw/2:.1f}" y="{by-6:.1f}" text-anchor="middle" font-size="9.5" font-weight="bold" fill="#111827">{val:.3f}</text>')
        out.append(f'<text x="{bx+bw/2:.1f}" y="{ry0+rph+14}" text-anchor="middle" font-size="9.2" font-weight="bold" fill="#1e293b">{lbl1}</text>')
        out.append(f'<text x="{bx+bw/2:.1f}" y="{ry0+rph+26}" text-anchor="middle" font-size="8.6" fill="#475569">{lbl2}</text>')

    out.append("</svg>")
    return "\n".join(out)


def main():
    m2 = json.load(open(DATA_DIR / "module2_stepanov_hasse_jet_calculus.json"))
    m3 = json.load(open(DATA_DIR / "module3_vojta_abc_smt_jet_design.json"))
    m4 = json.load(open(DATA_DIR / "module4_atjcs_12_to_50b_benchmarks.json"))
    m5 = json.load(open(DATA_DIR / "module5_stage2_52bit_frontier.json"))

    FIG_DIR.mkdir(parents=True, exist_ok=True)
    svg1 = FIG_DIR / "atjcs_12_to_52b_scaling.svg"
    png1 = FIG_DIR / "atjcs_12_to_52b_scaling.png"
    svg2 = FIG_DIR / "catalecticant_vojta_homology_collapse.svg"
    png2 = FIG_DIR / "catalecticant_vojta_homology_collapse.png"

    svg1.write_text(build_scaling_svg(m4, m5), encoding="utf-8")
    svg2.write_text(build_vojta_homology_svg(m2, m3), encoding="utf-8")
    render_png(svg1, png1, width=860)
    render_png(svg2, png2, width=840)
    print(
        f"[PASS] Rendered {svg1.name} ({png1.stat().st_size} B PNG) and "
        f"{svg2.name} ({png2.stat().st_size} B PNG)"
    )


if __name__ == "__main__":
    main()
