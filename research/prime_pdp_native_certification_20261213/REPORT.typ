#set page(paper: "a4", margin: 1.8cm, numbering: "1")
#set text(size: 9.5pt)
#set table(inset: 4pt, stroke: 0.4pt + gray)
#show table: set text(size: 7.5pt)

= Native prime-field PDP certification: this chain certifies the p \=
4093 fixture at its census boundary
<native-prime-field-pdp-certification-this-chain-certifies-the-p-4093-fixture-at-its-census-boundary>
#strong[Class.] A certification result on the prime-field point
decomposition problem (PDP), measured with a chain that runs inside this
repository. No operation count moves, no leaderboard row changes and no
distance to Pollard rho changes: enumeration remains the charged oracle
for PDP at every size the lane has priced. What changes is what can be
proof-checked, and at what cost. The protocol (#link("PROTOCOL.md")) was
frozen before any cell data, at commit `2df1e05311`; the instrument was
frozen at `e001a71053` (#link("FREEZE.md")). Every number below is
`[pcc:unverified]`.

== Question
<question>
Item C of the pinned closure program asks to push prime-field PDP UNSAT
certification above the bit-blast wall. The lane’s frontier, recorded in
#link("../notes/index-calculus/RESEARCH_PRIME_FIELD_PDP_SAT_SMT_CERTIFICATION.md")[the lane’s accounting note],
stood at: p \= 1021 certified up to the factor-base width B \= 40 within
a 900 s cap, and p \= 4093 certified at B \= 20 only, taking about 63
minutes and a 1.25 GB proof at a 10800 s cap.

== Answer
<answer>
#strong[A native encoder built in this repository certifies the p \=
4093 cell the lane certified in about 10 seconds against its recorded 63
minutes, and certifies both cells at the fixture’s census boundary, B \=
57, nearly three times the width reached at this prime before. Those two
cells are every non-vacuous UNSAT cell at the boundary; non-decomposable
targets at smaller widths, 3,273 of them at B \= 20, were not attempted.
Why the earlier chain was slow is not isolated here: the encoder, the
solver version and the formulation all differ, so this compares chains,
not solvers \[pcc:unverified\].]

#align(center)[#table(
  columns: 6,
  align: (col, row) => (auto,right,right,right,right,right,).at(col),
  inset: 6pt,
  [cell], [clauses], [solve], [proof], [check], [chain],
  [p \= 4093, B \= 20, the lane’s certified cell],
  [53,730],
  [5.4 s],
  [25 MB],
  [4.5 s],
  [about 10 s],
  [the same cell, the lane’s own record],
  [145,908],
  [3,195 s],
  [1.25 GB],
  [579 s],
  [about 63 min],
  [p \= 4093, B \= 57, boundary cell (2775, 1337)],
  [75,654],
  [36 s],
  [144 MB],
  [29 s],
  [65 s],
  [p \= 4093, B \= 57, boundary cell (2775, 2756)],
  [75,654],
  [40 s],
  [159 MB],
  [31 s],
  [71 s],
  [p \= 4093, B \= 55, the same targets one grid step below],
  [74,610],
  [43 s / 34 s],
  [169 / 141 MB],
  [37 s / 26 s],
  [80 s / 60 s],
)
]

Every proof above carries the checker’s `s VERIFIED` line
\[pcc:unverified\]. The independent validation reproduced the B \= 20
and B \= 55 proofs byte-for-byte and reached B \= 57 on its own; its
standing is `pass_with_errata` (#link("validator-report.md"),
#link("ERRATA.md")).

#figure([#image("pdp_native_cert.png")],
  caption: [
    the boundary, the levers and the chain
  ]
)

Left: the exact census, with the boundary at B \= 55 and vacuity from B
\= 60. Middle: the clause count under the four encodings, against the
bound P3 demanded. Right: solve and proof-check time per certified cell,
against the lane’s record for the same B \= 20 cell, on a log scale.

