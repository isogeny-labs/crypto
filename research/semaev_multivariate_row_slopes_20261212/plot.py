"""Render exact first row degrees and the bounds from the replay."""
import csv
from pathlib import Path
import matplotlib.pyplot as plt

root = Path(__file__).resolve().parent
with (root / "replay.csv").open() as handle:
    rows = [row for row in csv.DictReader(handle) if row["m"] == "3"]
base = [int(row["b"]) for row in rows]
lo = [int(row["lower"]) for row in rows]
hi = [int(row["upper"]) for row in rows]
first = [int(row["first_nonzero"]) for row in rows]
plt.rcParams["svg.hashsalt"] = "semaev-full-row-slope"
fig, ax = plt.subplots(figsize=(6.25, 2.75), layout="constrained")
ax.fill_between(base, lo, hi, color="#b7d7dd", label="Proved degree interval")
ax.plot(base, first, "o-", color="#075c69", linewidth=2, label="First nonzero full-chart row")
ax.set(xlabel="Base degree, three summands", ylabel="Certificate degree", xticks=base)
ax.grid(alpha=0.25)
ax.legend(frameon=False)
fig.savefig(root / "regularity.svg", metadata={"Date": None})
