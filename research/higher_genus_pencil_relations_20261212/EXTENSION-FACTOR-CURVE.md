# Exact decomposition degree for quadratic-extension factor curves

Status: research note and finite synthetic controls. [pcc:unverified]

The degree of the descended factor-curve addition map can be computed from the two projection norms. For the quartic family below it is $3^6=729$ on unordered decompositions. This matches the Bézout bound of an explicit six-equation cubic inversion chart. The same degree argument applies to the hyperelliptic factor curves in genera 2–4.

## Orthogonal norm maps and the addition degree

Put $k=\mathbb F_p$, $K=\mathbb F_{p^2}$, and let $\sigma$ generate $\operatorname{Gal}(K/k)$. Let $C/K$ have genus $g$ and a separable degree-$m$ map $f$ to $\mathbb P^1$, with $m$ prime to the characteristic. Assume the geometric fibre product of $f$ and $f^\sigma$ is integral. Its normalization $X$ descends to $k$ by exchanging the two factors with conjugation. Its two geometric projections $\pi_1,\pi_2$ have degree $m$.

On the Jacobians, the identities are

$$
\pi_{i*}\pi_i^*=[m],\qquad
\pi_{2*}\pi_1^*=f^{\sigma *} f_*=0,\qquad
\pi_{1*}\pi_2^*=0.
$$

The off-diagonal identities follow by pulling a divisor through the fibre product and pushing across the other projection. Divisors can be moved away from the branch values to check the correspondence. The final factor is the degree-zero Jacobian of $\mathbb P^1$, which is trivial. These maps descend to $\Phi:J(X)\to A=\operatorname{Res}_{K/k}J(C)$ and $\Psi:A\to J(X)$, with $\Phi\Psi=[m]$. Since $m$ is prime to the characteristic the differential of $\Phi$ is surjective. Composing with the Abel map from $X$ gives a factor curve whose tangent lines span the tangent space of $A$. For $d=2g$, addition from $X^d$ is dominant and generically separable.

The geometric degree of ordered addition is $d!m^d$. Over an algebraic closure, use a symplectic basis of the first étale cohomology of the product Jacobian, normalized by the two principal polarizations. The Abel maps identify these pairings with cup products on the two curves. Pulling further to $X$ multiplies the paired cup products by $m$ and kills mixed pairings, by the same diagonal and off-diagonal norm identities. Pullback under addition sends each degree-one class to its sum over the $d$ factors. In the top-degree cup product, only terms assigning one matching symplectic pair to each factor of $X^d$ contribute. There are $d!$ assignments, each with trace $m^d$. This is the degree because the top form has trace one on $A$. Passing to the symmetric power divides by $d!$, yielding exactly $m^d$ unordered decompositions on a generic geometric fibre.

| Surface over K | $m$ | $d$ | Generic unordered degree |
|---|---:|---:|---:|
| Odd-model hyperelliptic genus 2 | 2 | 4 | 16 |
| Odd-model hyperelliptic genus 3 | 2 | 6 | 64 |
| Odd-model hyperelliptic genus 4 | 2 | 8 | 256 |
| Plane quartic | 3 | 6 | 729 |

The image $\Phi(J(X)(k))$ contains $mA(k)$ and hence the full primary component at every prime not dividing $m$. When $X(k)$ is large enough for its Abel images to generate $J(X)(k)$, differences of rational factor points generate that same image in $A(k)$. The earlier class-character bound supplies one sufficient condition, $\#X(k)>(2g_X-2)\sqrt p$. The resulting cokernel is killed by $m$. [Rational generation criterion](COSET-DESCENT-DENSITY.md#the-class-character-bound)

## Explicit families

For the quartic choose a nonzero trace-zero $u\in K$. Use the affine equation

$$
C_u:\ y^3+y+x^4+x+u=0
$$

and its plane closure. It is smooth if the discriminant $\Delta_u=-4-27(x^4+x+u)^2$ of projection from the unique point $O=[0:1:0]$ is squarefree. The derivative with respect to $Z$ at $O$ is nonzero. Squarefreeness excludes at most six choices of $u$, by evaluating the two discriminant-root values at the three roots of $4x^3+1$. Exclude also $u^2=-4/27$ to make the finite branch sets of $C_u$ and $C_{-u}$ disjoint. Indeed a common finite discriminant root would force $x^4+x=0$ and then that excluded value of $u^2$. For every prime $p\ge11$ at most eight bad values are removed from the $p-1$ nonzero trace-zero choices.

