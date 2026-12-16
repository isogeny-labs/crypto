# Shared nonrational places across pairs of pencils

Status: research note and finite synthetic controls. [pcc:unverified]

Distinct fixed-support hyperelliptic pencils in genera 2–4 share at most 2, 6 and 12 oriented degree-two places per pair, respectively, independently of field size. This holds even when their fixed supports overlap. For a pair of genus-3 quartic conic pencils with exactly one common simple pole, the corresponding bound is six. A construction from the singularities of the image finds the shared places of a hyperelliptic pencil pair without walking through its field-sized parameter grid.

## Bound from the image of two maps

Let C/k be a smooth geometrically integral projective curve of genus g and let a,b be nonconstant maps to P¹ of degrees m and n. Suppose the joint map (a,b) is birational onto its image D in P¹×P¹. Then

    Σ_P binom(deg(P), 2) ≤ (m−1)(n−1)−g,

where the sum is over nonrational closed places P of C whose two parameter values are both rational over k. In particular this bounds the number of shared oriented degree-two places.

Over an algebraic closure D has arithmetic genus (m−1)(n−1) by adjunction and normalization C. The sum of the local delta invariants is their genus difference. If P has degree d and both values are rational, its d Frobenius conjugates define d distinct branches over the same rational image point. On a curve in a smooth surface the delta invariant at a point is the sum of the individual branch invariants plus their pairwise intersection multiplicities. Thus these branches contribute at least binom(d,2). Distinct places over the same image point have disjoint branch sets, so the sum still bounds their total contribution.

One way to prove birationality is to exhibit a pair of coordinate values with exactly one common geometric preimage of multiplicity one in at least one coordinate map. On the normalization of D take the image of that preimage. Every preimage of this normalized point must lie above the specified coordinate pair, so there is just one. Its ramification index is one by the simple-coordinate hypothesis. The sum of ramification indices in that fibre is the degree of the map to the normalization.

## Hyperelliptic fixed supports

Let C have the odd-degree model y²=f(x), with f squarefree of degree 2g+1, g∈{2,3,4}, over a field of odd characteristic. Each full-degree fixed support is given by monic u of degree g and deg v<g, with u dividing f−v² and gcd(u,f)=1. The corresponding map is t=(y−v)/u. Its poles consist of the opposite-sheet support with total degree g and the Weierstrass point at infinity, where the pole is simple. Indeed, over each root of u the condition modulo its full multiplicity cancels the putative pole on the selected sheet, while y−v is a unit on the other sheet. The pole at infinity has order (2g+1)−2g=1. Consequently each map has degree g+1, and the only Weierstrass point among its poles is infinity.

The degree e of the map to the normalization of the joint image divides g+1.

- For g=2 and g=4, g+1 is prime. If e=g+1, both coordinate maps on the normalization have degree one. Thus the two pencils are related by a Möbius transformation. Since both have a pole at infinity on C, the transformation is affine. Comparing the coefficients of y forces equal monic denominators and slope one. The strict degree bound on v then forces translation zero and equal numerators.
- For g=3, e=4 gives the same conclusion. The extra possibility e=2 would give an involution of C fixing both functions. The hyperelliptic involution is central, so this second involution permutes Weierstrass points. It must preserve the pole set of each function and therefore fix infinity, its only Weierstrass pole. In odd characteristic the quotient by that involution has ramification index two at infinity, contrary to the simple pole of either function.

Thus two distinct fixed supports give a birational joint map. For opposite-sheet matches, use the second map composed with the hyperelliptic involution. The pole and degree arguments are identical, with affine equivalence now possible only for the same denominator and opposite numerator. Excluding these signed duplicates, the image bound is g(g−1) for each orientation, or at most 2g(g−1) shared labels when the two orientations are pooled.

For M distinct pencils with exact oriented columns, each reused nonrational column of multiplicity m across pencils supplies at least m−1 pair occurrences. Hence all cross-pencil nonrational cancellations together have at most binom(M,2)·g(g−1) dimensions contributed by nonsmooth rows. To see this, map coefficients of nonsmooth rows into the space of their contributions at nonrational columns. This map is injective if every such row has a nonzero nonrational coefficient. Each column with m incidences contributes a cancellation subspace of dimension m−1. The bound excludes fully rational rows and applies to scalar fields in which the relevant multiplicities survive. It leaves open adaptive selection of many supports and global sparse solving.

## Locating shared places from singular parameters

For either orientation the bidegree-(g+1,g+1) image equation H(t,s) can be found by linear algebra over k. Substitute the two pencil functions in a general polynomial of that bidegree, clear the fixed denominators, and expand in the basis 1,y using y²=f. Equate the coefficients of the resulting x-polynomials. The kernel is one-dimensional because the image is irreducible and has exactly the specified bidegree.

