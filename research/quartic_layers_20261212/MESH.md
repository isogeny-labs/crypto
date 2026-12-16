# Mesh widths and endpoint clusters

Use the [layer bound](LAYERS.md) with $R=Q^{3/(3-u)}$ and $\delta=2u/(3-u)$. Let $\sqrt p\,x_i$ be the roots of the real cubic of the [test](README.md), and set
$$
 W=\prod_{i<j}|x_i-x_j|\prod_i\sqrt{4-x_i^2},\quad
 \alpha=.18530+.133u,\qquad \gamma=.212,\qquad w=.025 .
$$
First cover $W\le T=p^{-t}$ at $t=\alpha$ or $\gamma$. The second scale is used only in the split argument. [pcc:unverified]

## Admissible sizes

Apply [the two-center construction](https://github.com/isogeny-labs/crypto/blob/cd65937373ca854e17b34294647069f8dbbf64ff/research/quartic_slots_20261212/BOX.md) with mesh floor $\rho=T^2$. For reference, reflect the normalized roots if necessary to put the short gap first. Denote the dyadic upper bounds after flooring for short gap, span and distances to the left and right endpoints by $j,s,l,r$. Write
$$
 A=\max(l,j),\quad B_1=\max(r,s),\quad C_1=\max(l,s),\quad
 M=\min(A,B_1),\quad d=\min(l,j),\quad e=\min(r,s),\quad
 x=\sqrt{djse},\qquad Q=c p x
$$
for small fixed $c$. Thus $j\le s$, $\max(l,r,s)\asymp1$ and $p^{-1/2}=o(\rho)$. The same integral mesh covers the tuples in $O(M/j)$ centers. Below, multiply normalized widths by $\sqrt p,p,p^{3/2}$ respectively.

* For $r\ge j$ use the translated widths $(e,js,djs)$ with the trace offset. Here $de\le js$, $e(djs)=x^2$ and $p\,djs/e\ge p\rho^2$.
* For $r<j$ order $djs,rs^2$ as $D_1\le D_2$. Translate to the smaller evaluation and shear by the integral divided difference with $|a|\asymp s\sqrt p$, $b'=0$. The gap between centers is comparable to $s$ on the normalized scale since $r<j$ excludes a floored span. Use widths $(j,D_2/s,D_1)$ retaining the trace offset. Then $D_1D_2=s^2x^2$, $D_2\le js^2$ and $ps^2 D_1/D_2\ge pD_1/j\ge p\rho s\ge p\rho^2$.

These imply $L_2,L_3\ge Q$ and the determinant condition by the two width calculations in the linked proof. Indeed $p\rho^2\ge p^{.152}$ and $Q\ge cp\rho^2>p^{.15}$ eventually. At $t=\alpha$ for $g\ge22$ the stronger $Q>p^{.23}$ holds. Also $L_1\ge\sqrt p\,\rho\ge p^{.076}$, so $R/Q=Q^{u/(3-u)}\le p^{1/44}<L_1$ when $Q\le p$.

The [dyadic cancellation](https://github.com/isogeny-labs/crypto/blob/cd65937373ca854e17b34294647069f8dbbf64ff/research/quartic_slots_20261212/BOX.md) gives, with $K=M s x$,
$$
 W_*=j s^2 B_1\sqrt{l A C_1 r}\ll T,\qquad
 \frac{K}{W_*}=\frac1{\max(A,B_1)\sqrt{B_1 C_1}} .
$$
The floor is harmless since a floored endpoint supplies $\sqrt\rho=T$ and a floored gap contributes at most $O(\rho)$. As $\max(A,B_1),\max(B_1,C_1)\asymp1$ and $W_*\ll\min(B_1,C_1)^{9/2}$, one has $K\ll T^{8/9}$. Moreover $x\le js\le M s$, so $x^2\le K$. Thus $Q\ll p^{1-4t/9}$, whence $R\le p$ eventually by $(1-4(.18530)/9)(45/44)<1$. This verifies both additional conditions for the larger modulus.

## Cost per region

The product of the three widths divided by $Q$ and summed over centers is $O(p^2K)$ in either branch. The extra cost is $Q^\delta\ll p^\delta K^{\delta/2}$. Consequently if $K\ll p^{-a_0}$ the count of missed polynomials costs at most $\mathcal E p^{2-S(a_0)}$ where
$$
 S(a_0)=a_0(1+\delta/2)-\delta
$$
including the four dyadic sums.

**Unsplit route to 22.** At $\alpha$ use $a_0=8\alpha/9$ on all shapes. The [ledger](ledger.txt) gives $S(a_0)>B$ through $u=1/22$. At $1/21$ it falls short.

**Split route to 15.** At $\gamma$ use $a_0=8\gamma/9$ on all shapes. For $p^{-\gamma}<W\le p^{-\alpha}$ use the $\alpha$ cover. If $\min(B_1,C_1)\ge p^{-w}$ then cancellation gives $K\ll p^{-\alpha+w/2}$. Use $a_0=\alpha-w/2$. Otherwise $s$ and at least one of $l,r$ are at most $p^{-w}$. All roots are within $2p^{-w}$ of the same endpoint, also after undoing reflection. For these shapes use the next argument.

## Angular majorant at the two central points

Write $x_i=2\cos(2\pi t_i)$ with circle coordinates. In the remaining clusters, all $t_i$ have distance $O(p^{-w/2})$ to zero or all have that distance to $1/2$. Let $n=\lfloor c_1 p^{w/2}\rfloor$ with a small fixed $c_1>0$. Put
$$
 F_n(t)=\left|n^{-1}\sum_{j=0}^{n-1} e^{2\pi ijt}\right|^{12},
 \qquad P_n(t_1,t_2,t_3)=C_0\sum_{v=0,1/2}\prod_i F_n(t_i-v).
$$
For small enough $c_1$ all phases in the appropriate summand have real part at least $1/2$, so $C_0=2^{36}$ suffices. This is nonnegative, bounded by a fixed constant, Weyl invariant and central-even.

For $d_i$ the distance to a common $v$, the [Weyl density](https://github.com/isogeny-labs/crypto/blob/89df5f36dde68c901e4eec0f2d4a162281f2a31e/research/quartic_strips_20261212/ANGLES.md) is bounded by a constant times
$$
 \prod_i d_i^2\prod_{i<j}(d_i+d_j)^4.
$$
Indeed the three long roots contribute the first factors and the two chords per pair contribute the others. Each monomial has total degree 18 and individual exponents at most ten. The elementary bound $F_n(t)\ll\min(1,(n\|t\|)^{-12})$ gives moments of order $j\le10$ bounded by $O(n^{-1-j})$. Integrating yields mean $O(n^{-21})=O(p^{-21w/2})$.

By orthogonality and boundedness the character coefficient Euclidean norm is $O(n^{-21/2})$. Multiplication by the Weyl denominator leaves $O(n^3)$ possible shifted indices with size $O(n)$ since the coordinate bandwidth is $6(n-1)$. The nine dimension factors give dimension $O(n^9)$, so the sum of squared dimensions is $O(n^{21})$. Cauchy now gives **bounded** absolute dimension cost.

Apply the [cellular trace bounds](COUNT.md) with $a_c=21w/2$, $y=(1-a_c)/7$, $Y=p^y$. The curve costs up to $\mathcal E$ are
$$
 p^{5-a_c}Y^{-1+u},\qquad p^4Y^{6+u},\qquad p^{7/2}Y^{10}.
$$
For failures in this band divide by the mass at $p^{-\gamma}$, since $W>p^{-\gamma}$. The savings from two are
$$
 a_c+(1-u)y-\gamma=1-(6+u)y-\gamma,\qquad 3/2-10y-\gamma .
$$
Both exceed $B$ on the full interval. A choice $y=1/7$ ignoring the weight-eight term would fail here. No angular estimate for the clusters with still smaller $W$ is required. ∎
