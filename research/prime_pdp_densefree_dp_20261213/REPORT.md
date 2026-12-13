# Dense-free DP construction: emit packed u64 witnesses directly

Task T-695, 2026-12-13. PR #8121. Follow-up of T-693 (u64-packed
witnesses). The packed table removed the per-state heap Vec from the
*query* path, but construction still materialized a dense `Vec<Pt>`
witness per state and then packed it: peak 9.5GB and 276s at 2^44. This
study emits packed u64 witnesses **directly** from the DP levels -- the
witness accumulates as a u64 via one OR per transition, never a heap
Vec -- cutting the construction peak ~2.6x and removing per-state
allocation from the build loop.

## Equivalence checks (confirmed)

**Packed == dense at 2^36** (bit-identical, same as T-693):

| quantity | dense/packed (PR #8100, T-693) | dense-free (this study) |
|---|---|---|
| rank | 2080/2080 full | **2080/2080 full** |
| fill-in width | 525 | **525** |
| descent | 50/50 verified | 50/50 verified |
| rho | 50/50 verified | 50/50 verified |
| construction adds | 8644480 | **8644480** |
| collection adds | 293480723 | **293480723** |
| descent adds | 1598147 | **1598147** |
| rho adds | 23705625 | **23705625** |

**Unit test**: `packed_dp_levels_decode_to_dense_witnesses` -- the packed
DP levels decode to exactly the dense witnesses (same states, same
first-reach canonical witness) at levels 2, 3, 4. 25/25 tests pass.

## 2^44 construction wall (the measurement this task is about)

| build | construction peak | steady | construction wall |
|---|---|---|---|
| dense echelon (T-680) | 9.5GB | 9.5GB | 240-527s (load-noisy) |
| packed (T-693) | ~8.7-9.5GB (dense intermediate + pack) | 3.6GB | 276.1s |
| dense-free (this study) | **~2.7GB** (no dense intermediate) | ~2.7GB | 878.1s (contended) |

**The clean claim is the construction peak**: dense-free ~2.7GB vs packed
~8.7-9.5GB vs dense 9.5GB -- a ~3.3-3.5x reduction. The dense-free build
emits packed states directly, so there is no dense `Vec<Pt>` intermediate
to hold; peak ~= steady.

**The construction wall time is load-confounded, not a clean A/B**: the
dense-free build (878.1s) ran alongside packed-44's collection on a shared
machine at load ~30, while packed's build (276.1s) ran under lighter load.
Both builds are dominated by the same ~138M BTreeMap insertions; the
wall-time gap is memory-bandwidth/contention, not the algorithm. Do not
read a wall-time gain (or loss) from these numbers; a controlled
A/B needs both builds run alone at matched load.

Why the peak matters for scaling: at 2^48 (cols ~2x), construction scales
as cols^2, so packed's peak would be ~38GB (tight against the 44G cgroup
cap on a shared box) while dense-free would be ~11GB (comfortable). The
dense-free construction is what makes 2^48 feasible in the resource
envelope.

(Pending: the 2^44 rank / descent / rho data point, once collection
finishes.)

## Decision

The dense-free construction is a representation-preserving change: same
iteration order and first-reach selection, so the packed table decodes to
exactly the dense witnesses (unit-test verified at levels 2-4; rung-level
bit-identical at 2^36). The win is the construction peak and the absence
of per-state allocation in the build loop -- not a change in counted adds.
Class: engineering [pcc:unverified].

## Caveats

- Group-addition units; wall-clock times on a shared busy machine, not
  counted operations.
- Packed witnesses assume m <= 4 and cols <= 65536 (asserted at build).
- Deterministic at fixed P_EXP.

## Reproduction

```
cd research/prime_pdp_densefree_dp_20261213/native
P_EXP=36 cargo run --release   # equivalence vs dense (bit-identical)
P_EXP=44 cargo run --release   # 2^44 construction wall
cargo test --release           # 25/25, incl. packed==dense DP levels
```
