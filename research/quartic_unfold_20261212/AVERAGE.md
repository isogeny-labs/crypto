# Removing the principal split and strengthening the pair estimate

Put $l=\log Y$, $C=1+\sqrt{(13+5\sqrt{17})/8}$, $\delta=1/C$ and $v=5357/2500$. For angular dimension $D$ and one plus partition size $N\le Y$, we propose the following bounds for the ordered-pair average of the absolute dimension costs at normalized compact weights seven and eight,
$$
 O(DN^3 Y^{10-v\delta}),\qquad O(DN^3 Y^{29/5}l).
$$
The first exponent uses $v=2.1428>200/97$. All estimates allow arbitrary deletions. [pcc:unverified]

Keep [#7983's setup](https://github.com/isogeny-labs/crypto/blob/8454e154b4802ee05c5fe3d9c1e4549f131ee6a0/research/quartic_axis_20261212/AVERAGE.md) and [distance](https://github.com/isogeny-labs/crypto/blob/8454e154b4802ee05c5fe3d9c1e4549f131ee6a0/research/quartic_axis_20261212/GEOMETRY.md). The independent uniform members $m,n$ are squarefree products of fifteen primes in $[Y^{0.064},Y^{0.0685}]$ with $Y/2\le m,n\le Y$. A prescribed divisor $d$ has frequency $O(1/d)$ if proper and $O(l/d)$ always. For $h=(m,n)$ the [divisor moments](https://github.com/isogeny-labs/crypto/blob/30614b62f84006168ec268248b59fb2528650dcb/research/quartic_stress_20261212/RETURNS.md) give $\mathbf E h\ll l$ and $\mathbf E h^\delta\ll1$. By [the common truncation](https://github.com/isogeny-labs/crypto/blob/2d9abb2c1ed1486553eeac17e6487b3fc78fdecf/research/quartic_average_20261212/AVERAGE.md) the harmonic part costs $O(DN^3e^{-\delta T})$ times the integrated fixed sheet count at $F\le2T$. The chart heights and matrix entries are polynomial in $Y$ for all radii here. We write $\ll_*$ to absorb fixed log powers only on terms with strict power margins.

## Seven

Use $U=1$ for $h=1$ and dyadic ranges $U\le h<2U$ otherwise, retaining the original probabilities. Put $T=vl-\log U$, $E=e^{2T/5}$. After extracting $DN^3Y^{-v\delta}$, allow $Y^{10}$ for the integrated count including $U^\delta$ summed over ranges. Identity fits by the fractional moment. Use rational ranks of $\gamma-I$ on the four-space.

For a prime $q$ with modular rank $r_q$, the fixed count of six-space lines with two stationary coordinates is $O(q^{5-\min(2,r_q)})$ per occurrence. This also dominates deletion. For rank at least two write $a,b$ for the products of identity primes in the two members, $c=[a,b]$, and $d_m,d_n$ for their products of primes of rank at most one. The bound is $\ll Y^6 d_m d_n ab$. A nonzero second minor bounds the number of exceptional band primes by a constant. At each matrix prescribe the two exceptional subsets. Divisor frequencies pay $d_m d_n$ up to two logs. This bounded choice count is used before interchanging the positive level sum with the integral, keeping only $\gamma\in\Gamma(c)$ and $ab\le c^2$.

* For rank-two nonunipotents, [the direct integral](INTEGRAL.md) therefore costs
$$
 \ll_*Y^6 U^\delta E^{7/2}\sum_{c\le Y^2}c^{-2}
 \ll_*Y^{6+7v/5} U^{\delta-7/5}.
$$
This includes $c=1$ and every repeated identity prime. The exponent is below ten. No split in $c$ or auxiliary vector modulus is needed.
* Unipotents of rank one cost $\ll_*Y^8 U^\delta E^2$. Here the fixed count is at most $O(Y^8 ab)$, and we use the line integral $O(E^2/c^2)$ for boundedly many divisor choices per pair. For higher unipotents the [plane and flag estimates](https://github.com/isogeny-labs/crypto/blob/8454e154b4802ee05c5fe3d9c1e4549f131ee6a0/research/quartic_axis_20261212/PACKING.md) at Riemannian parameter $T/2.1$ give
$$
 \ll_* Y^6 U^\delta e^{(2+1/\sqrt2)T/2.1}\sum_{c\le Y^2}c^{-1}.
$$
Both are sufficient since $4v/5<2$ and $(2+1/\sqrt2)v/2.1<4$.
* For nonunipotents of rank at least three other than $-I$, [the higher-rank argument](https://github.com/isogeny-labs/crypto/blob/8454e154b4802ee05c5fe3d9c1e4549f131ee6a0/research/quartic_axis_20261212/AVERAGE.md) bounds the member charge by $O(Y^2 z_m d_m a)$, where $z_m$ collects primes of rank at most two or scalar sign minus. A third minor and an entry of $\gamma+I$ restrict their number. Prescribing them pays $z_m$ up to a log, and $d_ma\ll E$ by divisibility of the trace difference or of the determinant by the square of that product. At fixed matrix and range drop the gcd restriction and apply this separately to both members. Using the [all-return bound](https://github.com/isogeny-labs/crypto/blob/8454e154b4802ee05c5fe3d9c1e4549f131ee6a0/research/quartic_axis_20261212/GEOMETRY.md) at index one gives
$$
 \ll_* Y^4 U^\delta E^2 e^{2T}
 = Y^{4+14v/5} U^{\delta-14/5}
$$
up to the same log powers. The power of $Y$ is $9.99984$. The individual $-I$ costs $O(Y^6)$ before $U^\delta$, which suffices even at $U=Y$.

All noncentral $U$ powers above are negative. Thus the fixed log factors and the dyadic sum are absorbed. The previous constraint $v<200/97$ came from the two sides of the principal split. In this calculation it is the higher-rank estimate that requires $v<15/7$ for strict slack.

## Eight

Use $T=Cl/5$ without a gcd shrink. The [elliptic quotient](https://github.com/isogeny-labs/crypto/blob/e619d192e8e219d1f158313213f864afed27ca1b/research/quartic_eight_20261212/WEIGHT.md) has single and ordered-pair sizes $2f+1$ and $(2q+1)f^2+6f+2$, where $f=|\mathbf P^3(\mathbf F_q)|$. Let $r$ be the number of fixed projected lines in the four-space. A fixed orbit requires each nonzero projection to be fixed projectively. For a pair of such projections the normalized elliptic vectors are both zero, exactly one zero, proportional with specified nonzero ratio, or independent with specified nonzero determinant. This gives $2q+1$ types. One pure plane line leaves three types with the other projected label in each order. Two pure lines have two types. Hence the bounds are
$$
 2r+1,\qquad (2q+1)r^2+6r+2.
$$
A nonscalar has $r=O(q^2)$ by eigenspace dimensions. Thus a repeated prime costs $O(q^5)$ off the two scalar signs, saving **two** powers from $q^7$. This majorizes a single retained occurrence as well.

Write $t(w)$ for the product of distinct primes of $w$ at which the reduction is either scalar. The full cost is bounded by
$$
 (mn)^2 h\, t(m)t(n)=(mn)^2 h\, t(mn)t(h)
$$
up to an absolute constant. For $\gamma\ne\pm I$ the scalar band set is bounded by a nonzero off-diagonal entry or a diagonal difference. For fixed $h$, prescribe the scalar subsets in the two coprime quotients by $h$, with products $a,b$. Their probability together with this gcd is at most $O(l^2/(h^2 ab))$ by divisibility by $ha,hb$. Consequently
$$
 \mathbf E[h\,t(mn)]\ll l^2\sum_{h\le Y}t(h)/h\ll_*1.
$$
Indeed $t(mn)=t(h)ab$ and expanding over divisors of the product of the bounded scalar set pays at most one harmonic sum per divisor.

If neither $\gamma$ nor $-\gamma$ is unipotent, $t(h)\ll E=e^{2T/5}$. When $\operatorname{tr}(\gamma)^2\ne16$, its difference from 16 is divisible by $t(h)^2$ by determinant expansion at each local scalar sign, and is $O(E^2)$. At trace $4\epsilon$ only sign $\epsilon$ occurs at odd scalar primes. Then $\det(\gamma-\epsilon I)$ is nonzero by reciprocity, divisible by $t(h)^4$ and $O(e^{100T/151})$ by [the area estimate](https://github.com/isogeny-labs/crypto/blob/8454e154b4802ee05c5fe3d9c1e4549f131ee6a0/research/quartic_axis_20261212/PACKING.md). Thus the general integrated cost is $\ll_*Y^4 e^{(2+2/5)T}$, strictly below $Y^6$ since $12C/25<2$.

For noncentral signed unipotents simply use $t(h)\le Y$. Multiplication by $-I$ preserves the displacement. The integrated count at level one from [the separate unipotent bounds](https://github.com/isogeny-labs/crypto/blob/2d9abb2c1ed1486553eeac17e6487b3fc78fdecf/research/quartic_average_20261212/PACKING.md) costs $\ll_*e^{(2+1/\sqrt2)T/2.1}$. Hence the contribution is strictly smaller than $Y^6$ since $(2+1/\sqrt2)C/(5\cdot2.1)<1$. The global signs themselves cost $O(Y^6\mathbf E h)=O(Y^6l)$ by the total label sizes. Multiplying by $e^{-\delta T}=Y^{-1/5}$ proves the claim.

The [nonharmonic terms](https://github.com/isogeny-labs/crypto/blob/30614b62f84006168ec268248b59fb2528650dcb/research/quartic_stress_20261212/RETURNS.md) at seven and eight are $O(DY^8l)$ and $O(DY^{11/2}l)$, both within budget. Lower weights still use $O(DY^{10})$. ∎
