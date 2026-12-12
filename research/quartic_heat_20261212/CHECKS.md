# Verification notes

The [protocol](MODEL.md) and its [hash](FROZEN.sha256) were committed at dc2a6515 before these measurements. The Rust programs use checked integer arithmetic. The estimates for all radii, the field and the geometric inputs need independent mathematical review. [pcc:unverified]

## Comparisons and failure controls

* [Stress](stress.rs) reduces polynomial identities modulo $z^4+4z-4$ after clearing denominators. It constructs a null vector from the contact equations, squares the witness and checks the dual diffusivity. Independently it compares direct products of quadratic Taylor series with the determinant expansion at [37,500 input tuples](stress.txt). Omitting both velocity derivatives changes 30,030 second-order coefficients.
* [Power](power.rs) uses outward rounding at scale $10^{12}$, brackets the algebraic root by polynomial signs and encloses the optimal parameters. The bracket multiplying $h^2$ is positive at $0.1541261$ and negative at $0.154127$. The [transcript](power.txt) uses $\beta=0.15$ for a first trial. It also checks the wall, pure and bridge margins and gives the limiting log power.
* [Heat](heat.rs) compares heat polynomials with Gaussian moments and Hermite derivatives of the singular convolution at zero with the self-similar recurrence. The [output](heat.txt) records 196 coefficients and 1,080 derivative identities. Removing the powered heat defect fails 9,792 comparisons. Even dyadic shells at $a=1/2$ decay geometrically. At $a=1$ their integrals are equal. The analytic split in [HEAT.md](HEAT.md) supplies the uniform far-tail bounds.
* [Metric](metric.rs) uses products of diagonal symplectic scalings with signed Weyl permutations between the two factors, including noncommuting products. The ordered coordinates are obtained by sorting absolute signed sums. To compare exactly it uses a **surrogate** axis $2X+2+\log_2\max(1,\sqrt X,|Y-X/2|)$, a second support $1.5(X+Y)$ and cap $3X$, comparing four times two to twice the length. [All 9,240 products](metric.txt) pass with the intercept, with 4,928 mixed input branches. Removing the intercept fails 78 examples. Another 7,200 transvections in one symplectic pair have the predicted Gram polynomial. These finite checks illustrate the all-group proof.
* [Transfer](transfer.rs) works independently with a coarser root bracket, exact common denominators and both list endpoints. The radius check expresses the shift in units of $C/1000$ for $\beta=0.154$. A shift of 77 cancels the extra log in the line count, while 78 and 154 overspend it. Keeping the old sieve scale would leave the mean unimproved. The [output](transfer.txt) brackets the balanced log exponent and records strict rank and shell margins.

## Native replay

Run `sh replay.sh` here for the five local programs. The script verifies both manifests, denies warnings, enables overflow checks and compares each transcript by diff. For the full run put [#7995](https://github.com/isogeny-labs/crypto/blob/36c6ca214ef63dd829fdf229975e4859fb87c8d5/research/quartic_tangents_20261212/CHECKS.md) and its pinned predecessors in adjacent directories, using separate checkouts as needed. The isolated run using rustc 1.100.0 matched all 32 summaries. It uses a POSIX shell, sha256sum, cmp, diff, sed and awk.

~~~sh
sh replay.sh ../quartic_tangents_20261212 ../quartic_contact_20261212 ../quartic_wall_20261212 ../quartic_strips_20261212 ../quartic_ranks_20261212 ../quartic_unfold_20261212 ../quartic_axis_20261212 ../quartic_mixing_20261212 ../quartic_stress_20261212 ../quartic_flux_20261212 ../quartic_average_20261212 ../quartic_endpoint_20261212 ../quartic_extreme_20261212 ../quartic_eight_20261212 \
  ../quartic_angular_20261212 ../quartic_siegel_20261212 ../quartic_middle_20261212 ../quartic_inertia_20261212 ../quartic_faces_20261212 \
  ../quartic_lefschetz_20261212 ../quartic_torelli_20261212 \
  ../quartic_rotations_20261212 ../quartic_flags_20261212 \
  ../quartic_selberg_20261212 ../quartic_residue_20261212 \
  ../quartic_angles_20261212 ../quartic_tilt_20261212 \
  ../quartic_lines_20261212 ../quartic_sieve_20261212 \
  ../quartic_density_20261212 ../quartic_polarized_20261212
~~~
