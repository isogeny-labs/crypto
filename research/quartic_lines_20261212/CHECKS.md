# Reproducing the exact checks

The [protocol](MODEL.md) was [committed before measurement](https://github.com/isogeny-labs/crypto/commit/169484c00933b31922c95982d62c89277e02c3df). All tests are deterministic. Use a 64-bit machine with rustc, a POSIX shell, sha256sum, diff, cmp, awk and sed. No third-party crates are required.

Run `sh replay.sh` from this directory. For the complete replay, copy the following three directories beside this one from their pinned revisions.

* [quartic_sieve_20261212](https://github.com/isogeny-labs/crypto/tree/bc966e44f991ceff5504cb4a8fadc78ff56439d7/research/quartic_sieve_20261212)
* [quartic_density_20261212](https://github.com/isogeny-labs/crypto/tree/18f1c4689577b8f14f7444e423b5d032502a44c3/research/quartic_density_20261212)
* [quartic_polarized_20261212](https://github.com/isogeny-labs/crypto/tree/3a9e02cb7c75aac5c034835ef2ef1841d0dc92e8/research/quartic_polarized_20261212)

~~~sh
sh replay.sh ../quartic_sieve_20261212 ../quartic_density_20261212 ../quartic_polarized_20261212
~~~

The isolated four-directory replay passed with rustc 1.100.0, overflow checks enabled and warnings denied. The script checks the frozen design and source and transcript digests and compares outputs byte for byte. These checks exercise finite ingredients. The theorem and the algebraic geometry in [the input audit](AUDIT.md) and [line estimate](LINES.md) remain written arguments awaiting mathematical review. [pcc:unverified]

## Line counts

[lines.rs](lines.rs) generates projective representatives directly, finds components by applying symplectic transvections and checks every ordered pair against its predicted type. For a line and its orthogonal hyperplane the respective projective space sizes in the ambient space and hyperplane are $(q^6-1)/(q-1)$ and $(q^5-1)/(q-1)$. Removing equality gives the middle orbit size per first line. Powering joint transvections isolates the two small fields, and scalar actions fail transitivity as required. Characteristic two here is a combinatorial stress case.

[lines.txt](lines.txt) reports the three orbits in each test field and one joint orbit of size 22,932. For each test matrix and its negative the code checks the multiplier pairing. Direct fixed-line counts by eigenvalue agree with kernel dimensions from elimination. The characteristic polynomial is obtained by an independent signed determinant expansion. A derivative gcd checks repetition over the algebraic closure, including factors with no rational roots.

The rows count matrices before the extra negation check. Of 132 matrices, 55 had invariant lines and no simple eigenvalue. The identity alone fixes 3,906 lines over the field of five elements. This illustrates why the same-prime second moment appears in the proof. Of 277 supported test lists, 157 meet the deviation condition and 120 use the square condition alone. We checked the stronger strict square inequality in the latter case, since the sum exceeds four. The unsupported constant-one list has zero deviation and reaches equality in the weaker square threshold.

## Boxes and exponents

[boundary.rs](boundary.rs) uses twice the input grid denominator to represent the smallest endpoint scale exactly. The discriminant times the two absolute endpoint values is checked against the squared product of three gaps and the three endpoint factors. Translation is computed both by shifting coefficients and by multiplying translated linear factors. Reflection is applied only after enumerating each signed grid point. A mesh center is the lower multiple of the step in grid units.

[boundary.txt](boundary.txt) gives counts in the order plain endpoint, short span, long span away from the left endpoint, long span near the left endpoint. It includes zero branch counts. There were 533,898 retained triple and threshold combinations across the twelve rows, with zero cover misses. The 1/16 control missed 533,844 assigned boxes. This control tests the chosen assignment only. It does not search over alternative centers. In addition to the planned endpoint width the checks enforce the tighter constant width $\min(G,u/G)^2$ from [the proof](COVER.md). The grids use rational roots with exact endpoints and do not sample the distribution of Weil polynomials or verify rounding at irrational endpoints.

The exponent row uses denominator 1,320,000. It lists the three small-mass terms, the two hit terms, the thin cover and the interior. The three limiting controls are the earlier full-frame error at the new cutoff, the long cutoff in the low-mass hit bound and the short cutoff in the interior estimate. Their inequalities fail for these parameters. This comparison makes no claim about the best possible single-cutoff argument.