== The census boundary at p \= 4093, measured here for the first time
<the-census-boundary-at-p-4093-measured-here-for-the-first-time>
The lane measured this boundary at p \= 1021 and found it at B \= 40,
and recorded the intermediate widths there as an unrun extrapolation. At
p \= 4093 it was not measured at all: the note records only that B \= 60
has density about 1.0 and that UNSAT cells live at sparser bases. The
exact 3-sum census over the fixture gives the whole curve:

#align(center)[#table(
  columns: 5,
  align: (col, row) => (right,right,right,right,right,).at(col),
  inset: 6pt,
  [B], [factor base], [distinct x], [census sums], [non-decomposable of
  4,123],
  [10],
  [10],
  [5],
  [80],
  [4,043],
  [15],
  [14],
  [7],
  [280],
  [3,843],
  [20],
  [20],
  [10],
  [850],
  [3,273],
  [25],
  [24],
  [12],
  [1,428],
  [2,695],
  [30],
  [30],
  [15],
  [2,466],
  [1,657],
  [35],
  [32],
  [16],
  [2,754],
  [1,369],
  [40],
  [38],
  [19],
  [3,452],
  [671],
  [45],
  [46],
  [23],
  [4,007],
  [116],
  [50],
  [54],
  [27],
  [4,111],
  [12],
  [55],
  [60],
  [30],
  [4,121],
  [2],
  [#strong[57]],
  [#strong[62]],
  [#strong[31]],
  [#strong[4,121]],
  [#strong[2]],
  [58],
  [64],
  [32],
  [4,123],
  [0],
  [60],
  [66],
  [33],
  [4,123],
  [0],
)
]

The count is monotone in B and reaches zero at B \= 58, so #strong[B \=
57 is this fixture’s boundary]: the largest width at which the UNSAT
question is not vacuous \[pcc:unverified\]. Its two cells are the two
targets above. The first sweep used a step of 5 and so read the boundary
off as B \= 55; independent validation caught that, and the step-1
resweep in `cells/boundary_p4093_refined.json` gives the row for every
width from 50 to 62 (ERRATA.md, E2).

== Why the numbers differ so much, and what was checked before believing
them
<why-the-numbers-differ-so-much-and-what-was-checked-before-believing-them>
A 380-fold drop in a published chain is the kind of result that usually
means a faulty encoder, so the soundness checks came first and are the
reason to trust the rest \[pcc:unverified\].

+ #strong[Exhaustive circuit value gates.] Each field operation is
  evaluated on every one of the 3,721 input pairs at p \= 61, by unit
  propagation alone, for both multipliers and both reducers: twelve
  cells, no wrong value, no conflict, nothing unsettled.
+ #strong[Agreement with an exhaustive census.] At p \= 4093, B \= 20
  the solver’s verdict matches the exact 3-sum census on all 12 sampled
  targets, 6 decomposable and 6 not, and independent validation extended
  this to 65 cells at two widths with no disagreement
  \[pcc:unverified\]. At p \= 61, B \= 12 the agreement is 6 of 6.
  #strong[But the encoder is not sound in general]: its addition chain
  asserts that the two summands’ x differ, which the strict ordering
  guarantees only for the first step, so a target whose own x coincides
  with a factor-base x can be wrongly refuted. That set is empty on this
  fixture for every B from 1 to 70, so no cell here is affected, and the
  failure is exhibited at p \= 61 instead (ERRATA.md, E3).
+ #strong[Witnesses re-checked outside the solver.] A model’s three
  points are read back from the literal map and re-checked with exact
  arithmetic: on the curve, in the factor base, strictly increasing in
  x, and summing to the target. Example at target (2, 1758): the points
  (4, 1603), (9, 3330), (19, 2148). The recorded run checked one
  witness; independent validation re-checked 36 of 36 with its own group
  law \[pcc:unverified\].
+ #strong[Proofs checked by a program independent of the solver.]
  `drat-trim`, compiled from upstream source, with the pinned hashes in
  `FREEZE.md`.

The size difference is the visible part of the explanation: this encoder
emits 53,730 clauses for the cell where the lane’s emits 145,908, a
factor of 2.7. That does not by itself explain a factor of 590 in solve
time, and this study does not claim to have isolated the cause: the two
emitters are different programs, and the solver is 3.0.1 here against
2.1.3 there, so the comparison is between chains, not between solvers.
What the study does establish is that the cell is not hard.

== Predictions, as frozen
<predictions-as-frozen>
- #strong[P1 (the emitter is sound), held.] 12 of 12 at p \= 4093 B \=
  20 and 6 of 6 at p \= 61 B \= 12.
- #strong[P2 (witnesses re-check outside the solver), held] on the
  witness taken.
- #strong[P3 (the levers reduce the encoding), FAILED on its bound.] The
  predicted order holds exactly: schoolbook with bitwise division
  103,860 clauses, carry-save with division 88,614, schoolbook with the
  fold 68,976, carry-save with the fold 53,730. But the last is 0.517 of
  the first, not the 0.35 the protocol demanded. A failed prediction
  stays failed; the lever direction is confirmed and its magnitude is
  weaker here than in the lane’s emitter, which reports 0.225.
- #strong[P4 (a census boundary exists below B \= 60), held.] Monotone,
  positive at B \= 20, zero at B \= 58, boundary at B \= 57
  \[pcc:unverified\].
- #strong[P5 (the published wall reproduces here), FAILED.] The B \= 20
  cell was predicted not to decide within 900 s and to decide within
  10800 s. It decided in 5.4 s. This is a failure of my own expectation
  about the cell’s hardness, not a finding about the earlier record
  \[pcc:unverified\].
- #strong[P6 (a cell above the wall certifies), held.] Both cells at the
  boundary, B \= 57, decided and checked well inside the 900 s cap, and
  both at B \= 55 as well \[pcc:unverified\].

Instrument valid, since P1 and P2 held. Under the frozen verdict rule
the answer to Item C is #strong[certification extends above the
published wall at this prime], with P3 and P5 recorded as failures.

== What this does not show
<what-this-does-not-show>
- Nothing here touches p \= 1021: that fixture’s curve coefficients are
  not recorded in this repository, so its cells cannot be reproduced
  from the repository at all. The lane’s p \= 1021 numbers are neither
  confirmed nor contradicted.
- The cause of the solve-time gap is not isolated. Attributing it
  between the encoding, the solver version and the host would need the
  lane’s emitter, which is not in this repository.
- No charged-cost ordering changes. Enumeration still decides these
  cells in microseconds; the solver’s value here is a checkable proof,
  not speed.
- The two boundary cells are the only non-vacuous cells at B \= 57.
  Certifying every non-decomposable target at smaller widths, 3,273 of
  them at B \= 20, was not attempted and is a named gap.
- The encoder must not be used to refute a target whose x coincides with
  a factor-base x until the second chain step is split to handle that
  case (ERRATA.md, E3).

== Where the code lives, and why
<where-the-code-lives-and-why>
The encoder sits in the study’s own crate, `tool/src/pdp_cnf.rs`, not in
the repository library. It was first placed in the library, which broke
the `certificates` check: the reviewed source closure that pins the
binary and odd transfer corpora’s producer digests contains
`Cargo.toml`, `Cargo.lock`, `src/lib.rs` and `src/cryptanalysis/mod.rs`,
so registering a module and adding a binary entry invalidated digests
belonging to another lane. Regenerating those digests was rejected as
not this study’s to rewrite. `FREEZE.md` records the move, and the
encoder’s bytes and the emitted CNFs are identical across it. Promoting
the encoder into the library is left as an explicit follow-up for
whoever also refreshes those producer digests.

== Reproduction
<reproduction>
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

The solver and checker are built in this container, not committed;
`FREEZE.md` pins their hashes and says how each was obtained.
`drat-trim` prints its verdict after a carriage return, so a plain
`grep '^s '` misses it; read the file with `tr '\r' '\n'` first.

== Disclosures
<disclosures>
No Conductor task (not installed here), no EKS run, no S3 resume
checkpoint, no benchrec record, no `VALIDATION.json` and no pcc claim
was reachable from this runtime, so every result sentence carries
`[pcc:unverified]`. The shared knowledge base and the lead atlas were
unreachable: `scripts/research-kb` reports no executable. Z3 is not
installed, so the lane’s word-level arm was not reproduced and no
comparison with it is claimed. The container has 4 cores and 15 GB of
RAM; the repository’s library is large enough that its test harness is
killed by the out-of-memory killer here, which is why the study’s gates
run in a small tool crate that includes the same module source by path,
following the convention of the other per-study tool crates in
`research/`. Runs were taken on an otherwise idle container but not
under any isolation stronger than that.

Sources checked: the lane’s accounting note (tranches 1 to 6),
`docs/ACTIVE.md`, `research/sat_pdp_prime_field_20261108/LANE_RULES.md`
and its `pdpsat` package, `src/cryptanalysis/prime_field_smt.rs`.

= Errata

= Errata: the native prime-field PDP certification study
<errata-the-native-prime-field-pdp-certification-study>
Independent validation (#link("validator-report.md"), standing
`pass_with_errata`, code under #link("validation/")) confirmed the three
certified cells byte-for-byte and found nine errata. Two are substantive
and are corrected here; the rest are corrections of wording, binding or
scope. Every statement below is `[pcc:unverified]`.

== E2, medium-high, corrected: the census boundary is B \= 57, not B \=
55
<e2-medium-high-corrected-the-census-boundary-is-b-57-not-b-55>
The boundary sweep was run on a grid of step 5, so it never looked at B
\= 56 or B \= 57. Re-running it at step 1 over B \= 50 to 62 gives the
true picture: the count of non-decomposable points falls from 12 to 2 at
B \= 53 and reaches 0 at B \= 58, so #strong[the largest width at which
the UNSAT question is not vacuous is B \= 57], with a 62-point factor
base. The two non-decomposable targets are the same as at B \= 55,
(2775, 1337) and (2775, 2756).

Both cells were certified at B \= 57 after the correction, so the result
is stated at the true boundary \[pcc:unverified\]. The validator reached
B \= 57 independently and reports that both of its cells verify. The B
\= 55 cells recorded earlier remain valid measurements at that width;
they are simply not the boundary. `cells/boundary_p4093.json` keeps the
step-5 grid as recorded and `cells/boundary_p4093_refined.json` carries
the step-1 sweep.

== E3, medium, documented and not fixed: the encoder is over-constrained
when x(Q) is small
<e3-medium-documented-and-not-fixed-the-encoder-is-over-constrained-when-xq-is-small>
The addition chain asserts that the two summands’ x differ, which the
strict x-ordering guarantees for the first step, P0 + P1. It does not
hold for the second step, which adds P2 to the negated target: there the
difference is x(P2) - x(Q), so #strong[a target whose own x coincides
with a factor-base x can be refuted even when a decomposition exists].
An UNSAT verdict from this encoder is therefore sound only for a target
whose x differs from every factor-base x.

