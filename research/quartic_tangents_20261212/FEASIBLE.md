# The complete local stress region

Use [the common tangent estimate](TANGENTS.md). Write $(x,y)=\nabla f/C$ at a differentiability point in $X>Y>0$. Convexity and signed permutation symmetry imply $x\ge y\ge0$ by reflection across the two walls and the supporting inequality. For any such ordered pair, we propose the following equivalence for the limiting algebraic tests. [pcc:unverified]

There exists a single positive velocity pair satisfying all primitive comparisons if and only if
$$
 \boxed{\quad x+2y+\sqrt{(x^2+y^2)(x^2+(1-y)^2)}\le2 .\quad} \tag{1}
$$
When this holds one may choose velocity $(1,s)$ with $0<s\le1$, so the limiting bulk is strictly positive for every stress. This sufficiency is for the constant tests at one gradient. Constructing a global smooth field with controlled transitions is a separate issue.

## Compression and velocity optimization

Normalize the first velocity to one. Write $s>0$ for the ratio. Move the term $(s-1)S_{22}$ to the left. The comparison becomes $\operatorname{tr}(ST)\le1$ where $T$ has zero third row and column and block
$$
 T_2=\begin{pmatrix}x&(xs+y)/2\\(xs+y)/2&1+s(y-1)\end{pmatrix}.
$$
Put $q=x+s(y-1)$, so $\operatorname{tr} T=1+q$. Line projections give $x\le1,y\le1$ and thus $q\le1$.

For completeness, in an eigenframe of $T$ the minimum of $\operatorname{tr}(A^2T)$ for fixed eigenvalues of $A$ is a permutation pairing. The squared moduli of the unitary basis change are doubly stochastic, and permutations are attainable. Varying the eigenvalues of $A$ therefore reduces to compressing the diagonal eigenvalue matrix of $T$ onto the plane of triples summing to zero. This compression $K$ has trace $2(1+q)/3$ and determinant $\det T_2/3$ by the three equal squared minors. The primitive test is $2K-qI\ge0$. Its trace condition $q\le2$ holds. Three times its determinant is
$$
 D=4s(1-x)(1-y)-(xs+y)^2-(x+s(y-1))^2.
$$
This also follows by testing a real symmetric upper block with compensating third diagonal as in [#7993](https://github.com/isogeny-labs/crypto/blob/dd63ce69bcdc022835e572c19729417c69846596/research/quartic_contact_20261212/LIMIT.md). Thus $D\ge0$ is necessary and sufficient here.

Put $R=x^2+y^2$, $M=x^2+(1-y)^2$ and $L=2-x-2y$. Then
$$
 D=-R+2Ls-Ms^2,\qquad MD=L^2-RM-(Ms-L)^2.
$$
Here $M>0$. Except at the origin, existence of a positive $s$ requires $L>0$ and $L^2\ge RM$, exactly (1). Conversely (1) implies $x<1$ since $\sqrt{RM}\ge x^2$ and equality at $x=1,y=0$ in (1) fails. Take $s=L/M$ if it is at most one. When $L>M$, the concave quadratic is increasing up to one. In this case $R+x<1$, forcing $y<1/2$ since $x\ge y$. Consequently $D(1)=3-2R-2x-2y>0$, so we can take one. This also covers the origin. For these choices $1+(s-1)S_{22}\ge s$.

## A quadratic supporting inequality

Let $z$ be the positive root of $z^4+4z=4$. Put
$$
 d=\sqrt{1+z^2}=(2-z)/z,\qquad
 \rho=\frac{2d-z}{d+2z^2+1}=\frac{4-2z-z^2}{2+2z^3},\qquad
 \mu=\frac z{d+2z^2+1}.
$$
In particular $0.467<\rho<0.468$. The product $RM=(R-y)^2+x^2$. Project $(R-y,x)$ on the unit vector $(z,1)/d$. Substitution into (1) and expansion at $(z,0)$ give
$$
 \boxed{\quad x+\rho y+\mu\big((x-z)^2+y^2\big)\le z .\quad} \tag{2}
$$
This gives a deficit from both transverse slope and distance to contact. Applying Euler's identity at differentiability points, and continuity elsewhere, yields
$$
 f(X,Y)/C\le zX+\frac{(Y-\rho X)_+^2}{4\mu X}\qquad(X>0,\ 0\le Y\le X).
$$
Indeed maximize $(Y-\rho X)y-\mu Xy^2$ over $y\ge0$. In particular $f(1,0)/C\le z$. At equality, $f(X,Y)\ge f(X,0)=CzX$ by reflection and convexity. Thus **the whole sector** $0\le Y\le\rho X$ is flat in the second variable. This also quantifies near equality since $f(X,0)$ always supplies the lower bound. At contact $D$ has just the double root $s=w=(2-z)/(1+z^2)$. The common limiting velocity ratio is therefore forced wherever the gradient is $(Cz,0)$.

For a finite square in [the tangent estimate](TANGENTS.md), let $\nu$ denote the error on the right of (4). With ordered normalized gradient in a bounded set, both averaged components stay bounded above and below. Normalization changes the comparison by $O(\nu)$. Thus $2K-qI$ has eigenvalues at least $-O(\nu)$ and bounded above, giving $D\ge-O(\nu)$. Near $(z,0)$ both $L$ and $M$ stay bounded below. Consequently
$$
 x+\rho y+\mu((x-z)^2+y^2)\le z+O(\nu),\qquad
 |Ms-L|^2\le L^2-RM+O(\nu).
$$
In particular an exactly axial contact plane forces $s=w+O(\sqrt\nu)$. The velocity statement concerns the weighted averages.

## Sharpness audit

The field constructed in [#7993](https://github.com/isogeny-labs/crypto/blob/dd63ce69bcdc022835e572c19729417c69846596/research/quartic_contact_20261212/FIELD.md) has bounded speed and positive bulk. The distance is the maximum of linear supports with ordered nonnegative coefficients. Submultiplicativity on vectors and exterior squares gives a group-invariant metric. Its homogeneous profile equals its stable norm. The supporting segment with gradient $(2.33,0.48)$ dominates on $[0.625,0.629]$ in $Y/X$. The two endpoint determinants there exceed $0.38$, allowing the cutoff derivative to be absorbed. On the first wall the second velocity vanishes but its disk derivative keeps bulk $1+(w-1)S_{22}$ up to exponential errors. The determinant at second velocity $s\in[0,w]$ with this fixed bulk is minimized at $w$, with minimum zero. The first transition changes the field by exponentially little. At disk contact the limiting determinant is also zero, with no derivative loss. At the opposite wall the reference comparison has strict slack. The compact radial transition preserves a positive lower bound. These comparisons supply the assumed uniform error, in fact integrable, and give $v=Cz$. The exact bracket and determinant checks are included in the isolated replay.

Thus the stable axis bound is attained under the stated hypotheses. Neither (1) nor (2) asserts optimality for genus-three class counts. ∎
