# Attaining the axial endpoint

Use [#7991's disk coordinates](https://github.com/isogeny-labs/crypto/blob/f98b2636efb6b59a38e7faf9506f7d7ed2e8289c/research/quartic_wall_20261212/FIELD.md) $H=(X,Y)$ with $X\ge Y\ge0$, $r=|H|$. Define
$$
 C=1+\sqrt{(13+5\sqrt{17})/8},\quad u=(\sqrt{17}-1)/4,\quad
 z^4+4z=4,\quad z>0,\quad w=\frac{2-z}{1+z^2},\quad v=Cz.
$$
Keep $P=(2,1)$, $n=(1+u^2)P+C(u,u(2-u))$ and $\epsilon=1/20000$. Our proposed distance is
$$
 F(H)=\max\{vX,\ 2.33X+0.48Y,\ (P-\epsilon n)\cdot H+\epsilon |n|r,\ 1.51(X+Y)\}.
$$
We claim the evaluation estimate of #7991 with this distance and unchanged exponent $1/C$, attaining the [upper bound](LIMIT.md). [pcc:unverified]

## Admissible slopes

Every supporting vector $(x,y)$ has $x\ge y\ge0$. Its length on a relative matrix $A$ is $2(x-y)\log\|A\|+2y\log\|\wedge^2 A\|$. The supremum defines an invariant distance by submultiplicativity and inversion symmetry. Radial segments have proportional lengths and the Weyl extension is a convex homogeneous norm. By comparison with #7991 and the individual support lengths, $2.1r\le F\le3r$. The coefficient on the first axis is exactly $v$.

Use the [stress decomposition and compression](https://github.com/isogeny-labs/crypto/blob/30614b62f84006168ec268248b59fb2528650dcb/research/quartic_stress_20261212/STRESS.md) for the primitive, trace and pure pieces. For a normalized stress $S$ the velocity $(1,s)$ has limiting bulk $B_s=1-(1-s)S_{22}\ge s$ for $0<s\le1$ on interior sectors. The limiting comparison $S((x,y),(1,s))\le CB_s$ for $0\le y\le x<C$ follows from
$$
 \mathcal D_s(x,y)=4s(C-x)(C-y)-(xs+y)^2-(x+s(y-C))^2\ge0 .
$$
Indeed the trace-free compression also requires $x+s(y-C)\le2C$, which holds. Adding back the last square gives the pure determinant test and the trace test follows.

* At $(v,0)$ the determinant divided by $C^2$ is exactly the $D$ of [LIMIT.md](LIMIT.md) at $x=z$. It vanishes at $s=w$ by the completed square. At $s=u$ it is strictly negative.
* At $P+h$ and $s=u$ the determinant is $-2n\cdot h-(1+u^2)|h|^2$. The disk gives $-2n\cdot h\ge |h|^2/\epsilon$ by squaring its defining inequality. This includes equality at $P$. Its support is at most $2.001X+1.001Y$ since $|n|<8$. The diagonal slope at $u$ has determinant above $0.07$ as in #7991.
* At $G=(2.33,0.48)$ both determinants are greater than $0.38$. For example enclose $C$ in $(3.049863,3.049864)$, $w$ in $(0.652902,0.652903)$ and $u$ in $(0.780776,0.780777)$. For $s\in[a,b]$ use the two lower endpoints for the positive product, $xb+y$ for the first absolute value and the larger endpoint absolute value of $x+s(y-C)$ for the last. The brackets follow by polynomial signs and monotonicity. Strict slack is uniform over the compact normalized tests.

Write $t=Y/X$. On $[0.625,0.629]$ the slope $G$ alone is active. Dividing by $X$, its excess over each of $v$, $2.001+1.001t$ and $1.51(1+t)$ exceeds $0.001$ at both endpoints, hence throughout. Use $2.62892930<v<2.62892932$. Below this interval only the axis and $G$ can be active by the same linear comparisons, and above it the axis is inactive. Near $t=0$ through $0.1$ only the axis is active, and on $[0.98,1]$ only the diagonal is active. Both new slopes lie below $P$ along $n$ since $n_2/n_1>0.7$.

## Wall regularity and the three transitions

Let $a=\tanh(X/2)$ and $b=\tanh(Y/2)$. Near $Y=0$ at large $r$ take $V=(a,wb)$. The [spectral projection construction](https://github.com/isogeny-labs/crypto/blob/f98b2636efb6b59a38e7faf9506f7d7ed2e8289c/research/quartic_wall_20261212/FIELD.md) applies for any fixed $w$. In normal coordinates project the complex symmetric matrix on the left onto the two separated singular subspaces and scale by $a/X,wb/Y$. These factors are smooth in the squared singular values, including zero by continuity, and the singular projections are smooth for separated values. Applying the differential of the exponential gives the stated radial field by flatness. This is smooth and equivariant across the wall.

The two disk derivative sums are exactly $1,w$ including at zero. The cross pair contributes the multiplier
$$
 \frac{a+wb}2\coth\frac{X+Y}2+
 \frac{a-wb}2\coth\frac{X-Y}2
 =1+\frac{(1-w)b^2(1-a^2)}{a^2-b^2}.
$$
For $t\le0.1$ the two coth terms approach one exponentially uniformly. The bulk is $B_w+O(e^{-cr})$ for an effective $c>0$. For the boundary use the fixed bulk $B_w$ even though the second velocity is $wb$. Replacing $a$ by one costs an exponential error. The compressed determinant at velocity $(1,s)$ with that fixed bulk is
$$
 4w(C-v)C-v^2s^2-(v-wC)^2\ge0\qquad(0\le s\le w)
$$
by equality at $w$. The trace parameter stays $v-wC$. Thus all component tests pass uniformly.

Use smooth convex cutoffs, constant near their ends, in the listed exterior sectors. Between them retain the indicated constant velocity.

1. On $[0.05,0.1]$ switch from $(a,wb)$ to $(1,w)$. Their difference is exponentially small, so differentiating the cutoff costs an integrable error even though the limiting determinant vanishes.
2. On $[0.625,0.629]$ switch from $(1,w)$ to $(1,u)$. Both endpoint comparisons have uniform strict slack for $G$. The gradient of the cutoff costs $O(1/r)$ since it depends on the ratio $t$. Absorb it using this slack for all sufficiently large $r$.
3. On $[0.98,0.99]$ switch from $(1,u)$ to the smooth reference $(a,b)$ and retain the latter to the diagonal. Its bulk is one and diagonal boundary cost at most $3.02<C$ by [the reference computation](https://github.com/isogeny-labs/crypto/blob/30614b62f84006168ec268248b59fb2528650dcb/research/quartic_stress_20261212/FIELD.md). Again both endpoints have strict slack.

Use the reference inside a fixed radius $R$ and switch radially to the exterior field by $2R$. This costs $O(1/R)$ in the bulk. By the root formulas, constant velocities on closed interior sectors have exponentially small bulk error. Since each limiting bulk is at least $w$, take $R$ sufficiently large to give bulk bounded below by $w/2$ and above by an absolute constant throughout. The estimates are effective using fixed cutoffs and $\coth t-1=2/(e^{2t}-1)$. Beyond $2R$ the resulting smooth bounded field satisfies almost everywhere
$$
 S(\nabla F,V)\le (C+O(e^{-cr}))\, S:\nabla V .
$$
In particular no $1/r$ loss is left at either equality.

## Integration

For each [divergence-free projected stress](https://github.com/isogeny-labs/crypto/blob/30614b62f84006168ec268248b59fb2528650dcb/research/quartic_stress_20261212/STRESS.md) restore the squared norms and integrate the bulk on $F<T$, writing the result as $I(T)$. It is comparable to the integrated squared norm and locally absolutely continuous by coarea, since the radial derivative of $F$ is at least $2.1$. Apply the divergence identity with a Lipschitz cutoff dropping linearly across $T<F<T+h$. The positive bulk below $T$ is bounded by the shell flux divided by $h$. For $T>6R$ this gives
$$
 I(T)\le (C+O(e^{-cT/3}))\,(I(T+h)-I(T))/h .
$$
The differential inequality and integrability of the error give $I(1)\ll e^{-T/C}I(T)$. Sum by orthogonality of the four original pieces. [Centered evaluation](https://github.com/isogeny-labs/crypto/blob/2d9abb2c1ed1486553eeac17e6487b3fc78fdecf/research/quartic_average_20261212/AVERAGE.md) on a fixed ball inside $F<1$ gives the squared point factor $N^3$ by rescaling a unitary frame by $N^{-1/2}$ in dimension six. This proves the proposed estimate with no logarithmic loss and with constants uniform in the center and level. ∎