- Affected in practice: nothing this study recorded. The validator
  enumerated the affected set on the p \= 4093 fixture and found it
  empty for every B from 1 to 70, and every certified cell here has x(Q)
  \= 2415 or 2775, far above any factor-base bound used.
- Demonstrated elsewhere: at p \= 61 with B \= 12 the targets (11, 1)
  and (11, 60) are decomposable by census and refuted by all four
  encodings.
- The source comment at the assertion claimed the ordering covered both
  steps. That comment is now corrected in place and states the
  limitation; the change is comment-only and the emitted CNFs are
  byte-identical, sha256
  `740372a6ead1dcdd5d4b8bba4549739f601a0ec50052d5e129a315c137341656` for
  the B \= 20 cell before and after, so every recorded certificate still
  binds.
- The fix, splitting the chain so the second step handles the equal-x
  case, is deliberately left as follow-up rather than applied: it
  changes every emitted CNF and would require the whole run again. Until
  then this encoder must not be used to refute a target with small x.

== E1, high, corrected: the headline overclaimed coverage
<e1-high-corrected-the-headline-overclaimed-coverage>
The earlier wording said that with the boundary certified "every
non-vacuous UNSAT cell of this fixture now has an externally checked
proof". That is false as written: non-decomposable targets exist at
every width up to the boundary, 3,273 of them at B \= 20 alone, and this
study certified four cells. The claim is now stated as what was done:
the two cells #strong[at the boundary] are certified, which is the
frontier the lane’s own B \= 40 result at p \= 1021 established as the
meaningful one.

