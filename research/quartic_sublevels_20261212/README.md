# Reaching the logarithmic endpoint with evaluation domains

[Domain and counterexample](DOMAIN.md) · [Field and evaluation](FIELD.md) · [Products and sharpness](PRODUCTS.md) · [Averaged dimensions](RETURNS.md) · [Class and curve counts](COUNT.md) · [Checks](CHECKS.md)

**Proposed effective bounds for review.** Let $z$ be the positive root of $z^4+4z=4$, and take $\sigma_* = 0.154126102745\ldots$ exactly as in [DOMAIN.md](DOMAIN.md). Set
$$
 b=\frac{3/2}{11-z},\qquad
 \kappa=\frac{1+\sigma_*/2}{11-z}.
$$
For sufficiently large primes $p$, use either list of all odd primes through $p^{1/100}$ or $p^{1/22}$. [pcc:unverified]

* The number of ordinary absolutely simple genus-three Frobenius sign orbits over $\mathbf F_p$ left uncertified by the test below is $O(p^{2-b}(\log p)^{1-\kappa}(\log\log p)^3)$.
* The number of ground-field genus-three hyperelliptic curve classes with separable sextic and no hit is $O(p^{5-b}(\log p)^{1-\kappa})$.

Here $0.14795792<b<0.14795793$ as before and $0.893759992165552\le1-\kappa\le0.893759992165555$. The improvement from [#7997's example](https://github.com/isogeny-labs/crypto/blob/b095728fe2de181b3ec88123caf8d1a2b8032068/research/quartic_heat_20261212/README.md) at $0.154$ is about $0.0000062193$ in the log exponent. That construction already approached the same limiting exponent. The present argument uses one fixed domain function with finite constants at the endpoint.

## Why the endpoint is available

[#7999](https://github.com/isogeny-labs/crypto/blob/34920fa97c21f95f9c79becf3556736873ccebce/research/quartic_dual_20261212/GAP.md) excludes attainment of the limiting first-axis correction by a fixed metric under the pointwise stress assumptions. The evaluation argument only needs sublevel sets of a Lipschitz exhaustion with suitable derivative and bulk bounds. Starting with finite heat mass makes the uniform first-coordinate cutoff sharp and breaks the triangle inequality. For returns, bound the product of two lifts by its singular values and use the prior homogeneous metric for all other displacement estimates.

Under the same uniform primitive comparisons, [the largest real transvection between two points](PRODUCTS.md) is optimal up to a constant factor for these invariant sublevel sets. This statement concerns continuous geometry. It gives no optimality claim for arithmetic counts. The effective estimates use the prior harmonic, geometric and sieve inputs linked in the proofs.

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
