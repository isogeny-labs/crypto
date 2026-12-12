# Primitive symplectic planes and the level on the moving block

Let $\Lambda=\mathbf Z^4$ with its standard unimodular symplectic pairing $\omega$, $\Gamma=\mathrm{Sp}(\Lambda)$ and $G=\mathrm{Sp}_4(\mathbf R)$. We use **ordered** complementary planes. Here is the arithmetic part of the proposed [return bound](INTEGRAL.md). [pcc:unverified]

## Why a single plane determines the splitting

Suppose $\gamma\in\Gamma$ is nonunipotent and $\operatorname{rank}_{\mathbf Q}(\gamma-I)=2$. The multiplicity of one in the reciprocal characteristic polynomial is even, hence exactly two. Its generalized eigenspace is the kernel $W$ itself. The image $U$ of $\gamma-I$ is orthogonal to $W$ for $\omega$ by invariance. The two spaces meet trivially since one is semisimple here. They are complementary symplectic planes. On $W$ the action is identity, while on $U$ it is a determinant-one block $B$ with $\operatorname{tr}B\ne 2$. Conversely any such block acting trivially on $W=U^\perp$ has this rational rank. In particular a negative repeated eigenvalue in $B$ is allowed.

## Integral orbits

Set $L=\Lambda\cap U$ and $L'=\Lambda\cap W$. They are saturated. In positively oriented integral bases the forms have matrices $dJ,d'J$ for positive integers $d,d'$ and the standard alternating two-square matrix $J$. For the symplectic dual $L^\#$ in $U$, the orthogonal projection along $W$ satisfies
$$
 \operatorname{pr}_U\Lambda=L^\#=d^{-1}L.
$$
Indeed every integral functional on $L$ extends to $\Lambda$ by saturation and comes from pairing with a vector of $\Lambda$ by unimodularity. The analogous identity holds on $W$.

Modulo $L\oplus L'$ the lattice is consequently a subgroup of
$(L^\#/L)\oplus((L')^\#/L')$ projecting onto each factor. Each projection is injective too. If one component is integral, subtract that component and use the definition of the other intersection. Thus $d=d'$ and the subgroup is the graph of an isomorphism $\phi$ of the two discriminant groups. Integrality of the pairing says that $\phi$ reverses their pairings modulo one. With both groups written as $(\mathbf Z/d)^2$ this is exactly $\det\phi=-1\bmod d$, since the pairing matrix is $J/d$ modulo one. The full lattice is the inverse image of the graph.

Integral determinant-one changes of basis act transitively on these graphs. Indeed the ratio of two reversing maps has determinant one mod $d$, and reduction from $\mathrm{SL}_2(\mathbf Z)$ is onto. For the latter assertion, over each prime power the first column is unimodular, so a signed swap if needed gives a unit pivot. Elementary shears eliminate the off-diagonal entries. The diagonal $\operatorname{diag}(a,a^{-1})$ is the product of the two signed swaps with upper-right entries $a,-1$, each a product of three shears. Combine elementary operations by Chinese remaindering their parameters, using identity on the other components. This also covers even $d$, with trivial group for $d=1$.

An isometry of the two pairs of summands matching their graphs carries the inverse-image lattices onto one another, hence gives an element of $\Gamma$. Every $d$ occurs, for example on the saturated span of $e_1,d f_1+e_2$ in a symplectic basis. There is precisely one orbit for each $d$. Its stabilizer in $\Gamma$ is the subgroup of the two integral $\mathrm{SL}_2$ factors preserving the graph. Its index in their product is the orbit size
$$
 |\mathrm{SL}_2(\mathbf Z/d)|=d^3\prod_{q\mid d}(1-q^{-2})\le d^3 .
$$
This follows by counting primitive first columns and the $d$ possible second columns of determinant one. No swap of planes is included.

## The product level

For $\gamma=B\oplus I$, principal congruence at level $c$ means $(\gamma-I)\Lambda\subset c\Lambda$. The image is in $U$ and $c\Lambda\cap U=cL$. The projection identity therefore gives the equivalence
$$
 (B-I)d^{-1}L\subset cL
 \quad\Longleftrightarrow\quad
 B\equiv I\pmod {cd}
$$
in a basis of $L$. The right side also ensures integrality of the ambient symplectic map, which is then unimodular. The product is required even when $c,d$ share primes.

Write $m=cd$. For determinant one, $\det(B-I)=2-\operatorname{tr}B$ is a **nonzero** multiple of $m^2$. Thus if $g^{-1}\gamma g$ has operator norm at most $E\ge1$, then $m^2\le|\operatorname{tr}\gamma-4|\ll E$. In particular only $d\ll\sqrt E/c$ can occur. ∎
