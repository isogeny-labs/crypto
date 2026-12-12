# What must survive the first switch with a paid scan?

[Paper](../../papers/pencil-scan/scan.pdf) · [Frozen protocol](PROTOCOL.md) · [Claim map and self-review](REVIEW.md) · [Lean replay](proof/README.md) · [Leads](LEADS.md)

Take the single incidence certificate of [#7962](https://github.com/isogeny-labs/crypto/pull/7962).
The sampler decides which edges to claim. The checker gets one
paid scan to supply their receipt indices after commitment.
How much information must pass to the continuation just before
the second sum is revealed?

With L=log q, A=log L and μ=√A/L, the draft derives the following
bounds under the joint mean, deadline and error conditions of §1.
Here D is the fixed additive mean allowance in units of gp.

| First-switch comparison | Bits |
|---|---|
| Explicit indices | (1/2+o(1))p log₂ p to leading order |
| Scan using a presence bitmap | At most (p−1)/2+O(log p) |
| Scan using sparse missing edges | O(e^(−D)pμ log(1/μ)) on every history for sufficiently large fixed D |
| Any eligible scan rule | Ω(e^(−D)pμ log(1/μ)) in expectation and hence for its cap |

The order matches even with deliberate forgetting. The
high-probability result matches the logarithmic exponent. A
geometric mixture in §26 rules out a universal positive multiple
at that confidence. The numerical leading constant, least
feasible allowance and optimal peak space remain open.

Analytic draft awaiting independent review. The gate and fresh
replay cover the finite counting implication (6). No experiments,
cryptographic claims or inference about a generic speed advantage.