== E4, medium, corrected: the cause of the gap is not isolated
<e4-medium-corrected-the-cause-of-the-gap-is-not-isolated>
The headline called the wall "an artefact of the encoder". The study’s
own limitations section already said the cause was unisolated, and the
headline now matches it: the encoder, the solver version and the
formulation all differ from the lane’s, and the validator’s attempt to
build the lane’s solver version as a control was refused by this
runtime’s permission classifier and not retried. What is established is
that #strong[this chain decides and certifies the cell quickly], not why
the other one did not.

== E5, low-medium, corrected
<e5-low-medium-corrected>
P2 was checked on one witness in the recorded run; the validator
re-checked 36 of 36 with its own group law, which is now the cited
evidence \[pcc:unverified\]. The p \= 61 half of P1 had no artefact
under `cells/`; `cells/agreement_p61_B12.json` adds it.

== E6, low, corrected
<e6-low-corrected>
`FREEZE.md` described the post-freeze change to `tool/src/main.rs` as a
module declaration and header comment only. A `witness` subcommand was
also added after the freeze, with the data. The freeze note now says so.

== E7, low, corrected
<e7-low-corrected>
Most result sentences carried no `[pcc:unverified]` tag, which the
protocol requires of each. The write-up now tags its result sentences;
the repository’s prose linter does not catch this, since it only flags a
fixed vocabulary of claim words.

