# Flag corrections and a smaller logarithmic loss for genus three

[Local inequality](FLAGS.md) · [Squarefree products](PRODUCTS.md) · [Input audit](INPUTS.md) · [Exact checks](CHECKS.md)

**Theorem for review.** For either of the two [polarized tests of #7935](https://github.com/isogeny-labs/crypto/blob/1a128ddfeacfbd81ba7b07a80c2450214f64d1c9/research/quartic_selberg_20261212/README.md), with prime lists ending at $p^{1/22}$ or $p^{1/100}$, the number of exceptional ordinary absolutely simple genus-three Frobenius sign orbits over $\mathbf F_p$ is
$$
 \boxed{O\!\left(p^{2-1/22}(\log p)^{15/22}(\log\log p)^3\right)}.
$$
A passing orbit certifies a smooth plane-quartic Jacobian over the ground field with geometric endomorphism order exactly $\mathbf Z[\pi,p/\pi]$ for some sign. This written argument is subject to mathematical review. It includes trace zero, every coefficient parity and arbitrary conductors. [pcc:unverified]

The exponent in [#7935](https://github.com/isogeny-labs/crypto/blob/1a128ddfeacfbd81ba7b07a80c2450214f64d1c9/research/quartic_selberg_20261212/README.md) was $21/22$ with four log-log powers. Allowing larger products of five tested primes already gives $10/11$ with three. The additional gain comes from squarefree products of smaller tested primes. Repeated reductions can spoil their response. We bound the sum of invariant lines on such reductions by a flag count that has a small first moment and costs two fewer powers of the prime than a pair of line counts. Summing through a threshold crossing lets us use primes all the way down to a fixed cutoff.

## What is counted

Write
$$
 F(X)=X^6+aX^5+bX^4+cX^3+pbX^2+p^2aX+p^3=X^3h(X+p/X).
$$
Choose the member of $\{F(X),F(-X)\}$ with $a>0$ or $a=0,c>0$. Ordinarity gives $p\nmid c$. Let $u_i$ be the roots of $h$ divided by $\sqrt p$, and put
$$
 W=\prod_{i<j}|u_i-u_j|\prod_i\sqrt{4-u_i^2},\qquad H=\log p .
$$
Let $\pi$ be a root of $F$ and $R=\mathbf Z[\pi,p/\pi]$. Let $L$ be the number of principally polarized ground-field Deligne classes on invertible fractional $R$-ideals. Let $N$ count those geometrically nonhyperelliptic.

Use primes $\ell\equiv1\bmod4$ through $p^\theta$ with $\theta\in\{1/22,1/100\}$ and the same bounded low-rotation deletions as in #7935. A hit is a simple nonzero root $t$ of $F$ modulo $\ell$ with $t^2\ne p$ in the residue field.

1. Pass if fewer than $L/2$ ground-field hyperelliptic curve classes of **all** orders have polynomial $F$. Then $N>L/2$.
2. If there is a hit, use the least hitting prime and least such root. For $P=(\ell,\pi-t)$ multiply the lattice by $P/\bar P$ with unchanged trace parameter. Pass if fewer than $L/2$ hyperelliptic vertices in the polarized set have hyperelliptic image under this permutation. There are at least $L-2N$ such vertices, so passing gives $N>L/4$.

Exceptions fail to pass. Existence on an exception is undecided by the tests. The sign ambiguity in descent remains. Restricting to the subset with both $F(1)$ and $F(-1)$ prime gives the same **absolute** upper bound for exceptions, with no density claim inside that subset.

## From curve counts to failed classes

By the [input estimates](INPUTS.md), discard $O(p^{3/2}+p^{1/10})$ field exceptions and use
$$
 L\gg p^3W/(\log H)^3
$$
elsewhere. Set $\theta_*=1/22$, $\alpha=6\theta_*/5$, $T=p^{-\alpha}$, $\beta=19/20$, $\eta=1/2000$.

* Count every triple with $W\le p^{-\beta}$ by the fixed-trace estimate. This costs $O(p^{3-(277/250)\beta}+p^{2-\beta/2}+p^{3/2})$.
* For $p^{-\beta}<W\le T$ charge failures with a hit through $p^\eta$. For $W>T$ charge failures with any hit through $p^\theta$. The least hitting prime is in the corresponding range. Each failure uses at least $L/2$ distinct source classes in the incidence bound $O(\ell^6p^4)$. The sources for distinct polynomials are disjoint. Summing gives $O((\log H)^3(p^{1+7\eta+\beta}+p^{1+7\theta+\alpha}))$.
* All remaining triples with $W\le T$ have no short hit, even if they have a later hit. The two-center bound costs $O(p^2T^{8/9}H^5)$. The power saving past $2-\theta_*$ is $\theta_*/15$. The largest exponent in the first two bullets is $1.9535<2-\theta_*$.

For $T<W\le1$ use the dyadic shells $\tau/2<W\le\tau$ with $\tau=2^{-j}$, $j\ge0$, $\tau\ge T$, retaining only $W>T$. A remaining failure has no hit and supplies at least $L/2\gg p^3\tau/(\log H)^3$ hyperelliptic curve classes with that polynomial. The [new curve bound](PRODUCTS.md) gives at most
$$
 O(p^{5-\theta_*}\tau^{14/11} H^{15/22})
$$
such curves in total in that shell, including all endomorphism orders. Division and disjointness give the claimed bound with a summable multiplier $\tau^{3/11}$. For $W>1$ use the unrestricted estimate and $L\gg p^3/(\log H)^3$. This proves the theorem. ∎

The three log-log powers come solely from the pointwise mass comparison here. The [variance calculation](PRODUCTS.md) explains why changing the auxiliary divisor coefficients alone cannot improve the $15/22$ balance in these estimates. The analytic constants are effective without a Siegel lower bound. The inherited geometric exclusions and jet order remain unspecified. There is no explicit overall threshold.
