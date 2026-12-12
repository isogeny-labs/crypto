# One deadline, three sampling rules

[Illustrated paper](../../papers/pencil-slack/slack.pdf) · [Frozen protocol](PROTOCOL.md) · [Claim map](REVIEW.md) · [Lean replay](proof/README.md) · [Leads](LEADS.md)

Charge all work for one prescribed incidence difference, including
failures. Set q=h/(gp)→∞ with q=o(log p), L=log q, A=log L.
For fixed rational β>1 and γ>0 put T=βL+log 2, σ=A^(−γ).
Require failure ≤q^(−β) and a cap 3h+gp(T+σ) on every path.

| Access | Optimal unconditional mean less 3h in units gp, within O(1) |
|---|---|
| Independent | (T+log(1/σ))/2 |
| Ordinary adaptive | 2A−1.5 log A |
| Paid preview | 2A−2 log A |

These are draft mathematical results under gσ/L→∞ in the specified
word model. [pcc:unverified] Each row uses a single policy to meet
the cap and attain the mean precision. Full rank first is infeasible.
The shared leading 3h dominates. No measurements or cryptographic
performance inference. Independent mathematical review pending.
