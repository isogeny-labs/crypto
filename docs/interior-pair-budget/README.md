# More than 360 millionths outside every pair

For a positive-marginal symmetric probability table passing at budget
two on the binary cube punctured at 111, **every pair has complement
mass strictly greater than .00036**. This improves the .000144 in
[#8469](https://github.com/isogeny-labs/crypto/pull/8469) by a factor
of 2.5. It applies at the boundary minimum by monotonicity. It supplies
new anchor floors for [#8473](https://github.com/isogeny-labs/crypto/pull/8473).
The unrestricted interior comparison remains open.

Let q be the table, m its marginals, s the total mass on each directed
real difference, and z_ij=q_ij²/(m_i m_j s_(j−i)), zero at absence.
The cost sum in each row and each directed label is at most two, and

    Σ_i z_ii/(1−Σ_j z_ij²/8) ≤ 2.

Fix two heavy sites of masses a≥b. All other sites are called light.
Assume their total U≤L=.00036. Put t=√U and u=.019≥t.

## Geometry

Project the light offsets from the first heavy site modulo the line
of the heavy step d, identifying opposite projections to form classes.
Choose the two largest classes in descending order of mass B₁,B₂.
Write i=B₁/U. Each class has at most two sites. The first class and
the heavy sites span a plane containing no other sites. Before each
choice let F be the affine hull of the heavy sites and previous choices.
The selected class has maximal mass B outside F.

For the finite checks complement bits and permute coordinates so that
the heavy sites become 0 and respectively 1,3,7 in low-bit-first
integer notation. For a vertex with bits x,y,z the projections are
(y,z), (x−y,z), (x−y,x−z) respectively. Each map has exactly the
required kernel. Lean checks on the full cube that two nonzero
projections are parallel only if equal up to sign, that no projection
is twice another up to sign, and that distinct classes occur. At most
two sites are in a class, so deleting one vertex leaves at least three
classes. The C++ check also enumerates the punctured cube directly.

A contact joins a heavy site to a selected site. An unsigned contact
label determines its class c. On that label no light-light edge
touches c, since the other projection would have to be zero or ±2c.
In the union over contact labels of c, the light neighbors of any
light site with projection v lie in at most two classes, v±c.
Any nonzero step is a matching even after orientation is forgotten.
A binary site cannot both start and end that step.

## The two errors

Sum the rows of each selected class and divide by its mass B.
Write 1=A+h+g for contacts, horizontal entries (loops and steps ±d),
and other light entries. Horizontal partners remain in the class.
Use subscripts 1,2 for the two choices and put H=h₁+h₂.

For one unsigned contact label let f be its contact mass counted once,
s its directed total and P the sum of endpoint products m_j m_k for
its remaining light-light edges counted once. Symmetry permits either
orientation. Cauchy and the matching give

    f²/s ≤ B Σ m_j z_jk,       (s−f)² ≤ 2sP,

with j heavy in the first sum. At s=0 use zero terms. Thus
(f−f²/s)²≤2fP. Summing by Cauchy gives A at most the weighted
contact costs plus et, with e≥0 and e²≤2A ΣP/(BU).

At the first selection all contributing vertices lie outside the
first class. Sum their mass times neighbor mass at most 2B₁ and
divide by two. At the second selection charge edges from the first
class once and edges wholly outside it half at each end. There are
no contributing edges wholly inside F because the step leaves F.
Each charged vertex sees at most 2B₂ outside. Thus

    ΣP₁ ≤ B₁(U−B₁),      ΣP₂ ≤ B₂(2B₁+U−B₁),
    E²=(e₁+e₂)² ≤ [2(1−i)+2(1+i)](A₁+A₂) ≤ 4(2−H).

For the second error fix a selected vertex v. For other light
partners w we bound Σ m_w s_(w−v) by κ BU. For any step leaving
the direction space of F the contacts have mass f≤B, and each
remaining edge has an endpoint outside F of mass at most B.
The matching gives (s−f)²≤2sBU. Hence s≤1.03B since
.03²>2·1.03L and (x−1)²/x increases for x≥1.

* First selection. For partners outside the class use 1.03B₁.
  Within the class a nonhorizontal step has no heavy contacts,
  by the projection check. Then s²≤2sU² gives s≤2U².
  Thus κ₁=1.03(1−i)+2U suffices.
* Second selection. For partners in the first class use 1.03B₂.
  For remaining partners use m_w≤B₂ and sum the directed totals
  over distinct unsigned nonhorizontal steps. Each unordered edge
  is counted at most once and has a light endpoint, so this sum
  is at most U. Thus κ₂=1+1.03i suffices.

Let R_j sum the costs on these other light entries in the selected
rows of class j. By Cauchy the square of the mass Bg is bounded by
R_j times Σ_v m_v κ_j BU=R_j κ_j B²U. Write J=(g₁+g₂)/t and
R=R₁+R₂. A second Cauchy yields

    J² ≤ (κ₁+κ₂) R ≤ 2.031 R.

## Coupling the budgets

Write x,y,z for the heavy loop costs and mutual cost, and F,G
for the sums of costs from each heavy site to the two selected
classes. Here F now denotes a scalar. Put D=ax+by+(1−U)z.
The heavy rows imply

    2 ≤ H+aF+bG+t(E+J),    aF+bG+D ≤ 2.

Write M for the sum of loop costs over both selected classes,
Z for the sum of costs of their horizontal nonloop edges counted
once. Symmetry and the four available rows give the key constraint

    R+M+2Z+F+G ≤ 8.

Let s₀ and s_d be the loop and heavy-step masses. In a class with
shares p,1−p and costs M_j,Z_j, padding with zero for missing entries,

    h_j ≤ √((1−2p(1−p))s₀ M_j) + 2√(p(1−p)s_d Z_j)
        ≤ √(s₀ M_j + 2s_d Z_j).

The first inequality uses Cauchy on loops, the second on the two
displayed terms. Hence H²≤2(s₀ M+2s_d Z). Also Z≤2−z and
M≤2−C(x,z,F)−C(y,z,G), where

    C(x,z,F)=x/(1−(x²+z²+F²/5)/8).

Indeed at most five other entries contribute F in that row.

## Exact rectangle test

The singleton bound in #8469 gives b>.0013−L>.0009. Write the
heavy mutual entry as br. Cover b∈[l,h]⊂[.0009,.5], r∈[v,w]⊂[0,1].
Use α=1−h−L≤a≤β=1−l, S=1−2lv≥s₀, T=hw+L≥s_d.
The sharper s_d≤br+U/2 follows by matching the remaining light
endpoints. S≤0 is impossible since 2br≤1−U<1.

The smaller heavy site's contacts with all light vertices have total
at most U and by row Cauchy at most √(2b) U, since contact labels
have mass at most U. Thus the relative loss is at most .02.
The following are lower bounds on x,y,z,D, respectively,

    X=(1−T/α)₊²/S,      Y=(1−w−min(.02,L/l))₊²/S,
    Q=v²/[(v+L/(2l))β],     d=αX+lY+(1−L)Q.

For Q use monotonicity of r²/(r+c) for r≥0, c>0.

Start with error bound e=7≥E+J by E²≤8, J²≤2.031·8.
Start the contact floors f,g at zero. Reject any violated heavy
row, nonpositive circle denominator or negative available budget.
At each round form

    C₀=2−C(X,Q,f)−C(Y,Q,g),
    H₊=√(2[S C₀+2T(2−Q)]),
    H₋=(d−ue)₊,        P=(2−H₊−ue)₊.

Then H₋≤H≤H₊ and P≤aF+bG. Reject d>H₊+ue or H₋>2.
Since H²/2≤T(M+2Z)+(S−T)₊ C₀ and F+G≥P/β, use

    W=(H₋²/2−(S−T)₊ C₀)₊/T ≤ M+2Z,
    R₊=8−W−P/β ≥ R.

Reject R₊<0. Decrease e to the smaller of its old value and
2√(2−H₋)+√(2.031 R₊), and repeat the strict rejection test.
Update the contact floors from the other heavy row's unused capacity,

    f=(P−h(2−Y−Q))₊/β,     g=(P−β(2−X−Q))₊/h.

All rounds preserve necessity for the same passing point. Six
rounds suffice for the GMP search, with both children mandatory
on any unresolved rectangle. Square roots are rounded up on a
10⁻⁷ grid and checked by squaring. Exhausted depth is an error.

## Verification

Run `sh replay.sh` with GNU C++17, GMP and Python 3. The native
geometry and GMP checks ran with undefined-behavior sanitization.
The GMP cover passed 27,592 rectangles. A separate Fraction
implementation using different initial cuts, alternating axes,
eight rounds, monotone contact floors and a 10⁻⁹ root grid
passed 43,966 rectangles. All three output lines matched.

Run `lean PairBudget.lean` under Lean 4.35.0. The repository
axiom audit passed 52 declarations, including 48 named theorems,
with zero failures and zero trusted native proofs. Lean checks
the projected geometry by kernel evaluation, both aggregated
errors, the horizontal charge, the contact and circle bounds,
the error update and strict rejection. Translating a table to the
scalar premises, the singleton theorem and both continuous covers
remain external to Lean.
