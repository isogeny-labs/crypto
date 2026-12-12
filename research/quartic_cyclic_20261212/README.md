# A weighted auxiliary-prime sieve for cyclic Frobenius modules

[Mixed square](SIEVE.md) · [Growing finite systems](TRACE.md) · [Averaged returns](RETURNS.md) · [Class conversion](COUNT.md) · [Exact controls](CHECKS.md)

**Proposed effective estimates for review.** For sufficiently large primes $p$ write $H=\log p$, $L_2=\log H$. Let $z$ be the positive root of $z^4+4z=4$ and use the exact $\sigma_* = 0.154126102745\ldots$ of [#8002](https://github.com/isogeny-labs/crypto/blob/6968d7fb8383aef2556cd94d3de712014b86c716/research/quartic_sublevels_20261212/DOMAIN.md). Put
$$
 b=\frac{3/2}{11-z},\qquad \kappa=\frac{1/2+\sigma_*/2}{11-z},\qquad
 r=\frac{1/2}{11-z},\qquad a_1=1/2-\kappa,\qquad a_2=1/2-r.
$$
Then $b=0.1479579227\ldots$, $a_1=0.443079299\ldots$ and $a_2=0.450680692\ldots$. Use either list of **all odd primes** through $p^{1/100}$ or $p^{1/22}$. [pcc:unverified]

* The number of ordinary absolutely simple genus-three Frobenius sign orbits left uncertified by the augmented test below is $O(p^{2-b}H^{a_1}L_2^{3+a_2})$.
* The number of ground-field genus-three hyperelliptic curve classes with separable sextic, no hit and the line bound below is $O(p^{5-b}H^{a_1}L_2^{a_2})$. This includes misses with cyclic Frobenius modules throughout the auxiliary range.

The logarithmic change comes from a weighted family of size comparable to $Y/\sqrt{H L_2}$ at sieve scale $Y$. The leading power of $p$ is unchanged. For [#8002's original test](https://github.com/isogeny-labs/crypto/blob/6968d7fb8383aef2556cd94d3de712014b86c716/research/quartic_sublevels_20261212/README.md) alone and for unrestricted missed curves we retain its respective estimates with $H^{0.89375999216555\ldots}$ and the previous $L_2^3$ factor only in the class bound. The smaller exponent here uses additional information. We make no claim of optimality.

## Augmented test

Write
$$
 F(X)=X^6+aX^5+b_2X^4+cX^3+pb_2X^2+p^2aX+p^3=X^3h(X+p/X).
$$
Choose the sign with $a>0$ or $a=0,c>0$, possible since $p\nmid c$. With a root $\pi$ let $R=\mathbf Z[\pi,p/\pi]$ and let $L$ count the ground-field principally polarized Deligne classes on invertible fractional $R$-ideals, called vertices. A hit remains a simple nonzero root $t$ modulo a listed prime $\ell$ with $t^2\ne p\bmod\ell$.

For the additional check use the following line bound on the source curve. At each prime $H^2\le q\le p^{1/100000}$ the Frobenius on its Jacobian's $q$-torsion has at most six stable projective lines. This interval is contained in both lists eventually. It only restricts the count in the new check.

1. Retain the original pass when fewer than $L/2$ ground-field hyperelliptic classes across all orders have polynomial $F$.
2. Also pass if fewer than $L/2$ such classes with polynomial $F$ satisfy the line bound. The first pass is included here. Equivalently for the estimate, one may use the stronger sufficient test that fewer than $L/2$ of the vertices themselves are geometrically hyperelliptic.
3. Keep the least hitting prime and least qualifying root when a hit exists. With $P=(\ell,\pi-t)$ use the lattice permutation by $P/\bar P$ with unchanged trace parameter. Pass if fewer than $L/2$ hyperelliptic vertices have hyperelliptic image.

Passing certifies a smooth plane-quartic Jacobian over the ground field for some sign with geometric endomorphism ring exactly $R$. The statement includes arbitrary conductors, all coefficient parities and trace zero. The same absolute upper bound holds on restriction to paired primes $F(1),F(-1)$, with no prescribed sign or relative paired-prime claim. Failure leaves existence open.

## Why the extra test is valid

At any $q\ne p$ the element $\pi$ is a unit in $\mathbf Z_q[\pi]$ by its monic polynomial with constant term $p^3$. Hence $R\otimes\mathbf Z_q=\mathbf Z_q[\pi]$. The minimal polynomial has degree six by ordinary absolute simplicity. Division by the monic polynomial gives a basis of six powers, which survives reduction modulo $q$. For an invertible fractional ideal $I$ the module $I\otimes\mathbf Z_q$ is free of rank one over this semilocal ring. Indeed a generator at every residue field can be chosen simultaneously by Chinese remaindering and lifted by Nakayama, giving an isomorphism locally and hence globally. No maximality at $q$ enters.

Under the ordinary Deligne correspondence the prime-to-$p$ Tate module is the corresponding lattice tensored with $\mathbf Z_q$ with its Frobenius action. This comparison follows by taking the canonical lift, identifying prime-to-$p$ torsion by smooth proper specialization and using the complex lattice modulo $q^n$ with the lifted endomorphism. Thus on $q$-torsion we get multiplication by $X$ in $\mathbf F_q[X]/(F)$. Using the inverse Frobenius convention leaves stable lines unchanged. For every rational root $t$, the kernel of $X-t$ consists of the multiples of $F/(X-t)$ modulo $F$ and has dimension one, even for repeated roots. There are at most six lines. Negating Frobenius has no effect on the line count. This proof applies to **invertible** ideal vertices. A general noncyclic realization can have a larger eigenspace.

By [the order and descent inputs](https://github.com/isogeny-labs/crypto/blob/749e80298a3b70a5a5404e7edaaa1eeddbc6b4df/research/quartic_torelli_20261212/INPUTS.md), absolute simplicity keeps the endomorphism field unchanged under Frobenius powers. Endomorphisms over the algebraic closure therefore already descend, and the multiplier ring of an invertible ideal is $R$. The principal polarizations are geometrically indecomposable. Genus-three Torelli and descent up to sign identify geometrically hyperelliptic vertices with distinct ground-field hyperelliptic sources of polynomial $F$, since the sign is absorbed by the hyperelliptic involution. They all satisfy the new line bound. Thus either of the first two passes leaves more than $L/2$ nonhyperelliptic vertices.

At a hit the two simple reciprocal factors split by Hensel lifting. The fractional move is invertible with opposite exponents there, trivial elsewhere, even if other factors repeat. If $n$ vertices are nonhyperelliptic, at least $L-2n$ hyperelliptic vertices have hyperelliptic image. Thus the third pass gives $n>L/4$. For any such nonhyperelliptic vertex descent up to sign and the canonical embedding give the quartic. Both signs generate the same order. These implications also explain why the new failure bound need not bound the failures of step 1 together with step 3 alone.
