# Harmonic estimate at the endpoint

Use [DOMAIN.md](DOMAIN.md). We propose the squared point estimate for lifted harmonic two-forms from [#7997](https://github.com/isogeny-labs/crypto/blob/b095728fe2de181b3ec88123caf8d1a2b8032068/research/quartic_heat_20261212/FIELD.md) on the new region,
$$
 |\omega(o)|^2\ll N^3 e^{-T/C}\int_{\mathcal B_T(o)}|\omega|^2.
$$
Here $N$ is one plus the angular partition size. Constants are independent of the level and center. [pcc:unverified]

## Interior verification

Write $h=P_t/P$, $j=P_{tt}/P$, $\ell=P_X/P$ at fixed $t$. The heat identities give
$$
 h=O(s),\quad \ell,j=O(s^2),\quad h_X=O(s^3),\quad
 h_t=j-h^2,\quad \ell=Dj+D(1-\sigma)h^2/\sigma.
$$
In the axial interior $0.05\le Y/X\le0.625$ use radial velocity $(1,f)$, $f=w-kh$, subject to the transition below. The derivatives now taken in the original coordinates are $f_Y=-k(j-h^2)$ and $f_X=k\rho(j-h^2)+O(s^3)$. For a normalized stress $S$ the [polar formula](https://github.com/isogeny-labs/crypto/blob/36c6ca214ef63dd829fdf229975e4859fb87c8d5/research/quartic_tangents_20261212/TANGENTS.md) gives bulk
$$
 S:\nabla V=1-(1-f)S_{22}+f_Y S_{22}+f_X\Re S_{12}+O(e^{-cX}).
$$
It is at least $w-o(1)$ since the operator norm is at most one. Where $F_a$ wins, $\nabla F/C=(g_1,g_2)=(z-\ell+\rho h,-h)$. Move the extra bulk terms to the left. The comparison becomes $\operatorname{tr}(ST)\le1$ up to errors, with last row and column zero and first block
$$
 T_2=\begin{pmatrix}A&M/2\\M/2&E\end{pmatrix},\qquad
 A=g_1,\quad M=g_1 f+g_2-f_X,\quad E=1-f+g_2 f-f_Y .
$$

For primitive stresses $S=I-2U^2$ with $U$ traceless Hermitian of squared norm one, use [the full compression](https://github.com/isogeny-labs/crypto/blob/b095728fe2de181b3ec88123caf8d1a2b8032068/research/quartic_heat_20261212/STRESS.md). At fixed eigenvalues of $U$ the minimum of $\operatorname{tr}(U^2T)$ occurs in an eigenframe of $T$ by double stochasticity. Compress the diagonal eigenvalue matrix of $T$ to triples of sum zero, obtaining $K_0$. Put $q=A+E-1$. The matrix $2K_0-qI$ has trace $(4-2q)/3$ and three times its determinant is
$$
 \mathcal H=4(1-A)(1-E)-M^2-q^2.
$$
Its larger eigenvalue is bounded away from zero as $q\to z-w$. Thus $\mathcal H\ge-O(s^3)$ suffices uniformly. Also $4\det(I-T_2)=\mathcal H+q^2$ and $1-A\to1-z>0$, giving strict slack for line projections and the trace stress.

To check the cancellation explicitly,
$$
 M=zw+(\rho w-kz-1)h-w\ell-k\rho j+O(s^3),\qquad
 E=1-w+(k-w)h+kj.
$$
The $h^2$ terms cancel against the velocity derivatives. At $(z,zw,1-w)$ the determinant expression is zero with gradient $-(2(z+w),2zw,4-2(z+w))$. Its exact quadratic part is $-(\Delta A-\Delta E)^2-(\Delta M)^2$. Using $4-2(z+w)=2z^2w$ and $\rho\Lambda=2zw+(4-2(z+w))w$ cancels the linear term. The result is
$$
 \mathcal H=\Lambda\ell-kV_0j-(i+2b_0k+nk^2)h^2+O(s^3)=O(s^3).
$$
Indeed $\Lambda D=kV_0$ and $kV_0(1-\sigma)/\sigma=i+2b_0k+nk^2$ at the exact optimum. The changed residual $s^3\ll X^{-3/2}\log^{3/2}(2+X)$ is integrable. A bound merely of order $s^2$ would be insufficient.

## Wall and transitions

Use $a_1=\tanh(X/2)$, $b_1=\tanh(Y/2)$. At $Y/X\le0.1$ put
$$
 V=(a_1,\tilde f b_1),\qquad \tilde f=w-kh(X,Y\chi(Y)-\rho X)
$$
where $\chi$ is smooth, zero up to one and one from two onwards. The far estimates in [DOMAIN.md](DOMAIN.md) imply $\tilde f-f=O(X^{-2})$, both first derivatives $O(X^{-2})$ and $g_2=O(X^{-1})$. In normal coordinates the two separated spectral projections of the complex symmetric coordinate matrix are smooth. Apply them on the left and scale the projected matrices by $a_1/X$ and $\tilde f b_1/Y$. The factors extend smoothly in the squared singular values near the simple wall since $\tilde f$ is independent of $Y$ near zero. The exponential differential gives the stated field by flatness, as in [#7991](https://github.com/isogeny-labs/crypto/blob/f98b2636efb6b59a38e7faf9506f7d7ed2e8289c/research/quartic_wall_20261212/FIELD.md).

The disk derivative sums are exactly $1$ and $\tilde f+b_1\tilde f_Y$, the mixed derivative is $b_1\tilde f_X$, and the two cross multipliers sum to $1+O(e^{-cX})$ by separation from the other wall. Thus the bulk retains $1-(1-f)S_{22}+O(X^{-2})$. Relative to the formal interior determinant at the same point the change is
$$
 (zw)^2(1-b_1^2)+O((1-b_1)/X)+O(X^{-2}).
$$
This follows by replacing the second boundary velocity by $f b_1$ and keeping the same bulk, since $g_1 f=zw+O(X^{-1})$. The positive term absorbs the first error. The projection and trace margins persist. Interpolate to $(1,f)$ on $[0.05,0.1]$ with exponentially small field difference.

Use the [strict support comparisons](https://github.com/isogeny-labs/crypto/blob/dd63ce69bcdc022835e572c19729417c69846596/research/quartic_contact_20261212/FIELD.md) for the remaining transitions. Below $0.625$ only the new support and $(2.33,0.48)$ can win for large radius. On $[0.625,0.629]$ the latter has a margin at least $0.001X$ over the homogeneous competitors, dominating the logarithmic correction eventually. Above this interval the axial branch stays inactive. At that linear slope the unscaled determinants at $w,u$ exceed $0.38$. Interpolate to $(1,u)$ there, absorbing the $O(s)$ perturbation and $O(1/r)$ cutoff loss. Keep that constant velocity through the disk contact, where the old comparison has only exponential error. On $[0.98,0.99]$ only the diagonal wins. Switch to $(a_1,b_1)$, which has unit bulk and cost at most $3.02<C$ there. At $u$ the diagonal determinant exceeds $0.07$. The reference extends to the diagonal by smooth spectral calculus. These transitions use fixed smooth convex cutoffs constant near the ends. At ties the active slopes suffice almost everywhere.

Use the reference near the origin, switching radially to the exterior field over $[R,2R]$. The extra bulk term is $O(1/R)$, so for fixed effective $R$ large enough all normalized bulks stay between $w/2$ and a fixed upper bound. Thus outside the compact transition we have
$$
 S(\nabla F,V)\le(C+O(s^3))S:\nabla V .
$$

## Integration needs no triangle inequality

Use the four [divergence-free projected stresses](https://github.com/isogeny-labs/crypto/blob/30614b62f84006168ec268248b59fb2528650dcb/research/quartic_stress_20261212/STRESS.md) separately with their squared norm factors. Write $I(T)$ for the integral of one bulk over $F<T$. This is comparable to the corresponding integrated squared norm. The exterior radial lower derivative and Lipschitz bound give local absolute continuity at large $T$ by coarea. Testing the divergence with a cutoff decreasing linearly over $T<F<T+h$ gives
$$
 I(T)\le\left(C+O(T^{-3/2}\log^{3/2}(2+T))\right)(I(T+h)-I(T))/h
$$
for $0<h<1$, since $X\asymp T$ there. The reciprocal coefficient differs from $1/C$ by an integrable function. Pass to derivatives and integrate from a fixed large radius to get $I(1)\ll e^{-T/C} I(T)$. Sum by orthogonality. Since $F\le10X$, a fixed small Riemannian ball lies inside $F<1$. The [centered local estimate](https://github.com/isogeny-labs/crypto/blob/2d9abb2c1ed1486553eeac17e6487b3fc78fdecf/research/quartic_average_20261212/AVERAGE.md) uses a unitary frame and scale proportional to $N^{-1/2}$, giving squared evaluation cost $N^3$ in real dimension six. This proves the proposed estimate. The only geometric properties used in this integration were properness, comparison with radius, the Lipschitz and coarea bounds and a fixed inner ball. ∎
