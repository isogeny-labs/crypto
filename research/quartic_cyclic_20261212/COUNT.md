# From weighted errors to the two estimates

Use the [definitions and certificate](README.md). Set
$$
 W=\prod_{i<j}|x_i-x_j|\prod_i\sqrt{4-x_i^2}
$$
where $\sqrt p\,x_i$ are the three roots of the real cubic. Use a halving shell with upper endpoint $\tau$, taking one for the entire top range. On $0\le t=-\log\tau/H\le47/2000$ put
$$
 Y=p^b H^\kappa L_2^r \tau^{333/250},\qquad y=b-333t/250.
$$
Here $\log Y\asymp H$, $Y<p$ eventually, and $0.0675b<1/100$. All core primes fit both unchanged lists. The auxiliary primes lie in the additional line-test range since $Y^{1/100000}\le p^{1/100000}$. [pcc:unverified]

## Near shells

Use the [mixed square](SIEVE.md). By the [trace argument](TRACE.md) take the exact mean on each ordering twist before estimating absolute errors. Use the [angular majorant](https://github.com/isogeny-labs/crypto/blob/3c88c0301311117b0377e8a6aa12b8217edcdb55/research/quartic_extreme_20261212/ANGLES.md) and [the dimension-weighted bounds of #8002](https://github.com/isogeny-labs/crypto/blob/6968d7fb8383aef2556cd94d3de712014b86c716/research/quartic_sublevels_20261212/COUNT.md) with $N\ll\tau^{-7/9}<Y$ eventually. The constant coefficient costs $O(\tau^{7/3})$, the sum weighted by dimension costs $O(\tau^{-49/9})$ and that weighted by dimension times $N^3$ costs $O(\tau^{-22/3})$. Use the constant function for $\tau=1$ including $W>1$.

For separable misses satisfying the line bound the [averaged errors](RETURNS.md) now give the curve cost
$$
 \ll p^5 (H L_2)^{1/2}\tau^{7/3}/Y
 + p^4\tau^{-22/3}Y^{28/5+o(1)}
 + p^{7/2}\tau^{-22/3}Y^{10-z}H^{-\sigma_*/2}
 + p^3\tau^{-49/9}Y^{10+o(1)} .
$$
The mean uses $5^{15}/J$. All factors denoted $Y^{o(1)}$ in the trace proof are effective and uniform on these shells since they come from fixed log powers and at most $\exp(O(H/\log H))$ choices. The strict power margins below absorb them.

At $\tau=1$ the savings in powers of $p$ from five are $b$, $1-28b/5-o(1)$, $3/2-(10-z)b$, $2-10b-o(1)$. The first and third agree, and the other two exceed them for sufficiently large $p$. The three equalities
$$
 (11-z)b=3/2,\qquad
 1/2-\kappa=(10-z)\kappa-\sigma_*/2,\qquad
 1/2-r=(10-z)r
$$
balance both logarithms and the power of $p$. This proves the proposed curve estimate with the extra line bound.

## Class division

By [the effective mass comparison](https://github.com/isogeny-labs/crypto/blob/749e80298a3b70a5a5404e7edaaa1eeddbc6b4df/research/quartic_torelli_20261212/INPUTS.md) we may discard $O(p^{3/2}+p^{1/10})$ polynomials and use $L\gg p^3 W/L_2^3$ on the rest. If the augmented test fails without a hit, it supplies at least $L/2$ hyperelliptic sources satisfying the line bound. This holds for either version of step 2 since every hyperelliptic vertex supplies such a source. Distinct sign representatives have disjoint sources. Divide the previous four terms on each shell by a constant times $p^3\tau/L_2^3$. The resulting savings from the power two are
$$
 b+t/750,\quad 1-28y/5-25t/3-o(1),\quad
 3/2-(10-z)y-25t/3,\quad 2-10y-58t/9-o(1).
$$
The active terms have slopes $1/750$ and greater than three, so their halving sums are geometric. Eight and lower have strict power margins at both endpoints of the interval. The leading log powers are $a_1$ on $H$ and $3+a_2$ on $L_2$.

## Other ranges and hits

Failure of the augmented test implies failure of the old test. We use only the **strictly smaller** contributions of [#8002's remaining-range calculation](https://github.com/isogeny-labs/crypto/blob/6968d7fb8383aef2556cd94d3de712014b86c716/research/quartic_sublevels_20261212/COUNT.md), which remain admissible with any fixed change of log exponents.

* At $W>p^{-0.16656}$ the incidence charge for a hit uses at least $L/2$ hyperelliptic sources with hyperelliptic image under the original least-hit move. Its power is at most $1+0.16656+7/22<2-b$ on either list.
* For misses on $47/2000\le t\le1/25$ the earlier saving is at least $1/7+47/9000>b$. Up to $t=0.16656$ from there, take the old fourteen-prime scale with exponent $0.142-0.85t$. Its three savings are at least $0.148>b$.
* Below $p^{-0.16656}$ the short misses save $8(0.16656)/9>b$, including any later hits. The short list through $p^{1/1000}$ is an initial segment of both lists. At $W\le p^{-0.862}$ the strict-triple estimate has largest power $3-4(0.862)/3<2-b$. For other short hits keep the cut at $p^{-0.84}$, the endpoint condition at scale $p^{-3/50}$ and the localized incidence with $\lfloor p^{1/50}\rfloor$ moves. The unrestricted, noncluster, rounding and endpoint powers are checked in [balance.rs](balance.rs) against both endpoints of the bracket for $z$.

All yield strict gaps, completing the proposed class estimate on the inherited geometric inputs. The argument never requires that every hyperelliptic source counted by the original test have cyclic torsion. ∎
