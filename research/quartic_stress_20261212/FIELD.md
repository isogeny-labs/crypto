# A radial multiplier and a distance with quadratic contact

Take $C,u,P$ from [STRESS.md](STRESS.md), and $H=(X,Y)=(2s,2t)$ with $X\ge Y\ge0$ in disk distances from the center. Write $r=|H|$. We prove the proposed decay with exponent $1/C$, including equality in the limiting estimate. [pcc:unverified]

## Angular derivatives

On a regular chamber the polar metric has orthogonal flat and orbit directions. The four positive roots in this normalization are
$$
 X,\quad Y,\quad (X+Y)/2,\quad (X-Y)/2
$$
with real multiplicity one each, from the diagonal Cartan entries $s,t,-s,-t$. For an isotropy-equivariant radial field with components $v(H)$ the radial block of $\nabla V$ is the ordinary derivative of $v$. The orbit block has diagonal entries $\lambda(v)\coth\lambda(H)$ in the respective root directions. Indeed the orbit Jacobi fields from isotropy rotations have lengths proportional to $\sinh\lambda(H)$ by the symmetric-space curvature equation, with mutually orthogonal root spaces. Differentiating the orbit metric along $v$ gives these logarithmic derivatives for the symmetric part. There are no mixed terms since orbit fields commute with radial translation in polar coordinates and $v$ is independent of orbit position.

The first two angular directions are the partners under $J$ of the two radial vectors by the totally geodesic product of disks. Its normal plane is $J$-invariant and spanned by the remaining pair. Thus a Hermitian stress has equal diagonal entries on the two latter directions. For $V_*=(1,u)$ all four coth factors are $1+O(e^{-cr})$ on closed interior sectors. The last two multipliers sum to one in the limit. This proves the bulk formula of [STRESS.md](STRESS.md).

