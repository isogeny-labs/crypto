# A finite-scale exclusion near every coordinate face

For the punctured cube, any positive-marginal law passing at the
boundary minimum M* must put **strictly more than 8.5·10⁻¹⁰**
of its mass outside each intact coordinate face. There is no
hypothesis on the marginal ratios. This improves the coordinate
cutoff 4.7·10⁻¹⁶ from [#8454](https://github.com/isogeny-labs/crypto/pull/8454).
The unrestricted positive interior remains open.

The main observation is that the boundary dual certificates only
require one-sided inequalities. We bound the deficit of the actual
row equations at positive scale, then run a coarse cover before
using the sharper boundary covers.

## Raw mass deficits

Permute bits so the face A is 0 through 3 and its complement J
is 4 through 6. Let q be a symmetric probability table with positive
marginals m and directed sums s_w on real bit differences w=j−i.
The costs z_ij=q_ij²/(m_i m_j s_w) vanish on absent entries. At
budget M the row and directed label sums of costs are at most M and

    Σ_i z_ii/(1−Σ_j z_ij²/(2M²)) ≤ M.

Use M* < M=1.998055962 < H=1.998056. Suppose the mass U on J
is at most u=8.5·10⁻¹⁰. Put h_i=m_i/(1−U) on A and l_j=m_j/U
on J. By the triple bound [#8453](https://github.com/isogeny-labs/crypto/pull/8453)
every m_i on A exceeds 5·10⁻⁸−u>4.9·10⁻⁸.

Let p_w sum q on A×A. For each row keep within-layer entries
multiplied by p_w/s_w, using zero for absent labels. Keep cross
entries in light rows only. Denote the discarded mass by e_i.
These are auxiliary row sums, with no symmetry requirement.
We claim

    e_i ≤ √(6m_i) U on A,       e_j ≤ 2U m_j on J.           (1)

On horizontal labels put B_w=(s_w−p_w)/√s_w, zero at absence.
Label Cauchy gives B_w²≤2 Σ m_j m_k over light cells on w,
hence Σ B_w²≤2U². In a heavy row divide losses by √m_i.
Each term is √z_ij times √m_j B_w for horizontal cells or
√m_j √s_w for cross cells. The squared second factors sum
to at most 2U²+U², using distinct row labels, m_j≤U on J
and s_w≤U on cross labels. Apply the row budget.

For light nonloops the directed difference within J is unique,
so the loss is q_jk²/s_w=m_j m_k z_jk. For the loop it is
m_j √z_jj Σ_(k in J) m_k √z_kk. A direct bound on these two
parts separately would double count. Instead write the combined
loss divided by m_j as

    Σ_(k in J) m_k [√(z_jj z_kk) + 1_(k≠j) z_jk].

For k≠j both z_jj and z_kk are at most 2−z_jk by symmetry
and the two row bounds. Each bracket is therefore at most two.

## What the cover tests

Form the boundary right sides from h,l and the original z using
the square-root expansion of [#8308](https://github.com/isogeny-labs/crypto/pull/8308).
Explicitly, a horizontal cell contributes √(r_i r_j z_ij)
times the sum of √(h_a h_b z_ab) over heavy pairs on its
label, with r=h or l according to the layer. A cross cell
contributes only to its light row, as √(h_i l_j z_ij) times
the sum of these roots over the same upward label. Let F_i
denote the resulting row sums. Substitution gives exactly

    F_i = (m_i−e_i)/(1−U)² on A,
    F_j = (m_j−e_j)/(U(1−U)) on J.

Thus F_i≥.99999 r_i by (1). The left and right sides in the
checker are multiplied by the same positive row factors as in
#8308 equations (2),(3). All right sides are homogeneous of
degree one in costs.

### First cover

At budget H the new check.cpp proves that these relaxed inequalities
force **every h_i>.0156**. The code adapts #8308 with the following
changes.

* Use the entire ordered light triangle x₅≥x₆≥0, x₄≥0, Σx=1,
  with x proportional to √l. Swap the low bits first if needed.
* Multiply the corrected constant column by .99999. The interpolation
  bounds on the left scale by the same positive factor, including
  the variance correction. Right sides are unchanged.
* Use H throughout. In the eight charts the heavy weights before
  normalization are p, pt², 1−p, (1−p)t²w² up to the second
  pair order and common XOR shift. Their sum is at most two.
  Skip only when the lower endpoint estimate for
  min(p,(1−p)w²)t² reaches 1/32. The products and subtraction
  have absolute rounding error below 10⁻¹², so this implies
  the stated floor.

For the other boxes use the same 24-corner proof and padded
integer verification as #8308. In particular, for common nonnegative
equation weights, write the negative weighted left-minus-right
residual at a corner as c₀+c·X. The 65 cost slots X are bounded
by two. For the cost inequalities AX≤b the verifier requires
nonnegative prices d with

    −c₀ > d·b + 2 Σ_j max(0,c_j−(dᵀA)_j).

The mean corrected residual is at most the true residual by
the #8308 interpolation, so strict negativity at all corners
excludes a passing point. The initial triangle has denominator
two. The single extra constant multiplication preserves the
rounding allowance of #8308, even allowing 205 operations per
path in its estimate 10⁹·200·100·205·2⁻⁵³ < .46 against five
units of padding. The simplex proposes prices only.

### Light starting domain

For completeness we need the starting triangle of #8308 for the
next, sharper covers. Apply the coordinate-face matrix construction
of #8454 with this A and J. It does not require ordering the sites.
The heavy thinning loses at most U per row, so the trial costs
pass below two since

    M/(1−u/((1−u)·.0156))² < 2.

For y=√l the trial matrix satisfies Ky=y−Ry with R nonnegative
entrywise and Frobenius norm at most 2U. The two-site estimate of
[#8270](https://github.com/isogeny-labs/crypto/pull/8270), equation
(4), bounds the largest eigenvalue after removing j by 1−δ_j
strictly, where δ₄=.060 and δ₅=δ₆=.008. Taking the inner product
on the remaining coordinates as in #8454 gives

    δ_j(1−l_j) < l_j+2U.

Since Σ√l_j≤√3, this yields x₄>1/8 and x₅≥x₆>3/64.

### Transfer to the sharp covers

With the improved heavy floor, (1) now gives e_i/m_i < 1−M/H
on both layers. Consequently the scaled costs (H/M)z pass at H
and their right sides satisfy F_i≥r_i, with constant slot one.
Scaling preserves the circle denominators. No claim that these
costs arise from an exact reduced table is needed.

Specifically use the **exclusion regions at H** in #8308,
[#8323](https://github.com/isogeny-labs/crypto/pull/8323),
[#8325](https://github.com/isogeny-labs/crypto/pull/8325),
[#8326](https://github.com/isogeny-labs/crypto/pull/8326) and
[#8449](https://github.com/isogeny-labs/crypto/pull/8449), in order.
The first confines the parameters to the starting window of #8323,
the next two give the starting box of #8326, and the last two
exclude all but local containment. Each exclusion uses nonnegative
weights on the seven residuals, with independent necessary cost
inequalities from rows, labels, loop squares, circle tangents and
geometric means. Thus nonpositive residuals suffice throughout.
Boxes tested only at a lower budget are inside the next window
and are never used for exclusion here.

This puts h,l in the two-percent chart with absolute slack 10⁻⁸
by the reference audit of [#8450](https://github.com/isogeny-labs/crypto/pull/8450).
The actual light chart masses equal l. Removing the cross mass
from the heavy rows and renormalizing changes each h_i by at
most U/(1−2U)<10⁻⁸. The positive chart scale is U divided by
the heavy block total, also at most U/(1−2U)<.01. The strict
local increase of [#8289](https://github.com/isogeny-labs/crypto/pull/8289)
contradicts passage at M*.

## Replay

Run `sh replay.sh` on x86-64 Linux with GNU C++17 and GMP.
This replays the new first cover and its interpolation checks.
The separate rational audit checks all scalar thresholds and
128 raw table contractions with the maximum row cost in place
of two (for the heavy bound use the row Cauchy bound on the
light label roots summed over labels, by grouping by light row
or using uniqueness off the diagonal). The previously published
sharp covers and local theorem are dependencies, not rerun here.
