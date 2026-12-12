# Claim map and self-review

| Paper section | Status | Point to check |
|---|---|---|
| 1 | Written synthesis | Divide the upper bound by the lower bound including 3λ. The ratio concerns infima, not every adaptive policy. |
| 2 | Written | A component indicator excludes false outputs. Count all receipt indices and check signed terms. |
| 3 | Written | Extend the two streams on fixed tapes. The probability of early success vanishes for bounded normalized bills. Truncate the planned sum before passing to the limit. |
| 4 | Written | The required lists have at most two and four coupons. The inclusion-exclusion tail uses deterministic baseline lengths and pays for waits after them. |
| 5 | Written | Even boundaries give circuits on the torus. A long simple circuit must pass through some start outside every patch with duplicate witnesses. This uses d^4=o(R). |
| 6 | Written geometry and [Lean square sum](proof/README.md) | Contracting the third direction forces a four-cell staircase. The box dimensions are in grid coordinates. Count both endpoints. |
| 7 | Written geometry and [Lean third sum](proof/README.md) | Divide oriented shapes by twice the perimeter. Count translations by the two smallest widths. Reserve the excess third exponent only on circuits with a third step. |
| 8 | Written | Include all checks up to the hard cutoff in each group. Geometric retries multiply the whole expected bill. The price assumption absorbs a fixed word constant. |
| 9 | Written | The third and fourth tests reuse two blocks. Their failure events are dependent. Bound their joint probability through the union of the two obstructed pairs. |
| 10 | Written, with cited #7934 consequence | The diagonal comparison is for the iterated adaptive asymptotic only. The explicit interval does not rely on uniform errors in that comparison. |

## Stress checks

- One complete matching can suffice on a direct pair. The lower bound
  allows those histories. It does not charge a full infinite planned
  block when early success intervenes.
- A coupon can open two lifted edges. A crude global two-copy bound
  at the proposed block lengths would not even yield a convergent
  geometric tail. The clean section argument in §5 is essential.
- An endpoint edge can be missing when most of a matching is present.
  Waiting for prescribed products changes the information at purchase
  time. It also costs draws. Closure probabilities use smaller fixed
  prefixes without conditioning on completing those products.
- Success checks after every draw with a new traversal could erase
  the advantage. The policy uses a bounded list of actual check times.
  It pays for every failed group, and the first two waits are unbounded
  on individual histories. They cannot give a hard cap.
- A direct certificate can have rank one. Full rank and fixed
  confidence require separate arguments. At bounded g, the required
  internal constant has not been optimized or measured.

The [gate record](proof/checks.txt) covers the scaled arithmetic for
arbitrary finite truncations. The counts feeding the sums and the
price theorem are not formalized. Checked PDF references, diagrams
and layout. Independent mathematical review is pending.
