# Averaging with a power cost for divisibility

We audit [#8006's returns](https://github.com/isogeny-labs/crypto/blob/c44860c2c7a7e98209fa4a08d048b37c5f39e3f5/research/quartic_shortlist_20261212/RETURNS.md) under the [slot distribution](SLOTS.md). Its earlier divisor losses could be absorbed in fixed power gaps as $p$ grew. Here two independent prescriptions can cost $Y^{2u}$ even in the limiting exponents for fixed $g$. Use $D_0$ for angular dimension, $N$ for one plus partition size and $\mathcal E=\exp(O(H/(gL)))$. With $N\le Y$ the proposed absolute dimension bounds including all deletions are [pcc:unverified]
$$
 \begin{array}{c|c}
 \text{normalized compact weight}&\text{bound}\\ \hline
 7&\mathcal E D_0 N^3 Y^{10-z}\\
 8&\mathcal E D_0 N^3 Y^{28/5+u}\\
 \le6&\mathcal E D_0 Y^{10}.
 \end{array}
$$
Without the restriction on $N$ one can use $\mathcal E D_0 Y^{6+u}$ at eight and $\mathcal E D_0 Y^{10}$ at all lower weights.

## Trace and boundary

Use [the growing-system reduction](https://github.com/isogeny-labs/crypto/blob/c72a5ea7423585fec2fa1742c72a4dddde737fca/research/quartic_cyclic_20261212/TRACE.md) and [low degrees](https://github.com/isogeny-labs/crypto/blob/e43341e71aec564b72ae77dd3e2da22efe3b4478/research/quartic_middle_20261212/TRACE.md). The finite orders are prime to $p$ since $P\le\exp(H^{1/3})<p^{1/22}$ eventually. The fixed five-adic comparison, independent even transvections by CRT and dense finite kernel apply as before. On each ordering twist take the exact coset mean at degree ten for the constant angular type, zero for other types, before estimating absolute errors. Outside this term the normalized weights are at most eight. There are at most $2k$ local factors in a pair, so **all** fixed local constants, retention and deletion choices cost $\mathcal E$ even at seven. The fixed number of strata, seam powers and cellular operations are unchanged. Periods divide $4M$ for radical $M\le Y^2$, including deleted levels smaller than $N$.

For multiplicities $e_q$ set $A_0=\prod q^{5e_q}$ and $B_0=\prod q^{4e_q-1}$ over remaining primes. Even meridian cycles and complementary orbits cost $\mathcal E D_0$ times $A_0/M$ at seven and $B_0/\sqrt M$ at eight. Restoring deletions only increases these quantities. With $h=(m,n)$ the full ratios are $(mn)^4 h$ and $(mn)^{5/2}h^{3/2}$. Their averages are bounded by $\mathcal E Y^{8+u}$ and $\mathcal E Y^{11/2+u}$ by the first moment and $h\le Y$. Both fit. The cellular estimates use $A_0\le Y^{10}$ and $B_0\le(mn)^3h$, giving the alternatives with no size restriction. For the odd-divisor interiors the same restricted Siegel system at seven and elliptic quotient at eight remain. We detail the needed frequency charges below.

## Seven

Take $C=1+\sqrt{(13+5\sqrt{17})/8}$, $v=Cz$, $\lambda=5/4$, $d_0=C\sigma_*/2$ with [#8002's constants](https://github.com/isogeny-labs/crypto/blob/6968d7fb8383aef2556cd94d3de712014b86c716/research/quartic_sublevels_20261212/DOMAIN.md). Use its [two-lift argument](https://github.com/isogeny-labs/crypto/blob/6968d7fb8383aef2556cd94d3de712014b86c716/research/quartic_sublevels_20261212/PRODUCTS.md) and [level integrals](https://github.com/isogeny-labs/crypto/blob/6968d7fb8383aef2556cd94d3de712014b86c716/research/quartic_sublevels_20261212/RETURNS.md) for $U\le h<2U$ dyadic with
$$
 T=v\log Y-\lambda\log U+d_0\log\log Y.
$$
For each pair use the same radius for all deletions. Extract $D_0N^3Y^{-z}(\log Y)^{-\sigma_*/2}$, leaving $U^{\lambda/C}$ and a budget $\mathcal E Y^{10}$.

* Identity fits by the fractional moment since $\lambda/C<1/2$. Minus identity costs $\mathcal E Y^6$ before range weight, also admissible.
* At rank one the transvection fixes a projective hyperplane except at identity primes. With $a\mid m,b'\mid n$ the identity divisors, labels cost $\mathcal E Y^8ab'$. Keep the level $j=[a,b']$. The two-lift shear cutoff $E_1\ll e^{T/v}T^{-d_0/v}\ll YU^{-\lambda/v}$ gives the integrated cost $O(E_1^2/j^2)$. The exact divisor sum of $ab'/[a,b']^2$ is $2^{\omega(h)}\prod_{q\mid mn}(1+1/q)$ by separating solitary and shared primes. The product is bounded and $2^{\omega(h)}\le h^{1/4}$ eventually. Since $\lambda(2/v-1/C)>1/2$, summing the ranges costs no power of $Y$.

In the common truncated charts entries and fixed minors have polynomial height in $p$ as in #8006. For any required **nonzero** minor its exceptional prime set therefore has size $O(H/(gL))$. At a fixed matrix, after using any required bound from the gcd range, prescribe each product $e,f$ of exceptional factors on the two sides. Even if they overlap, independence bounds the joint probability by $\mathcal E Y^{2u}/(ef)$. Subset choices cost $\mathcal E$. Retain all residual level conditions before enlarging the integrals.

For rational rank at least two a nonzero second minor controls rank at most one modulo primes. Pay the two rank-drop divisors as just described. At the moving plane and the two unipotent ranks keep the remaining identity factors $\le j^2$. With $E=e^{T/v}$ the bounds after removing $\mathcal E Y^{6+2u}$ are
$$
 E^{7/2}\sum_{j\le Y^2}j^{-2},\quad
 e^{(2+1/\sqrt2)T/2.1}\sum_{j\le Y^2}j^{-1},\quad
 e^{(\sqrt5+.1)T/2.1}\sum_{j\le Y^2}j^{-2}.
$$
These use the moving pairing divisor even at overlapping levels. Each exponential rate exceeds $1/C$.

For nonunipotent ranks three and four away from minus identity let $z_m$ mark modular rank at most two or scalar minus, $r_m$ rank at most one and $x_m=r_m a$, likewise on $n$. The label count per side is $\ll\mathcal E Y^2 z_m x_m$. A nonzero third minor and entry of $\gamma+I$ control the choices. By trace and determinant divisibility $W=[x_m,x_n]\ll E$, and $x_m x_n\le Wh^2\le4WU^2$. Pay $z_m,z_n$ once by the independent prescription bound.

For $\operatorname{rad} W<Y^{.19}$ use $W\le Y^{.38}\le Y^{.42}$. Otherwise retain the prefix of distinct primes first reaching $Y^{.19}$. Its product $Q\le Y^{.21}$ since $\log P=o(\log Y)$. Each of those primes has rank at most one. There are at least $\prod_{q\mid Q}(q^3-1)\gg Q^3$ fixed primitive vectors with stabilizer index $\prod_{q\mid Q}(q^4-1)$ by CRT. Periodization over vectors gives $\mathcal E(Q^{-3}e^{2T}+Qe^{1.7T})$. Summing over all integers in the interval, the three powers **before** adding $2u$ are
$$
 4.42+2v,\qquad 5+2v-.38,\qquad 5+1.7v+.42 .
$$
The residual range exponent is at most $2+\lambda/C-\lambda\min(2,1.7+1/v)<0$. All six noncentral rank powers are below $10-.060$ even after adding $2u\le.05$.

## Eight

Take $T=.400C\log Y$ in the [signed returns](https://github.com/isogeny-labs/crypto/blob/c72a5ea7423585fec2fa1742c72a4dddde737fca/research/quartic_cyclic_20261212/RETURNS.md). The global signs cost at most $\mathcal E Y^{6+u}$ by the first moment on the full projected labels.

For noncentral signed unipotents, with $t$ marking scalar primes, the bound is $\mathcal E Y^4 h\,t(mn)t(h)$. For scalar parts $a,b'$ of the coprime residual quotients after removing $h$, prescribe $ha,hb'$ at cost $\mathcal E Y^{2u}/(h^2ab')$. A nonzero signed entry controls scalar choices. Keep $j=t(h)$ and its common sign condition. The residual sum of $j^2/h$ over multiples of $j$ costs $O(j\log Y)$, admissible against the three inverse powers $j^{-2},j^{-3},j^{-4}$.

Otherwise use both nonzero signed second minors to control the rank-at-most-one divisors $z_m,z_n$ for either sign. The labels cost $\mathcal E Y^2 h z_m z_n t(m)t(n)$. Keep $j=t(mn)\ll e^{T/v}$ by the signed trace-square or determinant calculation. Use $h\le Y$, $t(m)t(n)\le j^2$, and pay both $z$ products once. At most $2^{2k}$ sign patterns arise. Differences in each pattern are principal, so the original-center packing with radius $2.5\log j$ costs $\mathcal E Y^{3+2u}e^{2T}\sum_{j\ll e^{T/v}} j^{-1/2}$.

The two resulting powers are at most
$$
 4+(2+1/\sqrt2)(.400)C/2.1+2u,\qquad 3+2.2(.400)C+2u.
$$
Both are below six. Evaluation gains $Y^{-.400}$, giving the claimed dimensions. ∎
