# Checking the plane integral and the signed pair bound

We use [#7984's plane estimate](https://github.com/isogeny-labs/crypto/blob/9cf21a41ef13eab8c5f184fbccc78a5ed8368993/research/quartic_unfold_20261212/INTEGRAL.md) on the same truncated charts. This audit gives a second coordinate calculation of the density and checks the arithmetic factors. The argument is proposed for review. [pcc:unverified]

## Integral index and level

For a nonunipotent symplectic four-matrix with $\gamma-I$ of rank two, the eigenvalue one has multiplicity two by reciprocity, and the kernel has that dimension. Hence there is no Jordan extension at one. The image and kernel are complementary symplectic planes, since invariance makes them symplectically orthogonal. Keep the image as the distinguished plane.

For its primitive lattice $L$ the ambient unimodular lattice projects onto the full pairing dual by extension of integral functionals from the saturated summand. With positive pairing divisor $d$ this dual is $L/d$. The same is true on the kernel. Modulo the two lattice summands the ambient lattice projects bijectively to each discriminant group. Surjectivity follows from the dual formula, and in the kernel of either projection one subtracts an integral component to recover the other lattice summand. Thus the two divisors agree. In positive bases the graph map has determinant $-1$ modulo $d$ by integrality of the pairing. After fixing one such map the others form a torsor for $\mathrm{SL}_2(\mathbf Z/d)$. The surjectivity argument by elementary shears in [LATTICE.md](https://github.com/isogeny-labs/crypto/blob/9cf21a41ef13eab8c5f184fbccc78a5ed8368993/research/quartic_unfold_20261212/LATTICE.md) applies over composite levels. It gives one integral orbit and stabilizer index $d^3\prod_{p\mid d}(1-p^{-2})$ in the two integral factors, with no interchange.

For the block $B$ on $L$ the level condition is $(B-I)(L/d)\subset cL$. Hence $B\equiv I\bmod cd$, even at common primes. Its nonzero trace difference is divisible by $(cd)^2$. At entry scale $E$ this restricts $d\ll\sqrt E/c$.

## A graph chart for the real measure

Order coordinates by symplectic pairs. On the graph of a real two-square matrix $A$ put $j=1+\det A\ne0$. The columns of $\binom{I}{A}$ have pairing $j$. Normalizing their bivector to pairing one gives first and last minors $a=1/j$ and $1-a$, and the four mixed minors are entries of $Z=A/j$ up to a fixed signed permutation. The Plücker equation is $a(1-a)=\det Z$. In these coordinates the invariant delta measure has density proportional to
$$
 \frac{dZ}{|1-2a|}.
$$
Indeed the exterior-square representation preserves volume, the pairing linear functional and wedge square. On that affine hyperplane the delta measure of wedge square is invariant and agrees up to scale with the quotient measure by transitivity. Differentiating $Z=A/j$ gives a scalar matrix plus a rank-one correction, with Jacobian determinant $(1-\det A)/j^5$. Dividing by $|1-2a|$ gives $dA/|j|^4$. This comparison holds off the measure-zero chart singularities. Equivalently the linear coordinates of [#7984](https://github.com/isogeny-labs/crypto/blob/9cf21a41ef13eab8c5f184fbccc78a5ed8368993/research/quartic_unfold_20261212/INTEGRAL.md) have $|N|^2-|P|^2=1$ with dimensions three and two respectively. Integrating $N$ gives a constant times $\sqrt{1+|P|^2}\,dP$. The squared area of the normalized plane basis is
$$
 H^2=1+|P|^2=\frac{1+\|A\|_{\rm Frob}^2+(\det A)^2}{j^2}.
$$
This gives cumulative volume $O(H^3)$, independently of the integral divisor.

For an oriented orthonormal plane frame $u,v$ the normalized pairing is $1/H$. The two rows of the symplectic projection in this frame are $H\omega(\cdot,v)$ and $H\omega(u,\cdot)$, so their Gram matrix is $H^2I$. Thus the ambient norm of the conjugated difference is exactly $H$ times the norm of the difference restricted to the moving plane.

## Fiber and cusp

The two real factor measures are fixed by symplectic frames. Passing to an integral basis with pairing $d$ conjugates by a scalar times a determinant-one change, preserving the Haar measure. The Euclidean moving basis has area $dH$. After dropping the fixed-lattice and gluing restrictions on the shortest vector, retain the moving minimum in the lattice $\sqrt{dH}\,A_0\mathbf Z^2$, $A_0\in\mathrm{SL}_2(\mathbf R)$. Only then is it legitimate to pass to the two independent integral basis groups at the index above. The other quotient has fixed finite volume.

For $A_0=y^{-1/2}\left(\begin{smallmatrix}1&x\\0&y\end{smallmatrix}\right)$ up to rotation, the measure is proportional to $dx\,dy/y^2$, with $|x|\le1/2$ and $y\ge\sqrt3/2$. The first squared length is $dH/y$, so shortest vector at least $e^{-R}$ forces $y\le dHe^{2R}$. With $M=2E/H$, $m=cd$, the determinant forces $M\ge m$ on the support. For nonzero lower entry the choices for it and the diagonals give $O((M/m)^3/y)$, the fourth entry following by determinant. With zero lower entry both diagonals must be negative one, $m\mid2$, and the upper count is $O(1+My/m)$. The height restriction turns the latter integral into $O((M/m)(1+\log(dH)+R))$. Dropping the cutoff would leave a divergent integral. All these logarithms are controlled since $H\le2E/m$.

Thus $H^3$ per dyadic range cancels the $H^{-3}$ from the moving estimate, and the index cancels $d^{-3}$. The sum over $d$ gives $E^{7/2}/c^4$ up to fixed log powers as claimed in #7984.

## Pair signs

The fixed orbit count of a commuting four-space action on the elliptic quotient is the trace on the invariant subspace, hence the average over the elliptic group of the twisted permutation trace. At multiplicity two this is the average of the **squares** of the single-label fixed counts. Independently, if $r$ projected lines are fixed then at most $(2q+1)r^2+6r+2$ ordered orbits can be fixed by [the fiber enumeration](https://github.com/isogeny-labs/crypto/blob/9cf21a41ef13eab8c5f184fbccc78a5ed8368993/research/quartic_unfold_20261212/AVERAGE.md). Both scalar signs act trivially on the quotient since the elliptic minus sign changes all projective representatives at once. Nonscalar actions have $r=O(q^2)$. The bound includes deletions, but a repeated scalar prime still needs both factors. The new calculation uses these inputs unchanged.
