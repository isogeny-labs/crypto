# Centered lag sums extend the plane-quartic menu range

**Theorem.** Under the [frozen L5 protocol](MODEL.md) and the signed point-sum first-link model below, any fixed positive success probability requires expected cold work $\Omega(r^{5/18})$ whenever

$$
m=O\!\left(\frac{r^{145/648}}{(\log(2r))^{1/18}}\right).
$$

This includes the requested $m=O(r^{2/9+1/700})$. The exponent increment available before the logarithmic correction is $1/648$. For a pure power menu the full result holds for every fixed exponent strictly below $145/648$. At the exact pure power $m=O(r^{145/648})$ the argument gives $\Omega(r^{5/18}/(\log(2r))^{1/70})$. [pcc:unverified]

The change from [L3](https://github.com/isogeny-labs/crypto/blob/483720f7290333fc07c3fea55816d933c098a1d8/research/quartic_stride_maximum_20261211/NOTE.md) is to separate a constant from the lag sums **before** taking the maximum. The remaining dilation average is diagonal in multiplicative characters. A short-interval estimate gives a saving on its entire nonconstant spectrum. No independence of strides, restarts or lags is used.

## Hypotheses and inherited count

Take an unbounded family of smooth plane quartics over prime fields of size $p$, with rational origin and full Jacobian of prime order $r$. Write $P$ for the $N=\Theta(p)$ rational point classes, with $r=\Theta(p^3)$. Choose any reference isomorphism of the additive group with $\mathbf F_r$ before sampling. The base $F\subset P$ includes zero and has $B=O(\sqrt p)$ points. Each ordered triple can represent classes from a fixed list of at most $s=O(1)$ signed point sums with coefficients $\pm1$ and fixed offsets. Allow filtering and permutations. The representation rules, base and public set $U$ of $m\ge1$ distinct nonzero multipliers are fixed independently of the generator, target and walk outcomes. Condition on any independent public coins.

Use all [L2 rules](https://github.com/isogeny-labs/crypto/blob/8a72f285699d3f7522d0e5450cbada3a036fb9d3/research/quartic_linked_bounds_20261211/L2/MODEL.md). The input generator is drawn once, uniformly from nonzero classes or as a sum of three independent uniform point classes with zero rejected. The target may be any nontrivial multiple. Before each walk the policy can retain the full history and graph, including disconnected labels, and make additional charged line queries. Conditional on the input and history it chooses a multiplier and paid positive prefix length **before** drawing the fresh start, whose conditional atoms are bounded by $1/(r-1)$ given all these choices. The positions are $X+iug$. There are no intervening line queries. Each trial admits at most one triple and each admission contains a base entry. Each earlier line can expose at most four labels and each admission at most two off-base labels. There is no other free source of labels.

Success requires a first linked row whose off-base entries were root-connected before insertion. Walks end at the first link, truncation or planned length. A voluntary early restart pays the reserved prefix. Cold work charges setup, lines, graph updates, all trials, retries, elimination on surviving dimensions, descent and certification. Each base entry, line and trial costs at least one unit. The proof only needs these unit charges and nonnegativity of the rest.

Let $W$ be an integer horizon, $L=W-1$, $q=r-1$. Assume $W\ge2$ and $2L^2<r$, automatic for the asymptotic horizons below. Let $S_z$ contain the classes represented with off-base label $z$ and some base point. Define

$$
C(h)=\sum_{z\in P\setminus F}|S_z\cap(S_z-h)|,\qquad
H(g)=\sum_{d=1}^L C(dg),\qquad M(g)=\max_{u\in U}H(ug).
$$

For fixed generator $g$ the first-link probability by $W$ is at most

$$
\frac Wq\big(3s B(B+4W)^2+M(g)\big). \tag{1}
$$

Indeed the dictionary before a walk has at most $B+4W$ labels. Count triples supported there by choosing a base slot and its point and two dictionary labels. A first link outside this dictionary must repeat an off-base label seen earlier in the same walk. For a prefix of length $n$ clipped by remaining work, count starts by choosing the earlier index and a value in the corresponding intersection at lag $d$. This gives at most $nH(ug)$ starts for that case. The supported case contributes at most $3nsB(B+4W)^2$. Use the conditional atom cap and sum conditional expectations at reached starts. The clipped lengths through the first link sum to at most $W$ on every path since all prior reservations are paid and the last one is clipped. Taking the maximum at fixed $g$ before averaging accommodates all adaptive choices.

We use the following geometric input from L3 (2)–(4),

$$
\sum_h C(h)^2\le (N-B)^2(6s)^4\left((BN)^4/r+256p^2(2B^2-B)\right)=O(N^2r). \tag{2}
$$

Briefly, nonhyperellipticity makes nonzero differences unique, giving base energy $2B^2-B$. Nontrivial **additive** characters of the Jacobian sum over $P$ with magnitude at most $4\sqrt p$ by the curve character bound derived in L3. Parseval bounds the squared correlation norm of the convolution of base and point indicators by the parentheses in (2). Each $S_z$ is dominated by at most $6s$ translated convolutions with either factor possibly reflected. Their Fourier magnitudes agree. Nonnegativity bounds the indicator correlations by the majorant correlations, and triangle inequalities give (2). Arbitrary assignments of labels to classes need not satisfy this estimate.

## Dilation operator and menu maximum

From now on all norms and means are under the uniform probability measure on $\mathbf F_r^\times$ unless specified. Put $\mu=\mathbb E C$, $f=C-\mu$. By (2), $0\le\mu=O(N)$ and $\|f\|_2=O(N)$. The value $C(0)$ never enters this centering. The operator $T_L f(g)=\sum_{d=1}^L f(dg)$ has an orthonormal basis of **multiplicative** characters $\chi$ with eigenvalues $S_\chi=\sum_{d=1}^L\chi(d)$. With $\widehat f(\chi)=\mathbb E f\overline\chi$, Parseval gives

$$
H=L\mu+T_Lf,\qquad
\|T_L f\|_2^2=\sum_{\chi\ne1}|S_\chi|^2|\widehat f(\chi)|^2
\le \Lambda_L^2\|f\|_2^2,\qquad
\Lambda_L=\max_{\chi\ne1}|S_\chi|. \tag{3}
$$

In fact $C$ is even so only even characters contribute. The full nonprincipal bound suffices. The principal eigenvalue $L$ multiplies $\mu$ exactly once.

For numbers $Y_u=H(ug)$ with menu average $\bar Y$, the centered entries sum to zero. Cauchy–Schwarz on the other $m-1$ entries gives

$$
(\max Y_u-\bar Y)^2\le \frac{m-1}{m}\sum_u(Y_u-\bar Y)^2.
$$

The singleton case holds directly. Replace $\bar Y$ **on the right** by $L\mu$, increasing the sum of squares. Average using that $g\mapsto ug$ permutes nonzero classes and apply Cauchy–Schwarz to the left. This gives

$$
\mathbb E M\le L\mu+\sqrt{m-1}\,\|T_L f\|_2
\le L\mu+\sqrt{m-1}\,\Lambda_L\|f\|_2. \tag{4}
$$

For the point-sum law, at most $24(p^2+p+1)$ ordered special triples lie on canonical lines, by Riemann–Roch for degree three. Each ordinary class has at most six ordered representatives. Zero rejection leaves at least $N^3-24(p^2+p+1)-6=\Theta(r)$ triples. The special portion thus costs $O(1/p)$ in probability **once per input**. The regular subprobability has density $O(1)$ relative to the nonzero uniform law. Apply that density bound to the nonnegative $M$ in (1). There is no claim that scaling preserves the point law. Combining (1)–(4) gives, for either law,

$$
P_W\ll p^{-1}+\frac{WB(B+4W)^2}{r}
+\frac{W^2}{r^{2/3}}+\frac{W\sqrt m\,\Lambda_L}{r^{2/3}} . \tag{5}
$$

The constants are uniform given the fixed model bounds. This averages over the generator, leaving individual exceptional generators possible.

## Exponents and logarithms

Let $\ell=\log(2r)$. Besides $\Lambda_L\le L$, the [short-sum proof](SHORT_SUMS.md) gives for each fixed integer $k\ge2$

$$
\Lambda_L\ll_k L^{1-1/k}r^{(k+1)/(4k^2)}\ell^{1/(2k)}.
$$

Take $m=O(r^\alpha)$ and $W=\lfloor c r^{1/4+x}\rfloor$, $0\le x\le1/36$, with a small fixed $c>0$. Write $D=(1/3-\alpha)/2$. The last term in (5) is bounded by a constant times

$$
c^{2-1/k}r^{2x-D-s_k(x)}\ell^{1/(2k)},\qquad
s_k(x)=x/k-1/(4k^2).
$$

The trivial estimate has $s=0$ and no logarithm. Completing the square,

$$
s_k(x)=x^2-(1/(2k)-x)^2 .
$$

At $x=1/36$ the unique optimum is $k=18$ with saving $1/1296$. The limiting menu exponent is $2/9+2/1296=145/648$. At the requested power the residual term is $O(c^{35/18}r^{-13/226800}\ell^{1/36})$ since $1/1296-1/1400=13/226800$. Thus the logarithm is absorbed. Equivalently an $r^\epsilon$ formulation requires $\epsilon<13/226800$. At the limiting menu power a denominator $\ell^{1/18}$ in $m$ cancels the logarithm after taking a square root. With no denominator in $m$, putting $\ell^{1/70}$ in the denominator of $W$ instead cancels it since $(35/18)/70=1/36$.

For all these horizons, $WB(B+4W)^2/r\ll W r^{-1/2}+W^3 r^{-5/6}=o(1)+O(c^3)$ and $W^2/r^{2/3}=o(1)$. The floors and replacing $L$ by $W$ only decrease the upper estimates. For eventual success at least $\eta>0$ choose $c$ small enough to put the total below $\eta/2$ for large $r$. Then probability at least $\eta/2$ is spent on paths costing more than $W$, yielding the expected-work statements. The argument is conditional on the specified model and family, with no assumption about how many such prime orders occur.

## All menu powers and the boundary of this estimate

For $0\le\alpha<1/3$ the optimized work power is $1/4+x_*$, where

$$
x_*=\min\left\{\frac1{36},\ \max\left\{\frac D2,\ \sup_{k\ge2}\frac{D-1/(4k^2)}{2-1/k}\right\}\right\}.
$$

This is the best power in the displayed estimates, allowing the stated logarithmic corrections. For a direct way to evaluate it, set $s(x)=\max(0,\sup_{k\ge2}s_k(x))$. For $x>0$ take $1/(2k)$ nearest to $x$, with ties at $(1/k+1/(k+1))/4$. The best integer exists because the sequence decreases to zero. The function $2x-s(x)$ is continuous and strictly increasing from zero, since all slopes of $s_k$ lie in $[0,1/2]$. Take the cap if feasible, otherwise solve $2x-s(x)=D$ on the indicated piece. For any uncapped equality with maximizing integer $k$, divide the work scale by $\ell^{1/(4k-2)}$ to obtain an actual $\Omega$ bound. At a tie the larger $k$ gives the smaller log loss. Strict slack at the cap needs no logarithm. No parameter growing with $r$ is substituted into a fixed-$k$ estimate.

At $\alpha=1/3$ we have $D=0$. For every $0<x\le1/36$ even the continuous relaxation gives $2x-s(x)\ge 2x-x^2>0$. Thus this use of the Burgess envelope cannot establish a strict fourth-root gap there. For $1/3\le\alpha\le1$, using $W$ below the fourth root makes every $s_k$ nonpositive. The trivial lag estimate and the first-admission count from L3 give the work power $\max(1/6,1/3-\alpha/4)$. Indeed an admission has probability at most $3sWBN^2/q$ by counting starts, using the same pre-start accounting. These limitations concern a particular upper estimate on a necessary event. They give no construction attaining the boundary, and no impossibility for other proofs or algorithms.

See [finite verification and replay](CHECKS.md) for the geometric inputs, tests, exact counts and proof status.
