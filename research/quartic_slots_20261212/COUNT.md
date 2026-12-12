# The exponent ledger

Let $\sqrt p\,x_i$ be the roots of the real cubic from [the original test](README.md). Use
$$
 W=\prod_{i<j}|x_i-x_j|\prod_i\sqrt{4-x_i^2}.
$$
Take halving shells with upper endpoint $\tau=p^{-t}$, clipping at interval endpoints and using one for the top range including $W>1$. We suppress only the [uniform loss](SLOTS.md) $\mathcal E=\exp(O(H/(gL)))$. This covers a fixed power of $H$ and all dyadic summations. Use the effective mass and incidence inputs of [#8002](https://github.com/isogeny-labs/crypto/blob/6968d7fb8383aef2556cd94d3de712014b86c716/research/quartic_sublevels_20261212/COUNT.md) as in [#8006](https://github.com/isogeny-labs/crypto/blob/c44860c2c7a7e98209fa4a08d048b37c5f39e3f5/research/quartic_shortlist_20261212/COUNT.md). [pcc:unverified]

## Near shells and curves

For $0\le t\le47/2000$ put $Y=p^y$, $y=\beta-4t/3$. Apply the [sharp angular polynomial](https://github.com/isogeny-labs/crypto/blob/3c88c0301311117b0377e8a6aa12b8217edcdb55/research/quartic_extreme_20261212/ANGLES.md) with mean $O(\tau^{7/3})$, dimension cost $O(\tau^{-49/9})$, dimension times $N^3$ cost $O(\tau^{-22/3})$ and $N\ll\tau^{-7/9}<Y$ eventually. The latter cost uses strip and core exponents $7,22/3$ separately. Use constant one at the top. In each ordering twist take the exact mean of the [weighted square](SLOTS.md) before summing absolute [trace errors](RANKS.md). The same bounded ordering and constant-twist multiplicities as in [#8003](https://github.com/isogeny-labs/crypto/blob/c72a5ea7423585fec2fa1742c72a4dddde737fca/research/quartic_cyclic_20261212/TRACE.md) cover the ground-field classes. For separable curve misses this gives
$$
 p^5 \tau^{7/3}Y^{-1+u}
 +p^4 \tau^{-22/3}Y^{28/5+u}
 +p^{7/2}\tau^{-22/3}Y^{10-z}
 +p^3\tau^{-49/9}Y^{10}
$$
up to $\mathcal E$. At one the bound covers **all** such misses. The two active savings from five coincide,
$$
 (1-u)\beta=3/2-(10-z)\beta=B.
$$
The other two savings exceed $B$ by the checks below. This gives the curve estimate directly.

For sign orbits discard $O(p^{3/2}+p^{1/10})$ exceptional polynomials. Else $V\gg p^3 W/L^3$ by the effective mass input. A failure with no hit supplies at least $V/2$ distinct hyperelliptic classes, disjoint across distinct representatives. Divide each shell by a constant times $p^3\tau/L^3$. The four savings from two become
$$
 B+4ut/3,\qquad 1-(28/5+u)y-25t/3,\qquad
 B+\left(4(10-z)/3-25/3\right)t,\qquad
 2-10y-58t/9 .
$$
Both active slopes are nonnegative. No uniform lower bound on the first slope is needed.

## Intermediate misses

At $47/2000\le t\le1/25$ put $y=1/7-10t/9$. Use the same mean, the cellular estimate at eight and relax the seven bound to $D_0N^6Y^{19/2}$ up to $\mathcal E$. Here $N<Y$ eventually. The dimension times $N^6$ cost is $O(\tau^{-28/3})$ in the linked angular estimate. The first two savings agree at
$$
 (1-u)y+4t/3=1-(6+u)y-58t/9=1/7+2t/9-uy.
$$
The others are $3/2-19y/2-31t/3$ and $2-10y-58t/9$.

For $1/25\le t\le\alpha=.18530+.133u$ put
$$
 r=\min(t,.16665),\qquad y=(1-6r)/7.
$$
Use the [strip majorant](https://github.com/isogeny-labs/crypto/blob/89df5f36dde68c901e4eec0f2d4a162281f2a31e/research/quartic_strips_20261212/ANGLES.md) at **$p^{-r}$**. It still dominates the smaller set $W\le p^{-t}$ and costs $O(p^{-2r})$ in mean and $O(p^{4r})$ in dimension. The mass divisor still uses $p^{-t}$. This permits freezing the angular bandwidth while further decreasing the mass. Here $y\ge1/70000$ and both cellular estimates are independent of $N$. The savings are
$$
 (1-u)y+2r-t=1-(6+u)y-4r-t,\qquad
 3/2-10y-4r-t .
$$
For $W\le p^{-\alpha}$ use [the weighted box](BOX.md) on polynomials directly. Its saving is $S=(8/9)\alpha(1+u/2)-u$.

## Hits and interval checks

Eventually $P\le p^{1/1000}$. At the actual least hit a failure supplies at least $V/2$ hyperelliptic vertices with hyperelliptic image. Use the same [incidence bounds](https://github.com/isogeny-labs/crypto/blob/6968d7fb8383aef2556cd94d3de712014b86c716/research/quartic_sublevels_20261212/COUNT.md), enlarging only the upper sums after choosing this hit. For $W>p^{-\alpha}$ the ambient power is at most $1+\alpha+.007$. For smaller $W$ keep $e=.862$ and $f=.84$.

* At $W\le p^{-e}$ use the strict-triple powers $3-4e/3$, $5/2-277e/250$, $2-e/2$, $3/2$.
* Above $p^{-f}$ unrestricted incidence costs power $1+f+.007$. In the intervening range off the two endpoint clusters use $3-29f/20+(21/40)(3/50)$ and the same three rounding powers at $f$.
* In the clusters use the sign-invariant endpoint condition at $p^{-3/50}$ and $\lfloor p^{1/50}\rfloor$ moves. The powers are $1+e+.007-.02$, $1/2+e+.013$, $e+.025$.

For clarity the following comparisons certify the continuum of parameters with [the rational ledger](ledger.rs). For $0\le u\le1/40$ use
$$
 B\le .147958-.1333u,\qquad \beta\le.147958+.0148u.
$$
These follow from $B=b-Du/(1-u/h_0)$, $\beta=b+bu/(h_0-u)$ and the [enclosure of $z$](https://github.com/isogeny-labs/crypto/blob/6968d7fb8383aef2556cd94d3de712014b86c716/research/quartic_sublevels_20261212/endpoint.txt). In the near weight-eight term use the upper affine bound for $\beta$ and replace it in $u\beta$ by its maximum times $u$. This gives a lower bound affine in each variable separately, as are the other strict comparisons on the indicated rectangles. In the capped region the minimum over $t$ occurs at $\alpha$ since $r$ is fixed. There the comparison is affine in $u$. The box difference $S-(.147958-.1333u)$ is decreasing since its derivative is negative at $1/40$ and increasing. The endpoint checks give strict gaps over $0.000056$ for the inactive costs. At $g=40$ the box saves $.1447625$ against $B=.14461559\ldots$. At $g=39$ this same schedule falls short. This is a limitation of the estimates used here.

All changes of constants and logarithms are absorbed in $\mathcal E$, giving the [two uniform bounds](README.md). ∎
