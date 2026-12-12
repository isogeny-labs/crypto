"""Plot recorded compact-presentation Macaulay certificate dimensions."""
import csv
from pathlib import Path
import matplotlib.pyplot as plt

root = Path(__file__).resolve().parent
with (root / "replay.csv").open() as handle:
    rows = list(csv.DictReader(handle))
hits = [row for row in rows if row["case"] == "hit"]
plt.rcParams["svg.hashsalt"] = "compact-semaev-membership"
fig, axes = plt.subplots(1, 2, figsize=(7, 3.12), layout="constrained")
for m, marker, color in [(2, "o", "#075c69"), (3, "s", "#973324")]:
    selected = [row for row in hits if int(row["m"]) == m]
    b = [int(row["b"]) for row in selected]
    for ax, key in zip(axes, ["degree", "columns"]):
        ax.plot(b, [int(row[key]) for row in selected], marker=marker, color=color,
                label=f"{m} summands", linewidth=2)
        ax.set_xlabel("Factor-base size")
        ax.grid(alpha=0.35)
axes[0].set_ylabel("Certificate degree")
axes[0].set_yticks([2, 3])
axes[0].legend(frameon=False)
axes[1].set_ylabel("Segre–Veronese matrix columns")
axes[1].set_yscale("log")
fig.savefig(root / "regularity.svg", metadata={"Date": None})