Projection has degree three. The two geometric cubic extensions are nonisomorphic since they have different finite branch sets. A reducible cubic over the other cubic field would have a root there, identifying the two cubic fields. Their fibre product is therefore integral. Its degree over $\mathbb P^1$ is nine. The two sets of eight finite simple branches contribute ramification degree $16\cdot3=48$. At infinity both covers are totally ramified of degree three, so tame inertia acts on the product as three cycles of length three and contributes six. Riemann–Hurwitz gives $g_X=19$.

For $g=2,3,4$ take the odd-model hyperelliptic curve $y^2=x^{2g+1}+x+u$, again with nonzero trace-zero $u$ chosen away from multiple roots. For $p>2g+1$ there are at most $2g$ excluded values from roots of the derivative. The two conjugate polynomials have disjoint finite zeros. The quadratic fields are therefore distinct and the fibre product is integral of degree four over $\mathbb P^1$. The two sets of finite simple branches contribute $2(4g+2)$, and the common infinity contributes two. Riemann–Hurwitz gives $g_X=4g$.

## A six-cubic chart on the quartic

At $O$, $x$ and $y$ have pole orders three and four. A basis of $\mathcal L(9O)$ is

    1, x, y, x², xy, y², x³.

On the generic degree-three chart let $D'$ be an effective noncollinear representative of the negative of the target, relative to $3O$. Seek $F\in\mathcal L(9O-D')$. This space has dimension four by Riemann–Roch. On the chart where the $x^3$ coefficient is nonzero, normalize it to one. There are three remaining affine coordinates over $K$.

The norm of $F$ to $K(x)$ is a monic degree-nine polynomial, computed by the $3\times3$ determinant of multiplication by $F$ in the cubic algebra. Its known factor from the projected $D'$ is monic of degree three, leaving a monic residual polynomial $W$ of degree six. Requiring the six nonleading coefficients of $W$ to be fixed by conjugation gives six equations of degree at most three in six coordinates over $k$.

Over $\bar k$, the equations equate the residual abscissae of the two conjugate charts. On the open where they are distinct, disjoint from the auxiliary target support and unramified, they define points of the fibre product, and their divisor sums give the required class. Conversely a generic unordered decomposition yields the unique normalized function in each chart. The generic degree computed above is 729, which equals the six-cubic Bézout bound for these isolated solutions. Over the finite base field a candidate with $W$ split into six distinct rational roots on that open recovers the actual factor points by solving the cubic and testing $F$ on each fibre.

This supplies the geometric and inversion-chart part of the quadratic-extension lead. In the lab's staged double-large-prime analysis the dimension parameter is $d=2g$. It reports a candidate balance of $Q^{1-1/d}$ for $Q=p^2$, namely $Q^{3/4}$, $Q^{5/6}$, and $Q^{7/8}$ in dimensions four, six, and eight. Those algorithmic exponents are prior art. The chart check here uses a constructed witness. A complete solver on arbitrary inputs, a charged rank and descent implementation, and a family with proven near-full prime subgroups remain open.

## Exact synthetic checks

The verifier tests the pair of branch conditions for the quartic and the squarefreeness resultant on each hyperelliptic model over base primes 11, 13, 17, and 19. It enumerates the rational factor points with finite $x$ and computes the rank of evaluations of the descended invariant differentials. Full rank is observed on at least one field in every genus and on the quartic. Deficient ranks on some very small rational samples are retained in the output.

Over $\mathbb F_{17}$ the quartic chart check constructs a normalized function through six distinct factor points, computes its norm by the multiplication determinant, verifies the three leftover points independently, and checks that they are noncollinear. The residual monic polynomial has ascending coefficients $(7,0,3,3,1,2,1)$ in the base field. Exact interpolation of the cubic directional derivatives gives Jacobian rank six in the six parameters at this witness, certifying a simple solution. Changing the constant coefficient of the function breaks all three target incidence conditions.

The existing Isogeny Labs quadratic-extension analysis proves independence of the hyperelliptic differential forms and uses a bounded generic degree. The trace calculation gives the exact degree and extends the certificate to the plane-quartic family. Literature priority for the exact-degree application and chart remains open. [Quadratic-extension staged analysis](https://github.com/isogeny-labs/isogeny-labs/blob/429fe20847e991067114177491383b7609ae2691/crates/hyperelliptic/results/subq-double-large-prime-candidate.md) · [Existing one-large-prime candidate](https://github.com/isogeny-labs/isogeny-labs/blob/429fe20847e991067114177491383b7609ae2691/crates/hyperelliptic/results/subq-one-large-prime-candidate.md)

Run python -B verify_extension_factor_curve.py from this directory.
