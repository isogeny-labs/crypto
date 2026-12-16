# Using the budget gap at positive scale

Any positive-marginal punctured-cube law passing at the boundary
minimum M* must leave **more than 3.2·10⁻⁸** mass outside every
intact coordinate face, up from 1.94·10⁻⁸ in
[#8458](https://github.com/isogeny-labs/crypto/pull/8458).

Through off-face mass 10⁻⁷ we obtain the parameter window of
[#8325](https://github.com/isogeny-labs/crypto/pull/8325) for
actual positive-scale candidates. In particular their separately
normalized layer masses satisfy

    .212 < h_i < .275,    l₄ > .38,    l₅ > .21,    l₆ > .095.

The remaining interval up to 10⁻⁷ is localized, not excluded.
The global interior comparison remains open.

## Definitions

Permute bits to take A={0,1,2,3} as the face, J={4,5,6} as the
light triangle. For symmetric probability table q, write m for its
positive marginals and s_w for the mass on real bit difference
w=j−i. Set z_ij=q_ij²/(m_i m_j s_w), zero on absent cells.
At budget M every row and directed label costs at most M, and

    Σ_i z_ii/(1−Σ_j z_ij²/(2M²)) ≤ M.

Assume passage at M*, hence at M=1.998055962 < H=1.998056.
Let U be the light mass, h_i=m_i/(1−U) on A and l_j=m_j/U on J.
Write p_w,r_w for the two horizontal block sums. To compute a
row loss e_i, thin horizontal cells by p_w/s_w (zero at absence)
and erase cross cells in heavy rows only. Divide the retained
rows by (1−U)² on A and U(1−U) on J. These are the boundary
outputs F_i in [#8455](https://github.com/isogeny-labs/crypto/pull/8455)
evaluated at the actual layer masses and costs.

## A positive-scale cover

For 0<U≤10⁻⁷ use the #8458 window. Let x be proportional to
√l with unit sum. Swap low bits to impose x₅≥x₆. Write h=n/S,
S=Σ n_i, with n=(p,pt²,1−p,(1−p)t²w²) up to exchange of the
last two slots and a common XOR shift on A. The new cover starts
with 15/32≤p≤17/32, t≥15/16, w≥7/8, x₄≥23/64 and x₆≥11/64.
Discard a light subtriangle if all vertices strictly exceed the
same inherited cap x₄≤29/64 or x₅≤27/64. Stop inside

    31/64≤p≤33/64,   t≥31/32,   w≥15/16,
    3/8≤x₄≤7/16,     x₅≤13/32,  x₆≥3/16.

All other boxes require strict exclusion or both children.

Scale every cost by c=H/M. The tests pass at H by homogeneity.
For nonnegative chart prices λ put P=Σ_A λ_i, Q=Σ_J λ_j x_j.
The seven residuals before scaling are S(1−F_i/h_i) on A
and S x_j(1−F_j/l_j) on J. Their weighted sum after scaling
is c times the original sum **minus (c−1)S(P+Q)**, since
the outputs have degree one. Apply the centered bound of
[#8457](https://github.com/isogeny-labs/crypto/pull/8457)
with α=.000000100001>U/(1−U). An upper bound on the new sum is

    max_i S [1.00000002 α ((1+α) S λ_i/n_i − P + Q)
             − 1.9·10⁻⁸ (P+Q)].

Here i runs over A. The maximizing bracket multiplying α is
nonnegative since max λ_i/h_i≥P. The constants round c up
and c−1 down. This expression is increasing in Q, affine in
x for fixed i, and separately convex in p,t²,w² by convexity
of S²/n_i. Take its maximum over all corners and zero.

The native checker adapts #8325. It adds this common bound to
the negative weighted residual at each of 24 corners. The same
seven prices are used throughout the box. The interpolation in
#8325 increases the right sides in expectation by convexity
of 1/w in w² and the upper tangents for square roots. The
nonpositive left correction only weakens the test. Thus a
feasible point has nonnegative expected corrected objective.
At every accepted corner the verifier instead proves a strictly
negative upper bound using nonnegative prices on the row, label,
circle, loop-square and geometric mean inequalities. It charges
twice every coefficient deficit for the slots bounded by two.

As in #8325, the search dictionary only proposes prices.
Verification uses signed 128-bit arithmetic with five units of
outward padding at scale 10⁹. Starting at depth 21 with denominator
128 leaves at most 42 bisections and exact dyadic endpoints.
The extra penalty has n_i>.2, S≤2 and λ_i in [0,1]. With fewer
than 100 binary64 operations per path on terms of total magnitude
below .001 its error is below 10⁻¹⁵. Adding it to the objective
costs less than 10⁻¹³ more, within the padding together with the
inherited .45 scaled-unit bound. No second budget test is used
inside the window.

## Sharper control of a heavy row

For the rest assume U≤v=3.2·10⁻⁸. Use constants

    m=.212,  r=.275,  L=.548,  ℓ=.438,  η=10⁻⁶.

We have m<m_i<r on A and Σ_A m_i²<.253. Check the linear mass
bounds and ‖n‖₂<√.253 S at the eight corners, using separate
affinity and the triangle inequality. For light lower bounds
check x_j>√b ‖x‖₂ at the polygon vertices as in #8325.
Since x_j≤7/16, the other two squares sum to at least
(1−x_j)²/2, giving l_j<L. The capped simplex .095≤l_j≤L
has vertices permuting (.095,.357,.548), so Σ l_j²<ℓ.

Put T=√s_0, B=Σ_J l_j √z_jj and C=Σ_(A×J) q_ij/U.
As in #8458 the matching and circle bounds imply

    C ≤ T²+δ,      T²/G + B²/ℓ ≤ 2+η/G,                        (1)

with (G,δ)=(.236,η) if C≥T²−.04 and (.253,−.04) otherwise.
Indeed the heavy row costs weighted by m_i sum to at least
2−T²+C−10U by #8457. For the circle at two, Cauchy gives
T²−2U ≤ (Σ_A m_i²(1−Σ_j z_ij²/8))(2−B²/ℓ).
In the first case subtract at least (1.96−η)²/224 from .253
by Cauchy on the 28 heavy row entries.

Fix i in A. Write k=.0623 and h=1.269 (a scalar here).
For nonloop heavy partners the squared loss factor satisfies

    D = Σ_(a in A, a≠i) m_a r_(a−i)²/(U² s_(a−i))
      ≤ k (2−h C−B²).                                         (2)

Each light nonzero label is unique in J and row i sees at most
one orientation. Thus D≤r Σ_(j<l in J) l_j l_l z_jl. Use
l_j l_l/(l_j+l_l)≤(1−.095)/4. Light row costs weighted by l_j
sum to at most two and the loops use at least B². For the
cross terms every upward label uses at most three distinct
heavy sites, of mass at most 1−m in total. Cauchy on that label
gives s_w≤(1−m)Σ m_j z_aj with j light. Thus the weighted cross
cost is at least C/(1−m)>h C when C>0.

### Add the retained horizontal mass before applying Cauchy

Let τ=.84 and let P_i be the fraction of row i in A×A before
thinning. Then P_i≥1−U/m>1−η. Bound the combination
e_i/(U m_i)+τ P_i by row Cauchy. In its expansion against √z
the loop coefficient is B+τT. For nonloop horizontal steps the
squared coefficients sum to at most

    [D + rτ(1−C−BT) + rτ²(1−T²)/2]/m.

Indeed the coefficient for partner a is
√(m_a/m_i) [r_w/(U√s_w)+τ√s_w]. The selected nonzero labels
include at most one sign per pair. The light nonloop total is
U(1−C−BT) and the full nonloop total is 1−T².
Cross coefficients contribute at most LC/m, as their squared
sum is Σ_J l_j s_(j−i)/(U m_i). Hence

    (e_i/(U m_i)+τ P_i)²/2
    ≤ (B+τT)² + [k(2−h C−B²)+rτ(1−C−BT)+rτ²(1−T²)/2+LC]/m.

This retains the mixed term −rτBT. Set f=L−kh−rτ>0 and use
(1) to replace C by T²+δ. The resulting quadratic is
K+A B²+2E BT+D' T² with

    K=(2k+rτ+rτ²/2+fδ)/m,    A=1−k/m,
    E=τ(1−r/(2m)),           D'=τ²+(f−rτ²/2)/m.

Take y=1.594 and λ=((y+τ(1−η))²/2−K)/(2+η/G).
The exact audit checks λ>0, λ/ℓ>A and
(λ/ℓ−A)(λ/G−D')>E² in both cases. Thus the quadratic part
is bounded by λ(B²/ℓ+T²/G), proving e_i/(U m_i)<y.

## Light rows and transfer

In a light row j the loss ratio is
√z_jj B + Σ_(l≠j in J) l_l z_jl by #8455. Set p=l_j,
q=max_(l≠j) l_l and a=z_jj. The zero label and row tests
give the bound

    pa+q(2−a)+√(a(2−a) Σ_(l≠j) l_l²)
    ≤ p+q+√((p−q)²+Σ_(l≠j) l_l²).

The last inequality uses (a−1)²+a(2−a)=1. The upper bound is
convex in the shares, being the maximum of the two convex
expressions obtained by taking q to be either other share
(the expression increases in q). Checking the six permutations
above gives a value below y.

Now every output divided by its normalized mass is
(1−e_i/m_i)/(1−U) ≥ 1−(y−1)v/(1−v)>M/H. After scaling by c
the seven outputs dominate the required masses. From the window
already proved, the one-sided exclusions at H of
[#8326](https://github.com/isogeny-labs/crypto/pull/8326) and
[#8449](https://github.com/isogeny-labs/crypto/pull/8449)
apply as in #8455 because their equation prices are nonnegative.
They put the normalized masses inside the local proxy bounds.
The reference audit checks expansion by 5·10⁻⁸ from the twenty
#8280 cell floors. Removing cross entries and renormalizing
face rows shifts each coordinate by at most v/(1−2v), which
together with the 10⁻¹² containment error fits this expansion.
The light proportions do not change. The scale is positive and
at most v/(1−2v)<.01. The strict increase of the local minimum
in [#8289](https://github.com/isogeny-labs/crypto/pull/8289)
contradicts passage at M*.

## Replay

Run `sh replay.sh` on x86-64 Linux with GNU C++17 and GMP.
The continuous cover includes 2,048 direct label and interpolation
checks. The separate rational audit verifies the reference margins,
mass conversions, budget gap, light inequalities, both quadratic
certificates and the transfer. The cited sharp covers and local
theorem are dependencies.
