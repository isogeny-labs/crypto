# Full-chart Semaev row degrees from elliptic slopes

**Standing** Written proof and exact producer replay. Independent review and Lean formalization remain pending. [pcc:unverified]

Fix a finite non-2-torsion target \(R\) on a nonsingular elliptic curve over a prime field of characteristic greater than three. Let \(m\ge3\) be the number of summands and \(b\ge m\) the degree of a symbolic base polynomial. Put \(r=b-m+1\) and \(d=2r\). On the full monic section chart, let \(e_{\min}\) be the smallest degree bound admitting even one nonzero polynomial row that is linear in the base coefficients and annihilates every degree-\(\le b\) multiple of the normalized norm.

Then
\[
\left\lceil\frac{2(m-1)r-2}{m}\right\rceil
\ \le\ e_{\min}\ \le\
\left\lfloor\frac{(m-1)(2r+m-2)}m\right\rfloor.
\]
In particular \(e_{\min}=(1-1/m)d+O(m)\). This concerns when the first row exists, whereas the previous pencil result constructs an entire basis at degree close to \(d/m\). Thus the obstruction on the full chart applies before asking for unimodularity or a full basis. [pcc:unverified]

## 1. Interpret the row space on the norm hypersurface

Work over the algebraic closure, since equality and nonvanishing of spaces of global sections commute with extending the prime field. Let \(S=\mathbb P^{m-1}\) denote the target-conditioned section space and \(Y\subset\mathbb P^1_x\times S\) the zero scheme of the norm binary form. Its equation has bidegree \((m,2)\) and is nonzero on every section fiber. The relative map \(\pi:Y\to S\) is finite flat of degree \(m\). The quotient bundle \(\mathcal F\) from [PR #7886](https://github.com/isogeny-labs/crypto/pull/7886) is \(\pi_*\mathcal O_Y(b,0)\), as one sees by pushing the ambient defining sequence. Its dual \(G=\mathcal F^\vee\) is the annihilator of the norm multiples. Homogenization identifies its degree-\(e\) row space with \(H^0(S,G(e))\). Indeed the homogeneous multiplication equations are equivalent to the affine equations on the dense monic chart.

The relative dualizing line bundle of this finite flat hypersurface is \(\omega_{Y/S}=\mathcal O_Y(m-2,2)\) by adjunction on the relative projective line. Finite duality and twisting by \(\mathcal O_S(e)\) give
\[
H^0(S,G(e))=H^0\bigl(Y,\mathcal O_Y(-r-1,e+2)\bigr).
\]

## 2. Normalize using the elliptic evaluation bundle

Let \(L=\mathcal O_E((m-1)O+R)\), and let \(K\) be the kernel of the evaluation map \(H^0(E,L)\otimes\mathcal O_E\to L\). The evaluation is surjective since \(m\ge3\). The universal signed incidence \(I=\mathbb P_E(K)\) parametrizes pairs \((P,D)\) with \(P\) in the effective sum-\(R\) divisor \(D\). It is smooth and maps to \(Y\) by forgetting the sign of \(P\), using \(x(P)\). The map is finite because for given \(x(P)\) and \(D\) at most two points are possible. It is generically one-to-one and separable: on the dense locus of distinct, nonbranch abscissae of the divisor the \(m\) points have distinct abscissae and \(x\) is étale. The norm hypersurface is integral there and its only possible support is this image. It has no additional component because every norm root comes from a point of the divisor, and its generic fiber has simple roots, so the hypersurface is reduced. Thus \(I\) is its normalization.

Pulling back \(\mathcal O_Y(-r-1,e+2)\) gives \(\mathcal O_I(e+2)\) times the pullback of \(\mathcal O_E(-2(r+1)O)\), since the abscissa map has pole \(2O\). Pushing to \(E\) gives
\[
V_e=\operatorname{Sym}^{e+2}K^\vee\otimes\mathcal O_E(-2(r+1)O).
\]
We only need \(e\ge0\), since \(G\subset\mathcal O_S^{b+1}\).

The bundle \(K^\vee\) is stable of slope \(m/(m-1)\). It is globally generated and \(H^0(K)=0\) from the evaluation sequence. Any proper nonzero quotient bundle \(B\) of \(K^\vee\) is globally generated and has \(H^0(B^\vee)=0\). On the elliptic curve \(h^0(B)=\deg B\) by Serre duality and Riemann–Roch. A generated rank-\(s\) bundle with exactly \(s\) global sections would be trivial, so \(\deg B\ge s+1\). Hence \(\mu(B)\ge1+1/s>m/(m-1)\). This proves stability by the quotient criterion.

A semistable bundle on an elliptic curve is strongly semistable. For the Frobenius step, a maximal destabilizing subbundle of the pullback would be horizontal for its canonical connection: its second fundamental form maps to the smaller-slope quotient tensored with the trivial cotangent line, so vanishes. Cartier descent would then destabilize the original bundle. For completeness, symmetric powers preserve semistability here. After each iterated Frobenius pullback, twist the bundle by a line of integer degree so its slope lies in the interval (1,2]. It is globally generated, because at every point its twist by minus that point has positive slope and therefore vanishing first cohomology. Its symmetric powers are globally generated. If a symmetric power of the original had a quotient of slope less than its own slope by a fixed positive amount, pullback and these twists would eventually give a negative-slope quotient of a globally generated bundle. This is impossible. We therefore have \(\mu(V_e)=(e+2)m/(m-1)-2(r+1)\). If this is negative then \(H^0(I,\nu^*\mathcal O_Y(-r-1,e+2))=0\). Injectivity of pullback for global sections gives the lower bound.

## 3. Descend sufficient sections via the conductor

Let \(\nu:I\to Y\) be the normalization. Since \(Y\) is Gorenstein and \(I\) is smooth, finite duality identifies the conductor on \(I\) with the invertible sheaf \(\omega_I\otimes\nu^*\omega_Y^{-1}\). Indeed \(\mathcal Hom_Y(\nu_*\mathcal O_I,\mathcal O_Y)\) is the conductor by the equality of function fields and the condition that multiplication preserve \(\mathcal O_Y\).

Writing \(f:I\to E\), adjunction gives \(\omega_I=\mathcal O_I(-(m-1))\otimes f^*L\), while \(\omega_Y=\mathcal O_Y(m-2,2-m)\). Hence the conductor sheaf on \(I\) is
\[
\mathcal O_I(-1)\otimes f^*\!\left(L\otimes\mathcal O_E(-2(m-2)O)\right).
\]
It pushes into \(\mathcal O_Y\). Twisting it by the pulled-back row line bundle and then pushing to \(E\) gives
\[
W_e=\operatorname{Sym}^{e+1}K^\vee\otimes
\left(\mathcal O_E(-2(r+1)O)\otimes L\otimes\mathcal O_E(-2(m-2)O)\right).
\]
Its semistable slope is \((e+1)m/(m-1)-(2r+m-2)\). If positive then Riemann–Roch gives a nonzero section, which descends as a row by the conductor inclusion. Taking \(e=\lfloor(m-1)(2r+m-2)/m\rfloor\) gives strict positivity and proves the upper bound.

## Exact replay

The dependency-free Rust checker constructs the homogeneous matrix of multiplication by the norm and computes its exact dual kernel at and around the two bounds. It tests 13 synthetic arity/base cases over four prime fields, including cases in which the arity exceeds the characteristic and symmetric powers require the characteristic-independent argument. The pencil weights or split bases are never inputs to these full-chart rank computations. At \(m=3\) and \(b=10\), for example, degrees 9 and 10 have zero kernel and degree 11 has kernel dimension 18. In all tested cases the first nonzero row respects the proved bounds. For the replay the upper cap is also limited to \(d\), since the direct polynomial remainder rows already give this bound. [pcc:unverified] [Fixtures](fixtures.csv) · [Exact kernels](replay.csv).

    rustc --edition 2021 -C opt-level=3 -C overflow-checks=yes -D warnings replay.rs -o /tmp/semaev-slope
    /tmp/semaev-slope > /tmp/semaev-slope.csv
    diff -u replay.csv /tmp/semaev-slope.csv

![Proved degree interval and exact kernels for the three-summand fixture family.](regularity.svg)

## Scope and prior art

The result bounds the first nonzero polynomial row on the original full monic chart. The upper bound supplies at least one row and does not assert a basis, the cost of constructing a basis, or a membership-search runtime. The normalization and conductor yield a confined window in which additional descent analysis is needed for the exact integer threshold. Evaluation bundles, finite duality, and strong semistability are established. The comparison here applies them to the first polynomial certificate degree of the full Semaev remainder map. Publication priority remains unverified. [Pencil degrees](https://github.com/isogeny-labs/crypto/pull/7886) · [Ramanan–Ramanathan](https://doi.org/10.2748/tmj/1178228852).
