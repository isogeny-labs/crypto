# A spectral bound on concentration near four sites

Every positive-marginal punctured-cube law passing at the boundary
minimum M* of [#8449](https://github.com/isogeny-labs/crypto/pull/8449)
has **minimum marginal greater than 6.9·10⁻¹⁹**. This improves
the 10⁻⁴⁰ floor of [#8451](https://github.com/isogeny-labs/crypto/pull/8451).

More precisely let U be the mass outside the four heaviest sites.
If U≤1.2·10⁻¹¹, those four form a coordinate face, U>4.7·10⁻¹⁶,
and each remaining site has mass greater than .0079 U. These are
necessary conditions. Whether an interior law can pass remains open.

## Setup and scales

Use the bit triples 0 through 6, symmetric probability table q,
positive marginals m, and mass s_w on real directed difference
w=j−i. Put z_ij=q_ij²/(m_i m_j s_w), zero on absent cells.
At budget M each row and directed label sum of z is at most M and

    Σ_i z_ii/(1−Σ_j z_ij²/(2M²)) ≤ M.

The tests are monotone in costs and homogeneous in costs and budget
together. Take M* < M=1.998055962 < H=1.998056. Write

    u=1.2·10⁻¹¹,   v=4.7·10⁻¹⁶,   b=4.998·10⁻⁸.

Suppose U≤u. By [#8453](https://github.com/isogeny-labs/crypto/pull/8453)
the fourth mass exceeds 5·10⁻⁸−U>b. Denote the four heavy sites
by A and the other three by J.

## Heavy table and trial costs

Let p_w be the original directed sum on A×A. Thin its cells to
q_ij p_w/s_w with zero ratios taken as zero. Denote the raw rows
by a_i and the total by T. By #8451 each heavy row loses at most
2U. Indeed each cell including those erased loses at most s_w−p_w
and row labels are distinct. Thus T≥1−8U and a_i≥(1−e)m_i
with e=2u/b. Normalizing gives X with marginals h_i=a_i/T
and directed masses D_w=p_w²/(T s_w).

The heavy costs are T m_i m_j z_ij/(a_i a_j), at most
z_ij/(1−e)². Since M/(1−e)²<2, A cannot span dimension three
by [#8256](https://github.com/isogeny-labs/crypto/pull/8256).
The determinant check leaves three coordinate faces and three
diagonal rectangles, with no further coplanar site.

On J×J take trial costs Z_jk=T z_jk and on A×J take
Y_ij=T m_i z_ij/a_i with transpose costs on the reverse block.
Use the actual costs of X on A×A. Define

    Q_jk=√(D_(k−j) Z_jk),
    V_wj=Σ_i √(h_i Y_ij),     K=Q+VᵀV,

where the sum is over heavy i with j−i equal to w up to sign,
one row of V per sign pair. Those cross labels cannot occur
within A. Let x_j=√(m_j/U), the actual unit light direction.

## Comparing the Rayleigh quotient to one

Set N_jk=q_jk/√(m_j m_k) on J. Then Q_jk=N_jk p_w/s_w.
Writing R=N−Q, the directed label test gives

    ‖R‖_F² ≤ 2 Σ_w (s_w−p_w)²/s_w ≤ 4U.

For each cross sign pair let f_w sum the heavy-to-light cells
once. Then (Vx)_w=f_w/√(U s_w). The missing mass s_w−f_w
is light-light. If L_w is the sum of the missing marginal products
in one orientation, Cauchy gives s_w−f_w≤√(2s_w L_w), hence
f_w−f_w²/s_w≤√(2f_w L_w). Across sign pairs ΣL_w≤U² and
Σf_w≤U. Since xᵀNx+Σf_w/U=1 we get

    ρ(K) ≥ xᵀKx ≥ 1−2√U−√(2U) ≥ 1−e.

## Reconstructing a reduced law

For clarity, adapt the reconstruction of
[#8270](https://github.com/isogeny-labs/crypto/pull/8270)
to both signs. Choose a nonnegative unit Perron vector y and
put α=1/ρ(K). Multiply Y by α and Z by α², so V becomes √α V,
Q becomes αQ and the new K has Ky=y. Use the updated matrices
in this paragraph. Keep only positive coordinates of y and take
light masses y_j². Use heavy block X, cross entries
(Vy)_w y_j √(h_i Y_ij) and light entries y_j y_k Q_jk.
Their light row equations follow from Ky=y. Cross sums on each
sign pair are (Vy)_w². Horizontal label masses in the reduced
test come from X alone. Thus the resulting costs agree with
the updated costs on positive cells and vanish on unused cells.
All are at most the original costs times (1−e)⁻², including
cross costs since α≤1/(1−e).

This reduced law passes below two. If any light coordinate was
dropped, lift by multiplying the cross and light blocks by t>0
and normalizing the whole table. As t tends to zero the costs
converge to the reduced costs since every used light entry has
positive D and cross labels are disjoint from heavy labels.
A slightly larger budget below two would work on five or six
spanning sites, contradicting #8256. With full support the
diagonal rectangles are excluded by
[#8266](https://github.com/isogeny-labs/crypto/pull/8266).
Only a coordinate face remains.

## Linear error on a coordinate face

Return to the unscaled trial matrices. Cross labels have no
light-light cells now. Consequently (VᵀVx)_j is exactly the
cross mass of column j divided by √(U m_j), so

    Kx=x−Rx.

For horizontal labels, s_w−p_w comes entirely from J×J. Thus

    R_jk = U √z_jk Σ_(l,r of label w in J) x_l x_r √z_lr.

By Cauchy within each label, the squared Frobenius contribution
is at most U²(Σ z_jk)² Σ x_l² x_r² on that label. Summation
gives ‖R‖_F≤2U, including when a heavy label is absent.
Also each heavy row loses at most U, since erased cross mass
is bounded by the total A-to-J mass and horizontal thinning
loss by the total J×J mass.

First, the pair restriction of #8270, equation (4), applies to
the original trial costs before Perron scaling. The heavy
equations hold by construction from X, and the full costs pass
below two. After permuting bits, cross sign pairs coincide with
upward labels. Hence for any j and P=J without j,

    λ_max(K_PP) < 1−.008.

Put l=x_j². Using Kx=x−Rx, symmetry and nonnegativity,

    .008(1−l) < x_Pᵀ(I−K_PP)x_P
               = x_j K_jP x_P + x_Pᵀ(Rx)_P ≤ l+2U.

This gives l>.0079 for the actual law, without identifying x
with the reconstructed direction.

Second, suppose U≤v. Repeat the reconstruction with e'=v/b.
The sharpened heavy loss permits this, and ρ(K)≥1−2U≥1−e'.
Now M/(1−e')²<H. The heavy localization of
[#8323](https://github.com/isogeny-labs/crypto/pull/8323)
at H gives every h_i>.13. Thus m_i≥T h_i>.1 on A.
But the coordinate folding inequality of
[#8450](https://github.com/isogeny-labs/crypto/pull/8450)
requires U>3·10⁻⁹(min_A m_i)²>u. This proves U>v.

## Global floor and verification

If U≤u, the light masses exceed .0079v. Otherwise the top five
and top six both span. Applying the spanning restriction of
#8451 twice gives U<(1+1/.00024)² min m_i. Both cases give
the stated floor.

Run `sh replay.sh` with GMP and GNU C++17. The native geometry
check enumerates all planes and tests loss identities on 48
exact dense and sparse fixtures, using raw masses instead of
square roots. The independent rational audit checks the transfer
budgets, share inequality, fold and final tail constants. The
fixtures supplement the general proof. The initial argument in
initial.md predates the linear error estimate.
