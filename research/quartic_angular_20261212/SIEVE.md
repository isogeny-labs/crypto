# The normalized angular trace and the shell sum

Put $H=\log p$, $b=1/7$, $o=3/22$, $\alpha=81/500$, $T=p^{-\alpha}$. Use [the certificate](README.md). [pcc:unverified]

## Weight seven for a growing character

On an ordering twist $X_\sigma$ use the line count $X_q$ of [#7957](https://github.com/isogeny-labs/crypto/blob/1beda22dba6d822c3d0669660f1268c04fdb6fdd/research/quartic_siegel_20261212/SIEVE.md), and let $Z=\prod_{q\mid M}X_q^{e_q}$ on at most thirty primes as in [SUPPORT.md](SUPPORT.md). Write
$$
 A=\prod q^{5e_q},\qquad B=\prod q^{4e_q-1},\qquad N=1+|\lambda|.
$$
For a central-even symplectic character $\chi_\lambda$ of dimension $D$ evaluated on normalized Frobenius, and mean $\nu$ on the independent multiplier-$p$ cosets,
$$
 \sum_{x\in X_\sigma(\mathbf F_p)}\chi_\lambda(g_x)Z(x)
 =
 \mathbf1_{\lambda=0}\,p^5\nu(Z)
 + O\left(D\left[p^4 B+p^{7/2}N^6 A M^{-1/4}+p^3 A\right]\right).
 \tag{1}
$$

Use [#7953's trace argument](https://github.com/isogeny-labs/crypto/blob/e43341e71aec564b72ae77dd3e2da22efe3b4478/research/quartic_middle_20261212/TRACE.md). Full finite monodromy and density of the algebraic image on its finite kernel give the exact main term. The normalized compact weight-eight costs come from the dual ordinary degrees one and two at weight $w+2$, with $w=-|\lambda|$. Degree one has only this weight. The estimate $O(DB)$ in [#7953](https://github.com/isogeny-labs/crypto/blob/e43341e71aec564b72ae77dd3e2da22efe3b4478/research/quartic_middle_20261212/MIDDLE.md) is uniform in the angular representation and extends to thirty primes, since the order factors remain prime to $p$ and all primewise constants are raised only to a bounded power. For compact weight seven the two ordinary terms at $w+3$ are exactly those controlled by [SUPPORT.md](SUPPORT.md) with $d\asymp A$. All remaining compact weights are at most six after normalization, with dimensions bounded by a fixed cellular constant times rank. This proves (1). Twisting by ordering preserves these bounds after a finite extension. Both quadratic twists are accounted for by twice the sum over orderings for nonnegative sign-invariant statistics.

## Two angular ranges

For $T\le\tau\le1$, $t=-\log\tau/H$, consider the number of ground-field genus-three hyperelliptic curve classes with separable integral sextic, $W\le\tau$ and no hit. At $\tau=1$ we can instead count all misses, regardless of mass. Use [#7950's positive majorant](https://github.com/isogeny-labs/crypto/blob/711dd63d1876ed7369e5df58c75fd753626cd335/research/quartic_inertia_20261212/ANGLES.md), or the constant one at $\tau=1$. For its character coefficients $c_\lambda$,
$$
 c_0\ll\tau^{21/10},\qquad
 \sum |c_\lambda|D\ll\tau^{-21/5},\qquad
 \sum |c_\lambda|D N^6\ll\tau^{-42/5}.
$$
Indeed its root strips have bandwidth $O(\tau^{-7/10})$ and the core bandwidth $O(\tau^{-1/2})$. The Weyl shift is fixed. In either part the absolute dimension cost is $O(\tau^{-21/5})$, from coefficient Euclidean norm $O(\tau^{21/20})$ and square-dimension sum of order at most bandwidth to powers fifteen and twenty-one respectively. The largest sixth-power loss is therefore $\tau^{-21/5}$. Only (1)'s weight-seven term incurs it.

**Near range, $0\le t\le1/25$.** Set $Y=p^y$ with $y=b-t$. Use the [fifteen-prime square of #7957](https://github.com/isogeny-labs/crypto/blob/1beda22dba6d822c3d0669660f1268c04fdb6fdd/research/quartic_siegel_20261212/SIEVE.md), unchanged except for $Y$. All exponents in $Y$ lie in $[0.064,0.069]$ so $0.069b<1/100$, and $y\ge b-1/25>0$. There are $\asymp Y/H$ products. The nonnegative square dominates misses up to a fixed constant by the discriminant argument and its coset mean is $5^{15}$ divided by the number of products. For each pair of products $m,n$ with $h=(m,n)$ the three respective costs $B, A M^{-1/4}, A$ are bounded by
$$
 (mn)^3h,\qquad (mn)^{19/4}h^{1/4},\qquad (mn)^5 .
$$
These include all shared and deleted occurrences, with bounded absolute coefficient sum per pair. The averages of $h$ and $h^{1/4}$ are $O(H)$ and $O(1)$ respectively, by the proper-divisor and diagonal bounds there.

Take the main term before absolute errors. The curve count is
$$
 \ll p^5 H\tau^{21/10}/Y
 +p^4 H\tau^{-21/5}Y^6
 +p^{7/2}\tau^{-42/5}Y^{19/2}
 +p^3\tau^{-21/5}Y^{10}.
$$
After dividing by mass $p^3\tau/(\log H)^3$ the savings from $p^2$, apart from logarithms, are

| Term | Saving | At $y=b-t$ |
|---|---|---|
| Mean | $y+11t/10$ | $b+t/10$ |
| Weight eight | $1-6y-26t/5$ | $b+4t/5$ |
| Weight seven | $3/2-19y/2-47t/5$ | $b+t/10$ |
| Lower | $2-10y-26t/5$ | $4/7+24t/5$ |

Thus division leaves a summable factor $\tau^{1/10}$. This margin uses uniform sixth-power control. A seventh power at the same slope and bandwidth would lose the margin.

**Further range, $1/25<t\le\alpha$.** Use [#7953's angular bound before optimization](https://github.com/isogeny-labs/crypto/blob/e43341e71aec564b72ae77dd3e2da22efe3b4478/research/quartic_middle_20261212/TRACE.md), with fourteen primes and $y=o-21t/25$. The minimum $o-21\alpha/25$ is strictly positive and the largest prime exponent is at most $0.073o<1/100$. The same positive majorant works at all these scales. The corresponding savings after division are
$$
 o+13t/50,\qquad 1-6o-4t/25,\qquad o+16t/5.
$$
Each is strictly greater than $b$ by a uniform margin. The number of shells is $O(H)$ and is absorbed in the strict power.

## Counting the failed certificates

Use the [effective mass and incidence inputs](https://github.com/isogeny-labs/crypto/blob/e43341e71aec564b72ae77dd3e2da22efe3b4478/research/quartic_middle_20261212/CHECKS.md). After discarding $O(p^{3/2}+p^{1/10})$ polynomials,
$$
 L\gg p^3 W/(\log H)^3 .
$$
For failures with a hit through $B_0$ at most the listed cutoff, each supplies at least $L/2$ incidence sources at its least hit. These are disjoint across polynomials. With $W\ge W_0$ the total charge is
$$
 \ll p B_0^7 W_0^{-1}(\log H)^3
 \tag{2}
$$
by summing $O(\ell^6 p^4)$ over hitting primes. Every failure supplies at least $L/2$ ground-field hyperelliptic curve classes by the first test.

1. **Above $T$.** Use (2) with $W_0=T$ and $B_0=p^\theta$, $\theta=1/100$ or $1/22$. The power $1+7\theta+\alpha$ is strictly below $2-b$. Other failures have no hit. Charge $W>1$ at mass one by the unrestricted curve bound. Use successive halving shells $\tau/2<W\le\tau$ from one down to $T$, clipping the last at $T$. The angular estimates just proved give $O(p^{2-b}H(\log H)^3)$ after the shell sum.
2. **Middle small masses.** Set $V=p^{-6/7}$. On $V p^{1/16}<W\le T$ apply (2) through $p^{1/1000}$. Its power is $1+7/1000+6/7-1/16<2-b$. The rest lack such a short hit even if they have a later one. Equation (3) of [SMALL.md](SMALL.md) gives power $2-18/125<2-b$ with fixed logarithms.
3. **Near $V$.** On $V<W\le V p^{1/16}$ use shells $RV<W\le 2RV$ with $R=1,2,4,\ldots$ and clip the last. The auxiliary cutoff $R^{1/8}\le p^{1/128}$ fits both lists. Its incidence cost by (2) is at most
$$
 C p^{2-b}(\log H)^3 R^{-1/8}.
$$
For the remaining polynomials apply (2) of [SMALL.md](SMALL.md) at $2RV$ and $Q=R^{3/2}$. The leading volume term costs
$$
 O\left(p^{2-b}R^{-1/6}\log(2R)\right).
$$
Both sums converge over doubling $R$. With $R=p^z$, $0\le z\le1/16$, the remaining powers are bounded by
$$
 5/2-(277/250)(6/7-z)-3z/2,\quad
 2-(6/7-z)/2-3z/2,\quad 3/2+3z/2 .
$$
All are uniformly below $2-b$, absorbing the fixed logs.
4. **At or below $V$.** Equation (1) of [SMALL.md](SMALL.md) counts even all strict triples at cost $O(p^{2-b})$, since $3-(4/3)(6/7)=2-b$ and the other terms have strict power gaps.

This proves the asserted $O(p^{2-1/7}\log p\,(\log\log p)^3)$ bound on either list. The auxiliary subdivisions charge subsets of failures of the original test. They do not change which least hit the test uses. ∎
