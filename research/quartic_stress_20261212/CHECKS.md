# Audit and verification

The argument is proposed for review. All computational tests concern finite identities, examples or rational enclosures. They cannot verify asymptotics or the geometric inputs. [pcc:unverified]

## Audit of #7976

* [Flux](https://github.com/isogeny-labs/crypto/blob/3a7bc8bdd821d6f40e7da61822ad445d37a32fc9/research/quartic_flux_20261212/FLUX.md). The unitary equations split by type. The trace projection uses both adjoint equations. The radial primitive has length $\tanh(X/2)$ in the first disk by integrating $\sinh X$ from the origin and dividing by circumference density. The normal component vanishes by reflection. The trace-free compression has trace $2z/3$ and determinant $(z^2-v^2)/12$. Its smaller root gives the directional maximum. Our calculation with $u=1$ recovers the old determinant condition $3C^2-2C(x+y)-2(x^2+y^2)\ge0$. The new bulk changes the old optimization problem.
* [Distance](https://github.com/isogeny-labs/crypto/blob/3a7bc8bdd821d6f40e7da61822ad445d37a32fc9/research/quartic_flux_20261212/DISTANCE.md). The centered disk has center $-C(1,1)/2$ and radius $\sqrt2C$. Its second maximizing coordinate vanishes at $X^2=7Y^2$, where the gradients match. The radial derivative stays positive. The quadratic contact and coarea steps survive in the new distance, which needs only almost-everywhere gradients. The new multiplier itself must be smooth across the switches.
* [Counting](https://github.com/isogeny-labs/crypto/blob/3a7bc8bdd821d6f40e7da61822ad445d37a32fc9/research/quartic_flux_20261212/RETURNS.md). The comparison of lifts doubles displacement at the original center. The packing net retracts by just one radius. The line, plane and flag bounds must be used separately at $R=\log c$. Repeated identity primes require the extra gcd factor. These costs and the two cusp logarithms plus a half logarithm from volume are recorded in [RETURNS.md](RETURNS.md).
* [Class margins](https://github.com/isogeny-labs/crypto/blob/3a7bc8bdd821d6f40e7da61822ad445d37a32fc9/research/quartic_flux_20261212/COUNT.md). The earlier thresholds for changing the angular estimate and introducing the short list still work. The old upper prime exponent fails for the shorter full list. The replacement in [COUNT.md](COUNT.md) keeps a fixed interval for final prime completion.

## Native verification

The [design](MODEL.md) and its hash were frozen at 2e45f958 before measuring. The isolated run with rustc 1.100.0 matched all 23 summaries through [#7976](https://github.com/isogeny-labs/crypto/blob/3a7bc8bdd821d6f40e7da61822ad445d37a32fc9/research/quartic_flux_20261212/CHECKS.md) and this directory. For the local tests run `sh replay.sh` here. For the whole replay put the 22 pinned source directories from the predecessor chain side by side, using separate checkouts where necessary. The scripts use a POSIX shell, Rust, sha256sum, diff, cmp, sed and awk.

~~~sh
sh replay.sh ../quartic_flux_20261212 ../quartic_average_20261212 ../quartic_endpoint_20261212 ../quartic_extreme_20261212 ../quartic_eight_20261212 \
  ../quartic_angular_20261212 ../quartic_siegel_20261212 ../quartic_middle_20261212 ../quartic_inertia_20261212 ../quartic_faces_20261212 \
  ../quartic_lefschetz_20261212 ../quartic_torelli_20261212 \
  ../quartic_rotations_20261212 ../quartic_flags_20261212 \
  ../quartic_selberg_20261212 ../quartic_residue_20261212 \
  ../quartic_angles_20261212 ../quartic_tilt_20261212 \
  ../quartic_lines_20261212 ../quartic_sieve_20261212 \
  ../quartic_density_20261212 ../quartic_polarized_20261212
~~~

* [stress.rs](stress.rs) forms the real stress by polarization on six-coordinate skew matrices. It checks closure, coclosure and the divergence on 120 first jets and breaks coclosure on each. It separately contracts the three plane forms in the trace. For the generalized pencil of bulk times $C$ minus boundary, dividing its determinant by the norm Gram determinant gives
$$
 \frac{\mathcal D}{3}\,[C\det(CI-T_2)]^2
 \quad\text{and}\quad [C\det(CI-T_2)]^2
$$
on the real primitive middle and anti-invariant spaces. In an eigenframe the trace-free diagonal gives the compressed determinant. Each off-diagonal pair has the complementary eigenvalue subtracted from $C$ twice. The anti-invariant space gives each twice as well. The code clears a factor 2000 per row and compares nine distinct arguments, sufficient by degree, at each of three slopes and five velocities. [All 270 evaluations matched](stress.txt).
* [field.rs](field.rs) checks the hyperbolic factors in rational half-angle coordinates on [528 pairs](field.txt) including both wall limits. It brackets $C,u$, tests the wall margins and interpolation, the normal and collars, and a grid for the lower bound. The rational choice $u=0.85$ works at $3.06$ and fails at $3.049864$ as does $u=1$ there. Even the optimal velocity fails at $3.049$. Two equal heights of the flat support detect its missing angular gain. A sharp jump into the central field at $Y=X/10$ gives a negative surface coefficient for the normalized primitive diagonal proportional to $(1,0,-1)$.
* [budget.rs](budget.rs) brackets the algebraic endpoint at denominator $10^9$. After clearing the positive denominators the varying comparisons are affine in $\delta$ and the shell extrema occur at endpoints. It checks both lists, the three previous threshold failures, the shared-prime error, the radial and log balance and the new margins. [The output](budget.txt) gives lower margins of 579, 71 and 324 parts per million for eight, the transition and the short estimate respectively.

The internal knowledge base was unavailable. The key review questions are the unitary projection hypotheses, radial normalization, derivative errors at equality and uniformity of the cited truncation and mass inputs.
