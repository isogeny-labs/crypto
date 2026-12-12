"""Render the fixed-base-size cross-arities from the exact replay."""
import csv
from pathlib import Path
import matplotlib.pyplot as plt

folder = Path(__file__).resolve().parent
with (folder / "replay.csv").open() as handle:
    rows = [row for row in csv.DictReader(handle) if row["b"] == "9"]
plt.rcParams["svg.hashsalt"] = "semaev-elimination-degree"
fig, ax = plt.subplots(figsize=(6.3, 3.2), layout="constrained")
arity = [int(row["m"]) for row in rows]
for key, legend, color, marker in [
    ("line_degree", "Coefficient-only eliminant degree", "#973324", "o"),
    ("full_width", "Compact full Macaulay columns", "#075c69", "s"),
]:
    ax.plot(arity, [int(row[key]) for row in rows], color=color, marker=marker,
            linewidth=2, label=legend)
ax.set_yscale("log")
ax.set_xticks(arity)
ax.set_xlabel("Summands (base size fixed at nine)")
ax.set_ylabel("Exact degree or column count (log scale)")
ax.grid(alpha=0.35)
ax.legend(loc="upper left", frameon=False)
fig.savefig(folder / "regularity.svg", metadata={"Date": None})
