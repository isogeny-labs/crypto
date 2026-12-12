# Exact controls and replay

The [design](MODEL.md) was [committed before enumeration](https://github.com/isogeny-labs/crypto/commit/fd41e43276587184eca29cad9bfcbfdb71d0f47e). Inputs are deterministic. The tests exercise finite algebra and exponent bookkeeping. They do not certify Artin or Hecke identities, exceptional-zero descent, family averages or the general theorem. [pcc:unverified]

Run `sh replay.sh` from this directory with 64-bit Rust, a POSIX shell, sha256sum and diff. For the complete chain also use awk, sed and cmp. Copy these research directories alongside it.

* [quartic_angles_20261212](https://github.com/isogeny-labs/crypto/tree/866ae9ff51b2e15e4f813047d0feb75b412079fd/research/quartic_angles_20261212)
* [quartic_tilt_20261212](https://github.com/isogeny-labs/crypto/tree/9139e930614c5f2c6f11aadd15a3863b3ac7e99d/research/quartic_tilt_20261212)
* [quartic_lines_20261212](https://github.com/isogeny-labs/crypto/tree/5eabbe87e6cb523d7658cb72afa60e6d7deb41f9/research/quartic_lines_20261212)
* [quartic_sieve_20261212](https://github.com/isogeny-labs/crypto/tree/bc966e44f991ceff5504cb4a8fadc78ff56439d7/research/quartic_sieve_20261212)
* [quartic_density_20261212](https://github.com/isogeny-labs/crypto/tree/18f1c4689577b8f14f7444e423b5d032502a44c3/research/quartic_density_20261212)
* [quartic_polarized_20261212](https://github.com/isogeny-labs/crypto/tree/3a9e02cb7c75aac5c034835ef2ef1841d0dc92e8/research/quartic_polarized_20261212)

~~~sh
sh replay.sh ../quartic_angles_20261212 ../quartic_tilt_20261212 \
  ../quartic_lines_20261212 ../quartic_sieve_20261212 \
  ../quartic_density_20261212 ../quartic_polarized_20261212
~~~

The clean seven-directory replay passed with rustc 1.100.0, warnings denied and overflow checks enabled. Digests and exact transcript comparisons are included. No network or external packages are needed.

## Signed groups

[groups.rs](groups.rs) uses a multiplication table for all 48 signed permutations. Closing under successive generators starting at the identity finds every subgroup. Each selected group is checked again for closure. Diagonal character norms are calculated from signed tensor traces and independently by counting orbits on ordered pairs where a consistent sign can be assigned. The same procedure checks independent product actions. The quotient search tests all index-two subgroups containing a signed point stabilizer and excluding central negation.

[The transcript](groups.txt) records 98 subgroups, ten with central negation and transitivity, and 100 independent product checks. Eight of the ten have an invariant line and the required quotient. The two irreducible cases have no such quotient. Their diagonal tensors have one invariant. This is a control for the need to separate the diagonal. No assumption that all number fields are disjoint is drawn from the independent products.

## Norms and local algebras

[quadratic.rs](quadratic.rs) enumerates signed $x$ and positive $y$ solving the equation in [FIELDS.md](FIELDS.md) by both coordinate scans. At $p=43$ it records 51,106 pairs and 47,708 nonprimitive ones over the stated panel. The 12 zero right sides at each prime are the $b=-p$ cases, one per square class. The polynomial identity is tested against a multiplication-matrix determinant in the quotient by $X^2-4p$. The square class from a quadratic trace is computed by prime exponent parity and independently by dividing out the largest square divisor. The grid includes values outside the strict Weil region. It does not classify the fields of these sample sextics.

For each local quadratic algebra, multiplication by each candidate is tested by exhausting potential inverses and independently by its determinant. For a square-zero thickening, the code checks the inverse formula $(v+\varepsilon w)^{-1}=v^{-1}-\varepsilon wv^{-2}$ for every lift of a unit. Reduction rules out an inverse for a nonunit. The counts in [quadratic.txt](quadratic.txt) include every double-root case. Treating a double root as two split factors gives a wrong count every time.

## Prime products and margins

[amplify.rs](amplify.rs) compares explicit subsets with the coefficients of $\prod_q(q+t_q X)$. The coefficient of degree $k$ divided by the product of primes is the elementary symmetric sum. Multiplication by $k!$ gives ordered distinct-index products. If some prime in the denominator does not divide the first numerator, it witnesses a discrepancy with the unrestricted power for every $k>1$ by comparing the denominators. This avoids raising a large common denominator to the sixth power.

[amplify.txt](amplify.txt) reports 16 rows satisfying the sufficient signed-response condition and 48 outside it. The latter have no pass requirement. Two cancelling summands have unrestricted square zero but ordered distinct sum minus two. The exponent checks use integer inequalities for the conductor and smoothing allowances and the margin $6(B_0+1)/A_0$. The old shell boundary has no power slack, while $6\theta/5$ has slack $\theta/15$ at each tested cutoff. The four-log fallback and averaged log count are labels for the theoretical comparison, not observed rates.
