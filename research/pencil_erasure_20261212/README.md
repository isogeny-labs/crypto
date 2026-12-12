# Complete signed lists after erasure

**Analytic draft in [#8005](https://github.com/isogeny-labs/crypto/pull/8005). Independent review pending.**

[Paper](../../papers/pencil-erasure/erasure.pdf) · [Frozen protocol](PROTOCOL.md) ·
[Claim map and self-review](REVIEW.md) · [Lean replay](proof/README.md) ·
[Next leads](LEADS.md)

One prescribed synthetic index-calculus target is fixed before sampling.
The recorder can erase everything on terminal abort. On submission a verifier
gets a single frozen record and one complete proposed list. It has to judge
any one such list exactly, including cancellations, up to two terms beyond
the sampler limit.

The draft argues that these two relaxations of [#8001](https://github.com/isogeny-labs/crypto/pull/8001)
preserve the orders in bits below. Use the asymptotic regime of §§1–2,
with L = log q and A = log L. The expected column is also a lower scale
with probability tending to one. All costs include the sampler, recorder,
archive, list and independent verifier.

| Evidence at submission | Expected peak | Reachable cap |
|---|---|---|
| Ordered replay | p A log p | p L log p |
| Exact receipt position per accepted term | p log p | p log p |
| Occupied block of width w | p (1 + log(p/w)) | p (1 + log(p/w)) |
| Acceptance alone | p | p |

A shared state must resolve disagreements on every successful continuation.
This lets the lower bound tolerate erased runs. A separate construction
shows why the same argument cannot identify every row from simple paths.
The distributional question for simple paths remains open.

Only the finite structural argument has a new Lean proof. The draft
makes no empirical claim or comparison with generic algorithms.
