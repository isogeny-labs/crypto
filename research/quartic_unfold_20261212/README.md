# Direct plane unfolding and the genus-three class bound

[Integral orbits](LATTICE.md) · [Plane integral](INTEGRAL.md) · [Averaged dimensions](AVERAGE.md) · [Class calculation](COUNT.md) · [Audit and replay](CHECKS.md)

**Proposed theorem for review.** For sufficiently large primes $p$, take either list of all odd primes through $p^{1/100}$ or $p^{1/22}$. Among ordinary absolutely simple genus-three Frobenius sign orbits over $\mathbf F_p$, the number left uncertified by the test below is effectively
$$
 O\!\left(p^{2-b}(\log p)^{1-\kappa}(\log\log p)^3\right),
 \qquad b=\frac{3/2}{11-v\delta},\quad \kappa=\frac1{11-v\delta},
 \quad v=\frac{5357}{2500},\quad \delta=\frac1{1+\sqrt{(13+5\sqrt{17})/8}} .
$$
The corresponding number of ground-field hyperelliptic curve classes with separable sextic and no hit is $O(p^{5-b}(\log p)^{1-\kappa})$. The bounds use the earlier geometric and analytic inputs linked below. [pcc:unverified]

| Estimate | Radius coefficient at seven | Saving $b$ | Power of $\log p$ |
|---|---:|---:|---:|
| [#7983](https://github.com/isogeny-labs/crypto/blob/8454e154b4802ee05c5fe3d9c1e4549f131ee6a0/research/quartic_axis_20261212/README.md) | 2.0618 | 0.14529295 | 0.90313803 |
| Direct plane unfolding | 2.1428 | 0.14566768 | 0.90288821 |

A nonunipotent matrix whose difference from identity has rank two acts on a unique moving symplectic plane. Counting these planes directly gives an integrated principal-level bound of $E^{7/2}/c^4$ up to logarithms, where $E$ bounds the operator norm and $c$ is the level. The proof uses the product of the level and the plane divisor, including their common prime factors. The rank-two term no longer needs a split between mixing and packing. This removes the earlier restriction $v<200/97$.

At weight eight, projecting both members of an ordered pair gives a stronger bound at each nonscalar prime. Together these changes permit the larger harmonic radius. The limiting estimate in this calculation comes from ranks three and four.

A certified orbit has some sign realized by a smooth plane-quartic Jacobian over the ground field with geometric endomorphism ring exactly $\mathbf Z[\pi,p/\pi]$. The statement allows arbitrary conductors, all coefficient parities and trace zero. Restricting to orbits with both $F(1)$ and $F(-1)$ prime gives the same absolute bound. There is no prescribed sign or relative paired-prime claim.

## The unchanged test

Write
$$
 F(X)=X^6+aX^5+b_2X^4+cX^3+pb_2X^2+p^2aX+p^3=X^3h(X+p/X).
$$
Choose the sign with $a>0$ or $a=0,c>0$, possible since $p\nmid c$. For a root $\pi$ of $F$ put $R=\mathbf Z[\pi,p/\pi]$. Let $L$ count ground-field principally polarized Deligne classes on invertible fractional $R$-ideals. A hit is a simple nonzero root $t$ modulo a listed prime $\ell$ with $t^2\ne p\bmod\ell$.

1. Pass if fewer than $L/2$ ground-field hyperelliptic curve classes across all orders have polynomial $F$.
2. At the least hitting prime and least qualifying root, put $P=(\ell,\pi-t)$ and multiply the lattice by $P/\bar P$ with unchanged trace parameter. Pass if fewer than $L/2$ hyperelliptic vertices have hyperelliptic image under this permutation.

Use [the order and descent inputs](https://github.com/isogeny-labs/crypto/blob/749e80298a3b70a5a5404e7edaaa1eeddbc6b4df/research/quartic_torelli_20261212/INPUTS.md). If $n$ vertices are geometrically nonhyperelliptic, the first test implies $n>L/2$ by hyperelliptic descent and Torelli. At least $L-2n$ hyperelliptic vertices have hyperelliptic image, so the second implies $n>L/4$. Invertible ideals have multiplier ring $R$, and ordinary absolute simplicity preserves the endomorphism field under Frobenius powers. Descent up to sign and the canonical embedding give the required quartic. Both signs generate the same ring. Failure leaves existence open.
