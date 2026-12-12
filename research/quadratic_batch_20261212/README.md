# The cost of one target under quadratic pencil reuse

[Protocol](PROTOCOL.md) · [Manuscript](../../papers/quadratic-batch/batch.pdf) · [Lean scope](proof/README.md) · [Self-review](REVIEW.md) · [Leads](LEADS.md)

A monic quadratic with two different roots supplies an incidence row
joining them. Each draw uses a fresh constant. Hold the linear
coefficient for L attempts at a time, drawing each new coefficient
independently and uniformly. A fixed target requires a checked signed
combination of observed rows. The one-draw probability of a row is
(p−1)/(2p) at every L, including when a block contains only one draw.

| L | Mean target attempts | Mean full-rank attempts |
|---|---|---|
| 1 | exactly 2p | asymptotic to p log p |
| (log p)⁴ through p/(log p)² | asymptotic to 2p | asymptotic to p log p |
| at least (1+ε)p log p for fixed ε>0 | asymptotic to L+p log p | asymptotic to L+p log p |

The target and full-rank budgets separate by a logarithmic factor in
the intermediate regime. Under long reuse they have different
limiting distributions at the finer scale p. Section 4 gives exact
finite laws including partial blocks and bounds where the asymptotic
table has gaps. The direct procedure receives coefficients and pays
for roots, failures, graph processing and receipt checks.

This is a synthetic relation model and an analytic draft. It does not
establish a cryptographic output, solver speedup or measured timing.
