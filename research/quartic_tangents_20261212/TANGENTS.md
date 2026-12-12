# One weighted velocity for every stress

## Hypotheses and conclusion

Work on $\mathrm{Sp}_4(\mathbf R)/U(2)$ with the disk metric and [primitive stresses of #7993](https://github.com/isogeny-labs/crypto/blob/dd63ce69bcdc022835e572c19729417c69846596/research/quartic_contact_20261212/LIMIT.md). Let $F$ be distance from the origin for a group-invariant metric comparable above and below to the Riemannian distance. We use the same letter on the signed flat $H=(X,Y)$ and put $r=|H|$. Outside a compact set let a smooth field $V$ satisfy almost everywhere, for every normalized primitive stress,
$$
 B_S=S:\nabla V\ge m>0,\qquad S(\nabla F,V)\le(C+\epsilon(r))B_S,\qquad C>0,
$$
where $0\le\epsilon(r)\to0$ uniformly at infinity. Assume either bounded speed or a uniform upper bound on all $B_S$. The tests are on all realifications of $S=I-2A^2$ with $A$ Hermitian, $\operatorname{tr} A=0$ and $\operatorname{tr} A^2=1$ in a unitary frame. There is no assumption of radial symmetry on $V$.

We propose the following limiting statement. The functions $F(RH)/R$ converge locally uniformly to a Weyl-invariant norm $f$. At each differentiability point $X>Y>0$ of $f$, write $g=\nabla f$. There is **one pair** $a_0,b_0>0$ and a common comparison
$$
 g\cdot J_S(a_0,b_0)\ \le\ C\,L_S(a_0,b_0)
 \quad\text{for all }S,\qquad
 J_S=\begin{pmatrix}S_{11}&\Re S_{12}\\ \Re S_{12}&S_{22}\end{pmatrix}
 \binom{a_0}{b_0},\qquad L_S=(1-S_{22})a_0+S_{22}b_0 .
 \tag{1}
$$
[FEASIBLE.md](FEASIBLE.md) gives an exact scalar criterion for the existence of such a pair, also allowing the choice with strictly positive limiting bulk. This is a local condition, with the pair allowed to depend on the gradient. [pcc:unverified]

## Stable distance

Flat translations are group isometries. Thus $F$ on the flat is even and subadditive and $|F(H)-F(K)|\le F(H-K)\le M|H-K|$. Compact isotropy gives the Weyl symmetries. For fixed $H$ divide $R$ into integer multiples of any $t>0$ and a remainder less than $t$. Subadditivity and the linear upper bound give
$$
 f(H)=\lim_{R\to\infty}F(RH)/R=\inf_{t>0} F(tH)/t .
$$
In particular $F\ge f$. The common Lipschitz constant gives uniform convergence on each compact set by a finite net. Subadditivity and the lower bound pass to the limit, and rescaling gives homogeneity. This proves the norm assertion independently of the field.

## Field reduction

As in [#7993](https://github.com/isogeny-labs/crypto/blob/dd63ce69bcdc022835e572c19729417c69846596/research/quartic_contact_20261212/LIMIT.md), average $V$ over compact isotropy including conjugation, which preserves the primitive family and the radial distance. The inequalities are linear in the field for fixed stress and use a common error. Fubini, followed by continuity from a countable dense set of tests in local frames, justifies the average. At a regular real diagonal point the sign stabilizer kills off-diagonal directions and conjugation kills imaginary diagonal directions. The averaged field is a radial pair $U=(a,b)$. The inequalities hold for almost all regular flat points by polar disintegration.

Use the radial frame, with the first two complex lines the two disks. For a fixed matrix $S$ in this frame the flat part of the contraction is $\operatorname{div}J_S(U)$, with ordinary flat divergence. The four orbit derivatives are diagonal in root directions by the [polar computation](https://github.com/isogeny-labs/crypto/blob/30614b62f84006168ec268248b59fb2528650dcb/research/quartic_stress_20261212/FIELD.md). The two cross directions are complex partners. Thus
$$
 B_S=\operatorname{div}J_S(U)+S_{11}a\coth X+S_{22}b\coth Y+S_{33}D,
\quad
 D=\frac{a+b}2\coth\frac{X+Y}2+\frac{a-b}2\coth\frac{X-Y}2 .
$$
The imaginary part of the Hermitian block makes no contribution to the flat block. The boundary term is $\nabla F\cdot J_S(U)$. We use the flat formula in a differential inequality, without asserting that the stress field obtained by fixing the matrix in this frame is divergence free on the symmetric space.

Each complex line projection is a primitive test by choosing eigenvalues $0,\pm1/\sqrt2$ for $A$. In particular
$$
 a_X+a\coth X\ge m,\qquad b_Y+b\coth Y\ge m,\qquad D\ge m.
$$
The bulk inequalities extend by continuity in the regular chamber. If the speed bound is unavailable, integrate the corresponding upper and lower bounds on $(b\sinh Y)_Y$ from zero at fixed large $X$. This bounds $b$. For $X-Y\ge1$ the coefficients of $D$ are bounded with coefficient of $a$ at least one, so the bounds on $D$ bound $a$ as well.

Set $d=\min(Y,X-Y)$. At large $d$, integrating the second inequality gives $b\ge m\tanh(Y/2)$. The cross formula gives $D=a+O(e^{-d})$, so $a\ge m-O(e^{-d})$. Uniformly in the stress,
$$
 m/2\le a,b\le M_1,\qquad B_S=\operatorname{div}J_S(U)+L_S(U)+O(e^{-d}).
 \tag{2}
$$
Here we used the complex trace one of each stress. No derivative bound on the oscillatory part of $U$ is needed.

## Tangent estimate with a relative boundary error

Consider a flat square of half-side $2L$ where $d\ge d_0$ is large. Suppose $F=\ell+\psi$ there with affine $\ell$ of gradient $g$ and $\operatorname{osc}\psi=E$. Use the constant $C'=C+\sup_{\rm square}\epsilon$. Positivity of $B_S$ permits this replacement. Put $P=\exp(-\psi/C')$. From the sign of its derivative we obtain
$$
 P(g\cdot J_S-C'L_S)\le C'\operatorname{div}(P J_S)+O(Pe^{-d_0}).
 \tag{3}
$$
In fact the two derivative terms on the right before combining are $C'P\operatorname{div}J_S-P\nabla\psi\cdot J_S$. This is where possible correlations are retained. Separately taking weak limits of $U$ and $\nabla F$ need not preserve the original inequality.

For concentric squares of half-side $s$ write $M(s)$ for the integral of $P$. It is positive and absolutely continuous, and $M'(s)$ is the boundary integral for almost every $s$ by flat coarea. We have
$$
 \log M(2L)-\log M(L)\le\log 4+E/C'.
$$
Choose one $s\in[L,2L]$ where $M'(s)/M(s)\le 2(\log 4+E/C')/L$ and the boundary formula holds. The divergence theorem for locally Lipschitz fluxes applies. Integrate (3), divide by $M(s)$ and use $|J_S|\ll1$. The **same** average $\bar U=\int P U/M(s)$ over that square satisfies
$$
 g\cdot J_S(\bar U)-C L_S(\bar U)
 \ll \sup_{\rm square}\epsilon +e^{-d_0}+(1+E)/L \quad\text{for every }S. \tag{4}
$$
Neither the weight, radius nor implicit constant depends on the test. The factor is relative to the weighted mass, even for arbitrarily large sublinear oscillation. This selection avoids any derivative of a cutoff across a high-weight edge.

## Passing to tangents and varying the data

At a regular differentiability point $H_0$ choose a compact neighborhood strictly inside the chamber. For any locally uniform convergence $F_i(R_iH)/R_i\to f(H)$ there with $R_i\to\infty$, let $e_i$ bound its uniform error. Take $\rho_i=\max(\sqrt{e_i},R_i^{-1/2})$, $L_i=R_i\rho_i$ and center at $R_iH_0$. The oscillation about the scaled tangent plane is at most
$$
 2R_i e_i+O(L_i\,\omega(3\rho_i)),
$$
where $\omega(t)\to0$ bounds the differentiability remainder divided by displacement at scale $t$. The right side is $o(L_i)$ and $d_0\gg R_i$. The averages in (4) lie in a fixed positive compact rectangle. A single convergent subsequence proves (1) for all tests. For one fixed distance the stable distance argument gives the required convergence at all scales.

For a sequence of metrics and fields assume uniform comparison constants, a common exterior threshold, common positive lower bulk and uniform speed or upper bulk, with $C_i\to C>0$ and errors tending to zero uniformly at infinity. Then (4) has additional error $O(|C_i-C|)$ and otherwise uniform constants. Compactness gives subsequential locally uniform limits even without a prescribed rate. Every such limit obeys (1) at its interior differentiability points. A changing-scale limit may fail homogeneity. For example $d_i=d_0+\min(d_0,R_i)$ for Riemannian distance $d_0$ is an invariant metric. Its profile at $R_i$ is $|H|+\min(|H|,1)$, whereas each individual stable norm is $|H|$. This example concerns metric compactness alone. Use convergence to a norm or an additional scale argument before applying the stable norm conclusions to a changing family. ∎
