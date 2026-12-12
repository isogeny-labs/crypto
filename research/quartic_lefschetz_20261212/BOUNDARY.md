# The two small-mass ranges

Use $h(w)=w^3+a w^2+d w+e$ with roots $\sqrt p\,x_i$, $-2<x_1<x_2<x_3<2$. Write $J=\prod_{i<j}(x_j-x_i)$ and $W=J\prod\sqrt{4-x_i^2}$. Normalized coefficient coordinates are $A=a/\sqrt p$, $U=d/p$, $V=e/p^{3/2}$. Put $H=\log p$. The statements below include trace zero. [pcc:unverified]

## Volume and the trace grid

For $0<t\le1$ the number of strict integral triples with $W\le t$ is
$$
 \ll p^3 t^{131/100}+p^{5/2}H^9 t^{277/250}
         +p^2\sqrt t+p^{3/2}.
 \tag{1}
$$

First $\int W^{-1-\rho}\,dA\,dU\,dV$ is finite for $\rho=31/100$. The coefficient Jacobian is $J$. Hence in root coordinates each pair distance contributes exponent $-\rho$ and each of the six endpoint distances exponent $-(1+\rho)/2$. Put
$$
 (v_0,v_1,v_2,v_3)=(x_1+2,x_2-x_1,x_3-x_2,2-x_3).
$$
The sum is four. Order the gaps by size, and eliminate the largest, which is at least one. Every distance is a consecutive sum comparable with the largest gap it contains. This bounds the integrand by a constant times a monomial in the three remaining variables. For integrability it suffices that for every prefix of the smallest gaps the total positive singularity exponent assigned there be less than the prefix length. This follows by integrating in increasing order, enlarging to the ordered simplex with upper bound four.

Those exponents come exactly from distances supported inside the prefix. Split the selected gaps into consecutive blocks in the original order. For a block of length $k$ with no endpoint the total is $\rho k(k+1)/2$. With an endpoint it is $k(1+\rho)/2+\rho k(k-1)/2$. No block can contain both endpoints. Both expressions are less than $k$ for $1\le k\le3$ since $3\rho<1$. This proves the moment and gives coefficient volume $O(t^{131/100})$, also with any fixed multiplier on $t$.

To sample at the **integer traces**, use the following cover. At an integral strict triple,
$$
 p^6 W^2=\operatorname{disc}(h)\,[-h(2\sqrt p)h(-2\sqrt p)]
$$
is a positive integer. All factors in $W^2$ are bounded above, so each of the nine distances is at least a constant times $p^{-6}$. Truncate the sublevel set by requiring all nine distances to be at least $c p^{-6}$ for a sufficiently small absolute $c$. Partition the distances dyadically and retain all $O(H^9)$ cells meeting this truncated set. In root coordinates each cell is convex by linear inequalities. Use closed intervals for the upper bound. The cells have bounded overlap, $J$ is comparable with a constant $J_0$ on each and $W\le Ct$ throughout the retained cells.

For one cell let $s(A)$ be the area in $x_1,x_2$ with $x_3=-A-x_1-x_2$. By Brunn–Minkowski the square root is concave on the projected interval, so superlevel sets are intervals. The same interval bound holds for degenerate projections. Layer cake gives
$$
 \sum_{a\in\mathbf Z}s(a/\sqrt p)
 \le\sqrt p\int s(A)\,dA+\sup_A s(A).
