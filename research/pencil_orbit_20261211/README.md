# Optimal ambient coordinates for the sparse Lefschetz family

[Frozen question](QUESTION.md) · [PR #7865](https://github.com/isogeny-labs/crypto/pull/7865) · [Lean source](proof/Orbit.lean)

## Certificate

Take d ≥ 160, n=d−1, N=3n² and E=2N(N−1)+26. For prime p > 2E
the excluded fraction of the original 24-scalar law is at most E/p.
Begin with the [geometric and derivative tests of #7861](https://github.com/isogeny-labs/crypto/blob/b25063aa6e8dd5b0ed03c1aa5731a15148364e3f/papers/lefschetz-pencil-gap/lefschetz.pdf).
At Y=1 take the constant through fifth coefficients of C(1,z),D(1,z)
as two quintics. Require nonzero homogeneous resultant, and nonzero
determinants of the column pairs (0,1), (4,5), (0,5). At Z=1 require
the determinant of columns (0,1) and the D constant nonzero. These
additional tests have total degree 19 and are nonzero polynomials by
independence of the tail coefficients. They do not depend on M or T.

## Lower bound outside permutations and rescalings

The first generator is the sum of three terms L^(d−5)R_L with L the
three hidden variables and R_L homogeneous quintics. Each R_L is
nonzero for every nonzero first direction. This uses the two end
determinants and the terms X^d,X^(d−1)Y.

Suppose some transformed L mixes coordinates. Keep one of its variables
and specialize the other two to generic scalar multiples of a second
variable. This never increases support. Over the algebraic closure the
surviving mixed linear forms are pairwise nonproportional and their
weights are nonzero. Indeed varying the two scalars tests every point
for the weights and detects every difference of normalized linear
forms containing the retained variable.

In the resulting binary form, divide coefficient k by binom(d,k).
Outside the first and last six positions, only mixed linear forms
contribute. Each contributes r^k P(k) with r nonzero and distinct
and P a nonzero polynomial of degree at most five. This follows by
expanding a single weighted power. The six basis weights give the
polynomials (k)_j (d−k)_(5−j) divided by (d)_5, up to nonzero scalars,
where parentheses denote falling products. Evaluation at 0,…,5 is
triangular with nonzero diagonal.

No 18 consecutive interior coefficients can vanish. Apply six copies
of the forward difference with multiplier s for each frequency s
except a chosen r. All other summands vanish and the r summand stays
nonzero because each difference is injective on its generalized
eigenspace. At most twelve initial positions are lost. Six remaining
zeros force the r summand to vanish by recurrence. The Lean theorem
`noGap` checks this last argument from the shifted sequence hypotheses.
Thus support is at least floor((d−11)/18), at least d/24. Every
first pivot normalizes the entire support, already forcing quartic work.
No nonvanishing assumption at the leading point enters this argument.

## Result and relevance to index calculus

[Paper](../../papers/orbit-pencil-gap/orbit.pdf) · [Self-review](REVIEW.md) · [Lean scope and replay](proof/README.md) · [Next leads](LEADS.md#priorities-for-index-calculus)

| First row of the mixture | Minimum over coordinates | Supplied / minimum on the high-cost event |
|---|---|---|
| Both entries nonzero | Θ(d⁴) | Θ(d³) |
| Exactly one entry nonzero | Θ(d³) | Θ(d⁴) |

For each fixed mixture the event has probability at least 1−3d²/p
over the uniform input frame. Under a uniform independent mixture the
second row of this table applies with probability 2/(p+1). Separately
paying to recover the ordered generators always permits cubic work.
Sections 3–4 cover permutations, including both possible cancellations.
Sections 5–6 give the ratios and a break-even condition for total work.

All arms return the same Hilbert function. To matter for index calculus,
a lower matrix cost would have to reduce the total cost of producing and
checking a certificate for one target. The first open test counts
independent rank gains per attempted candidate, including failed attempts.
