# When closed places can connect relation rows

Status: research note and finite synthetic controls. [pcc:unverified]

A hyperelliptic pencil in genus 2, 3 or 4 can reuse only a bounded number of nonrational places after identifying the two sheets up to sign. The bound is independent of the field size. On a plane quartic a nonrational point belongs to at most one rational line. A conic can reuse those places. Over F₇ the witness below increases relation rank from 6 to 7 modulo a prime dividing the toy Jacobian order, even against all rationally supported line sections including tangents.

These are statements about divisor relations before target descent. The source search was bounded, and literature priority and end-to-end cost remain open.

## Plane quartic lines and conics

Let C be a smooth plane quartic over a finite field k. If two distinct k-lines both contain a geometric point, that point is their k-rational intersection. Thus a place of degree greater than one belongs to at most one k-line. In degree two, it belongs to exactly one. The line through its two conjugates is Frobenius-stable and hence defined over k.

Consequently, over the integers or a scalar field in which the intersection multiplicities survive, any combination of distinct line-section rows that cancels all nonrational places uses only rationally supported lines. The same applies to differences of lines after expanding into net coefficients on the original sections. A reference line can cancel algebraically, but its private place cannot connect two other lines. This statement uses exact curve places as columns. It leaves open quotient maps that identify distinct places, and mixed rows supplied by nonlinear sections or target descent.

A degree-two place Z has a canonical secant complement A_Z. If the line through Z is L_Z, then the section of L_Z is Z+A_Z, of degree four. If A_Z is rationally supported, any occurrence of Z in a principal relation can be replaced by K−A_Z, with K represented by a chosen rationally split line section. A direct construction uses a conic N with section Z₁+Z₂+Z₃+U, where the Zᵢ have degree two and U is a rational pair. Then

    div((N H)/(L_Z₁ L_Z₂ L_Z₃)) = U + D_H − A_Z₁ − A_Z₂ − A_Z₃,

where H is the reference line and D_H is its section. This supplies a rationally supported row even when the conic itself has six nonrational geometric points. For a search anchored at two known quadratic places, the product L_Z₁ L_Z₂ is a member of the conic pencil whenever the four incidence constraints are independent. It provides a reference with exactly known residual.

### Exact witnesses and tangent control

The verifier uses X⁴+XZ³+Y³Z+YZ³+bZ⁴=0. For each displayed fixture the finite cubic projection has squarefree discriminant and the unique point at infinity is smooth. Point counts over k, its quadratic extension, and its cubic extension give the Jacobian order by Newton identities. Ranks are computed modulo a prime with valuation one in that order.

| Field, b | Point counts | #J | Prime | All rationally supported lines | After the conic |
|---|---:|---:|---:|---:|---:|
| F₇, 3 | 9, 69, 315 | 474 | 79 | 6 | 7 |
| F₁₃, 0 | 19, 179, 2182 | 3324 | 277 | 17 | 17 |

Over F₇ the smooth conic with coefficients (2,0,1,4,6,6) in the basis (X²,XY,XZ,Y²,YZ,Z²) meets C in eight distinct geometric points of type 2+2+2+1+1. Each quadratic place has a distinct rational pair as its complement. Bézout's theorem certifies that the lines and conic used in the witness have no further intersections. Polynomial restriction and repeated root division enumerate every rationally supported line section with its multiplicities. The verified rational row is outside the span of all their differences. The F₇ fixture was selected by a bounded search over b, and the rank computation uses the exact fixture.

The initial F₁₃ witness raises rank from 12 to 13 against the restricted baseline of four-distinct-point line sections. Allowing rational tangent and other repeated-support sections raises the line baseline to 17 and absorbs that conic row. This control shows why the multiplicity-aware baseline matters. The respective counts of quadratic places with distinct rational complements are 17 of 30 and 57 of 80.

## Hyperelliptic pencils in genera 2–4

Let C be the smooth odd-degree model y²=f(x) over a finite field k of odd characteristic, with deg f=2g+1 and f squarefree. Consider the pencil y−v−tu for t in k, where u has degree g, v has degree less than g and gcd(u,f)=1. The usual fixed unramified Mumford support is a special case with v²≡f mod u. In that case gcd(u,v)=1 follows automatically. For the general pencil below assume gcd(u,v)=1 explicitly. Omit fixed support above u=0, infinity and ramified places.

For a closed place above x=α with y=β, its unique possible parameter is t=(β−v(α))/u(α). The involuted place has possible parameter t′=(−β−v(α))/u(α). If one parameter is rational, the other is rational precisely when v(α)/u(α) is rational. For a signed recurrence both

    h(α) = v(α)/u(α),       j(α) = f(α)/u(α)²

must be rational, with j(α) a nonzero square in k. Conversely these conditions give both distinct rational parameters and t+t′=−2h(α).

### Field-independent bound

