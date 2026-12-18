# Realizing the diagonal genus-four polarization on Jacobians

- **Status** — `investigating`
- **Kind** — Geometric proof gap
- **Affected work** — [PR #8499](https://github.com/isogeny-labs/crypto/pull/8499), [proof map](../docs/genus2-theta-multipliers/README.md#proof-map-and-scope) and [combined theorem](../docs/genus2-theta-multipliers/Minimum.lean)
- **Next action owner** — T-716 for the explicit elliptic equation and trace certificate. The end-to-end geometric realization is unassigned.
- **Last updated** — 2026-12-18

## Problem

For the example with $q=p=1638609503$, the Lean proof still needs a pair of full diagonal genus-four Jacobians satisfying the hypotheses of `ThetaMinimum.minimum`. The proposed multiplier is $p+1=1638609504$. The ordinary elliptic factor over the quadratic extension has proposed trace $3-2p$ and order of discriminant $-401292123$.

The distinction is visible in the [two theorem statements](../docs/genus2-theta-multipliers/Minimum.lean). `matrixMinimum` quantifies over integral matrices. `minimum` takes a cover presentation, a nonzero direction and restriction data as arguments. To settle attainability it must apply to the actual Jacobians with their principal polarizations. For both directions the underlying objects must agree after swapping source and target.

## Evidence and uncertainty

| Step | Current evidence | Obligation on the same geometric objects |
| --- | --- | --- |
| Candidate and orders | [twentyFour](../docs/genus2-theta-multipliers/Endpoint.lean) enumerates ordered Prym pairs under the square and residue conditions. [classify and excludeSeven](../docs/genus2-theta-multipliers/Conductor.lean) concern the quadratic lattice at this example. | Identify the actual endomorphism order of the given curve and its action on the two covers. |
| Explicit ordinary model | [The cubic group](../docs/genus2-theta-multipliers/ModelRealized.lean) and [geometric specialization](../docs/genus2-theta-multipliers/ModelGeometric.lean) give third and seventh preimages and the full action on seven-torsion. The exchange raised to the fourth power fixes the entire product seven-torsion. | [The shift theorem](../docs/genus2-theta-multipliers/DegreeResult.lean) supplies both identities. Identify the pointwise norm operator as the polarized dual. |
| Integral operator | [SevenImage](../docs/genus2-theta-multipliers/SevenImage.lean) constructs the additive image of $([7],B)$ with $B=F^2+[p+9]$. [SevenFactor](../docs/genus2-theta-multipliers/SevenFactor.lean) derives the two trace equations and residue seven modulo 49. | [ModelGraph](../docs/genus2-theta-multipliers/ModelGraph.lean) identifies the direct image with a graph. Verify the source product model, including the frame for multiplication by seven. |
| Product duals | [ImageSpace](../docs/genus2-theta-multipliers/ImageSpace.lean) proves regularity in the induced space and equality of both kernel counts. [ImageDual](../docs/genus2-theta-multipliers/ImageDual.lean) derives the product adjoints using fiber sums. | Verify the ambient product and source maps and existence of adjoints. The indirect image route also needs the elliptic divisor pullback. |
| Ordinary points | [seedExists](../docs/genus2-theta-multipliers/Surface.lean) constructs a point from an idempotent projection, third preimages, a nonzero three-torsion point and the conjugate-factor laws. | Transport the [81-point bounds on the product and image](../docs/genus2-theta-multipliers/ModelGeometric.lean) to the actual covers by a Frobenius-compatible identification. |
| Intersection | [LocalRings](../docs/genus2-theta-multipliers/LocalRings.lean) treats orders of functions. [Bridge](../docs/genus2-theta-multipliers/Bridge.lean) relates the kernel to its graph. | Construct the two cyclic covers, the signed point actions, local parameters and regularity maps. Verify rotation on classes and pullback in [Divisors](../docs/genus2-theta-multipliers/Divisors.lean). Reconcile the resulting graph with the maps on these covers. |
| Polarization | [Models and Covers](../docs/genus2-theta-multipliers/Descent.lean) describe descent and evaluation of forms. [Restricts](../docs/genus2-theta-multipliers/Minimum.lean) supplies the comparison laws. | Identify regular maps, the field of definition, the two actual adjunctions and evaluation of the principal polarizations. Verify coverage of all competing homomorphisms for the lower bound. |

**Observed.** The [base project](https://github.com/isogeny-labs/crypto/tree/6879d3a12a40f678cef78857c29f58df7053a69c/docs/genus2-theta-multipliers) passed its audit with 1,117 declarations. The integrated [target count argument](../docs/genus2-theta-multipliers/TargetCounts.lean) came from the six-file patch with SHA-256 `5bc734c0d93729e04e21528fddb161969c404ee16b4f9063abd09d7bf2709fe5`. The [native check](../docs/genus2-theta-multipliers/return-levels.c) checks a synthetic model in both directions on 20,412 input slots modulo 27 and 183,708 modulo 81 per direction. Repeated one-axis inputs occur. Omitting a projection produced 1,368 failures of the bound of nine per direction modulo 81.

**Derived under hypotheses.** The [return through the three factors](../docs/genus2-theta-multipliers/Transit.lean) reduces surjectivity to an endomorphism of the target. Its ordinary inverse uses the onto identification and the left inverse. The elliptic inverse uses the reverse alignment and `Polar.undo`. This branch requires the target reflection trace, torsion of every target point, divisibility and finite torsion at each level. The original [two-group count argument](../docs/genus2-theta-multipliers/Torsion.lean) remains an alternative. Neither route constructs the two curves.

**Resolved verification delay.** On 17 December the shared build slice reported sustained memory pressure while the local build and isolated Lean check remained live. After the pressure cleared, the integrated project audit passed with 1,123 declarations, zero trusted entries and 552 printed reports at revision 01cb6966c2. The geometric construction is still open.

## What would unblock it

- [x] Build the tracked project under its pinned Lean version. Audit all tracked modules with [the proof gate](../tools/lean/proof-gate.sh). Match the printed reports to the same revision. Repeat after integrating any candidate patch.
- [ ] Provide a source-linked Lean construction of the actual objects and their geometric laws in the table, including the chosen ordinary order and the actual intersection action.
- [ ] Instantiate the combined theorem in both directions for those objects. Check the resulting statements for any remaining realization hypotheses. Retain independent finite controls for both signs.

An attaining pair suffices for the existence question. Failure of this example would leave open other primes, odd extensions and ordinary orders. A stronger global lower bound requires a separate exclusion over that full range.

## Next discriminating step

Use the [explicit ordinary equation](../docs/genus2-theta-multipliers/README.md#a-direct-certificate-for-the-ordinary-factor). The [chord group](../docs/genus2-theta-multipliers/ModelGroup.lean) and [line sections](../docs/genus2-theta-multipliers/ModelRealized.lean) now include repeated roots. [The coordinate power map](../docs/genus2-theta-multipliers/ModelCoordinate.lean) is a bijective endomorphism over the indicated perfect field. [Two shifts](../docs/genus2-theta-multipliers/ModelShift.lean) suffice for the degree law. [The degree proof](../docs/genus2-theta-multipliers/DegreeActual.lean) gives nonnegative scalars at every integer shift. [Division](../docs/genus2-theta-multipliers/ModelDivision.lean) and the [torsion bounds](../docs/genus2-theta-multipliers/ModelBounds.lean) now apply on the same point group. Prove polarized adjunction and the regularity model. Then transport the product to the geometric factors of both covers, with their actual polarizations. Example.Geometric.curveBoth currently compares two labels on a common point group.

Use the project proof gate under the shared build cap. Compare both orders and both conjugate actions in the native control. The smaller input lattice has seven fourth-power fixed points on seven-torsion before passage to the image. The maximal one has 49. A failure of the geometric identification keeps the endpoint open even if the group calculations pass.

## Resolution and history

Unresolved. On 17 December the [local verification](../docs/session-logs/2026-12-17.md) cleared the compiler delay and established the alternative count argument. Geometric realization remains open.

On 18 December the [ordinary point-group audit](../docs/session-logs/2026-12-18.md) passed with 1,195 declarations and [599 printed reports](../docs/genus2-theta-multipliers/lean-check.txt). The [independent control](../docs/genus2-theta-multipliers/check.rs) checks levels 7, 21, 49 and 63. This proves the algebraic implication under the stated inputs. The construction of the varieties remains unresolved.

The [projection proof](../docs/genus2-theta-multipliers/ImageDual.lean) subsequently passed with 1,260 declarations and [628 matching reports](../docs/genus2-theta-multipliers/lean-check.txt). All 24 Rust tests passed, including enumeration of the projection fibers at level $7m$ and rejection of an incorrect polarization weight. The proof is conditional on the geometric inputs above.

The [local order proof](../docs/genus2-theta-multipliers/ImageFiber.lean) passed with 1,299 audited declarations and 635 matching reports. All 25 Rust tests passed. The formal series control detects loss of the linear term in characteristic seven. It uses synthetic charts and leaves the geometric identification open.

The [explicit model](../docs/genus2-theta-multipliers/ModelExample.lean) passed the [project audit](../docs/genus2-theta-multipliers/lean-check.txt) with 1,700 declarations and 843 printed reports, with zero trusted entries. All 30 Rust tests passed. [Independent projective arithmetic](../docs/genus2-theta-multipliers/model.rs) checks the line laws and associativity on both conjugates, including altered sums as negative controls. The quartic-field check uses points moved by Frobenius on both conjugates. It rejects substitution of the identity and changed scalars for both shifts. The quotient tests compare 299 affine inputs, check all 24 pairs of opposite ordinates per conjugate and detect a dropped root. The [degree calculation](../docs/genus2-theta-multipliers/DegreeResult.lean) subsequently discharged both shifts. The project audit passed with 1,827 declarations, zero trusted entries and 946 printed reports. All 32 Rust tests passed, including independent checks of the symmetric triple and of the product count on 152 small smooth equations. The trace and conjugate labels require only the indicated field data and algebraic closure. The product still requires geometric inputs. The full Jacobian minimum is still open.
