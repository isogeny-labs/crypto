# Paying the second-order stress cost

Use the [heat notation](HEAT.md). In the exterior sector $0.05\le Y/X\le0.625$ take the radial field $(1,s)$, $s=w-kh$, $k>0$, subject to the wall transition in [FIELD.md](FIELD.md). We check the comparison for $F_a$ wherever it supplies the gradient. [pcc:unverified]

## Full compression

By [the polar formula](https://github.com/isogeny-labs/crypto/blob/36c6ca214ef63dd829fdf229975e4859fb87c8d5/research/quartic_tangents_20261212/TANGENTS.md) the bulk for a normalized Hermitian stress $S$ of complex trace one is
$$
 S:\nabla V=1-(1-s)S_{22}+s_Y S_{22}+s_X\Re S_{12}+O(e^{-\delta r})
$$
for fixed $\delta>0$. Here the derivatives act on the flat pair $X,Y$. Put $g=\nabla F_a/C=(z-\ell+\rho h,-h)$. Up to the exponential error, comparing $S(g,V)$ to this bulk is equivalent to $\operatorname{tr}(ST)\le1$, where $T$ has last row and column zero and
$$
 T_2=\begin{pmatrix}A&M/2\\ M/2&E\end{pmatrix},\qquad
 A=g_1,\quad M=g_1s-h-s_X,\quad E=1-s-sh-s_Y.
$$
This includes both velocity derivatives even at a double contact.

For every traceless Hermitian $U$ with $\operatorname{tr}U^2=1$, take $S=I-2U^2$. At fixed eigenvalues of $U$ the minimum of $\operatorname{tr}(U^2T)$ is realized in an eigenframe of $T$, by double stochasticity of the squared unitary entries and attainability of permutations. Let $K$ be the compression of the diagonal eigenvalue matrix of $T$ to triples of sum zero. Thus the worst excess is minus the least eigenvalue of $2K-qI$ for $q=A+E-1$. Since $\operatorname{tr}K=2(1+q)/3$ and $\det K=\det T_2/3$ by the equal squared minors,
$$
 \operatorname{tr}(2K-qI)=(4-2q)/3,\qquad
 \mathcal H=3\det(2K-qI)=4(1-A)(1-E)-M^2-q^2.
$$
Here $q\to z-w$ uniformly. The larger eigenvalue is bounded above and away from zero, including at equality. Consequently $\mathcal H\ge-O(B^{-3})$ suffices for all primitive tests with that error. As $1-A\to1-z>0$ and $4\det(I-T_2)=\mathcal H+q^2$ with $(z-w)^2>0.04$, line projections and the trace stress $I/3$ have strict slack. No sign condition on $g_2$ is used.

## Cancellation and optimization

We have $s_Y=-k(j-h^2)$ and $s_X=k\rho(j-h^2)+O(B^{-3})$. Substitution gives
$$
 \begin{aligned}
 A&=z+\rho h-\ell,\\
 M&=zw+(\rho w-kz-1)h-w\ell-k\rho j+O(B^{-3}),\\
 E&=1-w+(k-w)h+kj .
 \end{aligned}
$$
In particular the explicit $h^2$ terms in both $M$ and $E$ cancel. At $(z,zw,1-w)$ the determinant expression vanishes. Its gradient is $-(\alpha,m,\gamma)$ with
$$
 \alpha=2(z+w),\qquad m=2zw,\qquad \gamma=4-\alpha,
$$
and its exact quadratic remainder is $-(\Delta A-\Delta E)^2-(\Delta M)^2$. The identities
$$
 \gamma=mz,\qquad \rho(\alpha+mw)=m+\gamma w
$$
follow by clearing denominators and using $z^4=4-4z$. They kill the first-order term for every $k$. Put $\Lambda=\alpha+mw$, $V_0=\gamma-m\rho>0$. Then
$$
 \mathcal H=\Lambda\ell-kV_0 j-
 \big[(\rho+w-k)^2+(\rho w-kz-1)^2\big]h^2+O(B^{-3}).
$$
Choose $D=kV_0/\Lambda$. The heat identity makes this
$$
 \mathcal H=\left[kV_0\frac{1-\sigma}{\sigma}-i-2bk-nk^2\right]h^2+O(B^{-3}),
 \qquad i=(\rho+w)^2+(1-\rho w)^2,\quad
 b=z(1-\rho w)-\rho-w,\quad n=1+z^2.
$$
Minimizing $i/k+nk$ gives
$$
 k_*=\sqrt{i/n},\qquad
 \sigma_*=\frac{V_0}{V_0+2(b+\sqrt{in})}.
$$
Use $k_*$ and any $0<\sigma\le\sigma_*$. The residual is uniformly $O((1+X)^{-3/2})$ on the unfavorable side, even at the endpoint. At larger powers in this tuned family, for every fixed $k>0$ the bracket is strictly negative. At $t=\sqrt{1+X}$ the squared derivative $h^2$ is a positive constant times $1/(1+X)$ by strict decrease of the profile. The axis branch is active there. The eigenvalue bound then forces a violation of order $1/X$ on an open band, incompatible with a uniform integrable error. This exclusion is for the stated family and tuning.

## Dual check and scope

Write the first principal block of the unnormalized witness stress in [#7995](https://github.com/isogeny-labs/crypto/blob/36c6ca214ef63dd829fdf229975e4859fb87c8d5/research/quartic_tangents_20261212/TUBES.md) at perturbation zero as $(R,T',T',S')$ in row order, with normalization $N$. Substitution gives
$$
 zR=N-S',\quad zT'=S',\quad
 \rho=\frac{T'+wS'}{R+wT'},\qquad
 \frac{S'-\rho T'}{R+wT'}=\frac{V_0}{\Lambda}>0 .
$$
The last equality follows also by differentiating the compressed comparison at simple contact. Along $t=\sqrt{1+X}$ the difference of the fixed stress flux ratio from $\rho$ equals $(S'-\rho T')(s-w)/(R+sT')$, of order $X^{-1/2}$. Thus a uniform drift bound $O(1/X)$ fails.

For the general upper bound we checked the signs in the [tube argument](https://github.com/isogeny-labs/crypto/blob/36c6ca214ef63dd829fdf229975e4859fb87c8d5/research/quartic_tangents_20261212/TUBES.md). With its perturbation parameter $h_0$ the second entry of the defect row has quadratic term $-2h_0^2$. Its derivative row and the transverse row at zero both annihilate $(1,w)$, with opposite second entries in sign. Taking $h_0$ proportional to the logarithmic derivative of the Cauchy weight therefore cancels the entire linear row, independently of the averaged field. The extra derivative of the row is $O(L^{-2})$ at width $L$. The endpoint fluxes on $[0.30X,0.90X]$ enter with positive signs since both column ratios lie strictly inside that interval of slopes. Integrating from a fixed section to $X$ with width $\sqrt X$ preserves a positive lower flux, giving $e^{-(F-vX)/C}\gg X^{-1/2}$ somewhere there. Reflection bounds $F(2X,0)$ by twice that point's length. This gives the general ceiling $c\le C$.

Our choices attain every $0<c<C\sigma_*$ by taking $a=c/(C\sigma_*)$. The supremum here is about $0.47006360$, leaving about $2.57980006$ to the ceiling. At $a=1$ the initial power ceases to be locally integrable. Neither the endpoint for the axis coefficient nor general optimality is asserted. ∎
