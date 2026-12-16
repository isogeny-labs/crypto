# Positive-scale face bounds from the two anchor masses

Let q be a symmetric probability table on binary triples 0 through 6,
with positive marginals m. Write s_w for the mass on real directed
difference w. The costs are z_ij=q_ij²/(m_i m_j s_{j−i}), zero on
absent entries. At budget M require row and directed label sums of
costs at most M, and require

    Σ_i z_ii/(1−Σ_j z_ij²/(2M²)) ≤ M.

Let M* be the boundary minimum from [#8449](https://github.com/isogeny-labs/crypto/pull/8449).
We use a pair and singleton concentration estimate at budget two,
then a sequence of covers starting from the full parameter domain.
In particular we do not assume the starting window from #8456 at
this larger scale.

**Every positive-marginal law passing at M* leaves strictly more
than 2·10⁻⁶ mass outside every intact coordinate face.** This
quadruples the exclusion threshold of
[#8466](https://github.com/isogeny-labs/crypto/pull/8466).
The unrestricted positive-interior comparison remains open.

## A product bound valid up to U < 10⁻⁵

Permute bits to put the intact face at A={0,1,2,3} and write
J={4,5,6}. Let U be the mass on J. Set h=m/(1−U) on A and
l=m/U on J. Swap the low bits throughout the law to put l₅≥l₆.
Take x proportional to √l with Σ x_j=1.

Use the two pairs 01,23. Take as first the pair with the larger
small-to-large mass ratio, and use its larger member as the
index shift σ. In list order heavy site i means actual site i XOR σ.
The larger members are the anchors. As in
[#8461](https://github.com/isogeny-labs/crypto/pull/8461),
h=n/S with S=Σ n_i and

    n=(p,pt²,1−p,(1−p)t²w²)

up to interchanging the last two components. The case number is
four times the exchange flag plus σ. The parameters p,t,w lie in
[0,1], and 1≤S≤2. Write j for the index of the entry with w².

Suppose the law passes at two. By
[#8452](https://github.com/isogeny-labs/crypto/pull/8452)
the mass outside any pair exceeds 10⁻⁵, and the mass outside a
single site exceeds .0004. In millionths put V=10⁶U, Y=10⁶t²,
and X=10⁶m for either original anchor mass m. The two smaller
members together have mass at most t², since the anchor masses
sum to at most one and both ratios are at most t². Apply the
concentration bounds to the opposite pair, the pair of anchors
and the opposite anchor respectively to obtain

    2X > 10−V,    Y > 10−V,    X+Y > 400−V.

For b=(10−V)/2>0, expanding (X−b)(Y−b)>0 gives

    XY > b(X+Y−b) > b(390+b).

This avoids splitting into large and small anchors. At V≤2
we have **m>4·10⁻⁶, t²>8·10⁻⁶ and mt²>1.576·10⁻⁹**.
The last bound holds for m_j/w² when m is the second anchor.
The first computation uses the weaker floors 4·10⁻⁶ for t²
and 7.5·10⁻¹⁰ for the product, which already suffice.

## Handling a vanishing ratio

For the rest suppose 0<U≤2·10⁻⁶. Start at H=1.998056. Let p_w
be the heavy horizontal mass on label w. Retain the fraction
p_w/s_w of each horizontal entry and retain cross entries only
in light rows. Call the row loss e_i. By
[#8455](https://github.com/isogeny-labs/crypto/pull/8455),

    e_i² ≤ 6 m_i U² on A,   e_i ≤ 2 U m_i on J.

Indeed on each horizontal label the squared light mass divided
by s_w is bounded by twice the sum of light endpoint mass
products on the label, by Cauchy and the label budget. Thus
the sum is at most 2U². In a heavy row divide the loss by √m_i
and extract the factors √z_ik. The squared remaining factors
sum to at most 2U² on horizontal entries by distinct labels and
m_k≤1, and at most U² on cross entries since s_w≤U there.
Apply Cauchy with row budget two. The light estimate uses the
joint loop and nonloop bound of #8461.

Let F be the boundary outputs of #8464, equal to retained rows
divided by (1−U)² on A and U(1−U) on J. The relative deficit
d=1−F_i/h_i satisfies (1−U)m_i d=e_i−U m_i, hence m_i d≤e_i.
For d≥0 this gives m_i d²≤24·10⁻¹².

On a subbox take the anchor base B=max(4·10⁻⁶,.499 P), where
P is the lower endpoint of p or 1−p as appropriate. This is
valid by S≤2. For the smaller member replace its anchor base by

    max(7.5·10⁻¹⁰, B max(4·10⁻⁶,T²)),

where T is the lower endpoint of t. Now B bounds m_i below,
except at j where it bounds m_j/w² below. Put L=5·10⁻⁶/√B.
The ordinary deficits are at most L, and w d≤L at j.

The full-domain verifier anchor.cpp uses the corrected rows of
[#8456](https://github.com/isogeny-labs/crypto/pull/8456).
Multiply ordinary corrected left sides by 1−L. When T and the
lower endpoint W of w are both at least 1/4, row j is divided
by w. Use 1−L/W there. All these factors are positive since
16·25·10⁻¹² < 7.5·10⁻¹⁰. Otherwise subtract 2L on the undivided
row, as wS d≤2L even without a positive lower endpoint. On J
multiply by .999997 since the relative deficit is at most
a=U/(1−U). The factors are fixed on the box and preserve the
one-sided interpolation. This gives the first window below.

## Successive windows

Each line lists the interval for p, lower bounds for t,w, interval
for x₄, upper bound for x₅ and lower bound for x₆. We keep x₅≥x₆.

| Program | p | t | w | x₄ | x₅ | x₆ |
|---|---|---|---|---|---|---|
| anchor.cpp | [1/4,3/4] | 5/8 | 1/2 | [13/64,5/8] | 21/32 | 5/64 |
| center.cpp | [7/16,9/16] | 7/8 | 13/16 | [5/16,1/2] | 29/64 | 1/8 |
| sharp.cpp | [15/32,17/32] | 15/16 | 7/8 | [23/64,29/64] | 27/64 | 11/64 |
| window.cpp | [31/64,33/64] | 31/32 | 15/16 | [3/8,7/16] | 13/32 | 3/16 |

Each verifier starts at the previous window or a superset.
The first starts at the full unit box times the ordered light
triangle. The next triangles use the inherited lower bounds
and ordering. A cap exit requires every vertex strictly beyond
the same inherited cap. All window exits require containment.
Otherwise prove strict exclusion or verify both children.

For nonnegative equation prices λ common to the box use weights
Sλ_i/h_i on A and S x_i λ_i/l_i on J. Put P=Σ_A λ_i,
Q=Σ_J x_i λ_i and α=.000002000005≥a. At H, center.cpp and
sharp.cpp add the following upper bound on weighted residuals
to the negative weighted residual at every corner.

    max_i S α ((1+α) S λ_i/n_i − P + Q).

This is the centered bound of [#8457](https://github.com/isogeny-labs/crypto/pull/8457).
The heavy deficits h_i−F_i sum to at most a² and individually
are at least −a h_i. Concentrate the resulting nonnegative
allowance a+a² at the highest price per unit h_i and use the
light deficit bound a l_i. The maximum λ_i/h_i dominates P.

Now assume passage at M*, hence at M=1.998055962. Scale costs
by c=H/M. They pass at H, and the outputs scale by c. Thus
window.cpp uses the allowance

    max_i S [1.00000002 α ((1+α) S λ_i/n_i − P + Q)
             − δ(P+Q)],     δ=1.9·10⁻⁸ < c−1.

Both maxima can be taken over the 24 corners and zero, since
S²/n_i is separately convex in p,t²,w² and the dependence on x
is affine. These three covers use the same interpolation and
integer verification as [#8466](https://github.com/isogeny-labs/crypto/pull/8466).

## Signed comparison

By #8466 we now need only 5·10⁻⁷<U≤2·10⁻⁶. Use check.cpp
on the fourth window. Write r=(h,l). In the horizontal
square-root expansion replace the heavy sum on each label
by its light counterpart. Credit upward products to the heavy
endpoint instead of the light endpoint. Call the resulting
output G. The actual row identity (1−U)F+UG=r gives

    r−cF = a(cG−r) − (1+a)(c−1)r ≤ a cG − (a+δ)r.

Use the weighted complementary coefficients of #8466 with the
same link list, including the flag-dependent exchange. For a
fixed box bound each positive product above using upper
numerators and lower denominators. In particular, for the light
shares use the largest square of the given coordinate and the
smallest squares of the other two. This gives a common upper
linear form B for weighted cG. Use the sum of componentwise
lower n_i times P+Σ_J λ_i x_i⁻ for a lower bound L on weighted r.

For f the corrected negative weighted residual at a corner, test

    f + a B − (a+δ)L < 0

at a=5·10⁻⁷ and a=.000002000005. These enclose U/(1−U). For
fixed costs the expression is affine in a. The corner expectation
at means p,t²,w²,x dominates the true expression by the chord
for 1/w as a function of w² and the square-root tangents of
#8325. Thus passage would give a nonnegative expectation, a
contradiction. The seven equation prices are common to the box.
Cost prices may depend on corner and scale endpoint.

All covers test strict negativity of objectives k+b·X on the
necessary inequalities DX≤g by checking nonnegative prices v with

    −k > v·g + 2 Σ_j max(0,b_j−(vᵀD)_j).

The slots lie in [0,2]. The tests include row and label
inequalities, nonnegative loop squares, circle tangents and
geometric mean bounds. The first cover uses the undivided
corrections of #8308 near zero. The later covers use the squared
interpolation throughout. No numerical search status is an
acceptance criterion.

Cases 0 through 6 permit no local exit. Case 7 uses the four
workers of #8464, assigning paths at depth 42 by the high two
bits of 2654435761 times the first 16 branch decisions modulo
2³². The geometric splits are independent of solver state. For
each point the worker owning a chosen path must certify either
an ancestor or the assigned subtree.

## Local exit

Use the seven proxies of #8464, requiring ratios strictly between
.98002 and 1.01998. As there, test heavy ratios by clearing the
denominator at all corners and light ratios by the two bounds on
squared shares. Let C≤U be the one-way cross mass. The heavy block
total D=1−U−C is positive and ε=U/D satisfies 0<ε<1/490000.
After removing cross entries the normalized face masses change
by at most ε since D(k−h)=Ch−e for row cross mass e in [0,C].
The light proportions do not change. This change and the 10⁻¹²
comparison error fit within 2.5·10⁻⁶. Lean and GMP independently
verify that expanding the proxy intervals by this amount still
lies inside two percent of the reference masses in order
3,1,2,0,4,6,5 after undoing the shift and swapping low bits.
Use the twenty #8280 reference floors. Dividing the heavy block
by D and the other blocks by U reproduces the law at positive
scale ε, so [#8289](https://github.com/isogeny-labs/crypto/pull/8289)
gives a strict increase above M*.

## Review and replay

The five standalone kernels are included so no checkout of an
earlier PR is needed. The changes to their numerical logic can
be reviewed at the following locations.

| Kernel | Source | Changes |
|---|---|---|
| anchor.cpp | #8456 check.cpp | Four lines in makeRows set the base, loss and light factor |
| center.cpp | #8457 check.cpp | α in penalty |
| sharp.cpp | #8458 check.cpp | α in penalty |
| window.cpp | #8466 window.cpp | α in penalty |
| check.cpp | #8466 check.cpp | Scale endpoints, threshold for trying the same prices again, search cutoff and local ratios |

Use nearest binary64 without contraction and the five-unit padded
integer check with signed overflow trapping. The grid is 10⁹
except in signed case 7, which uses 10¹⁰. The original dyadic
subdivisions and depth caps are unchanged. In the first cover
L<.183 and W≥.25 when dividing. The positive base, square root
and division paths use fewer than 30 roundoffs. The extra error
in the corrected constant stays below 10⁻¹³. For the centered
penalties n_i≥25/1024, S≤2 and λ_i≤1, so even at the larger α
the sum of absolute terms per expression is below .001. With
100 roundoffs and final addition the extra error is below 10⁻¹³.
In the signed cover the #8466 bound of 10⁻¹¹ before multiplying
by a contributes less than 3·10⁻¹⁷. Endpoint rounding and the
final additions keep additional error below 10⁻¹² per coefficient.
Thus the original 4.47-unit worst case at the finer grid plus
.5 for nearest rounding and .01 extra still fits within five.

Run `sh replay.sh` with GNU C++17, GMP and GNU xargs on x86-64
Linux. The separate GMP program checks the floors, proxy intervals,
128 loss examples and 14,336 exact row identities on positive-scale
tables including sparse supports. Each kernel checks 2,048 direct
label and interpolation examples. The signed kernel also checks
14,336 complementary rows. These samples supplement the covers.

Run `lean AnchorScale.lean` under Lean 4.35.0. Its 31 named
theorems cover the anchor calculation, Cauchy estimates, loss
corrections, enlarged odds interval and local transfer. The
repository audit checked 35 declarations including generated
ones with no failures or trusted native proofs. The formalization
uses the concentration and incidence bounds as inputs. The
continuous covers, floating-point error estimates and cited
stability theorem remain external.

The four window stages recorded 47,425, 41,603, 25,290 and
23,311 strict exclusions respectively. The eleven signed jobs
recorded 104,916 terminal visits, including 66,809 in case 7
and 4,193 local exits. Signed counts include repeated upper
branches and inherited cap exits. We ran the components separately,
checking the stage and case labels. All 56 lines of the combined
output matched check.txt. Counts may vary with the search.
