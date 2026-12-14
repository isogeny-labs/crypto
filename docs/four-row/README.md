# Four rows cannot give a three-letter rank gap

**Result.** For words of the same positive length on the same three distinct letters in a finite abelian group, two fixed sums with equal orbit profiles and unequal rational ranks must have exactly **three rows** each, if such a pair exists. This proof excludes four for every length. See #8159, #8160, #8162 and #8163 for larger sizes.

One row records the three letter counts of a word, with one representative per orbit under permutations of word positions. The profile sorts each row separately and retains multiplicities. Rank uses the original rows with a common letter order. Fewer than three distinct rows have rank equal to their number because the row sum is positive and fixed.

## Levels and steps

Assume four rows. Their rank is one plus their affine dimension, so one fiber is collinear and the other spans the plane. Translate the third letter to zero. Project to the first two counts. Both fibers are intersections of cosets of the kernel lattice L with the nonnegative triangle of mass m. Write N for its index.

The source rows are consecutive steps by convexity. Orient the line and rename letters to write

    z_i = z + i w,  i = 0,1,2,3,
    w = (p,q,−s),  0 ≤ p ≤ q,  s = p+q > 0,
    z = (x,y,3s+t),  x,y,t ≥ 0.

The primitive step in L extends to a lattice basis, so f(X,Y) = pY−qX maps L onto the multiples of N. The forward-step triangle, where the third count is at least s, has f-range [−q(m−s), p(m−s)]. Each level in this range congruent to f(z) modulo N contains a source row. Indeed the original triangle slice contains a closed segment of one step and the coset points are spaced by w. Both adjacent levels are forbidden by collinearity. Thus

    N > 2qs + sy + qt ≥ 2qs,       2N > (m−s)s.

The original range has width ms. Since m ≥ 3s, we have 3N > ms. The spanning target occupies two or three levels.

Match by profile, writing each target row as B_i = P_i z_i for a coordinate permutation. Identity is impossible because the fibers differ. If P_i w is parallel to w it equals ±w, so that permutation sends the entire progression into the target, which cannot span. Consecutive labels cannot agree either. Otherwise the nonzero absolute projected determinant of w and P_i w would be divisible by N, but direct substitution gives at most q(s+p) ≤ 3qs/2. This leaves 5·4³ = 320 label words.

## Two linear systems

Subtract the third coordinate of z from every entry. The initial vector becomes (X,Y,0). All equations below are homogeneous in (X,Y,p,q), using the first two coordinates of each vector equality.

* **Two levels.** Each level contains consecutive rows spaced by w. A split of 2+2 gives two disjoint directed edges of difference w. A split of 3+1 gives a chain of two such edges. Try both shapes and all 24 index orders.
* **Three levels.** They must be consecutive, because their span is below 3N. On the middle level, the point on the edge of third count zero has both first counts at least N/s, since its level is at distance at least N from either extreme. Moving backwards along w thus gives a slice of length at least N/(qs) > 2 in step units, even for p = 0. There are exactly two middle rows, since each outer level is occupied. The slice has length below three, hence N < 3qs and m < s + 2N/s ≤ 7s. Write the middle edge as B_b − B_a = w. For outer rows B_c and B_d, the vector B_c + B_d − 2B_a belongs to L and has zero f. It equals h w for an integer h. The third coordinate gives |h| ≤ 2m/s < 14. Try all 24 orders and h from −13 to 13.

## Exact reduction

The checker uses signed three-by-three minors to extract a primitive integer direction when the first three columns are independent. It tests the remaining equation and requires 0 ≤ p ≤ q with q positive. If the first three columns are dependent it first checks whether adjoining the last column increases rank, forcing q = 0. The remaining families are handled as follows.

1. In 80 systems, taking a row or eliminating X or Y between two rows forces a slope outside the permitted interval or makes a used permutation send w parallel to itself.
2. In 20 systems the labels alternate the two cycles. With C(a,b,c) = (b,c,a), the vector 2Cw belongs to L by the repeated label. The first edge equations express X,Y as linear forms in p,q. The checker finds k in {3,4} such that the candidate (X,Y,0) + k w + 2Cw is componentwise at least one common entry chosen from X,Y,−3s. Each is an actual translated source entry. The check uses the same k and entry at (p,q) = (0,1) and (1,1), which span the permitted cone. Linearity proves the inequalities throughout. Restoring the common translation gives a nonnegative extra source row off the line, since det(w,Cw) is nonzero.

For a primitive direction let M = X+Y−3 min(X,Y,−3s) and let W be the range of f on its four matched rows. For the original problem W before normalization is at least N for two levels and exactly 2N for three. The checker therefore requires 2W > (M−s)s or W > (M−s)s respectively. These necessary inequalities survive scaling because both sides before translation are homogeneous of degree two and subtracting the minimum count only decreases the mass.

| Levels | Systems | Bad slopes or labels | Extra rows | Admissible directions before width test, with repetitions | Unique directions after width test | Maximum M |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| 2 | 15,360 | 80 | 4 | 568 | 18 | 15 |
| 3 | 207,360 | 0 | 16 | 2,086 | 2 | 21 |

## Why the finite audit suffices

If the original direction is g times the primitive one, all entries in both fibers are congruent modulo g, by the progression and the matching. Subtract their common minimum and divide by g. This preserves profile equality and affine dimensions. With the new lattice consisting of integer vectors v with gv in L, both normalized fibers are complete. Any additional nonnegative row would lift by the inverse transformation into the original fiber.

Three steps fit in mass M, so the normalized s is at most floor(M/3). A difference of target rows independent of the step gives a nonzero determinant divisible by the normalized lattice index and bounded by Ms. Hence the index is at most M floor(M/3).

The independent audit visits every mass from 3 to 21 and every lattice with basis (a,0),(h,b) for positive a,b, 0 ≤ h < a and ab within the index bound. These bases cover all lattices by taking the least positive horizontal step and reducing a vector of least positive second coordinate. Formal letters may coincide in the quotient. The audit partitions all count rows by remainder, compares full sorted profiles within each quotient and tests collinearity directly. No gap occurs in 75,773 mass-lattice pairs covering 597,264 four-row fibers.

## Reproduce

Run in this directory with a C++17 compiler. The first program prints the two table rows. The second prints the audit totals. Both stop on an unresolved case.

    g++ -std=c++17 -O2 -Wall -Wextra -pedantic check.cpp -o /tmp/four-check
    /tmp/four-check
    g++ -std=c++17 -O2 -Wall -Wextra -pedantic audit.cpp -o /tmp/four-audit
    /tmp/four-audit

The remaining three-row question is open here. By #8157 a witness would require length at least 49.
