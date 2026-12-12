# Synthetic verification

The [protocol](MODEL.md) and its [digest](FROZEN.sha256) were committed at dbc9c603 before measurement. These programs verify arithmetic and deterministic examples. The stress estimates, continuous sharpness and arithmetic inputs require independent mathematical review. [pcc:unverified]

* [lifts.rs](lifts.rs) works in two consecutive symplectic pairs and computes symplectic inverses, the conjugated transvection and both lift representatives. It checks products and squared Frobenius norms on vectors and exterior squares. All [1,470 pairs](lifts.txt) are noncommuting. Reversing the original-center product fails all of them. Omitting the compact factor fails 980. In 8,400 rational rotations, the disk product and shear have equal Gram trace and determinant, including the two extremal rotations. The operator-norm statement follows analytically in [PRODUCTS.md](PRODUCTS.md).
* [profile.rs](profile.rs) verifies the cleared inequalities for 21 actual triangle failures in [DOMAIN.md](DOMAIN.md), the fourth initial derivative and dyadic integrability. With the tuned heat power written $kV_0/(kV_0+i+2b_0k+nk^2)$, the polynomial cancellation in [FIELD.md](FIELD.md) is tested at [370,048 tuples](profile.txt) of auxiliary coefficients and jets. The mixed-sign error fails 268,800 times and omission of the derivative terms fails 347,392 times. The geometry of the actual parameters is checked separately by the intervals and the preceding exact quotient-ring tests.
* [endpoint.rs](endpoint.rs) refines the interval arithmetic of [#7997](https://github.com/isogeny-labs/crypto/blob/b095728fe2de181b3ec88123caf8d1a2b8032068/research/quartic_heat_20261212/power.rs) to scale $10^{15}$, bisects the defining polynomial and uses outward rounding. The [enclosures](endpoint.txt) check both balanced terms against each other. The exact equalities follow by substitution. Increasing the radius shift or the sieve log exponent by $10^{-6}$ separately violates the respective inequality.
* [ledger.rs](ledger.rs) uses reduced rational numbers with conservative bounds on the algebraic constants. It checks the plane, flag and higher-rank powers, scalar and range losses, a geometric bound for the fractional divisor moment, completion bands and the affine shell endpoints on both lists. The fractional moment bound continues beyond the finite sample by the geometric series. The [smallest tested off-range margin](ledger.txt) is 42 parts per million after rounding down. The wider prime band ending at $0.0676$ fails the short-list requirement.

## Native replay

Run `sh replay.sh` here to verify the manifests, build the four programs with warnings denied and overflow checks enabled, and compare the transcripts. For the full replay place [#7999](https://github.com/isogeny-labs/crypto/blob/34920fa97c21f95f9c79becf3556736873ccebce/research/quartic_dual_20261212/CHECKS.md) and its pinned predecessors in adjacent directories, using separate checkouts as needed. The isolated run with rustc 1.100.0 matched all 34 summaries. It uses a POSIX shell, sha256sum, cmp, diff, sed and awk.

~~~sh
sh replay.sh ../quartic_dual_20261212 ../quartic_heat_20261212 ../quartic_tangents_20261212 ../quartic_contact_20261212 ../quartic_wall_20261212 ../quartic_strips_20261212 ../quartic_ranks_20261212 ../quartic_unfold_20261212 ../quartic_axis_20261212 ../quartic_mixing_20261212 ../quartic_stress_20261212 ../quartic_flux_20261212 ../quartic_average_20261212 ../quartic_endpoint_20261212 ../quartic_extreme_20261212 ../quartic_eight_20261212 \
  ../quartic_angular_20261212 ../quartic_siegel_20261212 ../quartic_middle_20261212 ../quartic_inertia_20261212 ../quartic_faces_20261212 \
  ../quartic_lefschetz_20261212 ../quartic_torelli_20261212 \
  ../quartic_rotations_20261212 ../quartic_flags_20261212 \
  ../quartic_selberg_20261212 ../quartic_residue_20261212 \
  ../quartic_angles_20261212 ../quartic_tilt_20261212 \
  ../quartic_lines_20261212 ../quartic_sieve_20261212 \
  ../quartic_density_20261212 ../quartic_polarized_20261212
~~~
