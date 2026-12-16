# Charging repeated eigenlines on a miss

Write $q>5$ for a prime, $V$ for a symplectic space of dimension six over $\mathbf F_q$, and $g$ for a similitude of multiplier $m\ne0$. All subspaces counted below are rational. Write $X_q$ for the number of invariant lines. A hit means a simple eigenvalue $t\in\mathbf F_q^\times$ with $t^2\ne m$.

Let $U_q$ count invariant lines with scalar $t$ satisfying $t^2=m$. Let $B_q$ count stable totally isotropic flags $L\subset P$ of dimensions one and two for which the scalars on $L$ and $P/L$ agree. Put $D_q=U_q+B_q$. We prove three facts needed for [the sieve](PRODUCTS.md). [pcc:unverified]

1. On every miss, $X_q\le D_q$.
2. In the uniform multiplier coset, $\mathbf E D_q=(1+\#\{t:t^2=m\})/(q-1)$.
3. $D_q$ is a linear combination of characters with sum of absolute coefficients times degrees $O(q^8)$, uniformly in $m$.

## Generalized eigenvectors

Fix a line $L$ on which $g$ acts by $t$ with $t^2\ne m$. Its generalized eigenspace $V_t$ over the ground field has dimension the algebraic multiplicity, at least two on a miss. It is totally isotropic. Indeed the adjoint of $g$ is $mg^{-1}$, so $(g-t)^6$ kills $V_t$ while $(mg^{-1}-t)^6$ maps it onto itself. Moving the operator across the pairing proves vanishing.

The nonzero quotient $V_t/L$ has an eigenline of scalar $t$, as $g-t$ acts nilpotently. Its inverse image is a suitable plane $P$. This works with a single Jordan block and may give a nonsplit action on $P$. Different $L$ give different flags. The self-paired lines have already been counted in $U_q$. No bound on the discriminant or number of small primes with repeated roots is involved.

## Means and trace costs

Use $G=\mathrm{GSp}(V)$ and $S=\mathrm{Sp}(V)$. The group $S$ is transitive on the lines and separately on the flags by symplectic basis completion. Their sizes are
$$
 n_q=(q^6-1)/(q-1),\qquad f_q=n_q(q^4-1)/(q-1)
$$
since $P/L$ is a line in $L^\perp/L$. Each stabilizer meets every multiplier coset. In a basis starting with the specified isotropic vectors, one can independently set nonzero diagonal entries on them and set the paired entries to $m$ divided by those entries. Thus the conditional scalar for a fixed stable line is uniform, and the two flag scalars are jointly uniform. Summing the probabilities $1/n_q$ and $1/f_q$ of stability times the scalar probabilities gives the claimed mean. In particular this calculation uses the actual Frobenius coset.

For a flag stabilizer $P_0$ let $a,b$ denote its two scalar characters with values in $\mathbf F_q^\times$. The character of an induced representation sums the stabilizer character over fixed cosets, by the coset decomposition of its representation space. Hence
$$
 B_q=\frac1{q-1}\sum_\chi \operatorname{Ind}_{P_0}^G\chi(a/b)
$$
as a character sum, over multiplicative characters. Its cost is at most $f_q$. For a line stabilizer with scalar $a$ use the same formula for $a^2/\mu$, with $\mu$ the multiplier character. This gives $U_q$ on **all** cosets at cost at most $n_q$. Inversion preserves both tests. This use of the multiplier avoids any extra factor from extending a function by zero.

The [joint pencil formula](https://github.com/isogeny-labs/crypto/blob/1a128ddfeacfbd81ba7b07a80c2450214f64d1c9/research/quartic_selberg_20261212/MOMENTS.md) applies to these finite representations as to permutation characters. The proof only needs finite image, the rank, and the trace of the coset projector. The stabilizer characters have finite order and induce finite-image representations. On the geometric kernel of the finite group the angular monodromy stays Zariski dense. Thus the angular and finite terms separate as before, at the stated rank cost. At a charging prime we use $D_q$ only once and keep $q$ out of every other factor. Taking its square would not give the needed estimate.

## Checks

[flags.rs](flags.rs) counts flags by a linear system and independently by direct lifts in dimension four. The [transcript](flags.txt) includes failures of two simplified rules. The six-dimensional examples use split blocks. Neither finite calculation establishes the general inequalities.
