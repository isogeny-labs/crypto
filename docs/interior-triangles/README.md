# No three sites carry all but 5·10⁻⁸ at budget two

For every positive-marginal punctured-cube law passing the row,
directed label and circle tests at two, **every triple leaves
strictly more than 5·10⁻⁸ of the mass outside**. In particular
the fourth largest marginal exceeds 1.25·10⁻⁸. This applies at
the boundary minimum of [#8449](https://github.com/isogeny-labs/crypto/pull/8449)
by monotonicity. The global comparison with the interior remains open.

The idea is to apply the trace obstruction of
[#8264](https://github.com/isogeny-labs/crypto/pull/8264) directly
to two principal submatrices. Their first Rayleigh quotients record
the fractions of mass staying inside the respective sets. This avoids
taking a boundary limit or requiring comparable exterior marginals.

## Setup

Use the three-bit vectors 0 through 6 and real differences w=j−i.
For a symmetric probability table q with positive marginals m let
s_w be the directed mass on w and z_ij=q_ij²/(m_i m_j s_w), zero
on absent cells. Every row and directed label sums to at most two
in z. Write E_i=Σ_j z_ij². The circle inequality is

    Σ_i z_ii/(1−E_i/8) ≤ 2.

Take H the top three sites in decreasing mass order. Suppose the
mass U off H is at most u=1/20000000. By the pair and singleton
bounds of [#8452](https://github.com/isogeny-labs/crypto/pull/8452),
the third and second masses satisfy

    m₃ > 10⁻⁵−u = g,     m₂ > (.0004−u)/2 = h.

Let K be the sites outside the affine plane of H and B their mass.
There are three or four such sites. A possible fourth coplanar
site belongs to neither block. We only use 0<B≤U.

## Two Rayleigh quotients

Let P,Q be the H and K principal blocks of q_ij/√(m_i m_j).
Write tr P=1+a, tr Q=c, and p_i=P_ii. In each block take the
unit vector proportional to the square roots of its marginals.
The first Rayleigh quotient is 1−e with 0≤e≤U/(1−U)≤2u,
and the second is b=Σ_(i,j in K) q_ij/B in [0,1].
Thus a≥−e. Weighting label inequalities by s_w bounds the sum
of squared Frobenius norms by two. In orthonormal bases starting
with the two specified vectors, Cauchy on the remaining diagonal
entries gives

    (1−e)² + (a+e)²/2 + b² + (c−b)²/3 ≤ 2,
    a²/2 + b² + (c−b)²/3 ≤ 1+6u.                         (1)

For the second line use a≥−e and e≤2u.

## Weight the three full row tests by their marginals

The total available is at most two. Put s=s_0.

**Loops.** Their contribution is Σ_H m_i p_i²/s ≥ s−2U,
since Σ_H m_i p_i≥s−U and the sum is nonnegative if s≤U.
Here s>0 follows from tr P≥1−e>0.

**Internal nonloops.** Write R for their contribution. By symmetry
we can use the column weights instead of the row weights, giving

    R = Σ_(i≠j in H) q_ij²/(m_i s_(j−i)) ≥ 2−a−2u/g−u/h.

Indeed 2−a=Σ_H (1−p_i). In row i the unnormalized deficit
consists of entries to sites off H and the losses q_ij−q_ij²/s_w
on internal nonloops. Each such loss is bounded by the mass on w
outside H×H, since each internal nonzero directed label is unique
within the triangle. The same bound holds for an erased entry
if its label has no internal representative. If it has one, its
own mass still lies outside H×H. All labels within a row are
distinct, so one row loses at most 2U. Across rows erased entries
sum to at most U and internal losses to at most 2U by uniqueness.
Charging up to 2U at weight 1/g and the balance at 1/h proves
the estimate.

**Contacts with K.** Group H-to-K cells by difference up to sign.
For each group let f be its mass, and S the full mass on one
orientation, counting the transpose as needed. Light endpoints
are distinct within a group because no binary point is the
midpoint of two others. Cauchy bounds the weighted contribution
below by f²/(BS). Omit zero groups.

Every edge on this label touches K since the step leaves the
direction space of H. Every missing edge has both endpoints off H.
Let L be the sum of the missing marginal products on the chosen
orientation. The label inequality gives S−f≤√(2SL), so
f−f²/S≤√(2fL). Across groups ΣL≤BU by counting each unordered
missing edge once by an endpoint in K. Since Σf≤B, the loss
after dividing by B is at most √(2U).

If there is a fourth coplanar vertex v, the fraction of K mass
sent to v is at most √(8U). Indeed s_(v−i)≤B for i in K by
matching, as all edges on this directed label touch K and are
vertex disjoint. Thus q_iv≤√(2m_i U B), and |K|≤4.
The contact contribution is therefore at least 1−b−5√U.

Combining the three bounds with d=.012 gives

    2u/g+u/h+2u+5√u < d,
    s ≤ a+b−1+d ≤ √(3(1+6u))−1+d < 3/4,                (2)
    R ≥ 2−a−d.

Here (1) bounds a+b by weighted Cauchy.

## Circle contradiction

Since R=Σ_(i<j in H)(m_i+m_j)z_ij and the squared weights sum to
(Σ_H m_i)²+Σ_H m_i²≤2, the two orientations contribute at least
R² to the heavy row energies. Using 0≤2−a≤2+2u and convexity
on the loops yields

    Σ_H E_i ≥ (2−a)²−5d + (1+a)⁴/(27·(3/4)²).

Multiply the circle test by s. The K terms contribute at least
c²/4. For each heavy term use p_i²/D ≥ 2r p_i−r²D with
D=1−E_i/8>0, r=13/20. Tangent-bound the fourth power at t=7/4.
Using (2) on the right and adding (1) gives

    F(a,b,c) ≤ 6u+(2+5r²/8)d < .028,

where

    F = 2r(1+a)−3r²
        + (r²/8)[(2−a)² + t³(4(1+a)−3t)/(27·(3/4)²)]
        + c²/4 − 2(a+b−1) + a²/2 + b² + (c−b)²/3 − 1.

The unrestricted minimum is 154339772771/5348233267200 > .028,
a contradiction. The three largest masses maximize triple mass,
so the result holds for every triple.

## Verification

Run `sh replay.sh` with GNU C++17 and GMP. The integer geometry
check enumerates all 35 triples and verifies the contact and
matching incidences, including the 24 cases with a coplanar fourth
site. A separate exact checker eliminates the variables in the
quadratic by positive pivots and verifies the error bounds.
The earlier spectral reconstruction plan in initial.md is
superseded by the direct Rayleigh estimates above.
