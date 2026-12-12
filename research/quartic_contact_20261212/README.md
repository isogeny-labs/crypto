# A sharp axial coefficient and the genus-three class estimate

[Upper bound](LIMIT.md) · [Attaining field](FIELD.md) · [Return estimates](RETURNS.md) · [Class calculation](COUNT.md) · [Checks and replay](CHECKS.md)

**Proposed results for review.** Let $z$ be the unique positive zero of $Z^4+4Z-4$. Set
$$
 \kappa=\frac1{11-z},\qquad b=\frac32\kappa .
$$
Then $0.14795792<b<0.14795793$ and $0.90136138<1-\kappa<0.90136139$. For sufficiently large primes $p$ use either list of all odd primes through $p^{1/100}$ or $p^{1/22}$. We propose these effective bounds. [pcc:unverified]

* The number of ordinary absolutely simple genus-three Frobenius sign orbits over $\mathbf F_p$ left uncertified by the test below is $O(p^{2-b}(\log p)^{1-\kappa}(\log\log p)^3)$.
* The number of ground-field genus-three hyperelliptic curve classes with separable sextic and no hit is $O(p^{5-b}(\log p)^{1-\kappa})$.

[The preceding estimate](https://github.com/isogeny-labs/crypto/blob/f98b2636efb6b59a38e7faf9506f7d7ed2e8289c/research/quartic_wall_20261212/README.md) gave $b$ about $0.14786166$. The new argument separates the second disk velocity near the first axis from its value where the volume estimate is tight. A linear support between the two allows the field to change velocity with strict slack.

**Scope of sharpness.** For the pointwise stress comparisons in [LIMIT.md](LIMIT.md), the optimal ratio of first-axis support to boundary constant is $z$. The upper bound uses one explicit primitive stress after averaging the field. It covers bounded smooth fields and a second case of uniformly bounded bulk, including invariant distances without a linear axis sector. It applies under tests on every normalized primitive stress. The class-count exponent itself has no matching lower bound here.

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
