# Named gaps

The pinned goal's rule: a rung without a measurement is a gap, and the gap
names the exact resource that broke. Status at the time of writing; see the
commit history for the final state.

## G1. The 2^28 rung (p = 268435459, multiplier 4) — CLOSED 2026-12-13

**Measured**: yes, all three passes. **Resource it was waiting on**: curve
discovery, not the measurement, as recorded below before it completed.

The enumeration returned a = 3, b = 5 with order 268,420,639 after 2,457.6 s,
against the 40 minutes this entry projected from the 2^24 and 2^26 timings. Its
j-invariant is 111,076,980, neither 0 nor 1728, so unlike the 2^26 rung this one
is a generic-j curve. The three passes then took 80 s, 76 s and 76 s. The curve
is cached in `records/curves.csv`, so a replay of this rung costs the
measurement alone.

The original entry is kept below, as written before the rung was reached.

### As recorded while the gap was open

`prime_order_curve` finds the lane's deterministic fixture by trying (a, b) in
a fixed order and counting each candidate curve's points by exact O(p)
enumeration. Measured here: 146 s at p = 16777259 (2^24), which reached
a = 3, b = 7 after about thirty candidates, i.e. roughly 4.7 s per candidate at
16.7M points; 46 s at p = 67108879 (2^26), which reached a = 0, b = 3 early.
At 268M points a candidate costs about 75 s, so a fixture at a similar depth in
the (a, b) order costs on the order of 40 minutes of dedicated CPU in this
4-vCPU container, shared with the measurement runs.

The measurement itself is cheap by comparison: the 2^26 cell, whose scan arm
performs 132M comparisons per median query over 50 targets, completes in 31 s.

**Consequence for the result**: none of the study's conclusions depends on this
rung. P1 to P4 hold identically at every measured cell, and the residual
cross-unit disagreement is measured at three cells (1.79x and 2.50x at density
1, 4.62x at density 0.54). The 2^28 rung would extend the trend, not test it.

**How to close it**: run `pdp-cold-unit-resolution discover 268435459` once and
append its `(p, a, b, order)` to `records/curves.csv`; every later run reads the
cache and skips the enumeration entirely.

**Outcome**: closed as described, and the rung behaved as the entry predicted:
every control held, the merged arms reproduced the predecessor's published cell
exactly, and the residual disagreement came out at 2.43x, between the 2^26
value and no higher.

## G2. The DP comparison at the skipped rungs

Inherited from PR #7923 and untouched here. Its report records below-DP as
confirmed only at the one measured DP cell and unknown at the skipped rungs.
This study changes nothing about that question.

## G3. The baseline arms carry the predecessor's superseded rev1 numbers — OPEN (2026-12-16)

**Measured**: no. **Resource it is waiting on**: a re-run of the seven passes
against the merged crate, which this heartbeat container cannot land (the
repository's resume-checkpoint and benchmark-record hooks require an S3 push,
and the AWS credentials in these sessions are rejected — see the trunk's
`docs/ACTIVE.md` "Blocked / questions", 2026-12-03).

What is established here, from the committed receipts alone and with no
instrument re-run:

- With `figures/analyze.py` pinned to the predecessor's current revision
  (`raw-result-rev2.json`, "T-611 Item A: BTreeMap `r_seen` in
  `lazy_both_query`"), the provenance predicate reports `provenance_ok: false`
  on **10/10** cells, each with the single problem
  `median_query_pc differs from the predecessor` and
  `reproduces_revision: rev1 (superseded)`.
- The mismatch is confined to **one arm and one unit**: `both_lazy_scan`'s
  point comparisons. `median_query_adds` and `median_query_glc` match rev2
  exactly on every merged arm of every cell, and so do the other three arms'
  comparisons.
- The study's `both_lazy_scan` medians are rev1's to the digit (23,324,366 /
  132,216,433 / 427,379,384 at mult 4, 77,985,067 at the DP cell), so the
  binary was built against a pre-fix state of the path dependency. The fix
  `7d86572213` is dated 2026-12-13 01:50 UTC and this study's protocol freeze
  `07eac45b7c` 02:41 UTC, 51 minutes later.

Why it does not move the study's own numbers: the charged arms are this
study's, not the predecessor's, and neither winner at any cell is
`both_lazy_scan`, so every residual in the Results section (1.79x / 2.50x /
2.43x primary, 1.51x / 2.53x / 2.32x replicate, 4.62x DP) is unchanged. What it
does move is prediction P3, whose fall of 918x-3,959x is against the pre-fix
scan; against the merged code the same quantity **rises** 1.84x-2.00x
(`p3_vs_merged` in `records/SUMMARY.{json,md}`, `p3_vs_merged_holds: false`).

**What closes it**: re-run `run` for the ten passes against the merged crate on
a host where the resume-checkpoint push succeeds, regenerate
`records/SUMMARY.*` and `SHA256SUMS`, and confirm `provenance_ok: true` against
`raw-result-rev2.json`. Until then the `both_lazy_scan` column is the only part
of these receipts that is not attributable to the merged code.
