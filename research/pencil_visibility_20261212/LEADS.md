# Leads for one synthetic index-calculus target

These are open tests, not findings. Keep the target fixed, charge every
attempt, and separate sampler cost from evidence cost.

## 1. Can the third tape be vanishingly sparse?

Take an integer r growing up to √L and a large absolute constant D.
Test first and second prefixes of p(log r + D) draws and a third
prefix of Dp/r draws, rounding up. Can the same storage bounds hold
uniformly with visible paths of length O(√(pr)) under the public cap?

Try a patch of width proportional to √(pr) and height proportional
to √(p/r). Coarse steps advance r columns, either horizontally or
with one rise using any of r third-color links. Force a horizontal
step between two crossings to expose a chosen site. End with the
target's horizontal remainder. Requiring a target on the coarse
mesh itself would cost a factor r in probability.

Check joint failure costs for disjoint neighborhoods before summing
over dual trails. Charge overlaps, terminal remainders and conditioning
on one missed site. A loss in area, probability, or the path budget
would invalidate this route. Recheck the original collector's mean
and deadline under the changed minima.

## 2. Can reliability and price alone force enough exposure?

Remove the deterministic successful prefixes. Bound the joint mass of
good geometry and sufficient tape lengths for **every** admissible
policy, or construct an admissible policy that defeats this transfer.
An unconditional average over unrelated triples is insufficient.
The two-color example in §16 only tests the geometry.

## 3. Which costs come from the verification contract?

Study the gap between exactness on any one alternative and checking
only the sampler's committed output with clearly specified trust.
A short output does not price the sampler's working memory. A cheaper
contract needs its own lower bound and a complete reachable bill.

None of these tests would by itself establish a single-target
advantage over generic algorithms.
