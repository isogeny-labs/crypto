# Exact critical kernel dimensions for three-summand Semaev certificates

**Standing** Written proof and exact producer replay. Independent review and Lean formalization remain pending. [pcc:unverified]

Let \(E/\mathbb F_p\) be nonsingular in short Weierstrass form, with \(p>3\), and let \(R\) be finite and not 2-torsion. In the critical congruence class \(b=3n+1\), with \(n\ge1\), set \(e=4n-2\). Let \(G(e)\) denote the degree-\(e\) homogeneous coefficient-linear row bundle on the full target-conditioned section space. Then
\[
h^0(G(e))=
\begin{cases}
0,& [4n]R\ne O,\\[3pt]
1+\left\lfloor n/N\right\rfloor,&[4n]R=O,\quad N=\operatorname{ord}([2]R).
\end{cases}
\]
In an exceptional case, the entire row space is identified with sections of a line of degree \(\lfloor n/N\rfloor\) on the genus-zero quotient of \(E/\langle [2]R\rangle\) by negation. The proof does not divide by \(N\) in the field. It applies when the characteristic divides the translation order. [pcc:unverified]

## 1. Two involutions on the conductor restriction

Use the notation and norm double-locus conductor of [PR #7890](https://github.com/isogeny-labs/crypto/pull/7890). Write \(L=\mathcal O_E(2O+R)\), \(K\) for its evaluation kernel, \(B=K^\vee\), and \(I=\mathbb P_E(K)\) for the normalization of the norm hypersurface. The conductor component \(\Delta\) is the section \(P\mapsto(P,P+(-P)+R)\), identified with \(E\). In critical degree the normalized rows are \(H^0(E,V)\), with \(V=\operatorname{Sym}^{4n}B\otimes\mathcal O_E(-6nO)\); their conductor restriction lands in
\[
H^0(E,L_0),\qquad L_0=\mathcal O_E(2nO)=x^*\mathcal O_{\mathbb P^1}(n).
\]
Restriction is injective: its kernel is the global sections vanishing along \(\Delta\). Pushing that twist to \(E\) gives a semistable bundle of slope \(-1/2\) by the conductor computation of [PR #7888](https://github.com/isogeny-labs/crypto/pull/7888). This twist has no sections. The conductor square then says the actual rows are those in the restriction image fixed by the natural lift of \(\iota:P\mapsto -P\) on \(L_0\).

If \([4n]R\ne O\) the normalized space is already zero by the previous threshold theorem. Assume the exceptional condition and work geometrically over the algebraic closure. Let \(\rho=[2]:E\to E\). We use the same elliptic curve for its source and target, and distinguish points on the source explicitly. As in #7890, \(\rho^*B=A\otimes U\) for a line bundle \(A\) of degree six and a two-dimensional constant space \(U\). Its projective deck action on \(U\) is faithful. If \(a_0\in E\) is the divisor-sum class of \(A\), then \(2a_0=2R\) by taking determinants. The quotient on \(\Delta\) is \(B\to\mathcal O_E(2O)\). Pulled to the cover, it gives a basepoint-free pencil \(U\to H^0(E,C)\), with \(C=\rho^*\mathcal O_E(2O)\otimes A^{-1}\) of degree two. The image is two-dimensional because a degree-two line has no nowhere-vanishing single section. Thus it is the complete linear system of \(C\), defining \(z:E\to\mathbb P^1\) on the source of \(\rho\). Its deck involution is \(\tilde\sigma:W\mapsto T-W\), with \(T=-a_0\).

Under the induced identification \(\rho^*L_0\simeq C^{4n}\) up to a constant one-dimensional factor, the image of the pulled-back normalized sections is controlled by the \(\tilde\sigma\)-invariant linearization from \(z^*\mathcal O(4n)\). Indeed all degree-\(4n\) products of the pencil sections are exactly the pullbacks of \(H^0(\mathbb P^1,\mathcal O(4n))\). The other factor in the pullback is trivial because \(\mu=L^{2n}(-6nO)\) corresponds to the 2-torsion point \([2n]R\).

For a deck translation \(g\in E[2]\), the induced action on those polynomials is the projective matrix on \(U\) acting by \(\operatorname{Sym}^{4n}\otimes\det^{-2n}\), times the descent character \(\chi_\mu(g)\) of the trivialized \(\rho^*\mu\). This description is independent of the scalar lift of the projective matrix. On the line bundle, it is pulled back from the induced projective action on the pencil with that scalar character, so it commutes with the canonical lift of \(\tilde\sigma\). Therefore \(\tilde\sigma\) induces a linearized involution \(\sigma\) on \(L_0\) downstairs. Its base map is \(P\mapsto -\alpha-P\), for \(\alpha=[2]R\), because \(2T=-\alpha\). Taking deck invariants of the pullback shows that the normalized restriction image downstairs is precisely the \(+\)-space of \(\sigma\). Actual rows are therefore the simultaneous invariants of \(\iota\) and \(\sigma\) on \(H^0(E,L_0)\).

The involution \(\sigma\) is defined over the prime field even though this construction was geometric. Its base map and its nonzero fixed subspace are defined there. Two involutive lifts of the same base map differ by a sign, and the one fixing this subspace is unique. This identifies the Galois conjugates.

## 2. Cyclic descent and branch signs

Let \(U_0=\sigma\iota\), which covers translation by \(-\alpha\), and let \(N\) be the order of \(\alpha\). Its \(N\)-th power covers the identity and hence acts on \(L_0\) by a scalar. By the preceding threshold theorem there is a nonzero simultaneous invariant in the exceptional case, so the scalar is one. Thus the line bundle descends under the free translation action to a line \(\bar L\) on \(\bar E=E/\langle\alpha\rangle\), of degree \(d'=2n/N\). This descent uses the finite étale torsor of the constant translation subgroup, even when \(p\mid N\). The relation \(\iota U_0\iota=U_0^{-1}\) induces a negation linearization on \(\bar L\). The desired row space is its invariant sections.

At quotient 2-torsion points lifted from \(E[2]\) the fiber sign is \(+1\), since the original inversion lift comes from \(x^*\mathcal O(n)\). If \(N\) is odd all four points have such lifts, and \(d'\) is even. If \(N\) is even, precisely two points have these lifts. The other two are the images of the four fixed points of \(\sigma\), two-to-one. Indeed for a lift \(P\) of a quotient 2-torsion point, \(2P\) lies in \(\langle\alpha\rangle\); its exponent parity determines whether one can translate \(P\) to \(2P=0\) or \(2P=-\alpha\). At a lift with \(2P=-\alpha\), the sign of quotient inversion is the \(\sigma\) sign, because \(U_0\) is trivial on the descended fibers.

For such \(P\), select \(W\) with \(2W=P\) on the cover. Then \(\tilde\sigma(W)=W+g\), with \(g=T-P\in E[2]\). At this point the projective action of \(g\) fixes \(z(W)\), and its factor \(\operatorname{Sym}^{4n}\otimes\det^{-2n}\) acts on the corresponding fiber as \(+1\): this is true for either eigenline of a projective involution, whose eigenvalue ratio is \(-1\), and for the identity. The remaining comparison sign is exactly \(\chi_\mu(g)\). As \(P\) ranges over the four fixed points, \(g\) ranges over all of \(E[2]\). If \(d'\) is even then \([2n]R=[n]\alpha=O\) and the character is trivial, so both other quotient signs are positive. If \(d'\) is odd, the character is nontrivial, so the four signs are two positive and two negative, yielding one negative quotient sign. This proves that the number of negative quotient signs is \(w=d'\bmod 2\).

## 3. Constructing the descended space

An invariant section of \(\bar L\) vanishes at each negative fixed point. Twisting down by the sum of those points reverses their fiber signs and preserves the space of invariant sections. The resulting all-positive line descends along the double quotient \(\bar E\to \bar E/\{\pm1\}\simeq\mathbb P^1\); locally at a fixed point an invariant generator exists by averaging because \(p\ne2\). Its degree is \((d'-w)/2=\lfloor n/N\rfloor\). This constructs the row space: pull such a section back, include the prescribed zero if there is a negative point, pull back through the translation quotient, and use the inverse of conductor restriction on the normalized sections. The identification also gives certification by the exact homogeneous coefficient kernel and its dimension. In particular the proof uses no averages over the cyclic translation group.

## Exact replay and basis certificate

The dependency-free Rust checker builds the full homogeneous kernel of multiplication by the centered cubic norm. The curve law independently computes the target order and the order of its double. It checks 21 synthetic cases, including a characteristic-five case with translation order five. At \(n=4\), the observed dimensions for orders 2, 4, and 8 are 3, 2, and 1 respectively. Cases without the exceptional torsion condition give zero. The checker reconstructs a basis from the exact pivots and verifies every output vector by multiplying its polynomial coefficients against the norm shifts. [pcc:unverified] [Fixtures](fixtures.csv) · [Ranks](replay.csv).

The exported basis uses \(E:y^2=x^3+1\) over \(\mathbb F_{11}\), \(R=(5,4)\), \(n=2\). Each line gives a row number, base coefficient slot, exponents of \((A_2,A_1,B)\), and coefficient, with abscissa centered at \(x(R)\). Every unlisted coefficient is zero. The two supplied rows span the full critical space in this example. [pcc:unverified] [Basis certificate](basis.csv).

    rustc --edition 2021 -C opt-level=3 -C overflow-checks=yes -D warnings replay.rs -o /tmp/semaev-critical
    /tmp/semaev-critical > /tmp/semaev-critical.csv
    /tmp/semaev-critical --basis > /tmp/semaev-critical-basis.csv
    diff -u replay.csv /tmp/semaev-critical.csv
    diff -u basis.csv /tmp/semaev-critical-basis.csv

![Exact dimensions for translation orders two and four. The displayed points are recorded finite cases.](regularity.svg)

## Scope and prior art

The formula measures the complete critical polynomial row space, prior to a full basis or a membership-search algorithm. The argument uses the previous threshold and conductor calculations for the norm, and classical finite descent for the two covers. Publication priority remains unverified. [Threshold and conductor](https://github.com/isogeny-labs/crypto/pull/7890) · [Full-chart slopes](https://github.com/isogeny-labs/crypto/pull/7888).
