#!/usr/bin/env python3
"""Figure for NOTE.md. Frozen evidence script (AGENTS.md no-Python exception,
#8503/#8529 precedent); the canonical implementation is the Rust instrument
src/cryptanalysis/elliptic_net_ic_closure.rs. Rendered with the system
matplotlib."""
import math
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

INK, RHO, ENUM, SOLVE = "#1f2328", "#b4232c", "#1a4f8a", "#2e7d32"
bits = list(range(48, 401, 4))
rho = [0.5*b + 0.5*math.log2(math.pi/4) for b in bits]
enum = [float(b) for b in bits]                      # m! q, m! slack dropped
solve4 = [2.0*b/5.0 for b in bits]                   # m = 4 balance, q^{2/5}

fig, (ax, bx) = plt.subplots(1, 2, figsize=(11, 4.2))

ax.plot(bits, enum, color=ENUM, lw=2.2, label=r"enumerate-and-test floor  $m!\,q$")
ax.plot(bits, rho, color=RHO, lw=2.2, label=r"matched Pollard $\rho$  $\sqrt{\pi q/4}$")
ax.plot(bits, solve4, color=SOLVE, lw=2.0, ls="--",
        label=r"solve regime, $m=4$  $q^{2/5}$ (no Gröbner constant)")
ax.fill_between(bits, rho, enum, color=ENUM, alpha=0.08)
for b in (131, 256):
    ax.axvline(b, color=INK, lw=0.7, ls=":", alpha=0.6)
    ax.annotate(f"{b}", (b, 8), fontsize=8, color=INK, ha="center")
ax.set_xlabel("prime field size (bits)")
ax.set_ylabel(r"$\log_2$ operations")
ax.set_title("A free decomposition test still loses to rho", fontsize=11)
ax.legend(fontsize=8, loc="upper left", frameon=False)
ax.grid(alpha=0.18)

ms = list(range(2, 9))
lq = 131.0
floor = [lq + sum(math.log2(k) for k in range(1, m+1)) for m in ms]
bx.bar([str(m) for m in ms], floor, color=ENUM, alpha=0.85, width=0.6)
bx.axhline(0.5*lq + 0.5*math.log2(math.pi/4), color=RHO, lw=2.0,
           label=r"rho at 131 bits ($2^{65.3}$)")
bx.axhline(lq, color=INK, lw=0.9, ls=":", label=r"$\log_2 q = 131$")
bx.set_ylim(0, 160)
bx.set_xlabel("decomposition length m")
bx.set_ylabel(r"$\log_2$ enumeration floor")
bx.set_title("The m-dependence cancels: floor stays at $m!\\,q$", fontsize=11)
bx.legend(fontsize=8, loc="lower right", frameon=False)
bx.grid(alpha=0.18, axis="y")

fig.suptitle("Net-evaluation route into prime-field index calculus: exponent-level closure "
             "[pcc:unverified]", fontsize=9, color=INK, y=1.00)
fig.tight_layout()
out = "research/elliptic_net_ic_closure_20261217/closure"
fig.savefig(out + ".svg", bbox_inches="tight")
fig.savefig(out + ".png", dpi=170, bbox_inches="tight")
print("wrote", out + ".svg", out + ".png")
