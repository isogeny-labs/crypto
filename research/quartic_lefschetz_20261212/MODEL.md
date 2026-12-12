# Protocol for low cohomology and overlap accounting

Follow-up to [#7943](https://github.com/isogeny-labs/crypto/blob/749e80298a3b70a5a5404e7edaaa1eeddbc6b4df/research/quartic_torelli_20261212/README.md). Freeze by commit and hash before numerical work. Run deterministic Rust with overflow checks and warnings denied. No timings, fitted exponents or randomness. [pcc:unverified]

## Boundary

Enumerate all stable labelled eight-leaf trees by compatible splits, rooting at leaf eight. Independently compute counts by recursively partitioning the remaining labels among unordered children at the root. Compare the entire distribution by dimension and number of even internal splits. Verify that dimension at most two forces an even split and that dimension three can fail this test. Check the valence parity argument directly and report the lowest number of even edges in every dimension. Require a dimension-two example with just one even edge.

## Orbits

For primes 3, 5 and 7, enumerate projective lines of a six-dimensional symplectic space, compute the action of the square of a transvection by canonical representatives, and check its cycle decomposition against the fixed-hyperplane formula. Compare with the even-cluster action on the integral braid chain at cluster sizes 2, 4 and 6. At 3 and 5 count diagonal-action orbits on ordered pairs directly. Compare with Burnside counts and demonstrate failure of multiplying the two individual orbit counts at a repeated prime. For one copy each at 3 and 5 count the joint orbits and check Chinese remainder factorization. At the prime two demonstrate failure of the odd-prime transvection rule.

## Sieve and exponents

Use all three-element subsets of the first eight primes above five, and all four-element subsets of the first nine primes above five. For each family check the ordered-pair gcd sum by direct pairs and by divisor incidence, separating the diagonal. Check the mixed single and repeated line orbit bound relative to the product of fourth powers times the gcd, using the local bound three per distinct prime. Compare to the false estimate using one full prime saving per occurrence. Require a counterexample to that stronger estimate. Use arbitrary precision or bounded integers with overflow checks.

Check the powers with exact rational arithmetic. Use product exponent $1/9$ and slope $79/90$ in the angular threshold, primary size 12 with half-width $1/2500$ on the first eleven exponent intervals, boundary $\alpha=63/500$, very small mass $\beta=43/50$, short hit $\eta=1/10000$, and moment excess $31/100$. Check both prime cutoffs, the two trace errors, shell summation, all hit, box and lattice terms, and the conservative $1/10$ and $13/140$ routes of the goal. Include failure controls with the earlier $23/100$ moment, the old imposed square-root box cutoff at the worst formal scale, no transvection saving, and 11 equal primary factors at the shorter cutoff.

Require the full twelve-package clean native replay, including #7943 and its predecessors. The controls test finite algebra, combinatorics and accounting. They do not establish geometric comparison, trace or asymptotic theorems.
