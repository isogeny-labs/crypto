# A stress estimate for genus-three class counts

[Stress and optimization](STRESS.md) · [Radial field and decay](FIELD.md) · [Congruence counts](RETURNS.md) · [Class bound](COUNT.md) · [Audit and replay](CHECKS.md)

**Proposed theorem for review.** Fix either list of all odd primes up to $p^{1/100}$ or $p^{1/22}$. For sufficiently large primes $p$, the number of ordinary absolutely simple genus-three Frobenius sign orbits over $\mathbf F_p$ left uncertified by the test below is effectively
$$
 O\!\left(p^{2-b}(\log p)^{1-\kappa}(\log\log p)^3\right),
 \qquad b=\frac{3/2}{11-2\delta},\qquad
 \kappa=\frac{1-5\delta/4}{11-2\delta},
 \qquad \delta=\frac1{1+\sqrt{(13+5\sqrt{17})/8}} .
$$
The corresponding count of ground-field hyperelliptic curve classes with separable sextic and no hit is $O(p^{5-b}(\log p)^{1-\kappa})$. These are upper bounds with the analytic and geometric inputs cited below. [pcc:unverified]

| Estimate | Harmonic constant $C$ | Saving $b$ | Power of $\log p$ |
|---|---:|---:|---:|
| [#7976](https://github.com/isogeny-labs/crypto/blob/3a7bc8bdd821d6f40e7da61822ad445d37a32fc9/research/quartic_flux_20261212/README.md) | 3.08166600 | 0.14491353 | 0.94257799 |
| Stress estimate | 3.04986366 | 0.14500833 | 0.94294931 |

The power saving improves by about $0.00009481$ at a small cost in the logarithm. The argument integrates a positive contraction of the stress tensor. Its boundary inequality allows a smaller radial velocity on the second disk. A curved set of admissible gradients retains the square-root volume factor even at the optimized constant. The auxiliary interval for the sieve shrinks slightly on account of the new exponent.

A certified orbit has some sign realized by a smooth plane-quartic Jacobian over the ground field with geometric endomorphism ring exactly $\mathbf Z[\pi,p/\pi]$. The test allows arbitrary conductors, all coefficient parities and trace zero. Restricting to orbits with both $F(1)$ and $F(-1)$ prime gives the same absolute bound. There is no prescribed sign or relative paired-prime claim.

## The unchanged test

Write
$$
 F(X)=X^6+aX^5+b_2X^4+cX^3+pb_2X^2+p^2aX+p^3=X^3h(X+p/X).
$$
Choose the sign with $a>0$ or $a=0,c>0$, possible since $p\nmid c$. For a root $\pi$ of $F$ put $R=\mathbf Z[\pi,p/\pi]$. Let $L$ count ground-field principally polarized Deligne classes on invertible fractional $R$-ideals. A hit is a simple nonzero root $t$ modulo a listed prime $\ell$ with $t^2\ne p\bmod\ell$.

1. Pass if fewer than $L/2$ ground-field hyperelliptic curve classes across all orders have polynomial $F$.
2. At the least hitting prime and least qualifying root, put $P=(\ell,\pi-t)$ and multiply the lattice by $P/\bar P$ with unchanged trace parameter. Pass if fewer than $L/2$ hyperelliptic vertices have hyperelliptic image under this permutation.

Use [the order and descent inputs](https://github.com/isogeny-labs/crypto/blob/749e80298a3b70a5a5404e7edaaa1eeddbc6b4df/research/quartic_torelli_20261212/INPUTS.md). If $n$ vertices are geometrically nonhyperelliptic, the first test implies $n>L/2$ by hyperelliptic descent and Torelli. At least $L-2n$ hyperelliptic vertices have hyperelliptic image, so the second implies $n>L/4$. Invertible ideals have multiplier ring $R$, and ordinary absolute simplicity preserves the endomorphism field under Frobenius powers. Descent up to sign and the canonical embedding give the required quartic. Both signs generate the same ring. Failure leaves existence open.