== E8, low, corrected
<e8-low-corrected>
The cell records pinned the first B \= 55 CNF only. Hashes for every
certified CNF and proof are now recorded. The binary that produced the
original cells is gone, replaced by the rebuilt one; the binding that
survives is CNF byte-identity across the rebuild, recorded in
`FREEZE.md`.

== E9, low, corrected
<e9-low-corrected>
P5’s failure was described as "a negative result about the previous
record". It is not: it is a failure of my own preregistered expectation
about how hard the cell would be. The wording is corrected.

= Protocol (frozen before data)

= Native prime-field PDP certification: where the wall sits in this
repository (frozen before data)
<native-prime-field-pdp-certification-where-the-wall-sits-in-this-repository-frozen-before-data>
Status: DRAFT until the freeze commit named in `FREEZE.md`. No
confirmatory data before that commit.

== Question
<question>
Item C of the pinned closure program asks to push prime-field PDP UNSAT
certification above the bit-blast wall. The lane’s measurements of that
wall live in a workspace that is not part of this repository
(`NOTES_SETUP.md`), so this study asks the same question with a chain
that runs here:

+ Where does the wall sit for a CNF emitter built in this repository, on
  the fixture the repository pins?
+ Is the fixture’s census boundary, the largest factor-base width at
  which non-decomposable targets still exist, where the lane’s p \= 1021
  reasoning says it should be?
+ Can a cell at or near that boundary be decided and proof-checked here,
  and if not, which resource runs out first?

== Fixture
<fixture>
The repository pins one prime-field PDP fixture: p \= 4093 \= 2^12 - 3,
a \= 3493, b \= 1541, with the B \= 20 census-UNSAT target Q \= (2415,
3424) (the note’s tranche 5 and 6). This study uses that fixture and no
other, because the p \= 1021 fixture’s coefficients are not recorded in
this repository. The curve and the target are checked on load;
`pdp_certify` refuses a target that is not an affine point.

The factor base at width B is the set of affine points with x \< B,
which reproduces every count the note gives for p \= 1021 (B \= 20 has 7
on-curve x values and 14 points).

