# A row budget for concentration

Let a have mass 1−U. For each u outside a put r_u=m_u/U and
x_u=q_ua²/(m_u s_(a−u)), extended by zero. The sum of x_u is
at most M−z_aa. The zero label gives a second budget for
y_u=q_uu/m_u, namely Σ y_u² ≤ s_0(M−z_aa).

By #8451 the loss in replacing q_ua/m_u by x_u is at most
2√(U/r_u). For the remaining off-diagonal light cells use a
single Cauchy estimate across row u. Their labels are distinct
nonzero labels with total mass ≤2U. Therefore

    Σ_v q_uv/m_u ≤ √(Σ_v z_uv · Σ_v m_v s_(v−u)/m_u)
                 ≤ 2√(U/r_u)

where v excludes a,u. On any three light sites the two budgets
now require

    3 ≤ M−z_aa + √(3s_0(M−z_aa)) + 4√U Σ r_u^(−1/2).

Thus if U≤10⁻⁶ the third largest light share must be below .003.
Indeed otherwise the right hand side is bounded by
1 + √3 + .012/√.003 < 3, using z_aa≥(1−2U)².
The remaining challenge is to eliminate the exceptional two-site
light concentration without a lower bound on the other shares.
