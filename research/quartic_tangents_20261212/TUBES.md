# Finite-scale control of axis growth

Write $v=Cz$ for the upper endpoint and $\rho$ for the slope in [FEASIBLE.md](FEASIBLE.md). In addition to [the standing hypotheses](TANGENTS.md), suppose the uniform boundary error satisfies
$$
 \int_{X_0}^{\infty}\sup_{X\le r\le2X}\epsilon(r)\,dX<\infty
$$
for some $X_0$. Exponential error as in #7993 suffices. We propose
$$
 F(T,0)\le vT+C\log T+O(1). \tag{1}
$$
Two additional conditions given below, each separately sufficient, reduce the remainder to $O(\log\log T)$. This excludes a positive logarithmic correction under those conditions. We do not infer that (1) is sharp. [pcc:unverified]

## Dual stress and direction

Use the averaged field $U=(a,b)$ on the cone $0.30X\le Y\le0.90X$ and $X$ large. Both components are bounded above and below by positive constants by (2) of [TANGENTS.md](TANGENTS.md). To avoid denominators use the unnormalized real symmetric matrix
$$
 A(h)=
 \begin{pmatrix}p+h&r&0\\r&q&0\\0&0&-p-h-q\end{pmatrix},
\quad
 p=8z-8z^2+2z^3,\quad q=4+4z^2,\quad r=-8+8z-2z^2 .
$$
Here $r$ is a matrix entry. Let $N=\operatorname{tr}A(h)^2$, $S=NI-2A(h)^2$, and write the first two rows of the upper block as $R_1=(A,B)$, $R_2=(B,D)$. Thus
$$
 A=N-2((p+h)^2+r^2),\quad B=-2r(p+h+q),\quad D=N-2(q^2+r^2).
$$
Define row vectors
$$
 \ell=z R_1-(N-D,D),\qquad d=R_2-\rho R_1.
