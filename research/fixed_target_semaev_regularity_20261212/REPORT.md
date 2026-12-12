# A regularity bound for fixed-target Semaev systems over prime fields

**Standing** Written proof and producer-side finite checks. Independent proof review and Lean formalization remain open. [pcc:unverified]

Let \(E/\mathbb F_p\) be a nonsingular short Weierstrass curve, \(p>3\), and let \(R=(t,s)\in E(\mathbb F_p)\) have \(s\ne0\). Write \(m\ge2\) for the number of summands. The invariant is the Castelnuovo–Mumford regularity of the homogeneous coordinate ring, in ordinary degree in each presentation. The corresponding ideal has regularity one higher. [pcc:unverified]

| Presentation | Coordinate-ring regularity | Projective coordinates |
|---|---:|---:|
| Symmetric fixed-target Semaev hypersurface in abscissa-divisor coefficients | \(2^{m-1}-1\) | \(m+1\) |
| Quadratic Veronese embedding of its normalization, with a linear map to abscissa-divisor coefficients | \(\lfloor m/2\rfloor\) | \(m(m+1)/2\) |

The formulas survive matched proper linear sections in the coefficient space. These include fixing \(m-1\) distinct nonbranch abscissae away from \(t\), leaving a single residual abscissa. If no residual lies at infinity, an affine degree-reverse-lexicographic basis of the lift can be obtained by Macaulay linear algebra through degree \(\lfloor m/2\rfloor+1\). The direct univariate input has exact degree \(2^{m-1}\). If the residual abscissae are distinct, the finite schemes are reduced and the projection is a bijection. [pcc:unverified]

## 1. The target-conditioned norm map

Let \(O\) be the identity and \(x:E\to\mathbb P^1\) the double cover by abscissa. A degree-\(m\) effective divisor on \(\mathbb P^1\) is represented by a binary form of degree \(m\) up to scalar. Thus the coefficient space is \(\operatorname{Sym}^m(\mathbb P^1)=\mathbb P^m\). A zero at infinity gives a factor of the homogenizing variable.

An effective degree-\(m\) divisor \(D\) on \(E\) has group sum \(R\) precisely when \(D\sim(m-1)O+R\), or equivalently \(D+[-R]\sim(m+1)O\), where \([-R]\) denotes the point divisor at the negative of \(R\). Define
\[
V=\{h\in L((m+1)O):h(-R)=0\}.
\]
Riemann–Roch gives \(\dim V=m\). The complete linear system \(\mathbb P(V)\) parametrizes all the effective degree-\(m\) divisors of sum \(R\), including multiplicities. Write \(h=A(x)+yB(x)\) with \(\deg A\le\lfloor(m+1)/2\rfloor\) and \(\deg B\le\lfloor(m-2)/2\rfloor\). Eliminate the constant of \(A\) using \(h(-R)=0\).

For \(f=X^3+aX+b\), the map \(\pi:\mathbb P(V)\to\mathbb P^m\) sends \(D\) to \(x_*D\). Its coefficients are those of the degree-\(m\) homogenization of
\[
q_h(X)=\frac{A(X)^2-f(X)B(X)^2}{X-t}.
\]
The norm divisor of \(h\) is the pushforward of its principal divisor. The denominator removes the imposed point \(-R\), with any additional occurrence retained. The degree lost in \(q_h\) accounts for the multiplicity of \(O\) in \(D\). The formula retains repeated finite abscissae and branch points. Each coefficient is a homogeneous quadratic in the \(m\) free coefficients of \(h\). These quadratics have no common projective zero because a nonzero function has nonzero norm. Therefore \(\pi^*\mathcal O(1)=\mathcal O_{\mathbb P(V)}(2)\).

## 2. The norm map normalizes the symmetric hypersurface

Work first over the algebraic closure. The map is finite onto its image because it is proper and a given multiset of abscissae admits finitely many lift divisors. On the open of distinct abscissae away from the branch locus, the full map \(\operatorname{Sym}^m(E)\to\operatorname{Sym}^m(\mathbb P^1)\) is étale. Étale-locally order the distinct abscissae, where the cover is a product of \(m\) étale double covers. Restricting to the closed sum-\(R\) fiber gives a generically separable map onto its image.

A second lift of a generic abscissa divisor would negate a nonempty subset of its curve points. Both lifts sum to \(R\) only if twice the sum of the changed points is zero. For any proper nonempty subset this is a proper closed condition on the irreducible ordered sum fiber \(E^{m-1}\). The partial sum maps onto \(E\), since one can vary a point in the subset and compensate with a point outside it. Negating every point gives \(-R\), which differs from \(R\). A generic tuple also avoids all branch points and abscissa collisions. For \(m\ge3\) any two coordinates on the ordered sum fiber can vary freely. For \(m=2\), opposite points would give \(R=O\), and equality would require doubling a point to \(R\), leaving only finitely many possibilities. Hence the map has generic degree one. The integral image \(H\) is a hypersurface, and the finite birational map from the normal source is its normalization over \(\mathbb F_p\).

