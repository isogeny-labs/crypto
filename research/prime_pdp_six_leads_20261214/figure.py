#!/usr/bin/env python3
"""Figure for the six-lead wave: the boundary panels against the counting bound and the
coverage model, the controlled proof-complexity ladder, and the L4 encoder comparison."""
import json, os, math
import matplotlib
matplotlib.use("Agg")
matplotlib.rcParams["svg.fonttype"] = "none"
import matplotlib.pyplot as plt
from math import comb

H = os.path.dirname(os.path.abspath(__file__))
L1 = json.load(open(os.path.join(H, "cells", "l1_boundary_scaling.json")))
L3 = json.load(open(os.path.join(H, "cells", "l3_proof_complexity.json")))
L4 = json.load(open(os.path.join(H, "cells", "l4_encoding_gap.json")))

fig, ax = plt.subplots(1, 3, figsize=(14, 4.3))

# left: per-curve boundaries, the model, the counting bound, and the dead fourth-root reading
ps = sorted(int(k) for k in L1["primes"])
for i, p in enumerate(ps):
    bs = L1["primes"][str(p)]["boundaries"]
    ax[0].scatter([p] * len(bs), bs, s=18, color="#1f77b4",
                  label="panel curves" if i == 0 else None, zorder=3)
    ax[0].scatter([p], [L1["primes"][str(p)]["median"]], s=70, marker="_", color="#d62728",
                  label="panel median" if i == 0 else None, zorder=4)
grid = [900, 2000, 5000, 10000, 20000]
ax[0].plot(grid, [(6 * p * math.log(p)) ** (1 / 3) for p in grid], "-", color="#2ca02c",
           label="model (6 p ln p)^(1/3), post hoc")
nec = []
for p in grid:
    B = 1
    while 8 * comb(B, 3) < p:
        B += 1
    nec.append(B)
ax[0].plot(grid, nec, "--", color="#555", label="counting bound: 8*C(B,3) >= #E")
ax[0].plot(grid, [33.0 * (p / 1021) ** 0.25 for p in grid], ":", color="#999",
           label="the refuted fourth-root reading")
ax[0].scatter([1021, 4093], [40, 57], marker="^", s=45, color="#ff7f0e",
              label="published single curves", zorder=5)
ax[0].set_xscale("log"); ax[0].set_yscale("log")
ax[0].set_xlabel("prime p"); ax[0].set_ylabel("census boundary width")
ax[0].set_title("L1: the boundary is curve-dependent", fontsize=10)
ax[0].legend(fontsize=6); ax[0].grid(alpha=0.3, which="both")

# middle: the controlled ladder
rows = L3["controlled_ladder"]["rows"]
bs = [r["B"] for r in rows]
ax[1].plot(bs, [r["core_lemmas"] for r in rows], "o-", color="#1f77b4", label="core lemmas")
ax[1].plot(bs, [r["resolution_steps"] for r in rows], "s-", color="#ff7f0e", label="resolution steps")
ax[1].plot(bs, [r["clauses"] for r in rows], "^--", color="#999", label="clauses in the formula")
ax[1].annotate("core dips at the boundary on this seed only\n(P3a failed; validation found it seed-fragile)", xy=(57, rows[-1]["core_lemmas"]),
               xytext=(12, 6.5e5), fontsize=6.5, arrowprops=dict(arrowstyle="->", lw=0.8))
ax[1].set_yscale("log"); ax[1].set_xlabel("factor-base width B")
ax[1].set_title("L3: controlled ladder, one fixed target", fontsize=10)
ax[1].legend(fontsize=7); ax[1].grid(alpha=0.3)

# right: L4, predicted against measured
arms = L4["arms"]
labels = ["clauses", "solve time", "propagations\nper conflict"]
measured = [L4["ratios"]["clauses_projective_over_slope"],
            L4["ratios"]["time_projective_over_slope"],
            L4["ratios"]["propagations_per_conflict_projective_over_slope"]]
predicted = [2.0, 5.0, 5.0]
x = range(len(labels))
ax[2].bar([i - 0.2 for i in x], predicted, width=0.4, color="#ccc", label="predicted (band edge)")
ax[2].bar([i + 0.2 for i in x], measured, width=0.4, color="#1f77b4", label="measured")
for i, m in enumerate(measured):
    ax[2].text(i + 0.2, m, "%.2f" % m, ha="center", va="bottom", fontsize=7)
ax[2].axhline(1.0, color="gray", lw=0.8)
ax[2].set_xticks(list(x)); ax[2].set_xticklabels(labels, fontsize=8)
ax[2].set_ylabel("projective / slope")
ax[2].set_title("L4: naming the slope does not explain the gap", fontsize=10)
ax[2].legend(fontsize=7); ax[2].grid(alpha=0.3, axis="y")

fig.suptitle("Six leads on prime-field PDP: 7 of 17 preregistered predictions held; see ERRATA.md [pcc:unverified]", fontsize=9)
fig.tight_layout()
fig.savefig(os.path.join(H, "six_leads.svg"))
fig.savefig(os.path.join(H, "six_leads.png"), dpi=58)
print("wrote six_leads.svg/png")
