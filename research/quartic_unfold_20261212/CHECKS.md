# Audit and reproducibility

The results in this directory are proposed for mathematical review. The finite checks do not establish the analytic estimates, asymptotic conclusions or geometry of the certificate. [pcc:unverified]

## Audit of #7983

* [Distance and stress](https://github.com/isogeny-labs/crypto/blob/8454e154b4802ee05c5fe3d9c1e4549f131ee6a0/research/quartic_axis_20261212/GEOMETRY.md). The first disk coefficient $5/2$ gives the entry bound $e^{2T/5}$ and the diagonal support gives $e^{100T/151}$ on the exterior square. The square root of the latter is below the former. The stress determinant and wall margins do not involve the sieve radius. The volume and evaluation estimates still apply at the enlarged $T$. The integrated all-return estimate needs only the fixed chart packing and this volume.
* [Packing](https://github.com/isogeny-labs/crypto/blob/8454e154b4802ee05c5fe3d9c1e4549f131ee6a0/research/quartic_axis_20261212/PACKING.md). The old plane count treats unipotents with **isotropic** image plane. Its minor bound and upper shear cutoff account for the two different lower-corner cases. The present nonunipotent image is symplectic. Its determinant condition also forces the nonzero trace difference used to bound $d$. The old line, plane and flag bounds suffice at the new radius.
* [Averaging](https://github.com/isogeny-labs/crypto/blob/8454e154b4802ee05c5fe3d9c1e4549f131ee6a0/research/quartic_axis_20261212/AVERAGE.md). The previous split requires $2v-4<s/2$ and $2v-4<0.3v-2s$, hence $v<200/97$. The new level sum takes the full $c^2$ from repeated primes against $c^{-4}$. At higher ranks the third minor and the entry of $\gamma+I$ are chosen pointwise before integration. The two independent members still cost $Y^4 E^2$ up to logarithms. There is no requirement $v<2.1$ in these steps. The new weight-eight bound counts **ordered** pairs and retains $t(h)$ for shared scalar primes.
* [Class margins](https://github.com/isogeny-labs/crypto/blob/8454e154b4802ee05c5fe3d9c1e4549f131ee6a0/research/quartic_axis_20261212/COUNT.md). The old near join and the old short-miss threshold both fail at the new exponent. The revised two-center floor still gives a box parameter above $p^{0.34}$ and a positive last width exponent. The intermediate $y$ has minimum $3/22-0.83(0.164)>0.00024$. Both certification lists are unchanged.

The key review questions are the Haar normalization across integral orbits, the order in which the shortest-vector conditions are relaxed, the negative triangular term, and the uniform treatment of deletions in the pair estimate. The internal knowledge base was unavailable.

## Independent checks

The [test design](MODEL.md) was frozen at cfca0233 before measurements. The four programs use integer arithmetic.

* [glue.rs](glue.rs) enumerates the reversing graphs and explores their orbit under two elementary shears. It counts stabilizers in the product group independently for every $1\le d\le12$. Then it embeds products of opposite shears on the plane spanned by $e_1,d f_1+e_2$ and checks the cleared four-dimensional images and pairings. [All 300,000 comparisons](glue.txt) matched the product level. Taking just the least common multiple falsely accepts 23,160 tested nonunipotents.
* [real.rs](real.rs) computes Plücker coordinates and the scaled projection directly from integral frames in a four-dimensional box. Its row Gram test is the projection identity multiplied by the squared pairing. [The results](real.txt) include 172,208 positive frames and 169,792 failures of the orthogonal-projection norm. The program also compares direct enumeration against determinant completion in 192 reduced boxes. With $|x|\le1/2$ and $y\ge1$, the conjugated entry bound $r$ implies $|k|\le r$, $|a|,|j|\le 2r$, $|b|\le(y+3)r$, so the enumeration includes the entire box. At level two the negative triangular family has more than $2y$ shifts at each of twelve dyadic heights for $r=2$, explaining the cutoff.
* [quotient.rs](quotient.rs) generates the elliptic orbits using elementary shears on actual projective points and their ordered pairs. It then applies four-space actions including both signs, coordinate interchange and unipotents. [The counts](quotient.txt) are 1,217 and 11,442 pair orbits at two and three. The projected bound is strict in two samples at three. Ignoring the negative scalar or omitting the repeated scalar product fails.
* [budget.rs](budget.rs) brackets $C$ by the stress polynomial and rounds $v\delta$ outwards, clearing positive denominators for the affine endpoint checks. It rejects the old radius split and the larger radius 2.1429 in the higher-rank calculation. [The output](budget.txt) gives 160 parts per million of higher-rank slack and over 70 parts per million at the tight intermediate transition. The common denominator was enlarged for explicit exact division in the seven term and the dyadic cusp test was strengthened before the clean replay. The summaries were unchanged.

## Replay

Run `sh replay.sh` here for the four programs. This checks both manifests, compiles with overflow checks and warnings denied, and compares the transcripts. For the full replay place [#7983](https://github.com/isogeny-labs/crypto/blob/8454e154b4802ee05c5fe3d9c1e4549f131ee6a0/research/quartic_axis_20261212/CHECKS.md) and its pinned chain in adjacent directories, using separate checkouts as needed. The isolated replay matched all 26 summaries with rustc 1.100.0. Tools include a POSIX shell, sha256sum, cmp, diff, sed and awk.

~~~sh
sh replay.sh ../quartic_axis_20261212 ../quartic_mixing_20261212 ../quartic_stress_20261212 ../quartic_flux_20261212 ../quartic_average_20261212 ../quartic_endpoint_20261212 ../quartic_extreme_20261212 ../quartic_eight_20261212 \
  ../quartic_angular_20261212 ../quartic_siegel_20261212 ../quartic_middle_20261212 ../quartic_inertia_20261212 ../quartic_faces_20261212 \
  ../quartic_lefschetz_20261212 ../quartic_torelli_20261212 \
  ../quartic_rotations_20261212 ../quartic_flags_20261212 \
  ../quartic_selberg_20261212 ../quartic_residue_20261212 \
  ../quartic_angles_20261212 ../quartic_tilt_20261212 \
  ../quartic_lines_20261212 ../quartic_sieve_20261212 \
  ../quartic_density_20261212 ../quartic_polarized_20261212
~~~
