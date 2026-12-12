# A conditional packing bound for K3 fixture 4

The [earlier interval](../smoothness_k3_four_20261212/) was 25 to 34 classes. **Every feasible dictionary needs at least 26.** With the [earlier witness](../smoothness_k3_four_20261212/records/witness) the current interval is 26 to 34. The corresponding sum for separate dictionaries on resolved fixtures is 39 to 47, including [13 on fixture 8](../smoothness_k3_eight_min_20261212/) and zero on fixtures 5 and 7. Fixtures 1, 2, 3 and 6 stay open. [pcc:unverified]

## What is being minimized

We keep the 272 signed original factors, all 5,504 genuine triple classes through height 14 and no genuine pair additions. Each new height-16 class costs one and supplies both signs on every fibre. A word may use at most two letters including repetitions and must lift to the point's original minimum height. No general smoothness or runtime improvement follows. [pcc:unverified]

The [trace-based enumeration](../smoothness_k3_top_20261212/check.rs) retains all 2,728 minimizing labels of 2,137 residual negation orbits, or 4,274 signed targets on 39 finite fibres. None is fixed by negation. The [prior reader](../smoothness_k3_pairfree_20261212/) handles fixed points and infinity separately. The 49,350 nonimages are outside the problem. Parameters 748, 1299, 3645 and 7888 are singular. [pcc:unverified]

## Why repeated inequalities are valid

For each orbit, record the set of paid classes in each signed word. A strict superset is redundant for coverage because another actual word realizes the smaller support. There are 386,926 singleton supports and 356,240 two-class supports after reduction. Of 16,288 available classes, 128 occur in none of them. Rows 277 and 934 have the same 176 two-class choices and no singleton. Every dictionary therefore contains at least one of these pairs. [pcc:unverified]

Make a list for an ordinary row by retaining every singleton and one endpoint of each two-class support, then removing duplicates. Every feasible dictionary meets this list, regardless of which word is used. Another endpoint choice gives another necessary inequality, even for the same row. Adding the inequalities with positive integer weights is valid because a class is charged for **every** list containing it. Hitting the lists alone need not produce a word.

Fix a forced pair F. Let W be the total list weight, G the weight of lists intersecting F, counted once per list, and M the largest weight incident on one class across all lists. A dictionary D containing F satisfies

```
W - G <= sum of loads on D outside F <= (|D| - 2) M.
```

The [checker](verify.rs) splits the forced choices by parity of their zero-based index in support order. It verifies each selected endpoint against the original row, reconstructs every load and tests **W − G > 23 M** for [all 176 choices](records/branches.tsv). Even a dictionary containing several forced pairs is covered by the argument. [pcc:unverified]

| Group | Lists | Distinct rows | W | M | Least excess over 23 M |
|---|---:|---:|---:|---:|---:|
| [Even](records/proof-0) | 488 | 348 | 242653190 | 10000005 | 18937 |
| [Odd](records/proof-1) | 451 | 336 | 242969870 | 10000004 | 1060811 |

Each record gives the one-based row, weight and hexadecimal endpoint choices. Read bits low first in each digit, skipping singletons. Zero selects the first endpoint. The [verification log](records/verify.txt) counts 262,277 support checks and 261,570 load additions for the weighted lists. The two certificate files occupy 45,204 bytes together. [pcc:unverified]
