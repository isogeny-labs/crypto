# How much of the third sample must we reserve?

[Illustrated paper](../../papers/pencil-ceiling/ceiling.pdf) · [Frozen protocol](PROTOCOL.md) · [Claim map and review](REVIEW.md) · [Lean and replay](proof/README.md) · [Open leads](LEADS.md)

Follow-up to [#8011](https://github.com/isogeny-labs/crypto/pull/8011)
for one prescribed synthetic index-calculus target. Earlier visibility
at a short third prefix left open the hard quota for reliable collection.

Write F=A−(log A)/2. Under the stated deadline, low unconditional
mean and success requirements, the draft bounds the optimal hard
third draw count by

    p(T/3 − F/2 + O(1)).

Every admissible policy needs at least this many draws available up
to an additive constant times p. The constant in the lower bound
can depend on the allowed mean slack. One policy attains the scale
with bounded mean slack. That policy takes Θ(p) third draws on
average, counting failure. It needs Θ(pL) available in the worst case.

A four-label component gives the lower tail bound in §10. The policy
in §27a reduces the third allocation only after both endpoints have
been touched. Section 29a prices the short circuits after that change.
The full bill includes evidence, checking, copies, erasure and all
attempts. See §16 for the sparse quota and missing logarithm controls.

The factor multiplying the remaining additive p term is unresolved.
The Lean file checks a central integer inequality. The rest is a
written argument awaiting independent review. No new experiment,
priority claim or generic performance comparison.
