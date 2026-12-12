# One synthetic index-calculus certificate under a joint budget

Analytic draft for [#7998](https://github.com/isogeny-labs/crypto/pull/7998).
The labels are fixed before sampling. Each accepted quadratic contributes
a signed incidence row. One checked linear combination must equal the
prescribed difference. All attempts are billed.

[Illustrated paper](../../papers/pencil-corridor/corridor.pdf) · [Frozen comparison](PROTOCOL.md) ·
[Claim map and self-review](REVIEW.md) · [Lean replay](proof/README.md) ·
[Open leads](LEADS.md)

The draft argues that a single collector can attain both the working
space order from [#7986](https://github.com/isogeny-labs/crypto/pull/7986)
and the length orders from [#7994](https://github.com/isogeny-labs/crypto/pull/7994).
The key is to search only a neighborhood of a walk computed from the three
installed sums. A missing chain bound keeps the necessary crossings inside.
After commitment the independent verifier locates every requested row
during one sequential pass.

The peak now includes the whole list, verifier and supplied positions.
The immutable receipt trace costs additional storage. All writes and
reads are billed. See §§1–2, 25, 31–32 and 37–38 for assumptions, work,
failure, ranges and limitations. Only the finite contact argument has
a new machine proof. No experiments or comparison with generic algorithms.
