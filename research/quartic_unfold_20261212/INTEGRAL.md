# Direct integration for nonunipotent rank two

Take $G,\Gamma$ as in [LATTICE.md](LATTICE.md). Use [#7983's distance](https://github.com/isogeny-labs/crypto/blob/8454e154b4802ee05c5fe3d9c1e4549f131ee6a0/research/quartic_axis_20261212/GEOMETRY.md) $F$ and its fixed truncated charts, with both simple logs $O(l)$ for $l=\log Y$ at sieve scale $Y$. Put $T\asymp l$ and $E=\exp(2T/5)$. Write $\ll_*$ to allow fixed powers of $l$ with effective constants. Our proposed estimate for every positive integer $c$ is
$$
 \boxed{\displaystyle
 \int_{\rm charts}\ \sum_{\substack{\gamma\in\Gamma(c)\ {\rm nonunipotent}\\
       \operatorname{rank}(\gamma-I)=2}}
 \mathbf1_{\{F(gK,\gamma gK)\le 2T\}}\,dg
 \ll_* E^{7/2}c^{-4}.} \tag{1}
$$
Rank here is rational. We use only $\|g^{-1}\gamma g\|\le E$, from the first disk coefficient $5/2$. [pcc:unverified]

## Unfolding and normalization

The chart family has bounded multiplicity on the integral quotient. Its shortest vector in $g^{-1}\Lambda$ is at least $e^{-R}$ for a fixed $R=O(l)$, by [the chart bounds](https://github.com/isogeny-labs/crypto/blob/12518584035422c982cd13371a59e8ba2e3a9382/research/quartic_siegel_20261212/RETURNS.md). The sum is invariant under integral change of representative since the level is principal. Enlarge to this shortest-vector truncation on $\Gamma\backslash G$, including the compact factor of mass one.

For each divisor $d$ choose one standard moving plane $U$ and let $S=\mathrm{Sp}(U)\times\mathrm{Sp}(U^\perp)$, $\Gamma_U=\Gamma\cap S$. Unfold the positive sum over $\Gamma_U\backslash\Gamma$ to $\Gamma_U\backslash G$, with the shortest-vector indicator pulled back. The [orbit calculation](LATTICE.md) leaves a sum over $B\in\mathrm{SL}_2(\mathbf Z)$ in the basis of $L=\Lambda\cap U$, with $\operatorname{tr}B\ne2$ and $B\equiv I\bmod m$, $m=cd$. Each matrix determines its moving plane uniquely. We count every block in this sum, without quotienting it by conjugacy.

Disintegrate Haar measure over $S\backslash G$ and $\Gamma_U\backslash S$ by the quotient integral formula for unimodular groups. Normalize $S$ by the product of the same two $\mathrm{SL}_2(\mathbf R)$ Haar measures in symplectic frames. Under conjugacy taking one ordered symplectic decomposition to another these normalizations agree. Hence the outer measure on planes $V=g^{-1}U$ is the same for all $d$. In particular no factor of $d$ comes from real disintegration. Only the integral subgroup index and the lattice scales below depend on $d$.

## Plane volume and distortion

Use coordinates ordered $e_1,f_1,e_2,f_2$, and represent $V$ by the unique bivector of a basis with pairing one. Write its six minors in lexicographic order as $a,b,c_0,d_0,e,f$. They satisfy
$$
 a+f=1,\qquad af-be+c_0d_0=0.
$$
Conversely these equations describe the planes because the second is decomposability. Define
$$
 P=(b-e,c_0+d_0),\qquad N=(a-f,b+e,c_0-d_0).
$$
These are affine coordinates on the first hyperplane. Then
$$
 |N|^2-|P|^2=1,\qquad H^2=a^2+b^2+c_0^2+d_0^2+e^2+f^2=1+|P|^2.
$$
Here $H$ is the Euclidean area of a pairing-one basis. The invariant plane measure is proportional to the delta measure of this quadric in $dP\,dN$. Indeed the exterior-square action preserves the pairing functional and wedge square, and has determinant one. Its restriction to the affine hyperplane preserves Lebesgue measure and the defining polynomial. The quadric is smooth and transitive by extension of symplectic bases, so this nonzero invariant measure agrees up to a constant with the quotient measure. The normalization constant is absolute and effective, for example by comparing volume elements in the tangent space at the coordinate plane using the orbit differential. Integrating out the three $N$ coordinates gives a constant times $\sqrt{1+|P|^2}\,dP$. Thus $H\le A$ has volume $O(A^3)$ for $A\ge1$.

The projection onto $V$ along $V^\perp$ for the symplectic pairing, written into an oriented orthonormal frame $u,v$ of $V$, has rows $H\omega(\cdot,v)$ and $H\omega(u,\cdot)$ because $\omega(u,v)=1/H$. These two rows are orthogonal of length $H$ since the ambient symplectic matrix is orthogonal. The product of the projection with its transpose is $H^2I_2$. Consequently
$$
 \|g^{-1}(\gamma-I)g\|=H\,\|B_V-I\|,
$$
where $B_V$ is the moving block in that orthonormal frame. This follows by multiplying the projection on the left by $B_V-I$ and composing with the isometric embedding. In particular $\|B_V-I\|\le M=2E/H$. The determinant condition in [LATTICE.md](LATTICE.md) gives $M\ge m$ whenever there is a contribution. Hence $H\le 2E/m$.

## The two real factors

For fixed $V$, the moving lattice $g^{-1}L$ has Euclidean area $dH$. In the orthonormal frame write a basis matrix as $\sqrt{dH}\,A$ with $A\in\mathrm{SL}_2(\mathbf R)$. Then $B_V=ABA^{-1}$. As $g$ varies in the fiber, $A$ varies by Haar measure, independently of the other factor before quotienting. Indeed write $g=h g_0$, $h\in S$. In the basis of $L$ the action of $h^{-1}$ on this plane ranges over $\mathrm{SL}_2(\mathbf R)$, and $A$ is the corresponding matrix multiplied on the left by the fixed normalized basis matrix for $g_0$. Passing from a pairing-one basis to a basis of pairing $d$ uses a common scalar and a determinant-one basis change, preserving this Haar normalization.

Retain the necessary condition that the shortest nonzero vector in $\sqrt{dH}A\mathbf Z^2$ is at least $e^{-R}$. We may now drop all other shortest-vector constraints. The remaining sum and indicator are invariant under the full product of integral basis changes, since $B\equiv I\bmod m$ and the trace condition are conjugacy invariant. This order of operations matters because the entire glued lattice need not be preserved by that product. Passing from $\Gamma_U$ to this product costs its index at most $d^3$. The fixed-plane integral contributes its finite constant volume. On the moving factor this leaves Haar measure on $\mathrm{SL}_2(\mathbf R)/\mathrm{SL}_2(\mathbf Z)$.

## Reduced two-dimensional integral

Up to a left rotation take
$$
 A=y^{-1/2}\begin{pmatrix}1&x\\0&y\end{pmatrix},
 \quad |x|\le1/2,\quad y\ge\sqrt3/2,
 \qquad d\mu\asymp dx\,dy/y^2
$$
on a covering reduction domain. The first vector gives $y\le dH e^{2R}$. This upper limit has logarithm $O(l)$ on the range above. Write $B-I=\left(\begin{smallmatrix}a&b\\k&j\end{smallmatrix}\right)$ with entries divisible by $m$. After conjugation the four entries are
$$
 a+xk,\qquad (b+x(j-a)-x^2k)/y,\qquad yk,\qquad j-xk .
$$

* For $k\ne0$ there are $O(M/(my))$ choices of $k$ and $O(M/m)$ choices per diagonal entry, using $M\ge m$. The determinant-one equation determines $b$. This integrates to $O((M/m)^3)$.
* For $k=0$ both integral diagonal entries of $B$ must be $-1$, since trace two is excluded. Thus $m\mid 2$ and $|b|\le My$. The count $O(1+My/m)$ integrates to $O_*(M/m)$ using the truncated height. Without the cutoff the term linear in $y$ would give a divergent logarithm.

This proves a bound $\ll_*(M/m)^3$ on the moving integral. Each dyadic range of $H$ costs $O_*(E^3/m^3)$ after multiplying by plane volume. The number of ranges is $O(1+l)$. Summing over the ordered integral orbits gives
$$
 \ll_* \sum_{d\ll\sqrt E/c} d^3\frac{E^3}{(cd)^3}
 \ll_* E^{7/2}/c^4.
$$
This proves (1), including the negative repeated eigenvalue and levels with common factors. ∎
