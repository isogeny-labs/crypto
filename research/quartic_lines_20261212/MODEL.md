# Frozen tests for line covers and boundary counting

Follow-up to [#7920](https://github.com/isogeny-labs/crypto/pull/7920). The proposed analytic targets are a saving above 1/100 and, if possible, above 1/70. Nothing here estimates a limiting exponent from finite data. No random seeds or performance comparisons. These are deterministic tests of mathematical ingredients only. [pcc:unverified]

## Projective lines

* In dimension six over 2 and 3 enumerate normalized projective lines. Determine the orbits on ordered pairs by transvections in all basis and pair-sum directions. Compare with equality, distinct orthogonal and nonorthogonal and the cardinalities from the orthogonal hyperplane. For joint primes check transitivity on the product of single-line sets by powering paired generators. A common scalar-only action must fail transitivity. Report sizes and orbit counts.
* In dimension six over 3 and 5 use every nonzero multiplier and the diagonal map with first three entries one, last three the multiplier. Compose cumulatively with the above transvections in lexicographic order (singletons first). Include the starting maps. Compare direct line enumeration with kernel dimensions at each nonzero eigenvalue and determinant multiplicity by interpolation or polynomial expansion. Require simple roots to be non-self-paired. Report number of matrices, simple-root hits, repeated-characteristic-polynomial cases, peak fixed-line counts and counterexamples to replacing simple roots by fixed lines. Test both signs. Scalar identity must give many fixed lines and no simple root.
* Check the moment dichotomy on all eight-entry lists over {0,1,2,8} supported at most twice. Require either deviation from 8 of at least 4 or sum of squares at least 8. Report both branch counts and a constant-one negative control.

## Boundary

For each denominator $m=16,32,64$, enumerate all strictly increasing root triples on the grid $(-2,2)\cap m^{-1}\mathbf Z$. For $u=1/2,1/4,1/8,1/16$ retain $W\le u^2$. Compare squared root products with cubic discriminant and endpoint evaluations in integer arithmetic. For each retained triple check a constructive assignment to a translated box with the sizes below and evaluate its coefficients independently by expansion and by products of distances. Include both signs, trace zero and both endpoint orientations. This grid has exact endpoints. Give the rounding argument separately for nonsquare fields.

Report population, thin count, counts by branch, zero-trace thin count, and failures after reducing every coefficient allowance to 1/16 of the indicated scale. Require zero full-cover misses and at least one reduced-cover miss overall. Do not use measured constants to set analytic exponents.

* For span below one, use the smaller endpoint evaluation if its absolute value is at most $u^2$. Otherwise use a center near the closest pair, with dyadic span bound $H$ (stop before $H^3<u$), mesh $r=u/H^2$, sizes $(H,Hr,Hr^2)$.
* For span at least one, reflect to put a closest pair on the left. Use the right endpoint if its absolute evaluation is at most $u^2$. Otherwise if the leftmost distance to the left endpoint is at least the pair gap, use a mesh at the gap scale with sizes $(1,r,r^2)$ near that pair. In the remaining case take the left endpoint and dyadic gap bound $G$, sizes $(1,u/G,(u/G)^2)$, allowing first-derivative subdivision. Small gaps can be rounded up to the mesh floor $u$. Use the enclosing dyadic scale up to a factor of two. The plain endpoint scales are $(1,u,u^2)$.
* In the test a mesh center may be rounded down to a multiple of the mesh exactly. Full coefficient allowances in scale units are 64 for trace, 128 for derivative, 256 for constant. For an endpoint use derivative allowance 128 times one (plain) or $G$ (paired), before subdivision.

## Exponents and replay

Verify inequalities by exact rationals including the log margins. Compare the full-frame error and single common cutoff as negative or limiting controls. Replay native Rust with warnings denied and overflow checks and run #7920 including #7915 and #7908 from clean directories. These tests cannot certify geometric monodromy, compactification, analytic class-number estimates or the theorem.