$$
At fixed $A$ the coefficient area element is $J\,dx_1dx_2$ by the same Jacobian and the unit trace change. Thus the weighted integrals summed with weights $J_0$ cost $O(t^{131/100})$. Each weighted supremum is $O(t^{277/250})$ by [the uniform slice estimate recalled in #7943](https://github.com/isogeny-labs/crypto/blob/749e80298a3b70a5a5404e7edaaa1eeddbc6b4df/research/quartic_torelli_20261212/BOUNDARY.md) applied at $Ct$. Its Hölder exponent six requires $18(27/250)<2$ for the gap integral and $9(277/250)/10<1$ for the endpoint convolution. Both are strict, including at a singular trace. We have bounded the sum of covered coefficient areas by
$$
 O(\sqrt p\,t^{131/100}+H^9t^{277/250}).
$$

For the last rounding step at fixed trace use the truncated sublevel set itself. It retains every integral point. As in [#7943](https://github.com/isogeny-labs/crypto/blob/749e80298a3b70a5a5404e7edaaa1eeddbc6b4df/research/quartic_torelli_20261212/BOUNDARY.md), $W^2$ is a quartic in $V$ with leading coefficient 27. The vertical length is $O(\sqrt t)$ by covering the complex roots by disks. The number of intervals in each vertical fiber and each superlevel set of the fiber length in $U$ is bounded by fixed-format semialgebraic complexity, also with the lower cutoffs (express the length test by a bounded number of disjoint subintervals). Layer cake in $U$ and counting intervals in $V$ cost $p^{5/2}$ times the area plus $O(p^{3/2}\sqrt t+p)$ per trace. This proves (1).

At $t=p^{-43/50}$ the leading exponent is $3-(43/50)(131/100)=1.8734$. The earlier global exponent $123/100$ at this cutoff would give $1.9422$.

## Two centers at the extended cutoff

We need the following count of strict triples with separable sextic, $W\le t$ and no hit through $p^\eta$ for fixed $\eta>0$,
$$
 \ll_\eta p^2 t^{8/9}H(1+\log(1/t))^4,\qquad
 p^{-63/500}\le t\le1 .
 \tag{2}
$$
It suffices to keep the earlier progression. We verify the changes to [the tilted box lemma](https://github.com/isogeny-labs/crypto/blob/9139e930614c5f2c6f11aadd15a3863b3ac7e99d/research/quartic_tilt_20261212/BOX.md) and [the covering proof](https://github.com/isogeny-labs/crypto/blob/9139e930614c5f2c6f11aadd15a3863b3ac7e99d/research/quartic_tilt_20261212/COVER.md).

* The box lemma holds unchanged for $p^{49/100}\le Q\le p$. Indeed for fixed $k$ with $2/k<\eta$ the prime factors in its construction still satisfy $p^{49/(200k)}\le q\le p^{2/k}$, and $\log Q\asymp H$. Thus the discriminant has boundedly many band divisors, all one-prime deletion estimates remain uniform, and the product count and off-diagonal gcd estimate are unchanged. The determinant comparison uses denominators $u,v\le Q/10$ and the assumed dual window. With $d=(u,v)$ the absolute determinant is at most $(uv/d)^2/Q^2<uv/d^2$, the modulus forcing zero. The squarefree-part sum is $O((Q/d)\log Q)$ by $\sqrt{XZ},Z\le Q/d$ in the box notation. The $d^2$ lifts, equal-denominator bound and Fourier majorization impose no further lower power on $Q$.
* In [#7943's notation](https://github.com/isogeny-labs/crypto/blob/749e80298a3b70a5a5404e7edaaa1eeddbc6b4df/research/quartic_torelli_20261212/BOUNDARY.md) floor at $r=t^2$ before dyadic rounding. Then $\sqrt p\,r\ge p^{0.248}$, $pr^3\ge p^{0.244}$ and $Q=c p\sqrt{d_0gse_0}\ge c p t^4\ge c p^{0.496}$. This exceeds $p^{0.49}$ eventually, even though the last lower bound alone does not reach $p^{1/2}$. The trace mesh is admissible and rounding is $o(r)$. For $R\ge g$, $d_0 e_0\le gs$ gives the middle width and $p d_0gs/e_0\gg pr^3$ gives the last. For $R<g$ the second center is separated by order $s$ since $s$ exceeds the minimum floor. Ordering $d_0gs,Rs^2$ as $D_1\le D_2$ gives the middle width and $p s^2D_1/D_2\gg pr^3$ from $D_2\le gs^2$. The determinant ratios depend only on these widths and the fixed small multiplier $c$.
* After the $O(M/g)$ centers the normalized cost is $K=Ms\sqrt{d_0gse_0}$. The identity $K/W_*=1/(\max(A_0,B)\sqrt{BC})$ and $W_*\ll\min(B,C)^{9/2}$ give $K\ll W_*^{8/9}\ll t^{8/9}$. Summing all four dyadic scales proves (2).

At $t=p^{-63/500}$ the saving $8(63/500)/9=14/125$ exceeds $1/9$ by $1/1125$. ∎
