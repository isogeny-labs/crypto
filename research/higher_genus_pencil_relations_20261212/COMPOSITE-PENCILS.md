# When two pencils share an elliptic quotient

Status: research note and finite synthetic controls. [pcc:unverified]

Degree-four pencils on a smooth plane quartic can escape the constant bound on shared quadratic places by factoring through the same elliptic quotient. In the explicit family below, the number of shared degree-two places is q/2+O(√q). This many recurrences can yield positive formal rank before projection. Every corresponding row has zero antisymmetric projection to the Prym of the double cover.

## Classification by the degree of the joint map

Let C be a smooth geometrically integral genus-three curve over a finite field k. For two degree-four maps a,b to P¹, let B be the normalization of the image of (a,b). The degree e of C→B divides four.

- For e=1, the joint image has bidegree (4,4). The genus-defect argument in [PENCIL-PAIR-BOUND.md](PENCIL-PAIR-BOUND.md) bounds the number of shared degree-two places by six.
- For e=4, both coordinate maps on B have degree one, and the two pencils differ by a projective change of parameter.
- For e=2, the image has bidegree (2,2) and arithmetic genus one, so B has genus zero or one. The double cover is separable. In characteristic two a purely inseparable map of degree two is the relative Frobenius up to isomorphism and preserves geometric genus, incompatible with the genus of B here. Genus zero gives the hyperelliptic double cover and is unavailable for a smooth plane quartic. Genus one gives a common elliptic quotient over k.

In the genus-one case the image itself is smooth, because the arithmetic and geometric genera both equal one. Thus the two parameter values are rational exactly when the point of B is rational. A nonrational place that lies in both rational fibres is then precisely an inert degree-two fibre above B(k). If b₀ is the number of rational branch values of the double cover, its count is exactly

    N_inert = (2 #B(k) − #C(k) − b₀)/2.

This follows by partitioning B(k) into split, inert and ramified values. Since the genera are fixed and b₀≤4 by Riemann–Hurwitz, the Weil bounds give N_inert=q/2+O(√q).

For hyperelliptic g=2 and g=4, maps of degrees g+1=3 and 5 have prime degree. Their joint map is either birational or the two maps differ by a projective change of parameter. For g=3 the above classification also applies to hyperelliptic curves with more general pencils. Distinct full-degree unramified Mumford pencils are jointly birational by the earlier pole argument. A common hyperelliptic quotient produces fibres all in the same divisor class.

## Explicit quartic and hyperelliptic families

Over odd characteristic with squarefree F(x)=x⁴+x+1, take the plane quartic

    C: Y⁴ = X⁴ + XZ³ + Z⁴.

It is smooth: in the affine chart, a singular point would have y=0 at a multiple root of F, and at infinity the Y derivative is nonzero. The deck involution changes the sign of Y. The quotient is E: w²=F(x), with pullback w=y². Set s=w−x² and t=w+x². On E each map has degree two. It has a double pole at one of the two infinities and a zero at the other. Their joint values recover w and x² from their sum and difference, then recover x=w²−(x²)²−1. Thus the two degree-four maps on C share precisely the quotient E.

Each gives a complete degree-four pencil on C. To see this, a canonical pencil on a plane quartic is a ratio of two linear forms. If such a ratio is invariant under Y↦−Y, clearing the denominator gives a quadratic identity on C and hence an identity on the plane. The two independent linear forms must therefore be eigenvectors with the same eigenvalue. They both lie in the span of X and Z, so the ratio is a function of x. Neither s nor t is a function of x. The degree-four bundles of s and t are therefore noncanonical and have exactly two sections by Riemann–Roch.

The same pencils can be represented by conics through two distinct degree-two places. For ε=±1 fix a nonzero value c of w+εx² such that its elliptic fibre consists of two rational points with inert preimages. The corresponding four geometric points of C have two x-coordinates and no three are collinear. They impose four independent conic conditions. The two conics

    D = Y² + εX² − cZ²
    N = XZ + Z² − cY² + εcX²

span this pencil. On C their ratio is w−εx², by multiplying (w+εx²−c)(w−εx²) and using w²−x⁴=x+1. The four points form the complete fixed divisor since the ratio has degree four and the conic sections have degree eight.

There is also a genus-three hyperelliptic control H: y²=x⁸+x²+1 with map (x,y)↦(x²,y) to the same E. Pulling back s and t again gives a pair with joint degree two. Its deck involution changes the sign of x. This is an even-degree model and does not use the unramified odd-model pencils of the preceding study.

## Why geometric reuse does not give Prym rank

For a separable double cover π with deck involution σ, each residual section of either composite pencil is a pullback of a divisor on the quotient. For every rational split fibre, the two points P and σ(P) therefore occur with equal multiplicity. Each inert place is itself a whole fibre. Ramified fibres have the corresponding doubled multiplicity. The same invariance holds for differences and every linear combination, including those that cancel all nonrational terms.

The divisor operator 1−σ kills these rows before linear algebra. On the Jacobian, pullback after norm is 1+σ and norm after pullback is [2]. Over odd-order scalars the invariant part is the elliptic factor and the anti-invariant projection is the Prym part. The formal relation rank after that projection is zero. Positive rank before projection can contribute to the elliptic component. Collectors that combine these pencils with other, non-invariant sections remain open.

## Exact synthetic replay

The verifier independently counts both sides of the cover formula on ten small prime fields. For q=251 the quartic and elliptic quotient each have 256 rational points and the quartic cover has 127 inert fibres. The hyperelliptic control over the same field has 126. On F₁₁, F₁₇ and F₁₉ it constructs both conic pencils from two distinct degree-two fixed places and checks the conic parameters and complete simple residual sections in the quadratic extension.

| Field | Shared quadratic places outside fixed support | Complete invariant sections checked | Rationally supported rank before projection mod 101 | Rank after 1−σ |
|---|---:|---:|---:|---:|
| F₁₁ | 3 | 14 | 3 | 0 |
| F₁₇ | 12 | 24 | 2 | 0 |
| F₁₉ | 9 | 24 | 7 | 0 |

The rank is the dimension of the rationally supported subspace of the span of the section differences. It equals the total rank minus the rank of the projection on nonrational columns. These are toy controls, with no scalar recovery or timing comparison.

## Repository assessment

The lab's existing bielliptic orbit work intentionally studies the elliptic norm projection, and its degree-two contact proposals use actual quartic divisor relations and distinguish geometric from projected collisions. The classification here identifies the exact mechanism that can give a field-sized supply of geometric collisions between two different degree-four pencils and why that supply disappears in the Prym projection. The source search was bounded and literature priority remains open. [Bielliptic orbit protocol](https://github.com/isogeny-labs/crypto/blob/d6d22258a398740c726c623dafc6a6a273b50fcc/research/g2plus_leads_20261116/L12_bielliptic_quartic_orbits/PROTOCOL.md) · [Two-place conic proposals](https://github.com/isogeny-labs/crypto/blob/d6d22258a398740c726c623dafc6a6a273b50fcc/research/p192_quartic_fiber_degree2_20261130/NEXT_LEADS.md)

Run python -B verify_composite_pencils.py from this directory. It uses Python and SymPy.