$$
At zero the [dual identities of #7993](https://github.com/isogeny-labs/crypto/blob/dd63ce69bcdc022835e572c19729417c69846596/research/quartic_contact_20261212/LIMIT.md) give $\ell(0)=0$. Direct substitution and reduction by $z^4=4-4z$ give
$$
 d(0)\binom1w=0,\qquad
 \ell'(0)=(2zq,-2zr-4p-2q),\qquad
 \ell'(0)\binom1w=0,\qquad w=(2-z)/(1+z^2).
$$
In particular $\rho=(B+wD)/(A+wB)$ at zero. For
$$
 k=-\frac{D(0)-\rho B(0)}{\ell'_2(0)}
$$
we have $k\ell'(0)+d(0)=0$ as **rows**, so the cancellation works for every $U$. The polynomial bracket $0.861982<z<0.861983$ gives $1<k<2$, $A(0),B(0),D(0)>0$ and
$$
 0.30 R_1(0)<R_2(0)<0.90 R_1(0)
$$
entrywise. [tube.rs](tube.rs) gives integer checks of these identities and signs. They persist as strict row inequalities for small $|h|$.

## A variable test inside the divergence inequality

Set $P=\exp(-(F-vX)/C)$, and let $\delta(X)$ be the error supremum above plus a fixed exponential $e^{-cX}$ from the polar roots on this cone. For each fixed $h$ near zero, write $J_i=R_i(h)U$. The pointwise tests may be multiplied by $N$. Dividing the comparison by $C+\epsilon$ first and using boundedness of $\nabla F$ and $J$ gives
$$
 B_S\ge C^{-1}J\cdot\nabla F-O(\epsilon).
$$
This step needs no upper bound on the derivatives of $U$. With the flat formula for $B_S$ it gives
$$
 \operatorname{div}(P J)\ge P\big(\ell(h)U-O(\delta(X))\big). \tag{2}
$$
In (2) derivatives are initially taken with $h$ **fixed**. The test holds pointwise almost everywhere simultaneously for the full family. For a variable $h$ one must add the derivatives of its rows when differentiating the actual flux.

Fix a sufficiently large constant scale $L$ during each integration. Use the transverse coordinate $t=Y-\rho X$ and
$$
 K(t)=\frac1{1+(t/L)^2},\qquad \theta=K'/K=-\frac{2t}{L^2+t^2},\qquad h(t)=k\theta(t).
$$
We have $|\theta|\le1/L$, $|\theta'|\le2/L^2$. Differentiate $KP J(h(t))$ using (2). After division by $KP$, the lower bound becomes
$$
 \big(\ell(h)+\theta d(h)+k\theta' d'(h)\big)U-O(\delta(X)).
$$
The constant and linear terms vanish by the row identities. All remaining terms are $O(L^{-2})$ by bounded derivatives of the polynomial rows. In particular the second entry of $\ell$ has quadratic term $-2h^2$. This calculation uses the divergence of the flat flux. It requires no global harmonic section having the varying test stress.

Let
$$
 I_L(X)=\int_{0.30X}^{0.90X} KP\,J_1(h(t))\,dY .
$$
The first component $J_1$ is uniformly comparable to one. Integrating the divergence and accounting for the moving endpoints gives
$$
 I_L'(X)\ge -M(\delta(X)+L^{-2}) I_L(X).
$$
Indeed the upper endpoint contributes $KP(0.90J_1-J_2)$ and the lower contributes $KP(J_2-0.30J_1)$, both positive. The flux is locally Lipschitz, so the formulas hold almost everywhere and the section integral is locally absolutely continuous. Consequently for $X_0\le A_0\le X$,
$$
 I_L(X)\ \gg\ e^{-M(X-A_0)/L^2} I_L(A_0) . \tag{3}
$$
The implicit constant is uniform in $A_0,X,L$ by integrability. Without this hypothesis retain the additional factor $\exp(-M\int_{A_0}^X\delta)$.

## Reflection and the logarithmic bound

For each large terminal $X$ take $L=\sqrt X$ and start at a fixed sufficiently large $A_0$. The initial flux is bounded below independently of $L$ by positivity on that fixed segment. Thus $I_L(X)\gg1$. Since $\int_{\mathbf R}K=\pi L$, some $Y$ in the cone has $P(X,Y)\gg X^{-1/2}$. Reflection and the flat triangle inequality give
$$
 F(2X,0)\le F(X,Y)+F(X,-Y)=2F(X,Y)
 \le 2vX+C\log X+O(1).
$$
This proves (1), with no transverse monotonicity assumption. In particular it applies even before identifying the stable norm. With only $\epsilon=o(1)$ the retained integrated error gives $o(X)$, consistent with the sharp stable result.

## Two sufficient conditions for a smaller remainder

**Bounded transverse oscillation relative to the axis.** Suppose there are fixed $K_0,\sigma>0$ such that for all sufficiently large $X$,
$$
 F(X,Y)\ge F(X,0)-K_0\quad (0.30X\le Y\le0.90X),
\qquad
 F(X,Y)\le F(X,0)+K_0\quad (|Y-\rho X|\le\sigma X).
$$
Shrink $\sigma$ to stay inside the cone. Put $H(X)=F(X,0)-vX$. Take $L=A_0=\sqrt X$ in (3). On the initial subinterval of length $2\sigma A_0$ the kernel is bounded below and $I_L(A_0)\gg L e^{-H(A_0)/C}$. The first assumption bounds $I_L(X)\ll L e^{-H(X)/C}$. Therefore $H(X)\le H(\sqrt X)+O(1)$. Iteration to a fixed compact interval gives $H(X)\le O(\log\log X)$. The same argument with transverse errors $o(\log X)$ gives $H(X)\le o(\log X)$ by summing a geometric sequence of logarithms. Stable flatness alone gives only a sublinear error.

**Small directional drift of the field.** Instead suppose, using the fixed dual stress at $h=0$, that
$$
 |J_2/J_1-\rho|\le D_0(X)
$$
on the cone, with nonnegative locally integrable $D_0$ of sublinear cumulative integral. For instance $b/a=w+O(1/X)$ suffices with $D_0=O(1/X)$. Take an interval centered at $\rho X$ of radius $R(X)=1+\int_{A_0}^X D_0$. For large fixed $A_0$ it stays in the cone. Use (2) with $h=0$ and no kernel. The two endpoint terms are nonnegative since the endpoint slopes are $\rho\pm D_0$. Hence the integral of $P J_1$ on the interval remains bounded below. Reflection now gives
$$
 F(2X,0)\le 2vX+2C\log R(X)+O(1).
$$
This yields $O(\log\log X)$ remainder for $D_0=O(1/X)$ and $O(1)$ for integrable drift. The same conclusion holds if the drift bound is verified just on the two chosen endpoint paths that stay in the cone. For the attaining field of #7993 the constant pair $(1,w)$ applies in a neighborhood of the characteristic slope at large radius, giving zero drift on fixed-width paths. The tangent result concerns averages and does not assert this pointwise condition for general fields. ∎
