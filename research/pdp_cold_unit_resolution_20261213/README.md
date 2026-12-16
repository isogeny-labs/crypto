# Resolving the PDP cold-mechanism winner across units

Pinned goal (PDP cold-mechanism scaling), 2026-12-13, PR #8038. Closes the gap
`research/prime_pdp_cold_scaling_bigger_20261212/` (PR #7923) left open.

That study reports its cold winner as unresolved across units because its rival
arms look membership up in a `BTreeMap` that charges nothing, while the
both-lazy arm's membership test is charged in full. This study prices
membership the same way for every arm and re-measures.

**Correction, 2026-12-16** (heartbeat, workspace PR #821; see
`PROTOCOL_AMENDMENTS.md` A6 and `records/GAPS.md` G3): this study was pinned to
the predecessor's superseded **rev1** receipt, in which the both-lazy
membership test is a linear scan. That scan was fixed to a `BTreeMap` upstream
in commit `7d86572213`, 51 minutes before this study's protocol freeze, and the
predecessor's current **rev2** receipt reports the fixed code. The provenance
control, the figures and the report now read rev2; defect "D1" is withdrawn as
a description of the merged code.

Result, `[pcc:unverified]`: with every arm's membership counted, the
predecessor's cross-unit inversion — 4,590x to 19,573x at its current rev2
receipt (7.8 million to 142 million at the rev1 this study first quoted) —
falls to about 1.5 to 2.5 times at density 1. The units still disagree, so the winner stays reported
as unresolved, but the disagreement is now a real difference between amortising
and not amortising construction, not an artifact. Group addition and group-law
readings are unchanged and reproduce PR #7923's rev2 receipt exactly. The one
field that does not is `both_lazy_scan`'s point comparisons, which carry rev1's
numbers because the committed binary was built against a pre-fix state of the
path dependency; that is gap G3, and it moves no residual, since no winner at
any cell is `both_lazy_scan`.

- `PROTOCOL.md` frozen before any measurement code; `REPORT.md` the findings and
  decision; `records/SUMMARY.md` the per-cell tables.
- `native/` Rust instrument. The baseline arms are the merged crate's own
  functions through a path dependency, never a copy; the charged arms differ
  from them in the membership structure and nothing else, which the equivalence
  tests and the per-target identity and invariance controls check.
- `records/` receipts, `SHA256SUMS`, the curve cache and `GAPS.md`.
- `figures/`, `REPORT.pdf`.

No new mechanism, no speed claim, no leaderboard change.
