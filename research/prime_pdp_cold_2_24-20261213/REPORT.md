# Cold single-target PDP at 2^24: the cold-winner map flips with scale

Task T-675, 2026-12-13. PR #8094. Extends the cold question (T-253/T-269)
to the rank-closure scale.

## Design

At 2^24 (p=16777259, prime order n=16773749 via exact enumeration):
density-1 Hasse-bound box (b=252, cols=248), split-table construction, and
three arms on the same targets: the full split table (construction + scan
query), the both-lazy arm (construction + on-demand interleaved query), and
the matched rho reference. Cold cost charges construction to the table arms
in full. Crossovers are measured on cumulative sums, not modeled.

Falsification target (declared before running): the split arm must cross
within 300 targets (its per-target query is below rho's); the lazy arm's
crossing is reported, not required; every decomposition re-checked.

## Measurements (group-addition units, `[pcc:unverified]`)

| quantity | value |
|---|---|
| table construction | 122016 adds |
| cold single target | split 122663, lazy 135453, **rho 6353** |
| batch query median / target | split **393**, lazy 23081, rho 6217 |
| found rate | 300/300 all arms |
| **crossover** | **split arm N=21**; lazy arm: none within 300 |

## Findings

1. **Cold, rho wins**: 6353 vs 122663 (split) / 135453 (lazy) -- ~19-21x.
   The one-time construction dominates a single target at this scale.
2. **Warm, the split arm crosses at N=21**: from 21 targets on, its total
   (construction + N x 393) stays below rho's (N x 6217). The batch
   amortization is real and small-N.
3. **The both-lazy arm never crosses here** (23081/target > 6217/target):
   its on-demand interleaved generation is ~59x the split arm's per-target
   query at this box size. **The cold-winner map flips with scale**: at
   p=4093 both-lazy won cold (865 vs full-split 1689, PR #7898); at 2^24
   the full split table wins over both-lazy by ~59x per query. The lazy
   mechanism's construction saving is swamped at larger boxes by slower
   generation.
4. All three arms found 300/300 targets; every decomposition re-checked by
   exact group law.

## Decision

The cold-winner map is scale-dependent and must be quoted per scale, not as
a lane-wide law. At 2^24: rho cold, split-table warm from N=21, both-lazy
dominated. Class: engineering [pcc:unverified] -- a scale-dependence
measurement of existing mechanisms; no new mechanism. The 2^32 rung runs
detached (order counting ~6h) and is collected on a later check-in.

## Caveats

- Group-addition units; box construction, root work, hashing, memory
  unpriced and shared.
- The lazy arm's budget (200M) was not the binding limit here -- its
  per-target generation cost is; the budget only caps the scan.
- Deterministic at fixed seed.

## Reproduction

```
cd research/prime_pdp_cold_2_24-20261213/native
cargo run --release   # writes runs/raw-result.json; hard checks pass
```
