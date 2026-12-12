# Beyond one seventh for missed genus-three curves

[Weight eight](WEIGHT.md) · [Even strata](FACES.md) · [Two-pair parent](PARENT.md) · [Label multiplicities](LABELS.md) · [Trace and sieve](SIEVE.md) · [Audit and replay](CHECKS.md)

**Proposed theorem for mathematical review.** Fix either list of all odd primes through $p^{1/100}$ or $p^{1/22}$ for a sufficiently large prime $p$. Among ground-field genus-three hyperelliptic curve classes over $\mathbf F_p$ with separable integral Frobenius sextic, the number with no hit on that list is
$$
 \boxed{\displaystyle O\!\left(p^{5-b}(\log p)^{10/(11-2\delta)}\right)},
 \quad
 \delta=\frac{\sqrt2}{1+2\sqrt5},\qquad b=\frac{3/2}{11-2\delta}.
$$
Here $0.14307<b<0.14309$, strictly above $1/7$. A hit means a simple nonzero root $t$ of the sextic modulo a listed prime $\ell$ with $t^2\ne p\bmod\ell$. The gain of about $0.000230$ in the power is asymptotic. The [synthetic checks](CHECKS.md) verify finite identities and inequalities only. [pcc:unverified]

## Why the power moves

For a monomial in counts of stable lines, let $S$ be the product of primes occurring once and $P$ the product of those occurring twice. The normalized weight-eight dimension previously cost $B=S^3P^7$. We propose the bound $O(B(SP)^{-1/10})$.

* On a whole odd divisor, first take the elliptic invariants when degree zero forces them. The remaining finite labels are orbits with a four-dimensional symplectic action. A scalar can now be either sign at any prime. Counting these signs still gives a power via harmonic decay on Siegel space.
* On the kernel from the complement of the odd union, individual strata give $O(B/S)$. The same kernel injects into a sum on larger closed strata obtained by specifying only two terminal pairs. There the elliptic square and the finite Heisenberg multiplicity give $O(B/P)$. Taking the smaller estimate gains at least $(SP)^{1/2}$.
* With the weight-eight error below the mean, the weight-seven term becomes limiting. Keeping the logarithmic cost in the [return estimate](https://github.com/isogeny-labs/crypto/blob/12518584035422c982cd13371a59e8ba2e3a9382/research/quartic_siegel_20261212/RETURNS.md) reaches its power endpoint.

## Scope of the class statement

Keep the [certificate of #7961](https://github.com/isogeny-labs/crypto/blob/ff4e4027fc29a687998943ec7eab71839613d490/research/quartic_angular_20261212/README.md). In a Frobenius sign orbit write
$$
 F(X)=X^6+aX^5+b_2 X^4+cX^3+p b_2 X^2+p^2aX+p^3
$$
with $a>0$ or $a=0,c>0$, possible since $p\nmid c$. For a root $\pi$ let $R=\mathbf Z[\pi,p/\pi]$ and $L$ count ground-field principally polarized Deligne classes on invertible fractional $R$-ideals. Pass if fewer than $L/2$ ground-field hyperelliptic curves across all orders have this polynomial. Alternatively at the least hit and least qualifying root, put $\mathfrak p=(\ell,\pi-t)$ and multiply by $\mathfrak p/\bar{\mathfrak p}$ with unchanged trace parameter. Pass if fewer than $L/2$ hyperelliptic vertices have hyperelliptic image. The [previous descent and mass inputs](https://github.com/isogeny-labs/crypto/blob/ff4e4027fc29a687998943ec7eab71839613d490/research/quartic_angular_20261212/CHECKS.md) are unchanged.

The proposed upper bound on uncertified ordinary absolutely simple sign orbits remains
$$
 O\!\left(p^{13/7}\log p\,(\log\log p)^3\right).
$$
It includes trace zero, arbitrary conductors and coefficient parities. A passing orbit gives a smooth plane-quartic Jacobian over the ground field with geometric order $R$ for some sign. No sign is prescribed. The same **absolute** bound applies to the subfamily with both $F(1)$ and $F(-1)$ prime. No relative paired-prime assertion follows. Analytic constants remain effective, without a numerical threshold.

The new finite estimate improves the large-mass part of this argument. The [last section of the sieve](SIEVE.md) quantifies the separate critical-volume obstruction at small mass. No global improvement for sign orbits is claimed here.