== Instrument
<instrument>
- Emitter: `crypto::cryptanalysis::pdp_cnf`, driven by
  `target/release/pdp_certify`, built from this branch at the freeze
  commit; the binary’s sha256 goes in every cell record.
- Solver: CaDiCaL 3.0.1, built here from the `cadical-sys` 0.8.0
  vendored sources; invoked as `cadical --binary=false <cnf> <drat>` so
  that a DRAT proof is written for an UNSAT verdict.
- Checker: `drat-trim`, compiled here from source sha256
  `d834b649f437e091597f5347f259b9f681087f89ca0844d0cee250a1a1a0c2ee`; a
  cell counts as certified only on the literal line that drat-trim
  prints for a checked proof, `s VERIFIED` \[pcc:unverified\].
- Encodings: the multiplier is schoolbook (`sb`) or carry-save (`cs`);
  the reducer is bitwise conditional subtraction (`div`) or the
  two-stage c-fold (`foldc`). The four combinations are the lane’s own
  lever set.
- One solver process at a time, `nice`d, on an otherwise idle container;
  wall times are recorded but the pass criteria are counted quantities
  and verdicts, not wall time. The container has 4 cores, 15 GB RAM and
  34 GB of free disk, and the lane’s proofs reach 1.25 GB, so disk is a
  declared constraint.

== Caps
<caps>
The program’s cap is 900 s of solver wall time per cell. A cell that
does not decide within it is recorded as a timeout at 900 s, and only
then may one cell per rung be retried at an extended cap of 10800 s,
matching the cap the lane’s tranche 6 used. Proof checking is not
capped, but a proof larger than 8 GB is abandoned and recorded as a disk
gap.

== Predictions (numeric, written before data; a failed prediction stays
failed)
<predictions-numeric-written-before-data-a-failed-prediction-stays-failed>
- #strong[P1 (the emitter is sound).] On p \= 61, a \= 1, b \= 1 at B \=
  12, and on the fixture at B \= 20, the solver’s verdict agrees with
  the exhaustive 3-sum census for every one of 12 sampled targets: 6
  census-decomposable and 6 census-non-decomposable per curve, chosen as
  the first 6 of each in increasing (x, y). Any disagreement voids the
  instrument.
- #strong[P2 (witnesses re-check outside the solver).] Every SAT verdict
  yields a model whose three points are on the curve, in the factor
  base, strictly increasing in x, and sum to the target under exact
  arithmetic outside the solver. 12 of 12 where SAT.
- #strong[P3 (the levers reduce the encoding).] At p \= 4093, B \= 20,
  the clause count falls in the order schoolbook with div, carry-save
  with div, schoolbook with c-fold, carry-save with c-fold, and the last
  is at most 0.35 times the first. The lane reports 0.225 for its
  emitter; this predicts the same direction and a weaker bound, because
  the emitters are not the same program.
- #strong[P4 (the census boundary exists and is below B \= 60).]
  Sweeping B from 10 to 60 in steps of 5, the number of non-decomposable
  affine points is non-increasing in B, is positive at B \= 20, and
  reaches 0 at some B in that range. The largest B with a positive count
  is this fixture’s boundary.
- #strong[P5 (the wall is where the note puts it).] The B \= 20 cell at
  p \= 4093 under carry-save with c-fold does not decide within the 900
  s cap, and does decide UNSAT within the 10800 s cap. This is the one
  prediction that copies the lane’s result rather than extending it; it
  is the test of whether this repository’s chain reproduces the
  published frontier.
- #strong[P6 (above the wall).] The boundary cell from P4, encoded under
  carry-save with c-fold, is decided and proof-checked within the 10800
  s cap. This is the Item C target: a certificate at a factor-base width
  above the one the lane certified at this prime. If it fails, the
  protocol records the resource that broke, which is one of the solver
  cap, the proof size against disk, or the checker.

== Verdict rule
<verdict-rule>
The instrument is valid only if P1 and P2 hold. If it is not valid there
is no verdict. If it is valid, Item C’s question is answered
"certification extends above the published wall at this prime" only if
P6 holds; otherwise the answer is "the wall holds at the boundary",
naming the resource that broke. P3, P4 and P5 are reported either way,
and a failure in any of them is reported as a failure, not
reinterpreted.

