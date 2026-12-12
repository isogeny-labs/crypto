import csv
from pathlib import Path

import matplotlib.pyplot as plt

root = Path(__file__).resolve().parent
with (root / "replay.csv").open() as source:
    rows = list(csv.DictReader(source))

fig, axes = plt.subplots(1, 2, sharey=True, figsize=(7.2, 2.5), layout="constrained")
for axis, order in zip(axes, (2, 5)):
    panel = [row for row in rows if (row["p"], row["base_degree"], row["translation_order"]) == ("5", "15", str(order))]
    degrees = [int(row["row_degree"]) for row in panel]
    axis.bar(degrees, [int(row["generators"]) for row in panel], color="#17596b", label="Generators")
    axis.bar(degrees, [int(row["syzygies"]) for row in panel], color="#a74734", label="First syzygies")
    axis.set(xticks=degrees, xlabel="Row degree", title=f"Doubled target order {order}")
    axis.grid(axis="y", alpha=0.2)
axes[0].set_ylabel("Minimal Betti number")
axes[1].legend(frameon=False, loc="upper left")
plt.rcParams["svg.hashsalt"] = "semaev-graded-resolution"
fig.savefig(root / "betti.svg", metadata={"Date": None})
