# A one-seventh saving for genus-three sign orbits

[Support calculation](SUPPORT.md) · [Uniform harmonic estimate](HARMONIC.md) · [Critical volume and short lists](SMALL.md) · [Trace and shell sum](SIEVE.md) · [Audit and replay](CHECKS.md)

**Proposed theorem for mathematical review.** For a sufficiently large prime $p$, take either list of all odd primes through $p^{1/100}$ or $p^{1/22}$. Among ordinary absolutely simple genus-three Frobenius sign orbits over $\mathbf F_p$, the number left uncertified by the test below is
$$
 \boxed{O\!\left(p^{13/7}\log p\,(\log\log p)^3\right)} .
$$
The analytic constants are effective. The bound includes trace zero, arbitrary coefficient parities and arbitrary conductors. Each certified orbit contains a polynomial realized by a smooth plane-quartic Jacobian over the ground field with geometric endomorphism ring exactly $\mathbf Z[\pi,p/\pi]$. Restricting to orbits with both $F(1)$ and $F(-1)$ prime gives the same **absolute** bound. There is no prescribed-sign or relative paired-prime conclusion. [pcc:unverified]

The previous [class saving of 163/1176](https://github.com/isogeny-labs/crypto/blob/1beda22dba6d822c3d0669660f1268c04fdb6fdd/research/quartic_siegel_20261212/README.md) left $5/1176$ to match the unrestricted missed-curve saving. Two estimates close that gap in the proposed proof.

* The normalized weight-seven estimate now allows central-even angular coefficients. Removing even faces reduces the remaining cohomology to degree two on Siegel space. The unitary connection retains the local decay rate. A bounded-dimensional translation estimate controls constant terms even when the infinitesimal character varies.
* Near $W=p^{-6/7}$, a sharp volume bound and a sieve on the constant coefficient allow the short auxiliary cutoff to depend on the mass. A fixed positive auxiliary exponent at that boundary would lose the endpoint in the incidence estimate.

## Unchanged certificate

Write
$$
 F(X)=X^6+aX^5+bX^4+cX^3+pbX^2+p^2aX+p^3=X^3 h(X+p/X).
$$
Choose $a>0$ or $a=0,c>0$ in the pair $F(X),F(-X)$, possible since $p\nmid c$. For a root $\pi$ of $F$ put $R=\mathbf Z[\pi,p/\pi]$. If $\sqrt p\,x_i$ are the roots of $h$, set
$$
 W=\prod_{i<j}|x_i-x_j|\prod_i\sqrt{4-x_i^2}.
$$
Let $L$ count ground-field principally polarized Deligne classes on invertible fractional $R$-ideals. A hit is a simple nonzero root $t$ of $F$ modulo a listed prime $\ell$ with $t^2\ne p\bmod\ell$.

1. Pass if fewer than $L/2$ ground-field hyperelliptic curve classes across all orders have polynomial $F$.
2. At the least hitting prime and the least such root, put $P=(\ell,\pi-t)$. Multiply lattices by $P/\bar P$ with trace parameter unchanged. Pass if fewer than $L/2$ hyperelliptic vertices have hyperelliptic image under this permutation.

Use the [order, incidence and effective mass inputs](https://github.com/isogeny-labs/crypto/blob/e43341e71aec564b72ae77dd3e2da22efe3b4478/research/quartic_middle_20261212/CHECKS.md). If $n$ vertices are geometrically nonhyperelliptic, test one implies $n>L/2$ by hyperelliptic descent and Torelli. At least $L-2n$ hyperelliptic vertices have hyperelliptic image, so test two implies $n>L/4$. Invertibility gives multiplier ring $R$ and absolute simplicity in the ordinary case keeps the endomorphism field under all Frobenius powers. Descent up to sign gives the required nonhyperelliptic Jacobian, hence the canonical plane quartic. Both signs generate the same order. Failure leaves existence open.

## Limit of the calculation

At fixed scale the mean and normalized weight-eight terms have savings $y$ and $1-6y$ for sieve size $p^y$. Their minimum cannot exceed $1/7$. Improving the normalized weight-seven bound alone cannot move that balance. Separately, the critical continuous volume and the present incidence estimate meet at $W=p^{-6/7}$. A power improvement would have to address both effects or change the counting argument. Neither limitation is a lower bound on actual exceptions. We do not claim optimal logarithms or an explicit practical threshold. The finite checks concern identities and exponent arithmetic only.
