# Independent controls and replay

The [protocol](MODEL.md) was frozen at 5c24056c before measurement. All checks are deterministic, with integer arithmetic. The finite tests cannot establish the cohomological inputs, field regularity, uniform analytic bounds or geometric conclusions. These require mathematical review. [pcc:unverified]

## Geometry and rank controls

* [wall.rs](wall.rs) brackets the two radicals and uses the compression determinant with both endpoint velocities at the same limiting bulk. The [transcript](wall.txt) gives lower bounds of 508,660 and 442 millionths for the two proposed axis determinants. The reference field fails at both. The same limiting interior velocity fails at 2.609. The program compares the two root multipliers with the exact cross residual on 4,949 pairs of rational disk parameters including the wall. It also checks the disk derivatives, diagonal support and contact cone. The cross residual is tested at the rational lower velocity endpoint.
* [ranks.rs](ranks.rs) generates [all 51,840 symplectic frames](ranks.txt) over the three-element field with the two hyperbolic pairs in adjacent coordinates. For each four-space action and each of the 24 elliptic actions, count fixed six-space lines by summing nonzero eigenvector counts and dividing by two. The average counts fixed quotient labels by the orbit projector. The average of the **square** counts ordered quotient pairs. There were 160 nonscalar exceptional cases, of which 80 have a rank-one difference from the negative sign and no nonzero fixed vector. For the transvection modulo 105 direct enumeration of primitive fixed vectors gives 1,102,608. The mixed scalar 64 has signs $+,-,+$.
* The first finite test used auxiliary constants 4 and 18 for the single and repeated bounds at three. It failed. With two eigenspaces of dimension two, $r=8$ gives 17 singles and a pair upper bound of 498. The initial caps were 12 and 486. With $j=0,1,2$ for unmarked, marked nonscalar and scalar, use $r\le8\cdot3^j$ and round the orbit bounds up to $6\cdot3^{1+j}$ and $19\cdot3^{3+2j}$. The first single cap remains a negative control and fails on 90 actions. This correction changes no exponent.

## Exponents

[budget.rs](budget.rs) brackets $C$ to within $10^{-9}$ by the polynomial $4w^2-5w-25$ in $w=C(C-2)$, increasing near the root. The reciprocal and scaled product are rounded outwards. The power and log comparisons clear positive denominators. The code checks both list sizes, the original and new higher-rank estimates, signed packing, all shell endpoints, the short mesh and the small-mass charges. Using just one exceptional prime in the new union bound would lose the required main-term margin.

The [transcript](budget.txt) gives lower margins in millionths of an exponent above the respective $b$.

| $v$ | $\eta$ | First join | $\alpha$ | Near eight | Bridge | Intermediate mean | Short | Extreme |
|---|---|---|---|---|---|---|---|---|
| 2.57 | 0.350 | 0.022 | 0.1663 | 185 | 69 | 323 | 145 | 1656 |
| 2.6088 | 0.400 | 0.023 | 0.1665 | 4007 | 106 | 138 | 138 | 1471 |

At the larger radius the three higher-rank margins against ten are at least 0.512, 0.1664 and 0.1594. The line term has equality at the first range and needs the exact integral. The near mean and seven terms balance in power and log at mass one.

## Native replay

Run `sh replay.sh` here to verify the manifests, recompile the three programs with warnings denied and overflow checks enabled and compare all transcripts. For the full chain put [#7989](https://github.com/isogeny-labs/crypto/blob/89df5f36dde68c901e4eec0f2d4a162281f2a31e/research/quartic_strips_20261212/CHECKS.md) and its pinned predecessors in adjacent directories, using separate checkouts as needed. The isolated run with rustc 1.100.0 matched all 29 summaries. The scripts use a POSIX shell, sha256sum, cmp, diff, sed and awk.

~~~sh
sh replay.sh ../quartic_strips_20261212 ../quartic_ranks_20261212 ../quartic_unfold_20261212 ../quartic_axis_20261212 ../quartic_mixing_20261212 ../quartic_stress_20261212 ../quartic_flux_20261212 ../quartic_average_20261212 ../quartic_endpoint_20261212 ../quartic_extreme_20261212 ../quartic_eight_20261212 \
  ../quartic_angular_20261212 ../quartic_siegel_20261212 ../quartic_middle_20261212 ../quartic_inertia_20261212 ../quartic_faces_20261212 \
  ../quartic_lefschetz_20261212 ../quartic_torelli_20261212 \
  ../quartic_rotations_20261212 ../quartic_flags_20261212 \
  ../quartic_selberg_20261212 ../quartic_residue_20261212 \
  ../quartic_angles_20261212 ../quartic_tilt_20261212 \
  ../quartic_lines_20261212 ../quartic_sieve_20261212 \
  ../quartic_density_20261212 ../quartic_polarized_20261212
~~~
