# A moving primitive witness

Assume [the standing hypotheses](README.md). This section derives a bound for a weighted flux. No control over transverse oscillations or pointwise drift is assumed. [pcc:unverified]

## Fixed tests first

Use the regular sector $0.30X\le Y\le0.90X$ for large $X$. Average the field over compact isotropy and conjugation. The inequalities are linear for each fixed stress and the family is invariant. Fubini and a countable dense family followed by continuity in the test give simultaneous comparisons almost everywhere. As in [#7995](https://github.com/isogeny-labs/crypto/blob/36c6ca214ef63dd829fdf229975e4859fb87c8d5/research/quartic_tangents_20261212/TANGENTS.md), the sign stabilizer and conjugation leave a radial pair $U=(a,b)^t$. Both components are between positive constants on this sector. Indeed the line projections are primitive tests. The second disk gives $(b\sinh Y)_Y\ge m\sinh Y$ from the wall, and also an upper bound in the bounded bulk case. The cross pair has multiplier
$$
 \frac{a+b}{2}\coth\frac{X+Y}{2}+\frac{a-b}{2}\coth\frac{X-Y}{2}.
$$
The coefficient of $a$ is at least one and tends to one, that of $b$ is exponentially small. This bounds $a$ also in the bounded bulk case and gives its positive lower bound.

Set $v=Cz$, $t=Y-\rho X$, $P=\exp(-(F-vX)/C)$. Use the real traceless matrix and stress
$$
 A=\begin{pmatrix}p&-1&0\\-1&q&0\\0&0&-p-q\end{pmatrix},
 \qquad N=\operatorname{tr}A^2,\qquad S=\frac{NI-2A^2}{2(p+q)}.
$$
Here $p,q$ are real parameters in a small neighborhood of $p_0=z$, $q_0=2/z^2$. This is a positive bounded multiple of a normalized primitive test. The first two rows on the flat and the limiting orbit term are
$$
 R_1=(q,1),\qquad R_2=(1,p),\qquad
 L=\left(\frac{q^2+1}{p+q},p\right).
$$
Indeed the complex trace is $N/(2(p+q))$, the second diagonal is $p$ and the cross term has limiting multiplier $a$. The full bulk is $\partial_X(R_1U)+\partial_Y(R_2U)+LU+O(e^{-cX})$ at fixed parameters, here using the original flat derivatives. Divide the boundary inequality by $C+\epsilon$ before replacing the reciprocal by $1/C$. The bounded gradient on the flat follows from metric comparability and the triangle inequality. Thus the replacement costs $O(\epsilon)$ without a derivative bound on $U$.

From now on use derivatives in $(X,t)$, holding $t$ fixed when differentiating in $X$. Set
$$
 \ell=zR_1-L,\qquad d=R_2-\rho R_1,\qquad
 \delta(X)=e^{-cX}+\sup_{X\le r\le2X}\epsilon(r).
$$
The preceding comparison and the derivative of $P$ give
$$
 \partial_X(P R_1 U)+\partial_t(P d U)\ge P(\ell U-O(\delta(X))). \tag{1}
$$
The error is integrable. For a positive smooth kernel $K$ and variable $p,q$ the product rule adds terms. The actual divergence of $(KP R_1U,KP dU)$ is bounded below by $KP$ times
$$
 \mathcal R U-O(\delta(X)),\qquad
 \mathcal R=\ell+\theta d+g R_1+\partial_X R_1+\partial_t d,\qquad
 \theta=K_t/K,\quad g=K_X/K . \tag{2}
$$
All row derivatives here act only on parameters. In particular $\partial_X R_1$ is taken in characteristic coordinates. The use of (1) requires simultaneous pointwise tests, with no assertion about a global section realizing the varying stress.

## Exact expansion in two columns

Write $w=(2-z)/(1+z^2)$, $u=(1,w)^t$, $L_0=z+q_0$, $H=q_0+w$, $x=z-\rho$. Directly from $z^4=4-4z$,
$$
 zq_0L_0=q_0^2+1,\quad zq_0=wL_0,\quad z(L_0+q_0)=2q_0,\quad \rho q_0=1+wx.
$$
Consequently for $P_1=p-z$, $Q_1=q-q_0$ we have the exact identities
$$
 \ell_2=-P_1,\qquad
 \ell u=-\frac{wP_1^2-(z-w)P_1Q_1+(1-z)Q_1^2}{p+q},\quad
 d u=wP_1-\rho Q_1 .
$$
The vanishing first variation of the projection leaves one free parameter.

Suppose $\theta=O(s)$, $\theta_t,g=O(s^2)$, $\theta_X,\theta_{tt},g_t=O(s^3)$ for a small scale $s=s(X)$. Put
$$
 Q_1=y\theta,\qquad P_1=x\theta+g+x(\theta^2+\theta_t).
$$
Then $\mathcal R_2=-P_1+\theta(x+P_1)+g+\partial_t P_1=O(s^3)$. Without the second-order correction in $P_1$ this component can have a nonintegrable error. Define
$$
 D=\frac{\rho y-wx}{H},\qquad B=\frac{wx^2-(z-w)xy+(1-z)y^2}{L_0H}.
$$
Using $\partial_X Q_1=O(s^3)$ and the displayed identities in (2) gives
$$
 \mathcal R u/H=g-D\theta_t-(D+B)\theta^2+O(s^3). \tag{3}
$$
In particular the term $-D\theta_t$ comes from differentiating the moving stress. Choose $D,B>0$, $\alpha=D/(D+B)$ and $K=G^\alpha$ where $G_X=D G_{tt}$. Then $g=D\theta_t+(D/\alpha)\theta^2$ exactly. This cancels (3), and the second column calculation gives **both** entries of $\mathcal R=O(s^3)$, uniformly in the field.

## Matching the forward construction

Use the constants of [#7997](https://github.com/isogeny-labs/crypto/blob/b095728fe2de181b3ec88123caf8d1a2b8032068/research/quartic_heat_20261212/STRESS.md),
$$
 \Lambda=2(z+w)+2zw^2,\quad V_0=4-2(z+w)-2zw\rho,\quad
 i=(\rho+w)^2+(1-\rho w)^2,\quad b_0=z(1-\rho w)-\rho-w,\quad n=1+z^2.
$$
Write $\Delta=in-b_0^2=(z(\rho+w)+1-\rho w)^2>0$. Parameterize every $D>0$ by $k>0$ through $D=kV_0/\Lambda$, $y=(wx+HD)/\rho$. Then
$$
 B=\frac{V_0^2}{4\Lambda\Delta}(i-2b_0 k+nk^2). \tag{4}
$$
For a reproducible algebraic derivation set $a=wx/\rho$, $b=HV_0/(\rho\Lambda)$. Substituting $y=a+bk$, the coefficients of $L_0HB$ are
$$
 wx^2-(z-w)xa+(1-z)a^2,\quad (2(1-z)a-(z-w)x)b,\quad (1-z)b^2.
$$
Multiplying by $4\Lambda\Delta$ reduces these to $L_0HV_0^2$ times $i,-2b_0,n$ respectively. To check the reduction use
$$
 19a=8-5z+10z^2-z^3,\quad 38b=46-24z+10z^2-z^3,\quad
 182\rho=-12+94z+25z^2-4z^3
$$
and reduce each fourth power by $z^4=4-4z$. [dual.rs](dual.rs) verifies the substitutions and the quadratic identity exactly.

The mixed sign in (4) is reversed from the forward loss. In fact
$$
 (i-2b_0k+nk^2)(i+2b_0k+nk^2)-4\Delta k^2=(i-nk^2)^2.
$$
Both ratios of a quadratic to $k$ are minimized at $k_*=\sqrt{i/n}$. There $B/D=V_0/(2(\sqrt{in}+b_0))$ by (4). Hence
$$
 1-\alpha=\frac{B}{D+B}=\frac{V_0}{V_0+2(b_0+\sqrt{in})}=\sigma_*.
$$
The [sign checks](signs.rs) give $0.84<\alpha<0.85$, $0.1178<D<0.1179$. We use this tuning throughout. With the bounds on $G$ from [KERNEL.md](KERNEL.md), $s^3$ is integrable. ∎
