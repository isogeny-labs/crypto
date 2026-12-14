# Integer orbit-profile gaps and a sharp cyclic transfer threshold

**An integer example exists.** With letters (0,1,2,3,4,7), length three and ordinary sums 6 and 9, the ranks are four and five. Both complete fibers survive unchanged modulo every n ≥ 16. No fixed integer example, at any positive length, has a smaller threshold for unchanged reduction at every subsequent modulus.

If examples may vary with n, **a length-three gap exists in the cyclic group of order n exactly for n = 7 or n ≥ 9**. The two thresholds answer different questions.

A complete fiber has one row per multiset of letters with the prescribed length and sum. The profile sorts each count row separately and retains repetitions. Rank is over the rationals using the original rows with a common letter order. A gap means equal profiles and different ranks for two sums on the same alphabet.

## The integer witness

Digits denote actual letters. Counts use the alphabet order above.

| Sum 6 | Counts | Sum 9 | Counts |
| --- | --- | --- | --- |
| 024 | 101010 | 027 | 101001 |
| 033 | 100200 | 117 | 020001 |
| 114 | 020010 | 144 | 010020 |
| 123 | 011100 | 234 | 001110 |
| 222 | 003000 | 333 | 000300 |

The lists can be checked by fixing the smallest letter and taking the remaining complementary pair. Each has two triples with distinct letters, two with one double and one pure triple. On the left, −R₁ + R₂ + R₃ − 2R₄ + R₅ = 0 and the leading four-by-four minor is 6. On the right the first five columns have determinant 12.

Length one cannot give a gap. At length two each letter has a unique possible complement, so distinct rows have disjoint supports. Thus length three is shortest. Six is also the smallest integer alphabet at length three, using the previous results #8171 and #8172. An integer example with fewer letters would transfer to arbitrarily large cyclic groups of order coprime to seven. The first result excludes at most four letters, and the second requires an element of order seven for five letters.

## The exact threshold for a fixed pair

Translate the smallest letter to zero and the targets accordingly. Write L for the largest letter, m for the length and r < s for the ordinary target sums. Let

    B = max(s, mL − r).

For any integer gap m ≥ 3, so B ≥ mL/2 > L. For n > B the letters remain distinct, and neither target plus or minus n lies in [0,mL]. All rows therefore remain exactly as before. At n = B, either the all-zero word joins the higher fiber or the all-L word joins the lower fiber. Consequently B+1 is the exact least threshold beyond which **both complete lists are unchanged**, starting at the threshold itself.

For the displayed example B = 15. Modulo 15 the word 777 joins sum 6. Direct enumeration shows that among n from 8 through 21, exactly 13, 14 and 16 through 21 preserve both lists. Smaller isolated successes do not lower the uniform threshold.

## Why 16 is globally sharp

With at most three integer letters no gap is possible. For two or more distinct letters the mass and ordinary sum constraints are independent. With three letters the rows are on a line, so rank is determined by row count. With one or two letters every attainable sum has one row. Thus L ≥ 3, and m ≥ 3 by the complement argument.

Any threshold at most 16 forces mL ≤ 30. It suffices to check 3 ≤ L ≤ 10, 3 ≤ m ≤ floor(30/L), both endpoints included and at least two interior letters. Translation is the only normalization. The 1,133 alphabet-length cases give exactly four hits, all with threshold 16, in two reflection pairs.

| Alphabet | Length | Sums | Ranks |
| --- | ---: | --- | --- |
| 0,1,2,3,4,7 | 3 | 6,9 | 4,5 |
| 0,3,4,5,6,7 | 3 | 12,15 | 5,4 |
| 0,1,2,4,5,7,8 | 3 | 9,10 | 6,5 |
| 0,1,3,4,6,7,8 | 3 | 14,15 | 5,6 |

The minimality assertion concerns the same integer alphabet and targets reduced unchanged. It imposes no restriction on different examples for different moduli.

## Cyclic groups when the alphabet may vary

For orders 2 through 15 both programs check alphabets containing zero in increasing size order, stopping at the first gap per order. Translation gives this normalization because shifting the letters by t shifts each sum by 3t. The trivial group has just one sum. The complete finite output is in [cyclic.txt](cyclic.txt). Combining it with the integer transfer and the lower bounds of #8171 and #8172 gives the following sharper statement.

| Order n | Minimum letters at length three |
| --- | ---: |
| 1 through 6, or 8 | No gap |
| Any multiple of 7 | 5 |
| 11 | 7 |
| All remaining n ≥ 9 | 6 |

For multiples of seven embed the five-letter example of #8172 in the order-seven subgroup. For every other order #8172 rules out five letters. The finite search handles 9 through 15, and the integer example supplies six letters for all n ≥ 16. The existence classification alone uses only this note's checks. The minimum-size refinement uses the earlier theorems.

## Reproduction

Run `sh replay.sh` in this directory with a C++17 compiler supporting undefined-behavior checks. It compiles both programs and diffs the full results against [records.txt](records.txt) and [cyclic.txt](cyclic.txt). Columns are threshold or modulus, length, alphabet, two targets and two ranks. A cyclic line ending in `none` means no witness.

* `search.cpp` enumerates weak compositions for the integer scan and sorted triples for cyclic groups. It computes rank modulo the prime 2,147,483,647. Hadamard's bound gives every square minor magnitude at most m raised to the alphabet size. For integer cases the maximum bound is 3¹¹ = 177,147 over the eligible widths and lengths. For cyclic cases it is at most 3¹⁵. Thus modular elimination preserves rational rank.
* `audit.cpp` enumerates ordered words, deduplicates by count vector, compares every pair of complete profiles and computes rank by integer elimination with gcd normalization. It also checks exact fiber preservation for the primary example at each modulus from 8 through 21.
