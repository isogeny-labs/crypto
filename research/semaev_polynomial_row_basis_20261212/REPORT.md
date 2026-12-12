# Lower-degree polynomial projection on Semaev section pencils

**Standing** Written proof and exact producer replay. Independent review and Lean formalization remain pending. [pcc:unverified]

For \(m\ge3\), fix a nonsingular elliptic curve and a finite non-2-torsion target over a prime field of characteristic greater than three. Let \(b\ge m\), \(r=b-m+1\), and \(d=2r\). On a basepoint-free pencil of target-conditioned sections transverse to the monic-chart boundary, a polynomial unimodular change gives the universal remainder certificate a maximum row degree \(e_{\rm pencil}\) satisfying
\[
\left\lceil\frac{d}{m}\right\rceil\le e_{\rm pencil}\le \left\lfloor\frac{2b}{m}\right\rfloor .
\]
The row reduction is constructive and preserves exact membership throughout the affine pencil. The untransformed remainder map has degree \(d\) when the pencil crosses the boundary at a point with nonzero preceding norm coefficient. Over the full \((m-1)\)-dimensional section chart, the exact average \(d/m\) is impossible when it is integral, by a nonzero second Chern class. [pcc:unverified]

## 1. The universal remainder bundle

On the section space \(S=\mathbb P^{m-1}\), the target-conditioned norm \(Q\) is a binary form of degree \(m\) with section coefficients of degree two. It is nonzero at every section point. Write \(\mathcal F\) for the bundle in the sequence
\[
0\longrightarrow \mathcal O_S(-2)^r
  \xrightarrow{\ \times Q\ } \mathcal O_S^{b+1}
  \longrightarrow\mathcal F\longrightarrow 0 .
\]
The left map has full rank on every fiber, since multiplying by a nonzero binary form over a field is injective. Thus \(\mathcal F\) is locally free of rank \(m\). On the affine monic chart the quotient is trivialized by \(1,X,\ldots,X^{m-1}\). Its coordinate map is the universal remainder matrix \(R_b\) of [PR #7885](https://github.com/isogeny-labs/crypto/pull/7885). The row bundle \(G=\mathcal F^\vee\) is the subbundle of \(\mathcal O_S^{b+1}\) annihilating the multiples of \(Q\). Its first Chern class is \(-dH\), where \(H\) is the hyperplane class.

## 2. Why a pencil has small row degrees

A basepoint-free pencil in the fixed-target degree-\(m\) linear system defines a degree-\(m\) map \(t:E\to\mathbb P^1\). Here the prescribed point \(-R\) has already been removed from the linear system. Such pencils exist generically: after choosing one divisor, a second section can avoid its finitely many points because the degree-\(m\) bundle is globally generated. The map \((x,t):E\to\mathbb P^1_x\times\mathbb P^1_t\) is birational onto its image \(C\). Otherwise \(t\) would lie in \(k(x)\), since \(x:E\to\mathbb P^1\) has degree two. Then each fiber divisor would be stable under negation and would have sum both \(R\) and \(-R\), a contradiction. The degrees of the projections give the image curve bidegree \((m,2)\). Its equation is the restricted norm since it vanishes on the image and has this bidegree.

Consequently on the pencil, \(\mathcal F\) is the pushforward of \(\mathcal O_C(b,0)\) to \(\mathbb P^1_t\). This follows by pushing the defining sequence for the hypersurface and using \(b\ge m\) for vanishing of higher cohomology on the \(x\)-line. Write the splitting on \(\mathbb P^1_t\) as \(\bigoplus_{i=1}^m \mathcal O(e_i)\). We have \(\sum_i e_i=d\). A nonzero section of \(\mathcal F(-n)\) pulls back, through \(E\to C\), to a nonzero section of degree \(2b-mn\) on \(E\). That degree cannot be negative. Therefore \(\max e_i\le\lfloor 2b/m\rfloor\). If \(m\mid 2b\) and \((2b/m)R\ne O\), the corresponding degree-zero pullback is nontrivial and the upper bound tightens by one. Indeed its class is the class of \(2bO-n((m-1)O+R)\).

Take a pencil not contained in the boundary, with coordinate \(z\) on its affine monic chart. Row-reduce \(R_b(z)\) over \(k[z]\). If leading row coefficient vectors are dependent, cancel one of the highest-degree participating rows using monomial multiples of the others. This is a unimodular elementary row change and strictly reduces the sum of row degrees. When the leading vectors are independent, homogenized rows give a basis of the row bundle \(G\) at infinity, and they are already a basis at every finite point because the applied changes are unimodular. Their degrees are therefore exactly the \(e_i\). Conversely any unimodular polynomial change has sum of maximal row degree bounds at least \(d\), by its determinant section or the maximal minors. This gives the stated pencil bounds.

## 3. Construction and comparison costs

Build \(R_b\) by repeatedly multiplying by \(X\) in the monic quotient ring. On the pencil its coefficients have degree at most \(d\) in \(z\). Classical dense arithmetic uses \(O(bmd)\) field operations here, because the norm coefficients in \(z\) are quadratic. There are at most \(md\) degree-reduction steps. Recomputing the leading coefficient dependence naively costs \(O(m^2b)\) per step, and applying a row operation costs \(O(mbd)\). The change of basis is given by the first \(m\) columns of the resulting matrix, so it does not require separate degree tracking. The row output uses at most \(m(b+1)(1+\max e_i)\) field coefficients. This constructs a certificate basis on a pencil without enumerating roots. It does not locate a pencil through a witness or solve the full multivariate search.

## 4. Multivariate obstruction at the exact average

Suppose \(m\mid d\) and let \(e=d/m\). A polynomial unimodular row basis on the full affine chart with row degree at most \(e\) would homogenize to \(m\) global sections of \(G(e)\). Their determinant is a degree-zero section of \(\det G(e)\), nonzero on the affine chart, so it is nowhere zero. This would trivialize \(G(e)\). But the exact sequence gives
\[
c_2(G(e)) =
\left(2r(r+1)-2r(m-1)e+\binom m2e^2\right)H^2
=2r(1+r/m)H^2\ne0.
\]
The last class is nonzero for \(m\ge3\). Thus no such basis attains the integral average on the full chart. Larger degrees, methods with auxiliary variables, and costs of locating sufficient pencils remain open.

The norm and residue input are from the preceding drafts. Polynomial row-reduced bases, vector-bundle splitting on the projective line, and Chern classes are classical. The result applies those tools to the target-conditioned norm quotient. Publication priority remains unverified. [Semaev norm](https://github.com/isogeny-labs/crypto/pull/7869) · [Projection pole](https://github.com/isogeny-labs/crypto/pull/7885).

## Exact replay

The dependency-free Rust checker selects four deterministic basepoint-free pencils over the synthetic model \(y^2=x^3+x+1\) with target \((0,1)\). A coprimality check of the two endpoint norms certifies basepoint freeness. It builds \(R_b\) by multiplication in the monic quotient and row-reduces by the algorithm above, without any roots as input. Across 36 arity/base cases it verifies the certificate transformation and its invertibility at every affine field point of each pencil. For split norm specializations it also constructs exact squarefree hit/miss pairs and compares with independent monic division. The measured maximum equals \(\lceil d/m\rceil\) in all 36 cases. At \(m=6,b=14\), it drops from 18 to 3. [pcc:unverified] [Pencil results](replay.csv).

The multivariate diagnostic constructs the full homogeneous coefficient matrix for \(H^0(G(e))\) at the integral average in four small cases and solves its kernel exactly. In these fixtures the kernel itself is zero. The general Chern argument proves that there is no full basis at that degree. It allows nonzero rows in other parameters. [pcc:unverified] [Multivariate results](multivariate.csv).

    rustc --edition 2021 -C opt-level=3 -C overflow-checks=yes -D warnings replay.rs -o /tmp/semaev-pencil
    /tmp/semaev-pencil > /tmp/semaev-pencil.csv
    /tmp/semaev-pencil --global > /tmp/semaev-pencil-global.csv
    diff -u replay.csv /tmp/semaev-pencil.csv
    diff -u multivariate.csv /tmp/semaev-pencil-global.csv

![Maximum raw coefficient degree before and after root-free polynomial row reduction on the six-summand fixture.](regularity.svg)