Every recurring nonrational place gives a singular image point at a pair of rational parameter values. Solve H=∂H/∂t=∂H/∂s=0 in the finite affine chart. For each pair (t,s), the candidate abscissae are the irreducible factors of

    gcd(v₁+t u₁−v₂−s u₂, f−(v₁+t u₁)²).

Remove factors over either fixed support, and recover the ordinate from v₁+t u₁. For the opposite orientation substitute (−s,−v₂) for (s,v₂) in the comparisons. Other parameter charts can be handled by reversing the relevant polynomials. The degrees and numbers of variables are bounded at fixed genus. Fixed-degree elimination and finite-field factorization thus give expected polynomial cost in log(q) per pair for these finite-chart collisions, with no parameter-grid scan in the construction. This is an asymptotic component bound, and the verifier also scans the small grid as a separate exact control. No wall-time advantage or complete DLP bound was measured.

The sparse incidence question remains after locating a collision. Several shared places can come from the same row pair, and a shared place between two rows does not cancel the remaining nonrational columns.

## Quartic conic pencils and finite checks

On a smooth plane quartic, a pencil of conics with four fixed geometric points on C and no further fixed point gives a degree-four pencil map after removing its fixed divisor. For two such pencils, choose a member of each as its pole fibre. If the two residual pole divisors intersect in a single simple point, the maps are jointly birational. The bound is then (4−1)²−3=6 quadratic places. This criterion also covers other degree-four pencil maps with that pole property. An arbitrary pair of conic pencils is outside this proof until birationality is checked.

The verifier compares exact quadratic-extension incidences on the following synthetic inputs.

| Surface | Pairs | Overlapping fixed-support pairs | Largest same-sign count | Largest opposite-sign count |
|---|---:|---:|---:|---:|
| Hyperelliptic genus 2 | 403 | 60 | 2 | 2 |
| Hyperelliptic genus 3 | 508 | 145 | 4 | 4 |
| Hyperelliptic genus 4 | 457 | 177 | 3 | 4 |
| Quartic conic pencils over F₇ | 49,466 | — | 5 | — |

The quartic pairs come from the single F₇ curve in the closed-place study. The pole conic in each pencil is smooth and has eight distinct geometric intersections with C. Two independent conics through those four fixed points have no further common point by Bézout, and the two compared residual sections have exactly one point in common. This certifies the pole criterion on each counted pair. Pairs can share a curve, a pencil, or a place, so these counts are exact incidences on the stated fixtures and do not estimate independent sampling probabilities.

In each hyperelliptic genus the implicit singularity method recovered exactly the quadratic matches found by direct extension-field enumeration on one overlapping and one disjoint pair. Duplicate-pencil controls had up to 25, 25 and 23 shared places, exceeding the bounds for distinct pairs. The checks cover degree two. The genus-defect argument also bounds higher-degree places.

## Repository implications

- The single-pencil and two-pencil bounds apply to geometric place keys. They neither explain the earlier quartic experiment with rational residuals nor rule out equal images under a transfer or quotient. A conic hierarchy that relies on in-pencil or cross-pencil geometric reuse can use the pole criterion to bound candidate recurrence before sparse elimination. [Quartic contact proposals](https://github.com/isogeny-labs/crypto/blob/64ce78e18f5e42b0ef25bac87941b07860d984ea/research/p192_quartic_fiber_degree2_20261130/NEXT_LEADS.md) · [Cubic bicontact result](https://github.com/isogeny-labs/crypto/blob/64ce78e18f5e42b0ef25bac87941b07860d984ea/research/p192_quartic_cubic_bicontact_20261209/REPORT.md)
- The Isogeny Labs residual-span work identifies complete-residual collisions with higher-pole functions. This result instead addresses which individual nonrational places can recur across two fixed-support pencils. The singularity method selects candidate collisions per pair without identifying or pricing the full space of useful relations. The reviewed sources did not establish literature priority for this application. [Residual-span derivation](https://github.com/isogeny-labs/crypto/blob/64ce78e18f5e42b0ef25bac87941b07860d984ea/research/hec_degree2_lp_20261116/GENERAL-SPAN.md) · [Hyperelliptic slope recurrence](https://github.com/isogeny-labs/crypto/blob/64ce78e18f5e42b0ef25bac87941b07860d984ea/research/hec_slope_recurrence_20261118/PROTOCOL.md)

Run python -B verify_pencil_pairs.py in this directory. The verifier uses Python and SymPy, and uses no discrete-log targets.
