# Recovering the endpoint and balancing the square

Put
$$
 a=1+2\sqrt5,\quad c=2+1/\sqrt2,\quad
 \delta=\frac{\sqrt2}{a},\qquad
 b=\frac{3/2}{11-2\delta},\quad \kappa=\frac{1-2\delta}{11-2\delta}.
$$
In particular $2c<a$, $1/4<\delta<1/2$, and $1/7<b<0.14309$. This calculation uses only finite coefficients. [pcc:unverified]

## Endpoint in the preceding weight

We use [#7957's return inequality](https://github.com/isogeny-labs/crypto/blob/12518584035422c982cd13371a59e8ba2e3a9382/research/quartic_siegel_20261212/RETURNS.md) before choosing radius. For a label set of size $d$ on radical $M$ the harmonic cost divided by $d$ is
$$
 \ll e^{-R/\sqrt2}\left(1+(1+R+\log(2M))^4
 \left[M^{-2}e^{aR}+M^{-1}e^{cR}\right]\right).
$$
The squared level denominator is essential. The original range display in #7957 omitted the factor two in $2/(\sqrt2 a)$, corrected at [12518584](https://github.com/isogeny-labs/crypto/blob/12518584035422c982cd13371a59e8ba2e3a9382/research/quartic_siegel_20261212/RETURNS.md). The choice for $1/4$ was already justified directly.

Take $R=(2\log M-4\log\log M)/a$ for large $M$ and absorb bounded $M$ by the cellular estimate. The first term multiplying the fourth power cancels that power up to constants. The second has a strict power gap since $2c<a$. Thus [the reduction in #7957](https://github.com/isogeny-labs/crypto/blob/12518584035422c982cd13371a59e8ba2e3a9382/research/quartic_siegel_20261212/REDUCTION.md), with its $O(d/M)$ boundary terms, gives the normalized weight-seven cost
$$
 O\big(d M^{-\delta}(\log(2M))^{2\delta}\big).
$$
The leading radius coefficient cannot be increased to improve the power in this particular two-term majorization. Past $2/a$ the first exponential return term grows faster than the local decay.

## The finite trace

On a marked ordering twist of $M_{0,8}$ write $X_q$ for the number of Frobenius-stable lines in the six-dimensional $q$-torsion. For $Z=\prod X_q^{e_q}$ use the notation of [WEIGHT.md](WEIGHT.md),
$$
 M=SP,\qquad B=S^3P^7,\quad A=S^5P^{10}\asymp d .
$$
Then
$$
 \sum_x Z(x)=p^5\nu(Z)+O\left(
 p^4 B M^{-1/10}+p^{7/2}A M^{-\delta}(\log(2M))^{2\delta}
 +p^3 A\right).
 \tag{1}
$$
Indeed the [finite trace proof of #7957](https://github.com/isogeny-labs/crypto/blob/12518584035422c982cd13371a59e8ba2e3a9382/research/quartic_siegel_20261212/SIEVE.md) gives the main term from the product of uniform multiplier-$p$ cosets, with arbitrary overlaps and at most thirty distinct primes. In ordinary degrees one and two the weight-two terms now use [WEIGHT.md](WEIGHT.md). Degree one is pure of weight two, and weight three in degrees two and three uses the preceding endpoint. After compact duality the remaining weights are at most six, charged by the fixed cellular bound. Ordering twists split after a finite extension, preserving the weights and dimensions. Twice the sum over the ordering twists suffices for nonnegative sign-invariant statistics, including nonsplit configurations and both quadratic twists.

## Fifteen-prime products

Let $H=\log p$, $Y=p^b H^\kappa$. Take the squarefree products $m\in[Y/2,Y]$ of fifteen primes of exponents in $Y$ between $0.064$ and $0.069$. Both original lists contain this band for large $p$, since $0.069b<1/100$ with strict slack. The [same product count](https://github.com/isogeny-labs/crypto/blob/12518584035422c982cd13371a59e8ba2e3a9382/research/quartic_siegel_20261212/SIEVE.md) gives $J\asymp Y/H$ products. The first fourteen exponents can be chosen within $1/10000$ of $1/15$, leaving a dyadic completion in the band. Bounded reciprocal sums and the prime theorem give $O(J/d_0)$ multiples for any proper divisor $d_0$ of a member. The reciprocals of possible proper divisors have bounded sum by expanding powers of the reciprocal band sum.

For $h=(m,n)$ this bounds the off-diagonal sum of $h$ by $O(J^2)$ via the divisor identity for the gcd. The diagonal alone costs $\asymp JY$. Consequently
$$
 \operatorname{avg} h^{11/10}\ll Y^{1/10} H,\qquad
 \operatorname{avg} h^\delta\ll 1.
$$
For the latter use the off-diagonal first moment and $Y^\delta/J\ll1$.

Use $s_q=1-X_q$ and extend $s$ and $X$ multiplicatively to prime sets. The square
$$
 J^{-2}\sum_I X_I^2\left(\sum_{m\supset I\ \text{or }m=I}s_{m\setminus I}\right)^2
$$
ranges over all subsets of members, including the empty set. On a miss with separable integral sextic only boundedly many band primes admit an eigenline. Indeed such a prime divides the nonzero discriminant of size $O(p^{15})$ by the alternating pairing on generalized eigenspaces and the definition of a hit. Only boundedly many indices $I$ can then contribute. The sum before squaring, with one copy of $X_I$, is $J$ by $s_q+X_q=1$, so the square dominates a positive constant by Cauchy. Its coset mean is $5^{15}/J$ by the line and line-pair expectations one and three. Unequal members leave a centered singleton.

For a pair $m,n$ every monomial costs at most the full multiplicities, since each primewise cost increases and the coefficients have bounded total absolute sum. The full radical is $mn/h$. Thus the weight-eight and seven costs before the latter logarithm are at most
$$
 (mn)^{29/10}h^{11/10},\qquad (mn)^{5-\delta}h^\delta .
$$
The first formula gives $q^{69/10}$ for a repeated prime. Treating the radical as $mn$ would give a false extra saving. Applying (1) gives the missed-curve bound
$$
 \ll p^5 H/Y+p^4 Y^{59/10}H
 +p^{7/2}Y^{10-2\delta} H^{2\delta}
 +p^3 Y^{10}.
$$
The four power savings are $b,1-59b/10,3/2-(10-2\delta)b,2-10b$. The second and fourth strictly exceed $b$. The first and third coincide, with common logarithmic exponent
$$
 1-\kappa=(10-2\delta)\kappa+2\delta=\frac{10}{11-2\delta}.
$$
This proves the claimed estimate. At a larger power of $Y$ the third saving would be smaller than the first. This is an upper limit for this termwise calculation, with no lower bound asserted for the actual exceptional population.

## What still limits the sign-orbit count

The [angular calculation of #7961](https://github.com/isogeny-labs/crypto/blob/ff4e4027fc29a687998943ec7eab71839613d490/research/quartic_angular_20261212/SIEVE.md) remains available. The present improvement is for finite coefficients only. At $W=p^{-t}$ it can be used above a split with saving $b-t$ after division by mass, while the earlier near angular calculation gives $1/7+t/10$ on each shell. Their crossing is at $t=10(b-1/7)/11$. Hence even this combination gives a strict improvement on the large-mass range, up to logarithms, of $(b-1/7)/11$. The farther interval there has greater slack. This alone does not improve the global class theorem.

Indeed, to obtain a class saving $g$ by discarding all $W\le p^{-\beta}$ with [the critical volume estimate](https://github.com/isogeny-labs/crypto/blob/ff4e4027fc29a687998943ec7eab71839613d490/research/quartic_angular_20261212/SMALL.md) requires $4\beta/3\ge1+g$. Charging incidence directly above that boundary through $p^\eta$ with its current mass and incidence bounds requires $\beta+7\eta\le1-g$. Even at $\eta=0$ the two inequalities imply $7g\le1$. The variable short list reaches equality. A strict gain needs a different treatment there, for example information on incidence **within** small-mass regions, or a different partition of the failures. This calculation concerns the given estimates only.
