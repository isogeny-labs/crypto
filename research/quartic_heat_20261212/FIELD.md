# A smooth field and the integrated estimate

For [the metric](HEAT.md) with the [tuned parameters](STRESS.md) we propose a smooth bounded field $V$, with $m\le S:\nabla V\le m^{-1}$ for some $m>0$ everywhere and
$$
 S(\nabla F,V)\le(C+O(r^{-3/2}))\,S:\nabla V
$$
almost everywhere outside a compact set for every normalized primitive, pure and trace stress of [#7978](https://github.com/isogeny-labs/crypto/blob/30614b62f84006168ec268248b59fb2528650dcb/research/quartic_stress_20261212/STRESS.md). [pcc:unverified]

## First wall

Write $a_1=\tanh(X/2)$, $b_1=\tanh(Y/2)$. For $Y/X\le0.1$ and large $X$ take
$$
 V=(a_1,\tilde s b_1),\qquad \tilde s=w-kh(X,Y\chi(Y)-\rho X)
$$
where the smooth cutoff $\chi$ vanishes up to one and equals one from two onwards. Here $B\asymp X$. Consequently $\tilde s-s=O(X^{-2})$ since the change in argument is bounded and $h_t=O(X^{-2})$. Both first derivatives of $\tilde s$ are $O(X^{-2})$. The multiplier is constant in $Y$ near zero. In the [normal-coordinate construction](https://github.com/isogeny-labs/crypto/blob/f98b2636efb6b59a38e7faf9506f7d7ed2e8289c/research/quartic_wall_20261212/FIELD.md), project the complex symmetric coordinate matrix on the left onto its two separated singular spaces and scale by $a_1/X$ and $\tilde s b_1/Y$. The projections and both scalars are smooth functions of the matrix there, with the second scalar smooth in $Y^2$ near zero. The exponential differential carries this equivariant field to the prescribed radial pair by flatness. The distance itself needs only Lipschitz regularity at the wall.

The radial and orbit derivatives on the disks add to $1$ and $\tilde s+b_1\tilde s_Y$ by the hyperbolic tangent identity. The mixed term is $b_1\tilde s_X\Re S_{12}$. The cross pair has multiplier
$$
 \frac{a_1+\tilde s b_1}2\coth\frac{X+Y}2+
 \frac{a_1-\tilde s b_1}2\coth\frac{X-Y}2=1+O(e^{-\delta X}).
$$
Hence the bulk is $1-(1-s)S_{22}+O(X^{-2})$ uniformly, including the limit at zero.

Only $F_a$ supplies the gradient here. To $O(X^{-2})$ the block in [STRESS.md](STRESS.md) has
$$
 A=g_1,\qquad M=g_1s b_1+g_2,\qquad E=1-s+g_2s b_1.
$$
Compare with the formal interior block at the same point, which still obeys the algebraic heat expansion. The change in $\mathcal H$ is
$$
 (zw)^2(1-b_1^2)+O((1-b_1)/X)+O(X^{-2}).
$$
Indeed $g_2=O(1/X)$, $g_1s=zw+O(1/X)$ and both formal velocity derivatives are $O(X^{-2})$. The positive term absorbs the first error. The trace and pure margins persist as $q=z-w+O(1/X)$. Switch smoothly to $(1,s)$ on $[0.05,0.1]$ in the ratio $Y/X$. The endpoint fields differ by exponentially little there, so the derivative of the cutoff costs exponentially little too.

## Remaining sectors

Use smooth convex transitions constant near the ends. Above $0.1$ keep $(1,s)$ to $0.625$. Switch to $(1,u)$ on $[0.625,0.629]$. Use $(1,u)$ to $0.98$, then switch to the reference $(a_1,b_1)$ by $0.99$. Keep this through the diagonal, where the reference is smooth by symmetric spectral calculus.

Here are the margins used from [#7993](https://github.com/isogeny-labs/crypto/blob/dd63ce69bcdc022835e572c19729417c69846596/research/quartic_contact_20261212/FIELD.md). For the constant pair $(1,d)$ at slope $(x,y)$ the unscaled determinant is
$$
 4d(C-x)(C-y)-(xd+y)^2-(x+d(y-C))^2.
$$

* Below the middle transition only $F_a$ and $(2.33,0.48)\cdot H$ can win. On the transition the latter exceeds every other homogeneous support by at least $0.001X$ by the endpoint comparisons there, so it still wins for large $X$. Above it $F_a$ is inactive by the increasing gap to that linear support. Its $O(\log X)$ correction cannot alter disk or diagonal contact.
* For $(2.33,0.48)$ the determinant exceeds $0.38$ at both $d=w,u$. Strict slack persists under the $O(X^{-1/2})$ velocity perturbation and $O(X^{-1})$ derivative errors. The field comparison is linear in the pair and its derivatives, so strict slack absorbs the extra $O(1/r)$ cutoff cost.
* On the disk with $d=u$ the determinant at $P_0+\xi$ is $-2n\cdot\xi-(1+u^2)|\xi|^2\ge0$ by $-2n\cdot\xi\ge|\xi|^2/\varepsilon$. This sector has constant velocity, with only exponential root errors. At the diagonal transition only the slope $(1.51,1.51)$ wins. Its determinant exceeds $0.07$ at $u$ and the reference has bulk one and cost at most $3.02<C$. Again the cutoff loss is absorbed.

The bulk is bounded below by $w-o(1)$ in the exterior since the constant-pair limiting bulk is $1-(1-d)S_{22}\ge d$. Use the reference inside radius $R$ and switch radially to the exterior field by $2R$. The $O(1/R)$ cost keeps bulk above $w/2$ for a sufficiently large effective $R$. All bulks are bounded above. The stated boundary estimate now holds beyond $2R$ by the compressed tests and the lower bulk bound. At ties one may use any active gradient at differentiability points.

## Coarea

Use each divergence-free projected stress separately as in [#7978](https://github.com/isogeny-labs/crypto/blob/30614b62f84006168ec268248b59fb2528650dcb/research/quartic_stress_20261212/STRESS.md), restoring its squared norm factor. Let $I(T)$ be the integral of $S:\nabla V$ on $F<T$ for that piece. This is comparable to its integrated squared norm. In the exterior the radial derivative of the new support is $vX/r+O(X^{-1/2})$ and that of $F_0$ is at least $2.1$. Hence coarea gives local absolute continuity for large $T$, which suffices. Apply the divergence identity to a Lipschitz cutoff equal to one below $T$ and dropping linearly to zero over $T<F<T+h$. Since the bulk is positive and $r\gg T$ there,
$$
 I(T)\le(C+O(T^{-3/2}))\frac{I(T+h)-I(T)}h.
$$
Pass to derivatives almost everywhere. The reciprocal coefficient differs from $1/C$ by an integrable function, so $I(1)\ll e^{-T/C}I(T)$ by monotonicity and integration from a fixed large radius. Sum by orthogonality and apply [centered evaluation](https://github.com/isogeny-labs/crypto/blob/3a7bc8bdd821d6f40e7da61822ad445d37a32fc9/research/quartic_flux_20261212/FLUX.md) on a fixed small ball inside $F<1$. In six dimensions the squared evaluation at scale $N^{-1/2}$ costs $N^3$. Thus for a lifted harmonic form $\alpha$ at any center $o$,
$$
 |\alpha(o)|^2\ll N^3 e^{-T/C}\int_{F(o,x)<T}|\alpha(x)|^2\,dx .
$$
The constants are uniform in the center and level for fixed parameters. ∎
