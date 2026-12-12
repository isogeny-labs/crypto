"""Render the recorded toy-slice results. Contains no research computations."""
import csv
from pathlib import Path

import matplotlib.pyplot as plt

directory = Path(__file__).resolve().parent
with (directory / "evidence/native-replay.csv").open() as handle:
    rows = list(csv.DictReader(handle))
arity = [int(row["m"]) for row in rows]

plt.rcParams.update({"svg.hashsalt": "semaev-regularity", "font.size": 10})
fig, ax = plt.subplots(figsize=(6.3, 3.65), layout="constrained")
for key, label, color, marker in [
    ("direct_reg", "Direct symmetric equation", "#973324", "o"),
    ("lift_reg", "Quadratic Veronese lift", "#075c69", "s"),
]:
    ax.plot(arity, [int(row[key]) for row in rows], color=color, marker=marker,
            label=label, linewidth=2, markersize=5)
ax.set_yscale("log", base=2)
ax.set_yticks([1, 2, 4, 8, 16, 32, 64, 128], labels=["1", "2", "4", "8", "16", "32", "64", "128"])
ax.set_xticks(arity)
ax.set_xlabel("Number of summands")
ax.set_ylabel("Coordinate-ring regularity (log₂ scale)")
ax.grid(axis="y", color="#d9dce1", linewidth=0.7)
ax.legend(loc="upper left", frameon=False)
ax.annotate("127", (8, 127), xytext=(-9, -1), textcoords="offset points", ha="right", va="center", color="#973324")
ax.annotate("4", (8, 4), xytext=(-8, 7), textcoords="offset points", ha="right", color="#075c69")
fig.savefig(directory / "regularity.svg", metadata={"Date": None})
