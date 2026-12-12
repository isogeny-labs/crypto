"""Render recorded critical dimensions for translation orders 2 and 4."""
import csv
from pathlib import Path
import matplotlib.pyplot as plt

folder = Path(__file__).resolve().parent
with (folder / "replay.csv").open() as handle:
    rows = list(csv.DictReader(handle))
plt.rcParams["svg.hashsalt"] = "semaev-critical-dimension"
fig, ax = plt.subplots(figsize=(6.25, 2.7), layout="constrained")
for order, color, marker in [("2", "#075c69", "o"), ("4", "#973324", "s")]:
    points = sorted({(int(r["n"]), int(r["dimension"]))
                     for r in rows if r["translation_order"] == order})
    ax.plot([x for x, y in points], [y for x, y in points], marker=marker,
            color=color, linewidth=2, label=f"Translation order {order}")
ax.set(xlabel="n in the critical base degree 3n+1", ylabel="Critical kernel dimension",
       xticks=[1, 2, 3, 4, 5], yticks=[0, 1, 2, 3])
ax.grid(alpha=0.25)
ax.legend(frameon=False)
fig.savefig(folder / "regularity.svg", metadata={"Date": None})
