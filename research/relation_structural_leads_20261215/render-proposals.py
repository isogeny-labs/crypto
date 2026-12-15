"""Render proposal status from recorded metadata; no research computation."""
from pathlib import Path
import json
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch

q = Path(__file__).resolve().parent
out = q / "reports/search-20261215"
out.mkdir(parents=True, exist_ok=True)
leads = json.loads((q / "LEADS.json").read_text())["leads"]
assert all(x["status"] == "proposed_unexecuted" for x in leads)
fig, ax = plt.subplots(figsize=(10.8, 4.0), layout="constrained")
ax.set_xlim(0, 12)
ax.set_ylim(0, 5)
ax.axis("off")


def box(x, y, w, h, label, proposed=False):
    ax.add_patch(FancyBboxPatch(
        (x, y), w, h, boxstyle="round,pad=0.10", linewidth=1.4,
        edgecolor="#7551a1" if proposed else "#286d64",
        facecolor="#f0eaf7" if proposed else "#e6f3ef",
        linestyle="--" if proposed else "-",
    ))
    ax.text(x+w/2, y+h/2, label, ha="center", va="center", fontsize=9)


def arrow(a, b, proposed=False):
    ax.annotate("", b, a, arrowprops={
        "arrowstyle": "->", "lw": 1.25,
        "linestyle": "--" if proposed else "-",
        "color": "#7551a1" if proposed else "#286d64",
    })


box(.3, 2.0, 3.0, .9, "Observed source\ncertified quotient + coordinates")
box(4.4, 2.0, 3.1, .9, "Observed source\nnative input / S-pair checks")
box(8.5, 2.0, 3.1, .9, "Retained boundary\nworker + parent Tree replays")
arrow((3.4, 2.45), (4.3, 2.45))
arrow((7.6, 2.45), (8.4, 2.45))
box(.3, 3.8, 3.0, .7, "PROPOSED L2\ninternal basis + compiled plan", True)
box(4.4, 3.8, 3.1, .7, "PROPOSED L1 — first\nshared symbolic work", True)
arrow((1.8, 3.7), (1.8, 3.0), True)
arrow((5.95, 3.7), (5.95, 3.0), True)
box(.3, .35, 3.0, .9, "PROPOSED L3\ncoprime quotient charts\ncoverage conditional on refusals", True)
arrow((1.8, 1.35), (1.8, 1.9), True)
ax.text(7.95, .85, "All setup, plans, selection, branches and proofs stay paid.\nNo new timing / degree / scalar result.\nSolid: reviewed source. Dashed: unexecuted proposal.",
        ha="center", va="center", fontsize=10, color="#263548")
ax.set_title("Structural relation successors — source audit 20261215", loc="left", fontsize=13)
fig.savefig(out / "proposals.svg")
p = out / "proposals.svg"
p.write_text("\n".join(line.rstrip() for line in p.read_text().splitlines())+"\n")
fig.savefig(out / "proposals.png", dpi=150)
plt.close(fig)
