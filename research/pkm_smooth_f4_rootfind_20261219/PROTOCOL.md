# Smoother auxiliary curve for F4 + rootfind oracle on the same factor base

**Date:** 2026-12-19 · **Branch:** `opencode/pkm-smooth-f4-20261219` ·
**PR:** #8626 · **Status:** pre-registered before any measured cell.

## Question

1. On a 20-bit prime-order instance, does a **smoother** auxiliary curve —
   a mixed-degree PKM Vélu chain (`∏ degrees = S`, degrees = primes ≤ B, so
   fewer tower levels `n0 ≈ log_B(S)`) — reduce the **F4** cost of the PKM
   `m = 2` relation system (solving degree `D`, variables, columns, wall,
   relations) at fixed composed degree `S ≈ p^{1/2}` relative to the standard
   2-power chain (`B = 2`)?
2. On the same factor base (the tower's `V` lifted to the instance curve),
   what does **our rootfind decomposition oracle** (`rootfind-floor`, `m = 2`)
   do: charged group additions per target, hit rate over targets, and are its
   witnesses exact?

This is the follow-up of the smoother-auxiliary-curve-map thread
(`research/projective_chain_f4_20261128/RESULTS_EXTENSION.md`) and of the
best-auxiliary-curve study (PR #8620), and a replication of the `B` ladder
(`research/pkm_paper_faithful_20261124/B_LADDER.md`) on the roster instance.

## Setup (frozen)

- **Instance:** `prime_instance_for(20, 1)` = bench-20bit:
  `p = 1048291`, curve `y² = x³ + x + 11`, generator `(1, 123004)`,
  prime order `r = 1046999`, cofactor 1.
- **m = 2**, `xr = 777777` (target abscissa; changes only `S_3` coefficients).
- **Degree chains at fixed composed degree `S ≈ p^{1/2} ≈ 1024`**:

  | B | degrees | S | n0 |
  |---:|---|---:|---:|
  | 2 | 2,2,2,2,2,2,2,2,2,2 | 1024 | 10 |
  | 3 | 2,2,3,3,3,3,3 | 972 | 7 |
  | 5 | 2,2,2,5,5,5 | 1000 | 6 |
  | 7 | 3,7,7,7 | 1029 | 4 |
  | 11 | 3,3,11,11 | 1089 | 4 |
  | 13 | 7,11,13 | 1001 | 3 |

- **Auxiliary curve:** `pkm_smooth_tower::search_aux_exact(p, S, seed=1,
  max_curves=400_000)`; `isogeny_tower_on` builds the mixed-degree Vélu
  chain; `tower.verify()` is checked.
- **F4:** `pkm_smooth_tower::relation_system_polys` on the target curve
  `y² = x³ + x + 11`, `f4_fp::f4` with Grevlex, `degree_bound = 24`,
  `budget = 120 s`. Report `solving_degree_max`, `degree_reached`,
  `max_cols`, `max_rows`, `steps`, `inconsistent`, `timed_out`,
  `pairs_above_bound`, `zero_dim`, `basis_len`, wall.
- **Rootfind (`rootfind-floor`, m = 2):** factor base = the points of `V` on
  the instance curve (lift every `x ∈ V` with `rhs(x)` a square; both signs,
  one column per x). `RootfindFloorOracle::new(2, &inst)`; params
  `rootfind-floor:m=2`; targets `T_j = [k_j]G` for 16 deterministic scalars
  `k_j = 1 + ((j·104729 + 7) mod (r−1))`. Per target: charged `ops.adds`,
  `counters.lookups`, hit/miss, witness verified by group addition.

## Predictions (falsifiable)

- **P1 (F4 U-shape):** the F4 body size (solving degree / variable count) is
  U-shaped in `B` with an interior optimum (`B ∈ {7, 11}`), and the 2-power
  chain `B = 2` is the worst (times out at 120 s or has the largest body).
- **P2 (rootfind bound):** `rootfind-floor m=2` charges at most `2·|columns|`
  group additions per target (one per candidate of the sweep), every hit
  witness verifies exactly by group addition, and the hit rate over 16
  random targets is measured (no prediction: descriptive).
- **P3 (rootfind vs F4 cost):** charged group additions of the rootfind
  oracle (per target) are at least 10× smaller than the F4 solver's
  multiply-adds on the same base; if not, the comparison is reported as
  inconclusive.

## Verdicts / artifacts

- Row JSONL: `research/pkm_smooth_f4_rootfind_20261219/data/rows.jsonl`;
  reproduce with `run.sh`; report `REPORT.md`; session log entry.
- All numbers `[pcc:unverified]`; stage diagnostic of the solver and
  decomposition axes, no pipeline price, no exponent claim.
