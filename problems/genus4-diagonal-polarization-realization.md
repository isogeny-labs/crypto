# Realizing the diagonal genus-four polarization on Jacobians

- **Status** — `investigating`
- **Kind** — Geometric proof gap and a separate local verification delay
- **Affected work** — [PR #8499](https://github.com/isogeny-labs/crypto/pull/8499), [proof map](../docs/genus2-theta-multipliers/README.md#proof-map-and-scope) and [combined theorem](../docs/genus2-theta-multipliers/Minimum.lean)
- **Next action owner** — T-714 for the local-order audit. The end-to-end geometric realization is unassigned.
- **Last updated** — 2026-12-17

## Problem

For the example with $q=p=1638609503$, the Lean proof still needs a pair of full diagonal genus-four Jacobians satisfying the hypotheses of `ThetaMinimum.minimum`. The proposed multiplier is $p+1=1638609504$. The ordinary elliptic factor over the quadratic extension has proposed trace $3-2p$ and order of discriminant $-401292123$.

The distinction is visible in the [two theorem statements](../docs/genus2-theta-multipliers/Minimum.lean). `matrixMinimum` quantifies over integral matrices. `minimum` takes a cover presentation, a nonzero direction and restriction data as arguments. To settle attainability it must apply to the actual Jacobians with their principal polarizations. For both directions the underlying objects must agree after swapping source and target.

## Evidence and uncertainty

| Step | Current evidence | Obligation on the same geometric objects |
| --- | --- | --- |
| Candidate and orders | [twentyFour](../docs/genus2-theta-multipliers/Endpoint.lean) enumerates ordered Prym pairs under the square and residue conditions. [classify and excludeSeven](../docs/genus2-theta-multipliers/Conductor.lean) concern the quadratic lattice at this example. | Realize the elliptic factor and its endomorphisms. Supply the two trace identities and the nonzero residue modulo 49 in [Conjugates](../docs/genus2-theta-multipliers/Surface.lean). |
| Ordinary points | [seedExists](../docs/genus2-theta-multipliers/Surface.lean) constructs a point from an idempotent projection, third preimages, a nonzero three-torsion point and the conjugate-factor laws. | Match the choices across the two covers using the identification in [Ambient](../docs/genus2-theta-multipliers/Ambient.lean). Prove the three-torsion bound used in [Frobenius](../docs/genus2-theta-multipliers/Frobenius.lean). |
| Intersection | [LocalRings](../docs/genus2-theta-multipliers/LocalRings.lean) treats orders of functions. [Bridge](../docs/genus2-theta-multipliers/Bridge.lean) relates the kernel to its graph. | Construct the two cyclic covers, the signed point actions, local parameters and regularity maps. Verify rotation on classes and pullback in [Divisors](../docs/genus2-theta-multipliers/Divisors.lean). Reconcile the resulting graph with the maps on these covers. |
| Polarization | [Models and Covers](../docs/genus2-theta-multipliers/Descent.lean) describe descent and evaluation of forms. [Restricts](../docs/genus2-theta-multipliers/Minimum.lean) supplies the comparison laws. | Identify regular maps, the field of definition, the two actual adjunctions and evaluation of the principal polarizations. Verify coverage of all competing homomorphisms for the lower bound. |

**Observed.** The [published project at 6879d3a12a](https://github.com/isogeny-labs/crypto/tree/6879d3a12a40f678cef78857c29f58df7053a69c/docs/genus2-theta-multipliers) and the candidate patch in the PR description have different verification scopes. The patch has SHA-256 `5bc734c0d93729e04e21528fddb161969c404ee16b4f9063abd09d7bf2709fe5`. Its C test checks a synthetic model in both directions on 20,412 input slots modulo 27 and 183,708 modulo 81 per direction. Repeated one-axis inputs occur. Omitting a projection produced 1,368 failures of the bound of nine per direction modulo 81.

**Pending argument.** In the new branch of the draft proof, a return through the three factors would reduce surjectivity to an endomorphism of the target. Its ordinary inverse uses the onto identification and the left inverse. The elliptic inverse uses the reverse alignment and `Polar.undo`. This branch requires the target reflection trace, torsion of every target point, divisibility and finite torsion at each level. The original [two-group count argument](../docs/genus2-theta-multipliers/Torsion.lean) remains an alternative. Neither route constructs the two curves.

**Resource limit.** On 17 December the shared build slice reported sustained memory pressure while the local build and isolated Lean check remained live. The full project audit was queued behind the build. The four PR checks do not certify the Lean patch. A delayed compiler supplies no evidence against the geometric example.

## What would unblock it

- [ ] Build the tracked project under its pinned Lean version. Audit all tracked modules with [the proof gate](../tools/lean/proof-gate.sh). Match the printed reports to the same revision. Repeat after integrating any candidate patch.
- [ ] Provide a source-linked Lean construction of the actual objects and their geometric laws in the table, including the chosen ordinary order and the actual intersection action.
- [ ] Instantiate the combined theorem in both directions for those objects. Check the resulting statements for any remaining realization hypotheses. Retain independent finite controls for both signs.

An attaining pair suffices for the existence question. Failure of this example would leave open other primes, odd extensions and ordinary orders. A stronger global lower bound requires a separate exclusion over that full range.

## Next discriminating step

Check the isolated `transitTwice` identity, then `CountInput.onto` and the application in `reverseMap`. The candidate patch contains the source and replay commands. Use the existing build slice with one Lean thread and the project directory alone. Preserve the live jobs and resource limits. Recheck when the compilers exit or shared memory pressure clears.

A successful audit would allow replacing the two-group count hypothesis with the stated alternative in this proof. A term error calls for correcting the indicated proof. A failed control calls for checking the two factor maps and their directions. If the host remains constrained, retain the pending status and original source revision.

## Resolution and history

Unresolved. The [17 December log](../docs/session-logs/2026-12-17.md) records the staged checks, the pending audit and the native controls for PR #8499.
