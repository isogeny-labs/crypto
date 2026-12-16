# Increasing the first disk support

We keep the stress multiplier of [#7978](https://github.com/isogeny-labs/crypto/blob/30614b62f84006168ec268248b59fb2528650dcb/research/quartic_stress_20261212/STRESS.md) and its decay rate. The change is to the invariant distance. In disk coordinates $H=(X,Y)$ with $X\ge Y\ge0$ put
$$
 C=1+\sqrt{(13+5\sqrt{17})/8},\qquad u=(\sqrt{17}-1)/4,\qquad
 P=(2,1),\qquad n=(1+u^2)P+C(u,u(2-u)).
$$
With $\epsilon=1/20000$, set
$$
 F(H)=\max\{(P-\epsilon n)\cdot H+\epsilon |n||H|,\quad (5/2)X,\quad 1.51(X+Y)\}.
$$
We claim the [point evaluation estimate](https://github.com/isogeny-labs/crypto/blob/30614b62f84006168ec268248b59fb2528650dcb/research/quartic_stress_20261212/FIELD.md) with this $F$ and the same exponent $\delta=1/C$, together with a stronger integrated mixing estimate. [pcc:unverified]

## Contact and field

The first function is the support of a disk touching $P$. Its gradients are feasible for the limiting multiplier $(1,u)$ since the primitive determinant at $P+h$ is $-2n\cdot h-(1+u^2)|h|^2$ and $-2n\cdot h\ge |h|^2/\epsilon$ in this disk. We have $|n|<8$, $0.7<n_2/n_1<0.9$. Thus the gradients differ from $P$ by less than $0.001$. Every support vector $(x,y)$ satisfies $x\ge y\ge0$. Its length on a relative matrix $A$ is $2(x-y)\log\|A\|+2y\log\|\wedge^2 A\|$, so the maximum defines an invariant distance with proportional radial lengths.

The distance dominates the old one, with $2.1|H|\le F\le3|H|$. Alternatively replace the disk by $P$ for the lower bound and test the chamber walls and the two joins $Y/X=1/2,49/51$, using concavity of each active linear form in angle on the unit circle. Both outer supports are strictly below $P\cdot H$ along $n$. The gap $F-P\cdot H$ is bounded below by $\epsilon |n||H|(1-\cos\theta)$ at angle $\theta$ from $n$. Integrating the density majorant $e^{P\cdot H}$ as in [#7978](https://github.com/isogeny-labs/crypto/blob/30614b62f84006168ec268248b59fb2528650dcb/research/quartic_stress_20261212/FIELD.md) gives volume $O((1+T)^{1/2}e^T)$ for $F\le T$.

For either outer gradient $(x,y)=(5/2,0),(1.51,1.51)$ the reference field $V_0=(\tanh(X/2),\tanh(Y/2))$ has unit normalized bulk and boundary cost bounded by
$$
 \frac{x+y+\sqrt{(x+y)^2+6(x^2+y^2)}}3
 \le \max\{5(1+\sqrt7)/6,3.02\}<C.
$$
For constant radial velocity $(1,w)$ the limiting bulk on a unit component is $1-(1-w)S_{22}\ge w$. The primitive determinant from [the compression](https://github.com/isogeny-labs/crypto/blob/30614b62f84006168ec268248b59fb2528650dcb/research/quartic_stress_20261212/STRESS.md) is
$$
 \mathcal D=4w(C-x)(C-y)-(xw+y)^2-[x+w(y-C)]^2.
$$
At both slopes it exceeds $0.07$ for $w=u,1$. Indeed for $C\in[L,H_1]=[3.049863,3.049864]$ and $w\in[a,b]=[0.780776,0.780777]$ or $[1,1]$, use $4a(L-x)(L-y)$ for the positive term, $xb+y$ for the first absolute value and the larger of $|x+a(y-L)|,|x+b(y-H_1)|$ for the other. The trace condition $x+w(y-C)\le2C$ holds. The pure determinant in fourfold normalization is $\mathcal D+[x+w(y-C)]^2$ with $x<C$, so the pure and trace tests also pass.

For $Y/X\le0.1$ or $\ge0.98$ the disk is inactive by its upper support $2.001X+1.001Y$. Use [the same smooth interpolation](https://github.com/isogeny-labs/crypto/blob/30614b62f84006168ec268248b59fb2528650dcb/research/quartic_stress_20261212/FIELD.md) from $V_0$ toward $(1,u)$, with angular cutoff one on $[0.1,0.98]$, zero off $(0.05,0.99)$ and radial cutoff rising on $[R,2R]$. On its support the four root factors approach their limits exponentially. The extra derivative is $O(1/|H|)$, so the normalized bulk stays at least $u/2$ for large fixed $R$. Outside $2R$ the angular switches have strict endpoint slack. On the central sector there is only an exponentially small error. The divergence and coarea argument thus gives the same $N^3e^{-\delta T}$ squared evaluation factor with integrable error at equality. No projection or truncation changes.

## Integrated mixing

In [#7981's spherical estimate](https://github.com/isogeny-labs/crypto/blob/df203d4f4d6e0b00dc7105d3201dcd1ca2880f8c/research/quartic_mixing_20261212/MIXING.md) the pointwise exponential factor is $e^{-(X+Y)/4}$. Combining with the density gives
$$
 2X+Y-(X+Y)/4=(7X+3Y)/4
 \le \tfrac{17}{20}\max\{(5/2)X,2X+Y\}\le \tfrac{17}{20}F.
$$
Use the first linear term for $2Y\le X$ and the second elsewhere. Equality in the first comparison occurs at $2Y=X$. The disk can only help. On $F\le 2T+6$ the integrated error is $O((1+T)^3 e^{17T/10})$, including the area and the spherical polynomial.

Use the [periodization of #7981](https://github.com/isogeny-labs/crypto/blob/df203d4f4d6e0b00dc7105d3201dcd1ca2880f8c/research/quartic_mixing_20261212/COVERS.md) on the original truncated charts with $l=\log Y_{\rm sieve}$ and $T\asymp l$. Write $\ll_*$ for an effective bound allowing a fixed power of $l$. The integrated displacement count at $F\le 2T$ in any subgroup of index $d$ is
$$
 \ll_* e^{2T}/d+e^{17T/10}.
$$
In fact the same bump of Riemannian radius one still costs six at the two ends. Its squared norm on the unnormalized quotient is bounded by the full displacement-two count, whose chart integral costs $O((1+l)^2)$. The mass-one constant projection gives the reciprocal index. Hence the principal bound for odd squarefree $c$ has $d\gg c^{10}$. For rational rank at most two of $\gamma-I$, sum over nonzero vector stabilizers at a prime $Q$ of index $Q^4-1$, then divide by $Q^2-1$ fixed vectors per matrix. This gives
$$
 \ll_* e^{2T}Q^{-2}+e^{17T/10}Q^2 .
$$
These estimates do not require an injectivity radius uniform in the cusp. ∎
