# Higher ranks and the genus-three class estimate

[Plane audit](AUDIT.md) · [Return and dimension bounds](RANKS.md) · [Sieve and class proof](COUNT.md) · [Independent checks](CHECKS.md)

**Proposed results for review.** For sufficiently large primes $p$ use either list of all odd primes through $p^{1/100}$ or $p^{1/22}$. Put
$$
 \delta=\frac1{1+\sqrt{(13+5\sqrt{17})/8}},\qquad
 k(v)=\frac1{11-v\delta},\qquad b(v)=\frac32 k(v).
$$
We propose two effective bounds with different exponents. [pcc:unverified]

| Population | Radius coefficient $v$ | Saving $b(v)$ | Power of $\log p$ |
|---|---:|---:|---:|
| [#7984](https://github.com/isogeny-labs/crypto/blob/9cf21a41ef13eab8c5f184fbccc78a5ed8368993/research/quartic_unfold_20261212/README.md) sign orbits | 2.1428 | 0.14566768 | 0.90288821 |
| Sign orbits here | 2.206 | 0.14596141 | 0.90269239 |
| Missed curves here | 2.49 | 0.14729608 | 0.90180261 |

* Among ordinary absolutely simple genus-three Frobenius sign orbits over $\mathbf F_p$, the number left uncertified by the test below is $O(p^{2-b(v)}(\log p)^{1-k(v)}(\log\log p)^3)$ with **$v=2.206$**.
* The number of ground-field hyperelliptic curve classes with separable sextic and no hit is $O(p^{5-b(v)}(\log p)^{1-k(v)})$ with **$v=2.49$**. This estimate does not include the division by class mass required for the first conclusion.

At rank three a return fixes at least one line of vectors modulo an auxiliary prime. Summing over vector stabilizers gives a saving in the number of returns. At rank four a nonzero determinant improves the fixed-label count. These separate estimates suffice through $v=2.2017$. A second argument uses a common multiple of the exceptional divisors from the two members, retaining a squared gcd factor. This gives the larger radii in the table. The short-miss transition still limits the class calculation.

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
