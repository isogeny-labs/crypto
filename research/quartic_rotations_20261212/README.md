# All odd primes in the genus-three incidence test

[Theta derivative](THETA.md) · [Noncontainment](ROTATIONS.md) · [Incidence degree](DEGREE.md) · [Density calculation](SIEVE.md) · [Exact checks](CHECKS.md)

**Results for mathematical review.** For every prime $p\ge5$ and odd prime $\ell<p$, the polarized correspondence with elementary divisors $(1,\ell,\ell,\ell,\ell,\ell^2)$ does not preserve the genus-three hyperelliptic closure. It has $d_\ell=\ell(1+\ell+\cdots+\ell^5)$ sheets. At most
$$
 \frac{54\cdot8!\,d_\ell p^8}{(p-1)p(p^2-1)}
$$
ground-field hyperelliptic curve classes admit such a neighbor in the closure, even geometrically. This version has no rotation deletions or unspecified jet cutoff. [pcc:unverified]

For the **enlarged** polarized test at either prime cutoff, the number of exceptional ordinary absolutely simple genus-three Frobenius sign orbits over $\mathbf F_p$ is
$$
 \boxed{O\!\left(p^{2-1/22}(\log p)^{5/11}(\log\log p)^3\right)} .
$$
A passing orbit certifies a smooth plane-quartic Jacobian over the ground field with geometric endomorphism order exactly $\mathbf Z[\pi,p/\pi]$ for some sign. The number-theoretic estimates remain effective without a Siegel lower bound. There is no prescribed sign or practical numerical threshold for the asymptotic estimate. [pcc:unverified]

