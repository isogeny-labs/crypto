# Exact controls and reproduction

The [protocol](https://github.com/isogeny-labs/crypto/blob/903a2a09b7d1e52e76cd13fe92488365e28db293/research/quartic_rotations_20261212/MODEL.md) was committed before computation. It specifies exhaustive finite checks on prescribed ranges. The asymptotic estimates and algebraic geometry require separate proofs. [pcc:unverified]

Run `sh replay.sh` here with a POSIX shell, rustc, sha256sum and diff. To repeat the isolated ten-directory replay use [#7937 at 0cce5e1c](https://github.com/isogeny-labs/crypto/blob/0cce5e1c3b6ecd8d4649ac8cfdb9b8d6efcd77b4/research/quartic_flags_20261212/CHECKS.md) and the eight pinned directories in its replay chain as siblings. The full chain also uses awk, sed and cmp. Separate checkouts may be necessary while PRs are open.

~~~sh
sh replay.sh ../quartic_flags_20261212 ../quartic_selberg_20261212 \
  ../quartic_residue_20261212 ../quartic_angles_20261212 \
  ../quartic_tilt_20261212 ../quartic_lines_20261212 \
  ../quartic_sieve_20261212 ../quartic_density_20261212 \
  ../quartic_polarized_20261212
~~~

The ten-directory run passed in a clean copy with rustc 1.100.0 on 64-bit Linux. The three programs here are compiled in a fresh temporary directory with overflow checking enabled and warnings denied. The script verifies digests and compares generated transcripts byte for byte.

## Quaternion rotations

[rotate.rs](rotate.rs) enumerates every signed ordered representation of each odd prime through 127 by four squares. The [rows](rotate.txt) give 13,984 quaternions, with $8(1+\ell)$ per prime. Hamilton multiplication reproduced the matrix entries. For each numerator the gcd of entries was one, the gcd of two-row minors was $\ell$, and the determinant was $\ell^3$.

For primes $\ell<p\le149$ a single matrix succeeded on 170,688 quaternion and characteristic pairs. Another 12,000 needed a coordinate permutation and a second copy. The congruence on the diagonal unit agreed with the column outer product. All 1,056 cases at $\ell=3$ succeeded with one rotation. Two squares alone omitted precisely the tested primes congruent to three modulo four. At characteristic three with $\ell>3$ all 13,952 searches failed. Indeed a column of norm one in three coordinates over this field can have only one nonzero entry. This does not disprove noncontainment outside the stated range.

The parity loop counts 36 even products, with three vanishing labels for each omitted factor among the nine vanishing choices. The degree per sheet from these counts and the weight formula is 27. The loop tests neither the theta derivative nor extension of a modular section.

## Kernel enumeration

[kernels.rs](kernels.rs) normalizes the first unit of each primitive vector to one. Write the result $a+\ell b$ in digits. At fixed $a$, two such vectors differ by an element of $\ell(\bar a^\perp)$ precisely when their second-digit pairings with $a$ agree. This labels the classes. A separate construction starts with one vector, eliminates a pivot in the perpendicular equation, and enumerates sums using the resulting generators. It checks generator isotropy, subgroup size, killed part and the primitive labels, with no overlap of primitive parts between groups.

| Dimension | Prime | Primitive vectors | Residue lines | Kernels | Primitive cyclic subgroups |
|---|---:|---:|---:|---:|---:|
| 6 | 3 | 530,712 | 364 | 1,092 | 88,452 |
| 4 | 5 | 390,000 | 156 | 780 | 19,500 |

Both shortcuts to counting kernels give the wrong answer. The [raw counts](kernels.txt) include the killed subgroup size and primitive multiplicity per kernel.

## Sieve controls

[weights.rs](weights.rs) checks the optimum at $a_d=2^{-\omega(d)}$ on the nine, 28 and 64 terms retained at the three cutoffs. In [weights.txt](weights.txt) response and variance entries use sizes $D/d$ for the product $D$ of the six labels and integer weights $4096a_d$. The three columns use weights proportional to $1,2^{-\omega(d)},4^{-\omega(d)}$ respectively. The optimum in the original normalization equals the squared printed response divided by the printed variance and then by $D$. Both alternatives were strictly worse.

For the strict-tail scan 4,083 of 4,096 arrays crossed the test threshold, with 1,452 failures of the last-term-only control. The $1/8$ here is just an arbitrary threshold for the prefix identity. It is not used as the response constant of [the proof](SIEVE.md). The exponent check uses denominator 10,890,000,000,000. The wrong prime density changes the logarithmic mean versus error balance by exactly $1/4$ in either direction.

## Sources and scope

The comparison uses [#7937](https://github.com/isogeny-labs/crypto/blob/0cce5e1c3b6ecd8d4649ac8cfdb9b8d6efcd77b4/research/quartic_flags_20261212/INPUTS.md), the [earlier geometry](https://github.com/isogeny-labs/crypto/blob/18f1c4689577b8f14f7444e423b5d032502a44c3/research/quartic_density_20261212/GEOMETRY.md), and their pinned dependencies. [Achter–Pries, arXiv math/0608038v2](https://arxiv.org/pdf/math/0608038) was checked directly at Theorem 3.4 and Corollary 3.5, specifically the hypothesis that $2\ell$ is invertible and the integral monodromy conclusion. The standard Jacobian, deformation, Riemann–Roch and compactification theorems invoked in the notes are inputs. Their original proofs were not independently reverified here. The internal KB was unavailable. No priority claim is made.
