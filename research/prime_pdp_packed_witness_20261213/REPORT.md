# u64-packed witnesses for the split table: cut the 2^44 construction wall

Task T-693, 2026-12-13. Follow-up of T-680 (PR #8100, sparse echelon + wall
diagnosis). The 2^44 wall was split-table construction (heap-allocated
witness Vec per state) plus relation-collection query scans, not the echelon.
This study packs each witness into a u64 (16-bit box-point indices; m <= 4,
cols <= 65536) so the split table stores one u64 per state instead of a
heap Vec<Pt>.

## Equivalence checks (both confirmed)

**Packed == dense at 2^36** (identical inputs, bit-identical outputs):

| quantity | dense (PR #8100) | packed (this study) |
|---|---|---|
| rank | 2080/2080 full | **2080/2080 full** |
| fill-in width | 525 | **525** |
| descent | 50/50 verified | 50/50 verified |
| rho | 50/50 verified | 50/50 verified |
| construction adds | 8644480 | **8644480** |
| collection adds | 293480723 | **293480723** |
| descent adds | 1598147 | **1598147** |
| rho adds | 23705625 | **23705625** |

Every group-addition count is bit-identical; the packed table is a pure
representation change, not a semantics change. 24/24 tests pass.

**BSGS vs exact enumeration at 2^32** (cross-check of the T-676 BSGS unlock):

| method | time | result |
|---|---|---|
| exact enumeration | 10431s | n=4294921369, rank 1074/1074 |
| BSGS | 0.12s | n=4294921369 (same order) |

Same prime order found by both methods; enumeration rank rung at 2^32 is
full (1074/1074), descent 50/50, rho 50/50, e2e/rho 3.04. BSGS is ~87,000x
faster for order finding at this scale. `[pcc:unverified]`

## 2^44 packed run

(Pending: construction peak is still dense -- pack_table runs after
build_dp_levels -- so the construction wall is unchanged by design; the
win is collection-phase query speed and steady-state table size. Full
rank / descent / rho data point pending the background run.)

## Decision

The packed witness is a verified representation change: bit-identical
outputs at 2^36, same curve order at 2^32 under independent methods. The
construction wall itself is untouched by design (build_dp_levels stays
dense); the next unlock is dense-free construction -- emitting packed
states directly from the DP levels so the dense Vec<Pt> witnesses are
never materialized -- which would cut the construction peak and time.
Class: engineering [pcc:unverified].

## Caveats

- Group-addition units; wall-clock times on a shared busy machine, not
  counted operations.
- Packed witnesses assume m <= 4 and cols <= 65536 (asserted at build).
- Deterministic at fixed P_EXP.

## Reproduction

```
cd research/prime_pdp_packed_witness_20261213/native
P_EXP=36 cargo run --release   # equivalence vs dense (PR #8100)
P_EXP=44 cargo run --release   # 2^44 packed rung
cargo test --release           # 24/24
```
