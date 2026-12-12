#!/usr/bin/env python3
"""Figure for the torsion-quotient / AF-1 / extension-lead record.
Dependency-free SVG emission (Python only plots values already recorded in results files).
Convert with: rsvg-convert -f pdf -o figure.pdf figure.svg
"""
import math

W, H = 1280, 430
parts = []


def esc(s):
    return s.replace("&", "&amp;").replace("<", "&lt;")


def text(x, y, s, size=11, anchor="middle", weight="normal", style="normal"):
    parts.append(
        f'<text x="{x:.1f}" y="{y:.1f}" font-family="Helvetica,Arial" font-size="{size}" '
        f'text-anchor="{anchor}" font-weight="{weight}" font-style="{style}">{esc(s)}</text>'
    )


def line(x1, y1, x2, y2, color="#333", width=1, dash=None):
    d = f' stroke-dasharray="{dash}"' if dash else ""
    parts.append(f'<line x1="{x1:.1f}" y1="{y1:.1f}" x2="{x2:.1f}" y2="{y2:.1f}" stroke="{color}" stroke-width="{width}"{d}/>')


def circle(x, y, r, color):
    parts.append(f'<circle cx="{x:.1f}" cy="{y:.1f}" r="{r}" fill="{color}"/>')


def square(x, y, r, color):
    parts.append(f'<rect x="{x-r:.1f}" y="{y-r:.1f}" width="{2*r}" height="{2*r}" fill="{color}"/>')


class Panel:
    def __init__(self, ox, title, xl, yl, xr, yr):
        self.ox, self.oy = ox, 60
        self.w, self.h = 330, 250
        self.xr, self.yr = xr, yr
        parts.append(f'<rect x="{ox}" y="{self.oy}" width="{self.w}" height="{self.h}" fill="#fcfcfc" stroke="#999"/>')
        text(ox + self.w / 2, 32, title, 13, weight="bold")
        text(ox + self.w / 2, self.oy + self.h + 34, xl, 11)
        parts.append(f'<text x="{ox-38}" y="{self.oy+self.h/2}" font-family="Helvetica,Arial" font-size="11" text-anchor="middle" transform="rotate(-90 {ox-38} {self.oy+self.h/2})">{esc(yl)}</text>')

    def xy(self, x, y):
        x0, x1 = self.xr
        y0, y1 = self.yr
        sx = self.ox + (x - x0) / (x1 - x0) * self.w
        sy = self.oy + self.h - (y - y0) / (y1 - y0) * self.h
        return sx, sy

    def xticks(self, vals, fmt="{:g}"):
        for v in vals:
            sx, _ = self.xy(v, self.yr[0])
            line(sx, self.oy + self.h, sx, self.oy + self.h + 5)
            text(sx, self.oy + self.h + 18, fmt.format(v), 10)

    def yticks(self, vals, fmt="{:g}"):
        for v in vals:
            _, sy = self.xy(self.xr[0], v)
            line(self.ox - 5, sy, self.ox, sy)
            text(self.ox - 9, sy + 3, fmt.format(v), 10, anchor="end")
            line(self.ox, sy, self.ox + self.w, sy, "#e6e6e6")


# ---------------- Panel A: relations per solve scale as k ----------------
pa = Panel(70, "A. Torsion quotient: relations per solve", "k = |C| (cyclic torsion quotient)", "relations/target ratio", (0.6, 10), (0.6, 12))
pa.xticks([1, 2, 4, 8])
pa.yticks([1, 2, 4, 8, 12])
ks = [1, 2, 4, 8]
meas = [1.000, 2.097, 3.885, 8.354]
pts = [pa.xy(k, k) for k in ks]
for i in range(len(pts) - 1):
    line(*pts[i], *pts[i + 1], "#888", 2)
text(pa.ox + 165, pa.oy + 60, "prediction: ratio = k", 10, style="italic")
for k, v in zip(ks, meas):
    circle(*pa.xy(k, v), 5, "#1f77b4")
