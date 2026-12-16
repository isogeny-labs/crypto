# Concentration by charging horizontal contacts

At budget two, every positive-marginal law on the punctured cube
has **more than .0013 mass outside each site** and **more than
.000144 outside each pair**. These improve .0004 and .00001 in
[#8452](https://github.com/isogeny-labs/crypto/pull/8452).
In particular, the pair bound increases by a factor of 14.4.

The estimates apply at the boundary minimum by monotonicity.
They supply anchor floors for [#8468](https://github.com/isogeny-labs/crypto/pull/8468).
They do not by themselves exclude a neighborhood of a four-site face.

## Setup

Take a symmetric probability table q on binary triples 0 through 6.
Write m for its marginals and s_w for the mass on the directed real
difference w=j−i. Set z_ij=q_ij²/(m_i m_j s_w), zero at absent cells.
Every row and label sum of z is at most two and

    Σ_i z_ii/(1−Σ_j z_ij²/8) ≤ 2.

Use C(x,z)=x/(1−(x²+z²)/8) for a lower bound on a circle term
using a loop cost x and one off-diagonal cost z.

Fix one or two heavy vertices and let U be the mass outside them.
For a singleton the light classes are individual sites. For a pair
with step d, project light offsets from one heavy vertex modulo
the line spanned by d and identify opposite projections.
Each class has at most two sites. Every unsigned step from a
heavy vertex to a light class determines the class. Each nonzero
step is a matching even with orientation forgotten, since no
binary site can both start and end the same step.

Start with the heavy affine hull F. Choose a class of largest mass B
outside F, then enlarge F by that class. Repeat to dimension three.
Each class lies wholly in or out and adds one dimension when chosen.
There are three choices for a singleton and two for a pair. Below,
F always means the hull immediately before the selection. Every
outside site has mass at most B. The finite geometry checks are in
[check.cpp](check.cpp).

In each selected class sum its rows and divide by B. Split this
unit mass into a heavy contact fraction A, horizontal fraction h
and other light fraction g. Horizontal means loops and, for a pair,
light steps ±d. All horizontal partners stay in the class.

## Heavy contacts and the degree bound

For each unsigned heavy contact label let f be its heavy contact
mass counted once, s its directed total, and P the sum of endpoint
mass products on the remaining light-light edges of that label.
Use zero terms at absence. By the matching and label Cauchy,

    f²/s ≤ B Σ m_i z_ij,     (s−f)² ≤ 2sP,

where i is heavy and j belongs to the class. Hence the replacement
error f−f²/s has square at most 2fP. After summing and dividing
by B the heavy fraction is at most the weighted costs plus e√U,
where e≥0 and e²≤2A ΣP/(BU).

For a singleton there is one label. Every matching edge on it
has an endpoint outside F because the step leaves the direction
space of F. Bound that mass by B and sum the opposite masses to
get P≤BU.

For a pair, consider the union of the light-light edges on the
selected labels. At each light vertex the neighbors lie in at
most two classes. In the quotient, if its offset is v and the
selected offset is c up to sign, neighbor offsets are v±c.
The independent enumeration checks 345 vertex and class cases.
For vertices inside F all neighbors are outside. For vertices
outside F count only neighbors outside. The counted neighbor
mass is at most 2B per vertex. Charging inside-outside edges
from inside and outside-outside edges from both ends gives

    ΣP ≤ 2B U_inside + B U_outside,

where the two U terms partition light mass. At the first choice
all light mass is outside. Thus for the two choices e₁²≤2A₁
and e₂²≤4A₂. With H=h₁+h₂,

    (e₁+e₂)² ≤ 6(A₁+A₂) ≤ 6(2−H),
    e₁+e₂ ≤ 4−1.5H.                                           (1)

The last line follows by expanding (e₁+e₂−2)²≥0.

## Other light entries

Two estimates keep small selected masses from causing a large error.

1. For a step leaving the direction space of F, heavy-light contacts
   have total f≤B because their light endpoints are in a single
   outside class. The matching bound gives (s−f)²≤2sBU. Therefore
   s≤1.06B for U≤.0013 and s≤1.02B for U≤.000144. Indeed for
   s/B above the proposed bound the square of s/B−1 exceeds
   2U s/B.
2. From a fixed binary vertex all distinct nonzero steps are
   distinct even up to sign. On nonhorizontal steps the sum of
   their directed totals is at most U. Each unordered edge is
   counted at most once and touches a light site. Symmetry makes
   either orientation cost the same mass.

For a selected u let v run over other light partners, omitting
horizontal entries. For v outside F use m_v≤B and estimate 2.
For v inside F use estimate 1. Thus Σ_v m_v s_(v−u)≤κ BU,
where κ=1 at the first selection, then 2.06 for a singleton
or 2.02 for a pair.

Let R be the sum of costs on these other light entries in the
selected rows. Cauchy gives g²≤κ U R after summing over u,
because Σ_u m_u=B. For a singleton R≤2. For a pair R≤4−h².
Indeed horizontal entries in those rows have cost sum at least
h² by Cauchy, since their sum of endpoint products times label
mass is at most B². This charges the horizontal part only once.

For a pair write j=g/√U and choose K=1 then K=1.425, so
j²≤K²(4−h²). The squares (j−2K)² and (5Kh−4)² give

    j ≤ 2K−Kh²/4 ≤ 2K+.16/K−.4h.

Thus j₁+j₂≤5.13−.4H. Combining with (1) bounds total errors
by **(9.13−1.9H)√U**.

## Singleton exclusion

Suppose U≤.0013. The three normalized heavy errors are at most
√2 each. The other three are bounded by √2, √4.12 and √4.12.
Their sum is below 10, so the total unnormalized allowance in
the three unit equations is at most .361.

The heavy loop has cost at least X=(1−2·.0013)². Sum the three
heavy contacts using the heavy row budget and the three loop
fractions using Cauchy and the circle budget. The resulting
necessary inequality fails by exact rational comparison,

    3 ≤ 2−X + √(3(2−C(X,0))) + .361 < 3.

## Pair exclusion

Suppose U≤L=.000144. Let the heavy masses be a≥b, their mutual
entry t=br and their loop and mutual costs x,y,z. The singleton
bound gives b>.0013−L>1/900. Summing the two selected heavy
contact charges uses disjoint classes. Weight the heavy rows by
a,b to bound those charges by 2−D where D=ax+by+(1−U)z.
Since √U≤.012, necessity gives

    D ≤ H + .012(9.13−1.9H) = .10956 + .9772 H.               (2)

For one class with mass shares p,1−p, let T sum its loop costs
and Z be the cost of its possible horizontal edge. Pad a singleton
with zero. As in #8452, Cauchy gives

    h ≤ √((1−2p(1−p))s₀ T) + 2√(p(1−p)s_d Z)
      ≤ √(s₀ T + 2s_d Z).

Across both classes sum T using the circle budget and Z using
the label budget. Since s₀≤1−2t and s_d≤t+U,

    H² ≤ 2[(1−2t)(2−C(x,z)−C(y,z)) + 2(t+U)(2−z)].

On b∈[l,h], r∈[v,w] put A=1−h−L and S=1−2lv.
Then S>0 for a feasible point. Lower bounds for x,y,z are

    X=(1−(hw+L)/A)₊²/S,   Y=(1−w−L/l)₊²/S,   Z=(v−L/l)₊/(1−l).

Each heavy loop loses at most t+U. For Z use t²/(t+U)≥t−U.
Reject a row or circle violation, otherwise set

    gap = A X + l Y + (1−L) Z − .10956,
    rad = 2[S(2−C(X,Z)−C(Y,Z)) + 2(hw+L)(2−Z)].

By (2) a positive gap requires gap²≤.9772² rad. The exact GMP
cover rejects the full rectangle [1/900,1/2] × [0,1] in 136,487
leaves. Both children are mandatory and exhausted depth fails.

## Consequence for singular ratios

Use the anchor notation of #8468. In millionths, write V for
off-face mass, X for either anchor and Y for t², the larger
small-to-large ratio. Then 2X>144−V, Y>144−V and X+Y>1300−V.
For V≤10, expanding (X−67)(Y−67)>0 gives XY>81941.
In particular the product in original units exceeds 8.1941·10⁻⁸,
including for the anchor of the row divided by w.

## Verification

Run `sh replay.sh` with GNU C++17 and GMP. The geometry and
rational programs passed separately under UBSan and matched
check.txt. Run `lean PairScale.lean` under Lean 4.35.0. The
29 named theorems include the normalized crossing estimates,
weighted degree inequality, aggregation of label errors, joint
error bound, rectangle rejection implication and anchor product
conversion. The repository axiom audit passed 33 declarations,
including generated ones, with zero failures and zero trusted
native proofs. The finite geometry, rectangle coverage and
translation from the original table remain external to Lean.