For $V_0=(a,b)=(\tanh(X/2),\tanh(Y/2))$, smooth even at the walls by the [homotopy formula](https://github.com/isogeny-labs/crypto/blob/3a7bc8bdd821d6f40e7da61822ad445d37a32fc9/research/quartic_flux_20261212/FLUX.md) $V_0=-J\eta^\sharp$, the two derivatives in the first plane sum to
$(1-a^2)/2+(1+a^2)/2=1$.
The second plane gives the same sum with $b$. The last pair contributes $(1+ab)/2+(1-ab)/2=1$. Hence $S:\nabla V_0=1$ for normalized components everywhere by continuity. For nonnegative radial gradient $g=(x,y)$, [#7976's compression](https://github.com/isogeny-labs/crypto/blob/3a7bc8bdd821d6f40e7da61822ad445d37a32fc9/research/quartic_flux_20261212/FLUX.md) applied to $\operatorname{sym}(gV_0^*)$ gives
$$
 S(g,V_0)\le (x+y+\sqrt{(x+y)^2+6|g|^2})/3.
$$
Indeed the maximum on primitive components uses $g\cdot V_0$ and $|g||V_0|$ in place of $x+y$ and $\sqrt2|g|$, with the factor three on the squared product. The pure and trace terms are smaller or equal. Both outer slopes below have cost at most $3.02<C$.

## The support

Put $n=(1+u^2)P+C(u,u(2-u))$ and $\epsilon=1/20000$. For the determinant of [STRESS.md](STRESS.md),
$$
 \mathcal D(P+h)=-2n\cdot h-(1+u^2)|h|^2.
$$
The entire disk with center $P-\epsilon n$ and radius $\epsilon|n|$ is admissible, since $-2n\cdot h\ge |h|^2/\epsilon$ there. The rational brackets give $5<n_1<6$, $4<n_2<5$, $0.7<n_2/n_1<0.9$ and $|n|<8$. Its points are within $0.001$ of $P$. Take
$$
 F(H)=\max\{(P-\epsilon n)\cdot H+\epsilon|n|r,\quad 2.2X,\quad 1.51(X+Y)\}.
$$
All support vectors satisfy $x\ge y\ge0$. On relative symplectic matrices $A$ the corresponding linear lengths are
$2(x-y)\log\|A\|+2y\log\|\wedge^2 A\|$.
By submultiplicativity, inversion symmetry and compact invariance their maximum is an invariant distance. Subsegments along a radial geodesic have proportional lengths. We have
$$
 2.1r\le F\le3r .
$$
For the lower bound replace the disk by $P$ and check the two walls and the joins $Y/X=1/5,49/51$. On each unit arc the positive linear function is concave in the angle. The upper bound follows from the support lengths. Almost everywhere the gradient is an active support vector in the flat and has norm at least $F/r$.

At angle $\theta$ from $n$, $F-P\cdot H\ge\epsilon|n|r(1-\cos\theta)$. The chamber density is bounded by a constant times $e^{P\cdot H}$ by multiplying the four root factors. In radial coordinate $v=F$ the flat area element is $O(v)\,dv\,d\theta$, and $P\cdot H\le v(1-c\theta^2)$. Integrating the Gaussian then in $v$ gives
$$
 \operatorname{vol}(F<T)\ll(1+T)^{1/2}e^T.
$$

## Switching fields

The disk is inactive for $Y/X\le0.1$ or $Y/X\ge0.98$ by comparing $2.001X+1.001Y$ to the two outer lengths. Take smooth cutoffs in $[0,1]$ with $\phi=1$ on $[0.1,0.98]$ and zero off $(0.05,0.99)$, and $\chi$ zero up to one and one from two onward. Set
$$
 V=V_0+\phi(Y/X)\chi(r/R)(V_*-V_0).
$$
Extend by $V_0$ at the origin and walls. This is a smooth field since the added term lives on regular radial directions. The new derivative term is bounded by $O(1/r)$ on its support $r\ge R$ for fixed cutoffs. Indeed the ratio has gradient $O(1/r)$ there and the radial cutoff derivative is supported on $R\le r\le2R$. The remaining bulk is a convex combination of $1$ and $B_*+O(e^{-cr})$ with uniform constants on the support. Taking $R$ sufficiently large gives $u/2\le S:\nabla V\ll1$ throughout. The choice is effective using bounded cutoff derivatives and $\coth t-1=2/(e^{2t}-1)$.

Beyond $2R$ on the angular transitions only outer slopes occur. Both endpoint inequalities have uniform strict slack, so increasing $R$ absorbs the derivative and root errors there. Outside the transitions $V_0$ is used only with outer slopes, or $V_*$ applies without a cutoff derivative. In the latter region all possible slopes pass the limiting test, leaving just the exponential error. Restoring the squared norms gives almost everywhere for $r>2R$
$$
 S(\nabla F,V)\le(C+O(e^{-cr})) S:\nabla V.
$$
A discontinuous switch would require controlling a separate surface measure.

## Integrating the bulk

Let $I(T)=\int_{F<T} S:\nabla V$ for one projected piece. It is comparable to its integrated squared norm and locally absolutely continuous by coarea. Integrate the divergence identity against a Lipschitz cutoff equal to one below $T$ and falling linearly to zero by $T+h$, using smooth approximation. For $T>6R$ this gives
$$
 I(T)\le h^{-1}\!\int_{T<F<T+h} S(\nabla F,V)
 \le (C+O(e^{-cT/3}))(I(T+h)-I(T))/h .
$$
Consequently $I'\ge(C^{-1}-O(e^{-cT/3}))I$ almost everywhere. An integrating factor gives $I(1)\ll e^{-T/C}I(T)$ with a fixed constant because the error is integrable. Sum the four estimates and use orthogonality of the original projections. Apply [centered evaluation](https://github.com/isogeny-labs/crypto/blob/2d9abb2c1ed1486553eeac17e6487b3fc78fdecf/research/quartic_average_20261212/AVERAGE.md) to the original form on a fixed small ball within $F<1$. In the centered unitary principal frame, scaling by $N^{-1/2}$ bounds the connection coefficients and their fixed derivatives uniformly for angular size $N$. The six-dimensional squared point cost is $N^3$. Thus for the original lift
$$
 |\alpha(o)|^2\ll N^3 e^{-T/C}\int_{F(o,z)<T}|\alpha(z)|^2\,dz .
$$
The argument is homogeneous in the center and independent of the level. ∎
