# Reproduction and interpretation

The [initial design](https://github.com/isogeny-labs/crypto/blob/9669ec30b3b6953f41f22c1175e722f939e4ad6b/research/quartic_flags_20261212/MODEL.md) was committed before enumeration. The [supplement](SUPPLEMENT.md) was written after a failed threshold check and hashed locally before its own computation. Its digest confirms consistency without independent timestamp evidence. The proof uses an unspecified sufficiently small constant determined by the inclusion bound. [pcc:unverified]

Run `sh replay.sh` here for this package. A POSIX shell, rustc, sha256sum and diff suffice. To replay the whole chain, also supply awk, sed and cmp, [#7935](https://github.com/isogeny-labs/crypto/blob/1a128ddfeacfbd81ba7b07a80c2450214f64d1c9/research/quartic_selberg_20261212/CHECKS.md) at 1a128ddf and the seven sibling directories pinned there. The names in the following command reflect separate checkouts because the PRs can be open simultaneously.

~~~sh
sh replay.sh ../quartic_selberg_20261212 ../quartic_residue_20261212 \
  ../quartic_angles_20261212 ../quartic_tilt_20261212 \
  ../quartic_lines_20261212 ../quartic_sieve_20261212 \
  ../quartic_density_20261212 ../quartic_polarized_20261212
~~~

The clean nine-package replay passed with rustc 1.100.0 on 64-bit Linux. Each new program builds in a temporary directory with warnings denied and overflow checks enabled. Replay checks hashes and exact output, including the observed failures of the original finite conjecture.

## Lines and flags

[flags.rs](flags.rs) constructs each four-dimensional similitude from the images of two hyperbolic pairs. The second pair lies in the perpendicular complement of the first. A simple rational eigenvalue is detected by nullity one for the square of the shifted matrix. For a fixed normalized eigenvector $v$ of scalar $t$, solve
$$
 y\perp v,\qquad (g-t)y\in\langle v\rangle .
$$
If this system has dimension $k$, there are $(q^{k-1}-1)/(q-1)$ flags above the corresponding line. A second implementation in dimension four enumerates all lifts outside the line and divides by $q(q-1)$. For the six-dimensional split blocks, check the alternating form, compare simplicity with diagonal multiplicities and verify projective line counts from eigenspace dimensions.

The [transcript](flags.txt) gives all six rows. Both four-dimensional multiplier cosets had 51,840 matrices, mean one line, second moment three and mean one half for equal-scalar flags. The mean self count was one at multiplier one and zero at multiplier two. The full inequality held on every miss. Omitting self terms failed 17,010 times at multiplier one. Restricting to planes spanned by eigenvectors failed 8,640 times at multiplier two and 126 times in the six-dimensional control. The latter comprises 2,048 special matrices, with no uniform distribution assertion.

## Mixed square and failed threshold

[mixed.rs](mixed.rs) aggregates the $3^{11}=177147$ equally likely assignments by a binary mask and its multiplicity. It evaluates the mixed square directly, then checks the means from the separate diagonal formula. At correction size $j$ the predicted mean times 256 is
$$
 \binom5j 2^{5-j}3^j\sum_{(d,T)} (16a_d)^2 2^{\omega(d)} .
$$
The last sum is 2,048. All six means matched and restoration held on every assignment. There were 101,088 assignments with at most two active primary variables. Replacing the centered auxiliary factors by raw counts changed the scaled empty-subset mean from 65,536 to 344,064.

**The proposed $1/8$ threshold failed.** Of the 256 separate response panels, 161 fell below half and seven of those had deficit at most $1/8$ among 22 qualifying panels. For example $(0,3,0,0)$ has deficit $3/29$ and response $44/128$. The [raw output](mixed.txt) preserves all seven.

The post hoc inclusion check verified all 15 bounds with base eight and found nine failures with base four. For this finite catalogue the absolute deviation is at most $\exp(8\sum X_q/q)-1$ by expansion over nonempty subsets. The sufficient cutoff $1/24$ gives $e^{1/3}-1<1/2$. Four panels qualified, all passing. This is a stringent sufficient condition, with low coverage. No finite constant from this study is substituted into [the general argument](PRODUCTS.md).

## Exponents

[budget.rs](budget.rs) uses denominator 10,890,000,000,000. The [seven margins](budget.txt) are in order the fixed-trace main term, its two errors, the short and long hit bounds, the two-center estimate and the bad-model allowance. The flag rows give the powers of the charging prime in the mean, trace error and degree-ten control. Positive log scale means a single bin at the long cutoff would overshoot. The coefficient grid checks the variance identity and the optimum at one half. The general argument extends the original lower cutoff $H^4$ down to a fixed constant by scanning upper tails. This extension is analytic. The finite programs do not test geometric monodromy, prove analytic estimates or verify the asymptotic theorem.
