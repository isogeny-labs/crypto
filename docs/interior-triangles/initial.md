# Comparing an entire exterior layer

Let D be three heavy vertices, U their omitted mass, K all
vertices outside their plane, B the mass of K. Even if B is
arbitrarily small relative to U, use the unit vector x_u=√(m_u/B)
on K. For each cross label up to sign take the heavy-light sum
f. The lost mass f−f²/s is at most √(2fP), with P the sum of
missing light-light products. Each missing pair touches K, so
ΣP≤BU. Thus the total cross loss divided by B is ≤√(2U).

Use horizontal scaling p_w/s_w from #8451 on K×K, where p_w
is the D×D sum. The loss per cell is bounded by
√(2m_i m_j) min(√s_w,2U/√s_w) ≤ 2√(U m_i m_j).
Summed over at most four exterior sites this costs ≤8B√U.
The only other light destination is a coplanar fourth site.
Such steps have s_w≤B by matching, hence their total cost in
mass is ≤√(8U) B by row Cauchy.

The raw exterior rows therefore have aggregate retention
at least 1−13√U. The next step is to realize this Rayleigh
bound by a reduced law using the Perron vector on its support.
The heavy loss is at most 2U/min_D m, with the denominator
bounded from below by (10⁻⁵−U)/5 via #8452 for the top three.
