# Proof review for #7851

Self-review, 2026-12-11. No independent external mathematical review
has been recorded. The checks here are algebraic and use no cohort.

| Potential defect | Check |
|---|---|
| Exceptional small degree | At d=4 the identifying monomials are X³, XZ², Y³ and YZ². The derivative in Z of the lower terms vanishes on the plane at infinity. All displayed d and d−1 factors are units. Critical constants and equal-power exclusions remove at most 2(d−1) nonzero candidates. |
| Projection loses an axis | At identity mixing the first derivative-relation projection sees only e₂. At the swap it sees only e₁. Taking both components recovers both. The span of the projected kernel basis contains the components of every relation by linearity. |
| Unknown transverse scale | Write Tz=λe₃. Use T/λ for hidden coordinates and N=λ^d M. Then P(z)=−N(u,v) and DP(z) restricted to the plane is −N. The second solve needs a minus sign since P(w)=N(u^d,v^d). The denominators separate these two components without a root choice. |
| Reversed or triangular mixture | When a=0, invertibility gives b,c nonzero. The two blocks lead at disjoint multiples of Y^d and X^d. When a≠0 the residual coefficient is det(M)/a in the original scale. If c=0 no elimination is required. These cases exhaust the promised orbit. |
| Conditioning destroys uniform slopes | Fix T satisfying only A'(0) and the two cleared derivative tests. Among rows with h≠0 the inverse slope map is (a,b)=h(1−rβ,β) for all p slopes. Every such row has p²−p completions. The support and g(0) tests enter by a separate union bound. |
| Illegal singular witness | The specialization with zero third linear form proves a coefficient polynomial is nonzero on the unrestricted entry space. Only after bounding lost mass there do we impose both determinants. It is never counted as a successful sample. |
| Shared losses or double counting | The same missing coefficient may remove many pivot hits. Count each potential hit with its own multiplicity, then use linearity of expectation. The row quotient is unique in each truncated ring, and each first pivot clears exactly one key. The final degree uses the layer d−2, never d−1. |
| Arithmetic and ceilings | Clearing the probability inequality leaves (d+2)p ≥ 50d+30. At d=4 the first permitted prime is 97. For d≥4, L≤d² and the recognition allowance is bounded by 40d²+6d²+100d²+22(4d²+3d)+20000 < 1024d³. Six shears and three scalings per direction suffice by row elimination. Four conversions and the sparse kernel fit in the remaining 3072d³. |
| Storage or output shortcuts | The two densest simultaneous scratch rows add at most twice the degree width. A first pivot retains its full support even after normalization. Counting writes plus cancellations avoids a claim about fill alone. The direct complete-intersection formula cannot substitute for the required pivot computation. |

[Formal boundary](proof/README.md) · [Frozen rules](QUESTION.md) · [Paper](../../papers/ambient-pencil-gap/ambient.pdf)

The comparison extends the [restricted-shear study](https://github.com/isogeny-labs/crypto/pull/7844).
No claim of literature priority or external review. No experimental claim
depends on the pending [#7834 audit](https://github.com/isogeny-labs/crypto/pull/7834).
