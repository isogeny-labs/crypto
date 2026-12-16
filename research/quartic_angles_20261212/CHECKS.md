# Reproduction and limitations

The [design](MODEL.md) was [committed before measurement](https://github.com/isogeny-labs/crypto/commit/e597662bc556f93596354b1573fe10877f80831f). After the initial kernel tests, a packing argument showed that the three planned small angle grids always land in the eight-step wall alternative. The [larger grid supplement](WIDE.md) was hashed locally before angle-grid enumeration. Its digest checks consistency without providing an independent timestamp. All inputs are deterministic. [pcc:unverified]

Run `sh replay.sh` in this directory on a 64-bit machine with rustc, a POSIX shell, sha256sum and diff. For the complete regression also use awk, cmp and sed, with the following sibling directories pinned to their research revisions.

* [quartic_tilt_20261212](https://github.com/isogeny-labs/crypto/tree/9139e930614c5f2c6f11aadd15a3863b3ac7e99d/research/quartic_tilt_20261212)
* [quartic_lines_20261212](https://github.com/isogeny-labs/crypto/tree/5eabbe87e6cb523d7658cb72afa60e6d7deb41f9/research/quartic_lines_20261212)
* [quartic_sieve_20261212](https://github.com/isogeny-labs/crypto/tree/bc966e44f991ceff5504cb4a8fadc78ff56439d7/research/quartic_sieve_20261212)
* [quartic_density_20261212](https://github.com/isogeny-labs/crypto/tree/18f1c4689577b8f14f7444e423b5d032502a44c3/research/quartic_density_20261212)
* [quartic_polarized_20261212](https://github.com/isogeny-labs/crypto/tree/3a9e02cb7c75aac5c034835ef2ef1841d0dc92e8/research/quartic_polarized_20261212)

~~~sh
sh replay.sh ../quartic_tilt_20261212 ../quartic_lines_20261212 \
  ../quartic_sieve_20261212 ../quartic_density_20261212 ../quartic_polarized_20261212
~~~

The six-directory clean replay passed under rustc 1.100.0 with overflow checking enabled and warnings denied. Source and transcript digests and exact output comparisons are included. The tests cannot establish the geometric monodromy, uniform weight estimates, order-class lower bound or limiting exponent.

## Laurent polynomials and dimensions

[weyl.rs](weyl.rs) independently compares quadruple enumeration with convolution of two triangular coefficient sequences. The second chordal moment numerator from neighboring coefficients agrees with the sum of squared first differences. The ordinary Fejér kernel fails the specified $4/n^2$ control at every tested $n>2$.

The signed permutation alternant has 48 terms. Its absolute square agrees coefficient by coefficient with the 759 nonzero terms of the product over positive roots. An early extra assertion expected deleting the last long root to change the constant term. Both constants are 48. The frozen full-polynomial comparison detects the deletion. This is one reason to keep the entire Laurent calculation.

For the product of unnormalized fourth-power kernels the code multiplies by the alternant, extracts regular dominant weights and reconstructs every alternating coefficient. Haar mean and norm squared are independently computed by constant terms against the nine-root product divided by 48. The symplectic dimension check counts interlacing rows with one intermediate row per rank, starting with the empty partition of dimension one. This agrees with the Weyl dimension formula for every dominant weight in the test boxes. See [weyl.txt](weyl.txt). At bandwidth ten there are 286 weights, 228 with nonzero coefficient. The dimension-weighted signed sum equals the identity value $6^{12}$, while the absolute sum is larger. The test checks character arithmetic on a known polynomial. The convolved indicator and its subsequent squaring in [the proof](ANGLES.md) are treated analytically.

## Angle walls and sparse lists

[walls.rs](walls.rs) compares nine cyclic distances with an independent computation using folded coordinates. For two ordered folded coordinates $a\ge b$, use $a^2-b^2$ if $a+b$ is at most half the circumference. Otherwise replace them by the two reflected coordinates in reverse order. The computed singular set agrees with collisions or endpoints. The grid weights use integer distances throughout, so the squared-product mass is a finite proxy.

[The transcript](walls.txt) includes the side-12 higher threshold where the entire grid already qualifies. An initial strict-enlargement assertion for every row failed there. The replay requires containment on all rows, strict enlargement on the proper initial subsets, and a proper lower-threshold subset on each side. No thresholds were changed. On the side-192 control there were 865,500 shifted incidences, of which 99,348 were outside all eight-step tubes. Of those, 12,432 exceeded the original threshold. None exceeded the relaxed product bound.

All 481 sparse lists passed the weighted comparison of direct deviation and its first and pair moment expansion. Eight had zero deviation, so the separate sum of squares is necessary for this argument. The unsupported all-ones list reaches equality in the non-strict square threshold.

## Exponents

[ledger.rs](ledger.rs) verifies the two cutoffs and both norm costs over denominator 65,824,000,000. In [ledger.txt](ledger.txt) the first six costs are the three small-mass terms, two hit terms and boundary. For $\tau=p^{-u}$, $y$ is the exponent of $Y$. The net columns give savings after dividing by the shell weight, before class-number loss. Since each constraint is affine, the two endpoint checks suffice. At the long-list lower threshold, using a fixed band in the weighted error estimate would give a negative net saving, as would the unweighted estimate after division by the small mass. This is a failure of those estimates under these settings. It implies no lower bound on the true count.
