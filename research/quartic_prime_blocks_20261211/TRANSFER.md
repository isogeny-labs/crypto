# When a statement about orders transfers to curves

Let $\mathcal B_R$ be a set of at most $K R^{1-\delta}$ exceptional primes in $[R,2R)$. For the two simultaneous statements in [the theorem](README.md), $K=2$ and $\delta=1/12$. Condition every sampling rule here on the stated model, including full prime Jacobian order in the block. If no such objects exist for a block, there is no conditional distribution on that block.

## Distribution criterion

Let $\nu_R(r)$ be the induced mass at order $r$. Then

$$
\nu_R(\mathcal B_R)\le
\min\!\left(KR^{1-\delta}\|\nu_R\|_\infty,\
\sqrt{KR^{1-\delta}\sum_r\nu_R(r)^2}\right).
$$

This follows by summation and Cauchy–Schwarz. A sufficient condition is maximum atom $o(R^{-1+\delta})$, or collision probability $o(R^{-1+\delta})$. For a uniform sample of $T_R$ records with at most $D_R$ at any order it suffices that $T_R/D_R\gg R^{1-\delta+\epsilon}$ for some fixed $\epsilon>0$. For uniform sampling of distinct realized orders the sharper condition $T_R/R^{1-\delta}\to\infty$ suffices.

For the actual distribution, the sum of its largest $\lfloor K R^{1-\delta}\rfloor$ atoms, capped at the support size, is the exact worst possible mass under the cardinality information alone. This also gives a necessary and sufficient criterion for a vanishing worst-case mass. No assertion that these largest atoms are the analytic exceptional set is needed.

These bounds apply equally to random choices of curve, field followed by curve, or weighted samples, using their own induced order laws. If the bad mass vanishes, a common work cutoff bounds the overall success by that mass plus the uniform good-order estimate. Consequently a fixed overall eventual success probability implies the same expected-work lower bound even if success is uneven across samples. An exceptional curve still has the uniform fallback. No transfer from one sampling law to another is automatic.

## A multiplicity bound from genus three

Write $P=R^{1/3}$. Consider **distinct pairs** of a prime field size $p$ and a genus-three Frobenius polynomial, counting all curves sharing that pair just once. The numerator of the zeta function has shape

$$
1+a_1t+a_2t^2+a_3t^3+p a_2t^4+p^2a_1t^5+p^3t^6
$$

by reciprocal symmetry. The Weil theorem gives $|a_1|\le6\sqrt p$, $|a_2|\le15p$ and $|a_3|\le20p^{3/2}$. Evaluation at one gives

$$
r=p^3+1+(p^2+1)a_1+(p+1)a_2+a_3 .
$$

For a fixed order $r$ there are at most $O(P)$ such pairs in the whole block.

1. The Weil bounds $(\sqrt p-1)^6\le r\le(\sqrt p+1)^6$ give $p=\Theta(P)$ and $|p-r^{1/3}|\le 2r^{1/6}+1$. There are $O(P^{1/2})$ candidate integer fields, even ignoring primality.
2. At a fixed $p,r$ the last two coefficient contributions have combined magnitude $O(p^2)$. Division by $p^2+1$ restricts $a_1$ to an interval of bounded length.
3. For each such $a_1$, $a_2$ lies in an interval of length at most $40p^{3/2}/(p+1)$. Each integer choice determines $a_3$. Thus each field contributes $O(P^{1/2})$ pairs per order.

For a distribution on these pairs, a maximum pair mass $o(R^{-4/3+\delta})$ suffices by the order criterion. In particular a uniform collection of distinct pairs with $T_R/R^{5/4}\to\infty$ suffices at $\delta=1/12$. For $T_R$ curve records with at most $J_R$ records per field and polynomial, replace $T_R$ by $T_R/J_R$ in this condition. The argument bounds multiplicities from above. It supplies no lower bound on how many prime-order pairs are realized. The coefficient boxes also contain polynomials which need not come from curves.

## Why prime density alone fails

There are $\Theta(R/\log R)$ primes in the block. A uniform sample on just the first $\lfloor R^{1/3}\rfloor$ primes has mass one on a set of relative prime density tending to zero and of size much smaller than $R^{11/12}$. This is an abstract obstruction to a density inference, with no geometric realizability claim. More concretely, a panel with one chosen curve per eligible prime field in the block can involve only $O(R^{1/3})$ distinct orders, since all those fields have $p=\Theta(R^{1/3})$. The cardinality bound allows an exceptional set to cover that whole support. Even a very large number of curves could have little order diversity if their field and polynomial pairs repeat.

The synthetic coefficient-box checks in [CHECKS.md](CHECKS.md) verify the counting mechanism and the controls show how weighting changes exceptional mass. Neither establishes anti-concentration for an actual asymptotic family.
