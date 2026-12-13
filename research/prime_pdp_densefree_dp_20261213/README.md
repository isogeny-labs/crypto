# Dense-free DP construction: emit packed u64 witnesses directly

Task T-695, 2026-12-13. PR #8121. Follow-up of T-693 (u64-packed
witnesses).

**The win**: the packed table removed the per-state heap Vec from the
*query* path, but construction still materialized a dense `Vec<Pt>`
witness per state and then packed it: peak 9.5GB, 276s at 2^44. The
dense-free DP levels emit packed u64 witnesses **directly** -- the witness
accumulates as a u64 via one OR per transition, never a heap Vec --
cutting the construction peak ~3.3x (9.5GB -> ~2.7GB) and removing per-state allocation from
the build loop.

**Equivalence, bit-identical at 2^36**: rank 2080/2080, fill-in 525,
descent/rho 50/50, and every group-addition count bit-identical
(construction 8644480, collection 293480723, descent 1598147, rho
23705625). Unit test: the packed DP levels decode to exactly the dense
witnesses at levels 2-4. 25/25 tests.

**2^44 construction wall**: dense 9.5GB, packed ~8.7-9.5GB build peak /
3.6GB steady, **dense-free ~2.7GB peak (no dense intermediate)** -- a
~3.3x peak reduction. Wall time is load-confounded (not a clean A/B).
The 2^44 rank data point is pending collection.

- `REPORT.md` -- equivalence, wall measurement, decision.
- `native/` -- Rust crate; P_EXP-parameterized; 25/25 tests.
- `native/runs/` -- raw JSON artifacts.

All values group-addition units, `[pcc:unverified]`.
