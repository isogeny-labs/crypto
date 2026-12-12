"""Plot two recorded half-slope Hilbert-function replays."""
import csv
from pathlib import Path
import matplotlib.pyplot as plt

root=Path(__file__).resolve().parent
with (root/"replay.csv").open() as handle:
    rows=[r for r in csv.DictReader(handle) if r["base_degree"]=="15"]
plt.rcParams["svg.hashsalt"]="semaev-three-hilbert"
fig,ax=plt.subplots(figsize=(6.2,2.65),layout="constrained")
for order,color,marker in [("2","#075c69","s"),("5","#973324","o")]:
    sample=[r for r in rows if r["translation_order"]==order]
    ax.plot([int(r["row_degree"]) for r in sample],
            [int(r["dimension"]) for r in sample],
            color=color,marker=marker,label=f"Doubled target order {order}")
ax.set(xlabel="Polynomial row degree",ylabel="Kernel dimension",
       xticks=sorted({int(r["row_degree"]) for r in rows}))
ax.grid(alpha=0.25)
ax.legend(frameon=False)
fig.savefig(root/"regularity.svg",metadata={"Date":None})
