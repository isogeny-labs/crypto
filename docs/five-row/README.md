# Five rows cannot give a three-letter rank gap

**Result.** For words of the same positive length on three distinct letters in a finite abelian group, two fixed sums with equal orbit profiles and different rational ranks can have at most **four rows** each. This note excludes five at all lengths by an exact finite reduction. The larger cases are covered by #8159, #8160 and #8162.

An orbit under permutations of word positions gives one row of letter counts. The profile sorts each row separately and retains multiplicities. Rank uses the original rows in fixed letter order.

## Why the second fiber contains two steps

Assume a gap with five rows. Since all rows have the same positive sum m, rational rank is one plus affine dimension. One fiber is collinear and the other spans the plane. Translate the third letter to zero and project onto the first two counts. Each fiber is a coset of the kernel lattice L of the sum map intersected with the nonnegative triangle of mass m. Write N for its index.

By convexity the collinear fiber consists of consecutive rows

    z_i = z + i w,    0 ≤ i ≤ 4,
    w = (p,q,−s),    0 ≤ p ≤ q,    s = p+q > 0,
    z = (x,y,4s+t),  x,y,t ≥ 0.

Here we orient the line and rename letters, allowing p = 0. The shortest step w on the line is primitive in L, so f(X,Y) = pY−qX sends L onto the multiples of N by extending w to a lattice basis.

The triangle of points admitting a forward step has f-range [−q(m−s),p(m−s)]. Every level there congruent to f(z) modulo N contains a row of the first fiber. Indeed its slice in the original triangle contains a closed segment of length one lattice step and the coset points on that line are spaced by w. Neither adjacent level is possible by collinearity. The lower endpoint and the full width therefore give

    N > 3qs + sy + qt ≥ 3qs,     2N > (m−s)s.

In the original triangle the f-range has width ms. Since m ≥ 4s, we have 3N > ms. The second fiber thus occupies at most three levels. On each occupied level its rows are consecutive steps w. Five rows on at most three levels give at least two directed edges of difference w, possibly sharing a middle row.

## From edges to a length bound

Choose a bijection by profile. Label i by the coordinate permutation P_i taking z_i to its match. Identity is impossible for different sums. If Pw is parallel to w, then Pw = ±w and one match carries the entire progression into the second fiber, contradicting its dimension. A repeated label at distance d gives dPw in L. Thus N divides d times the nonzero absolute determinant of w and Pw in projection. The five possible determinants are

    q(s+p), p(s+q), s(q−p), p²+pq+q², p²+pq+q².

All are at most 3qs/2. Hence repeats are at least three positions apart. There can be two repeats, one repeat or none.

Subtract the third entry of z from all coordinates, writing the new initial vector as (X,Y,0). Each directed edge i to j imposes

    P_j ((X,Y,0) + j w) − P_i ((X,Y,0) + i w) = w.

Only two coordinates are needed because both sides have sum zero. Two edges give a homogeneous four-by-four integer system in (X,Y,p,q). The edge set can have neither a loop, repeated start, repeated end nor a two-cycle. This leaves 120 unordered edge pairs. The checker deliberately includes every such pair without requiring the other matches to be valid.

| Distinct labels | Words | Systems | Systems admitting q > 0 and 0 ≤ p ≤ q |
| --- | ---: | ---: | ---: |
| 3 | 60 | 7,200 | 172 |
| 4 | 360 | 43,200 | 1,090 |
| 5 | 120 | 14,400 | 380 |

For every system admitting q > 0 the solution is a single direction. The checker takes signed minors of three independent rows and tests the remaining equation. If the first three columns have rank below three, it certifies that appending the fourth increases rank by a nonzero minor or a direct row combination. It stops on any uncertified case. Entries have absolute value at most 8, so three-by-three minors are bounded by 3,072 and all dot products by 98,304.

After dividing by the common gcd and choosing q positive, there are **84** different admissible primitive vectors. Using these primitive coordinates, the least nonnegative mass after a common translation is

    m' = X + Y − 3 min(X,Y,−4(p+q)).

The maximum is **36**. For example (−9,−15,1,4) gives 36.

## Why no rows are lost

Let g be the positive integer scale from the primitive vector to the original differences and step. Let c be the smallest entry across the original five rows. Every entry is congruent to c modulo g, also in the matched fiber, because each match just permutes entries. Subtract c from every entry and divide by g. This preserves affine dimensions and the equality of profiles.

The new lattice is L' = {v in the integer plane with gv in L}. For each normalized anchor, any nonnegative row in its L' coset at mass m' lifts by multiplying by g and adding c to a nonnegative row of the corresponding original fiber. Conversely all original rows normalize. Thus the normalized fibers are complete and still distinct. The new quotient may identify formal letters, so the audit includes those quotients too.

## Independent finite audit

Let s' be the largest absolute component of the normalized step. Four steps fit, so s' ≤ floor(m'/4). There is a difference of two rows in the spanning fiber independent of that step. Their projected determinant is nonzero, divisible by the index of L', and at most m's' by the width of the triangle. Hence the index is at most m' floor(m'/4).

Every lattice of such index has a basis (a,0),(h,b) with a,b positive, 0 ≤ h < a and index ab. Choose the least positive horizontal step and least positive second coordinate, then reduce its first coordinate modulo a. The audit visits every basis in the bound for every mass from 4 to 36. It partitions all rows by remainder, compares complete sorted profiles within each quotient and tests collinearity by exact determinants. Across **604,003** mass-lattice pairs and **7,557,450** five-row fibers it finds no gap. This audit uses no permutation labels or edge choices.

## Reproduce

Run from this directory with a C++17 compiler.

    g++ -std=c++17 -O2 -Wall -Wextra -pedantic check.cpp -o /tmp/five
    /tmp/five
    g++ -std=c++17 -O3 -Wall -Wextra -pedantic audit.cpp -o /tmp/five-audit
    /tmp/five-audit

The first program prints the table counts, unique direction count and maximum mass. The second prints the audit totals. Both terminate with an error if their required conditions fail.

Together with #8157 this leaves three or four rows and length at least 49. For four rows the same width argument guarantees only one edge when three levels occur. The two-edge system therefore needs an additional argument there.
