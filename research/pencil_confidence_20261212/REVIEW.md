# Self-review and audit of the prior draft

External review pending. Section numbers below refer to the
[manuscript](../../papers/pencil-confidence/confidence.pdf).

## Dependencies

The source is [#7921](https://github.com/isogeny-labs/crypto/pull/7921).
I checked the path normalization, first two missing counts, orbit of a
fixed pair, near-period estimate and repeated-coefficient argument.
The statement about summable tails there concerns bounds in the
number of cuts. The limiting waiting law itself has infinite mean.
The new paper derives the bounds it needs independently. I found no
substantive error in the dependencies used here.

* §2 derives the two-color Poisson law by binomial moments and keeps
  repeated first coefficients as a separate case in §§3 and 8.
* §§4–7 replace convergence at a fixed number of draws with explicit
  bounds for growing horizons. Sending x down to zero in the new profile
  recovers the short-wait coefficient in #7921, including the extra
  full-rank term from small components.
* §8 separates exact zero defects from positive ones. Its plateau is
  one plus twice the missing-one-color failure probability, matching
  the two rare-history terms of #7921. No interchange of a weak limit
  with a mean is used.
* §11 derives the fresh estimates directly by isolations and a
  spanning-tree union bound. §13 derives the expected fresh target
  cost by symmetry of the next draw, used only for the fresh stream.

## Adversarial checks

| Possible error | Check |
|---|---|
| Treat a bridge as two receipts | A crossing pair has one constant, even though both reflected labels cross. The defect counts just the side leaving the cut. |
| Assume nearby reflections for every configuration | Atypical coincident boundary sums are controlled separately. Count small-defect coefficients on those lists using the sumset bound. A short component is separated before applying it. |
| Extend disjoint bridge counts to arbitrary lists | In §6 restrict the exact count to ordinary lists, then extend only the formal inclusion-exclusion weights. The absolute sum costs at most 2^K and is integrated against the exception probability. |
| Forget the two endpoints of the path | Each contributes a missing-edge chance of order 1/p for each short length. On one parity grid, each end supports every second length. |
| Substitute the inverse-wait law everywhere | It would drive scaled failure to zero on taking x large. The first coefficient collision alone leaves a contribution of one on that scale. |
| Assume equal marginal validity implies equal work | At a=1/2 the leading target cap ratio is four for reused against fresh. Positive refresh savings below the §12 threshold still lose under fixed-cap billing. |
| Drop a whole pattern at the third boundary | Each of the three placements of a repeated coefficient contributes B/p. All equal and all distinct unfinished histories together cost O(p^(−2)). This cannot be discarded at a=2. |
| Ignore the threshold equalities | §9 keeps the signed coupon correction at both ties. At an integer jump §10 gives two consecutive possible offsets. The finite partition formula decides exact thresholds with an exact comparison operation. |
| Count an independent recheck as evidence | Checking the same signed path against its polynomial receipts is output validation. Replaying the prefix supplies no new independent stream. |

See [formal scope](proof/README.md) for the two machine-checked steps.
The asymptotics, including the error estimates and plateau ties, still
need independent mathematical review.
