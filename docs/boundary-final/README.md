# The global boundary minimum of the punctured cube

Let M∂ denote the infimum of limiting budgets for the row,
directed difference and circle tests on the cube punctured at 111,
along sequences with at least one vertex mass tending to zero.
Let M* be the budget of the stationary law isolated in
[#8280](https://github.com/isogeny-labs/crypto/pull/8280).

**M∂ = M*. Every minimizing reduced law is equivalent to that
law by a permutation of the three bit coordinates.** In particular

    1.9980559619682794498962228 < M∂ < 1.9980559619682794498962229.

This is a statement about boundary limits and their reduced
tables. It leaves open the optimal budget in the unrestricted
positive interior.

## Reduction and strategy

Use [#8264](https://github.com/isogeny-labs/crypto/pull/8264) and
[#8266](https://github.com/isogeny-labs/crypto/pull/8266) for the
boundary classification and attainment. Below two, up to permuting
bits, the heavy face is 0 through 3 and the light triangle is
4 through 6. The heavy table X is symmetric with sum one. The
heavy-to-light block Y and symmetric light block Z together sum
to one. The positive masses are the row sums of X and of [Yᵀ Z].

Write D and F for the sums on oriented real bit differences in
X and Y respectively. The costs z of X,Y,Z are the cell squares
divided by the two endpoint masses and by D,F,D respectively on
the cell's label. Zero cells have zero cost. Use transpose costs
on reverse cross edges. At budget H each row and label sum of
costs is at most H, and

    Σ_i z_ii / (1−Σ_j z_ij²/(2H²)) ≤ H.

We prove a localization result at **H=1.998056**, strictly above
M*. Every passing reduced law at H lies in the two-percent region
of #8289 after relabeling. At scale zero that theorem gives the
unique optimizer over all supports in this region, namely #8280.
Since every law at or below M* also passes at H by monotonicity,
the result follows. The local theorem is essential for equality.
We make no uniqueness claim for all laws passing at H.

## The eight cases

Start with the window proved in [#8325](https://github.com/isogeny-labs/crypto/pull/8325).
Swap low bits if necessary so that the light masses have the form
l_j=x_j²/Σ x_k² with x₅≥x₆ and Σ x_j=1. The heavy masses are
h=n/Σ n_i with

    n = (p, pt², 1−p, (1−p)t²w²)

or with the last two entries exchanged. The actual heavy index
of site a is a XOR the chart shift. Use all four shifts with
each order. The necessary window is

    31/64 ≤ p ≤ 33/64,     31/32 ≤ t ≤ 1,     15/16 ≤ w ≤ 1,
    3/8 ≤ x₄ ≤ 7/16,       x₅ ≤ 13/32,        x₆ ≥ 3/16.

Take the heavy box times the triangle with vertices
(6,5,5), (6,7,3), (10,3,3) divided by 16. This triangle
uses the two lower bounds and the ordering. Skip a subtriangle
if all its vertices strictly exceed either one common upper cap.
The first seven cases, numbered 0 through 6 by four times the
exchange flag plus the shift, are excluded entirely at H by
[#8326](https://github.com/isogeny-labs/crypto/pull/8326).
In case 7 the only further stopping rule is containment in
the local region below. Both children of every split must pass.

## Containment and the symmetry

Let m* be the seven reference masses of #8280. In case 7 the
unnormalized heavy list is (p,pt²,(1−p)t²w²,1−p).
After undoing the shift and swapping low bits on the whole law,
the reference indices in our list order are

    3, 1, 2, 0, 4, 6, 5.

Only the common bit swap is a symmetry used in this comparison.
The shift was a choice of indices for the heavy equations.
Use the following rounded proxies R_i in list order,

    .25440693, .25174641, .23977992, .25406674,
    .47060270, .37081377, .15858354.

The routine local requires strict containment between
.98001 R_i and 1.01999 R_i. Check each heavy ratio at the
eight box corners. Clearing the positive denominator gives
separately affine expressions in p,t²,w², so the inequalities
extend to the whole box. For a light ratio use the least squared
share in the numerator and the largest squared shares of the
other two sites in the denominator sum to obtain its lower
bound. Reverse these choices for the upper bound. The extrema
of each positive share occur at triangle vertices.

The exact GMP program audit.cpp reconstructs intervals for
the reference masses from the twenty supported cell floors of
#8280, in units of 10⁻²⁵. It independently computes the index
map and verifies that expanding each proxy interval by 10⁻⁸
at both ends still places it inside [ .98 m*_j, 1.02 m*_j ]
for the corresponding site j. This easily absorbs binary64
errors. The containment check uses only sums and products
before comparison, with at most four positive terms of size
below two and fewer than 20 operations along each path. Absolute error is
below 10⁻¹². Heavy denominators exceed one. Even in the
enlarged triangle, each mixed light denominator is at least
(6²+3²+3²)/16² > 1/5. Thus the mass error is below 10⁻⁸.

## Strict exclusion elsewhere

Use the seven mass equations (2) and (3) of
[#8308](https://github.com/isogeny-labs/crypto/pull/8308)
with the corrected corner interpolation of #8325. The constant
slot is always one. There is no smaller budget in this search.
The 65 other slots X consist of the 28 symmetric loop products,
21 off-diagonal costs and 16 mixed geometric means. Each is
in [0,2]. Use the necessary inequalities AX≤b of #8325. In
particular the loop matrix is ddᵀ with d_i=√z_ii, so any
signed direction yields a nonnegative square. Circle tangents
follow from weighted Cauchy and z²≥2qz−q². Positive geometric
mean parameters give 2√(ab)≤ua+b/u. All such inequalities
are valid independently of the mass box.

Select seven common nonnegative multipliers for the box. At each
of the 24 corners write the negative weighted residual as
c₀+c·X. Require nonnegative prices u satisfying

    −c₀ > u·b + 2 Σ_j max(0,c_j−(uᵀA)_j).

This forces the negative weighted residual strictly below zero.
The prices may depend on the corner. Sample endpoints matching
the means of p,t²,w² and an independent triangle vertex with
mean x. After dividing the small-site equation of the second
pair by w, the chord for 1/w as a function of w² and the
upper bounds (v+y²/v)/2 on first powers y=t,w increase right
sides in expectation. The same holds for the upper bound
(pv+(1−p)/v)/2 on √(p(1−p)). The extra nonpositive correction
on the left of the divided row only weakens the test. All
remaining mass terms are separately affine. The expected
corrected residuals of a passing law would be nonpositive,
contradicting strict negativity of their negative combination.

## Partition of the last case

The search starts at depth 26. Label the two children of each
split 0 and 1 in traversal order. At depth 42 the first 16
decisions encode a path P. Assign the entire subtree to the
worker given by the top two bits of 2654435761 P modulo 2³².
Each of four workers checks the upper tree and its assigned
subtrees. Before depth 42 a successful test can terminate a
branch independently in any worker.

For any point choose a path down the geometric subdivision,
resolving ties arbitrarily. The splits depend only on the
region, never on the solver. In the worker assigned this path,
either an ancestor already certifies it or the entire subtree
must pass. Thus variation in floating-point search decisions
between workers cannot leave an uncovered region. The workers
can repeat some terminal regions in the upper tree.

## Arithmetic and replay

Use nearest binary64 without contraction or fast math.
The search updates of #8325 only propose prices and directions.
For hard boxes the checker can retry independently without
inherited cuts. Verification uses the unperturbed inequalities.
Round cost prices to the grid 1/B and regard these as actual
choices. Take B=10⁹ except in case 7 where B=10¹⁰.
Round c and b upward and A downward by five grid units after
nearest rounding, including the constant term.

The coefficient formulas and bounds of #8325 still apply.
The directions and tangent parameters are binary choices,
the seven multipliers lie in [0,1] and every denominator
is bounded away from zero. Even using 200 signed terms of
magnitude below 100 and 200 rounding steps per path gives
B·200·100·201·2⁻⁵³ < 4.47 grid units at the finer precision.
The extra half unit for nearest rounding fits within five.
The few possible underflows of products of chosen directions
are negligible even after summing all prices. The depth range
26 through 70 allows 44 bisections, so all dyadic endpoints
and midpoints fit in 53 bits. Fewer than 800 rows with prices
and coefficients bounded by 100 and 66 slots fit in signed
128-bit accumulation including twice the deficits.

Run `sh replay.sh` on x86-64 Linux with GNU C++17 and GMP.
The exact reference audit and the 2,048 original-label and
interpolation tests are distinct from the exhaustive cover.
This driver covers case 7. The first seven cases use the
separate replay in #8326. The driver here requires all four
parts of the last case and fails on signed
overflow, exhausted depth or a difference from check.txt.

We reran the published #8326 package and matched its expected
output. For this final case our four runs recorded 67,445 terminal
visits, of which 4,253 used local containment. These counts include
repeated upper branches and inherited cap exclusions. We checked
the combined output against check.txt. Counts and timings can
vary with the floating-point search.
