# Small-mass estimates at the new cutoff

Let $h(w)=w^3+aw^2+dw+e$ have distinct real roots $\sqrt p\,x_i$ with $-2<x_1<x_2<x_3<2$. Write $(A,U,V)=(a/\sqrt p,d/p,e/p^{3/2})$, $J=\prod_{i<j}(x_j-x_i)$ and $W=J\prod_i\sqrt{4-x_i^2}$. Put $H=\log p$. The following changes to [#7950's boundary inputs](https://github.com/isogeny-labs/crypto/blob/711dd63d1876ed7369e5df58c75fd753626cd335/research/quartic_inertia_20261212/CHECKS.md) are needed. [pcc:unverified]

## Integral triples with very small mass

For $0<t\le1$ the count with $W\le t$ is
$$
 \ll p^3t^{133/100}+p^{5/2}H^9 t^{277/250}+p^2\sqrt t+p^{3/2}.
 \tag{1}
$$
We use [the trace-grid proof of #7944](https://github.com/isogeny-labs/crypto/blob/20d2f3625cb383554fe9a5b13502ea9c5e78c077/research/quartic_lefschetz_20261212/BOUNDARY.md) with a stronger volume moment. Here are the exponent and rounding details.

The integral of $W^{-1-\rho}$ in the three normalized coefficients is finite at $\rho=33/100$. In ordered roots the Jacobian is $J$, so the integrand has singularity exponents $\rho$ on pair distances and $(1+\rho)/2$ on the six distances to endpoints. Write the four consecutive gaps between $-2,x_1,x_2,x_3,2$ in order of size. Eliminate the largest by the sum condition (it is at least one). Each distance is comparable to the largest gap in its support. This gives a monomial bound in the remaining three variables. Integrating from smallest to largest suffices if each prefix of the size order has total assigned exponent less than its cardinality.

For such a prefix decompose the selected gaps into consecutive blocks in the original spatial order. Only distances supported entirely in the selected gaps contribute. The exponent total for a block of length $k$ is $\rho k(k+1)/2$ if interior and $k(1+k\rho)/2$ if touching an endpoint. No proper block touches both endpoints. For $k\le3$ both are strictly less than $k$, since $3\rho=0.99<1$. This proves the moment and gives volume $O(t^{1.33})$ even after multiplying $t$ by any fixed constant. At $\rho=1/3$ a three-gap endpoint block reaches equality, and simultaneous dyadic scaling of its three gaps in fixed comparable proportions gives logarithmic divergence.

For an integral strict triple,
$$
 p^6 W^2=\operatorname{disc}(h)[-h(2\sqrt p)h(-2\sqrt p)]
$$
is a positive integer. All distances are bounded above. Restrict to the sublevel set with each of the nine distances at least $cp^{-6}$ for a sufficiently small fixed $c$, retaining every integer point. Partition by dyadic intervals for these distances and retain every cell meeting the restricted set. They are convex in ordered roots, have bounded overlap and number $O(H^9)$. Throughout each cell $W\le Ct$ and $J$ is comparable to a cell constant $J_0$.

At fixed trace $A$, put $x_3=-A-x_1-x_2$. For a cell write $s(A)$ for its area in $x_1,x_2$. Its superlevel sets are intervals by Brunn–Minkowski, giving
$$
 \sum_a s(a/\sqrt p)\le\sqrt p\int s(A)\,dA+\sup s
$$
by layer cake. The coefficient area element on this slice is $J\,dx_1dx_2$. Sum the integrals with weights $J_0$ using bounded overlap and the new moment. For each weighted supremum use the [uniform slice bound recalled in #7943](https://github.com/isogeny-labs/crypto/blob/749e80298a3b70a5a5404e7edaaa1eeddbc6b4df/research/quartic_torelli_20261212/BOUNDARY.md), $O(t^{277/250})$, at $Ct$. Its Hölder checks $18(27/250)<2$ and $9(277/250)/10<1$ include singular traces. The total sampled area is $O(\sqrt p\,t^{1.33}+H^9t^{277/250})$.

Round the original truncated set in $U,V$. At fixed $A,U$ the polynomial $W^2$ in $V$ has degree four and leading coefficient 27, so the vertical length is $O(\sqrt t)$ by covering the complex roots by disks. The interval counts for fibers and superlevel sets of the length are bounded by fixed semialgebraic complexity, expressing the length test by a bounded number of disjoint subintervals. Layer cake in $U$ and interval rounding in $V$ thus cost $p^{5/2}$ times area plus $O(p^{3/2}\sqrt t+p)$ per trace. Summing gives (1).

At $t=p^{-43/50}$ the four powers of $p$ are $1.8562,1.54712,1.57,1.5$, below $2-3/22$. The previous moment alone gives $3-1.31(43/50)=1.8734$, too large.

## Misses without a short hit

For fixed $\eta>0$, $p^{-77/500}\le t\le1$, the count of strict triples with separable sextic, $W\le t$ and no hit through $p^\eta$ is
$$
 \ll_\eta p^2t^{8/9}H(1+\log(1/t))^4 .
 \tag{2}
$$
It suffices to retain the earlier progression. We check the thresholds in the [tilted box proof](https://github.com/isogeny-labs/crypto/blob/9139e930614c5f2c6f11aadd15a3863b3ac7e99d/research/quartic_tilt_20261212/BOX.md) and the [two-center cover](https://github.com/isogeny-labs/crypto/blob/9139e930614c5f2c6f11aadd15a3863b3ac7e99d/research/quartic_tilt_20261212/COVER.md).

* Use $p^{0.37}\le Q\le p$. Choose fixed $k\ge3$ with $2/k<\eta$. Prime factors still lie between $p^{0.37/(2k)}$ and $p^{2/k}$, sufficient for bounded discriminant deletions, the prime product estimates and $\log Q\asymp H$. With denominators $u,v\le Q/10$, $d=(u,v)$, the determinant in the transformed dual window is bounded by $(uv/d)^2/Q^2<uv/d^2$, forcing zero. The squarefree-part count uses $Z,\sqrt{XZ}\le Q/d$ in the box notation, costing $O((Q/d)\log Q)$ before the $d^2$ lifts. The diagonal and Fourier majorization require no larger lower power.
* Floor at $r=t^2$ before dyadic rounding. The trace mesh satisfies $\sqrt p\,r\ge p^{0.192}$ and $pr^3\ge p^{0.076}$. The parameter $Q=c p\sqrt{dgse}$ in the covering notation is at least $cpt^4\ge c p^{0.384}$ and thus above $p^{0.37}$ eventually. In the first shear $de\le gs$ for the middle width and $pdgs/e\gg pr^3$ for the last. In the second, $R<g$ forces separation comparable to $s$ since the span exceeds the minimal floor. Order $dgs,Rs^2$ as $D_1\le D_2\le gs^2$. The middle width follows from the ordering, and $ps^2D_1/D_2\gg pr^3$. The determinant ratios are bounded by the same small fixed multiplier as in the original proof.
* After the center count the normalized cost is $K=Ms\sqrt{dgse}$. The identity $K/W_*=1/(\max(A,B)\sqrt{BC})$ in that proof and $W_*\ll\min(B,C)^{9/2}$ give $K\ll t^{8/9}$. Summing the four dyadic scales proves (2).

The saving at the lower endpoint is $154/1125=3/22+13/24750$. This positive margin absorbs the fixed log powers. ∎
