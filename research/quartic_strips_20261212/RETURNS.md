# The radius endpoint and local scalar signs

Write $l=\log Y$, $C=1+\sqrt{(13+5\sqrt{17})/8}$, $\delta=1/C$. Use [the invariant distance and evaluation of #7983](https://github.com/isogeny-labs/crypto/blob/8454e154b4802ee05c5fe3d9c1e4549f131ee6a0/research/quartic_axis_20261212/GEOMETRY.md) on the [common truncated charts](https://github.com/isogeny-labs/crypto/blob/2d9abb2c1ed1486553eeac17e6487b3fc78fdecf/research/quartic_average_20261212/AVERAGE.md). For angular dimension $D$, one plus partition size $N\le Y$, $2.2\le v\le 5/2$ and $0<\eta<\delta$, we propose the following bounds for the average absolute dimension costs at normalized compact weights seven and eight respectively,
$$
 O(DN^3Y^{10-v\delta}),\qquad O(DN^3Y^{6-\eta}\log Y).
$$
The constants may depend on the strict gap at eight. The seven estimate includes the endpoint. We restate the relevant steps of [#7987](https://github.com/isogeny-labs/crypto/blob/3ecc04377271414c1c2aab173479afe96c67e3a9/research/quartic_ranks_20261212/RANKS.md) to make the order of averaging explicit. [pcc:unverified]

## Common setup

Take two independent uniform squarefree fifteen-prime products $m,n\in[Y/2,Y]$ in the fixed bands of [COUNT.md](COUNT.md). A prescribed divisor $z$ has frequency $O(l/z)$ and $O(1/z)$ for a proper divisor. For $h=(m,n)$ the moments $\mathbf E h\ll l$ and $\mathbf E h^\delta\ll1$ follow by divisor expansion and separating the diagonal. Use $U=1$ for $h=1$ and dyadic $U\le h<2U$ otherwise. Retain the probabilities of these events.

At seven put $T=vl-\log U$. By [the common charts](https://github.com/isogeny-labs/crypto/blob/2d9abb2c1ed1486553eeac17e6487b3fc78fdecf/research/quartic_average_20261212/AVERAGE.md) and [stress evaluation](https://github.com/isogeny-labs/crypto/blob/8454e154b4802ee05c5fe3d9c1e4549f131ee6a0/research/quartic_axis_20261212/GEOMETRY.md), extract $DN^3Y^{-v\delta}$. It suffices to bound by $O(Y^{10})$ the sum of the average integrated fixed counts for displacements $F\le2T$, weighted by $U^\delta$. Identity fits by the fractional moment. We write $\ll_*$ for estimates allowing fixed powers of $l$ on terms with strict power margins. All local bounds permit deletions.

Put $A=\gamma-I$ on the symplectic four-space. The real conjugate of $\gamma$ and its exterior square have norms bounded by $E=e^{2T/5}$ and $J=e^{100T/151}$. In particular $|\operatorname{tr}A|\ll E$ and $|\det A|\ll J$ by expansion in exterior traces and reciprocity. The charts and the matrices have polynomial height in $Y$, uniformly since $T\asymp l$ in all ranges.

## Arithmetic at ranks three and four

Consider nonunipotents with rational rank of $A$ at least three, except $\gamma=-I$. The latter costs $O(Y^6 U^\delta)$ per range. Call a band prime exceptional if $\operatorname{rank}_q A\le2$ or $\gamma=-I\bmod q$. A nonzero third minor and a nonzero entry of $\gamma+I$ bound the number of exceptional primes at a fixed matrix. For $m$ let $z_m$ be their product within $m$, $d_m$ the product for ranks at most one, and $a_m$ that for rank zero. Put $x_m=d_m a_m$ and likewise for $n$.

The fixed count for $m$ is $\ll Y^2 z_m x_m$. Indeed the two stationary coordinates extend the one-eigenspace by two. Off the exceptional set all eigenspaces have dimension at most three, since any other four-dimensional eigenspace forces scalar action on the moving coordinates. At a prime of rank two or scalar minus the bound costs one extra power, at rank one two, and at rank zero three. On prescribing the exceptional subsets, the factors $z_m z_n$ are canceled up to $O(l^2)$ by the two independent divisor frequencies. This argument is pointwise at each matrix on the common charts. In particular one must first bound $x_m x_n$ **under the original range condition** if using $h<2U$, then drop the range indicator for this frequency estimate. There are boundedly many possible subset choices before integration.

Two divisibilities hold simultaneously,
$$
 x_m\mid\operatorname{tr} A,\qquad x_m^2\mid\det A.
$$
At rank one modulo $q$ the one-eigenspace has dimension three, so the characteristic polynomial has only eigenvalue one by determinant one. The determinant of $A$ is divisible by $q^3$ by rank. At rank zero the trace difference is divisible by $q^2$ by expanding $\det(I+A)=1$, and $\det A$ by $q^4$.


## Using the common divisor with the stabilizer bound

At the same fixed matrix form $w=[x_m,x_n]$. Prime valuations give $w\mid\operatorname{tr} A$ and $w^2\mid\det A$. Before dropping the range indicator use
$$
 x_m x_n=w(x_m,x_n)\le wh^2\le 4wU^2
$$
since $x_m\mid m^2$ and $x_n\mid n^2$. A shared identity prime really can occur twice in the overlap. For rank four $w\ll\sqrt J$ by the nonzero determinant. For rank three, reciprocity and a root one would force unipotence at trace four, hence $w\ll E$ by the nonzero trace difference. After these substitutions the independent divisor frequencies above pay for $z_m z_n$. There is no conditional independence assertion.

For any finite-index subgroup of index $d$ the integrated count at this displacement satisfies
$$
 I_d(T)\ll_* e^{2T}/d+e^{17T/10}.
$$
Use [#7981's periodization](https://github.com/isogeny-labs/crypto/blob/df203d4f4d6e0b00dc7105d3201dcd1ca2880f8c/research/quartic_mixing_20261212/COVERS.md) with [#7983's integrated exponent](https://github.com/isogeny-labs/crypto/blob/8454e154b4802ee05c5fe3d9c1e4549f131ee6a0/research/quartic_axis_20261212/GEOMETRY.md). A mass-one right compact-invariant bump at the original center on the subgroup quotient has constant squared norm $1/(d\,\mathrm{vol}(\Gamma\backslash G))$ in unnormalized Haar measure. The full squared norm is bounded by the full-group displacement-two count. Its integral costs two chart logarithms by root-width packing. Enlarging $F$ by six covers both ends. The nonconstant estimate is uniform over the orthogonal complement of constants by [the rotation argument](https://github.com/isogeny-labs/crypto/blob/df203d4f4d6e0b00dc7105d3201dcd1ca2880f8c/research/quartic_mixing_20261212/MIXING.md), and the density times decay is bounded up to a polynomial by $e^{17F/20}$. No displaced cusp truncation or level-dependent polynomial is introduced.

Choose a prime $Q\asymp e^{3T/40}$ by Bertrand. Reduction is transitive on nonzero vectors by symplectic transvections, so each vector stabilizer has index $Q^4-1$. Every rank-three $A$ has at least $Q-1$ nonzero kernel vectors after reduction. Sum over the $Q^4-1$ stabilizers and divide by $Q-1$. The integrated count of such returns is at most
$$
 \ll_* Q^{-1} e^{2T}+Q^3 e^{17T/10}\ll_*e^{77T/40}.
$$
The error includes every stabilizer. The prime is purely auxiliary and may vary with the range.

Use this last estimate at rank three and index one without any rank saving at four. The pre-decay costs, including the range weight, are

| Rank | Cost up to fixed log powers | Exponent after substituting for $T$ and using $1\le U\le Y$ |
|---|---|---|
| Three | $Y^4 U^{2+\delta} e^{93T/40}$ | $4+93v/40+\delta-13/40$ |
| Four | $Y^4 U^{2+\delta} e^{(2+50/151)T}$ | $4+(2+50/151)v$ |

The first residual power $\delta-13/40$ is **positive**. Charging its full value at $U=Y$ still gives less than $9.816$ at the endpoint. The second is negative since $\delta<50/151$, giving less than $9.829$. Thus both sums absorb all fixed logarithms. The common multiple alone at three would reach ten with log losses.

## Lower ranks and the cusp at seven

A rank-one difference is unipotent by the determinant. For a fixed pair let $a,b$ be the products of identity primes within the members and $c=[a,b]$. Rank one costs at most a constant times $Y^8 ab$ in full labels. Sum over at most $2^{30}$ choices of these divisors per pair, keeping just the level $c$ restriction. This step uses no divisor frequency.

The [line integral of #7957](https://github.com/isogeny-labs/crypto/blob/12518584035422c982cd13371a59e8ba2e3a9382/research/quartic_siegel_20261212/UNIPOTENT.md) has **no logarithm**. Indeed unfold by the unique primitive image line, which preserves the level under integral conjugation. The nonzero long-root parameter $j$ belongs to $c\mathbf Z$. The compact radical quotient and the finite-volume rank-one Levi quotient integrate out, leaving density proportional to $e^{-4s}ds$. Bounded chart multiplicity permits dropping the cutoff here. With the entry bound the integral is
$$
 \ll\sum_{0\ne j\in c\mathbf Z}\int_{|j|e^{-2s}\le E} e^{-4s}ds
 =\frac{E^2}{4c^2}\sum_{k\ne0}k^{-2}.
$$
Since $ab\le c^2$, even before averaging within the range the weighted cost is $O(Y^{8+4v/5} U^{\delta-4/5})$. The geometric sum is bounded at $v=5/2$. This is the only nonidentity term where a logarithm would matter.

For the remaining low ranks use the [second-minor argument](https://github.com/isogeny-labs/crypto/blob/9cf21a41ef13eab8c5f184fbccc78a5ed8368993/research/quartic_unfold_20261212/AVERAGE.md). A nonzero minor bounds the set of possible rank-at-most-one primes. The fixed cost is $\ll Y^6d_m d_n ab$, where $d_m,d_n$ collect such primes as above. Pay these two divisors by independent frequencies and retain $ab\le c^2$ and the principal condition before summing levels.

* For the nonunipotent plane use [the audited plane integral](https://github.com/isogeny-labs/crypto/blob/3ecc04377271414c1c2aab173479afe96c67e3a9/research/quartic_ranks_20261212/AUDIT.md). The primitive pairing divisor $d$ gives moving level $cd$ even at overlapping primes, with $d\ll\sqrt E/c$ by the trace. At normalized area $H_0$ the volume $O(H_0^3)$ cancels the third inverse power from the moving count, and index $O(d^3)$ cancels the divisor cube. In the zero lower-entry branch $cd\mid2$ and the moving lattice minimum retains the height cutoff $y\le dH_0 e^{O(l)}$. Without this cutoff the linear term in $y$ would diverge. This gives $\ll_* E^{7/2}/c^4$.
* For the higher unipotents use [the separate bounds](https://github.com/isogeny-labs/crypto/blob/12518584035422c982cd13371a59e8ba2e3a9382/research/quartic_siegel_20261212/UNIPOTENT.md) at Riemannian parameter $T/2.1$. The image-plane integral retains the shortest-vector bounds on $s$ and $s+t$ even when the last diagonal entry vanishes and there is no decay along the shape variable. The regular flag has two period integrations and two nonzero simple entries, each supplying one inverse level power. The respective bounds are $\ll_* e^{(2+1/\sqrt2)T/2.1}/c^3$ and $\ll_* e^{(\sqrt5+1/10)T/2.1}/c^4$.

Thus after multiplying by $Y^6 U^\delta c^2$ and summing to $Y^2$ the series cost at most a logarithm. The resulting powers are at most $6+7v/5$ and $6+(2+1/\sqrt2)v/2.1$, strictly below ten, with negative remaining powers of $U$.

## Eight with the level retained

Take $T=\eta Cl$ independent of $h$. For a four-space action fixing $r$ projected lines, the [elliptic quotient enumeration](https://github.com/isogeny-labs/crypto/blob/9cf21a41ef13eab8c5f184fbccc78a5ed8368993/research/quartic_unfold_20261212/AVERAGE.md) gives at most $2r+1$ single labels and $(2q+1)r^2+6r+2$ ordered pairs at $q$. Both local scalar signs act trivially on the quotient. Otherwise $r=O(q^2)$ since no four-dimensional eigenspace occurs. As in [the pair audit](https://github.com/isogeny-labs/crypto/blob/3ecc04377271414c1c2aab173479afe96c67e3a9/research/quartic_ranks_20261212/AUDIT.md), this gives cost at most
$$
 \ll Y^4 h\,t(mn)t(h),
$$
where $t(w)$ multiplies the distinct scalar primes of either sign in $w$. All estimates cover deletions. The two global scalar matrices cost $O(Y^6 l)$ by the first gcd moment.

At each other matrix a nonzero off-diagonal entry or diagonal difference bounds the number of scalar band primes. Prescribe $h$ and the scalar subsets of $m/h,n/h$ of products $a,b$. Their joint probability is at most $O(l^2/(h^2 ab))$ by divisibility by $ha,hb$. Since $t(mn)=t(h)ab$, we obtain
$$
 \mathbf E[h\,t(mn)]\ll l^2\sum_{h\le Y}t(h)/h\ll_*1 .
$$
Expand over divisors of the bounded scalar set, paying a harmonic sum per divisor. To reinsert $t(h)$ split the expectation by $c=t(h)$, retaining the necessary congruences and majorizing each restricted expectation by the preceding bound. Thus the remaining integrated charge is bounded up to logs by $Y^4$ times the sum over squarefree odd $c\le Y$, $\omega(c)\le15$, of **$c$ times the integrated count** at locally scalar level $c$.

For a noncentral signed unipotent all scalar primes have the same sign as its sole eigenvalue. Multiplication by that global sign preserves displacement. The three unipotent estimates just used have level powers $-2,-3,-4$. After multiplication by $c$ the first sum is harmonic, the others bounded. The largest exponential rate is $(2+1/\sqrt2)/2.1<2$, which fits since $\eta C<1$.

For matrices unipotent at neither sign we have $c\ll E$. Indeed at each scalar prime the trace is congruent to four times that sign modulo the prime squared. Thus $c^2\mid(\operatorname{tr}\gamma)^2-16$. If the latter is zero only the matching sign is possible at odd primes and $c^4$ divides the nonzero determinant at that sign, bounded by $O(J)$. This alone would give $Y^4 e^{12T/5}$ up to logs, sufficient at $\eta=0.273$ since $(12/5)(0.273)C<2$.

For the stronger result partition into at most $2^{15}$ local sign patterns. Each pattern is a coset of the principal subgroup when nonempty. Use [the original-center packing of #7983](https://github.com/isogeny-labs/crypto/blob/8454e154b4802ee05c5fe3d9c1e4549f131ee6a0/research/quartic_axis_20261212/PACKING.md) with $r=(5/2)\log c$. The weaker bound $c\ll E$ suffices since $r\le T+O(1)<2T$. Bounded levels use the ordinary integrated bound. For the others retract radially by up to $r-1$, then use a unit net of size $\ll_*e^{2T-r}$. Points in the same radius-$r$ ball with the same signs have principal differences moving the **original** center by at most $2r$. Comparison with one representative bounds each ball by the same small-displacement count.

At that smaller radius the entry and area bounds are $c,c^{250/151}$. The principal trace difference and determinant vanish by divisibility by $c^2,c^4$, forcing unipotence for large $c$. Including identity the integrated count is $\ll_*1$. The line is bounded by the exact integral above, the plane by the separate entry and area estimate of #7983 with powers $-1+125/151,-2+250/151$, and the regular flag by the power $(\sqrt5+1/10)25/21-4<0$. These estimates only require $r=O(l)$ and the original cutoff. In particular no new chart at a displaced cusp is used.

The contribution is therefore $\ll_*Y^4 e^{2T}\sum c^{-3/2}$, strictly within $Y^6$ for $\eta<\delta$. Multiplication by $DN^3 e^{-\delta T}$ gives the asserted bound. The [other terms](https://github.com/isogeny-labs/crypto/blob/30614b62f84006168ec268248b59fb2528650dcb/research/quartic_stress_20261212/RETURNS.md) cost $O(DY^8l)$ and $O(DY^{11/2}l)$ at seven and eight, which fit. At lower weights retain $O(DY^{10})$. ∎
