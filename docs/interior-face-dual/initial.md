# Exact signed residual on an intact coordinate face

Let h and l be the original marginals divided by their layer totals
1−U and U. Use the original costs z. On each horizontal label w put

    A_w=Σ_H √(h_i h_j z_ij),   B_w=Σ_J √(l_i l_j z_ij).

The actual root of label mass is (1−U)A_w+U B_w. Let C_ij be
the cross entry divided by U, expressible exactly from h,l,z
as (1−U)√(h_i l_j z_ij) times the sum of these square roots
without the factor 1−U on that cross label. Dividing the heavy
and light row equations by their respective totals gives

    h_i=(1−U)Σ_j A_w √(h_i h_j z_ij)
        +U Σ_j B_w √(h_i h_j z_ij)+U/(1−U) Σ_j C_ij,
    l_k=(1−U)Σ_j A_w √(l_k l_j z_kj)
        +U Σ_j B_w √(l_k l_j z_kj)+Σ_i C_ik.

In particular the interior residual is affine in U at fixed h,l,z.
For a nonnegative weighted dual there is no need to bound absolute
coordinate errors. Bound just the positively weighted extra terms.
Their unweighted totals are A·B plus the cross total divided by
1−U on the heavy side and B·B on the light side. This suggests
testing boundary certificates with a direct penalty for their
largest row multiplier instead of inflating every cell cost.
