# A wall field and large eigenspaces in genus three

[Wall and point evaluation](FIELD.md) · [Integrated returns](RETURNS.md) · [Class calculation](COUNT.md) · [Exact checks and replay](CHECKS.md)

**Proposed result for review.** For sufficiently large primes $p$ use either list of all odd primes through $p^{1/100}$ or $p^{1/22}$. Write
$$
 \delta=\frac1{1+\sqrt{(13+5\sqrt{17})/8}},\qquad
 \kappa=\frac1{11-v\delta},\qquad b=\frac32\kappa .
$$
We propose the following effective bounds at $v=2.6088$, with $0.14786166<b<0.14786167$ and $0.90142555<1-\kappa<0.90142556$. [pcc:unverified]

* The number of ordinary absolutely simple genus-three Frobenius sign orbits over $\mathbf F_p$ left uncertified by the test below is $O(p^{2-b}(\log p)^{1-\kappa}(\log\log p)^3)$.
* The number of ground-field genus-three hyperelliptic curve classes with separable sextic and no hit is $O(p^{5-b}(\log p)^{1-\kappa})$.

| Argument | Axis support coefficient | Saving at weight eight | Common saving rounded |
|---|---:|---:|---:|
| [#7989](https://github.com/isogeny-labs/crypto/blob/89df5f36dde68c901e4eec0f2d4a162281f2a31e/research/quartic_strips_20261212/README.md) | 2.5 | 0.327 | 0.14734353 |
| Wall field and signed ranks | 2.57 | 0.350 | 0.14767647 |
| Also using three primes and full scalar levels | 2.6088 | 0.400 | 0.14786166 |

The main geometric change is that the second disk velocity vanishes at the wall while its derivative still contributes to the bulk. At weight seven a matrix with large exceptional product has a large kernel at three primes. At eight the ranks of both signed differences control the projected lines. The smaller trial already clears 0.14765 and uses neither the three-prime count nor the stronger scalar-level sum.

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
