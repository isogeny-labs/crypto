# F101 recursive conic experiment

The held-out panel reproduced a unit coefficient on the fixed trace with
the reference point retained. This held after removing all eight conics
whose equations also occurred in the original panel. The closest sampled
controls with no actual residual overlap produced nonzero coefficients in
two cases, both multiples of 33 modulo 99. Those controls had more
projected nuisance columns than the original witness.

## 1. Frozen witness

The original ledger from PR #8593 matched its pinned SHA-256. The 17
signed rows independently summed to $T+89G=O$, with every other column
zero modulo 99. Seven actual residual places induced 33 edges among the
contributing conics. Sixteen rows formed a connected component, and the
remaining row had no shared residual among the other contributing rows.
Checking each of the 70 single-place families gave zero surviving fixed
trace coefficients. Reserving only $T$ also gave zero.

## 2. Recorded controls

The original witness uses six rows of residual degree pattern $1+1+1$
and eleven of pattern $1+2$, with 16 nuisance columns and 68 incidences.
The control protocol excludes the original witness rows and any repeated
residual-place key. The exact per-row width profile produced no complete
panel in 8,192 deterministic greedy draws. This is a bounded matching
failure.

Dropping the per-row width restriction produced 8,192 distinct complete
panels. No panel matched both the nuisance column count and incidence
count. The audit kept the 32 closest under the frozen distance rule.
Two retained a nonzero coefficient, with local ideals $(3)$ modulo 9
and $(11)$ modulo 11. Their projected nuisance widths were both 21,
with 68 and 71 incidences respectively. One verified three-row witness
gave $33T+66G=O$. The other 30 controls had zero fixed-coefficient ideals
in both factors. [pcc:unverified] The controls show that actual place overlap is
unnecessary for some surviving coefficients on this curve. The bounded
comparison leaves the effect of overlap on unit coefficients unresolved.

## 3. Held-out panel

The next 32 rational anchors were disjoint from the first 32 variable
anchors, with the same marked quadratic and base place. The 496 trials
admitted 355 smooth distinct sections. A native checker independently
verified every admitted conic, full intersection factorization,
scheduled incidence, canonical place, Frobenius trace and signed
elliptic sum. It checked 2,013 places in the original 358 conics and
1,989 in the held-out 355 conics. An altered trace failed that checker. [pcc:unverified]

| Measure | All held-out rows | After removing equations found in the original |
| --- | ---: | ---: |
| Conics | 355 | 347 |
| Shared residual places | 69 | 63 |
| Components with any surviving coefficient | 2 | 3 |
| Components with a unit fixed coefficient | 1 | 0 |
| Single-place families with any surviving coefficient | 0 | 0 |
| Rows in a unit witness pooled across rows with reuse | 18 | 20 |
| Surviving coefficient when only $T$ is reserved | 0 | 0 |

The three positive components in the 347-row subset each had nonunit
fixed coefficients. Its pooled 20-row combination retained
$T+89G=O$ and cancelled all nuisance columns. The result applies to these
panels on F101, with the fixed quadratic place and reference retained.
Both panels use the same curve and common anchors.

## Reproduction and costs

Run `bash replay-followup.sh` in this directory with Node.js, a C++17
compiler, and GMP development libraries. Use a checkout with the pinned
header revision available to Git. The script checks those header digests,
builds the native checker and recreates both ledgers.
It independently checks their sections and compares
the SHA-256 digests of all five result files. The starter source is pinned
to b3854750708a55ba28aa6d9284c30cd53b30fd96 in PR #8593. The changes
limit the alternate candidate schedule to the next 32 anchors and
add local-ideal reporting and verification. The archived native headers
come from b60f6d4fe49d709f153460eda03435d6127140da.

Individual wall times in one local run were 0.308 s for the witness
audit, 1.714 s for the control pass including audit, 1.003 s for
held-out collection, 0.371 s for its graph and elimination check,
7.791 s for native compilation, and 0.422 s and 0.308 s for independent
native verification of the original and held-out ledgers. Timings are
single observations and exclude development and packaging.
The complete replay, including compilation, took 13.277 s wall time.

[Original experiment](https://github.com/isogeny-labs/crypto/pull/8593)
