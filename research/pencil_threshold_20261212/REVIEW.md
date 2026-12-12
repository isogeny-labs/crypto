# Claim map and self-review

[Draft](../../papers/pencil-threshold/threshold.pdf) · [Frozen comparison](PROTOCOL.md)

| Question | Evidence | Review focus |
|---|---|---|
| Which output and access? | §2 | Same receipts, observed indices, signed path, prices and stopping rights |
| Why a common deadline floor? | §3 | Extend early exits to a fixed tree, charge exceptional two-block wins separately |
| What forces six terms? | §4 | Require both endpoint hits in the internal color. Exclude cross-pair collisions by affine constraints |
| Can a randomized schedule do better? | §§4–5 | Exponential moment from the largest block before discarding unbalanced histories. Apply Jensen on the retained set |
| Do any larger sets contribute at this order? | §§6–7 | Torus lift, duplicates, elementary rhombi, longer circuits |
| Why does adaptation help? | §8 | A single test removes four rhombi on the ordinary branch. The costly extended branch is rare |
| Is the third block negligible in the mean? | §9 and Directions.thirdPrefix | Weighted word bound and a separate paid early check, with final verification at the cap |
| Is the price resolution sufficient? | §§10–11 | Round the horizon with explicit slack and let computational slack shrink slowly enough for the fixed-C mean |
| What if full rank is required? | §11 | Potential lower bound rules it out under the proposed cap |

## Falsifier audit

1. The union of untouched endpoints already costs about η. Counting
   closed pairs that also contain an untouched endpoint can double
   count. The §4 events include observed internal edges and require
   both prescribed labels touched. Same-endpoint events are disjoint.
   Different endpoints require a bound on their intersection.
2. A schedule ending with an infinite or unused block is covered by
   the padded word. Success after more than n draws can occur only
   with fewer purchases. Its unconditional probability is negligible
   even after scaling by the correction. Private mixtures do not
   select the observed receipts. That independence is lost under the
   §8 test, so the lower bound cannot transfer to it.
3. An unconditionally small probability of large deviations would
   not itself control their mean contribution. The exponential moment
   in (2) controls the tail before (3) is averaged. The conditional
   Jensen step retains the mass of the balanced region.
4. On the extended branch the first-color pair exponent alone
   falls short. Its boundary uses only later tapes, independent
   of the branch event at fixed sums. No such multiplication is
   assumed for other colors. The label test uses the original
   receipt stream and never sees an unpurchased sum.
5. The unrestricted six-direction bound diverges for a vanishing
   third prefix. The [Lean proof](proof/README.md) excludes immediate
   reversals and counts weighted suffixes for every length. The
   correspondence with circuits, division by the normalizer,
   exponential tail and conversion to mean work are written steps.
6. Section 10 spells out the resolution of exact price comparisons.
   The earlier study used only floor(h/(gp)) for logarithms. Here
   we allow comparison of h with integer multiples of g, and g
   with integer word costs. This supplies a finer approximation
   without a logarithm primitive. The upper bound is conditional on
   that interface. A floor-only oracle need not suffice for β>3.
7. The adaptive mean in §8 is for that construction only. The sharp
   cap expansion does not decide feasibility exactly at C=C*, and
   no constant fractional reduction of total work follows.

The draft agrees with the protocol predictions. [pcc:unverified]
The paper adapts the endpoint argument and geometric lift of #7951.
The six-event comparison, switch, centered optimization and early
check need independent review. The [replay](proof/checks.txt) certifies
the finite directional inequality within its stated scope.
