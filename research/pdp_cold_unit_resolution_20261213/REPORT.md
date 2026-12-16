# Resolving the PDP cold-mechanism winner across units

**Date**: 2026-12-13. **Pinned goal**: extend the PDP cold-mechanism scaling to
bigger prime fields. **Predecessor**: `research/prime_pdp_cold_scaling_bigger_20261212/`
(PR #7923), whose report names this as its next step. **Protocol**:
`PROTOCOL.md`, frozen before any measurement code existed. Every number here is
`[pcc:unverified]`. No speed, leaderboard or breakthrough claim.

## What was wrong, and what this measures

> **Correction, 2026-12-16** (heartbeat tick, workspace PR #821; trunk-side
> review PR #782 and correction PR #793). This section as first written read PR
> #7923 at its **rev1** receipt, which the predecessor had already superseded:
> commit `7d86572213` ("T-611 Item A — BTreeMap `r_seen` in `lazy_both_query`")
> landed 2026-12-13 **01:50 UTC**, 51 minutes before this study's own protocol
> freeze `07eac45b7c` (02:41 UTC), and the predecessor's **rev2** receipt
> reports the fixed code. D1 below therefore does **not** describe the merged
> code; the paragraph is kept, marked, because this study's `both_lazy_scan`
> baseline arm did measure the pre-fix scan (its committed medians are rev1's
> 23,324,366 / 132,216,433 / 427,379,384 to the digit, so the binary was built
> against a pre-fix state of the path dependency). What that costs the study is
> recorded in `records/GAPS.md` G3 and below.

PR #7923 reports its density-1 cold winner as unresolved across units: both-lazy
bounded wins in group additions and group-law calls, while full split wins in
point comparisons. At its current **rev2** receipt that comparison-unit gap is
full's 3 against both-lazy's 13,769 / 32,713 / 58,719 per median query —
**4,590x / 10,904x / 19,573x** at 2^24 / 2^26 / 2^28, and 8,456x at the
multiplier-2 cell — not the 7.8 million to 142 million times of rev1, which this
report originally quoted. Reading the code gives two separable causes.

**D1, implementation — WITHDRAWN as a description of the merged code
(2026-12-16).** As first written: "`lazy_both_query` phase 1 keeps `r_seen` in a
`Vec` and finds a complement by scanning it element by element, charging one
point comparison per element: 23 million to 427 million per median query. Phase
2 of the same function already uses an ordered map." At the merged code
`lazy_both_query` declares `let mut r_seen: BTreeMap<Pt, Vec<usize>>` and its
phase-1 probe is `st.table_lookups += 1; if let Some(rw_idx) = r_seen.get(&comp)`
— a charged table lookup with no `cmp_point` on that path. D1 names a defect
that was already fixed upstream; it describes only what this study's own
`both_lazy_scan` arm measured.

**D2, accounting.** Every rival arm looks membership up in a `BTreeMap` or
`BTreeSet`, and those lookups charge **nothing**: `SplitTable::query` calls
`self.left.get(&comp)` and bumps only `table_lookups`, `lazy_right_query` calls
`left.get(&c)`, `ondemand_211_query` calls `in_box.contains(&d)`. The receipt
shows full split at exactly 3 point comparisons per median query at every rung
while its left table grows from 60,936 to 227,528 states. A membership cost that
does not move with the table is unpriced work, not cheap work.

So the rev1 inversion set one arm's membership, priced in full and held in the
worst possible structure, against three arms' membership priced at zero. D2
alone — three arms' membership priced at zero against one arm's priced
`BTreeMap` probe — is enough to produce rev2's remaining 4,590x to 19,573x.
This study prices membership the same way for every arm and reports what
survives.

## Instrument

`native/` (Rust, one dependency: the predecessor crate, by path). `ChargedSet`
is an open-addressing table (power-of-two capacity, linear probing,
deterministic SplitMix64 hash, growth at load factor 1/2, first-wins insertion)
that charges one point comparison per occupied slot it actually inspects, on
probe, on insert, and on every reinsertion during growth. Nothing is modelled or
derived.

Four charged arms (`split_query_charged`, `lazy_right_query_charged`,
`ondemand_211_query_charged`, `lazy_both_query_charged`) are the merged
mechanisms with their membership structure swapped for `ChargedSet` and nothing
else changed. **The baseline arms are not reimplemented**: they are the merged
crate's own functions, reached through a path dependency, so nothing about the
published behaviour can drift under this study's hands.

`cargo test --release`: 6/6, including four equivalence tests that each charged
arm returns its twin's witness and arithmetic on a toy cell. `cargo clippy
--release`: 0 warnings.

## What the charged arms do and do not change

The charged arms differ from their merged twins in exactly two ways, both
recorded here so a reviewer need not diff the sources to find them.

1. The membership structure: a `Vec` scanned linearly, or a `BTreeMap` /
   `BTreeSet` lookup, becomes a `ChargedSet` probe. First-wins insertion
   reproduces the scan's choice of match, because the scan returned the
   earliest-inserted one.
2. `r_seen` stores resolved witness points rather than box indices, which
   changes memory but neither arithmetic nor comparisons.

Everything else, including traversal order, every group operation, every rule
chain and every early exit, is the merged function's, transcribed statement for
statement. That the transcription is faithful is not asserted: it is measured.
Witness identity and arithmetic invariance are checked per target at every cell,
and a divergence in either would void the comparison under the frozen rule.

The structure behaves as an open-addressing table at load factor at most one
half should: building the 30,468-state left table at 2^24 costs 13,509
comparisons, about 0.44 per insertion.

## Provenance

Every merged arm reproduces PR #7923's published cells exactly: the median
group additions, group-law calls and point comparisons, and the witness hash of
every target. The 2^24 curve rediscovers as a = 3, b = 7 with order 16,773,749,
the predecessor's recorded prime order; its multiplier-2 cell reproduces density
0.54. `records/SUMMARY.md` carries the comparison row by row.

## Amendments, and what the panels are

`PROTOCOL.md` is left as frozen; `PROTOCOL_AMENDMENTS.md` records everything
done beyond it. Two of the eight arms, `right_lazy_charged` and
`on_demand_charged`, were added after the freeze, when reading the merged
source showed the same unpriced lookup in `lazy_right_query` and
`ondemand_211_query` that the frozen arm list priced only on the full-split
side. They are amendments, not preregistered arms, and the P4 rows resting on
them are read that way. The study's headline compares `both_lazy_charged` with
`full_split_charged`, both preregistered.

The seven cells give 350 target rows but **not 350 independent targets**: the
A/A control repeats the primary cells by construction and the multiplier-2 cell
shares the multiplier-4 stream at the same prime, leaving 200 distinct (field,
input hash) identifiers. The seeds are the predecessor's own, so these are its
targets replayed, not an independent sample, and nothing here treats the rows
as independent draws.

`total_arm_*` in the receipts is construction plus the **median single query**,
not the sum of the 50 queries and not a complete discrete-log ledger. It is a
cold single-target figure for these mechanisms, nothing wider.

## Results

Controls first. P1 witness identity, P2 arithmetic invariance, cross-arm parity,
strict witness verification on every arm, and the A/A control all hold at every
measured cell. The charged arms are therefore the same mechanisms, differing
only in what their membership costs.

| prediction | outcome |
|---|---|
| **P3**, the scan against the structure | holds **against this study's own `both_lazy_scan` arm**, which is the pre-fix scan: point comparisons per median query fall 918x at 2^24 (23,324,366 to 25,399), 2,119x at 2^26 (132,216,433 to 62,408), 3,959x at 2^28 (427,379,384 to 107,946) and 1,539x at the multiplier-2 cell (77,985,067 to 50,663). **Against the merged code (predecessor rev2) the same quantity rises, not falls**: 13,769 to 25,399 (1.84x) at 2^24, 32,713 to 62,408 (1.91x) at 2^26, 58,719 to 107,946 (1.84x) at 2^28 and 25,367 to 50,663 (2.00x) at the multiplier-2 cell. `records/SUMMARY.md` carries both tables and `p3_vs_merged_holds: false` (correction 2026-12-16). |
| **P4**, membership priced | holds. Per median query at 2^24: full split 3 to 695, right-lazy 1,059 to 2,387, on-demand 1,059 to 341,163. The on-demand arm's inner `in_box` test was the largest single piece of unpriced work in the lane. |
| **P5**, the units agree | **fails**. Group additions and group-law calls name `both_lazy_charged`; point comparisons name `full_split_charged`. |

The disagreement that remains is small. Charging every arm the same way, the
adds-unit winner costs **1.79x** the comparison-unit winner in comparisons at
2^24 (25,399 against 14,204), **2.50x** at 2^26 (62,408 against 24,968) and
**2.43x** at 2^28 (107,946 against 44,370); on the replicate panel, 1.51x,
2.53x and 2.32x; at the multiplier-2 cell, 4.62x. Against the predecessor's
**current rev2** readings of 4,590x, 10,904x and 19,573x at the same three
rungs, commensurate charging removes about 99.96% / 99.98% / 99.99% of the
cross-unit gap, leaving a residual factor of about two (**corrected
2026-12-16**: this paragraph originally measured the collapse against rev1's
7.8 million / 44 million / 142 million and read it as "about 99.999998% an
artifact of the two defects"; with D1 withdrawn, what the charged arms remove
is D2 alone, from the rev2 baseline). The residual rises from the first rung to
the second and then stops: it does not keep growing with the field.

Total cost per arm at the 2^24 primary cell, construction included (group
additions / point comparisons): `both_lazy_charged` 20,456 / 25,399,
`right_lazy_charged` 63,103 / 15,896, `full_split_charged` 122,531 / 14,204,
`on_demand_charged` 261,372 / 341,282. The shape is intelligible: both-lazy
builds no table and so pays nothing up front but probes more while it runs;
full split pays a large one-time construction, including 13,509 comparisons to
build the membership it previously got free, and then answers cheaply.

## Decision

Under the frozen rule, P1 and P2 hold and P5 fails, so **the winner stays
reported as unresolved across units at these cells**, and the disagreement is
attributed: it is not the scan and not the unpriced lookups, both of which are
now gone, but a genuine difference between an arm that amortises construction
and an arm that does not. What changes is the size of the claim. The predecessor's
cross-unit inversion — 4,590x to 19,573x at its current rev2 receipt, and 7.8
million to 142 million at the superseded rev1 this report first quoted — does
not survive commensurate charging; what survives is 1.79x at 2^24, 2.50x at
2^26 and 2.43x at 2^28, with 4.6x at density 0.54. That residual rises from the first rung to the second and
then stops: it is flat across the top two rungs, not growing with the field.

Two consequences for the lane, neither a speed claim:

1. PR #7923's comparison-unit readings, and the "winner unresolved" statement
   resting on them, should be read as superseded by this receipt. Its group
   addition and group-law readings are unaffected and are reproduced here
   exactly. **Corrected 2026-12-16:** "reproduced exactly" holds against the
   predecessor's **rev1** receipt. Against **rev2**, `figures/analyze.py`'s
   provenance predicate now reports `provenance_ok: false` on all ten cells
   with `reproduces_revision: rev1 (superseded)` — the baseline arms' group
   addition and group-law medians still match, but `both_lazy_scan`'s point
   comparisons are rev1's. Re-running the seven passes against the merged crate
   is the open item; see `records/GAPS.md` G3.
2. The point-comparison unit is only meaningful when every arm's membership is
   charged in it. Any future arm in this lane that uses a `BTreeMap`,
   `BTreeSet` or `HashMap` for membership must price it, or report no
   comparison-unit number at all.

Class: accounting correction plus one implementation fix, on existing
mechanisms. No new mechanism, no exponent, no claim against rho.

## Gaps

- The 2^28 rung of the predecessor's ladder is **measured**; gap G1 in
  `records/GAPS.md` is closed, with the resource that had held it up (2,457.6 s
  of curve discovery) recorded there against the projection made before it
  completed.
- The DP comparison at the skipped rungs remains PR #7923's open gap; it is
  untouched here.
- **Open, G3 (2026-12-16):** the `both_lazy_scan` baseline arm's point
  comparisons are the predecessor's superseded rev1 numbers, so with the
  provenance control repinned to rev2 the predicate reports
  `provenance_ok: false` on 10/10 cells. The mismatch is confined to that one
  arm and that one unit — additions and group-law calls match rev2 exactly on
  every merged arm — and no winner at any cell is `both_lazy_scan`, so the
  residuals are unchanged. Re-running the ten passes against the merged crate
  is blocked in the heartbeat sessions on the resume-checkpoint S3 push.
- One curve per rung, m = 4, 50 targets per cell, two seeds. The curves come
  from the lane's deterministic discovery, and at p = 67108879 it returns
  a = 0, b = 3, so **that rung's curve has j = 0** and is not a generic-j
  ordinary curve; its readings must not be generalised to ordinary non-special
  prime-field curves. The other two rungs are generic: a = 3, b = 7 with
  j = 8863588 at 2^24, and a = 3, b = 5 with j = 111076980 at 2^28. Neither field is the lane's M31 fixture, and nothing here speaks to
  the M31 complete-solver gate. Wall time is
  recorded in the receipts as a side note and is not a benchmark; no
  `bench.record` is created because no performance claim is made.

## Reproduction

```
cd research/pdp_cold_unit_resolution_20261213/native
cargo test --release            # 6/6
cargo build --release
./target/release/pdp-cold-unit-resolution run --primes 16777259 --mult 4 \
    --targets 50 --seed 0x20261212 --label primary --out ../records/cell_p16777259_m4_primary.json
python3 ../figures/analyze.py   # writes records/SUMMARY.{json,md}
```

Curve discovery is the expensive step (O(p) per candidate). `records/curves.csv`
caches the discovered (p, a, b, order) so a replay never repeats it; delete the
line to re-derive it from scratch.
