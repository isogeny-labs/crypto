# Explicit separation from the punctured-cube boundary

Let M* be the boundary minimum from
[#8449](https://github.com/isogeny-labs/crypto/pull/8449).
For a symmetric probability table on the seven vertices with
positive marginals, passing at M* requires **both**

* every marginal strictly greater than 10⁻¹⁰⁸,
* on each intact coordinate face, total mass off the face strictly
  greater than 3·10⁻⁹ times the square of the least marginal on it.

These bounds apply to arbitrary supports, with no local chart
assumption. For example, when the four marginals on a face are at
least .2, the second bound excludes off-face mass through 1.2·10⁻¹⁰.
The first bound is very small but covers arbitrary hierarchies of
vanishing masses. Whether any law in the remaining compact search
region can attain or beat M* is open.

## Notation and inputs

Take the three-bit vectors of 0 through 6 with directed real
differences. Write q for the table, m for its marginals and s_w
for the total mass on difference w. Put

    z_ij = q_ij²/(m_i m_j s_w),   E_i = Σ_j z_ij².

A zero entry costs zero. At budget M require every row and
directed label sum of z to be at most M and

    Σ_i z_ii/(1−E_i/(2M²)) ≤ M.

Tests are monotone under coordinatewise cost reduction. Multiplying
all costs and the budget by the same positive factor preserves them.
Throughout use

    M* < M = 1.998055962 < H = 1.998056 < 2.

Suppose the original law passes at M*. We can use M for estimates.
The small-site obstruction of [#8256](https://github.com/isogeny-labs/crypto/pull/8256)
and its predecessors excludes any passing law on four to six sites
spanning affine dimension three at a budget strictly below two.

We also use the following consequence of #8449. For a reduced
coordinate face law passing at H, a bit permutation puts all
seven normalized layer marginals in the two-percent chart with
at least 10⁻⁸ of absolute room at each end. Indeed #8326 leaves
only chart seven, and the local exits of #8449 use proxy intervals
whose expansions by 10⁻⁸ still fit, by its exact reference audit
and the containment rounding bounds. More explicitly, the audit
has ample slack even for expansion by 2·10⁻⁸, as can be checked
from the twenty #8280 floors. We verify that stronger margin below.

For a face with heavy block P, cross block C and light block W
write A=ΣP and B=ΣC+ΣW. Its actual chart tables are P/A,C/B,W/B
at scale ε=B/A. If 0<ε≤.01 and these chart masses lie within
two percent of the reference, the free minimum of
[#8289](https://github.com/isogeny-labs/crypto/pull/8289)
is strictly above its value M* at zero. We will force this
contradiction by two different comparisons.

## Folding a light triangle into its face

Let b be the least original heavy marginal on an intact coordinate
face. Suppose δ=B/b²≤3·10⁻⁹. Then b≤1/4, B≤δ/16 and A≥1−2B.
Identify each light vertex with the heavy one directly below it.
Add W to P on the corresponding three by three submatrix, obtaining
P' of total T=A+ΣW≤1 and row sums a_i≥m_i−B on the face.

Use the reduced law P'/T,C/B,W/B. Its unnormalized horizontal
label sums in P' are exactly s_w, even for arbitrarily small
labels. Its cross labels use exactly the original cross sums
before normalization. For the reduced costs of #8449 the common
normalization factor is T. For example the new heavy cost is
T(P_ij+W_ij)²/(a_i a_j s_w), taking W zero outside the submatrix.
The cross cost is T C_ij²/(a_i m_j s_w) and the light cost is
T W_ij²/(m_i m_j s_w).

Put c=(1−δ/4)⁻². Since B/b≤δ/4, the new costs are at most
c(z+e), where e is supported on the heavy block and equals
2W_ij/b² there. Indeed 2P_ij W_ij+W_ij²≤2s_w W_ij.
In particular Σ e≤2δ.

At z+e the row and label sums are at most M+2δ. Each sum of squared
row costs E_i increases by at most 4Mδ+4δ². Evaluating the circle
denominators at M, each old denominator was at least 1/2 and
therefore loses at most a fraction 3δ, since 4(M+δ)<3M².
The new diagonal numerators add at most 4δ to the circle sum
with the old denominators. Thus the reduced law passes at

    c (M+4δ)/(1−3δ) < H.

Its light chart masses agree with the original ones. The heavy
mass vectors differ coordinatewise by at most 2B/A<10⁻⁸
by normalization after addition. Since ε≤B/(1−2B)<.01,
the local contradiction applies. This proves the second bound.

## Selecting scales for the uniform bound

Assume μ=min m_i≤10⁻¹⁰⁸. Put r=10⁻⁹ and order masses decreasingly.
Choose the **last** gap with next mass at most r times the current
mass. Such a gap exists since the greatest mass is at least 1/7
and μ<r⁶/7. Let D be the first k sites through this gap. Put

    R=r^{−(6−k)},   U=Rμ,   η=10⁻¹⁸/R,   S=10⁻¹¹/R.

Every site off D has mass between μ and U by the choice of gap,
and U≤η. Within D take the first prefix J for which the next
mass is at most η and at most r times the last retained mass.
D itself qualifies, using the next mass outside D. In particular

    min_{i∈J} m_i ≥ η r^{k−1} = 10⁻⁶³.

Indeed each earlier step either stays above η or decreases by
a factor greater than r. For either G=D or G=J all sites off G
have mass at most η and at most r times b=min_{i∈G}m_i.

## Quantitative deletion

Set τ=4·10⁻⁵ and d=.0003. We show how to delete sites while
losing at most a fraction d of every retained row and every
used label. First, for G alone keep G by G entries on labels
with s_w≥min(τb,S). A row loses at most 7τb+7rb. A retained
label loses at most 7 min(rb,η), because each directed difference
contains at most seven cells. Both relative losses are below d.
Normalizing to total one can only help the cost comparison,
so the costs are at most (1−d)⁻³ times the original retained
costs. Since M/(1−d)³<2, D must have affine dimension at most two.

Let L consist of the sites outside the affine hull of D. Join
u,v in L if u−a=±(v−b') for some a,b' in J, identifying each
site with its vector. For any nonempty union K of connected
components and either G as above, construct three raw blocks.

* P consists of the retained G by G entries just described.
* C keeps J by K entries with s_w≥τμ, filling other G by K
  positions with zero.
* W keeps K by K entries with s_w≥S.

The following observations justify the construction.

1. A label of mass at least S has a J by J representative,
   since 7η<S. Its vector lies in the direction space of D.
   Thus every W label has a P representative. A site u in K
   paired along such a label must meet another site in L,
   necessarily in K by the edge definition.
2. A cross label lies outside that direction space, hence
   s_w≤7U. For a retained cross label every cell with one
   endpoint in J has its other endpoint in K by the signed
   edge definition. Both orientations are accounted for
   by C and its transpose. Any missing cell has both endpoints
   off J and one off D. By q_ij²≤2m_i m_j s_w the lost fraction
   is at most 7√(2ηR/τ)<d.
3. Each row u in K loses at most 7τ m_u. A cell to J dropped
   by the cross cutoff is below τμ. For a cell to a site off J
   on a vector outside the direction space, q_uj/m_u is at
   most √(14ηR)<τ. On a vector in the direction space the
   partner is outside D, and a dropped cell has s_w<S by
   observation 1. Its relative size is at most √(2RS)<τ.

Normalize P by its total T, and C,W by their combined total.
This gives a reduced law on G and K. Its heavy masses come
from P alone, and its light masses from Cᵀ and W. Use horizontal
label sums from P alone and cross sums from C over both signs
of the label, counting each cross entry once. These cross sums
equal oriented sums with the transpose included. All costs are
at most (1−d)⁻³ times the old costs, because each of the three
raw denominator factors retains at least a fraction 1−d and
normalization contributes just T≤1.

Consequently, whenever G∪K spans dimension three it must contain
all seven sites. Otherwise lift the normalized blocks X,Y,Z to
X,tY,tYᵀ,tZ and divide by their grand total. As t decreases to
zero all costs converge to the reduced ones. Horizontal and
cross labels are disjoint and every used light label has a
positive heavy denominator. The reduced budget is strictly
below two, so the lift passes at a slightly larger budget still
below two for sufficiently small positive t. This contradicts
the small-site obstruction.

## Finite enumeration and the last comparison

The determinant enumeration in check.cpp tests all D,J and
all permitted G,K. The only survivors have D=J and L the
whole complement, with site masks Σ 2ⁱ equal to

    15 22 25 37 42 51 60 67 76 85 90 102 112.

Take G=D and K=L. This gives a reduced law below two. The
seven triangle cases are impossible by the three-site
certificate of [#8264](https://github.com/isogeny-labs/crypto/pull/8264).
The diagonal rectangles are impossible by
[#8266](https://github.com/isogeny-labs/crypto/pull/8266).
Only coordinate faces 15,51,85 remain.

Now k=4, R=10¹⁸, U≤10⁻⁹⁰ and b≥10⁻⁶³.
Repeat the block construction with

    τ'=10⁻¹⁰,   S'=10⁻²²/R,   d'=10⁻⁹.

All sites off G now have mass at most U. For P the relative
row loss is at most 7τ'+7U/b and the relative label loss at
most 7U/min(τ'b,S'). Both are below d'. The other estimates
above hold with η replaced by U and the primed constants.
In particular 7U<S', 7√(2UR/τ')<d', and both √(14UR)
and √(2RS') are below τ'. Thus the new reduced budget is at
most M/(1−d')³<H.

Compare these reduced masses to the actual chart of the
original table on this face. The P rows retain at least 1−d'
of each original heavy marginal and hence at least that
fraction of each original heavy block row. The same bound
holds on light rows. Normalizing each layer changes each
coordinate from the actual chart by at most d'/(1−d')<10⁻⁸.
Also B≤7U and A≥1−2B, so ε=B/A<.01. The local contradiction
proves the uniform bound.

## Replay and scope

Run `sh replay.sh` with GNU C++17 and GMP. The first native
program checks affine dimensions by determinants and computes
the signed graph closure independently of the earlier census.
The second uses exact rationals to verify the scale inequalities,
the fold and the reference margin. It includes the twenty floors
of #8280 in units of 10⁻²⁵. No random sampling is used.

The initial compactness argument is in [initial.md](initial.md).
The quantitative result leaves a closed search set inside the
positive marginal simplex. At an absent label, q_ij≤s_w gives
q_ij²/s_w≤s_w, so the extended costs are continuous there
under the stated marginal bounds. In particular any strict improvement
on M* has an attained interior optimum.
