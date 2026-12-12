# Separate the simple wall strips before smoothing

Use [the torus coordinates and kernel identities](https://github.com/isogeny-labs/crypto/blob/866ae9ff51b2e15e4f813047d0feb75b412079fd/research/quartic_angles_20261212/ANGLES.md) for $\mathrm{USp}(6)$. Write $e(t)=\exp(2\pi i t)$, $d_\alpha(x)=\|\alpha\cdot x\|$ for distance to the nearest integer on the three-torus, with the nine positive roots $2e_i$ and $e_i\pm e_j$ for $i<j$ (all three long roots included). Then
$$
 W(x)=\prod_\alpha |1-e(\alpha\cdot x)|,\qquad d\mu=W^2\,dx/48
$$
in the Weyl integration formula for invariant functions with normalized Lebesgue measure $dx$. The cosine difference formula identifies this with the mass for the normalized real cubic.

For $0<\tau\le1$ there is a bounded nonnegative invariant polynomial dominating $\mathbf1_{W\le\tau}$, of Haar mean $O(\tau^2)$ and character cost
$$
 \boxed{\displaystyle \sum_\lambda |c_\lambda|\dim V_\lambda\ll\tau^{-17/4}.}
$$
It may be taken central-even. The earlier cost was $O(\tau^{-6})$. [pcc:unverified]

## Kernel and frequency convention

At width $v\le1$ take $n=\lceil10/v\rceil$ and the even probability kernel of bandwidth $2(n-1)$
$$
 K_n(z)=\frac{|\sum_{j=0}^{n-1} e(jz)|^4}{(2n^3+n)/3}.
$$
Squaring the triangular Fourier coefficients gives the normalization and the squared first differences sum to $2n$. Thus
$$
 16\mathbf E\|Z\|^2\le\mathbf E|1-e(Z)|^2
 =2n/((2n^3+n)/3)\le3/n^2.
$$
In one or three coordinates use independent copies. The maximum distance $r$ satisfies $\Pr(r>v)\le9/1600$ and $\Pr(r\ge t)\ll v^2/t^2$ for $t>0$.

For invariant torus polynomials use the Weyl character and denominator formulas. Multiplication by the alternating sum on signed permutations of $\rho=(3,2,1)$ gives an alternating Laurent polynomial. Its strictly decreasing positive exponents $\lambda+\rho$ yield the possible character indices after shifting back. Singular exponents vanish. The dimension is a fixed constant times $\prod_{\alpha>0}\langle\alpha,\lambda+\rho\rangle$, hence $O(n^9)$ for bandwidth $O(n)$. For bounded nonnegative polynomials of mean $O(\tau^2)$, character orthogonality gives coefficient Euclidean norm $O(\tau)$.

## One variable per strip

Put $\delta=\tau^{2/3}$. In one variable with width $\delta$ take
$$
 A(y)=2\Pr(\|y-Z\|\le2\delta)^2,\qquad P_1(x)=\sum_{\alpha>0} A(\alpha\cdot x).
$$
This dominates one within root distance $\delta$ of any wall. It is invariant since $A$ is even. For $\|y\|>4\delta$ the tail bound gives $A(y)\ll\delta^4/\|y\|^4$. Since $W^2\ll d_\alpha^2$ and each root pushes torus measure to circle measure, including the nonprimitive roots,
$$
 \mu(P_1)\ll\int_0^{1/2} t^2\min(1,\delta^4/t^4)\,dt\ll\delta^3=\tau^2 .
$$

The exponents after multiplication by the alternating sum lie on lines $w\rho+k\alpha$ with $|k|\ll \delta^{-1}$. There are $O(\delta^{-1})$ possibilities. Four positive roots are perpendicular to a long root (the subsystem on the other two coordinates), and two to a short root (the other sign on its pair and the long root on the remaining coordinate). Thus at most seven dimension factors grow even after the bounded shift. Cauchy gives cost
$$
 O(\tau\delta^{-1/2}\delta^{-7})=O(\tau^{-4}).
$$

## The residual set

Now take $\sigma=\sqrt{\tau}$ and
$$
 S=\{W\le\tau,\ \min_\alpha d_\alpha\ge\delta\}.
$$
Write $S_h$ for its max-distance neighborhood of radius $h$. With the three-coordinate kernel of width $\sigma$ set $P_2(x)=2\Pr(x-Z\in S_\sigma)^2$. It is invariant, has bandwidth $O(1/\sigma)$ and dominates one on $S$. An empty $S$ needs no contribution.

For $h>0$ we have
$$
 \mu(S_h)\ll \tau^2+\tau^2 h^3/\delta^2+h^5 .
 \tag{1}
$$
Choose $y\in S$ within $h$ of $x$. For each root with $d_\alpha(y)>4h$ the factor at $x$ is at most a fixed multiple of that at $y$, since the distance changes by at most $2h$ and the chord is comparable with the distance. If all roots are of this type, $W(x)\ll\tau$. If exactly one root is closer at $y$, its factor at $x$ is $O(h)$ and its original value at least $4\delta$. Thus $W(x)\ll\tau h/\delta$. Such $x$ lie in the union of the nine strips of width $6h$, of total Lebesgue measure $O(h)$. If at least two roots are close, $W(x)\ll h^2$ on that same union. This proves (1) with no independence assumption.

On $S_{2\sigma}$ use boundedness. In the bands $h<\operatorname{dist}(x,S)\le2h$ with $h=2^j\sigma$, $j\ge1$, the event requires $r\ge h/2$, so $P_2(x)\ll(\sigma/h)^4$. Summing (1) up to the diameter gives
$$
 \mu(P_2)\ll \tau^2+\tau^2\sigma^3/\delta^2+\sigma^4\ll\tau^2.
$$
Indeed the last terms cost $O(\sigma^4 h)$ per band and $\sigma^3/\delta^2=\tau^{1/6}$. Cauchy on all $O(\sigma^{-3})$ weights gives cost $O(\tau\sigma^{-21/2})=O(\tau^{-17/4})$.

Add $P_1,P_2$ and average at $g,-g$. The mass is sign invariant, so domination persists and odd central characters disappear. At $\tau=1$ use the constant one for an unrestricted bound. ∎
