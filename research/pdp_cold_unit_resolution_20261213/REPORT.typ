#set page(paper: "a4", margin: 2cm)
#set text(size: 10pt)
#set heading(numbering: "1.")
#align(center)[#text(size: 15pt, weight: "bold")[Resolving the PDP cold-mechanism winner across units] \
#text(size: 9pt)[`research/pdp_cold_unit_resolution_20261213` · 2026-12-13 · every number `[pcc:unverified]` · no speed or breakthrough claim]]

= The defect
#block(fill: luma(240), inset: 6pt, radius: 3pt)[*Correction, 2026-12-16* (heartbeat, workspace PR \#821; `PROTOCOL_AMENDMENTS.md` A6, `records/GAPS.md` G3). This section first read PR \#7923 at its *rev1* receipt, superseded by commit `7d86572213` ("BTreeMap `r_seen` in `lazy_both_query`") 51 minutes before this study's own protocol freeze. D1 is withdrawn as a description of the merged code; it describes only this study's `both_lazy_scan` arm, whose committed numbers are rev1's.]

PR #7923 reports its density-1 cold winner as unresolved across units: both-lazy bounded wins in group additions and group-law calls, full split wins in point comparisons. At its current *rev2* receipt that gap is full's 3 against both-lazy's 13,769 / 32,713 / 58,719 per median query -- 4,590x / 10,904x / 19,573x -- not the 7.8 million to 142 million of rev1. Two separable causes sat behind the rev1 reading.

*D1, implementation -- withdrawn 2026-12-16.* As written: "`lazy_both_query` phase 1 holds `r_seen` in a `Vec` and finds a complement by scanning it, charging one comparison per element: 23 to 427 million per median query." At the merged code that phase-1 probe is a `BTreeMap` lookup charged as a table lookup, with no point comparison on the path.

*D2, accounting.* Every rival arm looks membership up in a `BTreeMap` or `BTreeSet`, which charges nothing: `self.left.get(&comp)` in `SplitTable::query`, `left.get(&c)` in `lazy_right_query`, `in_box.contains(&d)` in `ondemand_211_query`. The receipt shows full split at exactly 3 comparisons per median query at every rung while its left table grows from 60,936 to 227,528 states. A membership cost that does not move with the table is unpriced, not cheap.

= Instrument
`ChargedSet`: open addressing, power-of-two capacity, linear probing, deterministic hash, first-wins insertion, growth at load factor 1/2. One comparison charged per occupied slot actually inspected, on probe, on insert and on every reinsertion during growth. Four charged arms are the merged mechanisms with their membership structure swapped and nothing else changed. The baseline arms are the merged crate's own functions through a path dependency, never a copy. 6/6 tests, 0 clippy warnings.

= Controls and provenance
P1 witness identity (on full witness encodings, not digests), P2 arithmetic invariance, cross-arm parity, strict witness verification and the A/A control hold at every cell. Against PR #7923's current rev2 receipt the provenance control reports `provenance_ok: false` on 10/10 cells (repinned 2026-12-16), with the single problem `median_query_pc differs from the predecessor` and `reproduces_revision: rev1 (superseded)`: the mismatch is confined to the `both_lazy_scan` arm's comparisons, while every merged arm's additions, group-law calls and per-target witness hashes reproduce rev2 exactly; the 2^24 curve rediscovers as $a = 3$, $b = 7$ with order 16,773,749, and its multiplier-2 cell reproduces density 0.54. The provenance predicate names every way it can fail (missing predecessor cell, empty or short panel, mismatched input hash, wrong arm count) and is pinned by `figures/test_provenance.py` against the malformed fixtures an owner review showed the first version silently accepted.

= Amendments
`PROTOCOL.md` is left as frozen and `PROTOCOL_AMENDMENTS.md` records what went beyond it. Two of the eight arms were added after the freeze, when the merged source showed the same unpriced lookup in `lazy_right_query` and `ondemand_211_query`; they are amendments, not preregistered arms, and the headline compares two preregistered ones. The seven cells give 350 target rows but 200 distinct (field, input hash) identifiers, because the A/A control repeats the primary cells and the multiplier-2 cell shares a stream: this is the predecessor's targets replayed, not an independent sample. `total_arm_*` is construction plus the median single query, not a complete discrete-log ledger. At $p = 67108879$ the deterministic discovery returns $a = 0$, so that rung's curve has $j = 0$ and its readings do not generalise to ordinary non-special curves; the 2^24 and 2^28 rungs are generic-$j$.

= Results
#table(columns: (auto, 1fr), stroke: 0.4pt, inset: 4pt,
[*P3* scan vs structure], [holds against this study's own pre-fix `both_lazy_scan` arm: comparisons per median query fall 918x at 2^24, 2,119x at 2^26, 3,959x at 2^28, 1,539x at the multiplier-2 cell. Against the merged code (rev2) the same quantity *rises*: 1.84x, 1.91x, 1.84x and 2.00x (`p3_vs_merged_holds: false`, 2026-12-16).],
[*P4* membership priced], [holds: per median query at 2^24, full split 3 → 695, right-lazy 1,059 → 2,387, on-demand 1,059 → 341,163.],
[*P5* units agree], [fails: additions and group-law calls name `both_lazy_charged`, comparisons name `full_split_charged`.],
)

#figure(image("figures/disagreement.svg", width: 85%), caption: [The cross-unit disagreement before and after pricing every arm's membership the same way. Log scale.])

#figure(image("figures/per_arm.svg", width: 100%), caption: [Point comparisons per median query, membership unpriced (red) against membership counted (blue). Every arm rises once its membership is charged: the three map arms off an unpriced zero, and both-lazy -- here the merged rev2 reading, not the pre-fix scan -- by about 1.84x to 1.91x.])

= Decision
P1 and P2 hold and P5 fails, so the winner stays *unresolved across units* at these cells, with the disagreement attributed. It is no longer the scan or the unpriced lookups, both now gone, but the difference between an arm that amortises construction and one that does not. The size of the claim changes: the predecessor's cross-unit inversion -- 4,590x to 19,573x at rev2, 7.8 million to 142 million at the superseded rev1 -- does not survive commensurate charging, and what survives is 1.79x at 2^24, 2.50x at 2^26 and 2.43x at 2^28, with 4.6x at density 0.54 -- flat across the top two rungs rather than growing with the field. PR #7923's comparison-unit readings should be read as superseded by this receipt; its addition and group-law readings are unaffected and reproduce its rev2 receipt exactly, while `both_lazy_scan`'s comparisons carry rev1's numbers (gap G3), which moves no residual because no winner at any cell is that arm. Any future arm in this lane that uses a map for membership must price it, or report no comparison-unit number at all. Class: accounting correction plus one implementation fix on existing mechanisms; no new mechanism, no exponent, no claim against rho.
