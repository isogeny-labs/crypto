"""Plot exact kernel thresholds in the critical congruence class."""
import csv
from pathlib import Path
import matplotlib.pyplot as plt

folder = Path(__file__).resolve().parent
with (folder / "replay.csv").open() as handle:
    rows = [r for r in csv.DictReader(handle) if r["r_mod_3"] == "2"]
plt.rcParams["svg.hashsalt"] = "semaev-three-threshold"
fig, ax = plt.subplots(figsize=(6.2, 2.55), layout="constrained")
for case, label, color, marker in [
    ("nonexceptional", "Target not killed by 4n", "#973324", "o"),
    ("killed_by_2n", "Target killed by 2n", "#075c69", "s"),
    ("nonzero_2_torsion", "Nonzero 2-torsion after multiplying by 2n", "#333f55", "x"),
]:
    points = sorted({(int(r["base_degree"]), int(r["first_degree"]))
                     for r in rows if r["torsion_case"] == case})
    ax.scatter([x for x, y in points], [y for x, y in points], marker=marker,
               s=35, color=color, label=label)
ax.set(xlabel="Base degree", ylabel="First certificate-row degree",
       xticks=sorted({int(r["base_degree"]) for r in rows}))
ax.grid(alpha=0.25)
ax.legend(frameon=False, fontsize=8)
fig.savefig(folder / "regularity.svg", metadata={"Date": None})
