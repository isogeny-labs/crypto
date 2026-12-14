# Eleven letters suffice, and exactly the binary groups of dimension at least five need them

Let A be a subset of distinct elements of a finite abelian group G. A fiber
at sum x consists of the count rows of **all** unordered triples from A
with repetition summing to x. These are the position orbits of words of
length three. The profile counts triples with three, two and one distinct
letters respectively. Rank is the rational row rank in common letter order.
A witness is A together with two targets of equal profile and unequal rank,
listed lower rank first.

**Theorem.** Among groups admitting a witness, the largest possible minimum
alphabet size is 11. Precisely the groups C₂^n for n ≥ 5 attain it. Every
other admitting group needs at most nine. In every extremal group there are
exactly two affine classes of minimum witnesses, both spanning affine
dimension five.

## The two classes

Use integers for binary vectors, with addition by XOR. Embed these five
coordinates into any larger binary space by appending zeros.

| A | Targets | Common profile | Ranks | Stabilizer in AGL(5,2) | Witnesses in dimension 5 |
| --- | --- | --- | --- | ---: | ---: |
| 0,1,2,4,6,8,9,12,15,16,18 | 3,5 | (7,0,0) | 6,7 | 8 | 39,997,440 |
| 0,1,2,4,5,8,16,18,20,23,26 | 3,12 | (6,0,0) | 5,6 | 12 | 26,664,960 |

We count an alphabet and an unordered pair of targets once. The ranks fix
the orientation. The group order is 32·31·30·28·24·16 = 319,979,520,
giving the last column by orbit-stabilizer. In dimension n multiply each
count by the number of affine five-flats,

    2^(n−5) · product over i = 0,...,4 of (2^n − 2^i)/(32 − 2^i).

Indeed, count ordered independent five-tuples, divide by the number of
bases per subspace and count cosets. Each witness determines its flat.
An affine isomorphism between flats extends by completing bases, so no
class splits. The different profiles keep the two classes separate.

## Binary obstruction

Translation by t moves each triple sum by 3t = t. Translate a letter to
zero and take the span of the alphabet, of dimension d. Both targets
belong to this span because an empty profile cannot give a gap. Write k
for the alphabet size. A target x in A has a constant row and rows with
two copies of each other letter and one x. These span all k columns, and
the constant row distinguishes the profile from any target outside A.

For x outside A all triples are sets of size three. Two different triples
in this fiber share at most one letter because a pair determines its
complement. Any rational dependence needs at least six triples. Every
letter of a positive row must occur in a negative row, requiring three
distinct negative rows. The reverse argument requires three positive rows.

**In fact k ≥ d+5 for a gap.** Take the lower-rank fiber, which is dependent
since both fibers have the same number of rows. It has a disjoint pair of
triples. Otherwise its real Gram matrix would be twice the identity plus
the all-ones matrix, positive definite.

Over the binary field the incidence vectors of this fiber belong to one
coset of the kernel of the matrix with columns (1,a) for a in A, because
each maps to (1,x). The matrix has rank d+1 by affine spanning. Let v be
the sum of the disjoint pair of incidence vectors. It has weight six and
belongs to the kernel. Only this pair can differ by v. Any other such
pair would partition the same six letters into two triples, one meeting
an original triple in at least two letters, contrary to pair uniqueness.

Translation by v partitions the coset into pairs. At most one pair contributes
both members, so the fiber has at most 2^(k−d−2)+1 rows. Six or more rows
force k−d−1 ≥ 4. This proves the bound. Thus for k ≤ 11 only d ≤ 6 can
matter. The programs also check the higher dimensions without this shortcut.

## Finite verification and affine completeness

For each d choose an affine basis from A and send it to 0 and the unit
vectors. Every other letter is a nonzero non-unit vector. For each
d+1 ≤ k ≤ min(11,2^d) there are exactly

    binomial(2^d − d − 1, k − d − 1)

normalized subsets to inspect. Single letters are immediate. Across
d = 1,...,10 there are 830,345 subsets. The only hits occur at (d,k) =
(5,11), with 33,660 normalized witnesses.

* [census.cpp](census.cpp) chooses the extra letters, groups distinct
  triples by XOR and tests fibers with at least six rows outside A.
  Elimination modulo the prime 2³¹−1 is exact for rational rank here.
  Every square minor has absolute value at most 3¹¹ by Hadamard, below
  the prime. Products and their differences fit signed 64-bit integers.
* To traverse frames it swaps unit vectors, exchanges zero and the first
  unit vector while fixing the others, or replaces the first unit vector
  with an extra letter having first bit one. These moves suffice. In
  homogeneous coordinates (1,a), ordinary basis exchange connects any
  two bases by replacing one element at a time. Permutations move that
  element to the first unit slot, where the first-bit condition is
  exactly invertibility. Each move renormalizes the frame and transports
  both targets. The two components have 20,700 and 12,960 normalized
  witnesses. These sizes count normalized images, not full orbits.
* [audit.cpp](audit.cpp) instead builds increasing lists that cannot skip a
  power of two, generates triples including repetitions, and uses integer
  elimination with gcd reduction. It tests outside fibers from three rows
  onward since two distinct rows of equal positive mass are independent.
  It enumerates all ordered affine frames of each representative by
  extending independent differences from each origin. Applying the inverse
  frame maps gives the full sets of normalized images. Each image must
  erase a distinct search hit after deduplication within its class, and
  none may remain. Exactly 165,600 and 155,520 frames occur respectively.
  Frames returning the original witness count its stabilizer because an
  affine map is determined by the frame it sends to the standard one.

## Other finite abelian groups

We use the exclusions from #8178 and #8179 for cyclic groups of orders
one through six and eight, C₂ × C₄, C₂ × C₆ and C₃². The binary exclusions
at dimensions below five follow from #8178. For those dimensions
the present search alone suffices to exclude minima from 10 through 11,
but does not test alphabets larger than 11.

An embedding preserves complete fibers on the image alphabet. By invariant
factors the exponent e occurs as a cyclic subgroup order. For e ≥ 16 use
0,1,2,3,4,7 with targets 6,9. Ordinary sums lie in [0,21], so the check
at 16 applies unchanged. For e = 7 or 9 through 15 the supplied cyclic
examples need at most seven letters. For the other nonbinary possibilities
the following subgroups cover every case outside the exclusions.

| e | Subgroup and sufficient alphabet size |
| --- | --- |
| 3 | C₃³ (8) |
| 4 | C₄² (7) or C₂² × C₄ (9) |
| 5 | C₅² (7) |
| 6 | C₂² × C₆ (7) or C₃ × C₆ (6) |
| 8 | C₂ × C₈ (7) |

For prime exponent count vector space dimensions. At exponent four count
the order-four factors and remaining involutions. At exponent six either
the binary part has dimension at least three or the ternary part at least
two, unless excluded. At exponent eight a second factor supplies an
independent involution. This proves the universal assertion without
determining every nonbinary minimum.

## Reproduction

Run `sh replay.sh` here with GCC and C++17. Both programs run with
undefined-behavior sanitization and must match [results.txt](results.txt).
The first four columns are dimension, letters, normalized subsets and
normalized hits. Orbit lines give normalized count, two targets and
alphabet. [reps.txt](reps.txt) records the targets and letters for the
second check. [witnesses.txt](witnesses.txt) repeats the examples of
#8179 for direct verification by the audit. Its first field is a cyclic
order through 16 or concatenated single-digit factor orders otherwise,
then two targets and the alphabet in mixed radix, first factor least
significant. The audit prints the three profile counts then both ranks.
