"""Render the recorded three-summand remainder degrees."""
import csv
from pathlib import Path
import matplotlib.pyplot as plt

folder = Path(__file__).resolve().parent
with (folder / "replay.csv").open() as handle:
    rows = [row for row in csv.DictReader(handle) if row["m"] == "3"]
plt.rcParams["svg.hashsalt"] = "semaev-remainder-poles"
fig, ax = plt.subplots(figsize=(6.2, 2.95), layout="constrained")
for name, marker, color, size in [("hit", "o", "#973324", 9), ("miss", "s", "#075c69", 5)]:
    subset = [row for row in rows if row["case"] == name]
    ax.plot([int(row["b"]) for row in subset], [int(row["degree"]) for row in subset],
            marker=marker, color=color, linestyle="none", markersize=size,
            label=f"Direct remainder, {name}")
ax.axhline(3, color="#535968", linestyle="--", label="Retained-complement degree bound")
ax.set(xlabel="Factor-base size", ylabel="Degree", xticks=[4, 8, 12], yticks=[3, 4, 8, 12, 16, 20])
ax.grid(axis="y", alpha=0.3)
ax.legend(frameon=False)
fig.savefig(folder / "regularity.svg", metadata={"Date": None})
