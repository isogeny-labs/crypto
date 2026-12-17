# Formal support for all subset sizes

The question is whether the exact formal count on page 3 of [the historical note](../report.pdf) extends to every subset size. Inputs are formal integer vectors only. No elliptic curve, target or randomness enters this study. The earlier counts at sizes 2 through 4 are calibration evidence. No out-of-sample inference is made from those counts.

## Counting argument

A block consists of the six signed labels ±a, ±b, ±(a+b) with a and b independent. Each **output vector** is assigned the set of subset sizes that can produce it. Complementation negates the vector and changes size k to 6−k. Negating all labels preserves size. Listing sizes 0 through 3 and taking complements gives four disjoint classes.

| Class | Distinct outputs | Allowed sizes |
| --- | ---: | --- |
| Z, zero | 1 | 0, 2, 3, 4, 6 |
| A, signed labels | 6 | 1 through 5 |
| B, other nonzero pair sums | 6 | 2, 4 |
| C, doubles | 6 | 3 |

For a direct sum of t blocks choose class counts z,a,b,c summing to t. The number of output vectors is the multinomial coefficient times 6^(a+b+c). Skip the all-zero vector. The minimum size is L=a+2b+3c and maximum is U=6t−L. Membership of m in [L,U] has these additional conditions.

- With a>0 every integer occurs. One A supplies a consecutive interval of width four, which fills the gaps of at most two in the remaining allowed sets.
- With a=z=0 only sizes of the same parity as L occur. B contributes zero or two beyond its minimum and C is fixed.
- With a=0 and z>0 remove exactly L+1 and U−1. One Z misses 1 and 5. In an induction adding B translates the current set by 0 and 2. Adding Z translates it by 0,2,3,4,6. The union in each case misses just the two indicated offsets since the initial span is at least six.

Sum the multiplicities for the allowed classes. This counts each nonzero output once because its block types are unique. Projection to a finite group can identify outputs and kill nonzero elements. The formal support is an upper bound only.

## Frozen numerical check

For t=1,2,3,4 compare the formula at every m with a literal enumeration of all subsets of 6t labels. Count distinct nonzero integer vectors. Repeat the direct enumeration in reverse label order. Exact agreement, endpoint zeros, complement symmetry and the t=1 counts are mandatory. At t=1,m=3 the 12 outputs are a known positive control. At m=0 the null count is zero. A discrepant cell invalidates the finite assertion. No exclusions, retries, wall-clock claim or secret inputs. The full subset panel has at most 2^24 subsets in a single arm and case. A single local process has 180 seconds and 512 MiB of address space. The formula is the mathematical result. The executable finite panel is pending admission. [pcc:unverified]
