# Concentration bounds from independent directions

Every positive-marginal law passing at budget **two** on the punctured
cube satisfies

* every site has mass strictly below .9996,
* every pair has combined mass strictly below .99999.

In particular these apply at the boundary minimum of
[#8449](https://github.com/isogeny-labs/crypto/pull/8449).
Unlike a bound obtained by adding the marginal floors of
[#8451](https://github.com/isogeny-labs/crypto/pull/8451), these
estimates use the number of independent directions still to be filled.
They leave the rest of the positive interior open.

## Tests and geometry

Use bit triples 0 through 6, symmetric probability table q, positive
marginals m, and sums s_w of entries with real difference w=j−i.
Write z_ij=q_ij²/(m_i m_j s_w), with absent entries costing zero.
At budget two each row and each directed label costs at most two,
and the circle test is

    Σ_i z_ii/(1−Σ_j z_ij²/8) ≤ 2.

Passing at a lower budget implies these tests. Set
C(x,z)=x/(1−(x²+z²)/8) for the contribution using just a loop
and one other cost. It is increasing in both arguments on the
feasible range. Each nonzero directed label is a matching even
when endpoints are considered without orientation. A point cannot
both start and end such a step in the binary cube. Symmetry gives
s_w=s_(−w) and z_ij=z_ji.

Fix one or two heavy sites H and write U for the total mass of
all remaining (light) sites. In the singleton case use singleton
light classes. For a pair with difference d, project offsets from
the first heavy site modulo the line spanned by d, and group
light sites with equal projections up to sign. No projection
vanishes. Each class has at most two members. Every label up to
sign from H to a class meets no other class on heavy-light edges.
A light edge parallel to d lies within one class and has difference
±d. These finite facts are verified in check.cpp, which uses cross
products to represent projections.

Start with the affine hull of H. Select a class of largest total
mass outside the current hull, then enlarge the hull by this class.
Repeat until dimension three. Each class is entirely inside or
entirely outside, and adds exactly one dimension when selected.
There are three selections for one heavy site and two for a pair.
For each selection let B be its mass and F the hull **before**
selection. Every site outside F has mass at most B. The total
outside is at most nB, where n is the number of light sites.

## A mass inequality for one selected class

Sum its rows and divide by B. Split the resulting unit mass into
heavy contacts, horizontal light entries (loops and, for a pair,
steps ±d), and other light entries.

**Heavy contacts.** For each relevant label up to sign orient it
one way. Let f be the mass of heavy contacts on this label,
counted once, and s its directed mass. There are no heavy-heavy
entries here. By the matching property and Cauchy,

    f²/s ≤ B Σ_(h,u) m_h z_hu,

where h is the heavy endpoint and u the light endpoint on these
contacts. This holds because Σ m_u≤B. Now s−f is light-light mass.
Write P for the sum of m_i m_j over those light-light edges.
By the directed label budget s−f≤√(2sP), giving

    f−f²/s ≤ √(2fP).

Ignore absent labels throughout. All these steps lie outside the
direction space of F, so at least one endpoint of each missing edge
is outside F. Across labels ΣP≤nBU, counting each unordered edge
once by an outside endpoint. For a singleton there is just one
contact label per selection, so matching gives ΣP≤BU by bounding
each outside mass by B and summing the other endpoints.
Since Σf≤B, the heavy fraction is bounded by

    Σ_(h,u) m_h z_hu + e₁,

where e₁≤2√U for a singleton and e₁≤5√U for a pair
(in fact √(2U) and √(10U), respectively).

**Other light entries.** Fix u in the selected class. For partners
v in F, the step leaves the direction space of F, so its directed
mass is at most nB by matching. For v outside F use m_v≤B and
sum the distinct directed masses over these nonhorizontal steps.
They total at most 2U because every such cell touches a light site.
Thus over the other light partners,

    Σ_v m_v s_(v−u) ≤ (n+2)BU,
    Σ_v q_uv ≤ √(2 m_u (n+2)BU)

by row Cauchy. Summing over at most one or two u and dividing by B
gives e₂≤4√U or e₂≤6√U respectively.

## One heavy site

Suppose U≤1/2500. Its loop cost is at least X=(1−2/2500)²
since the loop mass is at least 1−2U. The three heavy contact
bounds sum to at most 2−X plus errors by the heavy row test.
The selected horizontal fractions are q_uu/m_u=√(s_0 z_uu).
Their sum is at most √(3(2−C(X,0))) by the circle test.
Consequently

    3 ≤ 2−X + √(3(2−C(X,0))) + 18√(1/2500) < 3.

This proves the first assertion without any size condition on
the three selected masses relative to one another.

## Two heavy sites

Suppose U≤L=1/100000. Write a≥b for their masses, t for their
mutual entry, r=t/b, and x,y,z for their respective loop costs
and mutual cost. The singleton theorem gives b>1/2500−L>1/3000.
The sum of both heavy contact bounds before errors is at most

    2 − ax − by − (1−U)z

by weighting the two row budgets by a,b and using a+b≤1.

For one selected class let p,1−p be its mass shares, padding
a singleton by zero. Write D for the sum of its loop costs and
Z for the cost of its one possible horizontal edge, zero if absent.
Its horizontal fraction is at most

    √((1−2p(1−p))s_0 D) + 2√(p(1−p)s_d Z)
    ≤ √(s_0 D + 2s_d Z).

This is Cauchy first on the loops and then on the two terms.
Summing over the two selections uses ΣD≤2−C(x,z)−C(y,z)
and ΣZ≤2−z on the directed label d. Also s_0≤1−2t and
s_d≤t+U by matching. With 22√L≤.07 the necessary inequality is

    ax + by + (1−U)z − .07
      ≤ √(2[(1−2t)(2−C(x,z)−C(y,z)) + 2(t+U)(2−z)]).      (1)

## Exact exclusion of (1)

On a rectangle b in [l,h], r in [v,w] put A=1−h−L, S=1−2lv.
Then A≤a≤1−l, s_0≤S, and the following are lower bounds
for x,y,z, writing positive parts with a subscript +.

    X = (1−(hw+L)/A)_+² / S
    Y = (1−w−L/l)_+² / S
    Z = (v−L/l)_+ / (1−l).

Indeed each loop loses at most t+U from its marginal. For the
edge use t²/(t+U)≥t−U. A zero loop label forces both loop
numerators to vanish, and S is positive on any feasible box
since 2t≤1−U<1.

Reject if X+Z or Y+Z exceeds two or the two circle terms exceed
two. Otherwise the left of (1) is at least

    A X + l Y + (1−L) Z − .07,

and the radicand is at most

    2[S(2−C(X,Z)−C(Y,Z)) + 2(hw+L)(2−Z)].

The rational checker tests positivity before squaring. Bisection
covers [1/3000,1/2] × [0,1] in 5,494 rejected leaves, with no
unresolved box. This proves the pair assertion.

Run `sh replay.sh` with GNU C++17 and GMP. The two native checks
cover geometry and scalar bounds separately under UBSan. The
preliminary estimate in initial.md motivated selecting by affine
independence instead of requiring comparable light masses.
