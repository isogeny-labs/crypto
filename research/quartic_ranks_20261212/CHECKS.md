# Evidence and replay

The [design](MODEL.md) was frozen at ba61a744 before measurement. The proposed asymptotic results require mathematical review. These finite tests exercise local formulas and exponent comparisons. They cannot establish uniformity, measure disintegration or the geometric inputs. [pcc:unverified]

## Independent controls

* [audit.rs](audit.rs) tests the graph chart from [the audit](AUDIT.md) by computing the four-dimensional determinant of the scaled derivative $jI-A\otimes\nabla j$ with $A$ viewed as a column of four entries. It also compares the scaled symplectic projection with the area formula. [The run](audit.txt) covered 3,553 positive charts, including 3,472 tilted planes. For the integral graphs the top-coordinate projection is primitive. Moving the second basis vector by an integer multiple of the first directly tests the product congruence. Replacing it by the lcm fails in 26,308 comparisons. Over four finite fields the count of ordered pairing-one frames divided by the basis count is $q^2(q^2+1)$. The reflection graph check also uses composite levels through 12. The cusp control charges at least $2y+1$ triangular shifts per dyadic interval of measure $1/(2y)$ and tests the height restriction with squared lattice scale six and shortest length $1/8$.
* [actions.rs](actions.rs) uses the twisted Burnside average over determinant-one elliptic matrices at 2, 3, 5 and 7, computing actual eigenspaces of three two-square blocks. The projected pair bound was checked on [1,753 actions](actions.txt), including both scalar signs. The squared trace is taken inside the average.
* [ranks.rs](ranks.rs) forms two determinant-one blocks from opposite shears. It directly enumerates the nonzero fixed vectors modulo 3, 5 and 7 and compares with rank. The [5,040 matrices](ranks.txt) include 720 of rational rank three for the difference from identity. The minimum $Q-1$ is attained 360 times. There are 1,320 reductions of full rank with no nonzero fixed vector. Across 322,560 pairs of prime subsets the common divisibility tests passed. Replacing the squared gcd by a single gcd fails in 8,117 comparisons of the product to its lcm times the gcd of the members.
* [budget.rs](budget.rs) brackets the harmonic constant by the preceding polynomial and rounds the reciprocal and both scaled exponents outwards. It checks the two stabilizer costs on either side of their crossing, the old radius failure, the two separate and two joint rank bounds, and the weight-eight and unipotent costs. The remaining comparisons reduce to affine endpoint tests after clearing positive denominators. [The transcript](budget.txt) records 1,183, 117 and 3 parts per million of lower slack for near weight eight, the transition and the short estimate. It also tests the narrower auxiliary interval for the curve-only result, failure of the previous intermediate slope and the smaller endpoint mesh widths.

Review should focus on keeping the rational rank indicator until the stabilizer sum, taking the common multiple before the gcd range is dropped, and the uniformity of the intermediate character estimate with a small positive sieve scale. The internal knowledge base was unavailable.

## Native replay

Run `sh replay.sh` here for the four local checks. The script verifies both manifests, compiles with warnings denied and overflow checks enabled, and compares the transcripts. For the full replay put [#7984](https://github.com/isogeny-labs/crypto/blob/9cf21a41ef13eab8c5f184fbccc78a5ed8368993/research/quartic_unfold_20261212/CHECKS.md) and its pinned predecessors in adjacent directories, using separate checkouts as needed. The isolated replay matched all 27 summaries with rustc 1.100.0. Tools include a POSIX shell, sha256sum, cmp, diff, sed and awk.

~~~sh
sh replay.sh ../quartic_unfold_20261212 ../quartic_axis_20261212 ../quartic_mixing_20261212 ../quartic_stress_20261212 ../quartic_flux_20261212 ../quartic_average_20261212 ../quartic_endpoint_20261212 ../quartic_extreme_20261212 ../quartic_eight_20261212 \
  ../quartic_angular_20261212 ../quartic_siegel_20261212 ../quartic_middle_20261212 ../quartic_inertia_20261212 ../quartic_faces_20261212 \
  ../quartic_lefschetz_20261212 ../quartic_torelli_20261212 \
  ../quartic_rotations_20261212 ../quartic_flags_20261212 \
  ../quartic_selberg_20261212 ../quartic_residue_20261212 \
  ../quartic_angles_20261212 ../quartic_tilt_20261212 \
  ../quartic_lines_20261212 ../quartic_sieve_20261212 \
  ../quartic_density_20261212 ../quartic_polarized_20261212
~~~
