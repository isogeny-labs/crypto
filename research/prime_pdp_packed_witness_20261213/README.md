# u64-packed witnesses for the split table: cut the 2^44 construction wall

Task T-693, 2026-12-13. Follow-up of T-680 (PR #8100).

**Packed == dense, bit-identical at 2^36**: rank 2080/2080, fill-in 525,
descent/rho 50/50, and every group-addition count bit-identical (construction
8644480, collection 293480723, descent 1598147, rho 23705625). 24/24 tests.

**BSGS vs exact enumeration at 2^32**: BSGS finds n=4294921369 in 0.12s;
exact enumeration takes 10431s for the same order -- ~87,000x for order
finding. The enumeration rung at 2^32 is full (rank 1074/1074, descent/rho
50/50, e2e/rho 3.04).

**2^44**: construction peak is still dense by design (pack_table runs after
build_dp_levels), so the construction wall is unchanged; the win is
collection-phase query speed and steady-state table size. Full run pending.

Next unlock: dense-free construction -- emit packed states directly from the
DP levels so heap Vec<Pt> witnesses are never materialized.

- `REPORT.md` -- equivalence checks, wall diagnosis, decision.
- `native/` -- Rust crate; P_EXP-parameterized; 24/24 tests.
- `native/runs/` -- raw JSON artifacts.

All values group-addition units, `[pcc:unverified]`.
