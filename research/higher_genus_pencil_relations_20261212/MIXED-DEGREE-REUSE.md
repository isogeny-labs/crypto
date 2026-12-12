# Mixed-degree coset density and quadratic-place reuse

Status: research note and finite synthetic controls. [pcc:unverified]

The split-coset count extends to every squarefree degree-g factorization pattern on the odd-model hyperelliptic curves in scope and to every degree-three pattern on smooth plane quartics in characteristic greater than three. Fixing a quadratic place then gives a birthday-scale bound for independent draws and a separate trial budget that allows arbitrarily skewed accepted labels.

## Counting every squarefree pattern

Let A=J(F_q), let H≤A have index h, and let λ be a partition of g with m_d parts of degree d. Write

    c_λ = ∏_d (d^(m_d) m_d!)^(-1).

For the eligible representatives described below, the proportion of each coset of H with pattern λ is

    c_λ + O_g(q^(-1/2) + h q^(-g/2)).

The bound is uniform in the coset. In particular the limiting pattern weights for g=3 are 1/6 for 1+1+1, 1/2 for 1+2 and 1/3 for 3.

### Hyperelliptic curves

Use an odd model and retain only unramified places split over their degree-d abscissa. From each abscissa choose at most one of its two degree-d places. The resulting degree-g effective divisors are reduced and give distinct classes. Inert degree-d points above a degree-d/2 abscissa and ramified places are omitted. For each d their number is O_g(q^(d/2)). The number of eligible abscissae of degree d is therefore q^d/(2d)+O_g(q^(d/2)) by the Weil bounds and the closed-point count.

