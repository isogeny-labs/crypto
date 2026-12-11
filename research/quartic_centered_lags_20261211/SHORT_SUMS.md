# A short-interval Burgess estimate in the needed range

This appendix derives the particular bound used in the [main argument](README.md). It follows the shift and moment method of D. A. Burgess, *On character sums and L-series. II*, Proc. London Math. Soc. (3) **13** (1963), 524–536. We supply the argument here to specify the range and logarithm. The deep input is the classical Weil bound for complete multiplicative character sums.

For prime $r$, let $\chi$ be any nonprincipal character of $\mathbf F_r^\times$, extended by zero. For fixed integer $k\ge2$ and $1\le L$ with $2L^2<r$, we have

$$
\left|\sum_{d=1}^L\chi(d)\right|
\ll_k L^{1-1/k}r^{(k+1)/(4k^2)}(\log(2r))^{1/(2k)}. \tag{S}
$$

All characters have the same implied constant. No hypothesis on the order beyond nontriviality is needed. The restriction on $L$ makes the collision estimate elementary.

## Complete moment

Put $V=\lfloor r^{1/(2k)}\rfloor$. Expanding gives

$$
\sum_{x\bmod r}\left|\sum_{b=1}^V\chi(x+b)\right|^{2k}
\ll_k rV^k+\sqrt r\,V^{2k}\ll_k rV^k .
$$

In a tuple of $2k$ shifts, those without a singleton use at most $k$ distinct shifts. There are $O_k(V^k)$ of these, each costing at most $r$. For the rest let $e>1$ be the order of $\chi$. Replace a conjugate by exponent $e-1$, valid also at zeros. The resulting polynomial product of shifted linear factors has at most $2k$ distinct roots. A singleton has multiplicity 1 or $e-1$, precluding a constant times an $e$th power over the algebraic closure. The Weil bound for a polynomial with $d$ distinct roots in this case gives absolute sum at most $(d-1)\sqrt r$. This distinct-root version, for example Lidl and Niederreiter, *Finite Fields*, 2nd ed., Theorem 5.41, avoids a constant growing with $e$.

## Shifts and collisions

Prove (S) with $L$ replaced on the right by $H$ for every interval $(M,M+H]$ with $M\ge0$ and $M+2H\le 2L$, by strong induction on the positive integer $H$. Fix $c=64$. For $H<2cV$ use the trivial bound, since $H^{1/k}\ll_k r^{1/(2k^2)}\le r^{(k+1)/(4k^2)}$. Otherwise put $A=\lfloor H/(cV)\rfloor$, so $H/(2cV)\le A\le H/(cV)$.

Average the interval sum shifted forward by $ab$ over $1\le a\le A$, $1\le b\le V$. Each difference is a difference of two interval sums of length $ab\le H/c$, with left endpoints $M$ and $M+H$. Both satisfy the required margin for induction. If the proposed constant is $K_k$, their joint cost is bounded by $2c^{-(1-1/k)}\le1/4$ times the proposed right side including $K_k$.

For the average itself write $\nu(x)$ for the number of pairs $(n,a)$ with $M<n\le M+H$, $1\le a\le A$ and $n/a=x\bmod r$. Factoring out $\chi(a)$ and using the triangle inequality bounds the absolute average by

$$
\frac1{AV}\sum_x \nu(x)\left|\sum_{b=1}^V\chi(x+b)\right|.
$$

We have $\sum\nu=AH$ and $\sum\nu^2\ll AH\log(2A)$. Indeed, any collision implies $n_1 a_2=n_2 a_1$ over the integers, as both products are at most $2L^2<r$. Write $(a_1,a_2)=j(u,v)$ in lowest terms. Then $(n_1,n_2)=t(u,v)$. For $s=\max(u,v)$ there are at most $2s$ choices of $(u,v)$, at most $A/s$ choices of $j$, and at most $H/s+1$ choices of $t$ from the larger coordinate. Summing over $s\le A\le H$ proves the claim.

## Closing the induction

Hölder with exponents $k/(k-1),2k,2k$ on $\nu^{1-1/k},\nu^{1/k}$ and the short sum bounds the average by

$$
\ll_k \frac{(AH)^{1-1/k}(AH\log(2A))^{1/(2k)}(rV^k)^{1/(2k)}}{AV}
\ll_k H^{1-1/k}r^{1/(2k)}V^{-(k-1)/(2k)}(\log(2r))^{1/(2k)}.
$$

Using $V\ge r^{1/(2k)}/2$ gives the proposed exponent. Choosing $K_k$ large enough absorbs this and the induction error. Taking $M=0,H=L$ gives (S). For the optimization, the formal $k=1$ estimate with exponent $1/2$ is weaker than the trivial bound throughout the work range. It can be discarded without invoking an induction at $k=1$.
