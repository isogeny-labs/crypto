# Protocol amendments and deviations

`PROTOCOL.md` is left exactly as frozen (commit 07eac45b7c, before any
measurement code existed). Everything this study did that the frozen text does
not say is recorded here, dated, with its reason. None of these is a
prospective amendment: each was made after the freeze, and the arms they add
are therefore **amendments, not preregistered arms**.

## A1. Two further charged arms, added 2026-12-13 after the freeze

**Frozen text.** "Arms per cell: `full_split` (as merged), `full_split_charged`,
`right_lazy` (as merged), `on_demand` (as merged), `both_lazy_scan` (as
merged), `both_lazy_charged`." Six arms.

**Delivered.** Eight: `right_lazy_charged` and `on_demand_charged` were added.

**Why.** The frozen protocol names defect D2 as the `BTreeMap` membership of
"the rival arms", but its arm list prices membership only on the full-split
side. Reading the merged source after the freeze showed the same unpriced
lookup in two more places: `left.get(&c)` in `lazy_right_query` and
`in_box.contains(&d)` in `ondemand_211_query`. Pricing one rival and not the
others would have left the comparison unit incommensurate in exactly the way
the study exists to remove, so the two twins were added.

**Standing.** `right_lazy_charged` and `on_demand_charged` are amendments.
They carry the same controls as the preregistered arms (witness identity,
arithmetic invariance, parity, verification), and the P4 rows that rest on them
are flagged here rather than read as preregistered results. The study's
headline, the collapse of the cross-unit disagreement, does not depend on them:
it is a statement about `both_lazy_charged` against `full_split_charged`, both
of which are in the frozen list. What the two added arms change is that
`right_lazy_charged`, not an unpriced arm, is the runner-up in the comparison
unit.

## A2. Identity compares full witness encodings, 2026-12-12 owner review

The frozen text says the charged arm "must return a byte-identical witness".
The first implementation compared the FNV-1a digest of the witness. On the
owner's review the comparison was changed to the full point sequence and every
cell re-run; the receipts carry `"identity_compares": "full witness
encodings"`. The digest is still recorded, because the predecessor's receipt
stores only a digest and the provenance check must compare like with like.

## A3. Parity means agreement, not universal success

The frozen text calls for "parity (every arm returns a verified witness for the
same target)". At the multiplier-2 cell the density is 0.54, so some targets are
not decomposable over the box at all, and the first implementation read that as
a parity failure. Parity is checked as agreement between the arms: every arm
must agree that a target is decomposable, and agree when it is not. This is the
control the frozen text intended; the wording did not cover a density below 1.

## A4. The 2^28 rung was not reached

Recorded as gap G1 in `records/GAPS.md` with the resource measured.

## A5. What the panels are, and are not

Seven cells of 50 targets each give 350 target rows, which are **not 350
independent targets** (owner review 2026-12-12). The A/A control re-runs the
primary cells with the same seed, so its 100 rows repeat the primary rows by
construction, and the multiplier-2 cell draws from the same seeded stream as
the multiplier-4 cell at the same prime. The seven cells hold 200 distinct
(field, input hash) identifiers. The two seeds are the predecessor's own, so
the targets are its targets; this is replay, not an independent sample, and no
claim here rests on treating the rows as independent draws.

## A6. The predecessor receipt was repinned from rev1 to rev2, 2026-12-16

**What was frozen.** `PROTOCOL.md` names the provenance control — the merged
arms must reproduce the predecessor's published cell — without naming a receipt
file. The implementation pinned one: `figures/analyze.py:7` read
`prime_pdp_cold_scaling_bigger_20261212/native/runs/raw-result-rev1.json`.

**What was wrong.** rev1 had been superseded before this study's protocol
freeze. The predecessor's commit `7d86572213` ("T-611 Item A — BTreeMap
`r_seen` in `lazy_both_query`") is dated 2026-12-13 01:50 UTC; the freeze
`07eac45b7c` is 02:41 UTC, 51 minutes later; and the predecessor's own
`raw-result-rev2.json` reports the fixed code. Pinning rev1 is why the
provenance predicate reported "reproduces the predecessor: True" although the
study's `both_lazy_scan` arm carries pre-fix numbers. The study's prose never
mentioned either revision.

**Delivered (2026-12-16, heartbeat tick, workspace PR #821).** `analyze.py`
judges provenance against `raw-result-rev2.json` (`PRED_REVISION = 'rev2'`) and
keeps rev1 only to name which revision the committed arms do reproduce, as
`reproduces_revision`. `records/SUMMARY.{json,md}` were regenerated from the
committed cells with no instrument re-run; `provenance_ok` flips to **false**
on 10/10 cells, each with the one problem `median_query_pc differs from the
predecessor` and `reproduces_revision: rev1 (superseded)`. A second table,
`p3_vs_merged`, reports prediction P3's quantity against the merged code, where
it rises 1.84x-2.00x instead of falling 918x-3,959x (`p3_vs_merged_holds:
false`).

**Standing.** A correction to the provenance control, not a new measurement and
not a change to any frozen predicate: P3, P4 and P5 keep their frozen
definitions and their outcomes, and every residual in the Results section is
unchanged, because no winner at any cell is `both_lazy_scan`. The remaining
step — re-running the ten passes against the merged crate — is open as gap G3
in `records/GAPS.md` and is blocked in these sessions on the resume-checkpoint
S3 push. `figures/test_provenance.py` passes unchanged (13/13 cases).
