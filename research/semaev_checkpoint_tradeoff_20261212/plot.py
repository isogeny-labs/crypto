"""Render the exact checkpoint optima recorded by the replay."""
import csv
from pathlib import Path
import matplotlib.pyplot as plt

root = Path(__file__).resolve().parent
with (root / "replay.csv").open() as handle:
    rows = [row for row in csv.DictReader(handle)
            if row["m"] == "3" and row["b"] != "3" and row["case"] == "hit"]
plt.rcParams["svg.hashsalt"] = "semaev-checkpoint-optima"
fig, ax = plt.subplots(figsize=(6.3, 3.05), layout="constrained")
for row, color in zip(rows, ["#075c69", "#973324", "#535968"]):
    pairs = [tuple(int(v) for v in item.split(":"))
             for item in row["min_checkpoints_by_degree"].split()]
    d, k = zip(*pairs)
    ax.step(d, k, where="post", color=color, linewidth=2, label=f'Base size {row["b"]}')
    ax.scatter(d, k, color=color, s=11)
ax.set(xlabel="Input-degree cap", ylabel="Minimum retained coefficients",
       xticks=[3, 6, 9, 12, 15, 18])
ax.grid(alpha=0.3)
ax.legend(frameon=False)
fig.savefig(root / "regularity.svg", metadata={"Date": None})
