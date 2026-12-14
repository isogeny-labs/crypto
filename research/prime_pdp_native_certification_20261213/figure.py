#!/usr/bin/env python3
"""Figure for the native PDP certification study: the census boundary at p = 4093,
the encoding levers, and the certification chain against the lane's record."""
import json, os
import matplotlib
matplotlib.use("Agg")
matplotlib.rcParams["svg.fonttype"] = "none"
import matplotlib.pyplot as plt

H = os.path.dirname(os.path.abspath(__file__))
B = json.load(open(os.path.join(H, "cells", "boundary_p4093.json")))
R = json.load(open(os.path.join(H, "cells", "boundary_p4093_refined.json")))
E = json.load(open(os.path.join(H, "cells", "encoding_sizes_p4093_B20.json")))
C20 = json.load(open(os.path.join(H, "cells", "cert_p4093_B20.json")))
C57 = json.load(open(os.path.join(H, "cells", "cert_p4093_B57_boundary.json")))

fig, ax = plt.subplots(1, 3, figsize=(13.5, 4.2))

# left: the census boundary
rows = {r["B"]: r["non_decomposable"] for r in B["rows"]}
rows.update({r["B"]: r["non_decomposable"] for r in R["rows"]})
bs = sorted(rows)
nd = [rows[b] for b in bs]
ax[0].plot(bs, nd, "o-", color="#1f77b4", ms=3.5)
ax[0].axhline(0, color="gray", lw=0.8)
ax[0].set_yscale("symlog")
ax[0].annotate("boundary B = 57\n2 of 4123 left", xy=(57, 2), xytext=(31, 40),
               arrowprops=dict(arrowstyle="->", lw=0.8), fontsize=8)
ax[0].annotate("vacuous from B = 58", xy=(58, 0), xytext=(34, 0.2), fontsize=8)
ax[0].set_xlabel("factor-base width B")
ax[0].set_ylabel("non-decomposable points (symlog)")
ax[0].set_title("Exact 3-sum census, p = 4093 (step 5, then step 1 from 50)", fontsize=9)
ax[0].grid(alpha=0.3)

# middle: encoding levers
labels = [f"{r['mul']}/{r['reduce']}" for r in E["rows"]]
clauses = [r["clauses"] for r in E["rows"]]
bars = ax[1].bar(labels, clauses, color=["#999", "#777", "#4a7", "#2ca02c"])
for b, c in zip(bars, clauses):
    ax[1].text(b.get_x() + b.get_width() / 2, c, f"{c:,}", ha="center", va="bottom", fontsize=7)
ax[1].axhline(clauses[0] * 0.35, color="#d62728", ls="--", lw=0.9)
ax[1].text(0.05, clauses[0] * 0.355, "P3 demanded 0.35 of schoolbook/div", fontsize=7, color="#d62728")
ax[1].set_ylabel("clauses")
ax[1].set_title("Encoding levers, p = 4093 B = 20", fontsize=10)
ax[1].tick_params(axis="x", labelsize=8)

# right: the chain, this study against the lane's record
names = ["B=20\nthe lane", "B=20\nhere", "B=57 (2775,1337)\nhere", "B=57 (2775,2756)\nhere"]
solve = [C20["lane_comparison"]["lane_solver_s"], C20["solver"]["process_time_s"],
         C57["cells"][0]["solver_wall_s"], C57["cells"][1]["solver_wall_s"]]
check = [C20["lane_comparison"]["lane_checker_s"], C20["checker"]["time_s"],
         C57["cells"][0]["checker_wall_s"], C57["cells"][1]["checker_wall_s"]]
x = range(len(names))
ax[2].bar(x, solve, label="solve", color="#1f77b4")
ax[2].bar(x, check, bottom=solve, label="proof check", color="#ff7f0e")
ax[2].set_xticks(list(x))
ax[2].set_xticklabels(names, fontsize=7)
ax[2].set_yscale("log")
ax[2].set_ylabel("wall seconds (log)")
ax[2].set_title("Certification chain; every cell UNSAT and checked", fontsize=10)
ax[2].legend(fontsize=8)
ax[2].grid(alpha=0.3, axis="y")

fig.suptitle("Native prime-field PDP certification: the census boundary is B = 57 and both of its cells certify [pcc:unverified]", fontsize=9)
fig.tight_layout()
fig.savefig(os.path.join(H, "pdp_native_cert.svg"))
fig.savefig(os.path.join(H, "pdp_native_cert.png"), dpi=58)
print("wrote pdp_native_cert.svg/png")
