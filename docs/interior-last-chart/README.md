# Signed scale correction on the last punctured-cube chart

Every positive-marginal law on the punctured cube passing at
the boundary minimum M* leaves **strictly more than 10⁻⁷**
mass outside each intact coordinate face. This extends
[the 3.2·10⁻⁸ threshold](https://github.com/isogeny-labs/crypto/pull/8459).
The unrestricted positive-interior minimum remains open.

## Setup

Let q be a symmetric probability table on the binary triples
0 through 6. Its marginals are m. On real directed difference
w=j−i let s_w be the label total and z_ij=q_ij²/(m_i m_j s_w),
with zero cost on absent entries. Require row and directed
label sums of z at most M and

    Σ_i z_ii/(1−Σ_j z_ij²/(2M²)) ≤ M.

A law passing at M* passes at M=1.998055962. Suppose the
off-face mass is U≤10⁻⁷. Permute bits so that the face is
A={0,1,2,3} and order the light triangle J={4,5,6} by m₅≥m₆.
Let h=m/(1−U) on A and l=m/U on J. The seven exclusions
[here](https://github.com/isogeny-labs/crypto/pull/8461)
and #8459 leave U>3.2·10⁻⁸ and case 7 alone.

In list order 3,2,1,0,4,5,6 the face masses are h=n/S with

    n=(p,pt²,(1−p)t²w²,1−p),  S=Σ n_i.

Write l_j=x_j²/Σ x_k² with Σ x_j=1. The necessary window is

    31/64 ≤ p ≤ 33/64,   31/32 ≤ t ≤ 1,   15/16 ≤ w ≤ 1,
    3/8 ≤ x₄ ≤ 7/16,     x₅ ≤ 13/32,       x₅ ≥ x₆ ≥ 3/16.

## Recover the signed dependence

Write r=(h,l). Each cell has reduced root √(r_i r_j z_ij).
On a horizontal label sum these roots separately on A and J,
giving P and Q. Each horizontal cell credits its row with
its root times P in output F and its root times Q in G.
For upward cells multiply the root by the sum of roots on
that upward label. Credit this product to the light endpoint
in F and to the heavy endpoint in G.

Substitution gives √s_w=(1−U)P+UQ on horizontal labels.
An upward entry equals U(1−U) times its product before
normalization. Dividing each row by the mass of its layer
therefore gives (1−U)F+UG=r, including absent labels.

Scale z by c=H/M with H=1.998056. All cost tests now hold at H.
Primes denote evaluation on the scaled costs. Homogeneity gives
F'=cF and G'=cG. With a=U/(1−U), δ=1.9·10⁻⁸,

    r−F' = a G'−(a+(1+a)(c−1))r ≤ a G'−(a+δ)r.             (1)

This keeps the negative term even on rows with substantial
contact between layers. See [#8460](https://github.com/isogeny-labs/crypto/pull/8460)
for the Lean endpoint and cost-price implications.

## Complementary coefficients

Fix seven nonnegative prices λ. The weights on the equations
are Sλ_i/h_i on A and Sλ_i x_i/l_i on J. Below use z for the
scaled slots and d_i=√z_ii. The weighted G' has these terms.

* For i in A and j in J add Sλ_i l_j(d_i d_j+z_ij).
  These are the horizontal loop and the cross cell paired
  with itself.
* Enumerate links (i,j,u,v) with i,j in A, u<v in J and
  step i→j equal to u→v in **original** coordinates. There
  are five, since the axial light steps have two matches each
  and the diagonal has one. For each link add

      S√(l_u l_v)(λ_i√(n_j/n_i)+λ_j√(n_i/n_j))
        · (√(z_ij z_uv)+√(z_iu z_jv)).

  The first product pairs two horizontal cells. The same
  relation says i→u and j→v have equal upward label, giving
  the second product. The two prices account for the two
  heavy rows. Every distinct pair on an upward label has
  exactly one ordering with u<v.
* For i,j in J add Sλ_i x_i l_j(d_i d_j+[i≠j]z_ij).
  Each nonzero internal step there occurs once.

Take lower and upper endpoints of each n_i by monotonicity
of its positive factors. Sum them to bound S on both sides.
Let x⁻,x⁺ be the componentwise extrema over the light triangle.
Use (x⁺_i)²/((x⁺_i)²+Σ_{j≠i}(x⁻_j)²) as an upper bound on l_i.
All coefficients above are nonnegative. Using upper numerators
and lower denominators gives a common upper linear form B(X).
The weighted r is at least

    L = S⁻ (Σ_A λ_i + Σ_J λ_i x⁻_i).

## Strict test

Use the corrected interpolation of [#8325](https://github.com/isogeny-labs/crypto/pull/8325)
as in [#8449](https://github.com/isogeny-labs/crypto/pull/8449).
For the 24 corners write f(X) for the corrected negative
weighted residual. Its expectation at means p,t²,w²,x is at
least the weighted F'−r. This uses the chord for 1/w in w²,
the square root tangents and a nonpositive left correction
on the divided row. By (1), feasibility requires nonnegative
expectation of

    f(X) + a B(X) − (a+δ)L.

For each corner test strict negativity at **both** endpoints
3.2·10⁻⁸ and 1.00001·10⁻⁷ enclosing a. The expression is
affine in a. The equation prices are common across all corners
and endpoints. Cost prices may differ. For objective k+b·X and
necessary inequalities DX≤g use nonnegative u satisfying

    −k > u·g + 2 Σ_j max(0,b_j−(uᵀD)_j).

All 65 slots lie in [0,2]. The cost inequalities, including
loop squares and circle tangents, are unchanged from #8449.

## Cover and local transfer

Start at the box above times the triangle with vertices
(6,5,5), (6,7,3), (10,3,3) divided by 16. Discard triangles
lying strictly beyond either common upper cap on x₄ or x₅.
Else require strict exclusion, local containment or both children.
The four workers repeat the upper tree starting at depth 26.
At depth 42 the 16 split decisions encode a path P. The top
two bits of 2654435761 P modulo 2³² select its worker.
For each point choose any consistent path. Its assigned worker
must certify an ancestor or the entire assigned subtree. The
splits use only the geometric region, independent of prices.

Use the local test of #8449. In list order the reference proxies are

    .25440693, .25174641, .23977992, .25406674,
    .47060270, .37081377, .15858354.

Check ratios to the proxies strictly between .98001 and 1.01999.
The face comparisons after clearing S are separately affine in
p,t²,w² and are checked at all eight corners. Use the squared
share bounds above in both directions for J. The #8449 error
bound 10⁻¹² applies to these unchanged comparisons.

After undoing the shift and swapping the low bits throughout,
the reference indices are 3,1,2,0,4,6,5. Both the GMP audit and
the Lean kernel verify that expanding each proxy interval by
2·10⁻⁷ on each side still puts it inside the two-percent region
of [#8289](https://github.com/isogeny-labs/crypto/pull/8289).
They use the twenty cell floors from #8280.

Let C be the one-way cross total, D=1−U−C and ε=U/D.
Then 0≤C≤U and 0<ε<1/9000000. In the local chart divide
the face block by D and the cross and light blocks by U.
This reproduces the original law at scale ε. The light
proportions stay fixed. A face row with outgoing cross mass e
has new mass k satisfying D(k−h)=Ch−e. Hence |k−h|≤ε,
which together with 10⁻¹² fits the verified expansion.
The local strict increase at positive ε contradicts passage
at M*. Thus no local exit can contain a counterexample.

## Verification

Run `lean LocalTransfer.lean` with Lean 4.35.0. The fifteen named
theorems check the transfer estimates, proxy arithmetic, bit
permutation, triangle split and interval inequalities. They also
verify the factorization of the paired terms, bounds for the
complementary coefficients and mass, and the coverage implication
for arbitrary worker trees with the stated assignment. The local
stability theorem itself and the continuous cover are external.

Run `sh replay.sh` on x86-64 Linux with GNU C++17 and GMP.
The direct tests check 2,048 label and interpolation examples.
For the 256 case 7 examples they independently group the table
by original differences and compare every row with the complementary
coefficients at the point and with their box bounds.

The nearest binary64 arithmetic, signed 128-bit test and padded
10¹⁰ grid follow #8449. The inherited coefficient bound is
10¹⁰·200·100·201·2⁻⁵³ < 4.47 grid units. The new coefficient
paths have fewer than 100 operations, n_i>.39, x_i≥3/16,
S⁺≤2.063 and all prices λ_i≤1. The extra terms before scaling
are sums of positive products with magnitude below 100.
Even allowing 500 rounding errors along a path for products,
ratios and square roots gives less than 10⁻¹¹ absolute error
before multiplying by the scale. The final additions and the
rounding of δ and the endpoints cost less than 10⁻¹² in total
per coefficient, or .01 grid units. Together with half a unit
for nearest rounding this fits the five-unit outward allowance.
The guard at depth 70 permits at most 44 bisections.

The four workers reported 67,284 terminal visits, including
4,235 local exits. Counts include repeated upper subtrees and
inherited cap exits. The combined results matched check.txt.
The final audit build includes the additional independent
complement checks. The continuous runs used the same covering
logic before adding those tests to the no-argument audit.
The repository Lean audit checked 17 declarations including
generated declarations, with zero failures and no trusted native
proofs. This is a computer-assisted result relying on the
native verifier and the cited earlier results.
