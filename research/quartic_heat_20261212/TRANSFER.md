# Transfer to the balanced genus-three estimates

Write $\beta=c/C=a\sigma$, with $0<\beta<\sigma_*$ fixed. We give a separate transfer argument using the inputs of [#7993](https://github.com/isogeny-labs/crypto/blob/dd63ce69bcdc022835e572c19729417c69846596/research/quartic_contact_20261212/RETURNS.md). The gain depends on which matrices have exactly one nonzero disk coordinate. [pcc:unverified]

## Weight seven

Now $Y$ is the sieve scale and $l=\log Y$. Use the same ordered independent fifteen-prime products in $[Y/2,Y]$ in the band $[Y^{0.064},Y^{0.0675}]$. Write $h$ for their gcd. Use $U=1$ for $h=1$ and dyadic $U\le h<2U$ otherwise, retaining the actual probabilities. As in [the average argument](https://github.com/isogeny-labs/crypto/blob/2d9abb2c1ed1486553eeac17e6487b3fc78fdecf/research/quartic_average_20261212/AVERAGE.md), the proper divisor probability is $O(1/d)$ by completing on a free prime and the full diagonal costs probability $O(l/Y)$. Consequently $\mathbf E h^\theta\ll1$ for fixed $0<\theta<1$ by summing $d^{\theta-2}$ off the diagonal.

Write $D_0$ for angular dimension and $N\le Y$ for one plus partition size. By [FIELD.md](FIELD.md) and the [integrated displacement argument](https://github.com/isogeny-labs/crypto/blob/3a7bc8bdd821d6f40e7da61822ad445d37a32fc9/research/quartic_flux_20261212/RETURNS.md) the interior cost is bounded by a constant times
$$
 D_0 N^3 e^{-T/C}
$$
times the integrated fixed label count at displacement at most $2T$, including the identity. Indeed for any two lifts in the radius $T$ ball the relative deck transformation displaces the center by at most $2T$ by invariance and the triangle inequality. This is the multiplicity bound used after integrating the pointwise estimate. Evaluation uses a fixed small ball. The common cusp truncation in [the average argument](https://github.com/isogeny-labs/crypto/blob/2d9abb2c1ed1486553eeac17e6487b3fc78fdecf/research/quartic_average_20261212/AVERAGE.md) uses polynomial heights and $N\le Y$ and is independent of the shape of the evaluation balls. Comparability to Riemannian distance gives the required polynomial heights for $T\asymp l$. No dilation property of the new metric is required.

Take $\lambda=5/4$ and
$$
 T=vl-\lambda\log U+\tfrac c2\log l,\qquad
 e^{-T/C}=Y^{-z}l^{-\beta/2} U^{\lambda/C}.
$$
Uniformly $T\asymp l$ since $v>\lambda$. After removing the common factor $D_0 N^3 Y^{-z} l^{-\beta/2}$ we need $O(Y^{10})$, including the range weight $U^{\lambda/C}$. Identity fits by the fractional moment since $\lambda/C<1$. Minus identity costs $O(Y^6)$ before the range weight.

**The critical line.** Any symplectic matrix with rational rank one of $\gamma-I$ becomes a transvection also after real symplectic conjugation. Indeed if the difference is $u f$ with $f$ linear, symplecticity forces $f$ proportional to pairing with $u$. In an orthonormal symplectic frame starting with $u/|u|$ and its complex partner this is a shear on that plane and identity on its orthogonal complement. Its displacement has coordinates $(X,0)$. Thus at radius $2T$,
$$
 vX+c\log(1+X)\le2T+O(1),\qquad
 \|\gamma_{\rm conj}\|=e^{X/2}\ll e^{T/v}T^{-c/(2v)}
 \ll Y U^{-\lambda/v}=:E_1.
$$
For the inversion use $X\ge T/v$ or absorb the logarithm by the exponential slack for smaller $X$. The half in the radius shift is forced by the doubled displacement in this argument.

Let $a_1,b_1$ be the products of identity primes in the two members and $d=[a_1,b_1]$ their least common multiple. The full six-space line label cost is $\ll Y^8 a_1 b_1$, with boundedly many subset choices even with deletions, as in [#7993](https://github.com/isogeny-labs/crypto/blob/dd63ce69bcdc022835e572c19729417c69846596/research/quartic_contact_20261212/RETURNS.md). In the [line unfolding](https://github.com/isogeny-labs/crypto/blob/12518584035422c982cd13371a59e8ba2e3a9382/research/quartic_siegel_20261212/UNIPOTENT.md) the absolute shear parameter $|j|e^{-2s}$ is bounded by the matrix norm. Up to fixed constants the resulting integral is bounded by
$$
 \sum_{0\ne j\in d\mathbf Z}\int_{|j|e^{-2s}\le E_1} e^{-4s}\,ds
 =\frac{E_1^2}{4d^2}\sum_{k\ne0}k^{-2}.
$$
Since $a_1 b_1\le d^2$ the weighted cost is $O(Y^{10}U^{\lambda(1/C-2/v)})$. The exponent is negative, so summing over ranges costs no logarithm.

**All other terms.** For the remaining ranks enlarge to the old ball $F_0\le2T$, by [HEAT.md](HEAT.md). In [#7993's rank estimates](https://github.com/isogeny-labs/crypto/blob/dd63ce69bcdc022835e572c19729417c69846596/research/quartic_contact_20261212/RETURNS.md) replacing $vl-\lambda\log U$ by $T$ therefore costs at most fixed powers of $l$. Explicitly $E=e^{T/v}$ and $J=e^{100T/151}$ grow by $l^{c/(2v)}$ and $l^{50c/151}$ respectively. Use the original ball for the periodized subgroup count as well. Here is the power audit after extraction, suppressing fixed log powers.

| Contributions | Upper powers of $Y$ at $U=1$ |
|---|---|
| Moving plane | $6+7v/5$ |
| Unipotent plane and flag | $6+(2+1/\sqrt2)v/2.1$ and $6+(\sqrt5+1/10)v/2.1$ |
| Higher nonunipotent | $4.270+2v$, $5+2v-0.384$, $5+1.7v+0.405$ |

Each is strictly below ten. In the first row $E^{7/2}$ even gives $6+7/2$. For the plane and flag the exponential rates exceed $1/C$. In the last row the residual $U$ exponents are at most $2+\lambda/C-\lambda\min(2,1.7+1/v)<0$. The higher-rank margins exceed $0.125$. The other weight-seven terms $O(D_0Y^8l)$ fit strictly. This proves the proposed averaged absolute bound
$$
 O(D_0 N^3 Y^{10-z} l^{-\beta/2}).
$$
At eight keep the entire previous proof with the old metric and radius $0.400Cl$, giving $O(D_0 N^3 Y^{28/5}l)$. Lower weights retain $O(D_0 Y^{10})$.

## Rebalancing

Use [the class and angular reduction of #7993](https://github.com/isogeny-labs/crypto/blob/dd63ce69bcdc022835e572c19729417c69846596/research/quartic_contact_20261212/COUNT.md), including its effective mass estimate and all incidence and small-mass inputs. Write $H=\log p$, let $\tau$ be the halving shell scale of its discriminant weight $W$, and set
$$
 b=\frac{3/2}{11-z},\qquad \kappa=\frac{1+\beta/2}{11-z},\qquad
 Y=p^b H^\kappa \tau^{333/250}.
$$
For $0\le t=-\log\tau/H\le47/2000$ we still have $\log Y\asymp H$ and $0.0675b<1/100$. The fifteen-prime completion, bounded discriminant exceptions, and $N\ll\tau^{-7/9}\le Y$ hold uniformly. The previous curve estimate now reads
$$
 \ll p^5 H\tau^{7/3}/Y+
 p^4 H\tau^{-22/3}Y^{28/5}+
 p^{7/2} H^{-\beta/2}\tau^{-22/3}Y^{10-z}+
 p^3\tau^{-49/9}Y^{10}.
$$
Indeed the new dimension factor applies to every deletion in the square before summing absolute character coefficients. The constant majorant at one includes $W>1$.

Divide by the mass lower bound up to constants $p^3\tau/(\log H)^3$ on each shell, outside the same exceptional set. Writing $y=b-333t/250$, the mean and seven save respectively $b+t/750$ and $3/2-(10-z)y-25t/3$ from $p^2$. Both start at $b$ and have positive slope. Their powers of $H$ agree because
$$
 1-\kappa=(10-z)\kappa-\beta/2.
$$
Thus both sums are geometric. Eight and lower save $1-28y/5-25t/3$ and $2-10y-58t/9$, strictly above $b$. The remaining ranges in [COUNT.md](https://github.com/isogeny-labs/crypto/blob/dd63ce69bcdc022835e572c19729417c69846596/research/quartic_contact_20261212/COUNT.md) are unchanged. The intermediate estimates save at least $1/7+47/9000$ and $0.148$, the short misses save $8(0.16656)/9$, and the extreme triples save at least $4(0.862)/3-1$. All exceed $b$. The hit and localized incidence estimates there have strict slack on both lists as well. This yields the class bound of [README.md](README.md). Taking the constant angular majorant at one without mass division gives the unrestricted missed-curve estimate with the same balanced log power. No change of the leading power in $p$ follows. ∎
