# Resume: crypto @ research/ecdlp-degree-d-query-bias-20261217

<!-- Written for a fresh session with none of this conversation. A reader must
     be able to continue the work from this file and the checkpoint alone. -->

## Goal

Measure the bias of **degree-D algebraic coordinate tests** on prime-order
`E(F_p)` at `N = 2^20..2^26` against the `O(D/sqrt N)` single-test ceiling
conjectured by lead `LEAD-EXO-low-degree-algebraic-query-bound`
(crypto-autoresearcher, `knowledge/leads/ecdlp/exotic/`, `best_measured:
null`). PR #8567 (draft). Conductor: clear.

## Why this lead

Its cost model — group ops, equality tests, and tests `f(coords) = 0` with
`deg f <= D` — is the only model in the atlas that *prices* Zhang's
elliptic-net gate instead of refuting one mechanism at a time. PR #8558
closed the net route's *solve* and *test* mechanisms but explicitly left the
*summation aggregate* open; a degree bound would cover all three at once,
because the lab measured that gate's closed-form numerator degree growing as
`(index)^2` (`research/elliptic_net_lhalf_i1i2_20261217/toy/
sphere_checkpoint.json`: `deg_N` 33310/268974/940274 at index 0/3/6, fitted
exponent 1.95).

The existing 8-14 bit sweep (`research/prime_fourier_flatness_exp7_20261007/`)
cannot answer it: there `sqrt(N) <= 101`, so `D/sqrt(N) >= 1` for `D >= 16`
and the ceiling forbids nothing.

## Where the work is

`research/degree_d_query_bias_20261217/`

- `PROTOCOL.md` — frozen before any measurement. Statistic, four curves,
  three test families (R random / C cyclotomic-like / **B factor-base
  indicator**, the degree-D test index calculus actually performs), matched
  permutation null, preregistered decision rule, 84 cells, Bonferroni
  `alpha = 5.952e-4`.
- `ecarith.py` — exact `F_p` arithmetic, QR table, point count via
  `p+1+sum chi`, two-level orbit enumeration. **Validated**: chi against
  modexp (0 mismatches), point count against brute force (match), orbit
  against brute force at 9 block sizes (all match).
- `measure.py` — Horner, squarefree test, the three families, the statistic
  `Z = max_{j!=0}|S(j)|/sqrt(N)`, permutation null, positive control.
  **Validated**: Horner against direct evaluation, squarefree detector both
  ways, positive control `Z = 651` vs null max ~5 at 20 bits, i.e. the
  instrument demonstrably detects a leak.
- `sweep.py` — resumable, signal-safe driver. Banks every cell atomically to
  `results.json`; a rerun skips banked keys; nothing is written on
  SIGTERM/SIGINT beyond what is already valid.

## How to resume

```sh
cd research/degree_d_query_bias_20261217
exp status enet-degd-bias          # durable job
exp logs -f enet-degd-bias
python3 -c "import json;d=json.load(open('results.json'));print(len(d),sorted(k for k in d if k.startswith('curve')))"
# to continue by hand (skips banked cells):
exp compute --durable --name enet-degd-bias -- python3 -u sweep.py 20 22 24 26
```

## Measured so far (probe only, not the run)

| bits | p | N | orbit | rfft | null Z mean | positive control Z |
| ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 20 | 1048573 | 1047173 | 0.1 s | 0.16 s | 4.84 | 651.5 |
| 26 | — | — | — | 23.3 s, 10.5 GB peak | — | — |

Expected wall clock for the full sweep: about 2.5 h, dominated by 128 nulls
at 26 bits.

## Decision rule (do not change after the run starts)

- **Lead** only if a cell is at or below `alpha` *and* reproduces at or below
  `alpha` on an independent curve of the same size from seed `20261218`.
- **Closed at the random level** if every cell is inside its null band and
  the pooled slope of `Z` against `log2 D` is within `2 sigma` of zero.
- Otherwise inconclusive, with the reason recorded.

## Open threads

- The sweep itself (launched as durable job `enet-degd-bias`).
- Report, SVG/PNG graph and PDF per the `research-visuals` rule, then tick
  the `docs/ACTIVE.md` line and mark #8567 ready **last** (the non-draft
  freeze in `tools/prepush_research_gate.py` refuses added `.md` on a
  ready PR, which stranded #8446/#8447/#8448/#8558).
- A positive would feed `LEAD-EXO-hnp-advice-leakage`; turning a
  frequency-domain bias into key recovery is not measured here.
