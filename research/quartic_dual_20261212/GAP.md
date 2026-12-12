# Why a fixed metric falls short

We strengthen the [upper bound](KERNEL.md) to a strict, metric-dependent gap. The new ingredient is subadditivity on the whole group. Write $v=Cz$, $\sigma=\sigma_*$, $\alpha=1-\sigma$ and $P(X,Y)=\exp(-(F(X,Y)-vX)/C)$. [pcc:unverified]

## A central maximum and a broad interval

The stable axial slope $\lim F(X,0)/X$ exists by flat subadditivity, using a bounded remainder on fixed intervals. It equals the infimum of the ratios and is at most $v$ by the single-profile bound. If strictly smaller than $v$, the desired logarithmic bound with any fixed coefficient already holds for large $X$. Assume equality. By reflection $2F(X,Y)\ge F(2X,0)\ge 2vX$, so $P\le1$ everywhere in the chamber.

Define
$$
 M(X)=X^{\sigma/2}\max_{|Y-\rho X|\le X/50}P(X,Y).
$$
The single-profile argument of [KERNEL.md](KERNEL.md) gives $M(X)\gg1$ for all large $X$. Indeed outside this central band the integral is $o(1)$ by (4) there and $P\le1$. For future use, with $n$ profiles started by $\sqrt T$ we always have
$$
 I(T)\ll n^\alpha\big(M(T)+T^{1-5\alpha/2}\big). \tag{1}
$$

Let $A=2X$ and let $Y_*$ attain the maximum. Then $Y_*/X\ge\rho-1/50$. Every $0\le Y\le2Y_*$ satisfies
$$
 F(A,Y)\le2F(X,Y_*).
$$
To see this, use the two commuting symplectic planes. Multiply two copies of the diagonal representative with disk lengths $(X,Y_*)$ with a compact rotation in between on the second plane. The first disk length doubles. The second varies continuously from $2Y_*$ at the identity to zero at a quarter turn, since the latter interchanges the two reciprocal diagonal entries. Compact invariance and the metric triangle inequality give the claim throughout. In particular on the band
$$
 -0.12 A\le t=Y-\rho A\le-0.10 A
$$
inside the integration sector,
$$
 P(A,Y)\ge (A/2)^{-\sigma} M(A/2)^2 . \tag{2}
$$
This uses a rotation for the entire interval. A single reflection would control only one point.

## Starting additional profiles

Use the profiles $G_A$ from [KERNEL.md](KERNEL.md), starting at $A_j=2^j A_0$ for $j\ge0$ up to $\sqrt T$. Fix $A_0$ sufficiently large. At each jump the kernel changes from $K_- = G_-^\alpha$ to $K_+=(G_-+f_A)^\alpha$. Use zero for the initial incoming integral. On the band in (2), $f_A\asymp1/A$ and $G_-\ll1/A$ uniformly. Indeed by (1) of [KERNEL.md](KERNEL.md), at distance at least $A/10$ an earlier profile started at $B$ contributes at most a constant times
$$
 (B+\sqrt A)^3/A^4 .
$$
Summing over $B=A/2,A/4,\ldots$ uses $\sum B^3\ll A^3$ and $O(A^{3/2}\log A)\ll A^3$. By concavity or scaling on a bounded interval,
$$
 K_+-K_-\gg A^{-\alpha}
$$
there and the increment is nonnegative everywhere.

The flux includes the moving row. On both sides $R_1=(q_0+O(s(A)),1)$ uniformly and $R_1 U\asymp1$. Therefore
$$
 I(A+)\ \ge\ (1-C_1 s(A)) I(A-)
       +c_1 M(A/2)^2 . \tag{3}
$$
Indeed keep the old kernel with the new row at relative loss $O(s(A))$. Integrate the nonnegative kernel increment against the new row, restricting to (2). Its scale is $A^{1-\alpha-\sigma}=1$. The constants are independent of $T,j$ and the total number of profiles. At the initial section the same lower source bound holds without an incoming term.

Because $\sum_j s(2^jA_0)<\infty$, increasing $A_0$ once gives a positive lower bound for the product of all jump factors. The factors from continuous propagation have the same property by (3) of [KERNEL.md](KERNEL.md). Each source in (3) thus retains a fixed positive fraction up to $T$. As $M(A/2)\gg1$ for all starts,
$$
 I(T)\gg n,\qquad n=\#\{j\ge0:2^jA_0\le\sqrt T\}\asymp\log T.
$$
Combining with (1) forces $M(T)\gg(\log T)^\sigma$ for **all** sufficiently large $T$.

## From divergence to a power

Now start just one profile at $A=\sqrt T$ and propagate to $T$. Its initial integral is at least a constant times $M(\sqrt T/2)^2$ by (2) and $f_A^\alpha\asymp A^{-\alpha}$ on that band. Use (1) with $n=1$, absorbing its vanishing error since the central maximum is bounded below in the normalization above. For a fixed $c_2>0$ and every large $T$ we obtain
$$
 M(T)\ge c_2 M(\sqrt T/2)^2. \tag{4}
$$
The freedom to choose an arbitrary starting section, including its full width, is important.

Set $W(T)=\log(c_2 M(T))$. Choose $T_0$ large enough for (4) and $W(T)\ge1$ for all $T\ge T_0$, using the many-profile lower bound. Then $W(T)\ge2W(\sqrt T/2)$. The coordinate $s_0(T)=\log(4T)$ satisfies $s_0(\sqrt T/2)=s_0(T)/2$. Iterate until the argument has $s_0$ in $[s_0(T_0),2s_0(T_0))$. We get
$$
 W(T)\ge\frac{\log(4T)}{2\log(4T_0)}.
$$
Consequently $M(T)\gg T^\eta$ with $\eta=1/(2\log(4T_0))>0$, decreasing $\eta$ if needed so $2\eta<\sigma$. Reflect the maximizing point at section $T$ and replace $2T$ by $X$. This gives
$$
 F(X,0)\le vX+C(\sigma-2\eta)\log X+O(1).
$$
The constants depend on the metric and field. The argument excludes even a limiting upper logarithmic ratio equal to $\sigma$ for one fixed example. It gives no positive gap uniform over all examples. ∎
