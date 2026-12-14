# Four letters are necessary and sufficient for an orbit-profile rank gap

Fix a finite abelian group, a common alphabet of distinct elements, and a positive word length m. For each prescribed sum take the **complete** set of nonnegative letter-count vectors of mass m giving that sum. These are the orbits under permutations of word positions. The profile sorts each vector separately and keeps repetitions. The rank is the rational row rank in a fixed letter order, before sorting.

**Theorem.** The smallest alphabet size allowing equal profiles with different ranks is four. Here the minimum is over groups, lengths and pairs of sums. This is a computer-assisted proof. It uses one exact linear enumeration for the entire three-letter lower bound. No earlier PR is required to run or justify it.

## The witness

For letters (0,1,2,7) modulo 16 and length four, the complete rows are

| Sum 0 | Sum 4 |
| --- | --- |
| (4,0,0,0) | (0,4,0,0) |
| (1,0,1,2) | (1,2,1,0) |
| (0,2,0,2) | (2,0,2,0) |

Each pair in the table agrees after sorting. The left first-three-column minor is −8. On the right the middle row is the average of the independent outer rows. The ranks are three and two. The verifier checks completeness by grouping all 256 ordered words.

## The source is a progression

At fixed positive mass the rank of a nonempty set equals one plus its affine dimension. Thus with at most two letters the row count determines rank. For three letters a gap requires k ≥ 3 rows, collinear in one fiber (the source) and spanning the count plane in the other (the target).

Subtract the last letter from every letter, translating each prescribed sum by the same amount. Dropping the last count identifies the two fibers with different cosets of a common finite-index lattice L cut by the closed nonnegative triangle of mass m. The lattice is the kernel of the sum map on integer differences. Write N for its index.

The source rows are consecutive steps on a line by convexity. Orient the line and name the letters so that the rows are

    A_i = z + i w,   0 ≤ i < k,
    w = (p,q,−s),    0 ≤ p ≤ q,   s = p+q > 0,
    z = (x,y,(k−1)s+t),   x,y,t ≥ 0.

This sign convention includes a constant coordinate. The shortest lattice step on the line is primitive in L, so it extends to a basis. Consequently f(X,Y) = pY−qX maps L onto N times the integers. Rows on a fixed f-level are spaced by w.

The forward-step triangle, where the third count is at least s, has f-range [−q(m−s), p(m−s)]. Every level in this interval congruent to f(z) modulo N contains a source row. Its slice in the full triangle contains a real segment of one step, which must meet the lattice coset. Only the initial level is possible. Using the lower endpoint and the full width gives

    N > q(m−s)+py−qx = (k−2)qs + sy + qt ≥ (k−2)qs,
    2N > (m−s)s.

## Exactly two possible target shapes

The target spans, so at least two levels occur. Consider any level in the target progression strictly between its extreme occupied levels. Its f-value lies at least N from either end of the full range [−qm,pm]. Its intersection with the side of third count zero therefore has both first counts at least N/s. Moving backwards along w gives a segment longer than k−2 steps, since N/(qs) > k−2. Hence this level contains at least k−2 target rows, including when p = 0.

Two interior levels would require at least 2+2(k−2) > k rows. No intermediate level can be empty. This gives the following exhaustive list.

* **Two consecutive levels.** Order the longer chain first, breaking ties either way. Its length ranges from the ceiling of k/2 through k−1. Order both chains along w.
* **Three consecutive levels.** The middle chain contains exactly k−2 rows. Each outer level is a singleton. The middle slice is shorter than k−1 steps since it contains only k−2 coset points. Thus N < (k−1)qs, and the width bound gives m < (2k−1)s. Put the middle chain first. If B is its initial row and U,V are the outer rows, then U+V−2B belongs to L and has f-value zero. It is h w for an integer h. Comparing third coordinates gives |h| ≤ 2m/s < 4k−2.

Match each target row to a distinct source row by sorting. Its label is a permutation P of the three counts. The identity would give a shared row. If Pw is parallel to w then Pw = ±w, so one match sends the whole source progression to the target coset, exhausting it on a line. Both possibilities are impossible. Within any single target level a repeated label would send a nonzero multiple of w to a parallel vector. Hence a chain has at most five rows, one per nonidentity permutation. The two shapes give k ≤ 10 and k ≤ 7 respectively. The verifier checks both through ten.

## How the certificate works

The variables x,y,t,p,q−p are nonnegative. All row coordinates are linear forms in these five variables. For each shape, the verifier assigns target slots in order. It tries each unused source index and each nonidentity coordinate permutation. It imposes the two projected coordinates of every within-chain step equation and, for three levels, the outer equation above for every integer h from −(4k−3) to 4k−3. The last coordinate follows from fixed mass.

**Equality constraints.** Start with the five coordinate rays. To intersect their nonnegative span with a linear equality F = 0, retain the rays where F vanishes. For each pair r,t with F(r) positive and F(t) negative, add F(r)t − F(t)r. These generate the whole intersection: pair positive and negative contributions in any feasible combination until both totals are exhausted. Each paired portion is a nonnegative multiple of a new ray. Dividing by common factors and removing duplicates preserves the cone.

**Early exclusions.** A branch stops when the cone forces a zero step, a shared row, a parallel label image, or parallel differences between the two chain anchors. Linear identities are tested on generators. A determinant is a homogeneous quadratic, so testing it on all pairwise generator sums, including equal pairs, proves identical vanishing by polarization. These tests are necessary exclusions only. The cone may still include degenerate points.

**Extra rows.** Write B for the first target row and v for the difference from B to the first row of the second chain (or the first outer singleton). The adjacent levels give |det(w,v)| = N, so w,v are a basis of L. In these coordinates relative to B the target slots are

* (i,0) along the first chain, starting at i = 0,
* (i,1) along the second chain, or just (0,1) in the three-level case,
* (h,−1) for the other singleton when present.

The source slots relative to z are (i,0) for 0 ≤ i < k. The checker searches for a pair outside the corresponding list such that adding i w + j v to that anchor gives nonnegative coordinates on **every generator** of the current cone. This gives an extra integral row for any actual instance in that branch. Independence guarantees distinctness and lattice membership preserves the sum. The search box |i| ≤ 2k, |j| ≤ 3 is sufficient because the run finds a certificate on every surviving branch. No bound on all possible extra rows is assumed. An uncovered branch raises an error.

## Reproduction and limits

From this directory with a C++17 compiler supporting undefined-behavior checks, run

    g++ -std=c++17 -O2 -Wall -Wextra -pedantic -fsanitize=undefined -fno-sanitize-recover=all verify.cpp -o /tmp/min-alpha
    /tmp/min-alpha > /tmp/min-alpha.txt
    diff -u results.txt /tmp/min-alpha.txt

All 16 size and level combinations have zero unresolved branches. The attempts column counts partial slot assignments before the h loop. The forced column counts complete branches closed by an extra row, including separate values of h. The counts are not counts of group instances.

The proof concerns complete fibers over a common alphabet and rank over the rationals. It does not establish a finite-characteristic analogue or a running-time bound for finding a word. [Audit notes](audit.md) record the earlier checks and the differences in this proof.
