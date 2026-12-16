# A joint light-edge bound on the punctured cube

Every symmetric probability table with positive marginals passing
at budget two on the binary cube punctured at 111 leaves

* **more than .002601 mass outside every singleton**, and
* **more than .0025 mass outside every pair**.

This improves .0025 and .001296 respectively in
[#8477](https://github.com/isogeny-labs/crypto/pull/8477).
The new idea is to use the three nonzero classes of a binary
quotient. Each edge joining two classes can cause a contact error
only in the third. We can therefore bound all these errors and
the direct light-row contributions by one weighted sum of edges.

Write q for the table, m for its marginals and s for the mass on
a directed **real** difference j−i. Costs z_ij=q_ij²/(m_i m_j s)
are zero at absence. Each row and directed label sum of z is at
most two and

    Σ_i z_ii/(1−Σ_j z_ij²/8) ≤ 2.

The same bounds apply at the smaller boundary minimum by
monotonicity. For a nonzero difference we can count each undirected
edge of its unsigned label once, as q and z are symmetric. Its
edges form a matching since no binary point is a proper midpoint.

## Singleton and the second-largest mass

Use the singleton argument of #8477 with U≤.002601 and t=√U≤.051.
For clarity, choose three light sites successively by largest mass
outside the current affine hull, starting with the heavy singleton.
The contact at each chosen site leaves the old hull. For any such
label the heavy contact mass f is at most the chosen mass B, and
the products of endpoint masses of remaining edges sum to P≤BU
by matching. Thus (s−f)²≤2sP by label Cauchy, and s≤1.08B
since .08²>2·1.08·.002601.

Use A for the sum of the three heavy contact fractions, H for
the sum of loop fractions, F and M for their respective cost
sums and R for the remaining costs of these three light rows.
The heavy loop cost is x. Write tE for the sum of (f−f²/s)/B
over the three contacts, and tJ for the remaining light fractions.
Zero labels contribute zero. As in #8477,

    3 ≤ H+F+t(E+J),    A ≤ F+tE,    F+x ≤ 2,
    E² ≤ 6A,    J² ≤ 5.16R,    H² ≤ 3M,    R+F+M ≤ 6.

Indeed (f−f²/s)²≤2fP. For J the other partners outside the
old hull weigh at most B each, and their distinct unsigned label
totals sum to at most U. Partners inside the hull have label
totals at most 1.08B. The first choice has no inside light
partners, giving coefficients 1, 2.08, 2.08 in row Cauchy.
Loop fractions are at most the square roots of their costs.

The heavy loop mass divided by its marginal is at least
(1−2U)/(1−U)>.997. Thus x≥.994 and its circle term is at least
1.134. Hence H²≤3·.866, giving H≤1.612. Initially E+J≤10
from A≤3, R≤6. Now E²≤6(1.006+.051E) gives E≤2.7 and

    R ≤ 3+H−H²/3+.51 ≤ 4.26,    J ≤ 4.7.

This forces 3≤1.612+1.006+.051·7.4=2.9954, impossible.

Take the two largest marginals a≥b as the heavy pair. This pair
minimizes the outside mass U, so excluding U≤.0025 suffices.
Since U≤5b and b+U>.002601, we have **b>.00043**.

## Three classes, one error sum

Translate bits by XOR to put the heavy pair at 0,d. The cosets
of {0,d} in the binary vector space each contain two sites before
puncturing. Thus the three light cosets are nonempty and have
masses B≥C≥D>0 with B+C+D=U. Translation only reflects coordinates
of the real differences. A real difference determines the XOR of
its endpoints by its nonzero coordinates. Consequently

* Horizontal entries (loops and real steps parallel to the heavy
  step) stay in one class.
* A nonhorizontal edge inside a light class cannot share a label
  with any heavy edge.
* For a label between classes X,Y all other edges are between X,Y
  or are contacts from the heavy pair to the remaining class Z.

Select B,C if 18D≤C and all three otherwise. Denote the number
selected by n. For each class X let A_X and h_X be its fractions
of row mass in heavy contacts and horizontal entries. Write H
for the sum of selected h_X and F,G for the selected contact
costs in the two heavy rows. On a contact label with contact
mass f, Cauchy gives

    f²/s ≤ X Σ m_i z_ij,

summing over heavy endpoints i and their partners j in X. The
remaining discrepancy f−f²/s is at most s−f. Divide by X and
sum over selected labels. Each nonhorizontal light edge already
appears with the reciprocal mass of each selected endpoint class
in the direct light fractions. For a crossing edge the contact
discrepancy can add at most the reciprocal of the third class,
and only if selected. Thus

    n ≤ H+aF+bG+tE,    t=√U,
    tE = Σ_e w_e q_e.

Here the sum is over unordered nonhorizontal light edges meeting
the selection. Every crossing edge has weight W=Σ_selected 1/X.
Inside a selected X the weight is 2/X.

Let p_e count selected endpoints, and R=Σ p_e z_e. By Cauchy,

    E² ≤ V R,    U V = Σ w_e² m_i m_j s_e / p_e.

This accounts for both orientations of an edge with two selected
endpoints while spending the corresponding row costs only once.

## Bounding V

Within a class the nonhorizontal labels have no heavy contacts and
all their edges stay inside classes. The sum of endpoint products
is at most (B²+C²+D²)/4≤U²/4. Label Cauchy gives s≤U²/2.
There is at most one such edge per class, so its contribution to
V is at most U/4.

Between X,Y, label Cauchy gives (s−f)²≤2sXY and f≤Z A_Z.
Completing a square, or using s−f≤s/5+5XY/2, yields

    s ≤ (5/4) Z A_Z + (25/8) XY.

Put K=W²BCD/U and T_XY=WXY/U. Summing endpoint products at
most XY over the whole class pair, its contribution to V is at most

    [(5/4) K A_Z + (25/8) U T_XY²] / p_XY.

Write r=D/C, l=C/B, b₀=B/U for the next two calculations.

**Two classes.** K=r b₀(1+l)²≤2r≤1/9. Also T_BC≤1 and
T_BD,T_CD≤1/18. The BC term has divisor two and the others
have divisor one. Use A_D≤1 and A_B+A_C≤2−H. Then

    V ≤ (5/36)(2−H+1/2) + (25/8) U (1/2+2/324) + U/2
      ≤ .14(2−H)+.08.

**Three classes.** rK=b₀(1+r+rl)²≤(1+2r)², so K≤200/9
by (18r−1)(1−r)≥0. From WBC=B+C+BC/D and its permutations
we have T_BC≤20, T_BD,T_CD≤3. All divisors are two and
Σ A_X≤3−H. Hence

    V ≤ (5/8)(200/9)(3−H) + (25/16) U (400+18) + 3U/4
      ≤ 14(3−H)+1.7.

Write these final bounds as I(n−H)+J.

## Exact rectangle exclusion

Let x,y,z denote the two heavy loop costs and mutual cost, M the
selected loop cost and Z the selected nonloop horizontal cost
counted once. Write s₀,s_d for the loop and heavy-step totals.
The unchanged horizontal and heavy inequalities from #8477 give

    R+M+2Z+F+G ≤ N,    Z+z ≤ 2,    N=8 or 10,
    H² ≤ n(s₀ M+2s_d Z),
    ax+by+(1−U)z+aF+bG ≤ 2.

Indeed the selected classes use at most four or five rows.
With within-class shares p,1−p the two horizontal terms are at
most √((1−2p(1−p))s₀ M_X) and 2√(p(1−p)s_d Z_X).
Apply Cauchy within classes and then across them. The last
inequality follows by weighting the two heavy rows by a,b.

Set L=.0025, u=.05. Write br for the mutual mass. Cover
b∈[l,h]⊂[.00043,.5], r∈[v,w]⊂[0,1]. Define

    α=1−h−L,    β=1−l,    S=1−2lv,    T=hw+L/2.

Then α≤a≤β, s₀≤S, s_d≤T. Reject S≤0 by 2br≤1−U<1.
The smaller heavy site's total contact mass is at most √(2b)U
by row Cauchy since each contact label has total at most U.
On the heavy step the other endpoint products sum to at most
U²/4. Thus (br−(br)²/s_d)²≤br U²/2 by the same label estimate
used for singletons. Since (br)²/s_d=abz, this controls the mutual
cost even at small b. The cost floors are

    X=(1−(hw+L)/α)₊²/S,    Y=(1−w−L√(2/l))₊²/S,
    Q=(v−L√(w/(2l)))₊/β,   d=αX+lY+(1−L)Q+n−2.

Here a subscript + means maximum with zero. Then d≤H+tE.
Start f,g at zero as lower bounds on F,G. Start the upper bound e
on E at 2 or 21 by E²≤(In+J)N. Reject heavy row violations,
nonpositive circle denominators or negative available circle budget.
With c(x,z,f)=x/[1−(x²+z²+f²/5)/8], compute

    C₀=2−c(X,Q,f)−c(Y,Q,g),    M₊=C₀−C₀³/250,
    H₊=√(n[S M₊+2T(2−Q)]),    H₋=(d−ue)₊,
    P=(n−H₊−ue)₊.

Five contacts suffice for each heavy row. Each selected loop of
cost j consumes at least j+j³/8, giving M+M³/200≤C₀ and M≤M₊
by splitting at .94 C₀ as in #8477. Thus H₋≤H≤H₊, P≤aF+bG.
Reject H₋>n or d>H₊+ue. Since H²/n≤T(M+2Z)+(S−T)₊ M₊,

    W₀=(H₋²/n−(S−T)₊ M₊)₊/T ≤ M+2Z,
    R₊=N−W₀−P/β ≥ R.

Reject negative R₊. Replace e by the smaller of its old value
and √((I(n−H₋)+J)R₊), repeat the strict rejection and set

    f=(P−h(2−Y−Q))₊/β,    g=(P−β(2−X−Q))₊/h.

These use the opposite heavy row's remaining capacity. Every
iteration bounds the same hypothetical law. After eight rounds
the GMP checker requires both children of each surviving box.
Depth exhaustion fails.

## Verification and limits

Run `sh replay.sh` with GNU C++17, GMP and Python 3. Both native
programs use undefined-behavior checks. The geometry program
enumerates 21 pairs and 252 unsigned label partitions and sums
the pooled coefficient edge by edge in 15,120 rational fixtures.
GMP rejected all 3,489 two-class and 223 three-class rectangles.
The independent Fraction implementation used three initial strips,
alternating axes, ten iterations, divisor 260 and a different root
grid. It rejected 5,777 and 313 boxes respectively. Both use
integer square roots rounded outward.

Run `lean PairRefinement.lean` with Lean 4.35.0. The axiom audit
passed 78 declarations including 74 named theorems, with zero
failures and no trusted native proofs. Lean checks the cube masks,
cosets and matching properties, singleton estimates, label and
edge bounds, finite Cauchy sum, both coefficient calculations,
heavy and circle bounds, error update and rejection steps.
The assembly from an arbitrary table and the concrete rational
rectangle traversal remain outside Lean.

At off-face mass at most .002, the chart of
[#8479](https://github.com/isogeny-labs/crypto/pull/8479) now has
X>250, Y>500, XY>249000 in millionth coordinates by
`next_product`. Extending the unrestricted face exclusion to that
scale remains open.
