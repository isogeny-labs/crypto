# Three rows cannot give a rank gap

**Theorem.** Fix three distinct letters in a finite abelian group and a positive word length. If two prescribed sums each have three orbits under permutations of word positions and their orbit profiles agree, their rational multiplicity ranks agree.

Each orbit gives a row of the three letter counts. The profile is the multiset of rows after sorting each row individually. Rank uses the unsorted rows with one fixed letter order. The argument is a computer-assisted proof for arbitrary lengths. The finite parameters below are lattice coefficients and coordinate permutations.

## From a gap to a lattice basis

All rows have the same positive mass m, so their rational rank is one plus their affine dimension. In a gap, one triple must be collinear and the other a triangle. Translate the third letter to zero, adjusting both sums by the same amount. In the plane of the first two counts, each fiber is a coset of the kernel lattice L of the sum map intersected with the closed nonnegative triangle of mass m. Write N for the index of L.

Orient the source line and rename the letters so its three rows are

    A_i = z + i w,   i = 0,1,2,
    w = (p,q,−s),    0 ≤ p ≤ q,   q > 0,   s = p+q,
    z = (x,y,2s+t),  x,y,t ≥ 0.

This is possible because a nonzero zero-sum step can be oriented to have two nonnegative entries. Convexity makes the three rows consecutive steps of the shortest lattice vector on their line.

By profile equality the target rows can be written B_i = P_i A_i with P_i a permutation of the three counts. No identity is possible since different sums have disjoint fibers. If P_i w = ±w then P_i sends all three source rows into the target coset, exhausting it on a line. In particular swap (23) requires p > 0 and swap (12) requires q−p > 0. Repeated labels are allowed.

Write u = B_1−B_0 and v = B_2−B_0. The closed target triangle contains no other point of its lattice coset, since any such point would be a fourth nonnegative row. In lattice coordinates, Pick's theorem gives area 1/2 from three boundary points and no interior points. Thus u,v form a basis of L and their projected determinant has magnitude N. Write w = a u + b v. Since w is primitive in L, gcd(a,b) = 1.

## Why there are just 24 coefficient pairs

Let f(X,Y) = pY−qX. The primitive step extends to a lattice basis, hence f(L) consists of all multiples of N. The source triangle restricted to points admitting a forward step has third count at least s and f-range of width (m−s)s. Every level in this interval congruent to f(z) modulo N contains a source point. Indeed the slice in the full triangle contains a closed segment from a real point to its translate by w, and coset points on that line are spaced by w. Only one such level is possible. A closed interval of width at least 2N would include at least two. Thus

    2N > (m−s)s,    m ≥ 2s,    ms < 4N.

The target's f-values relative to B_0 are 0, −b det(u,v), a det(u,v). Their range is bounded by the full width ms. Consequently |a|, |b| and |a+b| are all at most three. This gives 24 primitive pairs, including the cases of a zero coefficient. With five choices for each P_i there are 24 × 125 = 3,000 cases.

## Exact certificates for all lengths

For fixed labels and coefficients use the five nonnegative variables x,y,t,p,q−p. All coordinates are linear forms. The first two components of w−au−bv give two homogeneous equations E = F = 0. The third follows by zero sum.

A case is excluded if a required positive form (q, or one of the two swap restrictions) vanishes on this cone. Otherwise the checkers find a point of one of the following forms whose three coordinates are nonnegative everywhere on the cone.

| Anchor | Candidate | Coefficient pairs already occupied |
| --- | --- | --- |
| Source | z + i u + j v | (0,0), (a,b), (2a,2b) |
| Target | B_0 + i u + j v | (0,0), (1,0), (0,1) |

The candidate search uses −3 ≤ i,j ≤ 3 and skips the occupied pairs. This search needs only one successful certificate per case. There is no assumption that all possible extra rows lie in that box. For an actual gap the basis is independent, so a new pair gives a distinct point. Its mass is unchanged, its sum is correct by lattice membership, and its coordinates are integral on integer inputs. This forces a fourth row, contradicting the hypothesis.

### Generator check

The first program starts with the five coordinate rays. To impose a linear inequality H ≥ 0, retain the nonnegative rays and add the boundary ray

    H(r) s − H(s) r

for each pair with H(r) > 0 > H(s). These generate the intersection. In any feasible nonnegative combination, the total positive H contribution covers the negative contribution. Pair each negative portion with enough positive contribution to cancel it. Each paired portion is a multiple of a displayed boundary ray, leaving only retained rays. Imposing both signs of each equation gives precisely the desired cone, including its boundary. A candidate coordinate is nonnegative throughout if it is nonnegative on these generators.

### Independent dual check

The second program reverses the source order, anchors at the last matched point and uses the second and third coordinates for its equations. It generates forms by evaluation at unit inputs. To certify a form G ≥ 0 it finds integers X,Y,D with D nonzero such that

    G + (X/D) E + (Y/D) F

has only nonnegative coefficients. The checker tests this by signed integer multiplication, including the sign of D. The added terms vanish on the equations. Certifying the negative of a required positive form excludes a case. The search tries zero multipliers, single-axis boundaries and intersections of pairs of boundaries. Only the validity of the certificates found is needed. This checker does not construct cone generators.

## Reproduction

Run in this directory with a C++17 compiler supporting the undefined-behavior sanitizer.

    g++ -std=c++17 -O2 -Wall -Wextra -pedantic -fsanitize=undefined -fno-sanitize-recover=all check.cpp -o /tmp/threeproof
    /tmp/threeproof
    g++ -std=c++17 -O2 -Wall -Wextra -pedantic -fsanitize=undefined -fno-sanitize-recover=all audit.cpp -o /tmp/threeaudit
    /tmp/threeaudit

Both programs stop on an unresolved case. The full runs gave

| Method | Excluded by positivity | Forced fourth row | Unresolved |
| --- | ---: | ---: | ---: |
| Generators | 1,126 | 1,874 | 0 |
| Dual certificates | 1,126 | 1,874 | 0 |

## Consequence and dependencies

The three-row result above stands alone. Combining it with #8164 (four), #8163 (five), #8162 (six), #8160 (seven) and #8159 (larger) yields profile determination of rational rank for a common three-letter alphabet. Zero, one and two rows are immediate from distinctness and positive mass. On at most two letters the rank is also fixed by row count. The four-letter witness in #8152 therefore attains the minimum alphabet size across lengths. These conclusions concern rational rank and complete fibers on a common alphabet. They do not assert a search complexity bound.
