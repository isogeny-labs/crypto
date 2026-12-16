# How short can an orbit-profile rank gap be?

**Three is the shortest possible word length, and five letters are necessary and sufficient at that length. With exactly four letters the shortest length is four.** The lower bounds here use only cancellation and rational linear algebra. The checker is an independent audit.

Fix an alphabet of distinct elements of a finite abelian group. At a fixed length and sum, take the complete set of letter-count rows of all words. These are the orbits under permutations of positions. The profile sorts each row separately and retains repetitions. Rank uses the original rows in common letter order over the rationals. A gap compares two sums on the same alphabet at the same length with equal profiles but different ranks.

| Alphabet size | Shortest length for a gap | Reason |
| --- | --- | --- |
| At most three | No length | All-length result in #8168 |
| Four | 4 | Cancellation proof below and the modulo-16 witness |
| Five or more | 3 | Length-two lower bound, modulo-seven witness and extension below |

Only the first line uses #8168. The other two lines and the minimum alphabet at length three are proved here independently. The minima range over the choice of group and alphabet.

## Lengths one and two

At length one a sum determines the letter. At length two each letter has a unique possible complement for the prescribed sum. Distinct rows therefore have disjoint supports, even when a letter is its own complement. Rank equals the row count, which the profile records.

## Why four letters cannot work at length three

Two different triples for the same sum cannot share a pair of letters, including a doubled letter. Cancelling that pair would identify their remaining letters. Work with at most four letters, padding the count rows with zero columns if needed.

Call a triple with a repeated letter a repeated-letter row. Its repeated letter is its **center**. There is at most one row per center. Any collection of such rows is independent. Restrict to the columns of their centers and order the rows accordingly. Each diagonal entry is at least two and the off-diagonal entries in that row sum to at most one. Strict diagonal dominance gives invertibility.

At most one triple has three different letters, since two three-element subsets of four letters share a pair. If present, call it ABC, with D the fourth column. A row centered at A must be AAA or AAD, since AAB and AAC would share a pair with ABC. The same holds for B and C.

Consider when ABC can be in the span of the repeated-letter rows.

1. **Some center among A, B and C is absent.** Say A is absent. To obtain a one in column A, the row DDA must occur with coefficient one. No other D-centered row can occur. In columns B and C we then need positive coefficients on their own centered rows, or the representation is impossible. The D entry is at least two, contradicting the zero in ABC.
2. **All three centers occur and D is absent as a center.** The coefficients on the three centered rows must be positive. To obtain zero in column D, all three must be pure triples AAA, BBB and CCC. Conversely these three span ABC.
3. **All four centers occur.** The four repeated-letter rows already have rank four. Every other family with that profile also has four repeated-letter rows with distinct centers and hence rank four.

Thus the only potential ambiguity is a profile of three pure triples and one all-distinct triple. Two different sums with that profile would require six distinct letters, since a pure triple has just one sum. That is impossible on four letters. Equal sums of course give identical complete fibers. This proves the exclusion.

## Length three on five letters

Use the alphabet (0,1,2,3,4) modulo seven. Digits in the table denote sorted representatives of words. Counts are in alphabet order.

| Sum 5 | Counts | Sum 6 | Counts |
| --- | --- | --- | --- |
| 014 | 11001 | 024 | 10101 |
| 023 | 10110 | 033 | 10020 |
| 113 | 02010 | 114 | 02001 |
| 122 | 01200 | 123 | 01110 |
| 444 | 00003 | 222 | 00300 |

Ordinary sums lie between 0 and 12, so the first column lists partitions of 5 and 12 into three parts between 0 and 4, and the second target uses only 6. Both profiles contain two all-distinct rows, two doubletons with a singleton, and one pure triple. The left determinant is 21. On the right the leading four-by-four minor is 6 and the rows satisfy −R₁ + R₂ + R₃ − 2R₄ + R₅ = 0. The ranks are five and four.

For any additional letters take a direct product with enough copies of the cyclic group of order four. Embed the original alphabet and targets with zero extra coordinates. Give each new letter its own unit coordinate. A length-three word using such a letter has a nonzero extra coordinate, so both fibers merely acquire zero columns. This proves sharpness for every alphabet size at least five.

## Length four on four letters

Use (0,1,2,7) modulo 16. Grouping by the number of sevens gives the complete lists below.

| Sum 0 | Sum 4 |
| --- | --- |
| (4,0,0,0) | (0,4,0,0) |
| (1,0,1,2) | (1,2,1,0) |
| (0,2,0,2) | (2,0,2,0) |

The profiles agree. The first three columns on the left have determinant −8. The middle row on the right is the average of two independent rows. Thus the ranks are three and two.

## Independent audit

Compile and run from this directory.

    g++ -std=c++17 -Wall -Wextra -pedantic -O2 -fsanitize=undefined -fno-sanitize-recover=all check.cpp -o /tmp/short-proof
    /tmp/short-proof

The program enumerates all subsets of the weight-three count rows, retaining nonempty families obeying pair cancellation. It compares every unordered disjoint pair with equal profile by fraction-free rank elimination. This tests a superset of realizable pairs, since different sums require disjoint fibers and the checker imposes no other group laws.

| Letters | Count rows | Admissible families | Pairs compared |
| --- | ---: | ---: | ---: |
| 1 | 1 | 1 | 0 |
| 2 | 4 | 7 | 3 |
| 3 | 10 | 59 | 94 |
| 4 | 20 | 909 | 10,068 |

No pair differs in rank. The program also groups all 125 and 256 ordered words for the respective witnesses and checks the profiles and ranks. The witnesses come from the examples in #8153 and #8152. No claims are made about ranks over finite fields.
