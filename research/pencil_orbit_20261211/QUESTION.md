# Frozen orbit problem for #7865

Use the [family and kernel of #7861](https://github.com/isogeny-labs/crypto/blob/b25063aa6e8dd5b0ed03c1aa5731a15148364e3f/research/pencil_lefschetz_20261211/QUESTION.md).
For d ≥ 14 take n=d−1 and

    A=X^d+XZ^n+C(Y,Z), B=X^nY+D(Y,Z).

Draw all 24 coefficients independently uniformly in the prime field,
including zeros. Each binary tail has indices 0 through 5 and d−5
through d for the Y power, with all other coefficients zero.
Retain the earlier geometric promises and tests, including a reduced
complete-intersection base with trivial geometric projective stabilizer
and only single-node integral singular members. Allow an explicit
absolute lower threshold on d and a polynomial lower threshold on p.
Bound all exclusions together by O(poly(d)/p) in the original law,
nonvacuously. No exclusions depending on the selected mixture or frame.

For **every** certified pencil and **every** invertible mixture M with
first row (a,b), take the minimum kernel field work of M(A∘S,B∘S)
over all invertible ambient S, even with free oracle choice. Is the
minimum Θ(d⁴) if ab is nonzero and Θ(d³) otherwise? Seek a uniform
lower bound, including nonmonomial maps, leading cancellations,
directions on the base and all axis permutations. A subquartic
counterfamily at mixed first direction falsifies the proposed lower
bound. If false identify the obstruction and sharp corrected law.
Failure of one selector or one asymptotic constant alone is insufficient.

The constructive comparison starts with identical dense arrays of
M(A∘T,B∘T) and d,p only. Use uniform T and independent uniform M,
also fixed M and M=I controls. Compare supplied, deterministic ambient
recovery with the mixture unchanged, and separately charged recovery
of ordered generators. Allow nonzero scales on the axes and on the
ordered generators in the last policy. No advice, extra tables,
coefficients, maps or roots. Check ranks, support, invertibility and
reversal. On failure pay for the attempt and fall back to supplied.
Count all samples. Charge recognition, transformations and checks.

Compute the base Hilbert function through 2d−2 via fresh normalized
sparse Macaulay pivots per degree, descending lex X>Y>Z and all first
rows first. Unit charges for additions, negations, subtractions,
multiplications and inversions including units, leading cancellations,
normalization and output verification. Separate comparisons, support,
fill and peak logical entries. Input generation and the geometric
promise are external. No bypass by a closed formula. No measurement or
single-target claim. [#7834](https://github.com/isogeny-labs/crypto/pull/7834)
remains pending checkpoint access.
