# Claim map and self-review

| Section | Proof status | Point to audit |
|---|---|---|
| 1 | Synthesis of §§2–9 | Constants need growing g. Subtract the common 3h before comparing corrections. |
| 2 | Written | Uniform affine normalization gives random positions. Dominate short histories by fixed tapes. Absorb expensive two-installation histories into the draw bill in (1). |
| 3 | [Lean core](proof/README.md), written probability application | The old component and its image stay closed for any third prefix. Randomized precommitment is independent of all tapes. |
| 4 | Written | Two gaps confine the component even with the other matching completed. The upper bound on shared forbidden lists holds conditional on the first two distinct coefficients. The third choice is still fresh. |
| 5 | Written | Each nonloop coupon has two copies. Long circuits may wind. Use parity and the injective disk only for short circuits. |
| 6 | Written | Condition on coefficient differences to count duplicate coupons near an endpoint. Discarding the factor two for arbitrary circuits would be unjustified. |
| 7 | Written | A circuit avoiding the third direction spans the whole open walk. Use a union over deterministic prefixes for each possible gap. |
| 8 | Written | Charge the whole group, including failed walks, control, duplicates, searches and independent verification. |
| 9 | Written | Fixed confidence permits failure. Rank demands all labels. Neither criterion inherits the adaptive correction for a pair. |

## Checks against selection effects

* Giving away the third matching is only a lower-bound relaxation.
  In the upper construction a long final block has a hard cutoff and
  periodic success tests. Charging every draw up to the cap even after
  stopping would mask the separation.
* The translated sets in §4 overlap. Only pairs with disjoint forbidden
  lists use the covariance sign. The concentration event is built
  before selecting lengths and applies simultaneously to all shorter
  prefixes. Treating stopped data as independent draws conditional on
  their observed length could give a false bound.
* In §7 the walk length can be one. The harmonic sum includes that
  case, and the policy pays for the long second prefix when it occurs.
  Repeated coefficients, short periods and path ends remain in the
  retry cost. A path of one edge can certify the pair at rank one.
* The charge is for logical word operations and source prices. There
  is no conversion to bit cost or wall time. No free optimization or
  cross-target amortization is used.

The paper builds with resolved references and the linked sources and
figures were inspected. The [formal checks](proof/checks.txt) cover
the obstruction and counting lemma only. External mathematical review
is pending.
