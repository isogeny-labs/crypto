"""Render the observed determinant/pole tradeoff from the native replay."""
import csv
from pathlib import Path
import matplotlib.pyplot as plt

root = Path(__file__).resolve().parent
with (root / "replay.csv").open() as handle:
    row = next(csv.DictReader(handle))
points = [tuple(int(v) for v in token.split(":")) for token in row["cap_det_pole"].split()]
cap, determinant, pole = zip(*points)
plt.rcParams["svg.hashsalt"] = "semaev-trace-pivot"
fig, ax = plt.subplots(figsize=(6.25, 2.4), layout="constrained")
ax.plot(cap, determinant, "s-", color="#075c69", linewidth=2, label="Determinant vanishing order")
ax.plot(cap, pole, "o-", color="#973324", linewidth=2, label="Remaining output pole")
ax.set(xlabel="Allowed output pole order", ylabel="Order at the chart boundary", xticks=cap)
ax.grid(alpha=0.3)
ax.legend(frameon=False)
fig.savefig(root / "regularity.svg", metadata={"Date": None})
