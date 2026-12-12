# A positive logarithmic correction on the first axis

[Metric and heat bounds](HEAT.md) · [Stress and optimal tuning](STRESS.md) · [Wall and evaluation](FIELD.md) · [Transfer](TRANSFER.md) · [Synthetic checks](CHECKS.md)

**Proposed results for review.** Under [#7995's general hypotheses](https://github.com/isogeny-labs/crypto/blob/36c6ca214ef63dd829fdf229975e4859fb87c8d5/research/quartic_tangents_20261212/TANGENTS.md) with integrable error, a positive first-axis logarithmic correction is possible. Let $z$ be the positive root of $z^4+4z=4$ and $C=1+\sqrt{(13+5\sqrt{17})/8}$. For each fixed $0<\beta<\sigma_*$ with $\sigma_*=0.1541261027\ldots$ defined in [STRESS.md](STRESS.md), we construct a group-invariant metric and smooth bounded field with
$$
 F(X,0)=CzX+C\beta\log X+O(1).
$$
The bulk is bounded above and below by positive constants. The boundary error is $O(r^{-3/2})$ uniformly for primitive, pure and trace tests. The stable norm remains [#7993's](https://github.com/isogeny-labs/crypto/blob/dd63ce69bcdc022835e572c19729417c69846596/research/quartic_contact_20261212/FIELD.md). [pcc:unverified]

The correction is smallest near the characteristic ray. A power of a heat solution supplies the extra quadratic term needed to change the second velocity there. This allows transverse oscillation of order $\log X$ and drift of order $X^{-1/2}$ on the diffusion scale. Both matter for the [conditional improvements in #7995](https://github.com/isogeny-labs/crypto/blob/36c6ca214ef63dd829fdf229975e4859fb87c8d5/research/quartic_tangents_20261212/TUBES.md). The general upper coefficient $C$ remains well above the supremum $C\sigma_*$ in this family.

## Effective estimates proposed via the separate transfer

Set
$$
 b=\frac{3/2}{11-z},\qquad \kappa=\frac{1+\beta/2}{11-z}.
$$
For sufficiently large primes $p$ use either list of all odd primes through $p^{1/100}$ or $p^{1/22}$. Constants may depend on the fixed heat parameters.

* The number of ordinary absolutely simple genus-three Frobenius sign orbits over $\mathbf F_p$ left uncertified by the test below is $O(p^{2-b}(\log p)^{1-\kappa}(\log\log p)^3)$.
* The number of ground-field genus-three hyperelliptic curve classes with separable sextic and no hit is $O(p^{5-b}(\log p)^{1-\kappa})$.

For example $\beta=0.154$ gives $0.893766211<1-\kappa<0.893766212$, improving on [the prior log exponent](https://github.com/isogeny-labs/crypto/blob/dd63ce69bcdc022835e572c19729417c69846596/research/quartic_contact_20261212/README.md) of $0.90136138\ldots$ with the same $0.14795792<b<0.14795793$. The limiting log exponent $0.89375999\ldots$ is excluded here. The gain uses the exact first-axis displacement of a real transvection and a half-coefficient radius shift. The proof relies on the earlier geometric and sieve inputs linked in [TRANSFER.md](TRANSFER.md).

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
