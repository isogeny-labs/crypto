# Preserving directed costs under deletion

Every positive-marginal punctured-cube law passing at the boundary
minimum M* of [#8449](https://github.com/isogeny-labs/crypto/pull/8449)
has **minimum marginal greater than 10⁻⁴⁰**. This raises the
10⁻¹⁰⁸ cutoff of [#8450](https://github.com/isogeny-labs/crypto/pull/8450).
There is also a scale-free restriction. For every proper spanning
subset, the mass outside exceeds .00024 times the least marginal
inside. Neither result settles the remaining interior.

Use the seven bit triples 0 through 6, real directed differences
w=j−i, symmetric probability table q, marginals m and label sums s_w.
At budget M the costs z_ij=q_ij²/(m_i m_j s_w), zero on absent cells,
have row and directed label sums at most M and obey

    Σ_i z_ii / (1−Σ_j z_ij²/(2M²)) ≤ M.

These tests are monotone in the costs and homogeneous in costs and
budget together. As in #8450 use M* < M=1.998055962 < H=1.998056.
The small-site theorem [#8256](https://github.com/isogeny-labs/crypto/pull/8256)
and predecessors exclude any law below two on four to six sites
spanning affine dimension three.

## Thin each label in proportion to what survives

For a set G let p_w be the original directed sum restricted to G×G.
Replace each cell there by q_ij p_w/s_w, with zero ratios taken as
zero, and erase the rest. The new raw label sum is p_w²/s_w.
Thus on retained positive cells the quotient of squared entry by
label sum is **unchanged**, however small the label.

Write b for mass off G. In a retained row each cell loses at most
s_w−p_w, whether erased or scaled. Each label occurs at most once
in the row. Summing bounds the row loss by 2b, the union bound for
at least one endpoint outside G. Dividing by the new table total
contributes that total (at most one) to each cost. Thus if
b≤δ min_G m with δ=.00024, the budget is at most

    M/(1−2δ)² < 2.

This proves the spanning restriction.

## Last small tail

Order masses decreasingly (indices now denote ranks), write t_j for
the sum after rank j, and assume μ=m_7≤10⁻⁴⁰. Put f=1+1/δ.
Take the last k in 1 through 6 with t_k≤δ m_k. Otherwise
t_(j−1)<f t_j at every step, contradicting 1≤f⁶ μ.
For D the first k vertices, write

    U=t_k ≤ R μ,    R=f^(6−k).

D is planar by the spanning restriction, so k≤4.

First exclude k=1. Write a for the largest site. For the next three
sites u, U≤f² t_3≤4 f² m_u. Every nonzero label has s_w≤2U.
For the label u→a the only cell touching a is that cell, since
no distinct binary vectors have midpoint a. By Cauchy and the
label test, the remaining mass is at most √(2s_w U²), since the
missing products m_i m_j sum to at most U². Hence setting
x_u=q_ua²/(m_u s_w) (zero if absent) loses at most
√(4U²/m_u) from q_ua/m_u, using q_ua²≤2m_u s_w.
Each other off-diagonal cell of row u away from a also contributes
at most √(4U²/m_u) in row fractions. Consequently

    q_uu/m_u ≥ 1−10⁻⁴−x_u,

since 7√(8·4 f² U)<10⁻⁴. Now z_aa≥(1−2U)² and
Σ x_u≤2−z_aa by row a. Cauchy on the three diagonal fractions
and s_0≤1 force the zero label to cost at least

    (1−2U)² + (3(1−10⁻⁴)−2+(1−2U)²)²/3 > 2.

## Two layers without a label cutoff

For k=2,3,4 set η=5·10⁻¹⁰/R. Then U≤η. Take J the shortest
nonempty prefix through rank j≤k with E=t_j≤η and E≤δ m_j.
D qualifies. Let V be the direction space of D and L the vertices
outside its affine hull. Join u,v in L when u−a=±(v−b) for some
a,b in J. Choose any nonempty union K of components and G=D or J.

Form the following raw blocks, scaling original entries.

* P on G×G uses p_w/s_w as above.
* C on G×K keeps only J×K, scaled by c_w/s_w where c_w
  counts the original directed mass on J×K and K×J together.
* W on K×K uses **p_w/s_w** as well.

Cross vectors are outside V. Positive W entries have vectors in V.
For the reduced test of #8450 horizontal sums come from P alone,
cross sums from C and its transpose. Thus all three blocks preserve
the squared-entry quotient on positive retained cells, including W.
Heavy rows in P lose at most a fraction 2δ. We bound light row
losses in Cᵀ and W for u in K.

* For w in V the partner v lies in L, so m_v≤U. If v is outside
  K, w has no J×J representative, since v−u=b−a would give
  v−b=u−a. Then s_w≤2E. Inside K the scaling loses a fraction
  at most min(1,2E/s_w) of the cell. In either case the loss
  relative to m_u is at most √(4RE), using
  q_uv/m_u≤√(2R s_w).
* Outside V we have s_w≤2U. A partner off J contributes at most
  √(4RE) in row fractions. For a partner in J, every cell on
  that label touching J meets K by signed closure. Missing cells
  have both endpoints off J and at least one off D. Their marginal
  products sum to at most 2EU. Cauchy with the label test gives
  s_w−c_w≤√(4s_w EU). Multiplying the lost fraction by
  q_uv/m_u≤√(2s_w/m_u) bounds the loss by √(8RE).

Thus each light row loses at most a fraction 7√(8RE)<2δ.
Normalize P by its total T and C,W by their combined total.
Using heavy rows from P and light rows from Cᵀ,W gives a common
factor T≤1 in all costs after normalization. The reduced budget
is therefore below two. If G∪K spans dimension three it must
contain all seven sites. Indeed multiplying both normalized cross
blocks and the light block by t and normalizing the whole table
gives costs tending to the reduced ones as t decreases to zero.
Every used horizontal label has positive heavy mass. A slightly
larger budget below two then contradicts the small-site theorem
on any proper spanning union.

## Closing the comparison

The exhaustive test in check.cpp leaves only J=D, L the full
complement and masks (bit i denotes vertex i)

    15 22 25 37 42 51 60 67 76 85 90 102 112.

Use G=D, K=L. As in #8450 the reduced triangle and diagonal
exclusions [#8264](https://github.com/isogeny-labs/crypto/pull/8264)
and [#8266](https://github.com/isogeny-labs/crypto/pull/8266)
leave coordinate faces 15,51,85. Now k=4. Since J=D, at each
earlier rank i either t_i>η or t_i>t_(i−1)/f. Hence t_1≥η,
t_3≥η/f² and m_4≥η/f²−U.

The same construction therefore loses at most a fraction d=4·10⁻⁹
in each layer row, since 2U/m_4<d and 7√(8RU)<d. The reduced
budget M/(1−d)² is below H. By the localization with slack in
#8450 a bit permutation puts the reduced layer masses inside the
two-percent reference chart with absolute margin 10⁻⁸.
The original heavy block rows are between the thinned rows and
the full heavy marginals. Original light rows have the same
relative loss bound. Normalizing each layer thus changes each
coordinate by at most d/(1−d)<10⁻⁸ between charts. The actual
scale is positive and at most U/(1−2U)<.01. The strict increase
of the chart minimum from M* in
[#8289](https://github.com/isogeny-labs/crypto/pull/8289)
contradicts passage at M*.

Run `sh replay.sh` with GNU C++17 and GMP. The determinant census
adapts #8450 and checks signed incidences exhaustively. A dense
integer fixture checks the scaling identities for every deletion
choice. The algebra above covers arbitrary zeros. A separate GMP
program checks the numerical inequalities exactly. The preliminary
threshold argument in initial.md is superseded by proportional scaling.
