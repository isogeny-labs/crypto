# Counting large eigenvalues extends the first-link lower bound

**Result.** In the signed plane-quartic first-link model below, constant success requires expected cold work

$$
\Omega(r^{5/18})\quad\text{for }m=O(r^{7/24}),\qquad
\Omega\!\left(\frac{r^{13/48}}{\log(2r)^{9/16}}\right)\quad\text{for }m=O(r^{1/3}).
$$

The second bound implies $\Omega(r^{27/100})$, since $13/48-27/100=1/1200$. More generally the work exponent stays strictly above $1/4$ for every fixed menu power $\alpha<4/9$. [pcc:unverified]

[PR #7837](https://github.com/isogeny-labs/crypto/blob/28feb064ee8c4c4b1b305e8517d75d7aa27b78d7/research/quartic_centered_lags_20261211/README.md) applied a uniform upper bound to the largest nonconstant lag eigenvalue. This proof uses the total squared magnitude of the largest $m-1$ eigenvalues. The eighth moment controls that total even if some individual eigenvalues are as large as the interval length. See the [frozen protocol](MODEL.md) and [independent finite checks](CHECKS.md).

## 1. The model and probabilistic reduction

Work along any unbounded family of smooth plane quartics over prime fields of size $p$, with rational origin and full Jacobian of prime order $r$. The $N=\Theta(p)$ rational points embed as a set $P$ in the group and $r=\Theta(p^3)$. Choose any additive identification with $\mathbf F_r$ before the input draw. Fix a base $F\subset P$ containing zero of size $B=O(\sqrt p)$, a public menu $U\subset\mathbf F_r^\times$ of size $m\ge1$ and a list of at most $s=O(1)$ signed triple sums with fixed offsets. Each coefficient is $1$ or $-1$. Permit filtering and permutations. These choices are independent of the generator, target and trial outcomes. Condition on any independent public coins.

Retain the [L2 rules](https://github.com/isogeny-labs/crypto/blob/8a72f285699d3f7522d0e5450cbada3a036fb9d3/research/quartic_linked_bounds_20261211/L2/MODEL.md). Draw the input generator $g$ once, uniformly nonzero or as the sum of three independent uniform point classes conditioned on a nonzero sum. Allow any nontrivial target multiple. All graph labels, disconnected components and prior outcomes can persist. Additional paid line queries are allowed before or between walks. Each exposes at most four labels. Before each fresh start choose $u\in U$ and a positive paid prefix length using the input and full history. Given all of this, each possible start $X$ has conditional mass at most $1/(r-1)$. Positions are $X+iug$ with no intervening lines. A trial admits at most one triple, containing a base entry and hence at most two new off-base labels. No other free source of graph labels is allowed.

Recovery requires a first linked row, with every off-base entry root-connected before insertion. A walk ends at that link, its planned length or global truncation. Voluntary early restarts pay the entire reservation. Cold work includes setup, line queries, trials including misses, graph updates, elimination on the surviving dimensions, descent, retries and certification. The count needs at least a unit per base entry, line and trial, and nonnegative other charges.

Write $q=r-1$, $2\le W<r/2$ for an integer work horizon and $L=W-1$. For each $z\in P\setminus F$, let $S_z$ be the classes representable with $z$ and a base entry. Define

$$
C(h)=\sum_z |S_z\cap(S_z-h)|,\qquad
H(g)=\sum_{d=1}^L C(dg),\qquad M(g)=\max_{u\in U}H(ug).
$$

For fixed $g$, the first-link probability by $W$ is at most $W[3sB(B+4W)^2+M(g)]/q$. The dictionary before a walk has at most $B+4W$ labels. A supported triple has at most three choices of base slot, $B$ base entries, two dictionary entries and $s$ interpretations. A first link outside the dictionary must share a label with an earlier admission in the same walk. For a prefix clipped to $n$ trials by remaining work, counting the earlier position and a value in the lag intersection bounds those possible starts by $nH(ug)$. The dictionary count also gets a factor $n$. Apply the conditional atom cap at each reached start and sum expectations. The clipped lengths through the first link total at most $W$ on every path. This accounts for adaptive histories without multiplying by the number of possible histories.

Use normalized uniform measure on the $q$ nonzero classes for the means and norms below. Set $\mu=\mathbb E C$ and $f=C-\mu$ on this group. From [L3, equations (2)–(4)](https://github.com/isogeny-labs/crypto/blob/483720f7290333fc07c3fea55816d933c098a1d8/research/quartic_stride_maximum_20261211/NOTE.md),

$$
\sum_h C(h)^2\le (N-B)^2(6s)^4\left((BN)^4/r+256p^2(2B^2-B)\right)=O(N^2r).
$$

Here degree-two rigidity gives unique nonzero point differences and hence base energy $2B^2-B$. The curve character bound gives magnitude at most $4\sqrt p$ for nontrivial additive character sums over $P$. Parseval applied to the base-point convolution gives the parenthesized term. A sum of at most $6s$ translated, independently reflected convolutions dominates each support indicator. Nonnegativity bounds its correlations and the Fourier triangle inequality gives the stated fourth power. In particular $\mu,\|f\|_2=O(N)$.

For the second generator law, special degree-three divisors occur in canonical line sections. There are at most $24(p^2+p+1)$ ordered special triples. Each ordinary class has at most six ordered triples by Riemann–Roch. Zero rejection leaves at least $N^3-24(p^2+p+1)-6=\Theta(r)$ draws. Thus the special portion costs $O(1/p)$ in probability once per input. The ordinary subprobability has bounded density relative to uniform. Use that bound on the nonnegative maximum, without assuming scaling invariance of the point law. For either law we have

$$
P_W\ll p^{-1}+\frac{WB(B+4W)^2}{r}+\frac{W}{r}\mathbb E M. \tag{1}
$$

All bounds are uniform for the stated fixed model constants. There is no pointwise guarantee for each generator.

## 2. A bound by the largest part of the spectrum

The dilation sum $T f(g)=\sum_{d=1}^L f(dg)$ is diagonal in the orthonormal multiplicative characters $\chi$ of $\mathbf F_r^\times$. Its eigenvalues are $S_\chi=\sum_{d=1}^L\chi(d)$. Write $b_\chi=|S_\chi|^2$ and $A_k=\sum_{\chi\ne1} b_\chi^k$. The principal term is separate, $H=L\mu+Tf$.

**Threshold argument.** Split $f$ orthogonally into modes with $b_\chi>t$ and the remainder, for $t>0$. Both pieces are real by conjugate symmetry. For the large modes, Fourier inversion and Cauchy–Schwarz bound the supremum of the output by $\|f_{\rm large}\|_2(\sum_{b_\chi>t,\chi\ne1}b_\chi)^{1/2}$. There are at most $A_k/t^k$ such modes. For the other modes the output has norm at most $\sqrt t\|f_{\rm small}\|_2$. The expected maximum of its $m$ translates $Y_u$ is at most $\sqrt{m-1}$ times that norm. Indeed the translates have mean zero and, writing $\bar Y$ for the menu average, $(\max_u Y_u-\bar Y)^2\le (m-1)\sum_u (Y_u-\bar Y)^2/m$ pointwise. This follows by applying Cauchy–Schwarz to the other entries. Averaging and bounding the latter sum by the uncentered sum gives the claim.

Combining by Cauchy–Schwarz across the two pieces bounds $\mathbb E M-L\mu$ by

$$
\|f\|_2\sqrt{A_k t^{1-k}+(m-1)t}.
$$

Taking $t=(A_k/(m-1))^{1/k}$ for positive numerator and denominator gives the desired exponents. In the degenerate cases the centered mean maximum is zero.

**Sharper finite version.** Select one maximizing $u(g)$ at each $g$, breaking ties deterministically. Define $a(y)=\#\{g:u(g)g=y\}$. Each fixed multiplier is a permutation, so $0\le a\le m$ and $\mathbb E a=1$. Thus $|\widehat a(\chi)|\le1$ for normalized Fourier coefficients, and $\sum_{\chi\ne1}|\widehat a(\chi)|^2=\mathbb E a^2-1\le m-1$. By Parseval,

$$
\mathbb E M-L\mu=\mathbb E[a\,Tf]
\le\|f\|_2\left(\sum_{\chi\ne1}b_\chi|\widehat a(\chi)|^2\right)^{1/2}
\le\|f\|_2\left(\sum_{j=1}^{m-1}b_{(j)}\right)^{1/2}, \tag{2}
$$

where $b_{(j)}$ are the nonprincipal values in decreasing order. To see the last inequality, move any weight outside the largest $m-1$ positions to unused capacity inside. Each position has capacity one. This argument also yields the threshold form $(m-1)t+\sum_{\chi\ne1}(b_\chi-t)_+$ for the squared factor. The minimum over $t\ge0$ equals the displayed partial sum. Hölder now gives, for any fixed integer $k\ge1$ and $m\ge2$,

$$
\mathbb E M\le L\mu+\|f\|_2 (m-1)^{(k-1)/(2k)} A_k^{1/(2k)}. \tag{3}
$$

A singleton menu has exact mean $L\mu$. The counting vector is an analytic device for the maximum, with no requirement that a policy know which multiplier attains it.

## 3. Product collisions with wraparound

Let $D_k(n)$ count ordered products of $k$ integers in $[1,L]$ equal to $n$ over the integers. Put $X=L^k$ and $R_k(u)=\sum_{n\equiv u\bmod r}D_k(n)$. No product is zero modulo $r$ since $L<r$ and $r$ is prime. Multiplicative orthogonality gives the exact identity

$$
A_k=q\sum_{u\ne0}R_k(u)^2-X^2
=q\sum_{u\ne0}(R_k(u)-X/q)^2. \tag{4}
$$

The subtracted $X^2$ is the principal character. There are at most $\lceil X/r\rceil$ integers in any residue class in $[1,X]$. Cauchy–Schwarz gives $\sum R_k^2\le\lceil X/r\rceil\sum D_k^2$. This factor accounts for distinct integer products colliding modulo $r$.

**Integer collision lemma.** With $J_L=\sum_{n=1}^L 1/n$,

$$
\sum_n D_k(n)^2\le 4^{k-1}L^k J_L^{(k-1)^2}. \tag{5}
$$

Every equal-product pair of ordered tuples is realized as the row and column products of a positive integer $k$ by $k$ matrix. For each prime separately distribute the row valuations to column demands with the same total, then multiply the resulting prime powers entrywise. Each matrix determines one pair, so counting matrices with every row and column product at most $L$ suffices.

Fix the leading $(k-1)$ by $(k-1)$ block with row products $u_i$, column products $v_j$ and total product $D$. Its entries lie in $[1,L]$. The last column above the corner has entries $x_i\le L/u_i$, and the last row to the left has $y_j\le L/v_j$. The corner has at most $L/\sqrt{\prod_i x_i\prod_j y_j}$ choices, by the smaller of its two bounds. Sum using $\sum_{n\le Y}n^{-1/2}\le2\sqrt Y$. The result per block is at most $4^{k-1}L^k/D$. Summing independently over the block entries gives (5), also valid for the empty block at $k=1$. In particular,

$$
A_k\le 4^{k-1}(r+L^k)L^k(1+\log L)^{(k-1)^2}. \tag{6}
$$

This last inequality discards the subtraction only for an upper bound. It does not assert that the nonprincipal moment has this size.

## 4. Work and optimal integer moment for this envelope

For $k=4$, (1), (3) and (6), with $\ell=\log(2r)$, give

$$
P_W\ll p^{-1}+W r^{-1/2}+W^3 r^{-5/6}+W^2 r^{-2/3}
+ m^{3/8}\ell^{9/8} r^{-2/3}
\left(r^{1/8}W^{3/2}+W^2\right). \tag{7}
$$

The $W^2 r^{-2/3}$ term comes from the constant mode. For any fixed menu power $m=O(r^\alpha)$ the following are lower bounds on expected work for constant success.

| Range | Work scale |
|---|---|
| $0\le\alpha<8/27$ | $r^{5/18}$ |
| $8/27\le\alpha<4/9$ | $r^{1/3-3\alpha/16}/\ell^{9/16}$ |
| $\alpha=4/9$ | $r^{1/4}/\ell^{3/4}$ |

At the first boundary the full $r^{5/18}$ scale also holds for $m=O(r^{8/27}/\ell^3)$. The pure-power claim at $7/24$ has slack since $7/24<8/27$.

To verify the table, take $W$ to be the floor of a small constant $c$ times the indicated scale. When the work power $w$ is above $1/4$, $W^4/r$ grows without bound even with the indicated logarithm. The last parenthesis is then $O(W^2)$. At $w=5/18$ its contribution including the prefactor has power $3\alpha/8-1/9$, equal to $-1/576$ at $7/24$. In the second row $2w+3\alpha/8=2/3$ and $W^2$ cancels the log factor. At $4/9$ the $r^{1/8}W^{3/2}$ part dominates and the log exponent $3/4$ cancels its loss. That row gives no strict gap. In all cases the remaining terms in (7) are $o(1)+O(c^3)$. Given eventual success probability at least $\eta>0$, first make $c$ sufficiently small and then take $r$ large so that $P_W<\eta/2$. At least $\eta/2$ of the input and policy probability mass costs more than $W$, giving the expected-work result. The floor changes no power of $r$ and can only decrease the upper estimates.

**Why the eighth moment suffices.** Ignore logarithms solely for comparing powers. For $1/4\le w\le5/18$ and $0\le\alpha\le1$, the exponent of the multiplier of $\|f\|_2$ from (3) and (6) is

$$
g_k(w,\alpha)=\frac{\alpha}2+\frac w2+
\frac{\max(1,kw)-\alpha}{2k}.
$$

For $k\le3$, the minimum is at 3 since $(1-\alpha)/(2k)$ decreases. For $k\ge4$, it is at 4 since $-\alpha/(2k)$ increases. Their difference is $g_3-g_4=1/6-w/2-\alpha/24$. It is strictly positive for $\alpha\le4/9$ throughout this work range. Thus $k=4$ is optimal there, up to ties at zero menu power. At $w=1/4$ it remains optimal for every $\alpha\le1$. The last-term exponent is then $w-2/3+g_4=3\alpha/8-1/6$. For every $k$ the candidate exponent increases with $w$ with slope at least $3/2$, so there is no strict fourth-root gap from this envelope at or beyond $\alpha=4/9$. Taking convex combinations by interpolating moment norms cannot beat both adjacent bounds, since the log of the interpolated factor is bounded by their corresponding weighted average.

This is an optimization of the stated estimates. It does not exclude a smaller nonprincipal variance in (4), additional geometric restrictions on the spectrum of $f$, or a different first-link analysis. The bounds concern a necessary event under the frozen rules. They establish neither a success probability matching the estimate nor a lower bound for unrestricted discrete-log algorithms.
