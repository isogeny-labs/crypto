# Large kernels at three primes and signed exceptional ranks

Use $C$ from [FIELD.md](FIELD.md), $\delta=1/C$, $l=\log Y$ with $Y$ now the sieve scale. For either $(v,\eta)=(2.57,0.350)$ or $(2.6088,0.400)$ we propose the following bounds on the ordered-pair average of absolute dimension costs for normalized compact weights seven and eight, respectively,
$$
 O(DN^3Y^{10-v\delta}),\qquad O(DN^3Y^{6-\eta}l).
$$
Here $D$ is angular dimension, $N\le Y$ is one plus partition size and arbitrary deletions are permitted. The first pair also admits a shorter argument. [pcc:unverified]

## Common input

Use the [common truncation](https://github.com/isogeny-labs/crypto/blob/2d9abb2c1ed1486553eeac17e6487b3fc78fdecf/research/quartic_average_20261212/AVERAGE.md) and [#7989's reduction](https://github.com/isogeny-labs/crypto/blob/89df5f36dde68c901e4eec0f2d4a162281f2a31e/research/quartic_strips_20261212/RETURNS.md). The interior cost is at most a constant times $DN^3\exp(-\delta T)$ times the integrated fixed label count at displacement at most $2T$, including the central contributions. Write $\ll_*$ for fixed powers of $l$ allowed **only** with strict slack. The field estimate has no such loss. The chart heights, matrix entries and minors are polynomial in $Y$ for $T\asymp l$. Each specified nonzero entry or minor has boundedly many prime divisors in the band. The remaining costs $O(DY^8l), O(DY^{11/2}l)$ fit and the lower weights use $O(DY^{10})$.

Take independent uniform fifteen-prime products $m,n$ from [COUNT.md](COUNT.md). For $h=(m,n)$ we have $\mathbf E h\ll l$ and $\mathbf E h^\theta\ll1$ for each fixed $0<\theta<1$. Indeed proper divisors have frequency $O(1/d)$ and their reciprocal sum is bounded. On the diagonal use probability $O(l/Y)$. Every prescribed divisor has frequency $O(l/d)$ including whole members.

For a subgroup of index $d$ the integrated count at this displacement is
$$
 I_d(T)\ll_* e^{2T}/d+e^{17T/10}.
$$
Use [the earlier bound](https://github.com/isogeny-labs/crypto/blob/8454e154b4802ee05c5fe3d9c1e4549f131ee6a0/research/quartic_axis_20261212/GEOMETRY.md) by inclusion of balls. The constant projection uses unnormalized Haar measure, and the bump norm is bounded by the full-group local count integrated on the original truncated charts. The error is uniform in the subgroup, with no shifted cusp restriction.

## Seven

Take $U=1$ for $h=1$, otherwise dyadic $U\le h<2U$. Use $T=vl-\lambda\log U$, where $\lambda=5/4$ for the main proof. After extracting $DN^3Y^{-v\delta}$, bound the sum of integrated counts weighted by $U^{\lambda\delta}$ by $O(Y^{10})$, with the original range probabilities. The identity fits by the fractional moment and $-I$ costs $O(Y^6 U^{\lambda\delta})$ per range.

### Lines, planes and flags

At rank one of $A=\gamma-I$ on the four moving coordinates the matrix is unipotent. For each pair let $a,b$ be the products of identity primes in its members, $c=[a,b]$. There are at most $2^{30}$ divisor choices. The fixed cost is $\ll Y^8 ab$ on six-space lines. Keep the principal condition at $c$ and use [the exact line integral](https://github.com/isogeny-labs/crypto/blob/12518584035422c982cd13371a59e8ba2e3a9382/research/quartic_siegel_20261212/UNIPOTENT.md) on the primitive image-line quotient. With $E=\exp(T/v)$ this costs
$$
 \ll\sum_{0\ne j\in c\mathbf Z}\int_{|j|e^{-2s}\le E}e^{-4s}\,ds
 \ll E^2/c^2.
$$
The compact radical and finite-volume Levi introduce no logarithm. Thus $ab\le c^2$ gives $Y^{10}U^{\lambda(\delta-2/v)}$ up to a constant. The geometric sum converges even with no frequency saving. Using the old entry bound here would fail.

For the other low ranks pay the two products of rank-at-most-one primes by divisor frequencies using a nonzero second minor as [in #7989](https://github.com/isogeny-labs/crypto/blob/89df5f36dde68c901e4eec0f2d4a162281f2a31e/research/quartic_strips_20261212/RETURNS.md). Keep $c$ and the remaining factor $ab\le c^2$. The bounds before weighting by $U^{\lambda\delta}$ are

| Case | Bound up to fixed log powers |
|---|---|
| Nonunipotent plane | $Y^6 E^{7/2}\sum_{c\le Y^2}c^{-2}$ |
| Unipotent plane | $Y^6 e^{(2+1/\sqrt2)T/2.1}\sum_{c\le Y^2}c^{-1}$ |
| Regular flag | $Y^6 e^{(\sqrt5+1/10)T/2.1}\sum_{c\le Y^2}c^{-2}$ |

For the [moving plane](https://github.com/isogeny-labs/crypto/blob/3ecc04377271414c1c2aab173479afe96c67e3a9/research/quartic_ranks_20261212/AUDIT.md) the integral level with pairing divisor $d$ remains $cd$ and the moving lattice minimum must be kept when the lower entry vanishes. In [the two unipotent integrals](https://github.com/isogeny-labs/crypto/blob/12518584035422c982cd13371a59e8ba2e3a9382/research/quartic_siegel_20261212/UNIPOTENT.md) the shortest-vector bounds on $s,s+t$ retain a log-sized shape interval in the zero diagonal case, and the two nonzero simple entries permit both period integrations for the flag. All these arguments use only the entry bound or $F\ge2.1|H|$. The worst powers are bounded by $6+7v/5$ and $6+(2+1/\sqrt2)v/2.1$, strictly below ten. All residual powers of $U$ here are negative.

### Common multiple and three exceptional primes

For nonunipotents of rank at least three other than $-I$ use [#7987's exceptional products](https://github.com/isogeny-labs/crypto/blob/3ecc04377271414c1c2aab173479afe96c67e3a9/research/quartic_ranks_20261212/RANKS.md). In $m$ let $z_m$ collect primes where $A$ has rank at most two or $\gamma=-I$ locally, $d_m$ those of rank at most one, and $a_m$ those of rank zero. Put $x_m=d_ma_m$ and similarly for $n$. A third minor and an entry of $\gamma+I$ bound the size of the exceptional set. Extending the moving action by two stationary coordinates gives member cost $\ll Y^2 z_m x_m$ by counting eigenspaces.

Write $w=[x_m,x_n]$. At rank one modulo a prime the moving characteristic polynomial has all roots one, and the difference determinant has at least three prime factors with multiplicity. At rank zero the trace difference is divisible by the prime squared by expanding the determinant-one condition, and the difference determinant by its fourth power. Hence $w\mid\operatorname{tr}A$, $w^2\mid\det A$. At rational rank three the trace difference is nonzero by reciprocity, and at four use the determinant. This gives $w\ll E$ in both cases since $\sqrt J\le E$ with $J=\exp(100T/151)$.

Use $x_m x_n\le wh^2\le4wU^2$ **before** dropping the range condition. The square allows a shared prime at identity in both members. Split as follows at the original matrix.

* If $w$ has at most two prime factors without multiplicity, then $w\le Y^{4(0.0676)}$. Use this bound and then drop the range and pay $z_m z_n$ by independent divisor frequencies. There are boundedly many subsets. The charge is $\ll_* Y^{4+0.2704} U^{2+\lambda\delta}e^{2T}$.
* Otherwise the matrix has rank at most one for $A$ at **three distinct band primes**. Retain this necessary condition on the matrix. Use $w\ll E$, drop the pair restrictions and pay $z_m z_n$ as above. The charge is at most $Y^4 U^{2+\lambda\delta} E$ times the integrated count with this matrix condition, up to fixed logs.

For a product $Q$ of three such primes use primitive vectors modulo $Q$, meaning nonzero at each prime. Integral symplectic transformations are transitive by Chinese remaindering transvections (choose a parameter zero on the other factors). Each stabilizer has index $d_Q=\prod_{q\mid Q}(q^4-1)$. Every qualifying matrix fixes at least $\prod_{q\mid Q}(q^3-1)\gg Q^3$ primitive vectors. Sum over all $d_Q$ stabilizers and divide by this lower bound. The result for this modulus is
$$
 \ll_* Q^{-3}e^{2T}+Qe^{17T/10}.
$$
Summing over **all** such products from $Y^{0.192}$ to $Y^{0.2028}$ gives
$$
 \ll_* Y^{-0.384}e^{2T}+Y^{0.4056}e^{17T/10}.
$$
The first estimate sums the inverse cubes of all integers above the lower endpoint, the second sums integers up to the upper endpoint. The auxiliary moduli depend on neither the chart nor the chosen pair in this final sum.

The three resulting powers at $U=1$ are
$$
 4.2704+2v,\qquad 5+2v-0.384,\qquad 5+1.7v+0.4056 .
$$
Each is below ten. The residual range powers are at most $2+\lambda\delta-\lambda\min(2,1.7+1/v)<0$. This pays all the logarithms.

For $v=2.57$ alone one can instead use $\lambda=1$ and [#7989's single auxiliary prime at rank three](https://github.com/isogeny-labs/crypto/blob/89df5f36dde68c901e4eec0f2d4a162281f2a31e/research/quartic_strips_20261212/RETURNS.md) with the weaker $E\le\exp(2T/5)$ there. At rank four use $\sqrt J$. The powers are $4+93v/40+\delta-13/40$ and $4+(2+50/151)v$, both below ten. This alternative still needs the improved line bound.

## Eight

Take $T=\eta Cl$. For the elliptic quotient with $r$ fixed projected lines, the single and repeated costs are bounded by $2r+1$ and $(2q+1)r^2+6r+2$ by [the orbit enumeration](https://github.com/isogeny-labs/crypto/blob/9cf21a41ef13eab8c5f184fbccc78a5ed8368993/research/quartic_unfold_20261212/AVERAGE.md). For the global signs the full charge is $O(Y^6\mathbf E h)$. For noncentral signed unipotents use [#7989's level sum](https://github.com/isogeny-labs/crypto/blob/89df5f36dde68c901e4eec0f2d4a162281f2a31e/research/quartic_strips_20261212/RETURNS.md). Briefly the cost is $\ll Y^4 h t(mn)t(h)$ for $t$ the product of distinct scalar primes. At a fixed matrix, prescribing $h$ and scalar subsets of the two coprime quotients of products $a,b$ costs $O(l^2/(h^2 ab))$. Hence $\mathbf E[h t(mn)]\ll_*1$ by expanding $t(h)$ over the bounded scalar set and summing reciprocals. Retain $c=t(h)$ with its level indicator. Every scalar sign agrees with the global eigenvalue. The line, plane and flag integral powers of $c$ are $-2,-3,-4$ respectively, so multiplication by $c$ leaves at worst a harmonic sum. This gives $\ll_* Y^4 e^{(2+1/\sqrt2)T/2.1}$, strictly below $Y^6$ for both trials.

For all other matrices both signed differences have rational rank at least two. Indeed rank one would give a signed unipotent. Mark primes where either difference has rank at most one, a bounded set by two nonzero second minors. Write $z_m,z_n$ for these marked products, redefining the previous notation. Off the set every eigenspace has dimension at most two since an eigenvalue other than a sign has a reciprocal of equal multiplicity. Thus $r=O(q)$ there. At a marked nonscalar $r=O(q^2)$ and at scalar $r=O(q^3)$. The cost is now
$$
 \ll Y^2 h z_m z_n t(m)t(n).
$$
Indeed a repeat costs one additional power above the square of each single upper bound. All full upper bounds also cover deletions.

Put $c=t(mn)$. At each scalar prime $q$ of sign $\epsilon$ we have $\operatorname{tr}\gamma\equiv4\epsilon\bmod q^2$. Hence $c^2$ divides the trace-square difference from sixteen. At trace $\pm4$ only the corresponding sign is possible and $c^4$ divides the nonzero signed difference determinant by reciprocity and exclusion of signed unipotents. Consequently $c\ll E$ always.

Pay $h\le Y$ and $t(m)t(n)\le c^2$. At $\eta=0.350$ use $c\ll E$ directly then pay $z_m z_n$ by frequencies. The result is $\ll_*Y^3 e^{2.8T}$, sufficient since $3+2.8(0.350)C<6$.

For the stronger result first preserve the scalar condition at $c$ and its factor $c^2$, then pay $z_m z_n$ for the bounded subset choices at the fixed matrix. For each $c$ there are at most $2^{30}$ sign patterns. Apply [the signed packing argument](https://github.com/isogeny-labs/crypto/blob/89df5f36dde68c901e4eec0f2d4a162281f2a31e/research/quartic_strips_20261212/RETURNS.md) to each pattern. It still applies by ball inclusion. More explicitly $r_0=2.5\log c\le T+O(1)$, the net costs $\ll_* e^{2T-r_0}$ and representatives in one ball have principal differences at the original center moving it by at most $2r_0$. At this smaller displacement the entry bound is at most $c$ and area bound $c^{250/151}$. For large $c$ the principal trace and determinant divisibilities force unipotence. [The separate entry and area bounds](https://github.com/isogeny-labs/crypto/blob/8454e154b4802ee05c5fe3d9c1e4549f131ee6a0/research/quartic_axis_20261212/PACKING.md) give bounded integrated count up to logs, including the line, both plane terms and the regular flag. Bounded $c$ use the ordinary count. Thus we obtain
$$
 \ll_* Y^3 e^{2T}\sum_{c\ll E}c^{2-5/2}
 \ll_* Y^3 e^{2.2T}.
$$
Since $3+2.2(0.400)C<6$, the two global signs alone require the leading log. The evaluation factor gives the asserted estimates. ∎
