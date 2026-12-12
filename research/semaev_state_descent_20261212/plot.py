"""Render finite factorization controls from the recorded replay."""
import csv
from pathlib import Path
import matplotlib.pyplot as plt

root = Path(__file__).resolve().parent
with (root / "replay.csv").open() as handle:
    rows = list(csv.DictReader(handle))
arity = [int(row["m"]) for row in rows]
irreducible = [int(row["irreducible_count"]) for row in rows]
plt.rcParams["svg.hashsalt"] = "semaev-state-descent"
fig, ax = plt.subplots(figsize=(6.3, 2.85), layout="constrained")
ax.bar(arity, irreducible, color="#075c69", width=0.55)
for x, y, row in zip(arity, irreducible, rows):
    ax.text(x, y + 1, f'{y} of {int(row["p"])-1}', ha="center", fontsize=9)
ax.set(xlabel="Norm degree", ylabel="Irreducible specializations", xticks=arity, ylim=(0, max(irreducible) + 9))
ax.grid(axis="y", color="#e0e3e6")
ax.set_axisbelow(True)
fig.savefig(root / "regularity.svg", metadata={"Date": None})
