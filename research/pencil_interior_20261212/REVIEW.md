# Claim map and self-review

[Paper](../../papers/pencil-interior/interior.pdf) · [Protocol](PROTOCOL.md)

| Claim | Written proof | Critical dependency |
|---|---|---|
| Certificate, access and deadline floor | §§2–3 | Affine two-color path, padded word, untouched overlap and paid early exits |
| Independent schedules and rank first excluded | §4 | All six pairs including mixture tails, harmonic potential |
| Uniform mean lower bounds | §§5–8 | Extended translates, two-sided gaps across unseen sums and integrated deficits |
| Implementable switches | §9 | Only the separate preview rule sees b before leaving a |
| Geometry and adaptive probability | §§10–11 | Lift, local coupon distinctness and a bound along every accepted path |
| Both second exits | §12 | Face grid, first edge and alternating walk span |
| All failures charged | §13 | Endpoint triangles counted once, rare first timeout and nontriangular boundaries |
| Unconditional means and all-history cap | §§14–15 | Deterministic initial prefix, reciprocal wait, third checks and precision |

## Formal scope

[Span.lean](proof/Span.lean) proves the projected inequality for
arbitrary step lists satisfying the hypotheses. See the [map](proof/README.md)
and [fresh replay](proof/checks.txt). The drawing, identification
of the face grid, disk separation, probability and affordability
of the policies are written proofs. Earlier papers supply context
and finite lemmas. The draft includes its own written arguments.

## Attempts to falsify the comparison

* A direct receipt can certify the pair at rank one. A lower bound
  for full rank cannot price this output. Section 4 excludes the
  stricter control separately.
* A prefix stopped on first detection need not have the coupon
  law at its realized length. Section 2 gives a counterexample.
  In §14 use the longest eligible walk at the deterministic first
  baseline as a lower bound on availability after extra hits.
  The required second coupons are fixed before drawing from b.
* An independent schedule may stop early, but its padded word is
  fixed before observations. The same reduction would fail for
  adaptive switches. The §7 count excludes the common first edge,
  and §8 uses the hidden sum only under ordinary access.
* First-color hits alone cannot guarantee successful walks. At
  second timeout the grid in §12 forces four nonvertical steps
  regardless of those walks. Without the first hit a triangle
  can enclose just the black endpoint. On early second exits
  the longer observed walk supplies the alternative inequality.
* A first timeout is too frequent to abandon. On its extended
  allocation a rhombus around a first edge has exponent only
  5T/4 up to small errors. Its boundary avoids the first tape.
  This permits multiplication by the timeout probability at fixed
  sums. No such product is used for other rhombi.
* The adaptive tree estimate avoids an allocation factor. Checks
  before the cap use fixed shorter prefixes for circuits crossing
  the third direction. Polygons avoiding it remain closed through
  the full horizon even if other paths later connect the labels.
* Thresholds use comparison of h with integer multiples of g.
  A floor-only value of q can lose the needed precision. The
  worst-case internal work is o(gpδ) under the stated growth
  assumption. The proof makes no bit-cost or storage-rent claim.

The predictions in the frozen comparison agree with the draft
bounds. [pcc:unverified] The paper adapts §§2–8, 10–11 of #7951
and the controls and price arithmetic of #7955. The new joint
claim depends on the first-hit policy, both exits in §12 and
the rare allocation in §13. External review remains pending.
