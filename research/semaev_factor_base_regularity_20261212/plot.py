"""Plot the recorded regularities of the finite synthetic fixtures."""
import csv
from pathlib import Path
import matplotlib.pyplot as plt

root = Path(__file__).resolve().parent
with (root / "replay.csv").open() as handle:
    rows = list(csv.DictReader(handle))
arity = [int(row["m"]) for row in rows]
fig, ax = plt.subplots(figsize=(6.3, 3.55), layout="constrained")
plt.rcParams["svg.hashsalt"] = "semaev-factor-base"
ax.plot(arity, [int(row["direct_raw_reg"]) for row in rows], "o-", color="#973324",
        label="Direct presentation", linewidth=2)
ax.plot(arity, [int(row["lift_proven_upper"]) for row in rows], "s--", color="#075c69",
        label="Lift, proved upper bound", linewidth=1.5)
measured = [row for row in rows if row["lift_raw_reg"]]
ax.scatter([int(row["m"]) for row in measured], [int(row["lift_raw_reg"]) for row in measured],
           facecolor="white", edgecolor="#075c69", label="Lift, exact rank replay", zorder=3)
ax.set_yscale("log", base=2)
ticks = [2, 4, 8, 16, 32, 64, 128]
ax.set_yticks(ticks, labels=[str(x) for x in ticks])
ax.set_xticks(arity)
ax.set_xlabel("Number of summands")
ax.set_ylabel("Raw coordinate-ring regularity (log₂ scale)")
ax.grid(axis="y", color="#dee0e4")
ax.legend(frameon=False)
fig.savefig(root / "regularity.svg", metadata={"Date": None})
