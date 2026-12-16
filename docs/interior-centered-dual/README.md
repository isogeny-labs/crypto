# Centered row bounds and an exclusion through 1.02·10⁻⁸

Any positive-marginal law on the punctured cube passing at the
boundary minimum M* leaves **strictly more than 1.02·10⁻⁸**
mass outside each intact coordinate face. This is twelve times
the exclusion threshold of [#8455](https://github.com/isogeny-labs/crypto/pull/8455).

There is a second conclusion at budget H=1.998056. For off-face
mass 0<U≤5·10⁻⁷, the normalized face masses satisfy
**.133<h_i<.348** and the normalized light masses satisfy
**l₄>.24, l₅>.15, l₆>.038**, with the outer two sites ordered.
This tightens the window of [#8456](https://github.com/isogeny-labs/crypto/pull/8456).
The global interior comparison and exclusion through 10⁻⁷ remain open.

## Definitions and inputs

Permute bits so the face A is 0 through 3 and J is 4 through 6.
Let q be the symmetric probability table, m its marginals, and s_w
its mass on the real bit difference w=j−i. Absent cells cost zero.
At budget M, z_ij=q_ij²/(m_i m_j s_w) has each row and directed
label sum at most M, with

    Σ_i z_ii/(1−Σ_j z_ij²/(2M²)) ≤ M.

Write m_i=(1−U)h_i on A and m_j=U l_j on J. On horizontal
labels let p_w,r_w be the masses from A×A and J×J and put
B_w=r_w/(U√s_w), with zero ratios at absent labels. Then
‖B‖²≤H by label Cauchy. Write F for the outputs of the
boundary equations evaluated on the original costs and h,l.
As in #8455, let e_i be the row loss from multiplying horizontal
entries by p_w/s_w and erasing cross cells in heavy rows only.
Then

    F_i=(m_i−e_i)/(1−U)² on A,   F_j=(m_j−e_j)/(U(1−U)) on J.

These follow by expanding the square-root sums in
[#8308](https://github.com/isogeny-labs/crypto/pull/8308).
In particular e_j≤2U m_j on J by #8455.

## A centered penalty for the dual

Put a=U/(1−U) and d_i=h_i−F_i on A. By #8456,

    Σ_A d_i = a²(1−‖B‖²) ≤ a²,     d_i ≥ −a h_i.

For nonnegative weights b_i and c=max b_i this gives

    Σ_A b_i d_i ≤ c a² + a Σ_A (c−b_i) h_i.                  (1)

The light deficits l_j−F_j are at most a l_j individually.
This keeps the quadratic cancellation for equal heavy weights.

After swapping low bits so x₅≥x₆, take x proportional to √l with
unit sum. In the eight charts of #8308 write h=n/S with S=Σ n_i,

    n=(p,pt²,1−p,(1−p)t²w²)

up to exchanging the last two entries and a common XOR shift.
Start from #8456, so p lies in [1/4,3/4], t≥5/8, w≥1/2.
The starting triangle uses x₄≥13/64 and x₅≥x₆≥5/64.
In the divided version of the chart equations each heavy
residual is S d_i/h_i and each light residual is
S x_j(l_j−F_j)/l_j. For chart multipliers λ≥0 substitute
b_i=S λ_i/h_i in (1). The weighted residual is at most

    max_(i in A) α S [(1+α) S λ_i/n_i − Σ_A λ_k + Σ_J λ_j x_j],
    α=.000000500001 ≥ a.

Indeed the maximizing coefficient S λ_i/n_i is at least Σ_A λ_k
by taking the h-weighted mean. Hence replacing a by α is safe.

For a fixed i this expression is separately convex in p,t²,w²
since S and n_i are separately affine and S²/n_i is convex in
the pair (S,n_i). It is affine in x. Its maximum is therefore
bounded by the eight heavy corners and three light vertices.
The checker adds this common penalty to the negative weighted
residual at every corner before verifying strict negativity.

## Continuous cover

The new check.cpp adapts [#8323](https://github.com/isogeny-labs/crypto/pull/8323)
at H alone. It stops without exclusion only on regions contained in

    7/16≤p≤9/16,   t≥7/8,   w≥13/16,
    5/16≤x₄≤1/2,  x₅≤29/64,  x₆≥1/8.

Every other leaf requires a common vector of nonnegative row
multipliers for all 24 corners. As in #8323 interpolate with
means p,t²,w² and x. The corrected right sides dominate the
true ones in expectation by the chord of 1/w and the upper
bounds (v+y²/v)/2 for y=t,w and (pv+(1−p)/v)/2 for √(p(1−p)).
The nonpositive left correction also weakens the inequalities.
Thus a feasible point would have nonnegative expected negative
residual after adding the penalty.

For each corrected objective c₀+c·X including the penalty the
independent verifier instead proves

    −c₀ > u·b + 2 Σ_j max(0,c_j−(uᵀD)_j)

using nonnegative prices u on the cost constraints DX≤b.
These are the row, label, loop-square, geometric mean and circle
tangents of #8323. The 65 nonconstant slots lie in [0,2].
As there, the rounded prices are the choices and the coefficient
rounding is outward with five units at scale 10⁹. For the extra
calculation n_i≥25/1024, S≤2 and the multipliers are in [0,1].
Even 100 binary64 rounding steps on terms of total magnitude
below .001 in the penalty cost less than 10⁻¹⁵ absolute error.
Adding it to the objective constant costs less than 10⁻¹³ more.
This fits the padding in addition to the inherited .45 scaled
units. The dyadic subdivisions and depth cap are unchanged.

The stated mass bounds follow as in #8323. Also Σ h_i²<.273
by checking ‖n‖₂<√.273 S at the eight corners and using convexity
of the norm. The shares x_j are between 1/8 and 1/2, so
Σ x_j²≤(1/2)²+(3/8)²+(1/8)². In particular L=max l_j lies
in [1/3,2/3], the upper bound following from the two remaining
squares summing to at least (1−x_j)²/2.

## From localization to exclusion

Now suppose the law passes at M*, hence at M=1.998055962<H.
Assume U≤v=1.02·10⁻⁸. Put C=Σ_(A×J) q_ij/U and s=s_0.
We first show

    C ≤ s+10U ≤ .273(2−B_0²)+12U.                              (2)

Weight the four face row costs by m_i. Their total is at most
two. Cross entries contribute at least C, by Cauchy on each
upward label with distinct light endpoints of total mass ≤U.
Loops contribute at least p_0²/s≥s−2U by Cauchy.
For internal nonloops, symmetry lets us average endpoint weights.
For each nonzero horizontal directed label w this averaged
contribution is at least 2p_w²/s_w. Indeed its Cauchy denominator
apart from s_w is

    Σ_(A×A,w) 2 m_i m_j/(m_i+m_j) ≤ Σ_(A×A,w) (m_i+m_j)/2 ≤ 1/2,

because a nonzero binary step forms a matching. Summing p_w²/s_w
≥s_w−2r_w on these labels gives at least 1−s−4U. This proves
the first part of (2). For the second, p_0²/s=(Σ_A m_i √z_ii)²
≤.273 Σ_A z_ii, and B_0²=(Σ_J l_j √z_jj)²≤Σ_J z_jj.
Use the zero label budget and p_0²/s≥s−2U.

For i in A apply row Cauchy to e_i as in #8455. The loop gives
second factor squared m_i B_0² after extracting U√m_i.
Each nonzero horizontal label in J has a unique representative
jk, so B_w²=l_j l_k z_jk. A row sees at most one of ±w.
Using z_jk≤2 and m_k≤.348 for heavy partners gives a total
nonloop factor at most .348(1−Σ_J l_j²). The cross factor is
Σ_(j in J) l_j s_(j−i)/U≤LC. Therefore with b=.13299<m_i,

    (e_i/(U m_i))²
      ≤ 2[B_0² + (.348(1−L²−(1−L)²/2)
                  + L·.273(2−B_0²) + 12v)/b] < 2.85².

For the strict inequality it suffices to check B_0²=0 and 2
by affinity. At zero the expression increases up to L=2/3,
and at two it is largest at L=1/3. The rational audit checks
both endpoints.

Hence every face output satisfies F_i/h_i≥1−1.85v/(1−v)>M/H.
The light bound e_j≤2U m_j gives the same conclusion for F_j/l_j.
Scale costs by H/M. They pass at H by homogeneity and each
boundary output now dominates its required mass. Thus the
one-sided H exclusions of [#8325](https://github.com/isogeny-labs/crypto/pull/8325),
[#8326](https://github.com/isogeny-labs/crypto/pull/8326) and
[#8449](https://github.com/isogeny-labs/crypto/pull/8449) apply
starting at the window above, exactly as in #8455. These covers
use nonnegative row multipliers and independent cost constraints.
They put h,l in the two-percent chart with absolute room 10⁻⁸
by [#8450](https://github.com/isogeny-labs/crypto/pull/8450).

Removing the cross mass from face rows and renormalizing changes
coordinate i by at most max(h_i,1−h_i)U/(1−2U), since its removed
mass lies between zero and the total removed. This is at most
.867v/(1−2v)<10⁻⁸. The actual light masses are unchanged and the
positive scale is at most v/(1−2v)<.01. The strict local increase
of [#8289](https://github.com/isogeny-labs/crypto/pull/8289)
contradicts passage at M*.

## Replay

Run `sh replay.sh` on x86-64 Linux with GNU C++17 and GMP.
The new cover certified 41,589 boxes in our run. The exact audit
checks the endpoint bounds, mass conversions and 128 instances
of (1) against the corner maximum. The native checker also runs
2,048 label and interpolation checks. The cited later covers
and local theorem are dependencies and are not rerun here.
