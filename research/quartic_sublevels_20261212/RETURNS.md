# Averaged dimensions with the endpoint shift

Use [the harmonic reduction](PRODUCTS.md) with $\sigma=\sigma_*$, $d=C\sigma/2$, $v=Cz$. Write $Y$ for the sieve scale, $l=\log Y$, $D_0$ for angular dimension and $N\le Y$ for one plus partition size. We propose the following averaged absolute costs at normalized compact weights seven and eight, respectively, including deletions in the expanded square. [pcc:unverified]
$$
 O(D_0 N^3 Y^{10-z}l^{-\sigma/2}),\qquad
 O(D_0 N^3 Y^{28/5}l).
$$
Lower weights keep $O(D_0Y^{10})$. Here are the reductions to the earlier arithmetic inputs.

## Products and the leading terms at seven

Take two independent uniform products $m,n$ from the [fifteen-prime family](https://github.com/isogeny-labs/crypto/blob/dd63ce69bcdc022835e572c19729417c69846596/research/quartic_contact_20261212/COUNT.md) in $[Y/2,Y]$ with band $[Y^{0.064},Y^{0.0675}]$. Their gcd is $h$. The family size is comparable to $Y/l$ by prime completion. For a proper divisor $e$ of a member, leaving one prime for completion and using bounded reciprocal sums on the band gives $\Pr(e\mid m)\ll1/e$. Off the diagonal the gcd is proper in both. The diagonal has probability $O(l/Y)$. Summing $e^{\theta-2}$ gives $\mathbf E h^\theta\ll1$ for fixed $0<\theta<1$, and $\mathbf E h\ll l$. Keep actual range probabilities throughout.

Use $U=1$ for $h=1$, otherwise dyadic $U\le h<2U$. Put $\lambda=5/4$ and take
$$
 T=vl-\lambda\log U+d\log l,\qquad e^{-T/C}=Y^{-z} l^{-\sigma/2}U^{\lambda/C}.
$$
Then $T\asymp l$ uniformly. After extracting $D_0N^3 Y^{-z} l^{-\sigma/2}$ we need total integrated label cost $O(Y^{10})$, including the range weight $U^{\lambda/C}$. Identity fits by the fractional moment, and minus identity costs $O(Y^6)$ before that weight, as in [#7993](https://github.com/isogeny-labs/crypto/blob/dd63ce69bcdc022835e572c19729417c69846596/research/quartic_contact_20261212/RETURNS.md).

For rational rank one of $\gamma-I$ the [two-lift bound](PRODUCTS.md) gives the shear cutoff
$$
 E_1\ll e^{T/v} T^{-d/v}\ll Y U^{-\lambda/v}.
$$
This cancellation uses the norm of a product of two inputs. Using the larger axial value of the exhaustion at the return itself would be invalid. Let $a,b$ be products of identity primes in each member, $c=[a,b]$ their least common multiple. A nonscalar transvection fixes a projective hyperplane of six-space lines, giving $O(q^4)$ labels at a prime $q$, compared to $O(q^5)$ at identity. This gives $O(Y^8ab)$ including repetitions, with at most $2^{30}$ divisor choices. Dropping factors is covered by the same bounds. Retain the principal level $c$. By [the line unfolding](https://github.com/isogeny-labs/crypto/blob/12518584035422c982cd13371a59e8ba2e3a9382/research/quartic_siegel_20261212/UNIPOTENT.md) the primitive image line has compact radical and finite-volume Levi. The density in its split coordinate is proportional to $e^{-4s}ds$ and the real shear is $j e^{-2s}$. Extending the integral gives
$$
 \sum_{0\ne j\in c\mathbf Z}\int_{|j|e^{-2s}\le E_1} e^{-4s}\,ds
 =\frac{E_1^2}{4c^2}\sum_{k\ne0}k^{-2}.
$$
As $ab\le c^2$ the cost is $O(Y^{10}U^{\lambda(1/C-2/v)})$. This geometric sum converges. A larger radius shift by $\Delta\log l$ would leave $l^{2\Delta/v}$ in this line budget before evaluation.

## Remaining ranks at seven

Use the inclusion in the old $F_0$ ball of radius $2T$. This permits [#7993's periodized estimate](https://github.com/isogeny-labs/crypto/blob/dd63ce69bcdc022835e572c19729417c69846596/research/quartic_contact_20261212/RETURNS.md) for subgroup index $d_0$, bounded up to fixed powers of $l$ by $e^{2T}/d_0+e^{1.7T}$. Write $E=e^{T/v}$, $J=e^{100T/151}$ for the norm and exterior-square cutoffs. In this section fixed powers of $l$ are harmless by strict power margins.

For rank at least two choose a nonzero second minor. It bounds the set of band primes with modular rank at most one. At the low ranks pay the products of these primes in $m,n$ by independent divisor probabilities, keeping the remaining $ab\le c^2$ and principal condition. The base cost is $Y^6$.

* The [moving-plane bound](https://github.com/isogeny-labs/crypto/blob/3ecc04377271414c1c2aab173479afe96c67e3a9/research/quartic_ranks_20261212/AUDIT.md) gives $E^{7/2}/c^4$ up to logs, using level $ce$ at pairing divisor $e$ even at overlapping primes. The moving minimum controls the height in the triangular case. After paying $c^2$, sum $c^{-2}$. This costs power $6+7/2$ of $Y$.
* The [unipotent plane and regular flag](https://github.com/isogeny-labs/crypto/blob/12518584035422c982cd13371a59e8ba2e3a9382/research/quartic_siegel_20261212/UNIPOTENT.md) use $F_0\ge2.1r$. Their level savings after paying $c^2$ are $c^{-1}$ and $c^{-2}$, summed up to $Y^2$. The shortest-vector restrictions on the split coordinates retain a logarithmic shape interval in the zero-diagonal case. Both simple entries in the flag are nonzero, allowing the two period integrations. The powers are $6+(2+1/\sqrt2)v/2.1$ and $6+(\sqrt5+1/10)v/2.1$.

All three powers are below ten, with exponential rates in $T$ larger than $1/C$, so the residual $U$ powers are negative.

For nonunipotent ranks three and four excluding $-I$, mark modular rank at most two or scalar minus by a product $z_m$ and modular rank at most one by $d_m$. The label bound is $O(Y^2 z_m x_m)$ per member with $x_m=d_m a$, and similarly for $n$. A nonzero third minor and entry of $\gamma+I$ bound the choices. By [the trace and determinant divisibilities](https://github.com/isogeny-labs/crypto/blob/dd63ce69bcdc022835e572c19729417c69846596/research/quartic_contact_20261212/RETURNS.md), $W=[x_m,x_n]$ divides the trace difference and $W^2$ divides $\det(\gamma-I)$. At rank three the trace difference cannot vanish by reciprocity and exclusion of unipotents. At rank four use the determinant with $\sqrt J\le E$. Thus $W\ll E$.

Keep $x_m x_n\le Wh^2\le4WU^2$ before paying the $z_m,z_n$ by independent divisor probabilities. With at most two distinct primes in $W$, use $W\le Y^{0.270}$. Otherwise retain three distinct modular rank-at-most-one primes of product $Q$ before dropping the range. Each qualifying matrix fixes $\gg Q^3$ primitive vectors modulo $Q$ among $\prod_{q\mid Q}(q^4-1)$, each stabilizer having this index. Summing the periodized estimate over vectors and dividing by the lower bound costs $Q^{-3}e^{2T}+Qe^{1.7T}$ up to logs. Summing over integers $Y^{0.192}\le Q\le Y^{0.2025}$ gives the three powers
$$
 4.270+2v,\quad 5+2v-0.384,\quad 5+1.7v+0.405.
$$
Each is below $9.875$. The remaining range powers are at most $2+\lambda/C-\lambda\min(2,1.7+1/v)<0$. The added $d\log l$ costs only fixed log powers on these terms.

## Eight and the other terms

Retain the old homogeneous metric and $T=0.400Cl$ throughout eight. By [the elliptic quotient](https://github.com/isogeny-labs/crypto/blob/9cf21a41ef13eab8c5f184fbccc78a5ed8368993/research/quartic_unfold_20261212/AVERAGE.md), if $r$ projected lines are fixed, the single and repeated bounds are $2r+1$ and $(2q+1)r^2+6r+2$. The two central signs cost $O(Y^6\mathbf E h)$. For noncentral signed unipotents the [separate scalar levels](https://github.com/isogeny-labs/crypto/blob/89df5f36dde68c901e4eec0f2d4a162281f2a31e/research/quartic_strips_20261212/RETURNS.md) give $O(Y^4 h t(mn)t(h))$ where $t$ collects distinct scalar primes. Prescribing the gcd and scalar subsets $a,b$ of the coprime quotients costs $O(l^2/(h^2ab))$. The bounded scalar set at a fixed noncentral matrix and divisor expansion of $t(h)$ thus pay $h t(mn)$ up to logs. Retain $c=t(h)$ with its level condition. The odd scalar primes agree in sign, and multiplying the inverse level powers $-2,-3,-4$ by $c$ costs at most a harmonic sum. The resulting power is $4+(2+1/\sqrt2)(0.400)C/2.1<6$.

Otherwise both signed differences have nonzero second minors. Mark the modular rank-at-most-one primes of either difference by $z_m,z_n$ afresh. The bound $O(Y^2 h z_m z_n t(m)t(n))$ follows from the projected eigenspace dimensions. With $c=t(mn)$, the trace square minus sixteen is divisible by $c^2$. If zero, signs agree and the nonzero signed difference determinant is divisible by $c^4$. Hence $c\ll E$. Use $h\le Y$ and $t(m)t(n)\le c^2$, paying $z_m,z_n$ at fixed matrix and keeping the scalar condition. For each sign pattern [the original-center packing](https://github.com/isogeny-labs/crypto/blob/89df5f36dde68c901e4eec0f2d4a162281f2a31e/research/quartic_strips_20261212/RETURNS.md) uses radius $2.5\log c\le T+O(1)$. Differences in one ball are principal. At twice this radius entry and area bounds $c,c^{250/151}$ force unipotence for large $c$. The [small-displacement integral](https://github.com/isogeny-labs/crypto/blob/8454e154b4802ee05c5fe3d9c1e4549f131ee6a0/research/quartic_axis_20261212/PACKING.md) costs at most log powers. This gives $Y^3 e^{2T}\sum_{c\ll E}c^{-1/2}\ll Y^3 e^{2.2T}$ up to logs since $v>2.5$. Its power is below six. Only the global signs require the leading logarithm.

Finally the [other terms](https://github.com/isogeny-labs/crypto/blob/2d9abb2c1ed1486553eeac17e6487b3fc78fdecf/research/quartic_average_20261212/AVERAGE.md) average $O(D_0Y^8l)$ at seven and $O(D_0Y^{11/2}l)$ at eight. These fit with strict power gaps, proving the proposed averaged bounds using the stated inputs. ∎
