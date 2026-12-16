# The two-form stress and its sharp constant at one slope

Use the metric and unitary exterior differential $D$ of [#7976](https://github.com/isogeny-labs/crypto/blob/3a7bc8bdd821d6f40e7da61822ad445d37a32fc9/research/quartic_flux_20261212/FLUX.md) on $\mathrm{Sp}_4(\mathbf R)/U(2)$. The calculation below is for a proposed harmonic estimate. [pcc:unverified]

## Differential identity

Start with a square-integrable flat harmonic two-form on a sheet quotient. As in [#7961](https://github.com/isogeny-labs/crypto/blob/ff4e4027fc29a687998943ec7eab71839613d490/research/quartic_angular_20261212/HARMONIC.md), its two unitary type derivatives and both adjoints vanish. This uses the splitting into unitary Laplacian and nonnegative algebraic term, then the Kähler identities for unitary curvature of type $(1,1)$. Apply the quadratic identities to distance cutoffs with gradients tending uniformly to zero on the complete quotient before lifting. The four equations pass to each type by bidegree. The commutators of $\Lambda$ with both derivatives are multiples of the opposite adjoints, so $\Lambda\alpha^{1,1}$ is unitary parallel. Split off $(\Lambda\alpha^{1,1})\omega/3$, which is itself parallel. Each of the four resulting pieces $\beta$ satisfies $D\beta=D^*\beta=0$.

For each piece separately put
$$
 S_{ij}=|\beta|^2 g_{ij}-2\operatorname{Re}\langle\iota_i\beta,\iota_j\beta\rangle.
$$
Then $\operatorname{div}S=0$. In a normal orthonormal frame the derivative hitting the first contracted factor sums to zero by coclosure. In the other factor use
$\nabla_i\beta_{jk}-\nabla_k\beta_{ji}=\nabla_j\beta_{ik}$
by closure, and antisymmetrize against $\beta_{ik}$. The result cancels $\partial_j|\beta|^2$ by metric compatibility, including the factor two for two-forms. Thus
$$
 \operatorname{div}(S(V,\cdot)^\sharp)=S:\nabla V.
$$
This uses only first derivatives. We will sum the four integrals, without assuming that the stress of the sum splits.

## Pointwise models

Choose an orthonormal coefficient basis. For a single scalar component normalized to norm one, write the real tensor as the realification of a Hermitian matrix on the complex three-space. For the middle type split real and imaginary parts first, with their own normalizations.

* A real primitive middle form is represented by a trace-free Hermitian $A$ with $\operatorname{tr}A^2=1$. Indeed in a diagonal frame its coefficients on the oriented plane forms are the eigenvalues. Contraction gives $S=I-2A^2$.
* A pure $(2,0)$ form is decomposable. In a unitary coframe its two factors can be taken on the first two lines. For a real unit vector on either line contraction has squared norm $1/2$, with real cross pairings zero. Thus $S$ is projection onto the remaining complex line. Conjugation gives the other pure type.
* For the trace form $\omega/\sqrt3$, $S=I/3$.

All have complex trace one and operator norm at most one. For a radial pair $g,V$, put $T_0=(gV^*+Vg^*)/2$, so $S(g,V)=\operatorname{tr}(ST_0)$.

## Positive bulk at infinity

Write $X\ge Y\ge0$ for disk distances, $r=|(X,Y)|$. Use the two radial vectors as the first two complex axes. On any closed angular subinterval of $0<Y/X<1$, take constant radial components $V_*=(1,u)$ with $0<u\le1$. By the [root calculation](FIELD.md),
$$
 S:\nabla V_* = S_{11}+u S_{22}+S_{33}+O(e^{-cr})
 = B_*+O(e^{-cr}),\qquad B_*=1-(1-u)S_{22}\ge u.
$$
Here $c>0$ depends on the subinterval. For the primitive component $B_*=u+2(1-u)(A^2)_{22}$.

For $g=(x,y)$, the desired limiting inequality $S(g,V_*)\le C B_*$ is $\operatorname{tr}(ST)\le C$ where $T=T_0+C(1-u)E_{22}$ has third row and column zero and block
$$
 T_2=\begin{pmatrix} x&(xu+y)/2\\(xu+y)/2&yu+C(1-u)\end{pmatrix}.
$$
Write $q=x+u(y-C)$ and $z=\operatorname{tr}T=C+q$. The primitive test asks for $2\operatorname{tr}(A^2T)\ge q$. For fixed eigenvalues of $A$, the squared moduli of the unitary change of basis form a doubly stochastic matrix. Minimization therefore reduces to permutations, achieved in an eigenframe of $T$. Varying the trace-free unit triple gives the compression $K$ of the diagonal eigenvalue matrix of $T$ to $(1,1,1)^\perp$. Its trace is $2z/3$ and its determinant is $\det(T_2)/3$ by the three squared minors. Thus $2K-qI$ is positive semidefinite exactly when $q\le2C$ and
$$
 \mathcal D=3\det(2K-qI)=3q^2-4zq+4\det(T_2)
 =4u(C-x)(C-y)-(xu+y)^2-q^2\ge0 .
$$
In our applications $0\le y\le x<C$, so the trace test is automatic. Also $4\det(CI-T_2)=\mathcal D+q^2$, hence $T\le CI$ and both pure and parallel trace tests follow.

## Optimizing the velocity

As a polynomial in $u$ the determinant condition is
$$
 \mathcal D=-x^2-y^2+[4C(C-y)-2Cx]u-[x^2+(C-y)^2]u^2.
$$
At $P=(2,1)$ the maximum over the real line occurs at $u=2C(C-2)/(4+(C-1)^2)$. With $w=C(C-2)$ the maximum equals $(4w^2-5w-25)/(w+5)$. Taking the positive root in $w$ gives
$$
 C=1+\sqrt{(13+5\sqrt{17})/8},\qquad
 u=(\sqrt{17}-1)/4.
$$
The maximum is negative for $3\le C$ below this value. Positivity of $B_*$ excludes smaller constants as well for this family. This is optimality only at $P$ for constant velocities $(1,u)$ with $0<u\le1$. It says nothing about global extremizers or other energies.

For either $g=(11/5,0)$ or $(151/100,151/100)$ there is strict slack. With $3.049863<C<3.049864$ and $0.780776<u<0.780777$, bounding the positive product from below and each absolute value from above gives $\mathcal D>0.07$ at both. These rational enclosures follow by squaring or the displayed polynomial. The margins are uniform over normalized components by compactness. ∎
