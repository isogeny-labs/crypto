# Charging the cost of within-layer contacts

Every positive-marginal punctured-cube law passing at the boundary
minimum M* leaves **strictly more than 1.94·10⁻⁸** mass outside
each intact coordinate face. This improves the 1.02·10⁻⁸ exclusion
of [#8457](https://github.com/isogeny-labs/crypto/pull/8457).

There is also a tighter localization at H=1.998056. For off-face
mass 0<U≤5·10⁻⁷ the separately normalized layer masses satisfy

    .17695 < h_i < .301,     l₄ > .36,   l₅ > .21,   l₆ > .078

after ordering the two outer light vertices. The previous heavy
interval was (.133,.348). Full exclusion through 10⁻⁷ and the
global positive-interior comparison remain open.

## Setup and continuous localization

Permute bits to take A={0,1,2,3} as the face and J={4,5,6} as the
light layer. For a symmetric probability table q let m be the
marginals, s_w the mass on real directed difference w=j−i, and
z_ij=q_ij²/(m_i m_j s_w) with zero cost on absent cells.
At budget M each row and directed label costs at most M. With
E_i=Σ_j z_ij² the circle test is Σ_i z_ii/(1−E_i/(2M²))≤M.
Write m_i=(1−U)h_i on A and m_j=U l_j on J.

Use the charts and centered penalty of #8457. Write x proportional
to √l with unit sum. Exchange low bits throughout to put x₅≥x₆.
Up to a common XOR shift on A and exchange of the last two slots,
h=n/S with n=(p,pt²,1−p,(1−p)t²w²), S=Σ n_i. The cover starts
at the proved #8457 box and stops inside

    15/32≤p≤17/32,   t≥15/16,   w≥7/8,
    23/64≤x₄≤29/64,  x₅≤27/64,  x₆≥11/64.

The starting light triangle uses x₄≥5/16 and x₅≥x₆≥1/8.
A subtriangle wholly above either inherited cap x₄≤1/2 or
x₅≤29/64 is discarded by its vertices. All other regions outside
the new window require strict exclusion or both children.

For clarity, check.cpp uses the same unscaled H tests as #8457.
For seven common nonnegative equation prices λ the upper bound
on the weighted chart residual is the maximum over i in A of

    α S [(1+α)S λ_i/n_i − Σ_A λ_k + Σ_J λ_j x_j],
    α=.000000500001.

This uses the aggregate cancellation and nonnegative row losses
in #8457. Separate convexity of S²/n_i in p,t²,w² and affinity
in x permit taking the maximum over the 24 corners. Add this
penalty to each negative weighted residual. The verifier requires
a strictly negative upper bound at every corner by nonnegative
cost prices with twice the sum of positive coefficient deficits
charged for slots in [0,2]. The interpolation corrections, signed
overflow checks and five-unit outward padding at scale 10⁹ are
unchanged. The smaller starting box improves the denominator
bounds. The initial dyadic denominators are at most 32 and the
depth guard permits only 34 further splits on a path.

The heavy conversions and Σ h_i²<.258 follow by testing linear
inequalities and ‖n‖₂<√.258 S at the eight corners using convexity
of the norm. For each light lower bound c test x_j>√c ‖x‖₂ at
the five vertices of the new polygon. Also max l_j<.58 by
x_j≤29/64 and the other two squares summing to at least
(1−x_j)²/2. Consequently Σ l_j²≤.58²+.342²+.078²<.46 by
concentration between the caps.

## Zero label and cross mass

Now assume passage at M*, hence at M=1.998055962, and suppose
U≤v=1.94·10⁻⁸. Put β=.1769, η=10⁻⁶. Every heavy m_i exceeds β.
Write s=s_0, T=√s, C=Σ_(A×J) q_ij/U, and B=Σ_J l_j √z_jj.
Let R_i=Σ_j z_ij. The matching argument in #8457 gives

    2 ≥ Σ_A m_i R_i ≥ 2−s+C−10U.

Indeed upward labels contribute at least C by weighted Cauchy,
loops at least s−2U, and internal nonloops at least 2(1−s−4U)
because each directed nonzero label is a matching. Thus C≤s+η.

We use two cases. If C≥s−.04 put g=.241. Otherwise put g=.258
and strengthen the cap to C≤s−.04. In both cases

    s−η ≤ g (2−B²/.46).                                       (1)

To see this use the circle test at two, with D_i=1−E_i/8.
The squared heavy loop root (Σ_A m_i √z_ii)² is at least s−2U
since the light loop total is at most U. It is bounded above by

    (Σ_A m_i² D_i)(2−B²/.46)

by Cauchy on each layer. The first factor is below .258.
In the first case Σ_A m_i² E_i≥(Σ_A m_i R_i)²/28 by row
Cauchy, so we can subtract (1.96−η)²/224 from .258.
This proves (1), in particular T<.72 and B<1.

## A row cannot spend its whole budget on cross cells

For a horizontal label let p_w,r_w be the heavy and light block
masses. In a heavy row i define e_i to be its lost mass on
multiplying horizontal cells by p_w/s_w and erasing cross cells.
Zero ratios are taken as zero. Fix i, write d=√z_ii, and let N
be the sum of costs of its nonloop heavy contacts. Then

    N ≥ n₀ = 2β (1−dT−η)_+² / (.301(1−T²)).                   (2)

Indeed the loop takes fraction dT, and all cross cells together
take at most U/β<η of the row. Cauchy on the rest uses
Σ_(k in A except i) m_k s_(k−i)≤.301(1−s)/2 because a row
sees at most one orientation of each opposite pair.

For the same contacts define

    D = Σ_(k in A except i) m_k r_(k−i)²/(U² s_(k−i)).

A light nonloop label has a unique representative, and the row
uses at most one orientation. Thus D≤.301 Σ_(j<k in J) l_j l_k z_jk.
Since l_j l_k/(l_j+l_k)≤(1−.078)/4,

    D ≤ .0695 (2−C−B²).                                      (3)

Here the light row costs weighted by l sum to at most two.
Their loops contribute at least B². Their cross terms contribute
at least C because on each upward label s_w≤Σ m_j z_ij by
Cauchy with the distinct heavy weights summing to at most one.

For any a in {0,.1,...,.7}, apply Cauchy to the nonloop losses,
weighting the internal cost terms by 1−a and cross costs by one.
The squared cross factor after extracting U√m_i is
Σ_(j in J) l_j s_(j−i)/U≤.58 C. The loop contributes dB after
dividing by U m_i. Using (2),(3) therefore gives

    e_i/(U m_i) ≤ dB + √[(2−d²−a n₀)
                    · (.0695(2−C−B²)/(1−a) + .58 C)/β].        (4)

The second factor increases in C throughout this price list.
The rational program audit.cpp proves the right side is below
1.98 for at least one price everywhere. It bisects the longest
side in (T,d,B) starting with [0,.72] × [0,1.5] × [0,1].
Use the upper T endpoint in the C cap and the lower one in
(1). For a lower bound on n₀ use upper d,T in the numerator
and lower T in the denominator. Discard inconsistent boxes
including n₀>2−d² with these outward bounds. Otherwise upper
bound dB by upper endpoints and use lower d,B in the radical.
Check the positive gap before squaring. Both cases together
close in 7,572 rational boxes.

## Returning to the sharp boundary certificates

In a light row j retain all cross entries and thin horizontal
cells as above. By [#8455](https://github.com/isogeny-labs/crypto/pull/8455)
the loss divided by U m_j is the l-weighted average over k of

    √(z_jj z_kk) + 1_(k≠j) z_jk.

Each bracket is at most two by the row bounds. If z_jj≤1.5 the
self term saves at least .5·.078. Otherwise for k≠j the zero
label gives z_kk≤.5 and the row gives z_jk≤.5, so the bracket
is at most 1.5 and its combined weight exceeds .42. This proves
the same strict 1.98 bound.

By #8455 the boundary row outputs at the original costs, divided
by the corresponding normalized mass, equal (1−e_i/m_i)/(1−U).
They are therefore at least 1−.98v/(1−v)>M/H. Scale costs by H/M.
The row, label and circle tests pass at H and the seven boundary
outputs dominate the required masses. Starting inside the #8457
window, the one-sided H covers of
[#8325](https://github.com/isogeny-labs/crypto/pull/8325),
[#8326](https://github.com/isogeny-labs/crypto/pull/8326) and
[#8449](https://github.com/isogeny-labs/crypto/pull/8449)
give containment in the local chart. As described in #8455 these
exclusions use nonnegative row multipliers, so equality of the
mass equations is unnecessary.

The exact reference audit from [#8450](https://github.com/isogeny-labs/crypto/pull/8450)
checks the proxy bounds expanded by 2·10⁻⁸. The containment
rounding error is below 10⁻¹² by #8449. Removing the cross
entries from the face and renormalizing moves each coordinate
by at most v/(1−2v), which together with that rounding fits
the expansion. Light proportions are unchanged. The actual
scale is positive and at most v/(1−2v)<.01, contradicting the
strict local increase of [#8289](https://github.com/isogeny-labs/crypto/pull/8289).

## Replay

Run `sh replay.sh` on x86-64 Linux with GNU C++17 and GMP.
The native cover includes 2,048 interpolation and label checks.
The separate rational audit checks the polygon, mass bounds,
reference margins, row-loss boxes and transfer thresholds.
The cited sharp covers and local theorem are dependencies.
