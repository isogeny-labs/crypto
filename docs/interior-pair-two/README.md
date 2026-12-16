# More than 2.25 percent outside every pair

**On the binary cube punctured at 111, every symmetric probability
table with positive marginals passing at budget two leaves strictly
more than .0225 mass outside every pair.** This improves
[#8489](https://github.com/isogeny-labs/crypto/pull/8489) by 56.25%.

The central observation is that the same two light classes control
two different estimates. When the masses inside those classes are
unbalanced, a change of weights reduces their possible horizontal
contribution. When both split substantially, a matching can use only
a fraction of their product mass. We use the latter fact to price
crossing errors. We also deduct their direct contribution from the
contact allowance, and bound the smaller heavy site's contact mass
by separating the largest light head.

Write q for the table, m for its marginals and s for the mass on
a directed **real** difference j−i. Costs z_ij=q_ij²/(m_i m_j s)
are zero at absence. Each row and directed label sum of z is at
most two and

    Σ_i z_ii/(1−Σ_j z_ij²/8) ≤ 2.

The same bounds apply at the smaller boundary minimum by
monotonicity. For a nonzero difference we can count each undirected
edge of its unsigned label once, as q and z are symmetric. Its
edges form a matching since no binary point is a proper midpoint.

## Reduction to a compact strip

Choose the largest two marginals a≥b as the heavy sites. Their
complement mass U is minimal among pairs. By #8489 and the
ordering of the five light sites,

    .0144 < U ≤ 5b,    .00288 < b ≤ (1−U)/2 < .4928.

Suppose U≤L=.0225 and put t=√U≤.15. All uses of the ordering
below are for this extremal pair. Once this case is excluded, all
other pairs follow by comparison of complement masses.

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

Give B,C,D weights 1,1,λ, where λ is 0, .18, .4 or .75. A class is
selected when its weight is positive. Write n=2+λ and m=2+λ².
For a class X let A_X and h_X be the fractions of its row
mass in heavy contacts and horizontal entries, respectively.
Set H=h_B+h_C+λh_D. Write F,G for the **unweighted** costs
of contacts with selected classes at the two heavy sites.
On a contact label with contact
mass f, Cauchy gives

    f²/s ≤ X Σ m_i z_ij,

summing over heavy endpoints i and their partners j in X. For the two classes of weight one use f−f²/s≤s−f.
For D use the sharper

    λ f ≤ f²/s + η(s−f)

with (λ,η) equal to (0,0), (.18,.01), (.4,.055) or (.75,.25).
Indeed (λ+η)²≤4η, so 4f²−4(λ+η)fs+4ηs²≥0 by completing
the square. All terms vanish at absence. Divide by X and sum.
The charged heavy costs enter with coefficient one for every
selected class. The remaining mass s−f consists of light edges
between the other two classes. On writing W_v=1/B+1/C+v/D,

    n ≤ H+aF+bG+tE,    t=√U,
    tE = Σ_e w_e q_e.

Sum over unordered nonhorizontal light edges meeting the selection.
A BC edge contributes directly to both unit-weight classes and can
pay for discrepancy on contacts to D. Thus use W_η on BC and W_λ
on BD and CD. Inside a selected X use twice its weight divided by X.

Let p_e count selected endpoints, and R=Σ p_e z_e. By Cauchy,

    E² ≤ V R,    U V = Σ w_e² m_i m_j s_e / p_e.

This accounts for both orientations of an edge with two selected
endpoints while spending the corresponding row costs only once.

## The split and the seven cases

Write K_v=W_v²BCD/U, c=(B+C)/U, r=D/C and l=C/B. Then

    K₀ K_v = (K₀+vc)²,    K₀ T_BC=K₀c+ηc²,
    K₀=r(1+l)²/(1+l+rl),   T_XY=w_XY XY/U.

Here w_XY is the applicable crossing price. Thus r≤K₀≤4/3.
For the lower bound use 1+l+rl≤(1+l)². For the upper bound,
4(1+l)≥3+2l+3l²≥r(3+2l+3l²). Also
T_CD≤T_BD=rc+λB/U≤r+λ and T_BC≤1+η/K₀.

For a light class X put σ_X=2pq if the sites form an unsigned
heavy-step edge, with p,q their fractions of X. Set σ_X=0
otherwise. Put σ=σ_B+σ_C. Each summand is at most 1/2.
Choose the mode (λ,η) by K₀ as indicated. In each row n=2+λ
and m=2+λ². Adjacent cases suffice at common endpoints.

| Case | K₀ interval | σ interval | λ | η | I | J | ρ |
|---|---|---|---|---|---|---|---|
| 0 | (0,.05] | [0,.6] | 0 | 0 | .063 | .079 | 0 |
| 1a | [.05,.08] | [0,.6] | .18 | .01 | .588 | .082 | .69 |
| 1b | [.08,.15] | [0,.6] | .18 | .01 | .470 | .105 | .54 |
| 2 | [.15,.5] | all | .4 | .055 | 1.121 | .184 | .44 |
| 3 | [.5,4/3] | all | .75 | .25 | 2.036 | .312 | .42 |
| 4 | (0,.05] | [.6,.75] | 0 | 0 | .060 | .048 | 0 |
| 5 | [.05,.15] | [.6,1] | .18 | .01 | .559 | .049 | .54 |
| 6 | (0,.05] | [.75,1] | 0 | 0 | .054 | .042 | 0 |

Case 1 uses the larger of its two error bounds in every iteration.
We claim

    V ≤ I(n−H−ρtE)+J.

First consider the part of w_e paid directly by the two endpoint
rows, before including any discrepancy from the third class.
On BC its fraction is K₀/(K₀+ηc). On BD it is at least
λ/(λ+r), since the added term is 1/C and the direct terms
include λ/D. On CD this estimate follows from B≥C. Internal
edges pay their entire price directly. All fractions are at least
ρ by the table. Consequently

    A_B+A_C+λ A_D ≤ n−H−ρtE.

### Matching restrictions

Let P_d be the sum of endpoint products on light edges joining
X,Y on one unsigned label. Write P_d≤μ_XY XY. Use μ=1 in
cases 0 through 3. When σ≥.6, both B and C contain two sites
forming horizontal edges, so D is a singleton and there are no
nonhorizontal within-class edges. For BC, complete any partial
matching to a bijection. Twice the sum of its products of relative
shares is at most the sum of all four squared shares, or 2−σ.
Each of B,C has 2pq≥.1, so each individual share is at most .95.
For σ≥.75 the bounds improve to 2pq≥.25 and share at most .86.
Thus the following fractions suffice.

| Cases | μ_BC | μ_BD and μ_CD |
|---|---|---|
| 4,5 | .70 | .95 |
| 6 | .625 | .86 |

### Prices and constants

For a nonhorizontal within-class label the endpoint products sum
to at most (B²+C²+D²)/4≤U²/4. There are no heavy contacts on
it, so label Cauchy gives s≤U²/2. At most one internal edge per
selected class contributes to V, at most U/4 per class.

For a crossing label let f be its heavy contact mass. Label Cauchy
gives (s−f)²≤2sP_d. For 0<θ<1 the square bound
s−f≤θs+P_d/(2θ) implies

    s ≤ a f + b P_d,   a=1/(1−θ),   b=a/(2θ).

Use θ=1/5 except on BD,CD when λ=.18 or .4, where θ=1/10.
Thus the available (a,b) are (5/4,25/8) and (10/9,50/9).
Across labels ΣP_d=XY and Σf≤Z A_Z, where Z is the third
class. Bounding one P_d in each product by its matching ceiling,
the contribution of XY to V is at most

    μ_XY [a K_v A_Z + b U T_XY²] / p_XY.

Here v=η on BC and λ otherwise. For λ>0 every divisor p_XY
is two. For λ=0 only BC has divisor two, the others one.

For λ=0 put k=.05, μ=μ_BC and ν=μ_BD. Use A_D≤1 and
A_B+A_C≤2−H. It suffices to take

    I ≥ (5/4)ν k,
    J ≥ (5/8)μ k + (25/8)U(μ/2+2ν k²) + j₀,

where j₀=U/2 in case 0 and zero otherwise.

For λ>0 let L₀,L₁ be the endpoints of the K₀ interval,
r₊=min(1,L₁), and use (a,b) for the BD price. It suffices that

    (a/2)ν K_λ ≤ I,    (5/8)μ K_η ≤ Iλ+ε,
    J ≥ ε + U[(25/16)μ(1+η/L₀)²+bν(r₊+λ)²] + j₀.

Here ε=.023 in case 1b and zero elsewhere, j₀=0 in case 5 and
3U/4 otherwise. Indeed the excess on A_D costs at most ε.
Since c≤1 we have K_v≤(K₀+v)²/K₀. The right side is convex in K₀,
so checking the upper bound at both endpoints suffices.
Substitution of U=.0225 verifies the table. In particular
E²≤10(In+J)≤144. The Lean theorem `price_table` evaluates
these rational tests directly in the kernel.

## Exact rectangle exclusion

Let x,y,z denote the two heavy loop costs and mutual cost, M the
selected loop cost and Z the selected nonloop horizontal cost
counted once. Write s₀,s_d for the loop and heavy-step totals.
Using the horizontal and heavy estimates of #8477 with the new weights gives

    R+M+2Z+F+G ≤ N,    Z+z ≤ 2,    N=8 or 10,
    H² ≤ m(s₀ M+2s_d Z),
    ax+by+(1−U)z+aF+bG ≤ 2.

Indeed the selected classes use at most four or five rows.
The two terms for each class are at most
√((1−σ_X)s₀ M_X) and √(2σ_X s_d Z_X) by Cauchy on
the loops and the cost identity on the single possible step.
Apply Cauchy within classes, then across them with squared weight sum m. The last
inequality follows by weighting the two heavy rows by a,b.

### Two bounds for each small-site loss

Write br for the mutual mass, so 0≤r≤1. The contacts of the
smaller heavy site with the five light sites have distinct
unsigned labels. Each corresponding matching has total at most
U. Their totals also sum to at most U, since every edge counted
touches a light site and the matchings are disjoint as edge sets.
If be is the mass of those contacts, row Cauchy gives

    b² e² ≤ 2b Σ_j m_j s_(j−i) ≤ 2b min(U²,bU).

Here i is the smaller heavy site, and the second bound uses
m_j≤b. Thus e²≤2 min(U²/b,U).

On the heavy step, let P be the sum of endpoint products over
the remaining matching edges. We have P≤U²/4 by summing the
squared endpoint sums divided by four. Also P≤bU/2 by
2m_i m_j≤b(m_i+m_j). Since (s_d−br)²≤2s_d P by label Cauchy,

    (br−(br)²/s_d)² ≤ 2br P.

At absence the left side is zero. Otherwise multiply the previous
label bound by (br/s_d)² and use br≤s_d. As (br)²/s_d=abz,

    (r−az)² ≤ r min(U²/(2b),U).

The new alternatives stay useful as b approaches the lower end
of the strip. Neither correction needs a factor growing like
1/√b there.

### The largest head limits the smaller heavy site's contacts

Let c₂=be and locally write P=Σ m_j s_(j−i) for the smaller heavy site i.
Let M,N be the two largest light masses and q the contact to the
site of mass M. The matching for that contact uses no other edge
incident with this site. The other contact matchings can charge at
most N per unit incident there. Charge every included edge to
one light endpoint, preferring the largest when present. Then

    P ≤ M(U−M)+N(M−q)+Mq ≤ M(U−M)+N(M−c₂)+Mc₂.

The second step uses M≥N and q≤c₂. If M≥c₂, substitute N≤U−M
to obtain 2P≤U²+c₂² by the square (2M−U−c₂)². Otherwise drop
the nonpositive N term and use 4M(U+c₂−M)≤(U+c₂)².
Row Cauchy gives b e²≤(2−y−z)P, hence

    b[2−b(2−y−z)] e² ≤ (2−y−z) U².

### Interval update

Cover b∈[l,h]⊂[.00288,.4928], r∈[v,w]⊂[0,1], U∈[u₀,L]
with .0144≤u₀≤L≤.0225, and δ=s_d−br∈[i,j]⊂[0,.01125].
The latter quantity counts light mass on the heavy step once
per unordered edge. Reject 5h<u₀, 2l+u₀>1 or 2i>L. Set

    α=1−h−L,    β=1−l−u₀,    S=1−2lv−2i,    T=hw+j,
    L′=L−2i,    u=√L.

Then α≤a≤β and s_d≤T. We have s₀≤S and S>0 since the
singleton light class cannot meet the heavy step and has positive
mass. For the two heavy contact masses c₁,c₂ we have
c₁+c₂+2δ≤U. Use the reduced allowance L′ for contact mass.
For x,y,z start with the lower bounds

    X=(1−(hw+L′)/α)₊²/S,
    Y=(1−w−min(L′/l,√(2 min(L,L²/l))))₊²/S,
    Q=max((v−√(w min(L,L²/(2l))))₊/β, lv²/(βT)).

A subscript + means maximum with zero. The second term of Q
uses a s_d z=b r², including at absence.

### Remaining row and step allowances

Reject Y+Q>2. Put R′=2−Y−Q. Intersect the bound on e with

    √[R′ min(L, L²/(l(2−hR′)))].

This uses P≤bU and the largest-head bound above. Recompute Y
three times. Set F′ to the minimum of L′ and the resulting upper
bounds on h e, so c₂≤F′≤L′. Independently, the other edges on the heavy step have total
cost at most 2−z. Returning to the step product sum P, we have δ²≤(2−z)s_d P. Reject a box if

    4i² > (2−Q) T min(L²,2hL).

These tests use the same hypothetical table as the subsequent circle
and horizontal bounds. They impose necessary inequalities separately.

### Recovering a shared loop surplus

Let c₁,c₂ be the contact masses from the two heavy sites to all
five light sites. Symmetry and the total mass identity give

    c₁,c₂ ≥ 0,    c₁+c₂ ≤ U−2δ ≤ L′,    s₀ ≤ S−2(c₁+c₂).

Define two directions and their residual slopes. Here j denotes the second direction.

    k=(1−(hw+L′)/α)₊/S,    j=(1−w−F′/l)₊/S,
    p=k/α−k²,             q=j/l−j².

If both slopes are nonnegative replace the two individual bounds by

    X=k²(S+2L′),    Y=j²(S+2F′).

The joint gain is

    Δ=2 min(pL′+qF′, j²L′+qF′, pL′+k²F′,
            pF′+j²(L′−F′)+k²F′).

Otherwise use the original bounds with Δ=0.
To verify the replacement, put h₁=1−(br+c₁)/a and
h₂=1−r−c₂/b. Then s₀x=h₁² and s₀y=h₂². The square
(h₁−ks₀)²≥0 gives x≥2kh₁−k²s₀, valid also when s₀=0
since then h₁=0. For k>0 we have h₁≥kS+(L′−c₁)/α.
After multiplication by k this inequality also holds at k=0.
Substitute the bound on s₀, and repeat for j. This yields

    x ≥ X + 2[p(L′−c₁)+k² c₂],
    y ≥ Y + 2[q(F′−c₂)+j² c₁].

Both bracketed terms are nonnegative. Their sum is affine in
the contact masses. The four vertices (0,0),(L′,0),(0,F′),(L′−F′,F′)
therefore give x+y≥X+Y+Δ. Both checkers round the
directions down. This preserves the
minorants since kS and jS only decrease.

By the heavy row inequality and the contact estimate we obtain

    d=αX+lY+min(α,l)Δ+(1−L)Q+n−2 ≤ H+tE.

Indeed ax+by≥αX+lY+min(α,l)Δ. The same surplus can be used
in the separate circle inequality. Let d₀ bound the true loop
denominator d₁ from above using X,Q and the lower contact cost.
Then d₀−d₁≥X(x−X)/4 and 1−d₁≥(X²+Q²)/8. Thus

    x/d₁−X/d₀ = (x−X)/d₁+X(d₀−d₁)/(d₀d₁)
               ≥ (x−X)(1+(3X²+Q²)/8).

Use the smaller slope for the sum of the two surpluses.

### Updating the remaining costs

Start f,g at zero as lower bounds on F,G and e at 12 as an upper
bound on E. Reject heavy row violations, nonpositive circle
denominators and negative circle budget. Put p=4 for λ=0
and p=5 otherwise. There are at most p selected contacts in a
heavy row. With c(x,z,f)=x/[1−(x²+z²+f²/p)/8], compute

    C₀=2−Δ(1+(3 min(X,Y)²+Q²)/8)−c(X,Q,f)−c(Y,Q,g),
    M₊=C₀−C₀³/250,
    H₊²=m min(S M₊+2T(2−Q), M₊+2T(2−Q−M₊)₊).

The second horizontal bound follows from s₀+2s_d≤1, since the
two orientations of the heavy step have equal mass. In detail,

    s₀M+2s_d Z ≤ (1−2s_d)M₊+2s_d(2−Q)
                ≤ M₊+2T(2−Q−M₊)₊.

Each selected loop of cost j consumes at least j+j³/8,
giving M+M³/200≤C₀ and M≤M₊ by splitting at .94 C₀
as in [#8477](https://github.com/isogeny-labs/crypto/pull/8477).

### Charging the horizontal edge in both loop denominators

For λ=0 fix one selected class with relative masses p,q,
p+q=1. Let z′ count its horizontal edge cost once, zero if
absent. Write d₁,d₂ for the two loop denominators and C_X for
the sum of the two loop costs divided by their own denominators.
Pad a missing site with mass and cost zero. The class fraction
h_X is a dot product with first vector

    (p√d₁, q√d₂, √(2pq))

and second vector consisting of the roots of the two circle
terms times √s₀ and the entry √(2s_d z′). This follows from
the cost identity, with zero terms at absence. Both denominators
are at most 1−z′²/8. Thus the first squared norm is at most
1−z′²/16 since p²+q²≥1/2. Concatenate the vectors from both
classes and use Cauchy. As the two z′ sum to Z,

    H² ≤ (2−Z²/32)(S C₀+2T Z).

The right side is increasing on [0,2] if 26T≥S C₀. Indeed
its derivative times 32 is 128T−2S C₀ Z−6T Z²≥0. In this
case intersect the previous bound on H₊² with the value at
Z=2−Q. This uses C₀ directly because the circle denominators
are already accounted for in the dot product.

In case 5 the third class is a singleton. Append its loop
coordinate with first squared norm at most λ². This replaces
2 by m in the previous estimate and only increases the derivative.

### One step bound for both the horizontal and row estimates

In cases 0 and 1, rescale the step coordinate in the horizontal
Cauchy inequality by √(3/2) and its partner by √(2/3).
The first squared norm grows by at most (.6+λ²/2)/2. Hence

    m′=m+.3+λ²/4,    H² ≤ m′(S M+4T Z/3).

Use this with M₊ and Z≤2−Q. In case 4 do the same rescaling
in the circle argument. The first norm grows by at most .75/2
while retaining the full deduction on the loops. This gives

    H² ≤ (2+3/8−Z²/32)(S C₀+4T Z/3).

At 17T≥S C₀ the product increases on [0,2]. Its derivative
times 96 is 304T−6S C₀ Z−12T Z²≥0. Use Z=2−Q then.

### Iteration

Intersect the stated upper bounds for H and set

    H₋=(d−ue)₊,   P=(n−H₊−ue)₊.

Then H₋≤H and P≤aF+bG. Reject d>H₊+ue. The row costs satisfy

    W₀=(H₋²/m−(S−T)₊ M₊)₊/T ≤ M+2Z.

This follows from H²/m≤T(M+2Z)+(S−T)₊M₊. In cases 0 and 1
raise W₀ to at least (3H₋²/m′−(3S−2T)₊M₊)₊/(2T) by the
rescaled inequality. Update the lower bounds on F,G by

    f=(P−h(2−Y−Q))₊/β,    g=(P−β(2−X−Q))₊/h.

Either the previous or the updated g gives

    R₊=N−W₀−P/β−(1−h/β)₊ g ≥ R,

since β(F+G)≥aF+bG+(β−h)₊G. Reject negative R₊. As
d≤H+tE, an upper bound for n−H−ρtE is n−H₋−ρ(d−H₋)₊.
This uses 0≤ρ≤1. Substitute this expression in the table
to obtain V₊ and reduce e to min(e,√(V₊ R₊)). Repeat the
strict rejection. Every iteration bounds the same law. At
the iteration limit both children must pass. The checkers
fail on exhaustion of subdivision.

## Consequence for the face problem

Use the millionth coordinates of [#8491](https://github.com/isogeny-labs/crypto/pull/8491).
Write X for either anchor, x for its partner, V for mass outside
the face and Y for a million times the larger squared satellite
ratio. Then x≤X, 10⁶x≤XY, X+x+V>22500 and Y+V>22500.
The last two inequalities exclude the opposite pair and the
two anchors respectively.

* At V≤18000, X>2250, Y>4500 and XY>20155500.
* At V≤20000, X>1250, Y>2500 and XY>6232500.

Failure of the first product gives x≤20.1555, hence X>4479.
Failure of the second gives x≤6.2325, hence X>2493. Multiplying
by the corresponding bound on Y gives a contradiction in each
case. These estimates alone do not extend the face theorem.

## Reproduction and proof boundary

Run `sh replay.sh` on x86-64 Linux with GNU C++17, GMP and Python 3.
Both builds use undefined-behavior checks and require assertions.
The GMP checks cover 21 pairs, 252 unsigned label partitions,
15,255 contact fixtures and 45,360 pooled examples. They include
17,640 switching visits and 2,160 examples with σ>.6. The examples
check formulas independently of the exhaustive covers.

* `audit.cpp` uses binary64 in nearest mode with contraction off.
  Each arithmetic operation steps one representable value outward,
  including upper square roots. Decimal input endpoints are expanded
  by one step. The shared rounded midpoint splits the axis with largest
  weighted width using weights 2,1,.5,1.2 for b,r,U,δ. Eleven
  updates use divisor 250 and the previous g. It excluded 3,811,816 boxes.
* `verify.py` uses integers in units of 10⁻¹². S,T and upper bounds
  round up by negated floor division. Lower costs, rebates and
  required charges round down. The upper square root of a scaled
  integer x is isqrt(10¹² x)+1. It starts with three b intervals,
  uses weights 20,12,3,9, twelve updates, the weaker cubic divisor
  260 and the updated g. It intersects H₊ with n and excluded
  5,786,661 boxes.

The programs were run separately with each case in its own process.
The 18 output lines in replay order are recorded in `check.txt`.

Run `lean PairTwo.lean` under Lean 4.35.0. The axiom audit passed
204 declarations including 188 named theorems, with no failures
or trusted native proofs.
The module retains the earlier estimates and includes the largest-head
bound, clipped contact polygon, matching restrictions, two horizontal
estimates, direct mass deduction, four-axis subdivision and the two
face products. `price_chord` and `price_interior` justify the coefficient
interpolation. `price_table` checks the rational constants for each case.
The table reduction, #8489 as prior input and the concrete arithmetic
and traversal of the covers remain outside Lean. The full interior
comparison is open.
