# Synthetic plane-quartic results

The measured adaptive candidate does not establish expected fourth-root complexity. At the two largest fields in the panel, neither capped variant recovered any of the six targets. The existing signed Diem solver recovered all six. Each recovered scalar in this comparison passed a separate scalar-multiplication replay.

## Rank interpretation

For a relation matrix M and its submatrix L containing the columns outside a chosen set, the space of resulting rows supported on the chosen set has dimension rank(M) − rank(L). This follows by restricting the projection onto the outside columns to the row space of M. With m input rows, the coefficient vectors that cancel the outside columns have dimension m − rank(L), including m − rank(M) dimensions that produce the zero row. Measuring this quantity on a fixed seed permits a comparison when the set of retained columns changes.

At the deeper relation cap, the median rank on the final base increased from 17 to 169 at p = 65,537 and from 21 to 215 at p = 131,101. The median ranks on the original seed stayed at 7 and 11 respectively. This evidence attributes much of the increase to constraints involving the newly retained variables. The data do not establish that the added rank improves target recovery.

## Matched synthetic targets

Each field has three targets. Times are median cold CPU milliseconds on the recorded host. The adaptive and fixed candidates used the same capped work schedule. Signed Diem ran to completion. Rho had a fixed work budget, so the exhausted runs are censored.

| Field | Fixed solved | Adaptive solved | Signed Diem solved | Fixed ms | Adaptive ms | Signed Diem ms | Rho recoveries, plain / negation |
| ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 4,099 | 3 / 3 | 3 / 3 | 3 / 3 | 179 | 159 | 18 | 0 / 3, 1 / 3 |
| 16,411 | 3 / 3 | 3 / 3 | 3 / 3 | 571 | 456 | 39 | 0 / 3, 0 / 3 |
| 65,537 | 0 / 3 | 0 / 3 | 3 / 3 | 726 | 710 | 162 | 0 / 3, 0 / 3 |
| 131,101 | 0 / 3 | 0 / 3 | 3 / 3 | 1,401 | 1,386 | 405 | 0 / 3, 0 / 3 |

The smaller-field timing differences are finite-panel observations. This panel alone does not establish an asymptotic speedup or generalize across curves or machines. Rho times at exhausted budgets measure work performed rather than time to a solution.

The expected work required for elimination and the success probability over increasing input sizes remain unproven. A bounded trial schedule alone does not bound expected work to recover a logarithm.

The frozen protocols, inputs, raw runs and scalar replays are retained with the local research archive. The results in this note were checked against those records.

## Independent replay of the R14 archive

The [R14 panels](../../research/quartic_diem_exponent_nofb_20261205/RESULTS.md) cover 24 distinct prime-order inputs across five fields from 4,099 through 262,147. Each input appears under four solver seeds and two sampled-base Diem variants, giving 96 paired runs and 192 rows. The three decompressed panels matched the [published checksums](../../research/quartic_diem_exponent_nofb_20261205/data.sha256). Pairing used the curve, base point, order, generator and target coordinates.

A separate local verifier represented each typical class D − H + P₀ by the degree-eight divisor E = D + P₀ + H relative to 2H, where H is a line section. It used quartic spaces and sextic residuals for arithmetic. All 24 distinct recovered scalars satisfied [k]G = T. Every generator was nonzero and satisfied [r]G = 0. All 24 checks with k shifted by one failed as expected. The verifier used the recovered scalar as the proposed answer and ignored the planted scalar and producer certification flag.

At p = 262,147 the paired control averaged 463.5 million counted units and the nofb variant averaged 191.2 million, a 2.42× reduction. The mean numbers of line and descent trials agreed in every field. Using R14's unit-weight counts, the nofb slope of log mean work against log geometric-mean r was 0.360 across the five fields. Mean work divided by r^(1/4) rose from 4,016 to 16,501. These finite observations use R14's analytic rho reference. They supply no additional measured rho recoveries for the matched panel above.

## When linked descent exceeds the fourth-root budget

Consider the [Linked collector](../../src/cryptanalysis/quartic_ladder.rs) on a full prime-order Jacobian with r of order p³ and N of order p rational curve points. Let B count the base points including P₀, and M the off-base vertices in the root component before descent. Fix that graph independently of a uniform initial shift. Assume typical triples, at most two off-base entries per admitted triple, a fixed stride until the first linked row and a requirement for at least one such row.

Before or at the first linked row, a triple must use either two base entries or a base entry and an initial off-base root vertex. Until then every admitted edge joins two vertices outside the initial root component. Those edges cannot grow that component. Counting unordered divisor sums by choosing the two specified entries followed by any curve point gives at most B(B+M)N classes. For n trials the union bound gives

    Pr(first linked row by n) ≤ n B(B+M) N / r.

Each position has a uniform marginal even when the steps are correlated. Sampling the initial scalar from the nonzero residues replaces r in the denominator by r−1. A bounded number of signs or fixed offsets changes only constants.

In cold work W, charging each line, base entry and trial gives M = O(W) and n = O(W). **If elimination costs at least B² up to logarithmic factors**, then B ≤ Õ(√W). The bound becomes Õ(W^(5/2) / r^(2/3)). Constant success needs Ω̃(r^(4/15)) work. The same necessary condition applies to expected work for a Las Vegas solver by truncating at twice its mean, provided the size bounds hold on the truncated paths.

With a uniform stride over the whole group independent of a uniform start, distinct positions before r steps are pairwise independent. Here let V count **all** off-base vertices before descent. An initially disconnected edge u–v can join the root through u, after which a linked row may use v without repeating u. The initial root count M alone misses that case.

A linked triple either uses only the base and those V vertices or shares an off-base point with an earlier admitted triple. In the latter case there are at most N choices for the shared point, B² for the two required base entries and N² for the remaining entries. In the unsigned convention this gives

    Pr(first linked row by n) ≤ n B(B+V)² / r + binom(n,2) B² N³ / r².

At most two new residual vertices occur per line, so V = O(W). Under the same elimination assumption this requires Ω̃(r^(2/7)) work for constant success. The stronger argument requires pairwise independence. A fixed generator alone gives no such guarantee. Neither bound rules out a smaller surviving elimination core, target-directed steps or other descent rules. Applying either bound to the adaptive panel would require establishing its hypotheses for that implementation.
