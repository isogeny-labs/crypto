# Independent controls and limitations

The [design](MODEL.md) and its [digest](FROZEN.sha256) were frozen at 92715f55 before measurement. These are synthetic tests of specific finite identities and counterexamples. They cannot certify the geometry, the extension to growing sets of primes or the asymptotic estimates. [pcc:unverified]

## What the programs compare

* [cyclic.rs](cyclic.rs) builds sextics as products of three reciprocal quadratics, enumerates projective representatives in a six-dimensional companion module and compares the line count with direct root enumeration. [154 cases](cyclic.txt) also pass after sign change, including 65 with a repeated rational root. There are 47 misses with a nonempty line set. Modulo seven the polynomial $(X-1)^6$ gives one line for the companion action and 19,608 for the identity. The program also checks every permutation and hyperelliptic subset through size six. Extra sources outside the vertex set separate the abstract certificate counts. This last enumeration does not assert that every abstract pattern occurs geometrically.
* [square.rs](square.rs) takes two of four core variables and arbitrary subsets of three auxiliary variables with 13 different membership restrictions. Use independent atoms zero and three with probabilities $2/3$ and $1/3$, giving the exact first two moments. Summation over all assignments agrees with the diagonal formula after scaling weights by eight. [All 13 uncentered variants fail](square.txt). The program checks 2,401 bad-factor patterns and 1,792 retained-subset comparisons. At four primes it takes identity on a plane and two copies of a determinant-one irreducible two-dimensional block. This leaves $q+1$ lines. The full auxiliary product with normalized local factors $(2q+1-X_q)/(2q+1)$ can then drop below $1/16$. This illustrates the need for a bound on $X_q$ in our domination proof. It is a finite model of the reciprocal product.
* [levels.rs](levels.rs) enumerates subsets of eight primes. With denominator $2^8\prod q$ it weights a subset by $2^{-\omega(d)}/d$, compares size truncation with a binary log-size upper moment, and compares the direct gcd moment with the divisor identity. [All 65,536 subset pairs](levels.txt) have the expected line-level sum including shared primes. Another 776 comparisons check local identity and line costs after deletion and the failure of the naive factor-four estimate.
* [balance.rs](balance.rs) extends [#8002's rational ledger](https://github.com/isogeny-labs/crypto/blob/6968d7fb8383aef2556cd94d3de712014b86c716/research/quartic_sublevels_20261212/ledger.rs) with the auxiliary band, full-gcd loss, two independent logarithmic variables and $0.010$ auxiliary power charge on strict returns. The brackets on $z$ and $\sigma_*$ contain [the outward enclosures](https://github.com/isogeny-labs/crypto/blob/6968d7fb8383aef2556cd94d3de712014b86c716/research/quartic_sublevels_20261212/endpoint.txt). All four corners match the balances in exact rational arithmetic. Increasing $\kappa$ or decreasing $r$ by $10^{-5}$ separately violates a leading term. [The smallest checked higher-rank margin](balance.txt) after auxiliary costs exceeds $0.115$. The two list limits are checked on the affine shell endpoints.

## Native replay

Run `sh replay.sh` here to check both manifests, build all four programs with warnings denied and overflow checks enabled and compare their transcripts. The full isolated replay with rustc 1.100.0 matched 35 summaries. Put [#8002](https://github.com/isogeny-labs/crypto/blob/6968d7fb8383aef2556cd94d3de712014b86c716/research/quartic_sublevels_20261212/CHECKS.md) and its pinned predecessors in adjacent directories, using separate checkouts as needed. The scripts use a POSIX shell, sha256sum, cmp, diff, sed and awk.

~~~sh
sh replay.sh ../quartic_sublevels_20261212 ../quartic_dual_20261212 ../quartic_heat_20261212 ../quartic_tangents_20261212 ../quartic_contact_20261212 ../quartic_wall_20261212 ../quartic_strips_20261212 ../quartic_ranks_20261212 ../quartic_unfold_20261212 ../quartic_axis_20261212 ../quartic_mixing_20261212 ../quartic_stress_20261212 ../quartic_flux_20261212 ../quartic_average_20261212 ../quartic_endpoint_20261212 ../quartic_extreme_20261212 ../quartic_eight_20261212 \
  ../quartic_angular_20261212 ../quartic_siegel_20261212 ../quartic_middle_20261212 ../quartic_inertia_20261212 ../quartic_faces_20261212 \
  ../quartic_lefschetz_20261212 ../quartic_torelli_20261212 \
  ../quartic_rotations_20261212 ../quartic_flags_20261212 \
  ../quartic_selberg_20261212 ../quartic_residue_20261212 \
  ../quartic_angles_20261212 ../quartic_tilt_20261212 \
  ../quartic_lines_20261212 ../quartic_sieve_20261212 \
  ../quartic_density_20261212 ../quartic_polarized_20261212
~~~
