# Matching the three-over-twenty-two saving for genus-three classes

[Middle extension](MIDDLE.md) · [Relative comparison](COMPARISON.md) · [Boundary fibers](FIBERS.md) · [Trace and sieve](TRACE.md) · [Small mass](BOUNDARY.md) · [Audit and replay](CHECKS.md)

**Theorem submitted for review.** On each unchanged list of all odd primes through $p^{1/100}$ or $p^{1/22}$, the number of ordinary absolutely simple genus-three Frobenius sign orbits over $\mathbf F_p$ left uncertified by [the test of #7950](https://github.com/isogeny-labs/crypto/blob/711dd63d1876ed7369e5df58c75fd753626cd335/research/quartic_inertia_20261212/README.md) is
$$
 \boxed{O\!\left(p^{2-3/22}\log p\,(\log\log p)^3\right)}.
$$
A passing orbit has a smooth plane-quartic Jacobian over the ground field with geometric endomorphism ring exactly $\mathbf Z[\pi,p/\pi]$ for some sign. The bound includes trace zero, arbitrary coefficient parities and arbitrary conductors. Restriction to orbits where both $F(1)$ and $F(-1)$ are prime yields the same **absolute** bound. We make no prescribed-sign or relative paired-prime assertion. [pcc:unverified]

The unrestricted missed-curve saving in #7950 was $3/22$, while the class saving was $59/462$. The difference is $2/231$. Here we extend the repeated-prime trace estimate to algebraic angular coefficients, giving the same power for both counts. The new proof uses the proper middle extension to bound the lowest weight in second cohomology. It charges finite orbits of the boundary motion even when the angular action has infinite image.

## What passes

Write
$$
 F(X)=X^6+aX^5+bX^4+cX^3+pbX^2+p^2aX+p^3=X^3h(X+p/X).
$$
Choose $a>0$ or $a=0,c>0$ in the sign orbit, possible since $p\nmid c$ by ordinarity. For a root $\pi$ write $R=\mathbf Z[\pi,p/\pi]$. Let $L$ count ground-field principally polarized Deligne classes on invertible fractional $R$-ideals, $N$ those geometrically nonhyperelliptic.

1. Pass if fewer than $L/2$ ground-field hyperelliptic curve classes across all orders have polynomial $F$. Then $N>L/2$ by hyperelliptic descent and Torelli.
2. A hit is a simple nonzero root $t$ of $F$ modulo a listed prime $\ell$ with $t^2\ne p$ modulo $\ell$. At the least hitting prime and least such root put $P=(\ell,\pi-t)$ and multiply the lattice by $P/\bar P$ with trace parameter unchanged. Pass if fewer than $L/2$ hyperelliptic vertices have hyperelliptic image under this permutation. Their number is at least $L-2N$, so passage gives $N>L/4$.

We use the [reviewed order and incidence inputs](CHECKS.md). Invertible ideals have multiplier ring $R$. Ordinary absolute simplicity keeps the Frobenius field fixed under all powers, so this is the geometric order. A nonhyperelliptic vertex descends up to sign to a Jacobian whose canonical model is a smooth plane quartic. Both signs generate the same order. Failure leaves existence open.

## Class calculation

Let $\sqrt p\,x_i$ be the roots of $h$ and put
$$
 W=\prod_{i<j}|x_i-x_j|\prod_i\sqrt{4-x_i^2},\quad H=\log p,\quad
 T=p^{-\alpha},\quad \alpha=77/500,\quad \beta=43/50,\quad \eta=1/10000.
$$
Take $\theta=1/100$ or $1/22$. The effective mass comparison discards $O(p^{3/2}+p^{1/10})$ polynomials and gives $L\gg p^3W/(\log H)^3$ on the rest.

* For $W\le p^{-\beta}$ count all strict integral triples by [the strengthened moment](BOUNDARY.md), whose largest power is $1.8562<2-3/22$.
* Charge failures with a hit through $p^\eta$ in $p^{-\beta}<W\le T$, and with a hit through $p^\theta$ in $W>T$. In each range the least hit is among those charged. Every such failure supplies at least $L/2$ incidence sources, disjoint across polynomials. The $O(\ell^6p^4)$ incidence estimate gives total cost
$$
 O\left((\log H)^3\left[p^{1+7\eta+\beta}+p^{1+7\theta+\alpha}\right]\right).
$$
The larger power is $1.8607<2-3/22$.
* Remaining failures at or below $T$ lack a short hit even if they have a later hit. The [extended two-center bound](BOUNDARY.md) gives $O(p^2T^{8/9}H^5)$, with power saving $154/1125>3/22$.
* For $T<W\le1$ use shells $\tau/2<W\le\tau$, $\tau=2^{-j}$ for $j\ge0$, retaining only $W>T$. Every upper endpoint is at least $T$. Each remaining failure has no hit and supplies at least $L/2\gg p^3\tau/(\log H)^3$ hyperelliptic curve classes. Their integral Frobenius sextics are separable. [The angular sieve](TRACE.md) bounds all such curves by $O(p^{5-3/22}H\tau^{21/20})$. Division leaves $\tau^{1/20}$, summable over the shells. At $W>1$ use the unrestricted curve bound and the mass at one. This proves the theorem. ∎

## Remaining obstacle

At fixed angular scale and $Y=p^b$, the three termwise savings up to logarithms are $b$, $1-6b$ and $3/2-10b$. The mean and the last error meet at $3/22$ with $1/22$ slack on the middle error. Improving only the weight-eight estimate cannot move this balance. The full-rank price at normalized weight seven includes the next weight in ordinary degree two and the lowest weight in degree three. The present proof gives no power saving in their combined rank. This is a limitation of the estimate, with no lower bound on the exceptional population implied.

The analytic comparison remains effective without a Siegel lower bound. A practical threshold and formal proof verification are outside these results. The finite programs check explicit calculations only.
