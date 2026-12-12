# Frozen all-prime controls

This is a finite algebra and accounting study for the extension of [#7937](https://github.com/isogeny-labs/crypto/blob/0cce5e1c3b6ecd8d4649ac8cfdb9b8d6efcd77b4/research/quartic_flags_20261212/README.md). Use exact native Rust with overflow checks and warnings denied. No timings, randomness, exponent fits or inference of geometric theorems from samples. [pcc:unverified]

## Rotations

* For every odd prime $\ell\le127$ enumerate **all ordered signed** solutions of $a^2+b^2+c^2+d^2=\ell$. Compare the count with $8(1+\ell)$. Include zero coordinates. Compute the three-by-three numerator $N$ both by Hamilton multiplication on pure quaternions and the entry formula. Check orthogonality, determinant, content and gcd of two-row minors. Require Smith factors $1,\ell,\ell^2$.
* For every prime $\ell<p\le149$ and each such solution, find a column nonzero in all three coordinates modulo $p$ in $N$ or $N P N$ for a coordinate permutation $P$. Check that congruence on the associated diagonal matrix unit has all three mixed entries nonzero, both by matrix multiplication and by the column formula. Report per-prime counts by word length, and totals, including the case three. Require failure somewhere with a single copy of $N$. Check that the same search can fail for $p=3<\ell$, and that two squares miss primes in the 3 modulo 4 progression.
* Enumerate products of three elliptic parity labels with three even choices and one odd choice per factor. Check the vanishing even cases and the multiplicities of their mixed tangent coordinates. Compare the degree obtained from the theta count and the Hodge scaling with the claimed degree per sheet. These are combinatorial checks only.

## Kernels

For $(g,\ell)=(3,3),(2,5)$ enumerate every primitive vector modulo $\ell^2$ in dimension $2g$. Group the generated kernels by the normalized residue line and the pairing of its representative with the next digit. Verify the predicted multiplicity $\ell^{2g}-\ell^{2g-1}$ and total sheet count. For each group independently construct generators by extending the residue line to its perpendicular hyperplane, enumerate the subgroup and test its order, isotropy on generators, elementary divisors via the killed subgroup, primitive membership and disjointness of the primitive parts. Record the overcount from treating primitive cyclic subgroups as kernels. Require that dropping the next digit identifies distinct kernels.

## Weight and exponent checks

Use the first six odd primes above five as independent auxiliary labels. With every squarefree subset and also product cutoffs 100 and 2,000 check the sum of $1/(d2^{\omega(d)})$ by subset enumeration against expansion by successive factors. Compare weights $1, 2^{-\omega(d)}, 4^{-\omega(d)}$ by their exact squared response divided by diagonal variance with sizes proportional to $1/d$. Check the normalized optimum and require a loss with both alternative weights. Check the descending first-crossing charge with threshold $1/8$ for all six-label arrays over $0,1,2,8$ with reciprocal weights. Require a case where charging only the crossing prime misses that threshold. This is a deterministic test of the scan only.

Use rational exponent identities for full and half prime densities, the scales at both shell endpoints and both list cutoffs, actual prime separation, the first-moment and rank-cost tails, the angular and mass powers, the small boundary and both hit ranges. Include a negative control using the old variance saving for the new optimization and the converse. Require a clean ten-package replay with [#7937](https://github.com/isogeny-labs/crypto/blob/0cce5e1c3b6ecd8d4649ac8cfdb9b8d6efcd77b4/research/quartic_flags_20261212/CHECKS.md) and its predecessors.
