# How much does permutation symmetry remember?

A mathematical follow-up to [Isogeny Labs PR #8139](https://github.com/isogeny-labs/crypto/pull/8139). The multiple decompositions in the Delaplace–May reading notes motivate the counting question. The proofs below concern coordinate permutations of finite words. No novelty or running-time claim is intended.

**Result.** With the full alphabet, divisibility of the target classifies the permutation action. With any alphabet, the character recovers every orbit shape. Even the complete action can lose information about linear independence.

## 1. Which targets look the same?

Let G be a finite abelian group written additively, m a positive integer and A a subset of G. Let X(r) consist of words of length m over A summing to r. The symmetric group S_m permutes positions. The character of the complex permutation representation counts fixed words, since a permutation matrix has a diagonal one exactly at each fixed word.

First take A = G. For a permutation with k cycles of lengths c₁,…,cₖ, put d = gcd(c₁,…,cₖ). Then

    χᵣ(c) = |G|^(k−1) |G[d]|   if r belongs to dG,
            0                  otherwise.

Here G[d] is the kernel of multiplication by d. A fixed word has one value per cycle. The homomorphism from G^k sending those values to their cycle-length-weighted sum has image dG by Bézout's identity. Each nonempty fiber has size |G|^k / |dG|, proving the formula.

Since d divides m, and every divisor d occurs by taking m/d cycles of length d, two targets have equal characters **exactly when they belong to the same subgroups dG for all d dividing m**. Section 2 upgrades this to equivalence of actions.

All targets are equivalent exactly when gcd(m, |G|) = 1. In that case translating every letter by a solution of ma = s−r gives an equivariant bijection. Otherwise a common prime divisor gives nonzero m-torsion by Cauchy's theorem. Thus mG is proper, and an m-cycle distinguishes zero from any target outside mG.

For G cyclic of order n the signature reduces to gcd(r,m,n), using any integer lift of r. Indeed membership in dG means gcd(d,n) divides r. Taking d through divisors of gcd(m,n) recovers all divisors of the signature.

## 2. Can two different orbit profiles hide behind one character?

For these actions, no. This argument works for arbitrary A. Each orbit is a multiset of letters. Its shape λ is the partition of m given by the positive letter counts. Two orbits of the same shape are isomorphic by matching letters of equal multiplicity.

A permutation of cycle type μ fixes a word of shape λ only if the cycles can be grouped into blocks whose lengths sum to the parts of λ. In particular λ has at most as many parts as μ. With equal numbers of parts, only λ = μ contributes. In this diagonal case each orbit contributes the product over j of the factorial of the number of parts of size j, since equally long cycles may be assigned to the corresponding letters in any order.

Read character values in increasing order of the number of cycles. Subtract the contributions of previously determined shapes and divide by the positive diagonal value. This uniquely recovers the number of orbits of every shape. Matching orbits proves equivariant equivalence. The argument relies on word stabilizers and does not assert this for arbitrary group actions.

## 3. Does the action also determine rational rank?

Take A = {0,1,2,3,4} in the integers modulo 7 and m = 3. Encode each multiset by its five letter counts in ascending letter order. The complete orbit lists are below. Each three-digit word is a sorted representative.

| Target 5 | Count vector | Target 6 | Count vector |
| --- | --- | --- | --- |
| 014 | 11001 | 024 | 10101 |
| 023 | 10110 | 033 | 10020 |
| 113 | 02010 | 114 | 02001 |
| 122 | 01200 | 123 | 01110 |
| 444 | 00003 | 222 | 00300 |

Each side has two orbits of size six, two of size three and one singleton. Both characters on identity, transposition and three-cycle are (19, 3, 1). Match by shape, swapping the second and fourth rows on the right.

The left matrix has determinant 21. On the right the rows satisfy −R₁ + R₂ + R₃ − 2R₄ + R₅ = 0, and the leading four-by-four minor has determinant 6. Thus the rational ranks are **5 and 4**. An equivariant bijection may relabel letters separately in each orbit. The matrix records which letters are shared across orbits, information lost by those independent relabelings.

The gap persists over every prime field of characteristic greater than 7 by the same certificates. It also persists in any ambient group containing a copy of the cyclic group of order seven, by transporting the alphabet and targets along the embedding.

## Reproduction

Compile with `g++ -std=c++17 -O2 -Wall -Wextra -pedantic check.cpp -o /tmp/fiber-check` and run `/tmp/fiber-check`. The program checks 1,116 target and cycle-type combinations across 60 cases, using cyclic groups of orders 1 through 8 and products C₂ × C₂, C₂ × C₃, C₂ × C₄ and C₂³ at lengths 1 through 5. It checks fixed words with the formula, independently enumerates word orbits, compares every pair of target profiles with character equality, and checks the uniformity criterion. It enumerates all 35 sorted restricted words and verifies both ranks via the dependency and the two determinants.

For a four-letter witness at length four and a proof of minimality at that length, see #8152.
