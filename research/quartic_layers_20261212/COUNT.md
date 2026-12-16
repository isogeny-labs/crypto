# Audit of the original-test bound

Use the [statement](README.md) and [mesh notation](MESH.md). Throughout $1/40\le u\le1/15$ write $\mathcal E=\exp(O(H/(gL)))$ for a uniform loss. All estimates below permit a fixed product of these factors, including fixed powers of $H$ and the dyadic sums. [pcc:unverified]

## Sampling and trace

Use [#8007's ordered sampling and square](https://github.com/isogeny-labs/crypto/blob/cd65937373ca854e17b34294647069f8dbbf64ff/research/quartic_slots_20261212/SLOTS.md) at $p^{1/70000}\le Y\le p$. With $G=gL$, take $k=\lceil\log Y/(G-3)\rceil$ and keep the partial sum of deviations from $(\log Y)/k$ within two by choosing the opposite sign of magnitude one to two. The final dyadic completion still lies in $[e^{-7}P,P]$, since $G^2/\log Y=o(1)$. Each conditional slot probability at $q$ is at most $C G/q$ by the effective fixed-ratio prime bound, as $P\ge H^{15}$ and $k=O(H/G)$. Consequently

* Prescribing a squarefree divisor $e$ of $r$ factors costs at most $(C_1 H)^r/e\le\mathcal E Y^u/e$ by summing injections into slots. This includes $r=k$ and gives $\sum_m\nu_m^2\le\mathcal E Y^{-1+u}$.
* For $h=(m,n)$ of independent members, conditioning on $m$ gives $\mathbf E(h^\theta\mid m)\le\prod_{q\mid m}(1+C_1 H q^{\theta-1})$. This is at most $1+o(1)$ for $0\le\theta\le1/2$ since $kH/\sqrt P=o(1)$, and at most $\mathcal E Y^u$ for $\theta=1$.
* A nonzero polynomial-height integer has $O(H/G)$ prime divisors in the band. For $j$ selected factors from that set, $\mathbf E(7^j-1)\le(1+O(H/P))^k-1=o(1)$. This justifies the exceptional-prime estimate in [LAYERS.md](LAYERS.md).

On a separable miss each band prime supporting a Frobenius-stable line divides the sextic discriminant. A simple root would qualify, since self-paired eigenvalues have even multiplicity. Thus the [original square](https://github.com/isogeny-labs/crypto/blob/cd65937373ca854e17b34294647069f8dbbf64ff/research/quartic_slots_20261212/SLOTS.md) has at most $\mathcal E$ nonzero retained subsets. Expanding $1=X_q+(1-X_q)$ for the number $X_q$ of stable lines and using Cauchy gives domination up to $\mathcal E$. In independent multiplier cosets the first two line moments are one and three. The square has exact mean $5^k\sum_m\nu_m^2$ since unequal members have a centered singleton.

Use the [growing trace comparison](https://github.com/isogeny-labs/crypto/blob/c72a5ea7423585fec2fa1742c72a4dddde737fca/research/quartic_cyclic_20261212/TRACE.md) as audited in [#8007](https://github.com/isogeny-labs/crypto/blob/cd65937373ca854e17b34294647069f8dbbf64ff/research/quartic_slots_20261212/RANKS.md). Eventually $P<p^{1/22}$, so all finite similitude orders remain prime to $p$. The fixed five-adic comparison, CRT on even transvections, density of the finite kernel and independent coset mean at the top are unchanged. The ordering twists preserve dimensions and weights, and the bounded twist multiplicities are absorbed. All expansion, retained signs, local constants and subset choices cost $\mathcal E$, since at most $2k$ primes occur. We take the exact top mean before absolute errors. All other normalized compact weights are at most eight.

## Rank changes

Write $D_0$ for angular dimension and $N$ for one plus partition size. Up to $\mathcal E$ the averaged absolute dimension bounds for $N\le Y$ are
$$
 D_0N^3Y^{10-z}\quad(7),\qquad D_0N^3Y^{28/5+u}\quad(8),\qquad D_0Y^{10}\quad(\le6).
$$
For unrestricted $N$ use $D_0Y^{6+u}$ at eight and $D_0Y^{10}$ below eight by the cellular bounds. To see the dependence on $u$, the restored boundary ratios in [the rank calculation](https://github.com/isogeny-labs/crypto/blob/cd65937373ca854e17b34294647069f8dbbf64ff/research/quartic_slots_20261212/RANKS.md) are $(mn)^4h$ and $(mn)^{5/2}h^{3/2}$. They average at most $\mathcal E Y^{8+u}$ and $\mathcal E Y^{11/2+u}$ respectively. The restored elliptic label ratio before boundary savings is $(mn)^3h$. The periods, common truncation for $N\le Y$ and full odd-divisor systems are unchanged.

At seven put $C=1+\sqrt{(13+5\sqrt{17})/8}$, $v=Cz$, $\lambda=5/4$ and use the [same shift and two-lift integral](https://github.com/isogeny-labs/crypto/blob/6968d7fb8383aef2556cd94d3de712014b86c716/research/quartic_sublevels_20261212/RETURNS.md). With $U\le h<2U$ dyadic the radius is
$$
 T=v\log Y-\lambda\log U+(C\sigma_*/2)\log\log Y .
$$
After evaluation removes $D_0 N^3 Y^{-z}(\log Y)^{-\sigma_*/2}$ in the estimate, retain the range weight $U^{\lambda/C}$. Identity uses $\lambda/C<1/2$ and minus identity costs $Y^6$ before range weight. At transvections the level sum is exactly $2^{\omega(h)}\prod_{q\mid mn}(1+1/q)$ from the divisor majorant $\sum_{a\mid m,b'\mid n}ab'/[a,b']^2$. The shear cutoff $O(YU^{-\lambda/v})$ gives decay $U^{-\lambda(2/v-1/C)}$ with exponent less than $-1/2$. These terms fit $\mathcal E Y^{10}$.

The two independent prescriptions at strict ranks cost at most $\mathcal E Y^{2u}$ after canceling the two exceptional products. Each exceptional set at a fixed matrix comes from nonzero minors or entries of polynomial height in the truncated charts. Preserve the principal conditions and apply the range bound before dropping its indicator. The moving plane, unipotent plane and flag powers before that charge are
$$
 9.5,\quad 6+(2+1/\sqrt2)v/2.1,\quad 6+(\sqrt5+.1)v/2.1.
$$
These retain the pairing divisor at the moving level and the inverse level sums $j^{-2},j^{-1},j^{-2}$ respectively from #8007.

At nonunipotent ranks three and four use the same label bound $Y^2 z_m x_m$ per member. Here $z_m$ marks modular rank at most two or scalar minus, $x_m$ is the rank-at-most-one product times the identity divisor. The [trace and determinant divisibilities](https://github.com/isogeny-labs/crypto/blob/c44860c2c7a7e98209fa4a08d048b37c5f39e3f5/research/quartic_shortlist_20261212/RETURNS.md) give $J=[x_m,x_n]\ll e^{T/v}$, and $x_m x_n\le4JU^2$. Pay $z_m,z_n$ as above. Every prime has exponent at most two in $J$.

If $\operatorname{rad}J<Y^{.197}$ then $J\le Y^{.394}\le Y^{.42}$. Otherwise retain a prefix of distinct primes first reaching $Y^{.197}$. Its product $Q_0\le Y^{.198}$ eventually since $G/\log Y=o(1)$. Each prime has modular rank at most one. Each qualifying matrix fixes at least $\prod_{q\mid Q_0}(q^3-1)\gg Q_0^3$ primitive vectors of stabilizer index $\prod_{q\mid Q_0}(q^4-1)$. Periodizing over stabilizers and dividing by the fixed count gives $Q_0^{-3}e^{2T}+Q_0 e^{1.7T}$ up to $\mathcal E$. Summing over all integers in the narrower interval gives the three powers
$$
 4.42+2v,\quad 5+2v-.394,\quad 5+1.7v+.396 .
$$
The remaining range exponent is at most $2+\lambda/C-\lambda\min(2,1.7+1/v)<0$. Adding $2u$ to each of the six powers leaves a gap over $.00148$ below ten. The old $.21$ endpoint would not suffice at 15.

At eight the global signs cost $\mathcal E Y^{6+u}$ by the first moment. For signed noncentral unipotents prescribe the common divisor and scalar factors in the two coprime quotients, retaining the common signed principal level. The sum on multiples of that level $j$ costs $O(j\log Y)$ against inverse powers $j^{-2},j^{-3},j^{-4}$. Otherwise use the two signed second minors and original-center packing at $2.5\log j$ in each of at most $2^{2k}$ patterns. With radius $.400C\log Y$ the [two signed bounds](https://github.com/isogeny-labs/crypto/blob/cd65937373ca854e17b34294647069f8dbbf64ff/research/quartic_slots_20261212/RANKS.md) give powers
$$
 4+(2+1/\sqrt2)(.400)C/2.1+2u,\qquad 3+2.2(.400)C+2u .
$$
Both are below six. Evaluation saves $Y^{-.400}$, as required.

## Class and curve conversion

Use [#8007's mass conversion](https://github.com/isogeny-labs/crypto/blob/cd65937373ca854e17b34294647069f8dbbf64ff/research/quartic_slots_20261212/COUNT.md). Take halving shells with upper bound $\tau=p^{-t}$, clipping at cuts and using one for the top including $W>1$. For classes discard $O(p^{3/2}+p^{1/10})$ exceptional polynomials and use $V\gg p^3 W/L^3$ otherwise. Failure without a listed hit supplies at least $V/2$ hyperelliptic sources, disjoint across selected sign representatives. We divide source counts by a constant times $p^3\tau/L^3$. Put $Y=p^y$.

For $0\le t\le.0215$ take $y=\beta-4t/3$. The [sharp angular polynomial](https://github.com/isogeny-labs/crypto/blob/3c88c0301311117b0377e8a6aa12b8217edcdb55/research/quartic_extreme_20261212/ANGLES.md) has mean $O(\tau^{7/3})$, dimension cost $O(\tau^{-49/9})$ and dimension times $N^3$ cost $O(\tau^{-22/3})$ by separating core and strip. Here $N\ll\tau^{-7/9}<Y$ eventually. Take constant one at the top. Thus the curve count up to $\mathcal E$ is at most
$$
 p^5\tau^{7/3}Y^{-1+u}+p^4\tau^{-22/3}Y^{28/5+u}
 +p^{7/2}\tau^{-22/3}Y^{10-z}+p^3\tau^{-49/9}Y^{10}.
$$
At one this covers all separable curve misses. The leading savings from five coincide at $B=(1-u)\beta=3/2-(10-z)\beta$. After mass division the savings from two are
$$
 B+4ut/3,\quad 1-(28/5+u)y-25t/3,\quad
 B+(4(10-z)/3-25/3)t,\quad 2-10y-58t/9 .
$$

For $.0215\le t\le1/25$ put $y=1/7-10t/9$. Use the cellular bound at eight. At seven $N<Y$ eventually and we may use $N^6Y^{19/2}$ times dimension, with angular cost $O(\tau^{-28/3})$. The first two savings coincide, giving
$$
 1/7+2t/9-uy,\quad 3/2-19y/2-31t/3,\quad 2-10y-58t/9.
$$

For $1/25\le t\le\alpha$ take $r=\min(t,.16665)$ and $y=(1-6r)/7\ge1/70000$. Apply the [strip majorant](https://github.com/isogeny-labs/crypto/blob/89df5f36dde68c901e4eec0f2d4a162281f2a31e/research/quartic_strips_20261212/ANGLES.md) at $p^{-r}$, with mean cost $O(p^{-2r})$ and dimension cost $O(p^{4r})$. Both cellular bounds allow any $N$. The savings are
$$
 (1-u)y+2r-t=1-(6+u)y-4r-t,\qquad 3/2-10y-4r-t.
$$
Below $p^{-\alpha}$ use [the mesh proof](MESH.md), with mass division only on the indicated endpoint clusters.

## Listed hits

The whole list lies below $p^{1/1000}$ eventually. At the least hit with least qualifying root a failure supplies at least $V/2$ hyperelliptic vertices with hyperelliptic image. Enlarge the upper sums only after this selection. Use the [same incidence inputs](https://github.com/isogeny-labs/crypto/blob/6968d7fb8383aef2556cd94d3de712014b86c716/research/quartic_sublevels_20261212/COUNT.md) with $e=.862,f=.84$. Above $p^{-\alpha}$ the ambient power is at most $1+\alpha+.007$. At smaller mass use

* $3-4e/3,5/2-277e/250,2-e/2,3/2$ from the strict-triple calculation at $W\le p^{-e}$.
* $1+f+.007$ above $p^{-f}$. In between, away from the endpoint clusters at scale $p^{-3/50}$ use $3-29f/20+(21/40)(3/50)$ and the last three rounding powers evaluated at $f$.
* $1+e+.007-.02,1/2+e+.013,e+.025$ for those clusters by the sign-invariant localized incidence bound with $\lfloor p^{1/50}\rfloor$ moves. These are the original incidence clusters, distinct from the angular cover for misses.

## Uniform checks

Use [the enclosure of $z$](https://github.com/isogeny-labs/crypto/blob/6968d7fb8383aef2556cd94d3de712014b86c716/research/quartic_sublevels_20261212/endpoint.txt) and set $h_0=11-z$, $b=(3/2)/h_0$. Then $B=b-b(1-1/h_0)u/(1-u/h_0)\le.147958-.1333u$ and $\beta=b+bu/(h_0-u)\le.147958+.0148u$. In the near eight bound use the latter affine majorant, using its maximum for the factor multiplying $u$. The resulting comparisons are affine in each variable separately. For the capped part the minimum occurs at $\alpha$. The active slopes are nonnegative. For a mesh saving $S(a_0)$ the difference from the affine majorant of $B$ is decreasing since $a_0'\le.133$, $a_0\le.212$ and $\delta'\ge2/3$. Thus endpoints suffice for the ledger. The [exact checks](ledger.rs) give strict gaps above $.000033$ for the inactive terms of the indicated schedules. This completes the estimates with loss $\mathcal E$. ∎
