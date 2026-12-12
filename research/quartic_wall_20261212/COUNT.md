# From the averaged dimensions to the two lists

Write $H=\log p$, $W=\prod_{i<j}|x_i-x_j|\prod_i\sqrt{4-x_i^2}$ for $\sqrt p\,x_i$ the roots of the real cubic $h$ in [README.md](README.md). Set
$$
 \alpha=1665/10000,\qquad v=2.6088,\qquad t=-\log\tau/H .
$$
We update [#7989](https://github.com/isogeny-labs/crypto/blob/89df5f36dde68c901e4eec0f2d4a162281f2a31e/research/quartic_strips_20261212/COUNT.md) with the new [averaged dimensions](RETURNS.md) at $\eta=0.400$ and the same $\delta$. We follow [the class reduction of #7972](https://github.com/isogeny-labs/crypto/blob/2d9abb2c1ed1486553eeac17e6487b3fc78fdecf/research/quartic_average_20261212/COUNT.md), recording the dependence on the new power. [pcc:unverified]

## The near shells

On $0\le t\le23/1000$ use the [fifteen-prime square](https://github.com/isogeny-labs/crypto/blob/e619d192e8e219d1f158313213f864afed27ca1b/research/quartic_eight_20261212/SIEVE.md) with
$$
 Y=p^b H^\kappa\tau^{333/250},\qquad y=b-333t/250 .
$$
Since $0.0676b<1/100$ and $y$ is uniformly positive, all primes in the band of powers $[0.064,0.0676]$ of $Y$ fit both lists and $\log Y\asymp H$. The former upper endpoint fails since $0.0678b>1/100$. Fourteen initial exponents within $1/20000$ of $1/15$ leave the completing exponent within $0.0007+O(1/\log Y)$ of $1/15$, inside this band. The [revised divisor estimates](https://github.com/isogeny-labs/crypto/blob/30614b62f84006168ec268248b59fb2528650dcb/research/quartic_stress_20261212/RETURNS.md) preserve all moments used here. The square dominates a positive constant on misses with separable sextic. The only band primes admitting stable lines on a miss divide the nonzero sextic discriminant and hence there are boundedly many. The independent coset mean is $5^{15}$ divided by the number of products, of order $H/Y$ for the mean, by centering on unequal members and the moments one and three on each common prime.

Use [the angular majorant](https://github.com/isogeny-labs/crypto/blob/3c88c0301311117b0377e8a6aa12b8217edcdb55/research/quartic_extreme_20261212/ANGLES.md) of $W\le\tau$ or the constant one at $\tau=1$. The mean costs $O(\tau^{7/3})$ and the character sums weighted by dimension and by dimension times $N^3$ respectively cost $O(\tau^{-49/9})$ and $O(\tau^{-22/3})$. The latter comes from the maximum of the strip and core exponents $7,22/3$. Here $N\ll\tau^{-7/9}$ is below $Y$ even at the lower end of the mass range.

Take the exact mean using [the normalized trace reduction](https://github.com/isogeny-labs/crypto/blob/a262efd06179f52255c2a9f05816fde7ca60e1f0/research/quartic_endpoint_20261212/COUNT.md) and apply [the new dimension bounds](RETURNS.md) to the errors. The absolute coefficient sum per ordered product pair is bounded and every term is covered by the deletion estimates. Finite monodromy and algebraic density on the finite kernel give the same main term. Ordering twists preserve dimensions and weights after finite extension. All unordered branch configurations are included by summing over these twists and allowing the two constant twists, since the geometric signs are invisible here. The resulting curve bound is
$$
 \ll p^5 H\tau^{7/3}/Y
 +p^4 H\tau^{-22/3}Y^{28/5}
 +p^{7/2} \tau^{-22/3}Y^{10-v\delta}
 +p^3\tau^{-49/9}Y^{10}.
$$
At one take the constant angular majorant, including $W>1$. We return to the unrestricted curve estimate below.

By [the effective mass input](https://github.com/isogeny-labs/crypto/blob/749e80298a3b70a5a5404e7edaaa1eeddbc6b4df/research/quartic_torelli_20261212/INPUTS.md), discard $O(p^{3/2}+p^{1/10})$ polynomials and use $L\gg p^3 W/(\log H)^3$ on the remainder. A failure supplies at least $L/2$ ground-field hyperelliptic classes with the chosen polynomial. Distinct sign representatives have disjoint sources. On each halving shell $\tau/2<W\le\tau$ the resulting savings from $p^2$ for failures without a hit are as follows, apart from the common factor $(\log H)^3$.

| Term | Saving | Power of $H$ |
|---|---|---|
| Mean | $b+t/750$ | $1-\kappa$ |
| Eight | $1-28y/5-25t/3$ | $1+28\kappa/5$ |
| Seven | $3/2-(10-v\delta)y-25t/3$ | $(10-v\delta)\kappa$ |
| Lower | $2-10y-58t/9$ | $10\kappa$ |

The two active terms agree at zero because $(11-v\delta)b=3/2$ and $(11-v\delta)\kappa=1$. Their slopes are $1/750$ and greater than three. At eight the minimum is at $23/1000$ and exceeds $b+0.004007$. The lower contribution has a strict power margin too. These checks use $0.327883509<\delta<0.327883510$ and $0.14786166<b<0.14786167$. Thus the two active terms sum geometrically and all other fixed logs are absorbed. At one include $W>1$ and clip the final shell. The log power balances the two opposite slopes in the choice of $\kappa$ at the power endpoint.

## Intermediate shells

For all listed hits with $W>p^{-\alpha}$ the unrestricted incidence charge has power at most $1+\alpha+7/22<2-b$, up to logs. Indeed a failed test supplies at least $L/2$ incidence sources at its least hit and [the ambient bound](https://github.com/isogeny-labs/crypto/blob/393ffd52be872b8430b682c1fa319bbc8f45e33c/research/quartic_rotations_20261212/DEGREE.md) costs $O(q^6p^4)$ per prime.

For the remaining misses use [the earlier angular sieve](https://github.com/isogeny-labs/crypto/blob/3c88c0301311117b0377e8a6aa12b8217edcdb55/research/quartic_extreme_20261212/ANGLES.md) on $23/1000\le t\le1/25$. After mass division it saves $1/7+2t/9$, at least $1/7+23/4500>b+0.000106$.

On $1/25\le t\le\alpha$ choose $Y=p^y$ with
$$
 y=0.142-0.85t,\qquad 0.000475\le y\le0.108 .
$$
Use [equation (2) and the fourteen-prime square of #7953](https://github.com/isogeny-labs/crypto/blob/e43341e71aec564b72ae77dd3e2da22efe3b4478/research/quartic_middle_20261212/TRACE.md) before its optimized substitution. In particular the optimized range in its equation (1) is unnecessary here.

* The trace input holds uniformly for every central-even character with errors proportional to dimension alone, for up to 28 primes between five and $p^{1/22}$ with multiplicities one or two. This argument needs no comparison of highest weight to $Y$.
* The primes in $[Y^{0.069},Y^{0.073}]$ have uniformly positive exponent in $p$ and maximum exponent at most $0.073(0.108)<1/100$. Thirteen initial exponents within $0.0001$ of $1/14$ leave the last within $0.0013+O(1/\log Y)$ of $1/14$. Thus prime completion, the proper divisor estimates, the first gcd moment and bounded discriminant exceptions apply as $\log Y\asymp H$.
* The squared sieve has mean $5^{14}$ divided by its family size. Its absolute coefficient sum per ordered pair is bounded. For products $m,n$ the two errors have multipliers at most $(mn)^3(m,n)$ and $(mn)^5$. Use the [majorant of #7989](https://github.com/isogeny-labs/crypto/blob/89df5f36dde68c901e4eec0f2d4a162281f2a31e/research/quartic_strips_20261212/ANGLES.md) and take the mean before estimating absolute errors.

This costs
$$
 \ll p^5 H\tau^2/Y +p^4 H\tau^{-4}Y^6 +p^{7/2}\tau^{-4}Y^{10}.
$$
The savings after division by mass are
$$
 y+t=0.142+0.15t,\quad 1-6y-5t=0.148+0.1t,\quad
 1.5-10y-5t=0.08+3.5t .
$$
Their minimum is $0.148$ on this interval. Use clipped halving shells in each range. All fixed log losses here are absorbed.

## Smaller masses

For $W\le T=p^{-\alpha}$ count all strict triples with separable sextic and no hit through $p^{1/1000}$ by [the short box argument of #7989](https://github.com/isogeny-labs/crypto/blob/89df5f36dde68c901e4eec0f2d4a162281f2a31e/research/quartic_strips_20261212/BOX.md) with the following updated widths. Their number is $O(p^2 T^{8/9}H^5)$, including any later hits. This saves $8\alpha/9>b+0.000138$. The old endpoint $0.1659$ is insufficient.

For clarity the proof extends because $\rho=T^2$ satisfies
$
 \sqrt p\,\rho=p^{0.167},\qquad p\rho^3=p^{0.001},\qquad pT^4=p^{0.334}.
$
Thus rounding on the integral mesh is negligible and the box modulus scale $Q\gg pT^4$ still exceeds $p^{1/3}$ eventually. The same 2,001 prime completion has every prime between $p^{1/(6\cdot2001)}$ and $p^{2/2001}$, within the short list. With the gap, span and endpoint scales $g,s,L,R$ of that proof and $d=\min(L,g),e=\min(R,s)$, the ordinary branch uses $de\le gs$ and $p\,dgs/e\gg p\rho^3$. In the two-center branch order $dgs,Rs^2$ as $D_1\le D_2$. The divided difference shear of size comparable to $s\sqrt p$ contributes the middle determinant term $s^2/(D_1D_2)$ in normalized units. The other two terms are bounded by that order since $D_2\le gs^2$. The last width uses $ps^2D_1/D_2\ge pD_1/g\gg p\rho^3$. These strict bounds retain the full determinant window. The four dyadic sums and the $8/9$ power therefore persist.

Keep the all-triples threshold equal to $\beta=0.862$. For $W\le p^{-\beta}$ apply [the strict-triple estimate](https://github.com/isogeny-labs/crypto/blob/ff4e4027fc29a687998943ec7eab71839613d490/research/quartic_angular_20261212/SMALL.md) with powers
$$
 3-4\beta/3,\quad 5/2-277\beta/250,\quad 2-\beta/2,\quad 3/2.
$$
The largest is $1.850666\ldots<2-b$.

The [noncluster calculation](https://github.com/isogeny-labs/crypto/blob/3c88c0301311117b0377e8a6aa12b8217edcdb55/research/quartic_extreme_20261212/COUNT.md) and [localized incidence](https://github.com/isogeny-labs/crypto/blob/3c88c0301311117b0377e8a6aa12b8217edcdb55/research/quartic_extreme_20261212/INCIDENCE.md) now cover all remaining short hits.

* Above $p^{-0.84}$ unrestricted incidence costs power $1+0.84+0.007=1.847$.
* Below that threshold, if neither endpoint has all three roots within $p^{-3/50}$, the noncluster volume costs power $3-(29/20)(21/25)+(21/40)(3/50)=1.8135$. This uses only the upper threshold. The three rounding terms above at $0.84$ are smaller.
* In the endpoint clusters use the sign-invariant endpoint condition and $k=\lfloor p^{1/50}\rfloor$. Divide by the mass lower bound at $p^{-\beta}$ and sum through the short cutoff. The resulting powers are
$$
 1+\beta+0.007-0.02=1.849,\quad
 1/2+\beta+0.013=1.375,\quad
 \beta+0.025=0.887 .
$$

All these powers are strictly below $2-b$. The short list is used only to charge failures, and is an initial segment of both original lists. This proves the proposed class estimate.

## Unrestricted missed curves

Take the constant angular function and $Y=p^b H^\kappa$ in the near calculation. The four savings from $p^5$ are $b$, $1-5.6b$, $3/2-(10-v\delta)b$ and $2-10b$. The first and third coincide including the log power $1-\kappa$. The other two have strict margins. This gives the same exponent for missed curves without mass division.

## Independent smaller trial

Use the shorter arguments of [RETURNS.md](RETURNS.md) with $v=2.57,\eta=0.350$, first join $0.022$ and $\alpha=0.1663$. Redefine $b,\kappa$ with this $v$. The eight coefficient becomes $5.65$ in both power and log terms. The same calculations give $0.14767646<b<0.14767647$, and the eight, bridge and short savings exceed $b$ by more than $0.000185,0.000069,0.000145$ respectively. The mesh inequalities strengthen, and both completions and the remaining incidence tests still hold. ∎
