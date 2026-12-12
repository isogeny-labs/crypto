# Peak space throughout one synthetic relation stream

[Illustrated paper](../../papers/pencil-peak/stream.pdf) · [Frozen protocol](PROTOCOL.md) · [Claim map and review](REVIEW.md) · [Lean and replay](proof/README.md) · [Leads](LEADS.md)

A sampler must produce one prescribed incidence difference and
commit all terms before the checker supplies positions. How many
bits does it need at its busiest instant? We charge collection,
temporary data, rebuilding, path reconstruction and a single
irrevocable write-only submission. The checker and trace are
separately priced.

| Quantity under the joint constraints in §1 | Result in the draft |
|---|---|
| Expected peak and best worst-case sampler cap | Order p/(1+D) bits for sufficiently large fixed mean allowance D |
| Lower quantile at fixed tail probability ζ in (0,1/4] | Order ζp/(1+D) over policies |
| One allocation also achieving #7966's small switch | O(p) peak with O(e^(−D)pμ log(1/μ)) bits at the switch |
| Explicit receipt indices | Order p log p peak for sufficient fixed allowance |

Here D is measured in gp units above the normalized first and
second baselines, with μ=√A/L in §28 notation. The peak and
switch allocations spend D differently. No leading constants or
least feasible D are claimed. The peak theorem excludes the
separate verifier and trace, whose work still counts.

This is an analytic draft awaiting independent review. The new
formal result concerns fixed transcripts. There is no experiment
or cryptographic performance conclusion.
