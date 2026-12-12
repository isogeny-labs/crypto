# Recovering large-degree collisions from the fixed classes

Status: research note and finite synthetic controls. [pcc:unverified]

The highest-degree collisions in the fixed-support hyperelliptic pencils studied here can be recovered directly from one Jacobian difference and a bounded list of partitions. In genus 4 this covers both degree-three and degree-four collisions with rational remainders and distinct abscissae. On a plane quartic, two jointly birational complete conic pencils can share at most one cubic place and no quartic place in their residual divisors. These are relation-stage results for the stated families.

## Hyperelliptic recovery by reduction

Use a smooth odd model y²=f(x) of genus g over an odd finite field, with rational infinity O. Write Dᵢ for the effective degree-g fixed divisor of the i-th pencil and uᵢ,vᵢ for its full-degree Mumford data. Assume uᵢ is coprime to f. The finite member with parameter tᵢ has zero divisor Dᵢ+E+Rᵢ when its residual divisor consists of a shared degree-d closed place E and a rationally supported remainder Rᵢ of degree r=g+1−d. This section comes from y−vᵢ−tᵢuᵢ and has pole divisor (2g+1)O. If the second occurrence uses the hyperelliptic involution, invert that pencil first.

Taking the quotient of the two functions gives

    [D₁−D₂] = [R₂−R₁] = [R₂+ι(R₁)−2rO].

Suppose all remainder points are nonramified and their 2r abscissae are distinct across both remainders. Also assume each remainder avoids the fixed divisor of its own pencil. If 2r≤g, the effective divisor R₂+ι(R₁) is the unique reduced representative of this difference. One Jacobian difference therefore gives all candidate pairs of remainders. Partition its 2r labeled points into two groups of size r and invert the points assigned to R₁. There are at most binom(2r,r) partitions.

For each partition, one point (a,b) in each remainder determines its parameter tᵢ=(b−vᵢ(a))/uᵢ(a). Check every point of its remainder, divide f−(vᵢ+tᵢuᵢ)² by the fixed uᵢ and the remaining rational factors, and check that both irreducible quotients and both ordinates agree. The partition procedure yields every collision in this domain. A different reduced degree or a nonsplit reduced representative rejects this domain immediately. If remainders share abscissae or if 2r>g, the displayed identity still holds, but this recovery argument can lose the original partition.

| Genus | Shared degree | Rational remainder per pencil | Maximum partitions from one difference |
|---|---|---|---:|
| 2 | 2 | 1 | 2 |
| 3 | 3 | 1 | 2 |
| 4 | 3 | 2 | 6 |
| 4 | 4 | 1 | 2 |

This bypasses the implicit image and singularity solve for the listed cases. It also shows that the corresponding rational relation in the fixed classes is already represented by their reduced difference. The remaining filter concerns whether those rational points arise in the chosen pencils with one identical irreducible place. Genus-3 and genus-4 degree-two collisions fall outside the partition argument.

### Exact replay

The synthetic verifier selects positive examples using a shared-place construction and tests the complete set of eligible finite parameters for each resulting pair. It compares the exhaustive result with Mumford composition and reduction followed by partitioning. Both methods recover two rows for degree two in genus 2 over F₁₃, one for degree three in genus 3 over F₁₃, one for degree three in genus 4 over F₁₃, and one for degree four in genus 4 over F₁₁. The test implementation uses disjoint fixed supports for direct CRT composition and avoids repeated abscissae in the remainders. The algebraic statement uses the ordinary Jacobian difference and also applies when the fixed supports overlap. The selected positive examples do not estimate incidence rates.

## Quartic conic pencils

For a smooth plane quartic C, let Bᵢ be a degree-four fixed divisor imposing four independent conditions on conics. The residual line bundle is Lᵢ=2K−Bᵢ. Assume the pencil has no further fixed divisor. The restriction of plane conics to C is the complete six-dimensional space of sections of 2K, so the residual pencil is complete with exactly two sections.

If L₁ and L₂ are isomorphic, their complete pencil maps differ by a projective change of parameter. Their joint map then has degree four. Therefore a jointly birational pair has distinct residual line bundles and B₁−B₂ is nontrivial in the Jacobian.

- If a degree-four place is shared, it is the full residual divisor in both pencils, which would identify L₁ with L₂.
- If a degree-three place E is shared, the residual fibres are E+P₁ and E+P₂ for rational points Pᵢ, and [B₁−B₂]=[P₂−P₁]. A nontrivial difference of two points on a smooth plane quartic uniquely determines the ordered pair if it exists. Indeed, two representations give linearly equivalent effective degree-two divisors after rearranging. A smooth plane quartic has no degree-two pencil, so the two divisors coincide. The nontrivial difference rules out both differences being zero. The rational remainder in each pencil specifies its unique fibre, hence there is at most one shared E.

Over F₇ the verifier reuses the complete conic pencils with the common-simple-pole criterion. It enumerates the 102 cubic places on the synthetic quartic through F₇³ and checks their memberships. Among 49,466 qualified pairs it finds 892 cubic matches, with at most one per pair. This is a single-curve incidence census. The absence of degree-four matches follows from the proof and was not tested by extension enumeration.

## Upper bound for uniform independent fixed-class pairs

For a residual degree s, let r=s−d. Every shared degree-d place with rational remainders determines an ordered pair of fixed classes via the triple (E,R₁,R₂) and the common ambient section class. The number of such triples is at most

    number of degree-d places · binom(#C(k)+r−1,r)².

By the Weil bounds this is O(q^(d+2r)) at fixed genus and degree. For independent fixed classes drawn uniformly from the entire degree-class torsor over a field of q elements, divide by #J(k)². With s=g+1 in the hyperelliptic case and s=4 for a genus-3 quartic, both give a probability upper bound O(q^(2−d)). This includes no assumption that the selected representatives produce valid pencils, which can only restrict the event. The bound does not cover fixed classes sampled from a small subgroup, consecutive correlated classes, adaptive supports, or quotient identifications. It explains why higher-degree closures cannot supply a constant fraction of pairs in the uniform model.

## Relation to the repository leads

The Isogeny Labs residual-span bridge compares relations obtained by interpolating g+1 rational anchors and identifies complete-residual collisions with higher-pole functions. The present calculation concerns a pair of fixed degree-g pencils and which rational rows can be recovered from their difference before searching for an irreducible residual. In the tested top-degree cases the difference is a cheaper algebraic description of the candidate row, with no measured complete-pipeline comparison. The quartic statement applies to the proposed two-place complete conic pencils. It does not constrain higher-degree incomplete linear systems or the distinct-place identifications made by a transfer map. [Residual-span derivation](https://github.com/isogeny-labs/crypto/blob/d6d22258a398740c726c623dafc6a6a273b50fcc/research/hec_degree2_lp_20261116/GENERAL-SPAN.md) · [Two-place conic proposals](https://github.com/isogeny-labs/crypto/blob/64ce78e18f5e42b0ef25bac87941b07860d984ea/research/p192_quartic_fiber_degree2_20261130/NEXT_LEADS.md)

Run python -B verify_large_degree_rows.py in this directory. Literature priority and end-to-end discrete-log improvement remain open.