square(*pa.xy(4, 3.696), 5, "#d62728")
text(pa.ox + 165, pa.oy + 205, "blue: cyclic C, m = 3", 10)
text(pa.ox + 165, pa.oy + 220, "red: non-cyclic C = E[2], t = x(2P)", 10)
text(pa.ox + 165, pa.oy + 235, "prime-order tie = 1.000 at k = h", 10)

# ---------------- Panel B: AF-1 gain factor M*delta ----------------
pb = Panel(510, "B. AF-1: filter gain factor M·δ vs size", "log2 N (prime-order group)", "M·δ (null = 1)", (10, 26), (0.975, 1.025))
pb.xticks([12, 16, 20, 24])
pb.yticks([0.98, 0.99, 1.0, 1.01, 1.02], "{:.2f}")
series = {
    "M=2": ([1.000, 1.002, 0.998, 0.996], "#1f77b4"),
    "M=4": ([1.008, 1.010, 1.006, 1.000], "#2ca02c"),
    "M=8": ([1.014, 1.016, 1.010, 0.992], "#9467bd"),
    "M=16": ([1.008, 1.012, 1.004, 1.003], "#8c564b"),
    "random null": ([0.994, 0.996, 1.014, 1.001], "#7f7f7f"),
}
bs = [12, 16, 20, 24]
for name, (vals, col) in series.items():
    for b, v in zip(bs, vals):
        circle(*pb.xy(b, v), 4, col)
line(*pb.xy(10, 1.0), *pb.xy(26, 1.0), "#000", 1.5, "5,4")
text(pb.ox + 165, pb.oy + 232, "exact cofactor homomorphism: M·δ = 8 (constant, off scale)", 9)
text(pb.ox + 165, pb.oy + 246, "100,000 pairs per point; every |z| ≤ 1.9; no trend", 9)

# ---------------- Panel C: extension embedding beta ----------------
pc = Panel(950, "C. Extension embedding: base-size exponent β", "", "β = log|F| / log ℓ", (0, 5), (0, 1.6))
pc.xticks([])
pc.yticks([0.25, 0.5, 1.0, 1.5], "{:.2f}")
groups = [("embedded n=2", 1.0874, "#d62728"), ("embedded n=3", 1.0000, "#d62728"),
          ("embedded n=4", 1.0874, "#d62728"), ("Gaudry n=2", 0.5, "#1f77b4"),
          ("Gaudry n=3", 1 / 3, "#1f77b4"), ("Gaudry n=4", 0.25, "#1f77b4")]
bw = 40
for i, (lab, val, col) in enumerate(groups):
    x0 = pc.ox + 22 + i * 50
    _, sy = pc.xy(0, val)
    _, sy0 = pc.xy(0, 0)
    parts.append(f'<rect x="{x0}" y="{sy:.1f}" width="{bw}" height="{sy0-sy:.1f}" fill="{col}"/>')
    text(x0 + bw / 2, sy - 6, f"{val:.2f}", 9)
    parts.append(f'<text x="{x0+bw/2}" y="{pc.oy+pc.h+16}" font-family="Helvetica,Arial" font-size="9" text-anchor="middle" transform="rotate(-25 {x0+bw/2} {pc.oy+pc.h+16})">{esc(lab)}</text>')
for thr, lab in [(0.5, "β = 1/2: relation count Ω(|F|) exceeds rho above"), (0.25, "β = 1/4: sparse linear algebra")]:
    _, sy = pc.xy(0, thr)
    line(pc.ox, sy, pc.ox + pc.w, sy, "#000", 1.2, "4,3")
    text(pc.ox + pc.w / 2, sy - 6, lab, 9)

svg = f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {W} {H}">' + "".join(parts) + "</svg>"
with open("figure.svg", "w") as fh:
    fh.write(svg)
print("wrote figure.svg")
