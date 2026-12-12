# The critical volume and the short auxiliary list

Let $h(w)=w^3+aw^2+dw+e$ have distinct real roots $\sqrt p\,x_i$ with $-2<x_1<x_2<x_3<2$. The integral cubic and reciprocal sextic coefficients correspond by $d=b-3p,\ e=c-2pa$. Write $H=\log p$ and
$$
 J=\prod_{i<j}(x_j-x_i),\qquad W=J\prod_i\sqrt{4-x_i^2}.
$$
We count integral triples. This upper bounds the number of sign representatives. [pcc:unverified]

## A sharp sublevel volume

For $0<t\le1$ the number with $W\le t$ is
$$
 \ll p^3t^{4/3}+p^{5/2}H^9t^{277/250}+p^2\sqrt t+p^{3/2}.
 \tag{1}
$$
Only the first term changes from [#7953](https://github.com/isogeny-labs/crypto/blob/e43341e71aec564b72ae77dd3e2da22efe3b4478/research/quartic_middle_20261212/BOUNDARY.md). In normalized coefficients the volume element in ordered roots is $J\,dx_1dx_2dx_3$. Fix a size order $y_1\le y_2\le y_3\le y_4$ of the four consecutive gaps from $-2$ through the roots to 2. Eliminate $y_4$ by the sum four. It lies between one and four. Every distance is comparable to the largest gap in its support. For the first $j$ gaps in size order let $P_j$ count root pairs and $E_j$ count root-to-endpoint pairs whose entire distance is supported there. Put
$$
 h_j=P_j+E_j/2,\qquad v_j=j+P_j,\qquad j=1,2,3 .
$$
Use $r_1=y_1/y_2,\ r_2=y_2/y_3,\ r_3=y_3/4$. The region lies in the unit cube, the weight is comparable to $\prod r_j^{h_j}$, and the volume element to $\prod r_j^{v_j-1}dr_j$ by the triangular Jacobian. We can enlarge the domain to the cube under the condition $\prod r_j^{h_j}\le Ct$.

Each consecutive block of $k$ selected gaps in spatial order contributes $k(3-k)/6$ to $v_j-4h_j/3$ if touching an endpoint, and $k(5-k)/6$ otherwise. Indeed the corresponding counts $(P,E)$ are $(k(k-1)/2,k)$ and $(k(k+1)/2,0)$. All margins are strictly positive except possibly at $j=3$ for a single endpoint block. When all are positive bound the indicator by $(Ct/\prod r_j^{h_j})^{4/3}$ and integrate. In the equality case first integrate $r_3$ up to its sublevel limit. This gives at most
$$
 C' t^{4/3}(r_1^{h_1}r_2^{h_2})^{-4/3}
$$
and both remaining integrals converge. This avoids the logarithmic divergence of the full negative moment. The power is attained for continuous volume by three separated intervals at distances comparable to $t^{2/9}$ from one endpoint with sufficiently small fixed scale, as in [the two-center example](https://github.com/isogeny-labs/crypto/blob/9139e930614c5f2c6f11aadd15a3863b3ac7e99d/research/quartic_tilt_20261212/COVER.md).

For clarity, use the same rounding as in [#7953](https://github.com/isogeny-labs/crypto/blob/e43341e71aec564b72ae77dd3e2da22efe3b4478/research/quartic_middle_20261212/BOUNDARY.md). The integer discriminant identity there permits truncating the nine distances below by $c p^{-6}$. Cover by $O(H^9)$ dyadic distance cells meeting the sublevel. On these convex cells $W\le Ct$ and $J$ has bounded variation by a fixed factor. Their weighted integrated slice areas have total $O(t^{4/3})$ by bounded overlap. Sampling the trace mesh costs the supremum of each weighted slice by Brunn–Minkowski and layer cake. The fixed-trace estimate there is $O(t^{277/250})$ including singular traces. Thus the sampled normalized area costs $O(\sqrt p\,t^{4/3}+H^9t^{277/250})$. Round the original truncated semialgebraic region in the remaining coefficients. Its normalized vertical lengths are $O(\sqrt t)$ by the degree-four polynomial $W^2$ with constant nonzero leading coefficient in the normalized constant term. Fiber and length-superlevel interval counts are uniformly bounded by fixed semialgebraic complexity. Rounding costs at most $O(p^{3/2}\sqrt t+p)$ per trace in addition to $p^{5/2}$ times normalized area. This proves (1).

## A sieve on constant terms

For $1\le R\le p^{1/16}$, write $Q=R^{3/2}$. Within $W\le t$ the count with no hit through $R^{1/8}$ is
$$
 \ll \frac{\log(2Q)}{Q}\left(
 p^3t^{4/3}+p^{5/2}H^9t^{277/250}+p^2\sqrt t+p^{3/2}(1+Q^2)\right).
 \tag{2}
$$
This holds with an absolute constant even when the auxiliary cutoff grows arbitrarily slowly.

Fix $a,d$. For each prime $\ell>7$ below the cutoff let $B_\ell$ be the set of forbidden constant residues for a miss. Namely take $u\ne0$, $u^2\ne p$ modulo $\ell$, set $z=u+p/u$, and retain
$$
 e=-z^3-az^2-dz\pmod\ell
 \quad\text{when}\quad 3z^2+2az+d\ne0 .
$$
Differentiating $X^3h(X+p/X)$ shows exactly why a retained residue gives a simple hit, and conversely. There are at least $\ell-3$ initial $u$, at most two per $z$, at most two discarded $z$ and at most three remaining $z$ per $e$. Thus $\# B_\ell\ge(\ell-7)/6$. There is no discriminant exception.

For large $Q$ take squarefree products $m$ of 32 primes in $[Q^{1/64},Q^{2/32}]$, with $Q/20\le m\le Q/10$. There are $\gg Q/\log Q$ such products by the [fixed-band construction](https://github.com/isogeny-labs/crypto/blob/9139e930614c5f2c6f11aadd15a3863b3ac7e99d/research/quartic_tilt_20261212/BOX.md) with 31 initial factors of exponents $1/32\pm1/(10\cdot32^2)$. Only $Q$ tending to infinity is needed for that prime count. All factors are below $R^{1/8}$ since $3/32<1/8$.

For each prime use $f_\ell=\mathbf1_{B_\ell}-\#B_\ell/\ell$. On every missed integer the product over $m$ is positive and bounded below by an absolute constant, since the number of factors is fixed and each density is bounded below. In the sum of these products over the chosen moduli all additive frequencies have reduced denominator $m$ by centering and Chinese remaindering. Distinct frequencies are separated modulo one by at least $Q^{-2}$ and the sum of squared Fourier coefficients is at most the number of moduli by Parseval. On any interval of $L$ consecutive integers the additive large sieve therefore bounds the number of misses by
$$
 \ll (L+Q^2)\log(2Q)/Q.
$$
Equivalently majorize the interval by a translated squared sinc of width a large constant times $L+Q^2$ and apply Poisson summation, whose triangular support excludes all off-diagonal frequencies. Bounded $Q$ is absorbed by the trivial count with an absolute enlarged constant.

For each of $O(p^{3/2})$ coefficient pairs the allowed integers before sieving are a bounded number of intervals, since the root conditions and sublevel have fixed complexity. Their total cardinality over all pairs is bounded by (1). Summing the interval estimate proves (2).

## The longer two-center range

At $\alpha=81/500$ and $T=p^{-\alpha}$, the number with $W\le T$ and no hit through $p^{1/1000}$ is
$$
 \ll p^2 T^{8/9}H^5 .
 \tag{3}
$$
Here is the extension of [#7957](https://github.com/isogeny-labs/crypto/blob/1beda22dba6d822c3d0669660f1268c04fdb6fdd/research/quartic_siegel_20261212/SIEVE.md) beyond the former $p^{0.37}$ guarantee. Use [the same two-center cover](https://github.com/isogeny-labs/crypto/blob/9139e930614c5f2c6f11aadd15a3863b3ac7e99d/research/quartic_tilt_20261212/COVER.md) with floor $\rho=T^2$ on the four scales and $Q=c p\sqrt{d_0 g s e_0}$ in its scale notation (here $d_0,e_0$ denote minima of scales, unrelated to coefficients). We have
$$
 \sqrt p\,\rho=p^{0.176},\qquad
 p\rho^3=p^{0.028},\qquad
 Q\gg p T^4=p^{0.352}>p^{0.35}
$$
eventually, with the last lower power allowing the fixed multiplier. This gives the trace mesh and rounding errors. In the first shear the middle width test is $d_0 e_0\le gs$ and the last is $pd_0gs/e_0\gg p\rho^3$. In the second shear the ordered sizes $D_1\le D_2$ of $d_0gs,Rs^2$ in that cover give the middle width by order and $p s^2D_1/D_2\ge p D_1/g\gg p\rho^3$ for the last. The determinant ratios are still bounded by a fixed multiple of $c^2$.

The [tilted box proof](https://github.com/isogeny-labs/crypto/blob/9139e930614c5f2c6f11aadd15a3863b3ac7e99d/research/quartic_tilt_20261212/BOX.md) works unchanged for $p^{0.35}\le Q\le p$. Take fixed $k>2000$ so $2/k<1/1000$. All prime factors lie between $p^{0.35/(2k)}$ and $p^{2/k}$, so the discriminant loss is bounded and tends to zero as a proportion of products. The product reciprocal and proper-divisor estimates use $\log Q\asymp H$. With denominators $m,n\le Q/10$ and $d'=(m,n)$ the integral determinant is bounded by $(mn/d')^2/Q^2<mn/(d')^2$ and divisible by $mn/(d')^2$. The resulting squarefree-part sum still costs $O((Q/d')\log Q)$ because $Z,\sqrt{XZ}\le Q/d'$ in the notation there. The $d'^2$ lifting bound, diagonal and Fourier majorant impose no stronger lower threshold. Thus each scale tuple costs $O(p^2 H T^{8/9})$ after summing centers by the cancellation in §3 of the cover. The four dyadic choices give (3).

The exponent $9/56$ would give exact power equality $8\alpha/9=1/7$ and leave $H^5$. At $81/500$ the strict saving $18/125>1/7$ absorbs this factor. ∎
