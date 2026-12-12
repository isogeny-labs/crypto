# Return estimates at the algebraic endpoint

We audit [#7991's return argument](https://github.com/isogeny-labs/crypto/blob/f98b2636efb6b59a38e7faf9506f7d7ed2e8289c/research/quartic_wall_20261212/RETURNS.md) with $v=Cz$, $\delta=1/C$, $\eta=0.400$. With $Y$ now the sieve scale, $l=\log Y$, angular dimension $D$ and one plus partition size $N\le Y$, we propose average absolute dimension bounds
$$
 O(DN^3Y^{10-z}),\qquad O(DN^3Y^{6-\eta}l)
$$
at normalized compact weights seven and eight. [pcc:unverified]

Use independent uniform fifteen-prime products $m,n\in[Y/2,Y]$ in the band of powers $[0.064,0.0675]$ of $Y$. Use [COUNT.md](COUNT.md) for completion. The frequency of a prescribed divisor $d$ is $O(1/d)$ for a proper divisor and $O(l/d)$ in general. For $h=(m,n)$ the reciprocal divisor sum and diagonal probability $O(l/Y)$ give $\mathbf E h\ll l$ and $\mathbf E h^\theta\ll1$ for fixed $0<\theta<1$.

By [the evaluation estimate](FIELD.md) and [common truncation](https://github.com/isogeny-labs/crypto/blob/2d9abb2c1ed1486553eeac17e6487b3fc78fdecf/research/quartic_average_20261212/AVERAGE.md) the interior cost is at most a constant times $DN^3 e^{-\delta T}$ times the integrated fixed label count at displacement $2T$, including the central terms. All local bounds cover deletions. The charts and counted matrices have polynomial height in $Y$ for $T\asymp l$, so a nonzero specified minor has boundedly many band prime divisors. Write $\ll_*$ for fixed log powers on terms with strict power gaps. The new balls lie inside [#7983's balls](https://github.com/isogeny-labs/crypto/blob/8454e154b4802ee05c5fe3d9c1e4549f131ee6a0/research/quartic_axis_20261212/GEOMETRY.md) at the same radius. Thus the periodized subgroup bound for index $d$ still gives
$$
 I_d(T)\ll_*e^{2T}/d+e^{1.7T}.
$$
This uses the original truncated charts, reciprocal index for the constant projection and the full-group local count for the bump norm. No cutoff at a displaced center is needed. The entry and area bounds are $E=e^{T/v}$ and $J=e^{100T/151}$.

## Seven

Let $\lambda=5/4$. For $h=1$ take $U=1$, otherwise use dyadic $U\le h<2U$, with $T=vl-\lambda\log U$. This remains comparable to $l$. After taking out $DN^3 Y^{-z}$, the integrated count including $U^{\lambda\delta}$ must sum to $O(Y^{10})$. Retain actual range probabilities. Identity fits by the fractional moment, and $-I$ costs $O(Y^6 U^{\lambda\delta})$ per range.

At rational rank one of $A=\gamma-I$, let $a,b$ be the products of primes in the two members giving identity, $c=[a,b]$. The full fixed cost on six-space lines is $\ll Y^8 ab$ with at most $2^{30}$ divisor choices per pair. [The line integral](https://github.com/isogeny-labs/crypto/blob/12518584035422c982cd13371a59e8ba2e3a9382/research/quartic_siegel_20261212/UNIPOTENT.md) is bounded by a constant times
$$
 \sum_{0\ne j\in c\mathbf Z}\int_{|j|e^{-2s}\le E} e^{-4s}\,ds
 =\frac{E^2}{4c^2}\sum_{k\ne0}k^{-2}.
$$
Here the compact radical and finite-volume Levi cost constants. Since $ab\le c^2$, the result is $O(Y^{10}U^{\lambda(\delta-2/v)})$. The geometric sum converges and no logarithm is available at $U=1$.

For rank at least two the two products of rank-at-most-one primes are paid by independent divisor frequencies from the bounded exceptional set of a nonzero second minor. For the low ranks retain the remaining $ab\le c^2$ and principal condition. Before the range weight, [the moving-plane integral](https://github.com/isogeny-labs/crypto/blob/3ecc04377271414c1c2aab173479afe96c67e3a9/research/quartic_ranks_20261212/AUDIT.md) costs $\ll_* Y^6 E^{7/2}\sum c^{-2}$, because the moving level at pairing divisor $d$ is $cd$ even for shared primes. The moving minimum bounds the height for the triangular case. [The unipotent plane and flag](https://github.com/isogeny-labs/crypto/blob/12518584035422c982cd13371a59e8ba2e3a9382/research/quartic_siegel_20261212/UNIPOTENT.md) cost
$$
 \ll_* Y^6\left(e^{(2+1/\sqrt2)T/2.1}\sum c^{-1}
                  +e^{(\sqrt5+1/10)T/2.1}\sum c^{-2}\right).
$$
All sums stop by $Y^2$. The shortest-vector restrictions keep the binary shape range logarithmic even at zero last diagonal entry. For the flag the two nonzero simple entries give two valid period integrations and two further inverse level factors. All remaining $U$ powers are negative, and $6+7v/5$ and $6+(2+1/\sqrt2)v/2.1$ are below ten.

### Higher nonunipotent ranks

Exclude $-I$. For each member $m$ write $z_m$ for the product of primes of modular rank at most two or local scalar minus, $d_m$ for those of rank at most one and $a_m$ for identity primes. The two stationary coordinates and moving eigenspace dimensions give cost $\ll Y^2 z_m x_m$, $x_m=d_ma_m$. A nonzero third minor and a nonzero entry of $\gamma+I$ bound the exceptional set. Use the same notation for $n$.

At rank one modulo a prime the moving characteristic polynomial has only eigenvalue one by determinant one. The difference determinant has at least three prime factors with multiplicity. At rank zero the trace difference is divisible by the prime squared and determinant by its fourth power. Thus $W_0=[x_m,x_n]$ divides $\operatorname{tr}A$ and its square divides $\det A$. At rational rank three the trace difference cannot vanish by reciprocity and exclusion of unipotents. At rank four use the determinant. Hence $W_0\ll E$ since $\sqrt J\le E$.

Before dropping the range indicator use $x_m x_n\le W_0 h^2\le4W_0 U^2$. If at most two distinct primes occur in $W_0$, it is at most $Y^{4(0.0675)}$. Otherwise retain the necessary matrix condition of modular rank at most one at three distinct band primes, and pay $W_0\ll E$. Only after these substitutions pay $z_m z_n$ by independent divisor frequencies at the fixed matrix. There are boundedly many subset choices.

For a product $Q$ of three distinct band primes there are $d_Q=\prod_{q\mid Q}(q^4-1)$ primitive vectors, each with stabilizer index $d_Q$ by transvections and Chinese remaindering. A qualifying matrix fixes at least $\prod_{q\mid Q}(q^3-1)\gg Q^3$ such vectors. Sum the integrated count over all stabilizers and divide by this lower bound, giving $\ll_*Q^{-3}e^{2T}+Qe^{1.7T}$. Summing over all possible moduli, even all integers between $Y^{0.192}$ and $Y^{0.2025}$, gives
$$
 \ll_*Y^{-0.384}e^{2T}+Y^{0.405}e^{1.7T}.
$$
The resulting three powers at $U=1$ are
$$
 4.270+2v,\qquad 5+2v-0.384,\qquad 5+1.7v+0.405 .
$$
Their largest is below $9.875$. The residual exponents are at most $2+\lambda\delta-\lambda\min(2,1.7+1/v)<0$. This pays the range sum and logarithms.

## Eight

Use $T=0.400Cl$. The [elliptic quotient](https://github.com/isogeny-labs/crypto/blob/9cf21a41ef13eab8c5f184fbccc78a5ed8368993/research/quartic_unfold_20261212/AVERAGE.md) with $r$ fixed projected lines gives at most $2r+1$ single and $(2q+1)r^2+6r+2$ repeated labels. The global signs cost $O(Y^6\mathbf E h)$. For noncentral signed unipotents use [#7989's separate levels](https://github.com/isogeny-labs/crypto/blob/89df5f36dde68c901e4eec0f2d4a162281f2a31e/research/quartic_strips_20261212/RETURNS.md). With $t(d)$ the product of distinct local scalar primes in $d$, the charge is $\ll Y^4 h t(mn)t(h)$. For fixed matrix the scalar set is bounded. Prescribing the gcd and scalar subsets of products $a,b$ in the coprime quotients costs $O(l^2/(h^2ab))$. Thus $\mathbf E[h t(mn)]\ll_*1$ by divisor expansion of $t(h)$ and a harmonic sum. Keep $c=t(h)$ with the level indicator, using the same global sign at all odd scalar primes. Multiplying the line, plane and flag level powers $-2,-3,-4$ by $c$ costs at worst a harmonic sum. The resulting $Y^4 e^{(2+1/\sqrt2)T/2.1}$ up to logs fits strictly.

Otherwise both signed differences have nonzero second minors. Redefine $z_m,z_n$ to mark primes of rank at most one for either difference. Off these sets every eigenspace has dimension at most two by reciprocal pairing. Thus $r=O(q)$ there, $O(q^2)$ for marked nonscalars and $O(q^3)$ for scalars. This gives $\ll Y^2 h z_m z_n t(m)t(n)$, including deletions. Put $c=t(mn)$. The trace-square difference from sixteen is divisible by $c^2$. If zero, scalar signs agree and the nonzero signed difference determinant is divisible by $c^4$. Thus $c\ll E$.

Charge $h\le Y$ and $t(m)t(n)\le c^2$. Retain the scalar indicator while paying $z_m z_n$ at the fixed matrix. Apply [the original-center packing argument](https://github.com/isogeny-labs/crypto/blob/89df5f36dde68c901e4eec0f2d4a162281f2a31e/research/quartic_strips_20261212/RETURNS.md) for each of at most $2^{30}$ sign patterns. The radius $2.5\log c$ is at most $T+O(1)$ and differences in the same ball are principal. At twice that smaller radius the entry and area bounds are at most $c,c^{250/151}$. For large $c$ the trace and determinant divisibilities force unipotence. [The small-displacement integral](https://github.com/isogeny-labs/crypto/blob/8454e154b4802ee05c5fe3d9c1e4549f131ee6a0/research/quartic_axis_20261212/PACKING.md) is bounded up to logs, including identity, the exact line integral, the two separate plane terms and the flag. Thus the full cost is
$$
 \ll_*Y^3 e^{2T}\sum_{c\ll E}c^{2-5/2}
 \ll_*Y^3 e^{2.2T}.
$$
Here $3+2.2(0.400)C<6$. The global signs require the leading logarithm. Multiplication by the evaluation factor proves the proposed estimates since the other terms $O(DY^8l)$ and $O(DY^{11/2}l)$ fit as in #7991. Lower weights retain $O(DY^{10})$. ∎
