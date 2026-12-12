# Averaging the returns with auxiliary levels

Use the [weighted distribution](SIEVE.md) and [trace reduction](TRACE.md). We propose the following averaged absolute costs after expanding the square, excluding the exact top degree. Here $D$ is angular dimension, $N\le Y$ and $l=\log Y$. [pcc:unverified]
$$
 \begin{array}{c|c}
 \text{normalized compact weight}&\text{dimension cost}\\ \hline
 7 & O(D N^3 Y^{10-z}l^{-\sigma_*/2})\\
 8 & D N^3 Y^{28/5+o(1)}\\
 \le6 & D Y^{10+o(1)}
 \end{array}
$$
In particular the first row has no growing-prime loss.

## Identity and line at seven

Write $h=(m,n)$ for the full gcd, $U=1$ for $h=1$ and otherwise $U\le h<2U$ dyadic. Use [#8002's return argument](https://github.com/isogeny-labs/crypto/blob/6968d7fb8383aef2556cd94d3de712014b86c716/research/quartic_sublevels_20261212/RETURNS.md) with its constants $C,v=Cz$, $\lambda=5/4$ and $d_0=C\sigma_*/2$. Put
$$
 T=vl-\lambda\log U+d_0\log l,\qquad
 e^{-T/C}=Y^{-z}l^{-\sigma_*/2}U^{\lambda/C}.
$$
The radius is comparable to $l$. Every deletion in the expansion uses this same radius for the pair. After extracting $DN^3Y^{-z}l^{-\sigma_*/2}$, including actual probabilities of the ranges, the target is $O(Y^{10})$.

For each fixed group element sum the expanded absolute costs of all deletions **inside** the label count. An auxiliary prime with $e=1,2$ occurrences in the full pair, having $F_q$ fixed lines, contributes exactly $(1+F_q)^e$ before the common weights. The same bound holds up to a fixed factor per core prime allowing the retained subsets of the square, since a repeated core prime contributes at most $(1+F_q)^2+F_q^2$. There are at most thirty such primes. Fixed fractions have already been multiplied by the sheet count in the [integrated formula](https://github.com/isogeny-labs/crypto/blob/6968d7fb8383aef2556cd94d3de712014b86c716/research/quartic_sublevels_20261212/PRODUCTS.md). At identity $F_q=1+q+\cdots+q^5$. Thus the local auxiliary loss over $q^{5e}$ is $1+O(1/q)$, with bounded product since $\sum_{q\mid mn}1/q=o(1)$. Identity costs $O(Y^{10})$ after averaging by the bounded fractional moment $\mathbf E h^{\lambda/C}$.

At rational rank one of $\gamma-I$ the element is a transvection. The moving four-space has two stationary coordinates adjoined for the six-space action. A prime giving identity has the same fixed count as above. Otherwise the fixed lines form a projective hyperplane with $F_q=1+\cdots+q^4$, so the auxiliary loss over $q^{4e}$ is again $1+O(1/q)$. Let $a\mid m,b\mid n$ collect the identity primes in each full member. The cost is $O(Y^8 ab)$ including every deletion.

Keep the joint principal condition at $c=[a,b]$. The original-center product bound gives a shear cutoff $E_1\ll e^{T/v}T^{-d_0/v}\ll Y U^{-\lambda/v}$. By [the line integral](https://github.com/isogeny-labs/crypto/blob/12518584035422c982cd13371a59e8ba2e3a9382/research/quartic_siegel_20261212/UNIPOTENT.md) the integrated count at this level is $O(E_1^2/c^2)$, with no logarithmic factor. We may drop the other local conditions and sum over all choices. The exact sum is
$$
 \sum_{a\mid m,\ b\mid n}\frac{ab}{[a,b]^2}
 =2^{\omega(h)}\prod_{q\mid mn}(1+1/q).
$$
Indeed a solitary prime contributes $1+1/q$, a shared prime $2+2/q$. Thus the range costs
$$
 \ll Y^{10} U^{-\lambda(2/v-1/C)} 2^{\omega(h)}
$$
as a pointwise bound on the integrated contribution of a pair. For large $p$ all selected primes exceed sixteen, so $2^{\omega(h)}\le h^{1/4}$. The exponent $\lambda(2/v-1/C)>1/2$. The dyadic sum converges even discarding the range probabilities here. A per-prime factor four from bounding the whole expansion by its largest term would not suffice at $U=1$.

## Strict terms at seven

For all remaining ranks one can pay for **every** auxiliary prime by the full label size after taking fixed counts. This costs at most $Y^{10\epsilon+o(1)}$ since $d_m d_n\le Y^{2\epsilon}$ for the two auxiliary parts, and absolute expansion and local constants are at most $C_0^{\omega(mn)}$. Only core labels remain in the count. The original harmonic truncation, periods and radius were for the full monomial. We are merely majorizing a nonnegative integrand. The two cores are independent, lie below $Y$ and have divisor probabilities $O(1/e)$ for proper parts and $O(H/e)$ in general. This is all that the following bounds require. We keep $U$ for the full gcd.

Use the [old homogeneous containment](https://github.com/isogeny-labs/crypto/blob/6968d7fb8383aef2556cd94d3de712014b86c716/research/quartic_sublevels_20261212/PRODUCTS.md), $E=e^{T/v}$, $J_2=e^{100T/151}$. In this paragraph fixed log powers may be suppressed. Minus identity costs at most $Y^6$ on cores before weighting. At rank at least two the primes of modular rank at most one belong to a bounded subset of the **core** band by a nonzero second minor of polynomial height. The two corresponding divisors can be paid by independent frequencies at fixed matrix after any use of $U$. For the low ranks retain the principal condition and remaining identity factors $ab\le [a,b]^2$ on cores. As in [#8002](https://github.com/isogeny-labs/crypto/blob/6968d7fb8383aef2556cd94d3de712014b86c716/research/quartic_sublevels_20261212/RETURNS.md), the moving plane costs $Y^6 E^{7/2}\sum c^{-2}$, with the pairing divisor still included in the moving level. The plane and flag unipotent costs are bounded by $Y^6$ times $e^{(2+1/\sqrt2)T/2.1}$ and $e^{(\sqrt5+1/10)T/2.1}$ times the sums of $c^{-1}$ and $c^{-2}$ to $Y^2$. All remaining range exponents are negative.

For the higher nonunipotent ranks use [#7993's core argument](https://github.com/isogeny-labs/crypto/blob/dd63ce69bcdc022835e572c19729417c69846596/research/quartic_contact_20261212/RETURNS.md). For each core mark rank at most two or scalar minus by $z_m$, rank at most one by $r_m$, and put $x_m=r_m a$ with $a$ its identity divisor. The bound per core is $O(Y^2 z_m x_m)$. The exceptional sets are bounded by a nonzero third minor and an entry of $\gamma+I$. Trace and determinant divisibilities give $W=[x_m,x_n]\ll E$ using $\sqrt{J_2}\le E$. Before dropping the range indicator use $x_m x_n\le W h^2\le4WU^2$. Crucially, **only core primes occur in $W$**. With at most two distinct primes it is at most $Y^{0.270}$. Otherwise retain three large core primes with product $Q$ and the modular rank condition before paying $z_m,z_n$. Each qualifying matrix fixes $\gg Q^3$ primitive vectors. The periodized estimate over their stabilizers divided by this number costs $Q^{-3}e^{2T}+Qe^{1.7T}$ up to logs. Sum over $Y^{0.192}\le Q\le Y^{0.2025}$. The powers before the auxiliary charge are
$$
 4.270+2v,\qquad 5+2v-0.384,\qquad 5+1.7v+0.405 .
$$
The remaining $U$ exponent is at most $2+\lambda/C-\lambda\min(2,1.7+1/v)<0$. Even after adding $10\epsilon=0.010$, all six low and high rank powers are below $10-0.115$ by [balance.rs](balance.rs).

## Eight and the other costs

At eight use the original homogeneous radius $T=0.400Cl$. The global signs need separate treatment. For a full pair the projected label size is at most $C_0^{\omega(mn)} (mn)^3 h$ by the local exponents three and seven. Deletions and expansion cost another such factor. This averages to $Y^{6+o(1)}$ by the first gcd moment. There is no $Y^{10\epsilon}$ charge on the global signs.

For other elements forget the auxiliary conditions at cost at most $Y^{10\epsilon+o(1)}$ as above. Use [the elliptic quotient](https://github.com/isogeny-labs/crypto/blob/9cf21a41ef13eab8c5f184fbccc78a5ed8368993/research/quartic_unfold_20261212/AVERAGE.md) and [the signed return estimates](https://github.com/isogeny-labs/crypto/blob/89df5f36dde68c901e4eec0f2d4a162281f2a31e/research/quartic_strips_20261212/RETURNS.md) on the two cores. We detail the probability dependence because the cores need not be uniform on a single dyadic interval.

* For signed noncentral unipotents let $h_0$ be the core gcd and $t(a)$ the product of its argument's local scalar primes. Write the two cores as $m_0,n_0$. The fixed count is $O(Y^4 h_0 t(m_0n_0)t(h_0))$. At fixed matrix the scalar set in the core band is bounded. Prescribing the gcd and the scalar products $a,b$ in the two residual quotients costs $O(H^2/(h_0^2 ab))$ by independence. This cancels $ab$ in $t(m_0n_0)=ab\,t(h_0)$. Keep $c=t(h_0)$ and its principal condition up to the common sign. The sum over $h_0$ divisible by $c$ of $c^2/h_0$ costs $O(c\log Y)$. Multiplication by the three inverse level powers $c^{-2},c^{-3},c^{-4}$ thus loses at most logarithms on summing $c$. The power before auxiliary cost is at most $4+(2+1/\sqrt2)(0.400)C/2.1$.
* Otherwise both signed differences have nonzero second minors. Let $z_m,z_n$ now mark modular rank at most one for either sign, on the cores only. Charge $Y^2 h_0 z_m z_n t(m_0)t(n_0)$. With $c=t(m_0n_0)$, the trace-square and signed determinant argument gives $c\ll E$. Use $h_0\le Y$ and $t(m_0)t(n_0)\le c^2$. Pay $z_m,z_n$ by the same independent core probabilities, keeping the scalar conditions. At most $2^{30}$ sign patterns occur. The [packing at the original center](https://github.com/isogeny-labs/crypto/blob/8454e154b4802ee05c5fe3d9c1e4549f131ee6a0/research/quartic_axis_20261212/PACKING.md) with smaller radius $2.5\log c$ gives $Y^3 e^{2T}\sum_{c\ll E}c^{-1/2}$ up to log factors, using the principal difference of two points with the same signs. The power is at most $3+2.2(0.400)C$.

Both powers plus $0.010$ are strictly below six. Evaluation saves $Y^{-0.400}$.

Finally the support and boundary terms from [TRACE.md](TRACE.md) at seven and eight use $A/M$ and $B/\sqrt M$. These increase under restoring deletions. The full values are $(mn)^4 h$ and $(mn)^{5/2} h^{3/2}$. Averaging with $h\le Y$ costs $Y^{8+o(1)}$ and $Y^{11/2+o(1)}$, respectively, before angular dimension. Both fit strictly. The lower weights use $A\le Y^{10}$ and absorb the absolute expansion cost as stated. ∎
