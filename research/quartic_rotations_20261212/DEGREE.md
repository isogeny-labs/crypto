# An explicit incidence bound from the ambient norm

Let $p\ge5$ be prime and $\ell<p$ an odd prime. Put $d_\ell=\ell(1+\ell+\cdots+\ell^5)$. The number of ground-field genus-three hyperelliptic curve classes whose canonically polarized Jacobian has **any geometric** neighbor of [the indicated type](ROTATIONS.md) in $Z$ is at most
$$
 \boxed{\frac{54\cdot 8!\, d_\ell\,p^8}{(p-1)p(p^2-1)}} .
$$
In particular it is $O(\ell^6 p^4)$ with an absolute constant. The bound may be vacuous at small primes. The proof uses standard general theorems on abelian schemes and Siegel compactifications, listed below. No bound on a generator degree of a Satake embedding is needed. [pcc:unverified]

## 1. Weight in the rational Picard group

Work over the algebraic closure. Denote by $\lambda$ the determinant of the rank-three Hodge bundle $\mathbb E$ on $\mathcal A_3$. On the [even cover](THETA.md) of degree 36 let $\pi$ be the universal abelian scheme and $L$ the symmetric rigidified theta line. The evaluation at zero is a section of $(\pi_*L)^{-1}$. Its norm along the cover is a section $e$ of a line $M$ downstairs whose vanishing set is exactly $Z$.

We compute $[M]=18[\lambda]$ in the rational Picard group. The computation can be made after adding full symplectic level four, on smooth schemes. A finite étale pullback detects rational line classes by the norm, even when the covering degree is divisible by the characteristic. Put $x=c_1(L)$. Since $[2]^*L=L^4$ by symmetry and rigidification, and $[2]$ has degree $2^6$, pushing forward $[2]^*x^4$ shows
$$
 (2^8-2^6)\pi_*(x^4)=0 .
$$
Here pushforward is in Chow theory with rational coefficients. Also $\pi_*(x^3)/6=1$ by principal polarization, and positive higher direct images vanish. Relative Grothendieck–Riemann–Roch with $T_\pi=\pi^*\mathbb E^\vee$ gives
$$
 c_1(\pi_* L)=\pi_*(x^4)/24-c_1(\mathbb E)/2=-c_1(\lambda)/2 .
$$
On a smooth scheme the divisor class calculation gives the rational Picard identity. Norming the evaluation line gives the asserted weight $36/2$.

Choose any positive $r$ killing the torsion difference, so $e^r$ gives a section of $\lambda^{18r}$. Only existence is needed. On the correspondence, the universal isogeny induces an isomorphism $t^*\lambda\simeq s^*\lambda$ since its degree is prime to $p$. Transport $t^*(e^r)$ and take the norm along $s$. The result is a regular **ambient** section
$$
 f\in H^0(\mathcal A_3,\lambda^{18r d_\ell}).
$$
By [irreducibility and noncontainment](ROTATIONS.md), the closed subset of $s^{-1}(Z)$ mapping into $Z$ is proper and its image under the finite map has smaller dimension than $Z$. Thus $f$ is nonzero generically on $Z$. It vanishes on every source under consideration. Locally in the étale topology it is an $r$th power up to a unit in a line frame, since every factor is. This applies even where several target evaluations vanish. Taking the norm on the ambient stack first avoids needing an extension theorem for a growing family of isogenies at the boundary.

## 2. Pullback to squarefree binary octics

Write $k=18r d_\ell$ for the weight. On the smooth octic locus of affine nine-space, use $y^2=F(x,1)$ with $F$ homogeneous of degree eight. The frame
$$
 \omega_F=(dx/y)\wedge (x\,dx/y)\wedge (x^2\,dx/y)
$$
denotes the determinant in the space of differentials. It is global, including octics with a simple root at infinity, by the two charts of the double cover. Write the pullback as $P(F)\omega_F^k$. It is nonzero generically since the smooth branch description dominates $Z$. Scaling $F$ by $u^2$ and $y$ by $u$ pulls the new frame back to $u^{-3}\omega_F$. Consequently $P(u^2 F)=u^{3k}P(F)$.

**Absence of poles.** We use the following standard forms of the compactification theorems for Siegel moduli. At full symplectic level $n\ge3$ invertible on the base, there is a proper toroidal compactification with semiabelian extension of the universal family and canonical extension of its Hodge bundle. A positive power of its determinant comes from the minimal compactification. The latter has boundary strata of genus at most two here, hence boundary codimension at least three in each genus-three fiber. See Faltings–Chai, *Degeneration of Abelian Varieties*, Chapters I and IV–V, on extension of semiabelian homomorphisms, toroidal and minimal compactifications, and the algebraic Koecher principle. We use level four over the algebraically closed field, with a compatible primitive fourth root. This is prime to every characteristic under consideration.

For clarity one can apply the extension argument to a positive power of $f$ on this level. Choose a smooth toroidal compactification and work on a geometric fiber component. Take the reduced closure of its interior image in the minimal compactification and normalize. The proper map from the smooth component factors through this normalization by dominance and normality. Normalization is finite, is an isomorphism on the smooth interior, and preserves the codimension bound for the complement. A suitable power of the determinant still pulls back from a line bundle there. By normality its sections on the interior extend over this complement. Pulling back gives regularity of that power of $f$ in the canonical Hodge extension. This argument needs no commutation of the space of all modular forms with reduction modulo $p$.

The only possible divisorial pole of $P$ is the discriminant. Its reduced support is irreducible by parametrizing a double linear factor times a sextic. At its generic point there is one ordinary double root with the other roots distinct and finite. Over the corresponding discrete valuation ring the octic family is a stable curve with irreducible one-node special fiber. Its connected relative Picard scheme is semiabelian, and its bundle of invariant differentials is the pushforward of the relative dualizing sheaf by relative duality. The displayed three differentials give a basis there: at the double root they have at most simple poles on the normalization with opposite residues. They are independent by their polynomial numerators, and the arithmetic genus is three. Equivalently the local dualizing generator is $dx/(2y)$ for this plane equation.

After a finite extension of the fraction field choose level four and lift to the proper toroidal compactification over an extended valuation ring. The two semiabelian extensions of the generic Jacobian agree by full faithfulness of restriction for semiabelian schemes over a normal base (or the identity component of the semistable Néron model over a DVR). Thus the regularity just proved is in the same Hodge frame. A pole could not disappear by taking a positive power or a ramified extension, so $P$ has no pole at the original generic discriminant. Normality of affine space now gives a polynomial. By scaling, its homogeneous degree is $3k/2=27 r d_\ell$.

## 3. Remove the unspecified torsion exponent

Every irreducible factor of $P$ meeting the smooth open occurs with multiplicity at least $r$, by the local power property and étale invariance of divisor multiplicities. Discard factors supported on the discriminant and take each remaining factor once. The resulting nonzero polynomial over the algebraic closure has degree at most $27d_\ell$ and vanishes on every eligible smooth octic. This is the step that removes $r$ from the constant, even in positive characteristic.

The elementary polynomial bound gives at most $27d_\ell p^8$ rational octics, since coefficients in an extension do not affect the induction on variables. A rational branch orbit gives at least $(p-1)|\mathrm{PGL}_2(\mathbf F_p)|/8!$ such octics whenever it qualifies. Indeed the stabilizer acts faithfully on eight points, every projective form has $p-1$ representatives, and the condition is geometric. The quotient line splits over the finite field, and for each branch orbit there are at most two constant twists. Dividing yields the stated bound. ∎
