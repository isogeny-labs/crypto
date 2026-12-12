# A one-ninth saving for genus-three Frobenius sign orbits

[Low cohomology](INERTIA.md) · [Sieve](SIEVE.md) · [Small mass](BOUNDARY.md) · [Dependency review](REVIEW.md) · [Reproduction](CHECKS.md)

**Theorem submitted for review.** For each unchanged list of all odd primes through $p^{1/100}$ or $p^{1/22}$, the number of ordinary absolutely simple genus-three Frobenius sign orbits over $\mathbf F_p$ left uncertified by the test of [#7943](https://github.com/isogeny-labs/crypto/blob/749e80298a3b70a5a5404e7edaaa1eeddbc6b4df/research/quartic_torelli_20261212/README.md) is
$$
 \boxed{O\!\left(p^{2-1/9}\log p\,(\log\log p)^3\right)} .
$$
A passing orbit has a smooth plane-quartic Jacobian over the ground field of geometric endomorphism ring exactly $\mathbf Z[\pi,p/\pi]$ for some sign. The bound includes trace zero, all coefficient parities and arbitrary conductors. Restriction to orbits with both $F(1)$ and $F(-1)$ prime gives the same **absolute** bound. There is no prescribed-sign or relative paired-prime conclusion. [pcc:unverified]

The previous power saving was $1/11$. The new step bounds both first and second cohomology on the labelled branch space. Every contributing stable stratum has a meridian acting as a squared transvection. On tuples of lines this saves one prime factor per distinct prime. After accounting for overlaps the leading trace error falls from $p^4Y^{10}$ to $O(p^4Y^8\log p)$ at fixed angular scale. The unrestricted missed-curve saving is also $1/9$ up to logarithms.

## Certificate

Write
$$
 F(X)=X^6+aX^5+bX^4+cX^3+pbX^2+p^2aX+p^3=X^3h(X+p/X).
$$
Take the sign with $a>0$ or $a=0,c>0$, possible since $p\nmid c$. For a root $\pi$ write $R=\mathbf Z[\pi,p/\pi]$. Let $L$ count ground-field principally polarized Deligne classes on invertible fractional $R$-ideals and $N$ count those geometrically nonhyperelliptic. Use the following two ways to pass.

1. Fewer than $L/2$ ground-field hyperelliptic curves up to isomorphism across all orders have polynomial $F$.
2. There is a simple nonzero root $t$ modulo a listed prime $\ell$ with $t^2\ne p$ modulo $\ell$ (a hit). At the least such prime and least such root take $P=(\ell,\pi-t)$, and multiply the lattice by $P/\bar P$ with trace parameter unchanged. Fewer than $L/2$ hyperelliptic vertices have hyperelliptic image under this permutation.

The first test implies $N>L/2$ by hyperelliptic descent and Torelli. For the second the number of hyperelliptic-to-hyperelliptic sources is at least $L-2N$, giving $N>L/4$ on passage. By [the order and descent inputs](https://github.com/isogeny-labs/crypto/blob/749e80298a3b70a5a5404e7edaaa1eeddbc6b4df/research/quartic_torelli_20261212/INPUTS.md) a nonhyperelliptic vertex descends to a Jacobian up to quadratic twist and the canonical model is a smooth plane quartic. Changing sign preserves the generated order. A failed test leaves existence open.

## Counting failures

Set $H=\log p$, let $x_i$ be the roots of $h$ divided by $\sqrt p$, and put
$$
 W=\prod_{i<j}|x_i-x_j|\prod_i\sqrt{4-x_i^2},\quad
 T=p^{-\alpha},\quad \alpha=63/500,\quad\beta=43/50,\quad\eta=1/10000.
$$
Use the [reviewed mass and incidence inputs](REVIEW.md). Discard $O(p^{3/2}+p^{1/10})$ polynomials. Elsewhere $L\gg p^3 W/(\log H)^3$. Write $\theta=1/100$ or $1/22$.

* For $W\le p^{-\beta}$ count every triple by [the trace-grid moment](BOUNDARY.md). The largest exponent is $1.8734<2-1/9$.
* In $p^{-\beta}<W\le T$ charge failures having a hit through $p^\eta$. In $W>T$ charge failures with any listed hit. The selected least hit lies in the stated range. Each failure consumes at least $L/2$ sources, disjoint across polynomials. The $O(\ell^6p^4)$ incidence bound summed over primes and divided by these masses costs $O((\log H)^3(p^{1+7\eta+\beta}+p^{1+7\theta+\alpha}))$. The largest exponent is $1.8607$.
* Remaining failures below or at $T$ have no short hit, even if they have a later hit. By [the two-center estimate](BOUNDARY.md) they cost $O(p^{2-14/125}H^5)$, smaller by a fixed power.
* For $T<W\le1$ use shells $\tau/2<W\le\tau$, $\tau=2^{-j}$ for integers $j\ge0$, retaining only $W>T$. Each upper endpoint is at least $T$, including the truncated last shell. Every remaining failure has no hit and supplies at least $L/2\gg p^3\tau/(\log H)^3$ hyperelliptic classes. Their integral sextics are separable. By [the twelve-prime sieve](SIEVE.md) at most $O(p^{5-1/9}H\tau^{46/45})$ such curves are available. Division leaves the claimed bound times $\tau^{1/45}$, summable over all shells. For $W>1$ use the unrestricted estimate and the mass at one. ∎

## Separate route with finite coefficients in the new estimate

For the intermediate target retain $\alpha=11/100,\ \beta=89/100,\ \eta=1/10000$ and the [earlier boundary estimates](https://github.com/isogeny-labs/crypto/blob/749e80298a3b70a5a5404e7edaaa1eeddbc6b4df/research/quartic_torelli_20261212/BOUNDARY.md). The very small and short-hit powers are $1.9053$ and $1.8907$, both below $2-13/140$. Long hits cost less. The two-center saving $8\alpha/9$ exceeds $13/140$.

Above $W=p^{-1/140}$ weaken the new unrestricted missed-curve saving to $1/10$ and divide by the mass at that split. Below or at the split, down to $W>T$, use [#7943's angular bound](https://github.com/isogeny-labs/crypto/blob/749e80298a3b70a5a5404e7edaaa1eeddbc6b4df/research/quartic_torelli_20261212/SIEVE.md) with the first shell ending at the split and subsequent endpoints halved. Division by mass leaves a factor $\tau^{3/11}$, so the sum costs at most a constant times its value at the split. The savings up to logs are equal,
$$
 1/10-1/140=1/11+3/(11\cdot140)=13/140>1/11 .
$$
This argument only uses the new dimension bound with trivial angular module. The stronger result uses it for every central-even angular weight.

The full proof keeps effective analytic constants without a Siegel lower bound. Neither a practical prime threshold nor independent verification of all geometric inputs is claimed. The [finite controls](CHECKS.md) test explicit calculations only.