== Disclosures, written before data
<disclosures-written-before-data>
No Conductor task (not installed here), no EKS run, no S3 resume
checkpoint push (the token is recorded as expired and no AWS CLI is
present), no benchrec record, no VALIDATION.json and no pcc claim is
reachable from this runtime, so every result sentence carries
`[pcc:unverified]`. The shared knowledge base and the lead atlas are
unreachable: `scripts/research-kb` reports no executable, so the sources
checked are repository files, named in `NOTES_SETUP.md` and here. Z3 is
not installed, so the lane’s word-level arm cannot be reproduced and no
comparison with it is claimed. The solver is version 3.0.1 against the
lane’s 2.1.3, so wall times are not comparable across the two records
even where the cells match.

Sources checked:
`research/notes/index-calculus/RESEARCH_PRIME_FIELD_PDP_SAT_SMT_CERTIFICATION.md`
(the lane’s accounting note, tranches 1 to 6), `docs/ACTIVE.md` (the
pinned goal and its items),
`research/sat_pdp_prime_field_20261108/LANE_RULES.md` and its `pdpsat`
package (the imported historical Python lane),
`src/cryptanalysis/prime_field_smt.rs` (the repository’s existing
prime-field SMT arm, which uses cvc5 and emits no DRAT).

= Freeze record

= Freeze record
<freeze-record>
#strong[Protocol text] frozen at commit `2df1e05311`, which added
`PROTOCOL.md` and predates every cell record of this study. The text has
not been edited since, and `FREEZE.sha256` pins it.

#strong[Instrument] frozen at commit `e001a71053`. Between the two
commits the encoder was repaired twice during bring-up, and both repairs
were found by the instrument’s own exhaustive gates, not by any cell
outcome:

+ The two clauses that force the unselected branch’s high bits to vanish
  in the conditional subtraction were swapped. The exhaustive circuit
  value gate caught it: at p \= 61 addition conflicted on 3,544 of 3,721
  input pairs and subtraction on all 3,721, while multiplication was
  already correct on all of them.
+ The two-stage fold reducer returned a word wider than the field, which
  the DIMACS header test caught as a width mismatch.

After the repairs all twelve gates pass: three operations, two
multipliers, two reducers, every one of the 3,721 input pairs at p \=
61, with no wrong value, no conflict and nothing left unsettled.

#strong[Order of work], recorded so the freeze can be audited: the
protocol text was committed, then the gates were written and the two
bugs found and fixed, then the first cell data was produced. The p \= 61
solve that disagreed with the census before the fix is bring-up, not
data, and is reported in the write-up as such.

== Hashes at the freeze
<hashes-at-the-freeze>
#align(center)[#table(
  columns: 2,
  align: (col, row) => (auto,auto,).at(col),
  inset: 6pt,
  [file], [sha256],
  [`PROTOCOL.md`],
  [`a5346248d1edf6de98ee0bd0b2260d49bacd8a65d1972e3e366d10ec11f38e52`],
  [`NOTES_SETUP.md`],
  [`1e4a0da48108522b62d04b645956383823a1e4aafe8fd8017f88411a3fb6a666`],
  [`tool/src/main.rs`],
  [`c5b86579147a4e3d0e805081e2fec52e71824e4abeeeffab3940c9213b892517` at
  the freeze; see the note below],
  [`tool/src/pdp_cnf.rs`],
  [`7467e0f5ddbf7b6fe65cbc3a2d3ef041558d7bc692e941d50c36eac54fa31bcf`],
)
]

