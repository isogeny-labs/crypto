# Extend the PDP cold-mechanism scaling to bigger prime fields

Task T-293, 2026-12-12. PR #7923. The scaling ladder (PR #7910) stopped at
p=2^22, where the DP builder's memory and construction stop being
toy-feasible. This pushes the ladder into p ~ 2^24..2^28.

## Design

Ladder p in {16777259, 67108879, 268435459} (2^24, 2^26, 2^28; the lane's
exact O(p) enumeration finds the prime-order curve at each size). Per rung:
a density-1 cell (box B = 4 n^{1/4}, multiplier 4) measuring all four cold
mechanisms; the DP comparison is retained only where construction and memory
stay feasible. One DP-comparison cell beyond 2^22 at the density the DP
builder can still carry (p=2^24, multiplier 2). 50 matched LCG targets per
cell (seed 0x20261212).

Falsification target (declared before running): (1) every density-1 cell
must have a no-construction arm winning, matching the 2^22 measurement, or
the deviation is reported; (2) the DP-comparison cell must confirm
below-DP; (3) skipped DP comparisons are named gaps with the analytic bound
labeled derived, never silent.

## Measurements (group-addition units, `[pcc:unverified]`)

### Density-1 cells (multiplier 4)

| p | n | B | split states / constr | cold: full / right-lazy / on-demand / both-lazy | winner |
|---|---|---|---|---|---|
| 16777259 | 16773749 | 252 | 60936 / 122016 | 122529 / 63101 / 261370 / **20454** | both-lazy |
| 67108879 | 67116523 | 360 | 117612 / 235296 | 236207 / 124115 / 1118449 / **48730** | both-lazy |
| 268435459 | 268420639 | 508 | 227528 / 455056 | 455987 / 236385 / 2125195 / **87641** | both-lazy |

DP skipped at all three rungs — named gap: at these sizes the DP builder's
level-3 state count (~n) and level-4 transitions (~n·B) exceed feasible
memory and time. The analytic bound is labeled derived: split states
2B^2 = 32 sqrt(n) < n for n > 1024, so the below-DP property holds at every
density-1 rung without measuring the DP.

### DP-comparison cell beyond 2^22 (p=16777259, multiplier 2)

DP: 8,513,280 states, 48,192,560 construction additions. Split: 16,640
states, 33,280 additions. **Below-DP confirmed: 512x fewer states, 1448x
cheaper construction.** Density 0.54; the winner there is right-lazy
(31,679 vs full 36,262, both-lazy 37,365) — a different winner than the
2^22 multiplier-2 cell at density 0.50 (full won), which is the expected
behavior of a box-size-specific threshold: the map's density cutoff moves
with the box, and at this cell right-lazy's construction saving outweighs
full's cheaper miss path.

### Findings

1. **The density-1 winner transfers across the whole ladder**: both-lazy
   wins at 2^24, 2^26 and 2^28 (5.9x, 4.8x, 5.2x below the full table),
   matching the 2^22 high-density rung.
2. **Below-DP holds at 2^24 where the DP is still measurable**, with the
   gap widening (512x states, 1448x construction at 2^24 vs 31x/77x at
   2^16).
3. **The DP-feasibility boundary is a result**: the DP comparison stops
   being measurable between 2^22 (feasible) and 2^24 multiplier 4 (infeasible);
   beyond that the analytic bound carries the claim, labeled derived.
4. Split construction continues to scale ~B^2 (122K..455K additions across
   the ladder) while group sizes grow 16x per rung.
5. On-demand never wins at any rung (box-scan cost scales with B).

## Decision

The cold-mechanism conclusions extend to bigger prime fields at every
measured cell: the density-1 winner is both-lazy bounded across 2^24..2^28,
below-DP is confirmed where measurable and bounded analytically where not,
and every infeasibility is a named gap. Class: engineering [pcc:unverified]
— scaling measurements of existing mechanisms; no new mechanism claimed.

## Caveats

- Group-addition units; construction charged per mechanism, median query per
  cell; 50 targets per cell; box construction, root work, hashing, memory
  unpriced and shared.
- One curve per rung (the first prime-order curve the exact enumeration
  finds); one extra high-density cell per the declared design.
- The analytic below-DP bound at skipped rungs is derived, not measured.
- Runtime is dominated by the exact O(p) point enumeration for curve
  discovery (the 2^28 rung alone enumerates ~268M points).
- Deterministic: repeated runs byte-identical raw-result.json.

## Reproduction

```
cd research/prime_pdp_cold_scaling_bigger_20261212/native
cargo test --release   # 20/20
cargo run --release    # writes runs/raw-result.json; all hard checks pass
```