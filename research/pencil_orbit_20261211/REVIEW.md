# Self-review of the coordinate bound

External mathematical review is pending. The reference for the question
is the [frozen protocol](QUESTION.md). Section numbers refer to the
[manuscript](../../papers/orbit-pencil-gap/orbit.pdf).

| Possible failure | Check or limitation |
|---|---|
| Success-conditioned sampling | A6–A7 and §2 spend 2N(N−1)+7 and 19 in degree before choosing either map. The bound E/p is below 1/2. No extra conditioning on a pivot, a map or a timing. |
| A mixed coordinate cancels on specialization | The auxiliary scalars vary over the closure. Vanishing of any required weight identically would imply vanishing on the entire original space. Pairwise coincidence of normalized slopes identically would imply proportional linear forms. The specialization can only combine or erase monomials. |
| Truncation spoils recurrence | Extend only the mixed-term formula. Compare with the actual coefficients on 6 through d−6. The 18-entry argument uses no boundary coefficients. See [formal scope](proof/README.md). |
| A leading point on the base | The nonmonomial bound uses only first-block normalization. Distinct multiples have distinct leaders. No expansion at that point is needed. |
| A diagonal rescaling or a swap changes collisions | Column scales and row units preserve hit positions by induction. §3 treats all three leading variables and both orders for the other two. The selected ranges give positive exponents on both, even after rounding. |
| A unit assumption silently drops a direction | At Z use first row (D(0,1),−C(0,1)) and second row (1,0). Both components of the first row are nonzero, the matrix is invertible, and the first constant vanishes. Division by that constant would invalidate the argument. |
| An earlier second row preempts a counted hit | At Y every retained key through k+1 remains divisible by z, hence is covered by a first pivot. At Z the count stops before the pure V key. At a unit the whole triangle through k is covered. |
| Recovery receives advice or changes the mixture | A7–A11 and A15–A17 carry forward the deterministic recovery from #7861. Distinguish recovering just the axes from also changing the generator basis. Include transformations, checks, fallback and separate logical storage. |
| A representation gain is counted as new information | Every policy returns identical dimensions. The Hilbert function also has a closed formula outside the frozen comparison. No independence, target or generic-algorithm conclusion follows. |

## Arithmetic cross-check

For d ≥ 160 there are at least d³/3200 selected second rows. Each has
at least d/80 first hits in the mixed monomial case. Their product
gives d⁴/256000. In a nonmonomial frame at least d/24 terms on each
of binom(d+1,3) first rows give at least d⁴/168. In the pure case
the normalization lower bound of A16 suffices. The upper bounds charge
the recovered frame, so they apply also to free choice. The ratio
ceilings in §5 use the weaker **uniform** lower bounds. The tighter
A16 ceiling for the particular recovered frame need not hold for
every possible choice.

These checks are analytic. Neither a new experiment nor a replication
of the earlier evidence is reported.
