# Frozen question for #7861

For d ≥ 14, p > 24d prime, put n=d−1 and take

    A = X^d + X Z^n + C(Y,Z),   B = X^n Y + D(Y,Z).

For each binary tail use the twelve terms Y^i Z^(d−i) with
i in {0,1,2,3,4,5,d−5,d−4,d−3,d−2,d−1,d}. All 24 scalars are
independent uniform field elements including zero. No rejection sampling.
Permit increasing the explicit thresholds by an absolute constant in
d and a fixed polynomial in d for p. Require a bound O(poly(d)/p) for
all excluded choices. Work over the algebraic closure for singularities
and symmetries. Require transverse complete-intersection base with
trivial full unordered projective stabilizer and 3(d−1)² distinct
one-node integral members, all others smooth.

For each certified input independently sample T uniform in GL(3,p)
and M uniform in GL(2,p). Supply only d,p and the two dense arrays
P=M(A∘T,B∘T). Count the whole distribution. Compare

1. P as given,
2. P in a recovered ambient frame, keeping the exact mixture,
3. the same recovery followed by an invertible change to the two sparse
   generators in their original order.

Recovery up to independent nonzero scales on the three axes and on
the ordered forms is allowed. Require deterministic operations on the
arrays, no parameter, roots, special chart, tables or advice. Charge
recognition, transformations, reverse coefficient checks, failure and
certification from scratch in each arm. Check invertibility, support and
leading conditions. On failure pay for the entire attempt and fall back
to P. Require O(d³) field operations for setup even on a failed attempt.
Also compare arms 1 and 2 for T uniform and M fixed at the identity,
without a generator operation. Analyze exceptional mixture directions.

Use the [#7856 kernel](https://github.com/isogeny-labs/crypto/blob/cf45bd6cd8a46dce7d5ee4b804dbae65d4214f17/papers/crossed-pencil-gap/kernel.tex)
on every arm. Return the Hilbert function through 2d−2 using fresh
normalized sparse Macaulay pivots, descending lex X>Y>Z, first-generator
block first. Count unit additions, subtractions, negations, multiplications
and inversions, including leading cancellations, unit scaling and output
checks. Count comparisons, support, fill and peak logical storage
separately. Geometric promise validation and input sampling are outside
the metric. No direct dimension shortcut or elapsed-time claim.

Seek Θ(d⁴) given/fully recovered ratio with probability at least
1−O(poly(d)/p), explicit constants and a matching ceiling. Quantify the
coordinate-only ratio and effect of leaving the generators mixed.
If false, establish a mathematical obstruction and matching attainable
replacement within this frozen class. One failed selector does not suffice.
No new cohort, general prevalence or single-target claim. The finite
audit in [#7834](https://github.com/isogeny-labs/crypto/pull/7834) remains pending.
