# Frozen question for #7856

Take d ≥ 4 and primes p > 24d. Draw v uniformly from all nonzero
prime-field elements. Over the geometric closure consider the pencil

    A = X^d + Y Z^(d−1)
    B = Y^d + X Z^(d−1) + v Z^d.

Can one certify, outside an explicit O(poly(d)/p) fraction of v,
a reduced complete-intersection base with trivial unordered projective
stabilizer, smooth generic member and **every** member integral? Require
no line through d geometric base points. Classify the singular members
including endpoints, their local types and discriminant multiplicities.
Seek at most one ordinary node per singular interior member. Count
collisions over the algebraic closure. Allow increasing the explicit
lower bound on p by a fixed polynomial in d to make the estimates
nonvacuous. No unspecified exceptional characteristics.

For each certified v independently sample T uniformly in GL(3,p)
and M uniformly in GL(2,p) and supply only d,p and the dense arrays
of the ordered pair M(A∘T,B∘T). All samples count. Keep the generators
in the same order and mixture in both arms. Allow a deterministic
algorithm one common invertible substitution inferred from the arrays,
with no advice, v, chart, hidden maps, roots or tables supplied. Verify
invertibility, sparse template and reversal on both arrays. On failure
charge the attempt and retain the original input. Require O(d³) field
operations for the entire attempt on all promised samples.

Use the [kernel of #7851](https://github.com/isogeny-labs/crypto/blob/8b6e3de3be41ce096a21bdca653af98196e2a5f2/papers/ambient-pencil-gap/kernel.tex)
to compute the Hilbert function through 2d−2 with fresh normalized sparse
Macaulay elimination each degree. Descending lex X>Y>Z, all first rows
before all second rows. Count unit field additions, subtractions, negations,
multiplications and inversions, even on units, including setup, inverse
and output checks. Separate comparisons, key operations, fill, deletions
and peak logical storage. The geometric input promise is outside this
metric. No direct formula shortcut.

Seek an explicit quartic given/recovered ratio lower bound with probability
at least 1−O(poly(d)/p) and a matching universal ceiling. If false,
establish the mathematical obstruction and a sharp replacement within
this family and policy class. One selector failure alone is insufficient.
No timing, broader prevalence or single-target claim. No new cohort.
The [#7834 audit](https://github.com/isogeny-labs/crypto/pull/7834) remains
pending checkpoint access.
