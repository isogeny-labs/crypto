# Native prime-field PDP certification: where the wall sits in this repository (frozen before data)

Status: DRAFT until the freeze commit named in `FREEZE.md`. No confirmatory data before that commit.

## Question

Item C of the pinned closure program asks to push prime-field PDP UNSAT certification above the
bit-blast wall. The lane's measurements of that wall live in a workspace that is not part of this
repository (`NOTES_SETUP.md`), so this study asks the same question with a chain that runs here:

1. Where does the wall sit for a CNF emitter built in this repository, on the fixture the
   repository pins?
2. Is the fixture's census boundary, the largest factor-base width at which non-decomposable
   targets still exist, where the lane's p = 1021 reasoning says it should be?
3. Can a cell at or near that boundary be decided and proof-checked here, and if not, which
   resource runs out first?

## Fixture

The repository pins one prime-field PDP fixture: p = 4093 = 2^12 - 3, a = 3493, b = 1541, with the
B = 20 census-UNSAT target Q = (2415, 3424) (the note's tranche 5 and 6). This study uses that
fixture and no other, because the p = 1021 fixture's coefficients are not recorded in this
repository. The curve and the target are checked on load; `pdp_certify` refuses a target that is
not an affine point.

The factor base at width B is the set of affine points with x < B, which reproduces every count
the note gives for p = 1021 (B = 20 has 7 on-curve x values and 14 points).

## Instrument

- Emitter: `crypto::cryptanalysis::pdp_cnf`, driven by `target/release/pdp_certify`, built from
  this branch at the freeze commit; the binary's sha256 goes in every cell record.
- Solver: CaDiCaL 3.0.1, built here from the `cadical-sys` 0.8.0 vendored sources; invoked as
  `cadical --binary=false <cnf> <drat>` so that a DRAT proof is written for an UNSAT verdict.
- Checker: `drat-trim`, compiled here from source sha256
  `d834b649f437e091597f5347f259b9f681087f89ca0844d0cee250a1a1a0c2ee`; a cell counts as certified
  only on the literal line that drat-trim prints for a checked proof, `s VERIFIED` [pcc:unverified].
- Encodings: the multiplier is schoolbook (`sb`) or carry-save (`cs`); the reducer is bitwise
  conditional subtraction (`div`) or the two-stage c-fold (`foldc`). The four combinations are the
  lane's own lever set.
- One solver process at a time, `nice`d, on an otherwise idle container; wall times are recorded
  but the pass criteria are counted quantities and verdicts, not wall time. The container has 4
  cores, 15 GB RAM and 34 GB of free disk, and the lane's proofs reach 1.25 GB, so disk is a
  declared constraint.

## Caps

The program's cap is 900 s of solver wall time per cell. A cell that does not decide within it is
recorded as a timeout at 900 s, and only then may one cell per rung be retried at an extended cap
of 10800 s, matching the cap the lane's tranche 6 used. Proof checking is not capped, but a proof
larger than 8 GB is abandoned and recorded as a disk gap.

## Predictions (numeric, written before data; a failed prediction stays failed)

- **P1 (the emitter is sound).** On p = 61, a = 1, b = 1 at B = 12, and on the fixture at B = 20,
  the solver's verdict agrees with the exhaustive 3-sum census for every one of 12 sampled
  targets: 6 census-decomposable and 6 census-non-decomposable per curve, chosen as the first 6 of
  each in increasing (x, y). Any disagreement voids the instrument.
- **P2 (witnesses re-check outside the solver).** Every SAT verdict yields a model whose three points are on the curve,
  in the factor base, strictly increasing in x, and sum to the target under exact arithmetic
  outside the solver. 12 of 12 where SAT.
- **P3 (the levers reduce the encoding).** At p = 4093, B = 20, the clause count falls in the
  order schoolbook with div, carry-save with div, schoolbook with c-fold, carry-save with c-fold,
  and the last is at most 0.35 times the first. The lane reports 0.225 for its emitter; this
  predicts the same direction and a weaker bound, because the emitters are not the same program.
- **P4 (the census boundary exists and is below B = 60).** Sweeping B from 10 to 60 in steps of 5,
  the number of non-decomposable affine points is non-increasing in B, is positive at B = 20, and
  reaches 0 at some B in that range. The largest B with a positive count is this fixture's
  boundary.
- **P5 (the wall is where the note puts it).** The B = 20 cell at p = 4093 under carry-save with
  c-fold does not decide within the 900 s cap, and does decide UNSAT within the 10800 s cap. This
  is the one prediction that copies the lane's result rather than extending it; it is the test of
  whether this repository's chain reproduces the published frontier.
- **P6 (above the wall).** The boundary cell from P4, encoded under carry-save with c-fold, is
  decided and proof-checked within the 10800 s cap. This is the Item C target: a certificate at a
  factor-base width above the one the lane certified at this prime. If it fails, the protocol
  records the resource that broke, which is one of the solver cap, the proof size against disk, or
  the checker.

## Verdict rule

The instrument is valid only if P1 and P2 hold. If it is not valid there is no verdict. If it is
valid, Item C's question is answered "certification extends above the published wall at this
prime" only if P6 holds; otherwise the answer is "the wall holds at the boundary", naming the
resource that broke. P3, P4 and P5 are reported either way, and a failure in any of them is
reported as a failure, not reinterpreted.

## Disclosures, written before data

No Conductor task (not installed here), no EKS run, no S3 resume checkpoint push (the token is
recorded as expired and no AWS CLI is present), no benchrec record, no VALIDATION.json and no pcc
claim is reachable from this runtime, so every result sentence carries `[pcc:unverified]`. The
shared knowledge base and the lead atlas are unreachable: `scripts/research-kb` reports no
executable, so the sources checked are repository files, named in `NOTES_SETUP.md` and here. Z3 is
not installed, so the lane's word-level arm cannot be reproduced and no comparison with it is
claimed. The solver is version 3.0.1 against the lane's 2.1.3, so wall times are not comparable
across the two records even where the cells match.

Sources checked: `research/notes/index-calculus/RESEARCH_PRIME_FIELD_PDP_SAT_SMT_CERTIFICATION.md`
(the lane's accounting note, tranches 1 to 6), `docs/ACTIVE.md` (the pinned goal and its items),
`research/sat_pdp_prime_field_20261108/LANE_RULES.md` and its `pdpsat` package (the imported
historical Python lane), `src/cryptanalysis/prime_field_smt.rs` (the repository's existing
prime-field SMT arm, which uses cvc5 and emits no DRAT).
