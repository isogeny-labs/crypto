#!/usr/bin/env python3
"""Two-panel visual record for the degree-D query-bias sweep.

Panel A  t = 1: measured peak Z against degree, per size, with each size's
         matched-null level and the conjectured O(D) Weil ceiling.
Panel B  t = 2: realised zero count against multiplier c, with the Bezout
         ceiling D*c^2 it is compared to.

Hand-written SVG: no plotting library is installed on this host.
"""
import json
import math

W, H = 1180, 520
PAD_L, PAD_R, PAD_T, PAD_B = 74, 24, 54, 62
PW = (W - 60) // 2

COL = {20: "#1b5e9c", 22: "#2a9d8f", 24: "#e07a1f", 26: "#a4303f"}
DCOL = ["#1b5e9c", "#2a9d8f", "#6a4c93", "#e07a1f", "#a4303f"]


def esc(s):
    return (str(s).replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;"))


class Panel:
    """Log-log (or log-y) panel with linear-in-log mapping."""

    def __init__(self, x0, y0, w, h, xlo, xhi, ylo, yhi, logx=True):
        self.x0, self.y0, self.w, self.h = x0, y0, w, h
        self.lx = (math.log10(xlo), math.log10(xhi)) if logx else (xlo, xhi)
        self.ly = (math.log10(ylo), math.log10(yhi))
        self.logx = logx

    def px(self, x):
        v = math.log10(x) if self.logx else x
        return self.x0 + (v - self.lx[0]) / (self.lx[1] - self.lx[0]) * self.w

    def py(self, y):
        v = math.log10(max(y, 1e-12))
        return self.y0 + self.h - (v - self.ly[0]) / (self.ly[1] - self.ly[0]) * self.h


def frame(p, xticks, yticks, xlab, ylab, title, xfmt=str, yfmt=str):
    o = []
    o.append('<rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" fill="#ffffff" '
             'stroke="#c8ccd2" stroke-width="1"/>' % (p.x0, p.y0, p.w, p.h))
    for t in yticks:
        y = p.py(t)
        o.append('<line x1="%.1f" y1="%.1f" x2="%.1f" y2="%.1f" stroke="#e8eaee" '
                 'stroke-width="1"/>' % (p.x0, y, p.x0 + p.w, y))
        o.append('<text x="%.1f" y="%.1f" font-family="Helvetica,Arial" font-size="11" '
                 'fill="#555" text-anchor="end">%s</text>' % (p.x0 - 7, y + 4, esc(yfmt(t))))
    for t in xticks:
        x = p.px(t)
        o.append('<line x1="%.1f" y1="%.1f" x2="%.1f" y2="%.1f" stroke="#e8eaee" '
                 'stroke-width="1"/>' % (x, p.y0, x, p.y0 + p.h))
        o.append('<text x="%.1f" y="%.1f" font-family="Helvetica,Arial" font-size="11" '
                 'fill="#555" text-anchor="middle">%s</text>' % (x, p.y0 + p.h + 17, esc(xfmt(t))))
    o.append('<text x="%.1f" y="%.1f" font-family="Helvetica,Arial" font-size="12.5" '
             'fill="#333" text-anchor="middle">%s</text>'
             % (p.x0 + p.w / 2, p.y0 + p.h + 40, esc(xlab)))
    o.append('<text transform="translate(%.1f,%.1f) rotate(-90)" font-family="Helvetica,Arial" '
             'font-size="12.5" fill="#333" text-anchor="middle">%s</text>'
             % (p.x0 - 48, p.y0 + p.h / 2, esc(ylab)))
    o.append('<text x="%.1f" y="%.1f" font-family="Helvetica,Arial" font-size="13.5" '
             'font-weight="bold" fill="#1a1a1a">%s</text>' % (p.x0, p.y0 - 12, esc(title)))
    return o


def main():
    summ = json.load(open("summary.json"))
    two = json.load(open("twopoint_results.json"))
    o = ['<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" '
         'viewBox="0 0 %d %d">' % (W, H, W, H),
         '<rect width="%d" height="%d" fill="#fbfbfc"/>' % (W, H)]

    # ---------------- Panel A
    A = Panel(PAD_L, PAD_T, PW - PAD_L, H - PAD_T - PAD_B, 1, 64, 1, 100)
    o += frame(A, [1, 2, 4, 8, 16, 32, 64], [1, 2, 5, 10, 20, 50, 100],
               "degree D of the test polynomial",
               "peak  Z = max |S(j)| / sqrt(N)",
               "A.  t = 1: measured peak vs the conjectured O(D) ceiling")
    # conjectured Weil ceiling Z = D
    pts = " ".join("%.1f,%.1f" % (A.px(d), A.py(d)) for d in (1, 64))
    o.append('<polyline points="%s" fill="none" stroke="#b0b4ba" stroke-width="2" '
             'stroke-dasharray="7,5"/>' % pts)
    o.append('<text x="%.1f" y="%.1f" font-family="Helvetica,Arial" font-size="11.5" '
             'fill="#8a8e94" text-anchor="end">conjectured ceiling  Z = O(D)</text>'
             % (A.px(60), A.py(74)))
    for bits_s, s in sorted(summ["sizes"].items(), key=lambda kv: int(kv[0])):
        bits = int(bits_s)
        col = COL.get(bits, "#666")
        ds = sorted(int(d) for d in s["mean_Z_by_degree"])
        pts = " ".join("%.1f,%.1f" % (A.px(d), A.py(s["mean_Z_by_degree"][str(d)]["mean_Z"]))
                       for d in ds)
        o.append('<polyline points="%s" fill="none" stroke="%s" stroke-width="2.2"/>'
                 % (pts, col))
        for d in ds:
            o.append('<circle cx="%.1f" cy="%.1f" r="3.6" fill="%s"/>'
                     % (A.px(d), A.py(s["mean_Z_by_degree"][str(d)]["mean_Z"]), col))
        # matched-null level for this size
        o.append('<line x1="%.1f" y1="%.1f" x2="%.1f" y2="%.1f" stroke="%s" '
                 'stroke-width="1.1" stroke-dasharray="3,4" opacity="0.85"/>'
                 % (A.px(1), A.py(s["null_mean"]), A.px(64), A.py(s["null_mean"]), col))
    # legend
    yl = PAD_T + 10
    for bits_s, s in sorted(summ["sizes"].items(), key=lambda kv: int(kv[0])):
        bits = int(bits_s)
        col = COL.get(bits, "#666")
        o.append('<line x1="%.1f" y1="%.1f" x2="%.1f" y2="%.1f" stroke="%s" '
                 'stroke-width="2.2"/>' % (A.px(1.15), yl, A.px(1.6), yl, col))
        o.append('<text x="%.1f" y="%.1f" font-family="Helvetica,Arial" font-size="11.5" '
                 'fill="#333">%d bits (N = %s), null %.2f</text>'
                 % (A.px(1.75), yl + 4, bits,
                    "{:,}".format(s["curve"]["N"]) if s.get("curve") else "?",
                    s["null_mean"]))
        yl += 17

    # ---------------- Panel B
    x0b = PW + 60
    cs = sorted(two["multipliers"])
    B = Panel(x0b, PAD_T, W - PAD_R - x0b, H - PAD_T - PAD_B,
              1, max(cs) * 1.6, 0.2, 1e13)
    o += frame(B, [1, 10, 1000, 100000, 10000000],
               [1, 100, 10000, 1000000, 100000000, 10000000000, 1000000000000],
               "multiplier c  (test is f(x(kP), x(ckP)) = 0)",
               "number of k with f = 0,  k <= (N-1)/2",
               "B.  t = 2: realised zeros vs the Bezout ceiling D c^2",
               xfmt=lambda t: {1: "1", 10: "10", 1000: "10^3", 100000: "10^5",
                               10000000: "10^7"}[t],
               yfmt=lambda t: {1: "1", 100: "10^2", 10000: "10^4", 1000000: "10^6",
                               100000000: "10^8", 10000000000: "10^10",
                               1000000000000: "10^12"}[t])
    degs = two["degrees"]
    for i, D in enumerate(degs):
        col = DCOL[i % len(DCOL)]
        # Bezout ceiling
        pts = " ".join("%.1f,%.1f" % (B.px(c), B.py(D * c * c)) for c in cs)
        o.append('<polyline points="%s" fill="none" stroke="%s" stroke-width="1.5" '
                 'stroke-dasharray="6,4" opacity="0.55"/>' % (pts, col))
        # realised, product-of-lines family
        vals = [two["cells"]["D%d_c%d_L" % (D, c)]["zeros_mean"] for c in cs]
        pts = " ".join("%.1f,%.1f" % (B.px(c), B.py(v)) for c, v in zip(cs, vals))
        o.append('<polyline points="%s" fill="none" stroke="%s" stroke-width="2.4"/>'
                 % (pts, col))
        for c, v in zip(cs, vals):
            o.append('<circle cx="%.1f" cy="%.1f" r="3.2" fill="%s"/>'
                     % (B.px(c), B.py(v), col))
        # legend swatch in the empty top-left of the panel instead of an
        # inline label: at 13 decades the solid series are only 8 px apart.
        lx = B.px(1.35) + i * 62
        ly = B.py(3.0e10)
        o.append('<line x1="%.1f" y1="%.1f" x2="%.1f" y2="%.1f" stroke="%s" '
                 'stroke-width="2.6"/>' % (lx, ly, lx + 20, ly, col))
        o.append('<text x="%.1f" y="%.1f" font-family="Helvetica,Arial" font-size="11" '
                 'fill="%s">D=%d</text>' % (lx + 25, ly + 4, col, D))
    o.append('<text x="%.1f" y="%.1f" font-family="Helvetica,Arial" font-size="11.5" '
             'fill="#8a8e94">dashed: Bezout ceiling   solid: measured (product of D lines)</text>'
             % (B.px(1.3), B.py(2.2e12)))
    o.append('<text x="%.1f" y="%.1f" font-family="Helvetica,Arial" font-size="11.5" '
             'fill="#444">measured counts flat in c over six orders of magnitude</text>'
             % (B.px(1.3), B.py(55)))

    o.append('<text x="%d" y="%d" font-family="Helvetica,Arial" font-size="11" '
             'fill="#777">Lead LEAD-EXO-low-degree-algebraic-query-bound. '
             'Protocol frozen before measurement; see PROTOCOL.md. [pcc:unverified]</text>'
             % (PAD_L, H - 12))
    o.append('</svg>')
    open("bias.svg", "w").write("\n".join(o))
    print("wrote bias.svg")


if __name__ == "__main__":
    main()
