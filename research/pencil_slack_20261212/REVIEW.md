# Claim map and self-review

[Paper](../../papers/pencil-slack/slack.pdf) · [Predictions](PROTOCOL.md) · [Lean scope](proof/README.md)

| Question | Proof | Main point to check |
|---|---|---|
| What counts as success? | §2 | A component indicator witnesses impossibility and a verified path suffices. |
| Why this cap? | §3 | Early wins remain negligible even granting the entire allowance on each earlier tape. Count two untouched labels with their overlap. |
| Why does precommitment pay more? | §4 | Generate the planned word without observing exits. Count a closed pair with both prescribed labels touched. Its failures consume residual probability of order ησ. |
| Why do adaptive costs persist? | §§5–8 | Bound possible third sums on extended tapes. Integrate the hidden second sum penalty while retaining the cost of large conditional waits. |
| Which policies meet both constraints? | §9 | Commit to two walks after seeing both sums. On timeout preserve the remaining split. Preview changes when the first walk can be tested. |
| Which events threaten reliability? | §§10–12 | Use the two-copy bound globally and remove duplicates in the local patches. Distinguish triangles, other short circuits and long circuits. |
| Why is there no allocation factor? | §11, Exposure.witness and Exposure.exposure | A realized product bounds the entire accepted leaf count. No coupon law is assumed conditional on a switch. |
| Are rare waits and checking affordable? | §§13–14 | Sum reciprocal lengths, pay for preview timeout, bound expected third searches and charge worst-case arithmetic separately. |
| Is rank a substitute? | §14 | A rank-one edge can certify the pair. The potential argument rules out full rank within this budget. |

## Independence and counterexamples

* Independent schedules may randomize and stop early. Truncating
  their planned first two lengths at the horizon preserves a
  fixed word after fixing private choices. Applying §4 to adaptive
  schedules would condition on observations. Stopping at the
  first hit in §2 shows exactly why that fails.
* The isolated pair by itself gives only an order η allowance.
  Requiring both endpoints touched on the third tape loses at
  most a bounded factor for short schedules and prevents double
  counting. Early successes outside the horizon are subtracted.
* The common deficit argument does not assume the two blocks
  individually have deterministic lower limits. Equation (4)
  specifically needs the second sum hidden. Buying both sums
  up front makes that step false. Preview pays both purchases.
* The unrestricted policy waiting until a required coupon arrives
  can exceed every finite deadline. The cutoff here must work
  even on a tape consisting entirely of repetitions. Switches
  and fallbacks are chosen without knowledge of the third sum.
* Applying fixed-prefix estimates separately to every allocation
  could cost a factor L. At the baseline B, L exp(−B)=A, larger
  than the vanishing allowance σ. Equation (5) avoids this loss.
* The cap leaves at least gpσ/3 after input costs. Internal work
  is o(gpσ) uniformly. The asymptotic claim is in the stated
  logical word and price comparison model. No exact finite optimum,
  bit complexity, memory rent or shared setup is inferred.

## Verification boundaries

The results match the frozen predictions. [pcc:unverified]
The paper adapts arguments and exposition from #7938 and #7947.
The independent contribution concerns the residual budget,
simultaneous capped policies and variable exposure. See the
[replay record](proof/checks.txt) for the formal finite step.
The geometric, stochastic and arithmetic reductions require
independent review. Rebuilding the PDF and replaying Lean are
checks of the same work, never new empirical observations.