Pulling back \(m-1\) hyperplanes gives \(\deg H=d=2^{m-1}\). To identify its equation, use the ordinary Semaev \(S_{m+1}(x_1,\ldots,x_m,t)\). Its vanishing property is precisely membership in the finite-abscissa chart of \(H\), since negating every summand switches the sign of the target. The specialization is nonzero since \(H\) is a proper hypersurface. It is symmetric with individual degree at most \(d\). Its expression in elementary symmetric polynomials has ordinary coefficient degree at most \(d\). To see the degree bound, eliminate lexicographic leading monomials with partition exponents \(\lambda_1\ge\cdots\ge\lambda_m\) using scalar multiples of \(\prod_{i=1}^m e_i^{\lambda_i-\lambda_{i+1}}\) with \(\lambda_{m+1}=0\). Each product has ordinary coefficient degree \(\lambda_1\) and individual abscissa degree at most \(\lambda_1\le d\). This argument works when \(p\mid m!\). Thus the coefficient homogenization agrees with the irreducible degree-\(d\) equation of \(H\) up to scalar.

## 3. Exact regularity and the polynomial system

The coordinate ring of \(H\) has one equation of degree \(d\), so its regularity is \(d-1\). For the lift introduce \(z_{ij}=u_i u_j\) for \(1\le i\le j\le m\), where \(u_i\) are coordinates on \(V\). Impose the two-by-two minors of the symmetric matrix \(Z=(z_{ij})\). They generate the quadratic Veronese ideal. A monomial in the \(z_{ij}\) is a pairing of a multiset of \(u\)-indices. Any two pairings of the same multiset are connected by exchanges of pairs, and each exchange gives a minor. Every coefficient of \(q_h\) is now an explicit linear form in \(Z\). Named coefficient variables can be included through linear graph equations.

The lift ring is \(A=k[u_1,\ldots,u_m]^{(2)}\), with degree \(j\) corresponding to degree \(2j\) in the \(u_i\). It is a free graded module over \(k[u_1^2,\ldots,u_m^2]\) with basis the squarefree monomials of even degree. Separating each exponent into its even part and its residue modulo two proves freeness. Thus \(A\) is Cohen–Macaulay and
\[
\operatorname{Hilb}_A(T)=
\frac{\sum_{j=0}^{\lfloor m/2\rfloor}\binom m{2j}T^j}{(1-T)^m}.
\]
The degree of the Hilbert numerator is the regularity. This computes the invariant from the ring itself.

## 4. Matched slices and affine solving degree

Cut the coefficient space by \(r\le m-1\) independent linear forms such that \(H\) meets the slice in dimension \(m-1-r\). Their pullbacks are linear in \(A\) and meet in the same dimension by finiteness. The forms are a regular sequence in each Cohen–Macaulay ring, so the two Hilbert numerators and exact regularities survive. On a line the two Hilbert polynomials are both the constant \(2^{m-1}\), counted with scheme length.

For a concrete line, choose \(m-1\) distinct prefix abscissae away from \(t\) and the branch locus, and impose that \(q_h\) vanish at each. These are independent hyperplanes. Their geometric preimage is finite because each choice of a point above each prefix abscissa determines the remaining point \(R-\sum_i P_i\). A residual at \(O\) gives a point at infinity, and different sign choices can map to the same residual abscissa. The regularity formulas apply to the original linear-section schemes in both cases. When all residual abscissae are distinct, the common length makes each scheme reduced, with \(2^{m-1}\) geometric points.

If the finite slice has no residual at infinity, the top coefficient \(\ell\) of \(q_h\) is a parameter and hence a nonzerodivisor in both one-dimensional Cohen–Macaulay rings. In graded reverse lexicographic order take \(\ell\) as the last homogeneous coordinate. If a homogeneous polynomial has leading monomial divisible by \(\ell\), every term is divisible by \(\ell\). Thus \(\ell\)-saturation prevents any minimal generator of the initial ideal from containing \(\ell\). Modulo \(\ell\), the lifted ring has last nonzero degree \(\lfloor m/2\rfloor\). The minimal generators of the initial ideal therefore have degree at most \(\lfloor m/2\rfloor+1\). Its reduced homogeneous Gröbner basis is obtainable by Macaulay linear algebra up to this degree, because the generators are homogeneous. On dehomogenizing at \(\ell=1\), the leading monomials yield a basis in affine graded reverse lexicographic order. Indeed every affine ideal member homogenizes into the saturated homogeneous ideal, and the leading monomial of a homogeneous polynomial projects to the affine leading monomial in this order. Every dehomogenized Macaulay row still respects the same degree bound. The direct affine line equation is a nonzero polynomial of exact degree \(2^{m-1}\).

## Exact replay

