# Why a missing realization rules out that sign and type

This is a finite exhaustion argument for $p=5,7$. It concerns existence in a specified isogeny class over the specified field. The tables in [the report](README.md) use the [signed transcript](signs.csv). [pcc:unverified]

## 1. No target is omitted

The characteristic polynomial of a threefold has the reciprocal form in the report. Each root has magnitude $\sqrt p$. Expanding gives $|a|\le6\sqrt p$, $|b|\le15p$ and $|c|\le20p^{3/2}$. Each order is at least $(\sqrt p-1)^6>2$ for these primes, so primality forces odd orders and hence odd $c$. The two signs are distinct. With $F(1)$ prime, every proper monic integral factor would have magnitude at one at least $(\sqrt p-1)^{\deg}>1$. Thus $F$ is irreducible and has no repeated or real endpoint roots. Conversely the three roots of
$$
 h(X)=X^3+aX^2+(b-3p)X+c-2pa
$$
strictly in $(-2\sqrt p,2\sqrt p)$ give a Weil polynomial by $F(T)=T^3h(T+p/T)$. The coefficient condition $p\nmid c$ gives ordinary slopes, and the Honda–Tate invariants vanish so the simple class has dimension three. We use the [L12 absolute simplicity criterion](https://github.com/isogeny-labs/crypto/blob/072e9d10d458792637fb07092e8e2055856492d3/research/quartic_parity_20261211/SIMPLE.md). A power losing degree generates an imaginary quadratic subfield, and the relative norm argument reduces the possible losses to cubing or taking seventh powers. This applies even at trace zero.

[targets.rs](targets.rs) scans every canonical triple in the box. [roots.rs](roots.rs) compares strict discriminant and endpoint limits with Sturm sign intervals and direct Sturm variations at every candidate. See the [root derivation](https://github.com/isogeny-labs/crypto/blob/a6d498f7837e1e649930b151bd6eebdc625fee60/research/quartic_weil_body_20261211/CHECKS.md#two-root-calculations). [powers.rs](powers.rs) compares exact power sums with the two explicit exceptional families. There is one two-prime ordinary orbit removed for degree loss at 5 and none at 7. No target is discarded because of an implausible point count.

For any curve the three required counts are
$$
 N_1=p+1+a,\quad N_2=p^2+1+2b-a^2,\quad
 N_3=p^3+1+a^3-3ab+3c .
$$
These Newton identities are triangular and invertible over the integers on actual curve data. The program asserts uniqueness of the three-count key. Matching it identifies the entire signed polynomial, even for trace zero. Any negative entry rules out a curve of either type. Every nonnegative triple is indexed, and the code checks the prefix table capacities. Prefix rejection never removes an exact match.

## 2. Complete plane search using an external point

A nonzero homogeneous quartic cannot vanish at every rational point of the plane for $p>4$. Dehomogenize on $z=1$ and interpolate in each variable, of degree less than $p$. A rational point **off** the curve therefore exists even for a curve with no rational points. Send this external point to $[0:1:0]$ and divide the equation by its nonzero $y^4$ coefficient. A translation of $y$ by a linear form in $x,z$ eliminates the cubic term in $y$ since 4 is invertible. This gives
$$
 y^4+y^2 Q_2(x,z)+y C_3(x,z)+D_4(x,z)=0 .
$$
A linear change of $x,z$ diagonalizes $Q_2$. For a fixed nonsquare $e$, the representatives are
$$
 0,\quad x^2,\quad ex^2,\quad x^2+z^2,\quad x^2+ez^2 .
$$
For rank two a diagonal form $u x^2+v z^2$ represents one since the sets $u x^2$ and $1-v z^2$ each have $(p+1)/2$ elements. Take an orthogonal complement and scale the second coordinate. Rank one has the two square classes. The lower binary forms remain unrestricted.

[plane.rs](plane.rs) scans all $5p^9$ instances, including singular ones. At 5 this covers all signs in the frozen search. At 7 the frozen external pass can stop counting a candidate on the first rational point because it handles only zero-point targets. The supplementary pass disables this shortcut and tests all signs in both fields. At $N_1=0$ the plane successes are 116− and 117− at 5 and 183− at 7. The remaining such targets were all covered, including the ones admitting only hyperelliptic models.

## 3. Independent covering by a marked point and tangent

If $N_1>0$, choose a rational point and send it to $[0:1:0]$ with tangent $z=0$. The tangent coefficient is nonzero by smoothness. Scale to $y^3 z$ and replace $y$ by $y+s x+t z$ to remove the $xzy^2,z^2y^2$ terms using the invertibility of 3. The form becomes
$$
 y^3z+A x^2y^2+y C_3(x,z)+D_4(x,z)=0 .
$$
Its restriction to the tangent determines the three cases. All changes below are over the field and fix the marked point and tangent.

* **Contact 2.** For $A\ne0$ scale $z$ by $A$ and divide the equation by $A$ so that $A=1$. Replace $x$ by $x+kz$ and $y$ by $y-(2kx+k^2z)/3$. The quadratic coefficient in $y$ remains $x^2$. At $z=0$ the $x^3 y$ coefficient changes by $-4k/3$. Kill it uniquely. Three cubic and five quartic coefficients remain free.
* **Contact 3.** For $A=0$ and nonzero $x^3y$ coefficient, scale $z$ by that coefficient and divide through to set it to one. Translate $x$ by $kz$ to zero the $x^2zy$ coefficient using 3. There are two free cubic and five free quartic coefficients.
* **Contact 4.** With both preceding coefficients zero, the $x^4$ coefficient must be nonzero or the tangent line is a component. A smooth plane quartic is geometrically integral by Bézout. Scale $z$ and divide through to make this coefficient one. Translate $x$ by $kz$ to zero $x^3 z$ using 4. Three cubic and three quartic coefficients remain free.

Thus $p^8+p^7+p^6$ marked forms suffice. No ordinary tangent or nonflex rational point is assumed. The marked and complete external results agree for every positive first count. The two searches cover the same isogeny-class question using different coefficient grids. They need not produce the same equation.

## 4. Counting and smoothness of plane models

For each direction $[x:z]=[u:1]$ or $[1:0]$, vary $y$ over the extension field. There is one more projective point $[0:1:0]$, included exactly for the marked models. The primary program tabulates the number of roots in $y$ given the direction and values of $C_3,D_4$. Each Frobenius orbit of directions has a common count, so one evaluation with its exact orbit weight suffices. The zero polynomial at a direction contributes the whole field. The second verifier enumerates every projective point directly on three charts using homogeneous terms.

For a homogeneous quartic $G$, Euler's identity $4G=xG_x+yG_y+zG_z$ shows that geometric smoothness is equivalent to no common projective zero of the three partial cubics over the algebraic closure. In that case the cubics form a homogeneous system of parameters in a polynomial ring in three variables. It is Cohen–Macaulay, so this is a regular sequence and the quotient has Hilbert series $(1+t+t^2)^3$. Its degree-seven part is zero. Conversely a common projective zero prevents spanning all degree-seven forms by evaluation. Rank is unchanged by scalar extension. Thus [smooth.rs](smooth.rs) tests whether the three partials times degree-four monomials span the 36 septics in the monomial basis. [verify.rs](verify.rs) reconstructs the matrix with different indexing in degree eight and checks rank 45 for each reported witness. A control $(x^2+2y^2)^2+z^4$ has only nonrational singularities at these fields, and is rejected.

## 5. Complete hyperelliptic search and a second coverage proof

Over these odd finite fields, the quotient by the intrinsic hyperelliptic involution is a genus-zero curve with a rational point, hence a projective line. The double cover has eight distinct geometric branch points. In a rational coordinate, infinity is branched or unbranched. A squarefree affine equation is $y^2=d f(x)$ with $f$ monic of degree seven or eight respectively. Indeed the finite places of odd valuation specify $f$, and after removing it the remaining divisor is twice a degree-zero divisor on a projective line. Such a divisor is principal, leaving just a constant modulo squares. Thus both constant square classes suffice.

[hyper.rs](hyper.rs) scans $p^7+p^8$ monic polynomials and tests squarefreeness by the derivative gcd. Infinity contributes one point in degree seven, two for monic degree eight. Multiplying by a nonsquare replaces $N_j$ by $2(p^j+1)-N_j$ at odd $j$ and fixes it at even $j$. Since every target has its opposite in the table, a smooth curve matching on its twist always has a matching monic sign. The stored opposite equation uses the explicit nonsquare. In degree seven the code can reject a root in extensions of degree one or two. The only compatible branch type with a rational branch is $1+7$, and infinity already accounts for the rational branch. The degree-eight search allows a finite rational branch.

As a separate exhaustive check, [the branch classification](https://github.com/isogeny-labs/crypto/blob/072e9d10d458792637fb07092e8e2055856492d3/research/quartic_parity_20261211/GEOMETRY.md) leaves only $1+7$ or $3+5$. For the first, send the unique rational branch to infinity and use all irreducible septics. For the second, fix a single irreducible cubic and range over all irreducible quintics. To justify this normalization, match the two ordered triples of conjugate roots in Frobenius order. The unique projectivity matching three distinct points is fixed by Frobenius and therefore rational. No quintic root can map to infinity under this change. Again include both twists.

The verifier tests irreducibility for degree seven by absence of roots in extensions of degrees one through three and for degree five by degrees one and two. Those tests exclude every possible nontrivial factorization. It checks the numbers against $(p^d-p)/d$ for each prime degree $d$, and reproduces exactly the hyperelliptic sign set. Each reported equation also passes a separate full Sylvester rank test, including when the derivative has lower degree in characteristic seven.

## 6. Meaning of exhaustion

A search may skip a smoothness test only once a witness of the same type and sign has already been found in that search, or when a necessary count or branch condition fails. It never concludes absence from a sample. The program compares membership flags across entire families and retains one equation per realized type and sign. All changes of coordinates, scalar multiples, repeated marks and isomorphic models are harmless because the key is the signed polynomial. The search does not enumerate distinct polarizations or isomorphism classes. A genus-three smooth curve is hyperelliptic or has a canonical smooth plane-quartic model over the field, so absence in both columns excludes a curve Jacobian for that sign over that field.