| Prime list through either $p^{1/22}$ or $p^{1/100}$ | Power of $\log p$ | Power of $\log\log p$ |
|---|---:|---:|
| [Original #7937](https://github.com/isogeny-labs/crypto/blob/0cce5e1c3b6ecd8d4649ac8cfdb9b8d6efcd77b4/research/quartic_flags_20261212/README.md), primes congruent to one modulo four with bounded deletions | $15/22$ | $3$ |
| Here, all odd primes without deletions | $5/11$ | $3$ |

Both rows have the same power of $p$. The least hit may change with the list, so no inclusion of the two sets of failed tests is asserted. Restriction to the subset with both $F(1)$ and $F(-1)$ prime gives the same **absolute** bound on the number of exceptions. A relative statement there needs a separate lower bound on its size.

## 1. The certificate

Write
$$
 F(X)=X^6+aX^5+bX^4+cX^3+pbX^2+p^2aX+p^3=X^3h(X+p/X).
$$
Take the member of $\{F(X),F(-X)\}$ with $a>0$ or $a=0,c>0$. Ordinarity gives $p\nmid c$, so this includes zero trace and there is no parity restriction. Write $\pi$ for a root, $R=\mathbf Z[\pi,p/\pi]$, and $u_i$ for the three real roots of $h$ divided by $\sqrt p$. Put
$$
 W=\prod_{i<j}|u_i-u_j|\prod_i\sqrt{4-u_i^2},\qquad H=\log p .
$$
Let $L$ count principally polarized ground-field Deligne classes on invertible fractional $R$-ideals and $N$ those geometrically nonhyperelliptic.

* Pass if the total number of ground-field hyperelliptic curve classes of polynomial $F$, across all orders, is below $L/2$. Then $N>L/2$.
* On the chosen list a hit is a simple nonzero root $t$ of $F$ modulo $\ell$ with $t^2\ne p$ there. If one exists take the least hitting prime and the least such root. Put $P=(\ell,\pi-t)$ and multiply the lattice by $P/\bar P$ keeping its trace parameter. Pass if fewer than $L/2$ hyperelliptic vertices have hyperelliptic image in this permutation. There are at least $L-2N$ such vertices, so passing gives $N>L/4$.

The simple root and its distinct reciprocal split off two rank-one local summands by Hensel lifting. Locally at $\ell$ we have $R_\ell=\mathbf Z_\ell[\pi]$ since $\pi$ is a unit there. On the two summands the exponents of $P/\bar P$ are $1,-1$, and zero elsewhere. Thus it is invertible with norm one even if other factors repeat. Multiplying by $\ell$ into the new lattice gives the required elementary divisors and multiplier $\ell^2$. This works at three too. The old progression condition concerned only the geometric incidence argument.

As in [the order and descent review](https://github.com/isogeny-labs/crypto/blob/0cce5e1c3b6ecd8d4649ac8cfdb9b8d6efcd77b4/research/quartic_flags_20261212/INPUTS.md), ordinary absolute simplicity gives $\mathbf Q(\pi^n)=\mathbf Q(\pi)$ for every $n>0$. All geometric endomorphisms descend and the multiplier ring is $R$. Geometric indecomposability gives a smooth Jacobian by the genus-three theorem. Arithmetic Torelli allows descent up to sign, with the hyperelliptic involution absorbing the sign in the hyperelliptic case. Otherwise the descended canonical model is a smooth plane quartic with unchanged geometric ring. Failure of both tests leaves the orbit undecided.

## 2. Why the geometric range changes

A vanishing even theta evaluation at a product of three elliptic curves forces one mixed derivative to vanish along any arc in the closure. [THETA.md](THETA.md) derives this by lifting one elliptic axis locally over the dual numbers. The [four-square argument](ROTATIONS.md) produces a conflicting arc from at most two quaternion rotations and a permutation. Each rotation uses two lattice moves. The proof uses neither high powers of reductions nor an order estimate for a local equation.

The norm of the even theta product, taken along the correspondence on the ambient moduli stack, gives an equation on binary octics. The [degree argument](DEGREE.md) uses rational Picard weight 18, the algebraic Koecher principle, and the generic one-node degeneration. It removes the torsion multiple by counting each polynomial factor only once. These standard geometric inputs are independent of the [finite checks](CHECKS.md).

## 3. Counting failed classes

Use [the inherited field and order estimates](https://github.com/isogeny-labs/crypto/blob/0cce5e1c3b6ecd8d4649ac8cfdb9b8d6efcd77b4/research/quartic_flags_20261212/INPUTS.md) with the [effective character argument](https://github.com/isogeny-labs/crypto/blob/2d139a3c1812becdd8554941a64e509a74ab27a2/research/quartic_residue_20261212/AVERAGE.md). Discard $O(p^{3/2})$ polynomials for fields with quadratic subfields and another $O(p^{1/10})$ for exceptional prime blocks. On the rest
$$
 L\gg p^3W/(\log H)^3.
$$
This step is independent of the hit list. The odd signed representation on paired differences is faithful and irreducible after the first exclusion. The close-zero argument uses its degree to cancel possible exceptional zeros of the two zetas. In the off-diagonal Gram terms the tensor coordinates induce nontrivial stabilizer signs for distinct self-dual irreducibles on the common compositum. Thus no disjointness or general Artin holomorphy assumption enters. The inverse local unit cost at each residue field of size $Q$ is $1-1/Q$, $1+1/Q$ or one even at arbitrary conductors, by reducing modulo the radical of the base order and using the free quadratic algebra. The sum of log bad primes is $O(H)$, so the shift to $1+1/H$ costs a bounded factor. The pointwise reciprocal product through $H^{10^{10}}$ accounts for the three remaining log-log powers.

Set $\theta_*=1/22$, $\theta\in\{1/22,1/100\}$, $\beta=19/20$, $\eta=1/2000$, $\alpha=6\theta_*/5$ and $T=p^{-\alpha}$.

1. For $W\le p^{-\beta}$ the [fixed-trace bound](https://github.com/isogeny-labs/crypto/blob/bc966e44f991ceff5504cb4a8fadc78ff56439d7/research/quartic_sieve_20261212/BOUNDARY.md) counts all triples at cost $O(p^{3-(277/250)\beta}+p^{2-\beta/2}+p^{3/2})$.
2. For $p^{-\beta}<W\le T$ charge failures with a hit through $p^\eta$. For $W>T$ charge those with any hit through $p^\theta$. In each case the selected least hitting prime lies in the charged range. At least $L/2$ distinct source classes per failure contribute to the geometric incidence bound at that prime. Distinct polynomials use disjoint sources. Summing $O(\ell^6p^4)$ gives $O((\log H)^3(p^{1+7\eta+\beta}+p^{1+7\theta+\alpha}))$. The largest exponent in steps 1 and 2 is $1.9535<2-\theta_*$.
3. All remaining $W\le T$ have no hit through $p^\eta$ even on the smaller original prime set. Apply [the two-center bound](https://github.com/isogeny-labs/crypto/blob/9139e930614c5f2c6f11aadd15a3863b3ac7e99d/research/quartic_tilt_20261212/COVER.md) since $\alpha<1/12$. This costs $O(p^2T^{8/9}H^5)$ with spare power $\theta_*/15$. This inclusion concerns absence of roots only, so it is unaffected by the neighbor selection rule.
4. For $T<W\le1$ use $\tau/2<W\le\tau$, $\tau=2^{-j}\ge T$, $j\ge0$, keeping only $W>T$. A remaining failure has no hit and supplies at least $L/2\gg p^3\tau/(\log H)^3$ hyperelliptic curve classes. By [the audited descending charge](SIEVE.md) there are at most $O(p^{5-\theta_*}\tau^{14/11}H^{5/11})$ available on the enlarged list. Division gives the claimed bound times $\tau^{3/11}$, summable over shells. For $W>1$ use the unrestricted count with $L\gg p^3/(\log H)^3$. The original list uses the same division with log exponent $15/22$. ∎