For a nontrivial class character χ, the sum of χ([P−dO]) over degree-d closed points P is O_g(q^(d/2)). Indeed, the coefficient of T^d in the logarithmic derivative T L′/L is the degree-d sum multiplied by d plus contributions from proper divisor degrees e of d. The L-function root bound gives O_g(q^(d/2)) for the whole coefficient. The proper divisor terms have e≤d/2 and satisfy the same order bound by the closed-point count. Omitting ramified and inert places preserves this estimate. [Class-character bound](COSET-DESCENT-DENSITY.md#the-class-character-bound)

For each eligible abscissa form the sum of the two character values above it. The first power sum of those weights is O_g(q^(d/2)); the j-th power sum for j≥2 is O_g(q^d), bounded by O_g(q^(dj/2)). Newton's identities bound the elementary symmetric polynomial of degree m_d by O_g(q^(d m_d/2)) when m_d>0. Taking the product over d gives the required O_g(q^(g/2)) nontrivial character estimate. For the trivial character, choosing m_d distinct abscissae and one of two sheets at each gives main term q^g c_λ with error O_g(q^(g−1/2)). Fourier projection to A/H and division by |H| give the claimed coset proportion.

### Plane quartics

All nonspecial squarefree effective degree-three divisors give distinct classes after subtracting 3O. For pattern 1+1+1 the all-divisor character sum is the elementary symmetric polynomial of degree three in the rational point weights. For 1+2 it is the product of the degree-one and degree-two character sums. For 3 it is the degree-three sum. Each is O(q^(3/2)) for nontrivial characters, and the unweighted counts have the indicated main terms.

The special divisors are exactly the squarefree triples cut out by a line after subtracting a residual rational point R. This remains true when the triple contains a nonrational place. For each geometric S₃ anchor R, projection from R gives q c_λ+O(√q) unramified fibres of pattern λ. This follows from the three S₃ indicators, which are linear combinations of the constant character, the number of fixed sheets and the sign, and the same point-count estimates on the quartic and discriminant double cover. Explicitly the transposition indicator is (1−sign)/2 and the 3-cycle indicator is (2−fixed+sign)/3. The bounded number of cyclic anchors contributes O(q) in total. The special-divisor weight at R is a constant canonical-class weight times χ([R−O])⁻¹. Summing against the uniform fibre counts gives O(q^(3/2)) for the special-divisor character contribution. Removing these divisors changes the unweighted totals by only O(q²). [Cyclic-anchor bound and discriminant calculation](COSET-DESCENT-DENSITY.md#quartic-split-nonspecial-triples)

## Conditioning on one degree-d place

Fix an eligible nonrational place E of degree d and let r=g−d. For hyperelliptic curves with r≥1, the number of representatives of type (d,1^r) that contain E and lie in a specified coset is

    2^r binom(M,r)/h + O_g(q^(r/2)),

where M is the number of nonbranch split rational abscissae. The rational tail uses distinct abscissae, which cannot coincide with the degree-d fixed abscissa. The same Newton estimate applies after multiplying by the character of E, which has absolute value one.

For a degree-two place on a quartic, fix its unique rational secant. A rational point P is an eligible completion precisely when it lies off that line. At most two rational points are excluded. The coset count is therefore #C(F_q)/h+O(√q) by the character sum bound. The errors in both statements are uniform over E.

Suppose h=o(q^(r/2)) and r≥1. Conditional on an independent uniform class draw having the required mixed pattern, its oriented label E is asymptotically uniform on the eligible oriented degree-d labels. For d=2 their count is M₂~q²/2. Two accepted draws collide with probability asymptotic to 1/M₂, and a first collision has birthday scale √M₂. More precisely, with n/√M₂→c, the probability of no repeat tends to exp(−c²/2). Conditional on i distinct draws, the mass of their previously seen labels is (1+o(1))i/M₂ uniformly, which gives the limit. Hyperelliptic sign folding changes the leading constant by pooling the two sheets.

In hyperelliptic genus two, r=0. Each eligible degree-two place is itself a distinct reduced class, so it occurs in a single coset and has one possible completion. Within a coset the label is uniform over its eligible classes, whose count is asymptotic to q²/(2h) for h=o(q). The oriented birthday scale becomes q/√h. For a target subgroup of order asymptotic to q²/h this has the same order as its square root.

## A trial bound with an arbitrary fixed small base

Let the rational base have M entries and let each accepted squarefree row have exactly one oriented quadratic label and r rational entries from that base. For hyperelliptic base entries given up to sheet, allow both signs. Each possible label has at most L=binom(M,r) completions, or L=2^r binom(M,r) for the folded base. Use M₂ for the number of quadratic labels. This is a cap on the number of distinct underlying classes that can give that label. It holds for any selected rational base without an assumption about the label distribution.

Draw n classes independently and uniformly from one coset of H. The unconditional probability that a draw is accepted and has a particular label is at most L/|H|. In the one-label model, the number of quadratic-column eliminations is at most the number of repeated accepted pairs. Hence

    expected increment in rational rank ≤ binom(n,2) M₂ (L/|H|)².

This only uses independence of the draws before acceptance. In particular skew among accepted labels cannot evade the bound. An analogous statement holds if the sampling mass of each class is at most K/|H|, with the right side multiplied by K².

For a target increment R with probability bounded below, n must be at least of order |H|√R/(L√M₂). With fixed h, M polynomially growing, and R of order M, the resulting budgets are:

| Surface | Rational tail size r | Necessary independent trials in this model |
|---|---:|---:|
| Hyperelliptic genus 2 | 0 | Ω(q√M) |
| Plane quartic or hyperelliptic genus 3 | 1 | Ω(q²/√M) |
| Hyperelliptic genus 4 | 2 | Ω(q³/M^(3/2)) |

In particular for M=O(q) the quartic budget for producing order-M independent rows by this route is at least order q^(3/2). Published quartic line index calculus has expected Õ(q) complexity under its hypotheses. The bound targets the one-label uniform-class route. Anchor-conditioned collectors, curves that identify different places under a quotient, additional rational row families, and a budget for closing only a small existing rank deficit each require separate analysis.

## Exact checks and lead implications

The verifier enumerates oriented quadratic labels and rational completions in the two quadratic-character cosets of 12 toy hyperelliptic models and four quartics. It independently computes each hyperelliptic rational tail count by enumerating signed points with distinct abscissae. For each quartic quadratic orbit it derives the rational secant and checks the excluded rational points directly. It checks the per-label cap and computes the exact pair-collision probability from the observed weights.

For genus three over F₂₉, both test cosets have 412 eligible oriented labels with eight completions per label. The collision probability is exactly 1/412. The F₁₇ genus-four control has only 64 of 128 eligible labels in either character coset. Over F₂₉ the quartic's complete rational base gives 5–18 completions per label, and a fixed half-base control gives 4–6 and 5–6 completions in the two cosets. These are finite checks of the selected families, with no assertion of finite-size uniformity.

The lab's genus-two quadratic-label work already identifies the conditional birthday heuristic and the exact N−L elimination budget. The extension here derives a class-law for independent uniform subgroup draws and a trial bound that also covers biased acceptance on a fixed small base. Its anchor-interpolation model does not draw classes independently and uniformly, so the trial bound does not decide that route. Literature priority for the joint estimate remains open. [Genus-two collision theory](https://github.com/isogeny-labs/crypto/blob/8140da2ea7eca31e6b101031a41234f9e4ae10ea/research/hec_degree2_lp_20261116/THEORY.md) · [Diem's plane-curve bound](https://doi.org/10.5802/jtnb.815)

Run python -B verify_mixed_degree_cosets.py from this directory.