Let d range over the degrees of the distinct nonrational abscissae, counted once per Frobenius orbit, that give signed recurrences in this pencil. Then

    Σ d(d−1) ≤ 4g(g−1).

In particular at most 2g(g−1) degree-two places, counted up to the involution, recur. The bounds for g=2,3,4 are respectively 4, 12 and 24. If u is squarefree they improve to 2, 6 and 12.

**Proof.** Work over an algebraic closure. The rational maps h and j on P¹ have degrees g and 2g+1 by the coprimality hypotheses. The degree of their joint map onto its image divides both degrees, by the extension-degree tower law. Hence the joint map is birational. In P¹×P¹, the equality divisors h(s)=h(t) and j(s)=j(t) contain the diagonal. Removing one diagonal from each leaves bidegrees (g−1,g−1) and (2g,2g). The residual divisors share no component off the diagonal by birationality. A component dominating neither factor would have dimension zero. A vertical or horizontal component is impossible because both maps are nonconstant. A common diagonal component would mean that both maps are inseparable, which is excluded by their coprime degrees. Their intersection number is therefore 4g(g−1).

If α has degree d and both h(α) and j(α) are rational, each of the d(d−1) ordered pairs of distinct Frobenius conjugates lies in the residual intersection. Distinct abscissa orbits contribute disjoint sets of pairs. For each such abscissa there is at most one pair of nonramified places up to sign. This proves the bound. If u is squarefree, the g simple poles of h are double poles of j. Each ordered pair of distinct poles contributes intersection multiplicity at least two. Indeed the local equalities use 1/h and 1/j. The first is a smooth graph and the second has order at least two along it. These g(g−1) ordered pole pairs consume at least 2g(g−1) of the intersection budget separately from the abscissae in the assertion.

This also bounds the dimension of recombinations of nonsmooth rows **within one pencil** using only cancellation of nonrational columns. Assume the columns are exact places identified up to the involution and the elimination modulus preserves their nonzero multiplicities. A private nonrational column forces its row coefficient to zero. A shared column pins the coefficient of one row to a nonzero multiple of the coefficient of the other. Any connected component containing a surviving nonsmooth row therefore has at least one shared column and at most one free coefficient. Fully rational rows and recurrence between different pencils lie outside that bound.

The verifier enumerates 72 admissible pencils over seven odd prime fields, with u=x^g+a, v=x+b and f=v²+u(x^(g+1)+ax+b) for a,b∈{1,2}, retaining squarefree f coprime to u. Across genera 2, 3, and 4 respectively it finds 6, 3, and 11 degree-two signed recurrences. The largest per pencil is 1, 1, and 2. For each ordinary quadratic abscissa it compares direct evaluation at every parameter with the rational joint-fibre criterion. The finite check covers degree-two places. The proof covers higher degrees as well.

## How this changes the lead assessment

- The lab's quartic double-large-prime experiment collected 512 split partial rows with zero residual-cancelling combinations. Its residual columns were rational. The separate cubic-bicontact study found 9,753 private residual places across its two arms. For exact quadratic columns, the uniqueness result rules out collecting more distinct lines as a way to make those columns recur. The F₇ conic witness closes a row via three secants and adds one independent relation. Acquisition cost and rank yield over larger fields remain open. [Double-large-prime report](https://github.com/isogeny-labs/crypto/blob/64ce78e18f5e42b0ef25bac87941b07860d984ea/research/p192_quartic_large_prime_20261129/REPORT.md) · [Conic proposals](https://github.com/isogeny-labs/crypto/blob/64ce78e18f5e42b0ef25bac87941b07860d984ea/research/p192_quartic_fiber_degree2_20261130/NEXT_LEADS.md) · [Cubic-bicontact report](https://github.com/isogeny-labs/crypto/blob/64ce78e18f5e42b0ef25bac87941b07860d984ea/research/p192_quartic_cubic_bicontact_20261209/REPORT.md)
- The lab's genus-2–4 residual-span bridge compares rows across different interpolants and proves a span identity with higher-pole functions. The bound here addresses a narrower cost question for a single fixed support and applies to each supported genus. A scaled collection cannot rely on growing internal degree-two recurrence in one such pencil. Multiple fixed supports or a different row family can still generate large-prime closures. The existing affine two-parameter pencil study already identifies its residuals with ordinary group-law composition and reduction. [Residual-span bridge](https://github.com/isogeny-labs/crypto/blob/64ce78e18f5e42b0ef25bac87941b07860d984ea/research/hec_degree2_lp_20261116/GENERAL-SPAN.md) · [Affine-pencil results](https://github.com/isogeny-labs/crypto/blob/64ce78e18f5e42b0ef25bac87941b07860d984ea/research/hec_affine_pencil_20261115/RESULTS.md)

Run python -B verify_closed_places.py in this directory for the finite checks. The script uses Python and SymPy. No source or target discrete logarithms or timings were computed.
