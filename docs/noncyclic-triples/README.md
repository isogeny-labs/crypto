# Length-three orbit-profile gaps in finite abelian groups

**Theorem.** A finite abelian group G admits a gap at length three if and only if

* its order is seven, or
* its order is at least nine and it is not isomorphic to C₃², C₂ × C₆ or C₂⁴.

Here Cₙ denotes a cyclic group of order n. In particular **every finite abelian group of order at least 17 works**. This is an existence result for a choice of alphabet and targets. It does not say that every alphabet works.

## Definitions

Choose a nonempty subset A of distinct elements of G. For a sum r the complete fiber contains one count vector per multiset of three letters from A summing to r, allowing repetition. These are exactly the orbits of words under permutations of positions. The profile sorts each row separately and retains multiplicities. At length three it is recorded by the counts of all-distinct triples, triples with exactly two equal letters, and pure triples, in that order.

A gap means two sums on the same alphabet have equal profiles and unequal **rational** row ranks in the original common letter order. An injective group homomorphism preserves both complete fibers on the image alphabet, since it preserves and reflects all equalities of sums. Thus a subgroup witness suffices.

## Minimal subgroups

Equivalently, G must contain at least one of the following groups. Each is minimal under subgroup inclusion up to isomorphism.

* Cₚ for any prime p ≥ 7, and C₉, C₁₀, C₁₂, C₁₅, C₁₆, C₂₅.
* C₂⁵, C₃³, C₄², C₂² × C₄, C₅², C₂² × C₆, C₃ × C₆, C₂ × C₈.

We prove the existence criterion below. To see minimality afterwards, for a composite cyclic order n with no positive proper subgroup, its largest proper divisor is at most eight. The smallest prime divisor is at most that divisor, so n ≤ 64. Testing divisors in this range gives exactly the six composite orders above. For each listed noncyclic group every maximal subgroup has prime index. Its order is at most eight or its type is C₃², C₂ × C₆ or C₂⁴, as follows by reducing one prime-power factor by its prime. All smaller subgroups inherit the exclusion.

## Cyclic witnesses

For all n ≥ 16 use letters (0,1,2,3,4,7) and sums 6 and 9. Each string below is a sorted word using actual letter values.

| Sum 6 | Sum 9 |
| --- | --- |
| 024 | 027 |
| 033 | 117 |
| 114 | 144 |
| 123 | 234 |
| 222 | 333 |

The ordinary sums lie between 0 and 21, so neither target has any other lift to this interval. Both profiles are (2,2,1). On the left the first four rows have a leading minor of 6 and −R₁+R₂+R₃−2R₄+R₅ = 0. On the right the first five columns have determinant 12. The ranks are four and five. The included programs check explicit witnesses for n = 7 and 9 through 15, and exclude all other cyclic orders below 16.

## Reduction by exponent

The invariant-factor decomposition gives a cyclic subgroup of order equal to the exponent e. Therefore e = 7 or e ≥ 9 is settled. The trivial group has one target. For the other exponents the following table is exhaustive. Each positive entry names a subgroup, and each negative entry is a whole group.

| e | Positive subgroups | Groups left for exclusion |
| --- | --- | --- |
| 2 | C₂⁵ | C₂ through C₂⁴, elementary abelian |
| 3 | C₃³ | C₃, C₃² |
| 4 | C₄² or C₂² × C₄ | C₄, C₂ × C₄ |
| 5 | C₅² | C₅ |
| 6 | C₂² × C₆ or C₃ × C₆ | C₆, C₂ × C₆ |
| 8 | C₂ × C₈ | C₈ |

For prime e the group is a vector space. At exponent four there are either two order-four factors, or one such factor and some order-two factors. At exponent six write G as C₂^r × C₃^s with r,s positive. The positive entries apply if r ≥ 3 or s ≥ 2. At exponent eight any second nontrivial factor supplies an involution independent of the order-eight factor. This proves the reduction without an assumption about the size of G.

## Explicit noncyclic witnesses

Use mixed-radix encoding with the first factor least significant. For example 7 in C₂ × C₈ means (1,3). Addition is coordinatewise. Each row of the table is checked by both programs.

| Factors | Alphabet | Sums | Ranks | Common profile |
| --- | --- | --- | --- | --- |
| 2,2,2,2,2 | 0,3,8,9,10,12,14,15,18,21,22 | 23,4 | 5,6 | 6,0,0 |
| 3,3,3 | 0,1,2,3,4,6,9,18 | 9,8 | 5,4 | 2,1,0 |
| 4,4 | 0,1,2,3,4,5,8 | 8,1 | 7,6 | 2,4,1 |
| 2,2,4 | 0,1,2,4,5,6,8,9,10 | 15,3 | 6,7 | 7,0,0 |
| 5,5 | 0,2,3,10,11,13,14 | 24,21 | 5,6 | 4,2,0 |
| 2,2,6 | 0,1,2,7,8,12,14 | 2,1 | 5,6 | 1,4,1 |
| 3,6 | 0,2,3,6,10,13 | 8,1 | 4,5 | 2,2,1 |
| 2,8 | 0,1,2,3,4,6,8 | 12,2 | 5,6 | 2,3,1 |

## Reproduction and scope

Run `sh replay.sh` from this directory with a C++17 compiler supporting undefined-behavior checks. The finite certificate is [cases.txt](cases.txt). A line containing only a group code requests exhaustive exclusion. Other lines give a group code, two targets and the full alphabet. Codes 1 through 15 denote cyclic orders. Larger codes concatenate the single-digit cyclic factors. [results.txt](results.txt) records ranks, profiles and the first checker's alphabet counts.

1. The first checker enumerates sorted triples and uses fraction-free elimination with gcd normalization. For the 13 excluded groups it checks all 35,527 alphabets containing zero. Translation by t preserves profiles and ranks and sends a sum r to r+3t, a bijection on targets even when multiplication by three is not invertible.
2. The audit uses separately coded group addition and ordered triples, deduplicates by sorted multiset, and tests **all 71,041 nonempty alphabets** in those groups. Modular elimination at the prime 2,147,483,647 gives exact rational ranks here. There are at most 16 columns in every tested alphabet, and every row has norm at most three. Hadamard bounds the absolute determinant of every square minor by 3¹⁶, below the prime.

Both check every pair of matching profiles in the exclusions and verify all 16 specified positive examples. For the comparison the script converts each full alphabet count to the corresponding count containing zero by (count+1)/2. The positive checks need only one witness per listed group. No sampled absence is used. The classification concerns length three only. It leaves open which of the excluded groups admit gaps at longer lengths.
