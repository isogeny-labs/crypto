# Exact controls and replay

The [design](MODEL.md) and its hash were committed at ed12ae5c before measurement. These deterministic checks test the algebra and exponent comparisons. The analytic and geometric proofs require independent mathematical review. [pcc:unverified]

## What the programs check

* [support.rs](support.rs) encloses the two algebraic roots by polynomial signs, then bounds both velocities and the first support. The [output](support.txt) gives determinant margins above 0.38 and support margins above 0.001 on the transition interval by endpoint comparison. Switching at 0.620 or 0.640 fails the intended dominance. Keeping the old velocity at the new axis fails the determinant test. The compiler initially rejected an unsuffixed i32 literal comparison at the diagonal. The literal was widened to i128 before the first execution.
* [dual.rs](dual.rs) computes the kernel equations and the two stress identities in the polynomial ring modulo $Z^4+4Z-4$. It separately rotates diagonal blocks using a rational 3-4-5 frame, compares the two compression determinants, and checks the quadratic on [21,609 trace-free triples with frames](dual.txt). The completed square and second-gradient difference are also checked on a rational grid. At $x=0.862,s=0.653$ the explicit triple $(32,100,-37)$ gives the half-form numerator $-263224$ with denominator one million. The polynomial proof in [LIMIT.md](LIMIT.md) handles the continuum of velocities.
* [rectangles.rs](rectangles.rs) sums both coordinate differences of bounded nonseparable arrays on seven expanding rectangles and compares the signed sums with opposite-edge differences. The [linear negative control](rectangles.txt) retains mean derivative one. These are discrete examples of the cancellation used in flat coordinates. The linear control only illustrates failure of the bounded-field estimate in isolation.
* [budget.rs](budget.rs) uses separate outward brackets on $z$ and $C$, taking an upper bound on $Cz$ in the increasing charges. It clears positive denominators in the log and power identities and checks both endpoints of every affine shell comparison on both lists. The earlier upper band exponent 0.0676 and a short boundary of 0.16667 fail their respective tests. The [transcript](budget.txt) includes all three higher-rank margins and the following lower bounds in millionths of an exponent above $b$.

| Near eight | First join | Intermediate mean | Short | Extreme |
|---:|---:|---:|---:|---:|
| 2935 | 121 | 42 | 95 | 1375 |

The two leading near terms balance at zero including logs. The rank-one sum also uses an equality and requires its exact integral.

## Native replay

Run `sh replay.sh` here for the four checks. The script verifies both manifests, compiles with warnings denied and overflow checks enabled, and compares the transcripts. For the full chain put [#7991](https://github.com/isogeny-labs/crypto/blob/f98b2636efb6b59a38e7faf9506f7d7ed2e8289c/research/quartic_wall_20261212/CHECKS.md) and its pinned predecessors in adjacent directories, using separate checkouts as needed. The isolated replay with rustc 1.100.0 matched all 30 summaries. The scripts use a POSIX shell, sha256sum, cmp, diff, sed and awk.

~~~sh
sh replay.sh ../quartic_wall_20261212 ../quartic_strips_20261212 ../quartic_ranks_20261212 ../quartic_unfold_20261212 ../quartic_axis_20261212 ../quartic_mixing_20261212 ../quartic_stress_20261212 ../quartic_flux_20261212 ../quartic_average_20261212 ../quartic_endpoint_20261212 ../quartic_extreme_20261212 ../quartic_eight_20261212 \
  ../quartic_angular_20261212 ../quartic_siegel_20261212 ../quartic_middle_20261212 ../quartic_inertia_20261212 ../quartic_faces_20261212 \
  ../quartic_lefschetz_20261212 ../quartic_torelli_20261212 \
  ../quartic_rotations_20261212 ../quartic_flags_20261212 \
  ../quartic_selberg_20261212 ../quartic_residue_20261212 \
  ../quartic_angles_20261212 ../quartic_tilt_20261212 \
  ../quartic_lines_20261212 ../quartic_sieve_20261212 \
  ../quartic_density_20261212 ../quartic_polarized_20261212
~~~
