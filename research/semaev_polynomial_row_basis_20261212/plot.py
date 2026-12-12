"""Render the row reduction degrees from the exact pencil replay."""
import csv
from pathlib import Path
import matplotlib.pyplot as plt

root = Path(__file__).resolve().parent
with (root / "replay.csv").open() as handle:
    rows = [row for row in csv.DictReader(handle) if row["m"] == "6"]
d = [int(row["d"]) for row in rows]
reduced = [max(map(int, row["reduced_degrees"].split())) for row in rows]
size = [int(row["b"]) for row in rows]
plt.rcParams["svg.hashsalt"] = "semaev-pencil-row-degrees"
fig, ax = plt.subplots(figsize=(6.2, 2.2), layout="constrained")
ax.plot(size, d, "o-", color="#973324", linewidth=2, label="Direct remainder rows")
ax.plot(size, reduced, "s-", color="#075c69", linewidth=2, label="Reduced pencil basis")
ax.set(xlabel="Base size, six summands", ylabel="Maximum coefficient degree", xticks=size)
ax.grid(alpha=0.35)
ax.legend(frameon=False)
fig.savefig(root / "regularity.svg", metadata={"Date": None})
