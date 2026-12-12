# Certifying full rational-place relation rank

Status: research note and finite synthetic controls. [pcc:unverified]

A point count and a prime divisor of the Jacobian order give an exact rank threshold for rational-place relation matrices. Nine of ten qualifying plane quartic models reach that threshold using rational line sections. The exception is the earlier F₇ example where a conic adds the missing relation. The hyperelliptic checks reach the threshold in each genus from two through four, with model-dependent deficiencies in the tested relation families.

## Rank certificate without logarithms

Let C/k have positive genus and a rational base point O. Write N=#C(k), and suppose #J(k)=hℓ with ℓ an odd prime and ℓ∤h. Assume N>h.

The Abel–Jacobi map P↦[P−O] injects C(k) into J(k). An equality for distinct points would give a rational function with one simple pole, hence a degree-one map to P¹. Multiplication by h on J(k) has image of order ℓ and kernel of size h. The N rational-point images therefore cannot all be in that kernel.

On the N-dimensional formal rational-point space, the coefficient sum and the subgroup projection of [P−O] are independent linear forms. The second is nonzero and vanishes on the column of O, while the first has value one there. Every rationally supported principal-divisor row lies in their common kernel of dimension N−2. Therefore a checked row matrix of rank N−2 spans the entire space of degree-zero rational-place relations modulo the prime-order projection. No nonzero test logarithm or group scalar multiplication is needed to certify this threshold.

On an odd-model hyperelliptic curve with Weierstrass base point O, identify the two nonbranch sheets with opposite signs. A rational branch-point column contributes zero because its class relative to O has order dividing two. If there are M rational nonbranch conjugate pairs, the folded projection is nonzero by the same argument and its kernel has dimension M−1. Rank M−1 certifies the full folded relation space.

If a family has reached the threshold, additional rationally supported principal rows can change which basis is available and its cost, while the rank is fixed. A deficit shows room for new rows. It gives no guarantee that a proposed family supplies them. Neither threshold addresses relations with unresolved nonrational columns or arbitrary target descent.

## Exact line enumeration and on-demand pencils

For a smooth plane quartic, every rationally supported line section either contains two distinct rational curve points or is the tangent at its only point of support. Enumerate the lines through rational point pairs and all rational tangents. An intersection at a nontangent point has multiplicity one. At each tangency the verifier restricts the homogeneous polynomial along the line and computes its exact order at that point. A line is rationally supported precisely when these rational multiplicities total four, by Bézout.

This examines at most binom(N,2)+N distinct candidate lines, using only the rational points and a local tangency calculation. It can also operate one pencil at a time, forming candidate lines from one anchor paired with each other point and adding that anchor's tangent. The verifier uses this on-demand version to stop at the rank threshold under one deterministic shuffled anchor order in each model. A separate global pass enumerates all candidate lines. On the F₇ and F₁₃ models a third pass restricts every rational line and independently factors off its rational roots, including multiplicities and infinity. The resulting complete section sets agree exactly.

There is a conditional field-size bound for column coverage. Suppose every rational anchor of C has geometric S₃ monodromy for its projection. The earlier pencil count gives at least (q−20√q−35)/2 choices of other anchor that share a fully split distinct-point line with each fixed point. For q≥10,000 this is at least one third of N by Hasse–Weil. Thus T independent uniform anchors miss at least one point with probability at most N(2/3)^T. This proves a logarithmic upper bound for coverage in that regime. Linear dependencies can persist after every column appears. [Exact pencil count](RESEARCH.md#exact-yield-of-one-quartic-pencil)

### Quartic results

The panel uses X⁴+XZ³+Y³Z+YZ³+bZ⁴=0 with b∈{0,1,3} over seven primes from 7 through 61. All 21 models passed the squarefree finite-discriminant check. The verifier counts points over the first three extensions and uses Newton identities to compute #J. Ten models have an odd prime of valuation one meeting N>h. The output retains the field, shift, order, prime, relation counts and ranks for each qualifying model.

- Distinct-point line differences attain rank N−2 on five of the ten models. Including rational tangent sections increases that to nine.
- On the exceptional F₇ model with b=3, N=9 and #J=474=6·79. Its full rational line rank is 6 out of the maximum 7. The earlier conic witness increases rank to 7 modulo 79, which certifies the entire rational relation space in this case.
- The on-demand prefix reaches the threshold on all nine models for which the global line family reaches it. It uses 6–17 anchors and 7–52 distinct line sections. For example over F₄₃ with b=3 it reaches rank 43 using seven anchors and 46 of the 100 globally available rational line sections.

These are counts on the selected model rows. The anchor prefix is a single deterministic order per model, with no claim about the distribution of stopping times or comparison of implementation costs. [Earlier conic witness](CLOSED-PLACE-RELATIONS.md#exact-witnesses-and-tangent-control)

### Hyperelliptic results

The verifier checks y²=x^(2g+1)+ax+b for g∈{2,3,4}, a∈{1,2,3}, b∈{0,1,2,3,4}, and p∈{5,13,17}. Point counts through extension degree g give #J. There are 126 smooth model rows and 38 that qualify for the rank threshold.

The base family interpolates y−h with deg h≤g through g+1 nonbranch rational places at distinct abscissae. It retains full rational factorization of f−h² with multiplicities and folds ordinates by sign. On deficient models it also tries deg h=g+1 through g+2 such places, changing the pole order from 2g+1 to 2g+2. Both families use only principal zero divisors.

| Genus | Qualifying models | Full rank from base family | Full rank after higher-pole rows |
|---|---:|---:|---:|
| 2 | 24 | 12 | 13 |
| 3 | 7 | 5 | 6 |
| 4 | 7 | 3 | 3 |

In genus 3, y²=x⁷+2x over F₁₃ has no base-family rows and reaches folded rank 5 with six higher-pole rows. In genus 4, y²=x⁹+3x+3 over F₁₇ rises from zero to rank 5 against threshold 7 using 19 higher-pole rows. Three genus-4 model rows with identical point and order data attain full rank, so the count of three does not imply three independent isogeny classes.

The tested anchor families exclude interpolation inputs with repeated abscissae, even though they retain repeated intersection points in the resulting row. Some models have too few nonbranch abscissae for either family. The panel concerns these row families and modular rank, with no scalar recovery or runtime comparison.

## Repository assessment

The lab's genus ladder carries complete end-to-end baselines and directly checks outputs in the source group. The finite rank certificate here supplies a narrower structural stopping condition and a way to test whether a new conic or higher-pole family actually enlarges the rational relation space. It leaves factor-base sizing, the cost of using the saturated space, and coordinate target descent open. Literature priority for this application of the point-count criterion remains unverified. [Genus ladder](https://github.com/isogeny-labs/crypto/blob/bc5438ace44b8f4c826092a0135a2b052d87b2e8/research/genus_ladder_20261114/RESULTS.md) · [Higher-pole residual bridge](https://github.com/isogeny-labs/crypto/blob/d6d22258a398740c726c623dafc6a6a273b50fcc/research/hec_degree2_lp_20261116/GENERAL-SPAN.md)

Run python -B verify_relation_saturation.py from this directory. The verifier uses Python and SymPy.