The dependency-free Rust replay reads the seven frozen fixtures and checks their degree-slice Hilbert functions by exact modular row reduction. It independently reconstructs signed prefix sections, and checks their norms against the abscissa divisors from curve addition. The last line of the fixture file uses \(m=8\) and \(p=65537\). In that cell the direct ring stabilizes at degree 127 and the lift has Hilbert function \(1,29,99,127,128\), stabilizing at degree 4. Each arity has one transverse synthetic fixture. The Macaulay upper bound comes from the written proof. [pcc:unverified]

```sh
rustc --edition 2021 -C opt-level=2 -C overflow-checks=yes replay.rs -o /tmp/semaev-replay
/tmp/semaev-replay > /tmp/semaev-native.csv
diff -u evidence/native-replay.csv /tmp/semaev-native.csv
```

The archived December 10 exploratory record additionally covers 60 target/arity cases over \(\mathbb F_5,\mathbb F_7,\mathbb F_{11}\), repetitions, branch points where present, infinity, noninjective special fibers, and a mixed-sector counterexample. It also checks the direct Semaev formula or Sylvester resultant for every finite residual at arities two and three. The frozen accepted fixtures were extracted from the original seed-20261210 run. This native port reuses those fixtures, and its ranks are a producer-side reproduction. [pcc:unverified] [Fixture coordinates](fixtures.txt) · [Native CSV](evidence/native-replay.csv) · [Original output](evidence/original-verification.txt) · [Original source archive](evidence/original-replay.py.txt).

![Castelnuovo–Mumford regularity of the coordinate ring on the seven matched slices. Exact finite point-set ranks, one fixture per arity.](regularity.svg)

### Proof map

Sections 1–2 give the norm construction and the normalization argument. Section 3 computes the Hilbert series and regularities. Section 4 proves their preservation and the affine Macaulay bound. All four sections have written proofs. There is no Lean declaration in this submission. The rank replay checks finite instances of the Hilbert functions.

## Scope and prior art

- The theorem applies to fixed non-2-torsion targets in symmetric coefficient coordinates and to proper linear sections. The lift has \(O(m^2)\) coordinates. A transverse line still has \(2^{m-1}\) solutions. The cost of reporting them, locating useful prefixes, or imposing arbitrary nonlinear factor-base membership lies outside the degree comparison.
- For rational \(R\) and rationally liftable abscissae, every geometric signed witness is rational. An arbitrary rational point of \(H\) can require an extension for its lift. On \(y^2=x^3+1\) over \(\mathbb F_5\), the abscissae \((0,1,3)\) give a geometric signed sum \(R=(2,2)\). Twist points over \(1,3\) sum to \((4,0)\), but a lift divisor over this squarefree abscissa tuple cannot be Frobenius invariant.
- The Semaev equation, symmetrization, and target-conditioned sections and their norms are established ingredients. [Semaev](https://eprint.iacr.org/2004/031) · [Kosters–Yeo](https://arxiv.org/abs/1503.08001) · [Gaudry](https://doi.org/10.1016/j.jsc.2008.08.005) · [Diem](https://doi.org/10.1112/s0010437x10005075) · [Symmetrized Summation Polynomials](https://doi.org/10.1007/978-3-642-55220-5_3) · [Regularity and Segre–Veronese embeddings](https://doi.org/10.1090/s0002-9939-09-09783-4).
- Isogeny Labs already uses this norm construction at \(m=4\) for a quotient-ring test. Its Veronese chain embeds individual Kummer abscissae and bounds generator degree. Its higher-arity normalization uses ordered zero-sum tuples modulo simultaneous negation. Its December optimization atlas records solving degrees for other finite-field presentations. The addition here is the all-arity fixed-target normalization in symmetric coefficient coordinates, its exact regularity comparison, and the transfer to matched linear sections. Publication priority remains unverified. [Target-conditioned section protocol](https://github.com/isogeny-labs/crypto/blob/9bdde1127a1f8cfd669566ae545e45f6fe7b3066/research/primefield_ic_elliptic_normal_secant_20261130/PROTOCOL.md) · [Veronese chain](https://github.com/isogeny-labs/crypto/blob/9bdde1127a1f8cfd669566ae545e45f6fe7b3066/summation_split/VERONESE_FINDINGS.md) · [Higher-arity normalization](https://github.com/isogeny-labs/crypto/blob/9bdde1127a1f8cfd669566ae545e45f6fe7b3066/research/hourly/point-splitting-higher-arity-normality.md) · [December optimization atlas](https://github.com/isogeny-labs/crypto/blob/9bdde1127a1f8cfd669566ae545e45f6fe7b3066/research/semaev_dreg_optimization_20261203/REPORT.md) · [Lab solving-degree definitions](https://github.com/isogeny-labs/lfd-summation-systems/blob/c480975d7b83d30c0636dcdfb4b0f159aafed122/docs/proofs/N10-solving-degree.md).
