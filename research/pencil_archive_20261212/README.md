# Keeping evidence for one synthetic index-calculus target

**Analytic draft in [#8001](https://github.com/isogeny-labs/crypto/pull/8001). Independent review pending.**

[Illustrated paper](../../papers/pencil-archive/archive.pdf) · [Frozen protocol](PROTOCOL.md) ·
[Claim map and self-review](REVIEW.md) · [Lean proof and replay](proof/README.md) ·
[Open leads](LEADS.md)

The [previous draft](https://github.com/isogeny-labs/crypto/pull/7998)
billed the scan and kept the sealed trace outside working space.
This draft counts the recorder, entire archive, sampler, submission
and verifier together. One fixed pair must be certified on a fresh run.
All failures count.

Under §§1–2 let U = 1 + log(p/w), L = log q and A = log L.
Entries are proposed sharp orders in bits. The first two columns of
costs concern the combined system. The last provisions an isolated
recorder for arbitrary tapes through the three-installation horizon.

| Audit capability | Expected peak | Reachable cap | Universal capacity |
|---|---|---|---|
| Ordered lossless replay | p A log p | p L log p | p L log p |
| Any exact position per edge | p log p | p log p | p log p |
| Any occupied block of width w | p U | p U | p log(1+pL/w) |
| Presence | p | p | p |

The last three rules rely on a trusted recorder. Positions can lose
multiplicity, blocks can lose order, and presence can lose location.
The draft retains the earlier mean work and length guarantees using
a separate guard. The lower bound also covers terminal-only universal
queries if every failed history remains auditable. No empirical or
cryptographic performance inference follows.
