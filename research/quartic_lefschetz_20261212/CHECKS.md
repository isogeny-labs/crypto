# Exact checks and replication

The [design](https://github.com/isogeny-labs/crypto/blob/653a0c1b800735d50beaeb442503d2cfda2e3f64/research/quartic_lefschetz_20261212/MODEL.md) and its SHA-256 were committed before measurements. All inputs are synthetic and deterministic. [pcc:unverified]

Run `sh replay.sh` in this directory with rustc, a POSIX shell, sha256sum and diff. The full regression also uses awk, sed and cmp. Obtain [#7943 at 749e8029](https://github.com/isogeny-labs/crypto/blob/749e80298a3b70a5a5404e7edaaa1eeddbc6b4df/research/quartic_torelli_20261212/CHECKS.md) and the ten predecessor directories pinned by that chain. Use separate checkouts as necessary while PRs are open.

~~~sh
sh replay.sh ../quartic_torelli_20261212 ../quartic_rotations_20261212 \
  ../quartic_flags_20261212 ../quartic_selberg_20261212 \
  ../quartic_residue_20261212 ../quartic_angles_20261212 \
  ../quartic_tilt_20261212 ../quartic_lines_20261212 \
  ../quartic_sieve_20261212 ../quartic_density_20261212 \
  ../quartic_polarized_20261212
~~~

The twelve-directory run passed in an isolated copy on 64-bit Linux with rustc 1.100.0. The new script checks both manifests, builds in a temporary directory with warnings denied and overflow checks enabled, and diffs the transcripts.

## Checks and negative controls

* [Trees](trees.rs) enumerate compatible splits and compute valences by inclusion. An independent recursion partitions child labels into blocks led by the least available label, accumulating edge and parity counts. The [joint distributions](trees.txt) agreed. Of 9,450 dimension-two trees, 2,520 have just one even edge. At dimensions one and zero the respective minima are two and three. In dimension three, 280 trees have none.
* [Orbits](orbits.rs) use normalized representatives of every projective line. Direct squared transvection cycles agree with the integral chain action reduced modulo each prime for clusters of size 2, 4 and 6. The odd-prime formula fails at two, where the square is the identity. At three and five the program walks the actual ordered-pair permutations. At five there are 3,539,336 orbits against the invalid independent prediction 1,976,836. On the mixed product at three and five there are $202\cdot1406=284012$ orbits. See [the transcript](orbits.txt).
* The same program checks all ordered pairs from 56 triple products and 126 quadruple products. Direct gcd sums agree on and off the diagonal with $\sum_d\varphi(d)M_d^2$ and its diagonal part $\sum_d\varphi(d)M_d$. Base-$10^9$ integers check the product bound including the factor three per distinct prime. Removing the gcd despite retaining that factor fails on 2,366 and 11,886 pairs, respectively.
* [Power accounting](budget.rs) uses denominator $693000000000000$ and exact divisions. The [margin rows](budget.txt) give the volume, exceptional slice, vertical length, interval rounding, short hit, long-list hit, short-list hit, two-center, box lower limit, mesh and final width margins in order. Negative controls reject exponent $123/100$ at the new tiny-mass cutoff, a guaranteed square-root box scale from the formal lower bound, rank-only errors at $1/9$, and eleven equal primes at the shorter cutoff.

The [review](REVIEW.md) records the mathematical dependencies. The internal research KB was unavailable. The disk braid and symplectic lattice statements were checked against the cited papers. The computations do not establish comparison, purity, cohomological vanishing, the analytic estimates or the asymptotic theorem. No priority claim is made.
