# A sharp quadratic gap for dense Macaulay elimination

**Theorem.** Let d ≥ 3 and let the characteristic of a prime field exceed d.
For reduced plane complete intersections cut out by two degree-d forms with
smooth geometric generic member, consider the three [fixed policies](PROTOCOL.md)
for returning the base Hilbert function through degree 2d−2. The largest
ratio of their full field-operation costs on a common input is Θ(d²).
The constants are uniform in the prime. The bound includes deriving the
change of frame from coefficients, applying it, undoing it to check it,
and checking the output.

This is a statement about the normalized dense suffix kernel of
[PR #7801](https://github.com/isogeny-labs/crypto/pull/7801).
For a promised complete intersection the dimensions themselves follow
from the degrees alone. The kernel is interesting because it also exposes
the initial ideal and precisely where a presentation incurs extra work.

## The universal bound

Put S = K[X,Y,Z]. In degree n=d+k, 0 ≤ k ≤ d−2, let

- W = binom(n+2,2), the number of columns,
- B = binom(k+2,2), the number of multiples of each generator,
- R = 2B, the number of rows.

Coprimality makes the map (A,B′) ↦ AF+B′G on degree-k pairs injective.
Indeed F divides B′ and k < d. This elementary instance of the
[regular sequence syzygy](https://stacks.math.columbia.edu/tag/062D)
gives rank R and quotient dimension W−R. Below degree d the dimension
is W. At degree 2d−2 it first reaches d². The pivot columns are exactly
the leading monomials occurring in that ideal component. In any nonzero
linear combination of echelon rows the earliest contributing pivot survives.

Normalizing R distinct pivots costs at least R(R+1)/2 multiplications,
even if every pivot is as far right as possible. For a linear number of
degrees near the top of the range, R is Θ(d²). Every arm therefore costs
Ω(d⁵). Each row can hit each previous pivot at most once, using at most
2W operations per hit, W multiplications and one inversion at its own
pivot. The sum across all degrees is O(d⁷). Comparing coefficients,
scanning rows and checking pivot prefixes take at most O(d⁵) tests.
One Taylor shear on one form uses T = binom(d+2,3) updates, since
the slice degrees run from 0 to d and each costs k(k+1)/2 updates.
All allowed preprocessing and its inverse checks are O(d³) or cheaper.
Even the failed selection branch pays for its attempted coefficient
calculation. Together these bounds give an O(d²) ratio. Peak storage
for the streamed dense table is Θ(d⁴) field elements.

## A family attaining the bound

Supply both arms with

    F = X^d − Z^d,     G = (X+Y+Z)^d − Z^d.

Writing U=X+Y+Z identifies this base with X^d=U^d=Z^d.
All d² geometric points lie in Z=1 and are reduced by the two independent
partials in X,U. Over the function field of the parameter line a member
is sX^d+tU^d−(s+t)Z^d. Its gradient has no projective zero because
s,t,s+t and d are nonzero there. The three singular parameters have
st(s+t)=0. The special symmetry is used to witness a worst case.

**Given coordinates.** Lexicographic order puts all B monomials divisible
by X^d first. Each multiple mF has a distinct such pivot and one tail
term −mZ^d outside the block. When reducing a row mG, with
m=X^a Y^b Z^c, earlier second-generator pivots are outside that block.
A term X^(d−i−j) Y^i Z^j in G contributes a pivot hit exactly when
i+j ≤ a. Every such multinomial is nonzero since p>d, and the removed
Z^d term cannot qualify because a ≤ d−2. Distinct qualifying terms
remain distinct after multiplication. An elimination only changes a
tail entry outside the block. Hence there are **exactly**

    H(k) = Σ_{a=0}^k (k−a+1) binom(a+2,2) = binom(k+4,4)

first-block hits, by convolution of the coefficients of (1−z)^−2 and
(1−z)^−3. Each performs at least 2(W−B+1) field operations. For
k between d/2 and d−2, H(k) is Θ(d⁴) and W−B is Θ(d²).
Summing gives Ω(d⁷), matching the universal upper bound. This argument
counts actual nonzero eliminations and needs no repeated work or search.

**Centering from the same input.** The three coefficients of G used by
the selector are 1,d,d. The two ratios are both 1. After substituting
Y−X−Z, the generators become X^d−Z^d and Y^d−Z^d.
The leading multiples in the two blocks are disjoint because n<2d.
There are zero reductions. With zero-based columns define
J(x,y,z) = (n−x)(n−x+1)/2 + z, the descending lex index.
The exact total in unit-weight field operations is

    16T + 6
    + Σ_{k=0}^{d−2} Σ_{a+b+c=k}
      [2 + 2W − J(a+d,b,c) − J(a,b+d,c)].

The constant term charges eight shears at two operations per update
(forward and inverse, two forms, two directions), three multiplications,
one inversion and two negations. Per row the bracket charges normalization
including inversion. Ranks, normalized leading entries and checked
coefficient identities are compared directly. Their tests are recorded
separately. The sum is Θ(d⁵). Dividing yields Ω(d²), as required.
One may choose a prime between d and 2d for every d by Bertrand's postulate.
For a fixed small characteristic, multinomial support and the selector
can change, so the matching construction here uses varying primes.

## Geometry and scope

Let D be the ordered row of forms. For invertible ambient H and parameter
M, the new member at v is (D M v) composed with H. Its equation pulls
back and its gradient is multiplied by the invertible transpose of H.
Thus the entire singular scheme transports, even over the algebraic
closure. Projecting the incidence correspondence transports the discriminant
locus by M inverse. The base ideal is unchanged under generator mixing,
then pulled back by a graded automorphism under H. This preserves all
graded dimensions and the base scheme up to the same isomorphism.

For the grid at degree d the original first two pivots are X^d and
X^(d−1)Y, since subtracting F from G leaves coefficient d on the latter.
After centering they are X^d and Y^d. Equivalent nonprincipal ideals
can therefore have different initial ideals even in their first degree.
Generator mixing leaves the row space, hence all pivot sets, fixed.
Changing the ordering or implementation, including using sparse updates,
can change the cost theorem. No cryptographic complexity claim follows.
