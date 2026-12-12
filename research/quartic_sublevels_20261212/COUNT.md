# Balancing the two counts at the endpoint

We use the reductions of [#7993](https://github.com/isogeny-labs/crypto/blob/dd63ce69bcdc022835e572c19729417c69846596/research/quartic_contact_20261212/COUNT.md) with the [new absolute dimensions](RETURNS.md). Write $H=\log p$, and let $\sqrt p\,x_i$ be the three roots of the real cubic in [the test](README.md). Put
$$
 W=\prod_{i<j}|x_i-x_j|\prod_i\sqrt{4-x_i^2},\quad
 b=\frac{3/2}{11-z},\quad \kappa=\frac{1+\sigma_*/2}{11-z}.
$$
All constants in the heat estimate are now fixed. No parameter tends to its endpoint as $p$ grows. [pcc:unverified]

## Near shells and unrestricted misses

Let $\tau$ be the upper end of a halving shell for $W$, using one for the entire upper range. For $0\le t=-\log\tau/H\le47/2000$ take
$$
 Y=p^b H^\kappa\tau^{333/250},\qquad y=b-333t/250.
$$
The fifteen-prime band fits both lists since $0.0675 b<1/100$, and $y$ stays positive so $\log Y\asymp H$. Fourteen prime exponents within $1/20000$ of $1/15$ leave a completing exponent within $0.0007+O(1/\log Y)$ of $1/15$, inside $[0.064,0.0675]$.

Take the [fifteen-prime square](https://github.com/isogeny-labs/crypto/blob/e619d192e8e219d1f158313213f864afed27ca1b/research/quartic_eight_20261212/SIEVE.md). At a prime $q$ write $X_q$ for the number of stable lines and use $1-X_q$ as centered singleton. On a miss with separable sextic, a prime in this band with $X_q>0$ divides the nonzero sextic discriminant, by symplectic pairing. Only boundedly many do, since the discriminant is $O(p^{15})$. Thus the sum of squares indexed by retained subsets dominates a positive constant by Cauchy, expanding $1=(1-X_q)+X_q$. For unequal members the independent coset mean vanishes by a centered singleton. The local expectations of $X_q,X_q^2$ are one and three, so the mean of the normalized square is $5^{15}$ divided by the number of members, of order $H/Y$.

Use the [angular majorant](https://github.com/isogeny-labs/crypto/blob/3c88c0301311117b0377e8a6aa12b8217edcdb55/research/quartic_extreme_20261212/ANGLES.md) for $W\le\tau$ and the constant one at the top, including $W>1$. Its mean is $O(\tau^{7/3})$. The absolute coefficient costs weighted by dimension and by dimension times $N^3$ are $O(\tau^{-49/9})$ and $O(\tau^{-22/3})$ respectively as in [#7993](https://github.com/isogeny-labs/crypto/blob/dd63ce69bcdc022835e572c19729417c69846596/research/quartic_contact_20261212/COUNT.md), with $N\ll\tau^{-7/9}<Y$ eventually. Apply the [normalized trace reduction](https://github.com/isogeny-labs/crypto/blob/a262efd06179f52255c2a9f05816fde7ca60e1f0/research/quartic_endpoint_20261212/COUNT.md) with this exact mean and the new dimension bounds in the errors. The total absolute coefficients per product pair are bounded, and the estimates allow all deletions. Density on the finite kernel gives the independent main term. The ordering twists have the same dimensions and weights after finite extension. Summing over those twists and allowing the two constant twists covers the ground-field curve classes.

This gives the curve estimate
$$
 \ll p^5 H\tau^{7/3}/Y+
 p^4 H\tau^{-22/3}Y^{28/5}+
 p^{7/2} H^{-\sigma_*/2}\tau^{-22/3}Y^{10-z}+
 p^3 \tau^{-49/9}Y^{10}.
$$
At $\tau=1$ the powers saved from five are $b,1-28b/5,3/2-(10-z)b,2-10b$. The first and third coincide, and their log exponents agree because
$$
 (11-z)b=3/2,\qquad (10-z)\kappa-\sigma_*/2=1-\kappa.
$$
The other savings strictly exceed $b$. This gives the unrestricted missed-curve bound without mass division.

## Conversion to classes

Use the [effective mass input](https://github.com/isogeny-labs/crypto/blob/749e80298a3b70a5a5404e7edaaa1eeddbc6b4df/research/quartic_torelli_20261212/INPUTS.md) outside $O(p^{3/2}+p^{1/10})$ exceptional polynomials. There $L\gg p^3W/(\log H)^3$. Failure supplies at least $L/2$ hyperelliptic classes with that polynomial, and distinct selected representatives have disjoint sources. Dividing on each shell gives the following savings from two with a common cost $(\log H)^3$.

| Source | Power saved | Exponent of $H$ |
|---|---|---|
| Mean | $b+t/750$ | $1-\kappa$ |
| Eight | $1-28y/5-25t/3$ | $1+28\kappa/5$ |
| Seven | $3/2-(10-z)y-25t/3$ | $(10-z)\kappa-\sigma_*/2$ |
| Lower | $2-10y-58t/9$ | $10\kappa$ |

The two active savings equal $b$ at zero. Their slopes are $1/750$ and greater than three, so both sums are geometric. Eight and lower have strict margins at both ends. These estimates cover failures without a hit in this range.

## Remaining contributions

Here the power $b$ is unchanged. We give the cutoff checks to specify which versions of the inherited inputs suffice. Write $a=0.16656$.

* Above $p^{-a}$ in $W$, all failures with a listed hit can be charged at their least hit. The [ambient incidence estimate](https://github.com/isogeny-labs/crypto/blob/393ffd52be872b8430b682c1fa319bbc8f45e33c/research/quartic_rotations_20261212/DEGREE.md) costs $O(q^6p^4)$ per prime, giving power at most $1+a+7/22<2-b$ up to logs.
* For misses on $47/2000\le t\le1/25$ the [angular sieve](https://github.com/isogeny-labs/crypto/blob/3c88c0301311117b0377e8a6aa12b8217edcdb55/research/quartic_extreme_20261212/ANGLES.md) saves $1/7+2t/9\ge1/7+47/9000>b$. On $1/25\le t\le a$ take $Y=p^y$ with $y=0.142-0.85t$. Then $0.000424\le y\le0.108$. Use the [fourteen-prime trace estimate](https://github.com/isogeny-labs/crypto/blob/e43341e71aec564b72ae77dd3e2da22efe3b4478/research/quartic_middle_20261212/TRACE.md) before optimization and the [strip majorant](https://github.com/isogeny-labs/crypto/blob/89df5f36dde68c901e4eec0f2d4a162281f2a31e/research/quartic_strips_20261212/ANGLES.md). The band $[0.069,0.073]$ fits both lists. Thirteen exponents within $0.0001$ of $1/14$ leave the completing exponent within $0.0013+O(1/\log Y)$ of $1/14$. The curve costs $p^5H\tau^2/Y$, $p^4H\tau^{-4}Y^6$, $p^{7/2}\tau^{-4}Y^{10}$ yield savings $y+t$, $1-6y-5t$, $3/2-10y-5t$. Their minimum is $0.148>b$.
* Below $T=p^{-a}$ count those without a hit through $p^{1/1000}$, even if they hit later. The [short box argument](https://github.com/isogeny-labs/crypto/blob/89df5f36dde68c901e4eec0f2d4a162281f2a31e/research/quartic_strips_20261212/BOX.md) with [#7993's widths](https://github.com/isogeny-labs/crypto/blob/dd63ce69bcdc022835e572c19729417c69846596/research/quartic_contact_20261212/COUNT.md) gives $O(p^2 T^{8/9}H^5)$. Indeed for $s=T^2$ the exponents in $\sqrt p\,s$, $p s^3$, $pT^4$ are $0.16688,0.00064,0.33376$. These cover the rounding bounds in both branches and keep the modulus scale above $p^{1/3}$. The 2,001-prime completion has maximum exponent $2/2001<1/1000$. The saving $8a/9$ strictly exceeds $b$.
* Put $e=0.862$. At $W\le p^{-e}$ use [the strict-triple bound](https://github.com/isogeny-labs/crypto/blob/ff4e4027fc29a687998943ec7eab71839613d490/research/quartic_angular_20261212/SMALL.md). Its four powers $3-4e/3$, $5/2-277e/250$, $2-e/2$, $3/2$ are below $2-b$. For the remaining short hits above $p^{-0.84}$ unrestricted incidence costs power $1+0.84+0.007$. Between those thresholds use the [noncluster calculation](https://github.com/isogeny-labs/crypto/blob/3c88c0301311117b0377e8a6aa12b8217edcdb55/research/quartic_extreme_20261212/COUNT.md) and [localized incidence](https://github.com/isogeny-labs/crypto/blob/3c88c0301311117b0377e8a6aa12b8217edcdb55/research/quartic_extreme_20261212/INCIDENCE.md) as in [#7993](https://github.com/isogeny-labs/crypto/blob/dd63ce69bcdc022835e572c19729417c69846596/research/quartic_contact_20261212/COUNT.md). Outside the two endpoint clusters the volume power is $3-(29/20)(21/25)+(21/40)(3/50)$, with the three rounding terms at $0.84$ still admissible. Inside the clusters take the sign-invariant condition and $\lfloor p^{1/50}\rfloor$ moves. After mass division the powers are $1+e+0.007-0.02$, $1/2+e+0.013$, $e+0.025$.

These costs all have strict power gaps, so their fixed log factors and clipped shell sums fit the stated class bound. The short cutoff is only for charging failures. The two certification lists and the test are unchanged. ∎
