# The first two leading triple-gap counts for every k ≥ 8

Fix k and let the order of the finite abelian group G grow. For a
k-subset of G, group unordered triples with repetition by sum.
Two fibers form a gap if their counts of all-distinct, doubled and
constant triples agree but their rational multiplicity-row ranks
differ. Count subsets with a gap (A) or subsets with a distinguished
unordered gap (W). Here A and W denote the limiting counts after
division by |G|^(k−2).

**Theorem.** The largest positive limits for both counts occur uniquely
on C₄ × F₂^r, with r growing. The second-largest limits occur on
C₃ × F₂^r, except for A at k=8 where C₂ × F₃^r comes second.
The sharp uniform bounds are

    second A / maximum A ≤ 4/5,      second W / maximum W ≤ 40/81.

Equality holds at k=8 and k=9 respectively. In particular a sequence
converging to more than the indicated fraction of the maximum must
eventually consist of maximizing groups.

For precision, [#8188](https://github.com/isogeny-labs/crypto/pull/8188)
reduces any subsequence with a positive limit to a further subsequence
G=K × F_p^r for p=2 or 3 with K fixed. For either count this works
because a fixed alphabet size bounds the number of gaps.
Write H=pK and h=|H|. The winning pair (p,h) is (2,2).
Second place is (2,3) except for (3,2) above. The structure theorem
gives exactly the displayed groups for these pairs, allowing elementary
factors to move between K and the growing factor. Applying the same
subsequence argument to any infinite set of exceptions proves the
eventual assertion. All statements take the group-order limit first.

## Scale and input

Multiply both limits by 1152 (k−8)! and call the results A* and W*.
Put n=k−7 and R_j=n(n+1)...(n+j−1). We use the plane classification
of [#8189](https://github.com/isogeny-labs/crypto/pull/8189) and the
proved color sums of [#8190](https://github.com/isogeny-labs/crypto/pull/8190).
On this scale their per-plane masses have multipliers

| binary type | 448 | 446 | 444 | 246 | 244 |
|---|---:|---:|---:|---:|---:|
| multiplier | 1 | 16/n | 24/R₂ | 24/R₂ | 96/R₃ |

For ternary overlap 0,1,2 they are 32/R₂, 288/R₃, 576/R₄.
These follow by dividing the labeled multiplicities by (k)_8/1152.
The ternary mass of each type is at most one, since even before
balance the nonzero target has at most h choices and the private
sum fixes one color. Ternary gaps have multiplicity one.

## Matches that need no exterior balance

In 448 and 446 the good block contributes four zero colors. For
l=4 and 3 respectively, the other block has l private colors with sum
2S in H. Count each such tuple with its S at mass 2/h^(l+1),
omitting a second good block. A private position v matches if
2v=S and its total color count equals that of zero. Each match
contributes four gaps, reduced to three for 446 with S=0. Exterior
colors are independent uniform draws.

A zero position matches automatically at S=0. For 448 exactly two
zeros occur in 6(h−1) tuples and exactly one in 4(h−1)(h−2).
Indeed a nonzero triple of sum zero has (h−1)(h−2) choices.
Three zeros would force a second good block. For 446 exactly one
zero occurs in 3(h−1) tuples, with two zeros again impossible.
Thus lower bounds for A* and W* are

    L_A(h) = 2(h−1)(4h−2)/h⁵ + (16/n) 6(h−1)/h⁴,
    L_W(h) = 32(h²−1)/h⁵     + (16/n) 18(h−1)/h⁴.

For W* these count only the marked matches at zero. For A* all
tuples with an automatic match are already counted in full.

## Uniform comparison for k ≥ 33

Let P_h bound the largest atom of the difference between counts of
two specified colors in e ≥ 25 exterior draws. Convolution cannot
increase the largest atom. For h=3 the largest coefficient of
(1+z+z²)^25 is 82176836301, less than 3^25/10, so take P₃=1/10.
For h ≥ 4 the characteristic function 1−4 sin²(t/2)/h is nonnegative.
On |t| ≤ π, use sin(|t|/2) ≥ |t|/π and 1−u ≤ exp(−u).
Fourier inversion followed by the integral over the entire real line
gives an atom bound √(πh)/(4√e) ≤ 0.09√h. Use this last expression
for P_h even when it exceeds one.

Define m=(h−1)P_h/h³ and b=(h−1)²P_h/h³. Beyond the lower bounds
above the following table bounds each contribution **before** the
plane multiplier. The W* column gives a factor multiplying the A*
bound, meaning an upper bound on gaps counted per event in that row.

| source | A* bound | W* factor |
|---|---:|---:|
| 448 nonzero positions | 8m | 4 |
| 446 nonzero positions | 6m | 4 |
| 444 | 3m (zero for h=3) | 8 |
| 246 | b | 2k |
| 244 first case | 2(h−1)f/h² | 2k |
| 244 second case | 6(h−1)/h² | 1 |

Here f=1/10 at h=3 and 1 otherwise.

* Each specified nonzero position fixes S=2v. The sum leaves
  h^(l−2) choices after fixing v. Summing over positions, v and the
  two orientations gives 2l(h−1)/h³ before the balance probability.
  Overcounting tuples already contributing to A* is harmless.
* Type 444 has mass 3(|H[2]|−1)/h³ before balance. Type 246 has
  (h−1)² choices of sum and first endpoint color at weight 1/h³.
  Both require a particular two-color difference. The equal counts
  in 246 are at most k/2, giving at most 2k gaps.
* For 244 sum the two orientation weights of #8190 over h−1 possible
  nonzero edge differences. In the first case the matched count
  equals a disjoint count or sum of disjoint counts, so is at most
  k/2. At h=3 the second equality in that case is disabled by order
  three. The remaining equality costs at most P₃. In the second case
  use the full mass without a balance discount.

For h ≥ 4 evaluate both lower-bound expressions used in the upper
estimate at h=4 since their terms decrease. Also use

    m ≤ 27/3200,    b ≤ 13/500,    (h−1)/h² ≤ 3/16.

Indeed (h−1)/h^(5/2) is decreasing there and (h−1)²/h^(5/2)
peaks at five. At h=3 use m=1/135 and b=2/135.

To make the comparison exact put x=26/n in (0,1]. Keep the 448
terms constant. Replace every other binary term by x times its value
at n=26. This bounds it above because after removing 1/n the
remaining factors decrease or stay constant, even for
k/(n+1)=(n+7)/(n+1). The automatic lower bounds are already affine
in x. Write U₃ and U₄ for the resulting upper bounds at h=3 and
uniformly over h ≥ 4. The endpoint arithmetic in [certify.cpp](certify.cpp)
gives the following exact values.

| x | count | U₃ | U₄ |
|---|---|---:|---:|
| 0 | A* | 272/1215 | 957/6400 |
| 1 | A* | 38656/110565 | 6107371/26208000 |
| 0 | W* | 1568/1215 | 591/800 |
| 1 | W* | 191024/110565 | 1294169/1092000 |

At both endpoints U₄ < L(3) and U₃ < c L(2), with c=4/5 for A*
and 40/81 for W*. Affinity proves these comparisons throughout.
The ternary multiplier sum at n=26 is already less than both constant
terms of L(3), and h=1 gives zero. This settles the infinite range.

## Exact finite certificate

Run `sh replay.sh` with C++17 and GMP. The checker uses the sibling
[limits.hpp](../color-limits/limits.hpp) from #8190, the base of this
PR. It replays the endpoints above and independently ranks the
calculator's outputs for every 8 ≤ k ≤ 32. For each prime and order h
it exhausts feasible tuples (h, |H[2]|, |H[3]|, |(2H)[2]|) by the
cyclic-factor criterion of #8190. For each prime stop when both
decreasing tail bounds from that proof lie strictly below the current
second scores, so no remaining order can change either place or tie it.
The code compares in units of 1/k! and reports the runner-up on
the starred scale. [results.txt](results.txt) lists the first excluded
orders for p=2,3 and the full runner-up labels (prime followed by
the four invariants), values and ratios. The checks require a unique
winner, and the output comparison pins every second-place label.
At eight the second A is 1/192 versus 5/768. At nine the second W
is 5/972 versus 1/96.

## Exact winner and asymptotic separation

Write P(e,h,d) for the probability that the count of one specified
color exceeds that of another by exactly d in e independent draws.
Write [a,b] for paired (A*,W*) contributions. At h=2 in binary the
exact maximum pair is the sum of

    [3/8 + 6/n, 3 + 18/n]
    [0, 3 P(k−8,2,4) + (36/n) P(k−7,2,3)]
    (24/R₂) ( (3/8) P(k−6,2,2) [1,8] + (1/8) P(k−6,2,6) [1,2k] )
    (48/R₃) P(k−5,2,5) [1,3k/2].

Indeed at S=0 the allowed private tuples in 448 and 446 have two
ones and otherwise zeros. Extra matches of those ones mark additional
gaps only. Type 444 needs an exterior difference of two. In 246
both endpoint colors are zero, requiring six, and in 244 only the
first case remains, requiring five. The last two matches force the
two global counts to be k/2. The replay checks this expression against
the full calculator throughout the finite range.

For h=3 in binary the 448 contribution alone equals

    [40/243,256/243] + (4/243) (
      P(k−8,3,3) [16,112] + P(k−8,3,6) [4,16] ).

For each nonzero v, S=2v makes only v eligible. Two copies of v
leave zero and −v in either order, giving twelve tuples. One copy
leaves either three copies of −v or three zeros, giving four tuples
each. Three copies force a discarded good block. These cases give
the stated differences and weights. This formula is also replayed.

Put g=√(3/(4πk)). As k tends to infinity the top two pairs therefore
have expansions

    first A*  = 3/8 + 6/n + O(k^(−5/2)),
    first W*  = 3 + 3 [k even] √(2/(πk)) + 18/n + O(k^(−3/2)),
    second A* = 40/243 + (80/243) g + (16/n)(12/81) + O(k^(−3/2)),
    second W* = 256/243 + (512/243) g + (16/n)(36/81) + O(k^(−3/2)).

For fixed d and e=k−O(1), the binary walk vanishes off parity
and Stirling gives √(2/(πk)) + O(k^(−3/2)) on parity. The ternary
walk gives g + O(k^(−3/2)). For the latter, Fourier inversion uses
(1+2 cos t)/3, strictly below one in absolute value away from zero
on [−π,π]. Near zero its logarithm is −t²/3 + O(t⁴). Replacing
the integrand by the Gaussian incurs error bounded by the integral
of O((t²+e t⁴) exp(−c e t²)) for some c>0, using cos(dt)=1+O(t²).
The remaining nonautomatic 446 matches thus cost O(k^(−3/2))
after the multiplier, as does marked 246. Other smaller terms satisfy
the displayed errors by the table or the exact formula.

In particular the runner-up fractions tend to 320/729 and 256/729
respectively. The bounds concern leading limits at fixed k and do
not supply a uniform finite-order error when k grows with |G|.