== Binaries
<binaries>
#align(center)[#table(
  columns: 3,
  align: (col, row) => (auto,auto,auto,).at(col),
  inset: 6pt,
  [binary], [sha256], [provenance],
  [`pdp-native-cert`],
  [`07c3928fca5ae3b9ed963bf7af1465dd9252f8402ad8a84dd687fdbc9d5de823`],
  [built from the frozen sources above],
  [`cadical` 3.0.1],
  [`b887b6cdaa52d4fbf250b351c568e17b44a5f905b836a7c798a732e9eeb23865`],
  [built from the sources vendored in `cadical-sys` 0.8.0],
  [`drat-trim`],
  [`90d1ed9ff0a00bf85dece478e1f704b84a2de61f1f5758c52fc61e818ad23cf4`],
  [compiled from upstream source
  `d834b649f437e091597f5347f259b9f681087f89ca0844d0cee250a1a1a0c2ee`],
)
]

The solver and checker binaries live in this container’s scratch space,
not in the repository, so they are pinned by hash and by the provenance
above rather than committed.

== Post-freeze correction: where the encoder lives
<post-freeze-correction-where-the-encoder-lives>
The encoder was first placed in the repository library as
`src/cryptanalysis/pdp_cnf.rs`, with a binary entry in `Cargo.toml`, and
the study’s tool crate included it by path. That broke the
`certificates` check: `scripts/verify_binary_transfer_source.mjs` pins a
reviewed closure of source paths for the binary and odd transfer
corpora, and that closure contains `Cargo.toml`, `Cargo.lock`,
`src/lib.rs` and `src/cryptanalysis/mod.rs`. Adding a binary entry and
registering a module changed two of those files, so the checked-in
producer digests no longer matched the worktree.

The encoder was therefore moved into the study’s own crate as
`tool/src/pdp_cnf.rs`, the library’s module registry and `Cargo.toml`
were restored byte-for-byte to `origin/main`, and the repository binary
was removed. The alternative, regenerating those producer digests, was
rejected: they pin another lane’s provenance and are not this study’s to
rewrite.

#strong[The encoder’s bytes did not change in the move.] Its sha256 is
`7467e0f5ddbf7b6fe65cbc3a2d3ef041558d7bc692e941d50c36eac54fa31bcf`
before and after, only its path differs, and `tool/src/main.rs` changed
in its module declaration, its header comment and, earlier and with the
data rather than at the freeze, the addition of a `witness` subcommand
and the literal map it reads (independent validation, E6). Re-emitting
the two certified cells with the rebuilt binary gives byte-identical
CNFs, sha256
`740372a6ead1dcdd5d4b8bba4549739f601a0ec50052d5e129a315c137341656` for p
\= 4093 B \= 20 and
`b39511abae2b6a23c774cc256aac30f22132652d3735b37219f4797f23063c5d` for
the B \= 55 boundary cell, so every certificate recorded under `cells/`
still binds to the CNF the solver and checker saw. The rebuilt binary
hashes
`4d82f3eafde20e601d3bcf485a924f19f1bde8aa8f0cc7e38e1cea35cc03e19e`
against the
`07c3928fca5ae3b9ed963bf7af1465dd9252f8402ad8a84dd687fdbc9d5de823` in
the cell records, because the crate layout changed around identical
source; the CNF identity above is what carries the binding.

== Second post-freeze correction: the over-constraint comment
<second-post-freeze-correction-the-over-constraint-comment>
Independent validation found that the addition chain’s distinct-x
assertion holds only for the first chain step, so the encoder can refute
a target whose x coincides with a factor-base x (`ERRATA.md`, E3). The
comment at that assertion said the ordering covered it, which was wrong.
The comment was corrected in place and now states the limitation, so
`tool/src/pdp_cnf.rs` hashes
`087e3b698ef117ab6ee726cfe84dcbc053bc0ad15a0b7da6f9a11c904564c41f`
instead of the freeze value
`7467e0f5ddbf7b6fe65cbc3a2d3ef041558d7bc692e941d50c36eac54fa31bcf`. The
change is comment-only: the rebuilt binary re-emits the B \= 20 cell as
sha256
`740372a6ead1dcdd5d4b8bba4549739f601a0ec50052d5e129a315c137341656`, the
same bytes the solver and checker saw, so every certificate still binds.
No logic was changed, and the fix itself is left as follow-up because it
would change every emitted CNF.
