# Native prime-field PDP certification: this chain certifies the p = 4093 fixture at its census boundary

**Class.** A certification result on the prime-field point decomposition problem (PDP), measured
with a chain that runs inside this repository. No operation count moves, no leaderboard row changes
and no distance to Pollard rho changes: enumeration remains the charged oracle for PDP at every size
the lane has priced. What changes is what can be proof-checked, and at what cost. The protocol
([PROTOCOL.md](PROTOCOL.md)) was frozen before any cell data, at commit `2df1e05311`; the instrument
was frozen at `e001a71053` ([FREEZE.md](FREEZE.md)). Every number below is `[pcc:unverified]`.

## Question

Item C of the pinned closure program asks to push prime-field PDP UNSAT certification above the
bit-blast wall. The lane's frontier, recorded in
[the lane's accounting note](../notes/index-calculus/RESEARCH_PRIME_FIELD_PDP_SAT_SMT_CERTIFICATION.md),
stood at: p = 1021 certified up to the factor-base width B = 40 within a 900 s cap, and p = 4093
certified at B = 20 only, taking about 63 minutes and a 1.25 GB proof at a 10800 s cap.

## Answer

**A native encoder built in this repository certifies the p = 4093 cell the lane certified in about
10 seconds against its recorded 63 minutes, and certifies both cells at the fixture's census
boundary, B = 57, nearly three times the width reached at this prime before. Those two cells are
every non-vacuous UNSAT cell at the boundary; non-decomposable targets at smaller widths, 3,273 of
them at B = 20, were not attempted. Why the earlier chain was slow is not isolated here: the
encoder, the solver version and the formulation all differ, so this compares chains, not solvers
[pcc:unverified].**

| cell | clauses | solve | proof | check | chain |
|---|--:|--:|--:|--:|--:|
| p = 4093, B = 20, the lane's certified cell | 53,730 | 5.4 s | 25 MB | 4.5 s | about 10 s |
| the same cell, the lane's own record | 145,908 | 3,195 s | 1.25 GB | 579 s | about 63 min |
| p = 4093, B = 57, boundary cell (2775, 1337) | 75,654 | 36 s | 144 MB | 29 s | 65 s |
| p = 4093, B = 57, boundary cell (2775, 2756) | 75,654 | 40 s | 159 MB | 31 s | 71 s |
| p = 4093, B = 55, the same targets one grid step below | 74,610 | 43 s / 34 s | 169 / 141 MB | 37 s / 26 s | 80 s / 60 s |

Every proof above carries the checker's `s VERIFIED` line [pcc:unverified]. The independent
validation reproduced the B = 20 and B = 55 proofs byte-for-byte and reached B = 57 on its own;
its standing is `pass_with_errata` ([validator-report.md](validator-report.md),
[ERRATA.md](ERRATA.md)).

![the boundary, the levers and the chain](pdp_native_cert.svg)

Left: the exact census, with the boundary at B = 55 and vacuity from B = 60. Middle: the clause count
under the four encodings, against the bound P3 demanded. Right: solve and proof-check time per
certified cell, against the lane's record for the same B = 20 cell, on a log scale.

## The census boundary at p = 4093, measured here for the first time

The lane measured this boundary at p = 1021 and found it at B = 40, and recorded the intermediate
widths there as an unrun extrapolation. At p = 4093 it was not measured at all: the note records
only that B = 60 has density about 1.0 and that UNSAT cells live at sparser bases. The exact 3-sum
census over the fixture gives the whole curve:

| B | factor base | distinct x | census sums | non-decomposable of 4,123 |
|--:|--:|--:|--:|--:|
| 10 | 10 | 5 | 80 | 4,043 |
| 15 | 14 | 7 | 280 | 3,843 |
| 20 | 20 | 10 | 850 | 3,273 |
| 25 | 24 | 12 | 1,428 | 2,695 |
| 30 | 30 | 15 | 2,466 | 1,657 |
| 35 | 32 | 16 | 2,754 | 1,369 |
| 40 | 38 | 19 | 3,452 | 671 |
| 45 | 46 | 23 | 4,007 | 116 |
| 50 | 54 | 27 | 4,111 | 12 |
| 55 | 60 | 30 | 4,121 | 2 |
| **57** | **62** | **31** | **4,121** | **2** |
| 58 | 64 | 32 | 4,123 | 0 |
| 60 | 66 | 33 | 4,123 | 0 |

The count is monotone in B and reaches zero at B = 58, so **B = 57 is this fixture's boundary**: the
largest width at which the UNSAT question is not vacuous [pcc:unverified]. Its two cells are the two
targets above. The first sweep used a step of 5 and so read the boundary off as B = 55; independent
validation caught that, and the step-1 resweep in `cells/boundary_p4093_refined.json` gives the row
for every width from 50 to 62 (ERRATA.md, E2).

## Why the numbers differ so much, and what was checked before believing them

A 380-fold drop in a published chain is the kind of result that usually means a faulty encoder, so the
soundness checks came first and are the reason to trust the rest [pcc:unverified].

1. **Exhaustive circuit value gates.** Each field operation is evaluated on every one of the 3,721
   input pairs at p = 61, by unit propagation alone, for both multipliers and both reducers: twelve
   cells, no wrong value, no conflict, nothing unsettled.
2. **Agreement with an exhaustive census.** At p = 4093, B = 20 the solver's verdict matches the
   exact 3-sum census on all 12 sampled targets, 6 decomposable and 6 not, and independent
   validation extended this to 65 cells at two widths with no disagreement [pcc:unverified]. At
   p = 61, B = 12 the agreement is 6 of 6. **But the encoder is not sound in general**: its addition
   chain asserts that the two summands' x differ, which the strict ordering guarantees only for the
   first step, so a target whose own x coincides with a factor-base x can be wrongly refuted. That
   set is empty on this fixture for every B from 1 to 70, so no cell here is affected, and the
   failure is exhibited at p = 61 instead (ERRATA.md, E3).
3. **Witnesses re-checked outside the solver.** A model's three points are read back from the
   literal map and re-checked with exact arithmetic: on the curve, in the factor base, strictly
   increasing in x, and summing to the target. Example at target (2, 1758): the points (4, 1603),
   (9, 3330), (19, 2148). The recorded run checked one witness; independent validation re-checked
   36 of 36 with its own group law [pcc:unverified].
4. **Proofs checked by a program independent of the solver.** `drat-trim`, compiled from upstream
   source, with the pinned hashes in `FREEZE.md`.

The size difference is the visible part of the explanation: this encoder emits 53,730 clauses for
the cell where the lane's emits 145,908, a factor of 2.7. That does not by itself explain a factor of
590 in solve time, and this study does not claim to have isolated the cause: the two emitters are
different programs, and the solver is 3.0.1 here against 2.1.3 there, so the comparison is between
chains, not between solvers. What the study does establish is that the cell is not hard.

## Predictions, as frozen

- **P1 (the emitter is sound), held.** 12 of 12 at p = 4093 B = 20 and 6 of 6 at p = 61 B = 12.
- **P2 (witnesses re-check outside the solver), held** on the witness taken.
- **P3 (the levers reduce the encoding), FAILED on its bound.** The predicted order holds exactly:
  schoolbook with bitwise division 103,860 clauses, carry-save with division 88,614, schoolbook with
  the fold 68,976, carry-save with the fold 53,730. But the last is 0.517 of the first, not the
  0.35 the protocol demanded. A failed prediction stays failed; the lever direction is confirmed and
  its magnitude is weaker here than in the lane's emitter, which reports 0.225.
- **P4 (a census boundary exists below B = 60), held.** Monotone, positive at B = 20, zero at B = 58,
  boundary at B = 57 [pcc:unverified].
- **P5 (the published wall reproduces here), FAILED.** The B = 20 cell was predicted not to decide
  within 900 s and to decide within 10800 s. It decided in 5.4 s. This is a failure of my own
  expectation about the cell's hardness, not a finding about the earlier record [pcc:unverified].
- **P6 (a cell above the wall certifies), held.** Both cells at the boundary, B = 57, decided and
  checked well inside the 900 s cap, and both at B = 55 as well [pcc:unverified].

Instrument valid, since P1 and P2 held. Under the frozen verdict rule the answer to Item C is
**certification extends above the published wall at this prime**, with P3 and P5 recorded as failures.

## What this does not show

- Nothing here touches p = 1021: that fixture's curve coefficients are not recorded in this
  repository, so its cells cannot be reproduced from the repository at all. The lane's p = 1021
  numbers are neither confirmed nor contradicted.
- The cause of the solve-time gap is not isolated. Attributing it between the encoding, the solver
  version and the host would need the lane's emitter, which is not in this repository.
- No charged-cost ordering changes. Enumeration still decides these cells in microseconds; the
  solver's value here is a checkable proof, not speed.
- The two boundary cells are the only non-vacuous cells at B = 57. Certifying every non-decomposable
  target at smaller widths, 3,273 of them at B = 20, was not attempted and is a named gap.
- The encoder must not be used to refute a target whose x coincides with a factor-base x until the
  second chain step is split to handle that case (ERRATA.md, E3).

## Where the code lives, and why

The encoder sits in the study's own crate, `tool/src/pdp_cnf.rs`, not in the repository library. It
was first placed in the library, which broke the `certificates` check: the reviewed source closure
that pins the binary and odd transfer corpora's producer digests contains `Cargo.toml`,
`Cargo.lock`, `src/lib.rs` and `src/cryptanalysis/mod.rs`, so registering a module and adding a
binary entry invalidated digests belonging to another lane. Regenerating those digests was rejected
as not this study's to rewrite. `FREEZE.md` records the move, and the encoder's bytes and the
emitted CNFs are identical across it. Promoting the encoder into the library is left as an explicit
follow-up for whoever also refreshes those producer digests.

## Reproduction

```
cd research/prime_pdp_native_certification_20261213/tool
cargo build --release
T=target/release/pdp-native-cert
$T fieldcheck 61 cs foldc mul          # and add, sub, for sb/cs x div/foldc
$T boundary 4093 3493 1541 10 60 5     # the census table above
$T targets  4093 3493 1541 20 6        # the P1 sample
$T emit     4093 3493 1541 55 2775 1337 cs foldc boundary.cnf
cadical --binary=false -q -t 900 boundary.cnf boundary.drat   # rc 20, UNSAT
drat-trim boundary.cnf boundary.drat                          # s VERIFIED
$T witness  <cnf>.vars.json <model>    # exact re-check of a SAT witness
```

The solver and checker are built in this container, not committed; `FREEZE.md` pins their hashes and
says how each was obtained. `drat-trim` prints its verdict after a carriage return, so a plain
`grep '^s '` misses it; read the file with `tr '\r' '\n'` first.

## Disclosures

No Conductor task (not installed here), no EKS run, no S3 resume checkpoint, no benchrec record, no
`VALIDATION.json` and no pcc claim was reachable from this runtime, so every result sentence carries
`[pcc:unverified]`. The shared knowledge base and the lead atlas were unreachable: `scripts/research-kb`
reports no executable. Z3 is not installed, so the lane's word-level arm was not reproduced and no
comparison with it is claimed. The container has 4 cores and 15 GB of RAM; the repository's library is
large enough that its test harness is killed by the out-of-memory killer here, which is why the
study's gates run in a small tool crate that includes the same module source by path, following the
convention of the other per-study tool crates in `research/`. Runs were taken on an otherwise idle
container but not under any isolation stronger than that.

Sources checked: the lane's accounting note (tranches 1 to 6), `docs/ACTIVE.md`,
`research/sat_pdp_prime_field_20261108/LANE_RULES.md` and its `pdpsat` package,
`src/cryptanalysis/prime_field_smt.rs`.
