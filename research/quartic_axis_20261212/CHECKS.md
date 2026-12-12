# Audit, controls and replay

The mathematical argument is proposed for review. The computations test algebraic identities, finite examples and exponent margins. They do not establish the analytic or geometric inputs. [pcc:unverified]

## Audit of #7981

* [Spherical bound](https://github.com/isogeny-labs/crypto/blob/df203d4f4d6e0b00dc7105d3201dcd1ca2880f8c/research/quartic_mixing_20261212/MIXING.md). Conjugation sends a symmetric shear $B$ to $DBD^t$. Acting on the vector in a matrix coefficient uses inverse conjugation, hence the spectral law moves by $D^{-t}ZD^{-1}$. For $D=\operatorname{diag}(e^{X/2},e^{-Y/2})$ the diagonal ratio scales by $e^{-(X+Y)}$. At frequency zero the vector is fixed by both coordinate upper unipotents. The displayed three-factor limit gives the two diagonal tori and contraction gives every root group. For nonzero frequencies the uniform sublevel bound has exponent $1/2$, even at rank one. Applying the two opposite weights before taking the square root gives the decay exponent $1/4$ with a linear polynomial. We change only the integrated majorant.
* [Smoothing](https://github.com/isogeny-labs/crypto/blob/df203d4f4d6e0b00dc7105d3201dcd1ca2880f8c/research/quartic_mixing_20261212/COVERS.md). The bump has unit integral on each subgroup quotient with unnormalized Haar measure. The constant squared norm is the reciprocal covolume. The nonconstant estimate integrates the full-group local packing cost, canceling chart density. A right translation followed by unfolding requires enlargement by twice the bump radius. The stabilizer index is $Q^4-1$ while the low-rank fixed count is at least $Q^2-1$. Their ratio is paid on the error. The principal index is comparable to $c^{10}$ at squarefree levels.
* [Averages](https://github.com/isogeny-labs/crypto/blob/df203d4f4d6e0b00dc7105d3201dcd1ca2880f8c/research/quartic_mixing_20261212/AVERAGE.md). The identity-prime products satisfy $ab=c(a,b)$ with $(a,b)\le h$. The new error exponent in the principal sum is $\delta+1-1.7$, retaining that extra factor. The exceptional-prime subsets are bounded per matrix before summing levels. In higher rank the product of the rank-at-most-one divisor and the identity divisor divides the trace difference, and its square divides the determinant. Vanishing trace alone cannot be used to bound that product.
* [Class balance](https://github.com/isogeny-labs/crypto/blob/df203d4f4d6e0b00dc7105d3201dcd1ca2880f8c/research/quartic_mixing_20261212/COUNT.md). The preceding join $21/2000$ has insufficient transition margin. The new mean slope is only $1/750$, still positive and sufficient for a geometric sum. The short range now has about 40 parts per million of power slack.

The main new review points are the stress margin at the first wall, independent area and entry constraints, the cutoff in the zero-corner case, and the use of the two exceptional factors at every level. The internal knowledge base was unavailable.

## Independent controls

The [design](MODEL.md) was frozen at f7e1cf46. All programs use integer arithmetic.

* [axis.rs](axis.rs) encloses both radicals, bounds the determinant over the two endpoint boxes and checks the pure determinant identity on the interpolation samples. The reference test rejects axis $2.52$. It tests the normal, both collars, the two joins, and the linear spherical envelope on [4,097 directions](axis.txt). The old support fails the new rate at $(5,1)$. The linear envelope has equality at $(2,1)$, so the smaller coefficient $0.849$ fails there without the disk.
* [plane.rs](plane.rs) takes $e^s=h,e^t=k,x=j/2$ on a small grid. It multiplies the symmetric block directly by the cleared inverse triangular matrix and its transpose. Independently it counts admissible first entries by intersecting two integer intervals and removing singular matrices. The direct box contains every possibility since $h\ge k$ and $|x|\le1/2$. [All 1,242 comparisons](plane.txt) matched in both corner cases. The determinant cut removed 9,821,548 candidates, and testing the unshifted entries would lose 2,896,608 accepted matrices. The program also pairs integral determinant-one blocks in symplectic direct sum, tests the combined rank factors and covers all five modular ranks, including 91 zero-trace-difference cases with an identity prime.
* The initial plane build needed explicit integer types. The first matrix assertion confused the squared denominator with the determinant multiplier. For the numerator matrix $M$ the determinant multiplier is $\det(M)^2$. The area cut on the rational block uses the squared denominator. The assertion was corrected and the entire suite rerun before recording the matched transcripts.
* [budget.rs](budget.rs) uses integer radical bounds and rounds $v\delta$ outwards. After clearing the positive denominator the class comparisons reduce to affine endpoint tests. [The transcript](budget.txt) includes both radius choices and both lists, with 100 and 140 parts per million left in the new principal estimates. Controls reject the old packing and mixing at the larger radius, the isotropic plane estimate there, the old transition and the infeasible radius 2.0619 within these two strict split tests.

## Replay

Run `sh replay.sh` here for the three local tests with both hash manifests, warnings denied and overflow checks enabled. For the complete run place [#7981](https://github.com/isogeny-labs/crypto/blob/df203d4f4d6e0b00dc7105d3201dcd1ca2880f8c/research/quartic_mixing_20261212/CHECKS.md) and its pinned predecessors in adjacent directories, using separate checkouts as needed. The isolated run matched all 25 summaries with rustc 1.100.0. Tools include a POSIX shell, sha256sum, cmp, diff, sed and awk.

~~~sh
sh replay.sh ../quartic_mixing_20261212 ../quartic_stress_20261212 ../quartic_flux_20261212 ../quartic_average_20261212 ../quartic_endpoint_20261212 ../quartic_extreme_20261212 ../quartic_eight_20261212 \
  ../quartic_angular_20261212 ../quartic_siegel_20261212 ../quartic_middle_20261212 ../quartic_inertia_20261212 ../quartic_faces_20261212 \
  ../quartic_lefschetz_20261212 ../quartic_torelli_20261212 \
  ../quartic_rotations_20261212 ../quartic_flags_20261212 \
  ../quartic_selberg_20261212 ../quartic_residue_20261212 \
  ../quartic_angles_20261212 ../quartic_tilt_20261212 \
  ../quartic_lines_20261212 ../quartic_sieve_20261212 \
  ../quartic_density_20261212 ../quartic_polarized_20261212
~~~
