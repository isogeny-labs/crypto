# Degree-D algebraic query bias at N = 2^20 .. 2^26

Measures the bias of degree-`D` algebraic tests on elliptic-curve point
coordinates against the `O(D/sqrt N)` single-test ceiling conjectured by
`LEAD-EXO-low-degree-algebraic-query-bound` (crypto-autoresearcher lead
atlas, `best_measured: null`). `[pcc:unverified]`.

| file | what it is |
| --- | --- |
| `PROTOCOL.md` | frozen before any measurement: statistic, curves, three test families, matched null, preregistered decision rule |
| `NOTE.md` | the multiplier-invariance lemma, the `Z = min(2D, random level)` law, what the conjecture's content actually is, and what it would mean for the elliptic-net line |
| `report.pdf` / `report.typ` | generated report; every number comes from the JSON below |
| `bias.svg` / `bias.png` | the two-panel visual record |
| `results.json` | raw `t = 1` sweep, one entry per cell and the null draws |
| `twopoint_results.json` | raw `t = 2` sweep: realised zeros against the Bezout ceiling |
| `summary.json` | the decision rule applied |
| `sweep.log`, `twopoint.log` | run transcripts |

## Reproducing

```sh
exp compute --durable --name enet-degd-bias -- python3 -u sweep.py 20 22 24 26
exp compute -- python3 -u twopoint_sweep.py 20
python3 analyze.py && python3 figure.py
rsvg-convert -w 1700 bias.svg -o bias.png && python3 build_report.py
```

`sweep.py` is resumable and signal-safe: it banks every cell atomically and a
rerun skips what is already banked.

## Instrument checks

Run before any measurement, all passing:

- quadratic-character table against modular exponentiation: 0 mismatches
- curve order `p + 1 + sum chi` against a brute-force point count: match
- orbit enumeration against brute force at nine block sizes: all match
- Horner evaluation against direct evaluation: match
- squarefree detector on `x^2 - 1` and `(x-3)^2`: correct both ways
- positive control (symmetric log-aware predicate): `Z = 651` at 20 bits and
  `1303` at 22, against a null maximum near 5 — the instrument detects a leak
  when one is present
- multiplier invariance: `Z` bit-identical at `b = 1, 2, 7, 187394, N-1,
  (N+1)/2`, as Lemma 1 of `NOTE.md` requires

## Headline

`Z = min(2D, random level)`. The Weil cap for the genus-`(D+1)` double cover
is *attained* at `D = 1` (`|S|/sqrt(p)` = 2.000601 and 2.000304, spread
3e-4 over 21 cells) and stops binding at `D = 4`, beyond which the statistic
is pinned at the random level and flat over a 16-fold range of `D`. No cell
reaches the preregistered `alpha`. The recorded verdict is INCONCLUSIVE
because the frozen slope criterion was mis-specified for a saturating
statistic; the reason is diagnosed in `report.pdf` and the verdict is left
unchanged.
