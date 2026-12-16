# Complete finite replay of the quartic norm chart

Status: research note and finite synthetic controls. [pcc:unverified]

Two independent enumerations agree on the valid split decompositions for three synthetic degree-three coordinate inputs. This closes the finite six-cubic chart check begun in the factor-curve note. It also gives a projective degree argument that treats hyperelliptic genera 2–4 and quartics together.

## Complete search in the finite chart

For the quartic over \(K=\mathbb F_{p^2}\), a degree-three auxiliary divisor \(D'\) is given by its three points with distinct abscissae. The checker uses those coordinates to construct the normalized affine space of functions in \(\mathcal L(9O-D')\). It does not use a known split decomposition in the coefficient search.

For a function in that space, its norm divided by the projected auxiliary divisor gives a monic polynomial \(W\) of degree six. At six distinct rational abscissae outside the auxiliary support, test whether \(W(a)\) belongs to \(\mathbb F_p\). The imaginary part of \(W\) has degree at most five, so the six tests are exactly equivalent to checking that every coefficient of \(W\) is in \(\mathbb F_p\). This allows exact early rejection without reconstructing \(W\) for every candidate. The checker enumerates all \(p^6\) normalized coefficient vectors and explicitly reconstructs the residual polynomial for each survivor.

A surviving norm must have six distinct rational roots away from the auxiliary divisor. The checker recovers each ordinate on the original quartic and verifies the incidence with the normalized function. It then independently enumerates all six-place subsets of the finite factor curve with distinct abscissae, checks the same divisor identity by direct linear equations in \(\mathcal L(9O)\), and compares the complete sets of accepted decompositions.

| Base field and fixture | Normalized vectors | Rational norm polynomials | Distinct split decompositions | Independent subsets |
|---|---:|---:|---:|---:|
| F₁₃, independently chosen coordinates | 4,826,809 | 2 | 0 | 19 |
| F₁₇, independently chosen coordinates | 24,137,569 | 1 | 0 | 14,374 |
| F₁₇, planted control | 24,137,569 | 3 | 1 | 14,374 |

The independent coordinate fixtures use the lexicographically first noncollinear triple with distinct abscissae outside the base field. The planted control uses the previously constructed positive witness. The single accepted solution is simple by the exact six-parameter Jacobian rank check. The independently selected zero cases show that a rational norm polynomial alone is insufficient for a split decomposition. This search is exhaustive at these toy field sizes. It supplies no scaling claim.

## Projective degree and the generic boundary

Consider the two conjugate curves over an algebraic closure, with separable degree-\(m\) maps totally ramified over infinity. Choose effective degree-\(g\) auxiliary divisors \(D'_1,D'_2\) in the two negative-target classes. Each space \(\mathcal L(3gO_i-D'_i)\) has dimension \(g+1\). A projective section represents an effective residual divisor of degree \(2g\). Pushing that divisor to the common projective line defines a morphism from its \(\mathbb P^g\) to \(\operatorname{Sym}^{2g}\mathbb P^1=\mathbb P^{2g}\).

In coordinates this morphism takes the norm of a section, divides the known pushed auxiliary divisor, and homogenizes to degree \(2g\). Its coefficients are homogeneous of degree \(m\) in the section parameters. A nonzero function in the curve field has a nonzero norm, so the morphism has no basepoint. The two projective norm maps pull back the diagonal of \(\mathbb P^{2g}\times\mathbb P^{2g}\). The degree of a proper intersection is \(m^{2g}\): of the terms in the diagonal class, only \(H_1^g H_2^g\) can contribute on \(\mathbb P^g\times\mathbb P^g\).

Any geometric point of this intersection describes two residual divisors with the same pushed multiset of abscissae. Match their points over each abscissa, with multiplicity, and lift the matched points to the normalization of the fibre product. This produces a degree-\(2g\) effective divisor above the target. The locus of such divisors having an infinite, ramified or repeated abscissa is proper in \(\operatorname{Sym}^{2g}X\). Its dimension is at most \(2g-1\), so its image under addition misses a generic target. The earlier norm-map argument proves that the addition map is generically finite and separable. It follows that the projective diagonal pullback is proper on generic targets and the boundary contributes no generic solutions.

For a quartic, \(m=3\) and \(g=3\), giving six cubics and degree \(729\). For odd-model hyperelliptic curves, \(m=2\) and the corresponding normalized norm chart gives \(2g\) quadratics with generic degrees \(16,64,256\). These are geometric degrees over an algebraic closure. The finite-field replay distinguishes rational solutions of the equations from those with a split residual fibre.

## Reproduction and scope

Run python -B verify_quartic_chart_replay.py from this directory. The script uses Python, NumPy and SymPy. The inversion stage takes auxiliary divisor coordinates on synthetic quartics and returns decompositions in a small factor curve. It has no scalar recovery stage. Literature priority, a scalable solver on larger fields, useful relation yield at scale, and a complete cost comparison remain open. [Factor-curve degree and norm identity](EXTENSION-FACTOR-CURVE.md)
