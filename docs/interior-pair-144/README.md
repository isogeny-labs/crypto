# More than 1.44 percent outside every pair

**Every symmetric probability table with positive marginals on the binary
cube punctured at 111 passing at budget two leaves strictly more than
.0144 mass outside every pair.** This increases the .01 bound of
[#8486](https://github.com/isogeny-labs/crypto/pull/8486) by 44%.
The argument below includes the inherited rectangle estimates for replay.

The key change is to use two coefficients for the smallest light class.
Giving that class weight .18 in the mass equation costs just .01 on
the discrepancy of its contacts. This lets us charge all three arrivals
against the actual weighted deficit. Near the smallest possible heavy
site we also deduct the loop and mutual costs before bounding its
contacts.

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
complement mass U is minimal among pairs. By #8486 and the
ordering of the five light sites,

    .01 < U ≤ 5b,    .002 < b ≤ (1−U)/2 < .495.

Suppose U≤L=.0144 and put t=√U≤.12. All uses of the ordering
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

Give B,C,D weights 1,1,λ, where λ is 0, .18, .4 or 1. A class is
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

with (λ,η) equal to (0,0), (.18,.01), (.4,.055) or (1,1).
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
on BD and CD. For edges inside a selected X use 2/X as an upper
bound. This also applies when X=D.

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

For the applicable price W put K=W²BCD/U and T_XY=WXY/U. Summing endpoint products at
most XY over the whole class pair, its contribution to V is at most

    [(5/4) K A_Z + (25/8) U T_XY²] / p_XY.

## The adaptive decision

Write K_v=W_v²BCD/U, c=(B+C)/U, r=D/C and l=C/B. Then

    K₀ K_v = (K₀+vc)²,    K₀ T_BC=K₀c+ηc²,
    K₀=r(1+l)²/(1+l+rl).

Thus r≤K₀≤2. The lower bound follows from 1+l+rl≤(1+l)²
and the upper from 1+l≤1+l+rl. Also T_CD≤T_BD=rc+λB/U≤r+λ.
Bound V by I(n−H)+J in each row. Both choices work at a tie.

| Mode | K₀ | λ | η | n | m | I | J |
|---|---|---|---|---|---|---|---|
| 0 | ≤.05 | 0 | 0 | 2 | 2 | .063 | .062 |
| 1 | [.05,.15] | .18 | .01 | 2.18 | 2.0324 | .662 | .049 |
| 2 | [.15,.5] | .4 | .055 | 2.4 | 2.16 | 1.261 | .091 |
| 3 | ≥.5 | 1 | 1 | 3 | 3 | 2.813 | .647 |

**Mode 0.** Use T_BC≤1, T_BD,T_CD≤.05. The BC divisor is
two and the others one. As A_D≤1 and A_B+A_C≤2−H,

    V ≤ (5/4)·.05(2−H+1/2)+(25/8)U(1/2+2·.05²)+U/2.

**Modes 1 through 3.** Use a common K' with K_λ≤K' and K_η≤λK'.
The two different coefficients matter here. For example in mode 1
K_λ can reach nearly 1.058 while λK' is only .19044. Using the
larger coefficient on BC would lose the following estimate.

    K_λ(A_B+A_C)+K_η A_D ≤ K'(A_B+A_C+λA_D) ≤ K'(n−H).

Indeed A_X+h_X≤1. All divisors are two. With Z₀ an upper bound on
T_BC²+T_BD²+T_CD² this gives

    V ≤ (5/8)K'(n−H)+(25/16)U Z₀+3U/4.

| Mode | K' | T_BC | T_BD, T_CD | Z₀ |
|---|---|---|---|---|
| 1 | 529/500 | 6/5 | 33/100 | 8289/5000 |
| 2 | 121/60 | 41/30 | 9/10 | 3139/900 |
| 3 | 9/2 | 9/2 | 2 | 113/4 |

To verify the table, bound K_v by (K₀+v)²/K₀. This convex
function takes its maximum at an endpoint of each interval.
For η the first two maxima are 64/375 and 12321/20000,
respectively. For λ the three maxima are the displayed K' values.
Use T_BC≤1+η/K₀ in the first two cases. In the last case
W₁D≥1 gives T_BC≤K₁. Substituting U≤9/625 gives the stated
outward constants. In every mode E²≤10(3I+J)≤144.

## Exact rectangle exclusion

Let x,y,z denote the two heavy loop costs and mutual cost, M the
selected loop cost and Z the selected nonloop horizontal cost
counted once. Write s₀,s_d for the loop and heavy-step totals.
Using the horizontal and heavy estimates of #8477 with the new weights gives

    R+M+2Z+F+G ≤ N,    Z+z ≤ 2,    N=8 or 10,
    H² ≤ m(s₀ M+2s_d Z),
    ax+by+(1−U)z+aF+bG ≤ 2.

Indeed the selected classes use at most four or five rows.
With within-class shares p,1−p the two horizontal terms are at
most √((1−2p(1−p))s₀ M_X) and 2√(p(1−p)s_d Z_X).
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

### Interval update

Cover b∈[l,h]⊂[.002,.495], r∈[v,w]⊂[0,1], U∈[u₀,L]
with .01≤u₀≤L≤.0144, and δ=s_d−br∈[i,j]⊂[0,.0072].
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

Reject Y+Q>2. For l<.1 repeat the small-site contact bound using
the remaining row cost. The previous Cauchy argument now gives

    e² ≤ (2−y−z) min(U,U²/b) ≤ (2−Y−Q) min(L,L²/l).

Intersect the previous bound on e with this square root and update
Y. Independently, the other edges on the heavy step have total
cost at most 2−z. Thus δ²≤(2−z)s_d P. Reject a box if

    4i² > (2−Q) T min(L²,2hL).

These tests use the same hypothetical table as the subsequent circle
and horizontal bounds. They impose necessary inequalities separately.

### Recovering a shared loop surplus

Let c₁,c₂ be the contact masses from the two heavy sites to all
five light sites. Symmetry and the total mass identity give

    c₁,c₂ ≥ 0,    c₁+c₂ ≤ U−2δ ≤ L′,    s₀ ≤ S−2(c₁+c₂).

For l≥.1 define two directions and their residual slopes. Here j denotes the second direction.

    k=(1−(hw+L′)/α)₊/S,    j=(1−w−L′/l)₊/S,
    p=k/α−k²,             q=j/l−j².

If both slopes are nonnegative replace the two individual bounds by

    X=k²(S+2L′),    Y=j²(S+2L′).

The joint gain is

    Δ=2L′ min(p+q,p+j²,q+k²).

Otherwise, and for l<.1, use the original bounds with Δ=0.
To verify the replacement, put h₁=1−(br+c₁)/a and
h₂=1−r−c₂/b. Then s₀x=h₁² and s₀y=h₂². The square
(h₁−ks₀)²≥0 gives x≥2kh₁−k²s₀, valid also when s₀=0
since then h₁=0. For k>0 we have h₁≥kS+(L′−c₁)/α.
After multiplication by k this inequality also holds at k=0.
Substitute the bound on s₀, and repeat for j. This yields

    x ≥ X + 2[p(L′−c₁)+k² c₂],
    y ≥ Y + 2[q(L′−c₂)+j² c₁].

Both bracketed terms are nonnegative. Their sum is affine in
the contact masses. The three vertices (0,0),(L′,0),(0,L′)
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
denominators and negative circle budget. Put p=4 for mode 0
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

In mode 0 fix one selected class with relative masses p,q,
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

### Iteration

Use H₊ as an upper bound for H and set

    H₋=(d−ue)₊,   P=(n−H₊−ue)₊.

Then H₋≤H and P≤aF+bG.
Reject H₋>n or d>H₊+ue. Since H²/m≤T(M+2Z)+(S−T)₊ M₊,

    W₀=(H₋²/m−(S−T)₊ M₊)₊/T ≤ M+2Z,
    R₊=N−W₀−P/β ≥ R.

Reject negative R₊. Replace e by the smaller of its old value
and √((I(n−H₋)+J)R₊), repeat the strict rejection and set

    f=(P−h(2−Y−Q))₊/β,    g=(P−β(2−X−Q))₊/h.

These use the opposite heavy row's remaining capacity. Every
iteration bounds the same hypothetical law. After the iteration limit
each checker requires both children of each surviving box.
Depth exhaustion fails.

## Consequence for the face problem

Use the millionth coordinates of [#8488](https://github.com/isogeny-labs/crypto/pull/8488).
Let X be either anchor, x its partner, V the mass outside the face
and Y a million times the larger squared satellite ratio. Then
x≤X, 10⁶x≤XY, X+x+V>14400 and Y+V>14400. The last two tests
exclude the opposite pair and the two anchors respectively.

* At V≤10000, X>2200, Y>4400 and XY>19272000.
* At V≤12000, X>1200, Y>2400 and XY>5745600.

For the first product, failure forces x≤19.272 and hence X>4380.
For the second, failure forces x≤5.7456 and hence X>2394.
Multiplication by the corresponding lower bound on Y contradicts
failure. These floors do not by themselves extend the face exclusion.

## Reproduction and proof boundary

Run `sh replay.sh` on x86-64 Linux with GNU C++17, GMP and Python 3.
The C++ builds use undefined-behavior checks and require assertions.
The GMP geometry check reconstructs all 21 pairs and 252 unsigned
label partitions, tests 15,795 contact fixtures and checks 42,840
rational pooled bounds including 15,120 visits to switching surfaces.
These fixtures test the formulas. The proof for arbitrary class
masses uses the inequalities above.

* `audit.cpp` uses IEEE binary64 in nearest mode with contraction
  off. Each arithmetic operation takes one adjacent representable
  step outwards, including the upper square root. Reciprocal
  multiplication requires a positive lower denominator. All input
  decimal endpoints are expanded by one step. Each split shares
  its actual rounded midpoint between both children. Axis weights
  are 2,1,.5,1.2 for b,r,U,δ. The program uses eleven updates,
  the cubic divisor 250 and a depth limit. It excluded 429,039 boxes.
* `verify.py` uses integers in units of 10⁻¹². Floors give lower
  bounds and negated floors of negatives give upper divisions.
  A scaled integer x has upper square root isqrt(10¹² x)+1.
  Round S,T up and lower costs and surpluses down. Test slopes by
  integer cross products. Round subtracted rebates down, horizontal
  bounds and the error charge up, and demand and required costs down.
  The search starts with three b intervals and uses axis weights
  20,12,3,9, twelve updates, the weaker cubic divisor 260 and
  H₊≤n. It excluded 708,690 boxes. An unsplittable survivor fails.

Run `lean Pair144.lean` with Lean 4.35.0. The axiom audit passed
170 declarations including 154 named theorems, with no failures
or trusted native proofs.
The module retains the #8486 estimates and its earlier specialization.
The new `contact_low`, `contact_high`, `weighted_arrivals` and
`two_prices` prove the discrepancy and weighted charge. The coefficient
lemmas bound both prices on both middle intervals. The four V bounds,
the row and step allowances, `pair144` and both face products are
included. `rectangle_step` proves the conditional interval update.
`split_axis` and `tree_sound` handle an arbitrary sequence of cuts
along all four axes, using any common pivot for the children.

The table reduction, #8486 as a prior result and the concrete arithmetic
and traversal of the two covers remain external to Lean. The full
interior comparison remains open.
