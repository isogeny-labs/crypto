# Seven rows cannot give a three-letter rank gap

**Theorem.** Fix three distinct letters in a finite abelian group and a positive word length. For each prescribed sum, take one letter-count row per orbit of words under permutations of positions. The profile is the multiset of rows after sorting each row separately. Two equal profiles with different rational ranks in fixed letter order have at most **six** rows.

This note excludes seven at every length. The upper bound of seven and the constant-coordinate case come from #8159. The argument below uses the full lattice of differences in addition to the determinant of that lattice.

## Setup and repeats

Assume seven rows. The two ranks must be two and three since all rows have equal positive sum and are distinct. Project to the first two coordinates, retaining the third as determined by the sum. After translating one letter to zero, the fibers are intersections of a nonnegative triangle with cosets of a kernel lattice L of index N. By #8159, the collinear rows are

    z_i = z + i w,   0 ≤ i ≤ 6,
    w = (p,q,−s),   s = p+q,   0 < p ≤ q,
    z = (x,y,6s+t),   x,y,t ≥ 0.

The case p = 0 has at most five rows. We use both directional inequalities

    N > 5qs + sy + qt,     N > 5ps + sx + pt.

Indeed the initial level py−qx of the functional (−q,p) lies in the interval [−q(m−s), p(m−s)] for length m. Any congruent level modulo N in this interval contains a row of the same coset because the triangle slice contains a segment of one primitive lattice step w. Both adjacent levels must lie outside, giving the two inequalities.

Choose a permutation label at each i carrying its row to a distinct matched row of the other fiber. The identity is impossible. A label with determinant D = |det(w,Pw)| zero would carry the entire progression into the other fiber since Pw = ±w. All determinants are projected onto the first two coordinates.

| Label | D divided by q², with r = p/q |
| --- | --- |
| A, swap 1 and 3 | 1 + 2r |
| B, either three-cycle | 1 + r + r² |
| E, swap 2 and 3 | 2r + r² |
| F, swap 1 and 2 | 1 − r² |

A repeat at distance d gives dPw in L. Hence N divides dD. Since D ≤ 3qs/2 and N > 5qs, we need d ≥ 4 and **dD = N** (even 6D < 2N).

There are at least two repeated labels and no triples. The possible pairs join positions 0 to 4,5,6, position 1 to 5,6 or position 2 to 6. Disjoint pairs give distance lists (4,4), (4,5), (4,6), (5,5) or (4,4,4).

## Unequal distances

The distance-four label cannot be F since 4D ≤ 4qs for F. For mixed distances compare 4 times the first polynomial with d times the second. Identical polynomials cannot work since D is positive. The table gives the discriminant of their difference for every other pair.

| First | d | A | B | E | F |
| --- | --- | ---: | ---: | ---: | ---: |
| A | 5 | — | −11 | 84 | 84 |
| A | 6 | — | −44 | 112 | 112 |
| B | 5 | 52 | — | 52 | 52 |
| B | 6 | 96 | — | 96 | 96 |
| E | 5 | 84 | −11 | — | 244 |
| E | 6 | 112 | −44 | — | 304 |

None is a nonnegative square. All displayed differences are quadratic, so no rational r works.

## Equal distances force a rotation-invariant lattice

When p < q, the repeated labels must be the two cycles. Indeed F cannot repeat at distance four or five, and A > B > E in the table. Thus exactly two labels repeat and all five labels occur. When p = q, F is unusable, so three labels repeat at distance four, all four usable labels occur and at least one cycle repeats.

Let C be a three-cycle and set M = Z w + Z Cw in the plane of zero-sum triples. This lattice is stable under C because I+C+C² vanishes on that plane. For a repeated cycle R at distance d, the vectors w and dRw belong to L and their determinant has magnitude N. They therefore generate L, in particular L is contained in M.

Both C and C² occur. Subtracting their matched rows shows that Cz − C²z belongs to M, since the terms involving w already do. Applying the inverse rotation gives z − Cz in M. Thus the affine set z+M is rotation invariant and contains the entire second fiber, because it contains one matched cycle row and L is contained in M.

## Interior slopes

For p < q, each of the three swaps occurs at a different position. If one swap carries a row into z+M, so do the other two, by left composition with rotations. In particular, for any two swap positions i and j, subtracting their images under F gives (i−j)Fw in M.

Put p = gP and q = gQ with P,Q coprime and H = P²+PQ+Q². Taking the determinant with w and dividing by g² gives

    H divides (i−j)(Q−P)(Q+P).

H is coprime to Q+P by reduction modulo Q+P. Its gcd with Q−P divides 3 by reduction modulo Q−P and coprimality. Hence the distance is a multiple of H/gcd(H,Q²−P²). This quotient is at least seven. If the gcd is one, H ≥ 7 from (P,Q) ≥ (1,2) componentwise. If the gcd is three, Q−P ≥ 3 so H ≥ 21. No two positions among 0 through 6 have that distance.

## Symmetric slope

When p = q we have N = 4·3p². The two directional bounds imply 0 ≤ x,y < p. Every coordinate of every vector in M is a multiple of p. Since z−Cz belongs to M, x and y agree modulo p and therefore coincide. Every original row now has equal first two coordinates. Each matched row can be obtained by one of just the two cycles, since keeping the third coordinate in place gives the original row. Relabel accordingly. The first four positions require four distinct labels, a contradiction.

## Independent verification and scope

Run from this directory with a C++17 compiler.

    g++ -std=c++17 -O2 -Wall -Wextra -pedantic check.cpp -o /tmp/seven-check
    /tmp/seven-check

The checker filters all 5⁷ label words, finding 960 with the spacing constraint and five distance lists. It derives determinant polynomials by evaluating actual permutations, checks the interpolation through q = 64 and applies the rational root theorem to 50 ordered mixed comparisons, including redundant ones. It also directly tests the lattice divisibility obstruction for 79,851 coprime interior slopes through Q = 512. The proof above handles unbounded denominators and the symmetric endpoint.

Together with #8157 and #8159 the remaining cases have length at least 49 and three to six rows. Six rows require a nonconstant step in every coordinate. No existence claim is made for these cases.
