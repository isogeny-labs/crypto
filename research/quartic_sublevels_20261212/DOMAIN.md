# A finite-mass evaluation domain

On $\mathrm{Sp}_4(\mathbf R)/U(2)$ write $H=(X,Y)$ for twice the logarithms of the largest two singular values of a relative matrix, $X\ge Y\ge0$, $r=|H|$. We propose to evaluate on sublevel sets of a radial function, with no metric requirement on this function. [pcc:unverified]

## Definition

Keep the constants of [#7997](https://github.com/isogeny-labs/crypto/blob/b095728fe2de181b3ec88123caf8d1a2b8032068/research/quartic_heat_20261212/STRESS.md),
$$
 C=1+\sqrt{(13+5\sqrt{17})/8},\quad z^4+4z=4,\quad z>0,\quad v=Cz,\quad
 w=\frac{2-z}{1+z^2},\quad \rho=\frac{4-2z-z^2}{2+2z^3}.
$$
Put
$$
 \begin{aligned}
 \Lambda&=2(z+w)+2zw^2,& V_0&=4-2(z+w)-2zw\rho,\\
 i&=(\rho+w)^2+(1-\rho w)^2,& b_0&=z(1-\rho w)-\rho-w,\quad n=1+z^2,\\
 k&=\sqrt{i/n},& D&=kV_0/\Lambda,\quad
 \sigma=\frac{V_0}{V_0+2(b_0+\sqrt{in})},\quad d=C\sigma/2.
 \end{aligned}
$$
Thus $\sigma=\sigma_*$ exactly. With $t=Y-\rho X$ use
$$
 G(X,t)=\int_{\mathbf R}\frac{\exp(-(t-y)^2/(4D(1+X)))}{\sqrt{4\pi D(1+X)}}\frac{dy}{(1+y^2)^2},
 \quad P=G^\sigma,\qquad F_a=vX-C\log P.
$$
Take $u=(\sqrt{17}-1)/4$, $P_0=(2,1)$, $n_0=(1+u^2)P_0+C(u,u(2-u))$, $\varepsilon=1/20000$. Keep the [homogeneous metric](https://github.com/isogeny-labs/crypto/blob/dd63ce69bcdc022835e572c19729417c69846596/research/quartic_contact_20261212/FIELD.md)
$$
 F_0=\max\{vX,\,2.33X+0.48Y,\,(P_0-\varepsilon n_0)\cdot H+\varepsilon |n_0|r,\,1.51(X+Y)\}.
$$
Define the exhaustion and the evaluation region at the origin by
$$
 F=\min(10X,\max(F_0,F_a)),\qquad \mathcal B_T=\{gK:F(g)<T\},\quad K=U(2).
$$
Translate by the group for other centers. As $2.1r\le F_0\le3r$, we have $F_0\le F\le10X$. The cap is active near zero since $G(0,0)<1$.

## Three heat estimates

Write $L=1+X$. All $X$ derivatives on the heat profile are at fixed $t$ unless specified. Then $G_X=D G_{tt}$.

1. The initial mass is finite. Hence $G\ll L^{-1/2}$ uniformly, and $G(X,0)\asymp L^{-1/2}$ by integrating on $[-1,1]$. Throughout the chamber $G\gg L^{-4}$ by integrating on $|t-y|\le\sqrt L$. Consequently $F_a=vX+O(\log(2+X))$, the cap eventually disappears and
$$
 F(X,Y)\ge vX+d\log(1+X)-O(1),\qquad
 F(X,\rho X)=vX+d\log(1+X)+O(1).
 \tag{1}
$$
At the characteristic slope the other homogeneous supports are strictly lower.
2. Put $s=(\log(2+X)/L)^{1/2}$. For $1\le j\le3$, $|\partial_t^j G|\ll s^j G$. On $|t-y|\le M\sqrt{L\log(2+X)}$ the Gaussian derivatives obey this comparison pointwise by the Hermite formula. On the complement extract $(2+X)^{-M^2/(8D)}$ from half the exponential, bound the remaining polynomial times Gaussian, and use the finite mass and the lower bound in part 1. A fixed sufficiently large $M$ suffices. This is the [relative derivative argument of #7999](https://github.com/isogeny-labs/crypto/blob/34920fa97c21f95f9c79becf3556736873ccebce/research/quartic_dual_20261212/KERNEL.md) with a time shift.
3. On $|t|\ge cX$ in the chamber for any fixed $c>0$ and large $X$, $G\asymp X^{-4}$ and $|\partial_t^j G|\ll X^{-4-j}$. Transfer all derivatives to $(1+y^2)^{-2}$ by integration by parts. For $|y-t|\le |t|/2$ its derivatives have the stated size, and elsewhere the Gaussian is exponentially small after integration against bounded derivatives. Use the lower bound in part 1. This estimate persists after changing $t$ by a bounded amount.

These estimates give bounded first derivatives on the chamber. The ordered coordinates are Lipschitz on the symmetric space by the singular value inequalities for products and inverse products. Thus $F$ is globally Lipschitz and proper. Its radial derivative in the exterior is bounded below almost everywhere since the new branch has derivative $vX/r+O(s)$ and the old branches have radial derivative at least $2.1$ when active.

## Failure of the metric triangle inequality

The two flat vectors $(X,\pm\rho X)$ have the same length by symmetry. Their sum has
$$
 F(2X,0)=2vX+4C\sigma\log X+O(1)
$$
by part 3, whereas twice their length is $2vX+C\sigma\log X+O(1)$. Thus applying a triangle inequality to $F$ itself would give a false bound even up to a constant. This is consistent with the [fixed-metric obstruction](https://github.com/isogeny-labs/crypto/blob/34920fa97c21f95f9c79becf3556736873ccebce/research/quartic_dual_20261212/GAP.md). For the replacement see [PRODUCTS.md](PRODUCTS.md).

For explicit failures one may take $X=2^j$, $10\le j\le30$. The central interval gives $G(X,0)\ge 1/(8\sqrt{1+X})$ since $0.117<D<0.119$. At the sum, $G(2X,-2\rho X)\le(100+2\cdot24\cdot10^4)/X^4$. Indeed on $|y|\ge0.46X$ bound the profile, and on the complement the Gaussian exponent is at most $-X/10$ because $\rho>0.46$. Use total mass less than two and $e^u\ge u^4/24$ for $u>0$. The upper bound is strictly below $1/(64(1+X))$. At the input the characteristic support dominates by the linear comparisons and $G\le1$. At the sum the cap exceeds twice the input since $\log(64(1+X))<X$, $v<2.64$ and $C\sigma<1$. [profile.rs](profile.rs) checks the cleared inequalities. ∎
