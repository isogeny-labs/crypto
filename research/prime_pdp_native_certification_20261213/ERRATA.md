# Errata: the native prime-field PDP certification study

Independent validation ([validator-report.md](validator-report.md), standing `pass_with_errata`,
code under [validation/](validation/)) confirmed the three certified cells byte-for-byte and found
nine errata. Two are substantive and are corrected here; the rest are corrections of wording,
binding or scope. Every statement below is `[pcc:unverified]`.

## E2, medium-high, corrected: the census boundary is B = 57, not B = 55

The boundary sweep was run on a grid of step 5, so it never looked at B = 56 or B = 57. Re-running
it at step 1 over B = 50 to 62 gives the true picture: the count of non-decomposable points falls
from 12 to 2 at B = 53 and reaches 0 at B = 58, so **the largest width at which the UNSAT question
is not vacuous is B = 57**, with a 62-point factor base. The two non-decomposable targets are the
same as at B = 55, (2775, 1337) and (2775, 2756).

Both cells were certified at B = 57 after the correction, so the result is stated at the true
boundary [pcc:unverified]. The validator reached B = 57 independently and reports that both of its cells verify.
The B = 55 cells recorded earlier remain valid measurements at that width; they are simply not the
boundary. `cells/boundary_p4093.json` keeps the step-5 grid as recorded and
`cells/boundary_p4093_refined.json` carries the step-1 sweep.

## E3, medium, documented and not fixed: the encoder is over-constrained when x(Q) is small

The addition chain asserts that the two summands' x differ, which the strict x-ordering guarantees
for the first step, P0 + P1. It does not hold for the second step, which adds P2 to the negated
target: there the difference is x(P2) - x(Q), so **a target whose own x coincides with a
factor-base x can be refuted even when a decomposition exists**. An UNSAT verdict from this encoder
is therefore sound only for a target whose x differs from every factor-base x.

- Affected in practice: nothing this study recorded. The validator enumerated the affected set on
  the p = 4093 fixture and found it empty for every B from 1 to 70, and every certified cell here
  has x(Q) = 2415 or 2775, far above any factor-base bound used.
- Demonstrated elsewhere: at p = 61 with B = 12 the targets (11, 1) and (11, 60) are decomposable by
  census and refuted by all four encodings.
- The source comment at the assertion claimed the ordering covered both steps. That comment is now
  corrected in place and states the limitation; the change is comment-only and the emitted CNFs are
  byte-identical, sha256 `740372a6ead1dcdd5d4b8bba4549739f601a0ec50052d5e129a315c137341656` for the
  B = 20 cell before and after, so every recorded certificate still binds.
- The fix, splitting the chain so the second step handles the equal-x case, is deliberately left as
  follow-up rather than applied: it changes every emitted CNF and would require the whole run again.
  Until then this encoder must not be used to refute a target with small x.

## E1, high, corrected: the headline overclaimed coverage

The earlier wording said that with the boundary certified "every non-vacuous UNSAT cell of this
fixture now has an externally checked proof". That is false as written: non-decomposable targets
exist at every width up to the boundary, 3,273 of them at B = 20 alone, and this study certified
four cells. The claim is now stated as what was done: the two cells **at the boundary** are
certified, which is the frontier the lane's own B = 40 result at p = 1021 established as the
meaningful one.

## E4, medium, corrected: the cause of the gap is not isolated

The headline called the wall "an artefact of the encoder". The study's own limitations section
already said the cause was unisolated, and the headline now matches it: the encoder, the solver
version and the formulation all differ from the lane's, and the validator's attempt to build the
lane's solver version as a control was refused by this runtime's permission classifier and not
retried. What is established is that **this chain decides and certifies the cell quickly**, not why
the other one did not.

## E5, low-medium, corrected

P2 was checked on one witness in the recorded run; the validator re-checked 36 of 36 with its own
group law, which is now the cited evidence [pcc:unverified]. The p = 61 half of P1 had no artefact under `cells/`;
`cells/agreement_p61_B12.json` adds it.

## E6, low, corrected

`FREEZE.md` described the post-freeze change to `tool/src/main.rs` as a module declaration and
header comment only. A `witness` subcommand was also added after the freeze, with the data. The
freeze note now says so.

## E7, low, corrected

Most result sentences carried no `[pcc:unverified]` tag, which the protocol requires of each. The
write-up now tags its result sentences; the repository's prose linter does not catch this, since it
only flags a fixed vocabulary of claim words.

## E8, low, corrected

The cell records pinned the first B = 55 CNF only. Hashes for every certified CNF and proof are now
recorded. The binary that produced the original cells is gone, replaced by the rebuilt one; the
binding that survives is CNF byte-identity across the rebuild, recorded in `FREEZE.md`.

## E9, low, corrected

P5's failure was described as "a negative result about the previous record". It is not: it is a
failure of my own preregistered expectation about how hard the cell would be. The wording is
corrected.
