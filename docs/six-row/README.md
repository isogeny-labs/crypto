# Six rows cannot give a three-letter rank gap

**Result.** At every positive word length, equal orbit profiles with unequal rational multiplicity ranks on the same three distinct letters in a finite abelian group must have **at most five rows**. This note excludes six by an exact finite reduction. It uses the seven-row exclusion in #8160 and the larger-size bound in #8159.

## Geometry and labels

Take one count vector per multiset of letters with a prescribed sum. The profile sorts each row separately and retains repetitions. Rank uses the original letter order. In a hypothetical six-row gap, one fiber is collinear and the other spans the plane of fixed mass m, since rank is one plus affine dimension.

Translate one letter to zero. The two fibers are different cosets of the same kernel lattice L, intersected with the nonnegative triangle. Use the first two coordinates for determinants and write N for the index of L. As in #8159, the collinear rows are

    z_i = z + i w,   0 ≤ i ≤ 5,
    w = (p,q,−s),   s = p+q,   0 < p ≤ q,
    z = (x,y,5s+t),   x,y,t ≥ 0.

The zero-coordinate case is excluded by #8159. The step is primitive in L. The functional f(X,Y) = pY−qX takes values on L exactly in N times the integers. Its range on the triangle of points admitting a forward step is [−q(m−s),p(m−s)]. Any level there congruent to f(z) modulo N contains a point of the first fiber, because the corresponding slice contains a closed segment of length one lattice step. Neither neighboring level may occur. Hence

    N > 4qs + sy + qt,      N > 4ps + sx + pt.                 (1)

Match by profile, assigning each position a permutation P carrying that row to its match. Identity is excluded. If D = |det(w,Pw)| vanishes, Pw = ±w and one match carries the entire progression into the second fiber, impossible. The determinants for swaps (13), (23), (12) and either cycle are respectively

    q(s+p),   p(s+q),   s(q−p),   p²+pq+q².

All are at most 3qs/2. Among six positions some label repeats. For any repeat R at distance d, dRw belongs to L. Since N divides dD and 4qs < N, we have d ≥ 3 and dD ≤ 15qs/2 < 2N. Thus

    N = dD,     L = Z w + Z dRw.                             (2)

No label occurs three times, so at least three distinct labels occur.

## Interior slopes require a repeated swap

Suppose only cycles repeat. Both cycles and at least two different swaps occur, since the cycles cover at most four positions. For p = q only two swaps are usable, forcing two repeated cycles. The argument below for the interior is followed by a separate endpoint reduction.

Set M = Z w + Z Cw for a three-cycle C. It is rotation invariant because I+C+C² vanishes on zero-sum triples. Equation (2) gives L contained in M. Subtracting the matches of the two cycles yields Cz−C²z in M, hence z−Cz in M. So z+M is rotation invariant and contains the second fiber. At every swap position, composing on the left with rotations shows that all three swaps send that row into z+M.

For p < q, write p = gP, q = gQ with P,Q coprime. For two swap positions i,j subtract their images under (12), then take the determinant with w. As in #8160 this gives

    H = P²+PQ+Q² divides (i−j)(Q²−P²).

H is coprime to Q+P, and its gcd with Q−P divides three. If the latter gcd is one then H ≥ 7. Otherwise Q ≥ P+3 and H ≥ 21. Either way the distance must be at least seven, impossible.

**Symmetric endpoint.** When p = q the two cycle labels and the two usable swaps have identical determinant 3p². A repeated cycle then gives N = 3dp². For d = 3 or 4, two cycles can repeat without a swap repeat, so the finite check below includes this endpoint directly. Indeed (12) fixes w and each usable swap sends w to one of the two cycle images. Equation (2) therefore gives a swap basis even if that swap label never repeats. Both checkers include this endpoint.

## Why the normalized slope is bounded

First suppose p < q. Exactly three labels would require all three to repeat at distance three, by matching the first three positions to the last three. Their determinants would be equal. The swap (12) has determinant at most qs, too small for distance three, and the other values satisfy q(s+p) > p²+pq+q² > p(s+q). Only the cycle value is duplicated. Thus at least four labels occur.

Choose a repeated swap R and let j be the coordinate it fixes. By (2), every lattice vector has coordinate j divisible by |w_j|. Among the other labels, at least three send one of the other two input coordinates to output j, since only the identity and R fix j. Two of them use the same input coordinate h there. Subtract the matched rows at these distinct positions i and l. Then

    |w_j| divides (i−l) w_h.

Any two coordinates of w have gcd g = gcd(p,q), so |w_j|/g ≤ 5. Thus either Q ≤ 5, P+Q ≤ 5, or P ≤ 5. In the last case R swaps 2 and 3, and (1)–(2) imply 5P(P+2Q) > 4Q(P+Q). This fails for Q ≥ 3P, so Q ≤ 14. At the symmetric endpoint P = Q = 1 already.

## Normalizing the entire fibers

By (2), L lies in g times the integer plane. The six input rows are congruent componentwise modulo g, and their matched images are also congruent to one another. At least three distinct permutations take the same residue triple to the same output triple. Its stabilizer has size at least three, so all three residues coincide. Subtract their common representative in [0,g−1] from **each** coordinate and divide by g. This is a bijection on both complete fibers, since nonnegative integers in that residue class correspond exactly to nonnegative integers after rescaling. It preserves profiles up to the same injective change of entries and preserves affine dimensions. The new mass is positive because the rows are distinct.

Reuse lower-case notation for these normalized quantities. Now gcd(p,q) = 1, q ≤ 14 and (1)–(2) still hold, with index scaled by g². Adding (1) gives

    5s ≤ m < s + 2N/s.

This leaves a finite calculation with no limit imposed on the original length.

## Two exact checks

Run in this directory with a C++17 compiler.

    g++ -std=c++17 -O2 -Wall -Wextra -pedantic check.cpp -o /tmp/six
    /tmp/six
    g++ -std=c++17 -O2 -Wall -Wextra -pedantic audit.cpp -o /tmp/six-audit
    /tmp/six-audit

1. The first check uses both basis determinants for membership in (2). It visits all repeated swaps, plus cycles at the symmetric endpoint. It enumerates starts satisfying (1), t < s and either x < p or y < q, since a step beyond either endpoint is forbidden. Each possible first occurrence of the repeated label fixes the target coset. Across 243 basis choices and 1,070,437 starts it checks 1,365,401 distinct-from-source target trials, counting repeats. Only two admit a permutation into the target for every input row. They are interchanged by swapping the first two coordinates. For p = q = 1, d = 4 and z = (1,0,11), the extra source row (0,11,1) lies on the neighboring level of y−x modulo 12. The complete source has seven rows.
2. The independent audit ignores starts, labels at individual positions and matchings. Since p and q are coprime, f modulo N is onto. Its kernel contains L and has the same index, so they agree. For each possible index and normalized mass, the audit partitions **all** rows by this residue, sorts complete profiles and compares ranks by direct collinearity tests. The three swap determinants suffice for the indices since at p = q the cycle value equals a swap value. Across 10,338 quotient-length pairs it examined 2,115,358 six-row fibers with no gap.

Combining this result with #8157 leaves three, four or five rows and length at least 49. Existence in those cases remains open.
