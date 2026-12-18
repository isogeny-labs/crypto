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

**Observed.** The [base project](https://github.com/isogeny-labs/crypto/tree/6879d3a12a40f678cef78857c29f58df7053a69c/docs/genus2-theta-multipliers) passed its audit with 1,117 declarations. The integrated [target count argument](../docs/genus2-theta-multipliers/TargetCounts.lean) came from the six-file patch with SHA-256 `5bc734c0d93729e04e21528fddb161969c404ee16b4f9063abd09d7bf2709fe5`. The [native check](../docs/genus2-theta-multipliers/return-levels.c) checks a synthetic model in both directions on 20,412 input slots modulo 27 and 183,708 modulo 81 per direction. Repeated one-axis inputs occur. Omitting a projection produced 1,368 failures of the bound of nine per direction modulo 81.

**Derived under hypotheses.** The [return through the three factors](../docs/genus2-theta-multipliers/Transit.lean) reduces surjectivity to an endomorphism of the target. Its ordinary inverse uses the onto identification and the left inverse. The elliptic inverse uses the reverse alignment and `Polar.undo`. This branch requires the target reflection trace, torsion of every target point, divisibility and finite torsion at each level. The original [two-group count argument](../docs/genus2-theta-multipliers/Torsion.lean) remains an alternative. Neither route constructs the two curves.

**Resolved verification delay.** On 17 December the shared build slice reported sustained memory pressure while the local build and isolated Lean check remained live. After the pressure cleared, the integrated project audit passed with 1,123 declarations, zero trusted entries and [552 printed reports](../docs/genus2-theta-multipliers/lean-check.txt). The geometric construction is still open.

## What would unblock it

- [x] Build the tracked project under its pinned Lean version. Audit all tracked modules with [the proof gate](../tools/lean/proof-gate.sh). Match the printed reports to the same revision. Repeat after integrating any candidate patch.
- [ ] Provide a source-linked Lean construction of the actual objects and their geometric laws in the table, including the chosen ordinary order and the actual intersection action.
- [ ] Instantiate the combined theorem in both directions for those objects. Check the resulting statements for any remaining realization hypotheses. Retain independent finite controls for both signs.

An attaining pair suffices for the existence question. Failure of this example would leave open other primes, odd extensions and ordinary orders. A stronger global lower bound requires a separate exclusion over that full range.

## Next discriminating step

Instantiate [Conjugates](../docs/genus2-theta-multipliers/Surface.lean) on the proposed elliptic factor and its conjugate. Verify both trace identities for the same endomorphism and its adjoint, and check the residue modulo 49. Use the conductor-seven lattice as a negative control for the trace criterion. A valid instance supplies the ordinary action. A failed residue rules out that choice of endomorphism. It leaves other choices open.

Recheck when a Lean model of the ordinary factor is available. Use the project gate under the shared build cap and stop at a reproducible failing hypothesis. Realizing this factor would still leave the cover and adjunction obligations above.

## Resolution and history

Unresolved. On 17 December the [local verification](../docs/session-logs/2026-12-17.md) cleared the compiler delay and established the alternative count argument. Geometric realization remains open.
