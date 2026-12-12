# Exact controls and replay

The [protocol](MODEL.md) and [digest](FROZEN.sha256) were frozen at 54d9bd8a before measurement. All checks are deterministic and synthetic. The analytic arguments and the inherited geometric inputs require mathematical review. [pcc:unverified]

## What was checked

* [dual.rs](dual.rs) uses rational polynomials reduced by $z^4=4-4z$. It checks the defining equations of all reduced constants, the contact identities and the dual loss and product identities at 15 distinct integers. The expressions after substitution have degree at most four in the free variable. The [transcript](dual.txt) records rejection of the forward mixed sign at all 14 nonzero values.
* [rows.rs](rows.rs) shares that exact arithmetic and independently builds the three by three witness, its square and both derivatives of the square. It applies the quotient rule to the moving normalization in the original coordinates before extracting the degree-two coefficients. With degree one for $\theta$ and degree two for $\partial_t\theta$, terms of higher degree may be discarded here. It uses four positive rational tuning values and nine values each for the two jets. [All 324 repaired expansions](rows.txt) vanish. Omitting row derivatives fails 288. Without the repair, 320 fail as vectors although the projection still vanishes.
* [signs.rs](signs.rs) uses outward-rounded intervals at scale $10^{12}$ and the direct witness loss, independently of the quotient-ring reductions. It also checks the two inward flux ratios. The [enclosures](signs.txt) give $0.154126102712<\sigma_*<0.154126102779$. Freezing the second parameter gives negative forward diffusivity.
* [kernel.rs](kernel.rs) compares the chain rule for the heat power with logarithmic derivatives. [74,052 comparisons](kernel.txt) pass, with 67,320 rejecting the opposite defect sign. A pure Gaussian has constant absolute logarithmic derivative on a nonzero linear ray, incompatible with the uniform bound used here. The program illustrates this at $t=X$ and checks the fourth-order tail exponents. The first attempt at the geometric sum overflowed signed 128-bit arithmetic. Keeping overflow checks enabled, the program now sums 20 scales directly and bounds all 28 using the geometric formula. For $A=r^2=2^{2j}$, seven times the sum of $(r+2^i)^3$ over $0\le i<2j$, divided by $r^3$, is at most $14j+21r+7r^2+r^3$.
* [scales.rs](scales.rs) evaluates the Gram trace of a disk scaling, rational rotation and second scaling. For the rotation with cosine $(b^2-a^2)/(b^2+a^2)$, $a$ runs from zero to $b$. The determinant, endpoints and strict order pass [17,360 comparisons](scales.txt). The iteration check uses a synthetic logarithmic loss, verifying 9,768 instances of the exact doubling of $\log(4T)$ in the reverse recurrence. Omitting the factor four changes the iterates.

## Native replay

Run `sh replay.sh` here to verify both manifests, build all five programs with warnings denied and overflow checks enabled, and compare the recorded outputs. For the full chain put [#7997](https://github.com/isogeny-labs/crypto/blob/b095728fe2de181b3ec88123caf8d1a2b8032068/research/quartic_heat_20261212/CHECKS.md) and its pinned predecessors in adjacent directories, using separate checkouts as needed. The clean isolated replay with rustc 1.100.0 matched 33 summaries. The scripts use a POSIX shell, sha256sum, cmp, diff, sed and awk.

~~~sh
sh replay.sh ../quartic_heat_20261212 ../quartic_tangents_20261212 ../quartic_contact_20261212 ../quartic_wall_20261212 ../quartic_strips_20261212 ../quartic_ranks_20261212 ../quartic_unfold_20261212 ../quartic_axis_20261212 ../quartic_mixing_20261212 ../quartic_stress_20261212 ../quartic_flux_20261212 ../quartic_average_20261212 ../quartic_endpoint_20261212 ../quartic_extreme_20261212 ../quartic_eight_20261212 \
  ../quartic_angular_20261212 ../quartic_siegel_20261212 ../quartic_middle_20261212 ../quartic_inertia_20261212 ../quartic_faces_20261212 \
  ../quartic_lefschetz_20261212 ../quartic_torelli_20261212 \
  ../quartic_rotations_20261212 ../quartic_flags_20261212 \
  ../quartic_selberg_20261212 ../quartic_residue_20261212 \
  ../quartic_angles_20261212 ../quartic_tilt_20261212 \
  ../quartic_lines_20261212 ../quartic_sieve_20261212 \
  ../quartic_density_20261212 ../quartic_polarized_20261212
~~~
