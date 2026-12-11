# Synthetic plane-quartic results

The measured adaptive candidate does not establish expected fourth-root complexity. At the two largest fields in the panel, neither capped variant recovered any of the six targets. The existing signed Diem solver recovered all six. Each recovered scalar in this comparison passed a separate scalar-multiplication replay.

## Rank interpretation

For a relation matrix M and its submatrix L containing the columns outside a chosen set, the space of row combinations that eliminate those outside columns has dimension rank(M) − rank(L). Measuring this quantity on a fixed seed permits a comparison when the set of retained columns changes.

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
