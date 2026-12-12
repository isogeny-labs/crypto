# A smooth multiplier at the first wall

In [#7983's disk coordinates](https://github.com/isogeny-labs/crypto/blob/8454e154b4802ee05c5fe3d9c1e4549f131ee6a0/research/quartic_axis_20261212/GEOMETRY.md) write $H=(X,Y)$, $X\ge Y\ge0$, $r=|H|$. Set
$$
 C=1+\sqrt{(13+5\sqrt{17})/8},\quad u=(\sqrt{17}-1)/4,\quad
 P=(2,1),\quad n=(1+u^2)P+C(u,u(2-u)).
$$
With $\epsilon=1/20000$ and $v=2.57$ or $2.6088$, put
$$
 F=\max\{(P-\epsilon n)\cdot H+\epsilon |n|r,\ vX,\ 1.51(X+Y)\}.
$$
We propose the same squared point evaluation decay $N^3\exp(-T/C)$ as in #7983. The new input is the wall field. The old reference estimate gives only $v\le3C/(1+\sqrt7)$, passing at $2.5095$ but failing at both new choices. [pcc:unverified]

## Distance and interior field

Every support vector $(x,y)$ has $x\ge y\ge0$. The length of a relative symplectic matrix is the maximum of $2(x-y)\log\|A\|+2y\log\|\wedge^2 A\|$, giving an invariant distance by submultiplicativity and inversion symmetry. Radial geodesics still have proportional lengths. We have $2.1r\le F\le3r$ by comparison below with #7983 and above with the support lengths. Along $n$ the added support stays strictly below $P$ since $0.7<n_2/n_1<0.9$. The angular gap from the disk is unchanged, so the volume bound $O((1+T)^{1/2}e^T)$ and the subgroup periodization bound of #7983 continue to hold. Alternatively both upper bounds follow by inclusion of balls. At displacement $2T$ the entry and area bounds are
$$
 E=\exp(T/v),\qquad J=\exp(100T/151).
$$

Use [#7978's stress decomposition](https://github.com/isogeny-labs/crypto/blob/30614b62f84006168ec268248b59fb2528650dcb/research/quartic_stress_20261212/STRESS.md) into the primitive middle, trace and two pure components. Each stress is divergence free. On a normalized scalar component its Hermitian form $S$ has complex trace one and norm at most one. On closed interior sectors the velocity $V_*=(1,u)$ has bulk
$$
 S:\nabla V_* = B_*+O(e^{-cr}),\qquad B_*=1-(1-u)S_{22}\ge u
$$
by the [root calculation](https://github.com/isogeny-labs/crypto/blob/30614b62f84006168ec268248b59fb2528650dcb/research/quartic_stress_20261212/FIELD.md). The limiting boundary comparison $S((x,y),V_*)\le CB_*$ follows for $0\le y\le x<C$ from
$$
 \mathcal D=4u(C-x)(C-y)-(xu+y)^2-[x+u(y-C)]^2\ge0.
$$
Indeed this is the determinant test for the compression to trace-free diagonal triples, with trace condition $x+u(y-C)\le2C$. Adding back the last square gives the pure determinant test, and the trace component follows as well.

At $P+h$ this determinant equals $-2n\cdot h-(1+u^2)|h|^2$ by the displayed radicals. The disk satisfies $-2n\cdot h\ge |h|^2/\epsilon$, so it passes including equality. Its gradients are within $0.001$ of $P$ since $|n|<8$. It is inactive for $Y/X\le0.1$ and $Y/X\ge0.98$ by comparison with $2.001X+1.001Y$. The determinant at the diagonal support exceeds $0.07$.

## The wall calculation

Write $a=\tanh(X/2)$ and $b=\tanh(Y/2)$. For $Y/X\le0.1$ and large $r$ use
$$
 V_w=(a,ub).
$$
This extends smoothly across $Y=0$. For example in normal coordinates the two radial parameters are singular values of a complex symmetric tangent matrix with a fixed normalization. The spectral projections for their squares are smooth where the values are separated, including a simple zero. Project the tangent matrix on the left by these two projections, multiply respectively by $\tanh(X/2)/X$ and $u\tanh(Y/2)/Y$, then apply the differential of the exponential. These factors are smooth functions of the squared values at zero. In a diagonal frame the result is the prescribed radial vector since the flat is totally geodesic. This construction is equivariant under unitary congruence.

There are no mixed radial derivatives. The radial derivative plus the orbit multiplier on the first disk is $(1-a^2)/2+(1+a^2)/2=1$, and on the second it is $u$ by the same identity, also at zero. The remaining two orbit axes are a complex pair with equal stress entries. Their multipliers sum to
$$
 \frac{a+ub}{2}\coth\frac{X+Y}2+
 \frac{a-ub}{2}\coth\frac{X-Y}2
 =1+\frac{(1-u)b^2(1-a^2)}{a^2-b^2}.
$$
The error is $O(e^{-cr})$ uniformly here since $X-Y\ge0.9X$, both coth factors approach one exponentially and $a=1+O(e^{-X})$. Thus the limiting bulk stays $B_*$ even where the second velocity vanishes.

For the only active gradient $(v,0)$ compare the boundary with this **fixed bulk**. Replacing $a$ by one costs an exponentially small error. The form $S((v,0),(1,s))$ is affine in $s\in[0,u]$. The compression matrix for the comparison with $CB_*$ has block
$$
 \begin{pmatrix}v&vs/2\\vs/2&C(1-u)\end{pmatrix}
$$
and zero third row and column. The trace parameter remains $v-uC$ throughout. Hence its primitive determinant is
$$
 4u(C-v)C-v^2s^2-(v-uC)^2.
$$
The minimum is at $s=u$ and exceeds $0.00044$ at both choices by substitution with $3.049863<C<3.049864$ and $0.780776<u<0.780777$. At $v=2.609$ the same determinant is negative at $s=u$. This is a limit of this particular velocity. The other components again follow from the determinant and trace tests.

## Interpolation and coarea

Take an exterior field equal to $V_w$ up to ratio $0.05$, smoothly interpolated to $V_*$ by $0.1$. Keep $V_*$ through $0.98$ and interpolate to $V_0=(a,b)$ by $0.99$, retaining $V_0$ to the diagonal. Use fixed smooth convex cutoffs constant near each end. The first transition has only the axis slope and the two fields differ by exponentially little there. The last has only the diagonal slope, with strict slack for both endpoints since $V_0$ has bulk one and boundary cost at most $3.02<C$. The cutoff derivative is $O(1/r)$, absorbed there by strict slack. On the central region even at disk contact only exponential errors remain.

Use $V_0$ below radius $R$, switching smoothly to the exterior field on $[R,2R]$. On this compact transition we need only positive bulk. The convex combination of bulks is at least $u-O(e^{-cr})-O(1/r)$ and the extra derivative costs $O(1/R)$. A sufficiently large fixed effective $R$ gives bulk between $u/2$ and a fixed constant everywhere. Beyond $2R$ we have almost everywhere
$$
 S(\nabla F,V)\le(C+O(e^{-cr})) S:\nabla V .
$$
This last error must be integrable in the radial variable.

Restore the component norms. For one projected form integrate the bulk on $F<T$ to obtain $I(T)$. Its integrand is comparable to squared norm. The function is locally absolutely continuous by coarea since the radial derivative of $F$ is at least $2.1$ away from the origin. Test the divergence against a Lipschitz cutoff decreasing linearly on $T<F<T+h$. The inner bulk is bounded by the shell flux divided by $h$, hence for $T>6R$
$$
 I(T)\le(C+O(e^{-cT/3}))(I(T+h)-I(T))/h .
$$
Integration of the differential inequality gives $I(1)\ll e^{-T/C}I(T)$ with no polynomial loss. Sum the four inequalities by orthogonality and use [centered evaluation](https://github.com/isogeny-labs/crypto/blob/2d9abb2c1ed1486553eeac17e6487b3fc78fdecf/research/quartic_average_20261212/AVERAGE.md) on the original form. A fixed small ball lies inside $F<1$. In a centered unitary frame at scale $N^{-1/2}$ the connection and its fixed derivatives are uniformly bounded after rescaling. The squared point cost in six real dimensions is $N^3$. This proves the proposed evaluation with constants independent of the center and level. ∎
