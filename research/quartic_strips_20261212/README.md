# A common exponent for genus-three sign orbits and missed curves

[Return estimates](RETURNS.md) · [Angular majorant](ANGLES.md) · [Short list](BOX.md) · [Class calculation](COUNT.md) · [Checks](CHECKS.md)

**Proposed result for review.** For sufficiently large primes $p$, use either list of all odd primes through $p^{1/100}$ or $p^{1/22}$. Put
$$
 \delta=\frac1{1+\sqrt{(13+5\sqrt{17})/8}},\qquad
 \kappa=\frac1{11-(5/2)\delta},\qquad b=\frac32\kappa .
$$
Then $0.14734352<b<0.14734353$ and $0.90177098<1-\kappa<0.90177099$. We propose the following effective bounds. [pcc:unverified]

| Population | Exceptional count | Previous saving in [#7987](https://github.com/isogeny-labs/crypto/blob/3ecc04377271414c1c2aab173479afe96c67e3a9/research/quartic_ranks_20261212/README.md) |
|---|---|---|
| Ordinary absolutely simple genus-three Frobenius sign orbits over $\mathbf F_p$ left uncertified by the test below | $O(p^{2-b}(\log p)^{1-\kappa}(\log\log p)^3)$ | 0.14596141 |
| Ground-field genus-three hyperelliptic curve classes with separable sextic and no hit | $O(p^{5-b}(\log p)^{1-\kappa})$ | 0.14729608 |

At weight seven we combine the common multiple with vector stabilizers and use the exact line integral at the radius endpoint. At eight we keep the local scalar signs and count principal differences within each sign pattern. The transfer to sign orbits uses a weaker angular mean on the intermediate shells, an extension of the two-center boxes and a new cutoff for the smallest masses. The integer checks cover both this choice and a smaller trial.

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
