# Errata: the six-lead wave

Independent validation ([validator-report.md](validator-report.md), standing `pass_with_errata`,
code under [validation/](validation/)) reproduced every number it could recompute to the digit and
could not break L2, but raised eleven errata and disputed the headline tally. It is right. Every
statement here is `[pcc:unverified]`.

## E2, medium, the most serious: the instrument changed after the freeze and I did not say so

`FREEZE.sha256` was written at commit `8a5d4fc4d1`. I then appended the L4 projective encoder to
`tool/src/pdp_cnf.rs` and wired it into `tool/src/main.rs` at commit `f29f823169`, **after the
freeze**, and did not disclose it. Two of the three frozen hashes therefore do not match the tree;
the divergence is tabulated in [FREEZE_HASHES.md](FREEZE_HASHES.md).

What is and is not affected:

- `PROTOCOL.md` is byte-identical to its freeze value, so no prediction was written or altered after
  data.
- The change to `pdp_cnf.rs` is **append-only**: `encode_cell_projective` and its helper were added
  at the end and no existing function was touched. The change to `main.rs` adds one optional
  argument that selects between the two encoders.
- L1, L2, L3, L5 and L6 ran through the code paths that existed at the freeze.
- L4 is the arm whose instrument did not exist at the freeze. Its predictions P4a, P4b and P4c were
  written before any data, but the encoder they compare against was written after the freeze commit.
- A second-reader review on the pull request pinned the **post-freeze** blobs as the frozen ones.
  That was my fault for not disclosing the change, and the reply to that review did not correct it.

I have not rewritten the freeze. The honest record is the two hash sets side by side plus this note.

## E1, medium: P3c is scored failed, and the tally is 7 of 17, not 8

P3c, the proof-to-formula ratio staying within one order of magnitude, held only on a controlled
ladder that is not in `PROTOCOL.md`. On the preregistered ladder its spread is 12.84, over the limit
of 10, so **P3c failed on the frozen design**. The controlled ladder is post hoc and is reported as
such. The corrected tally is **7 of 17**, and the write-up, the tracking line and the session log now
say so.

## E4, medium: the dip in P3a is a single-seed artefact

The controlled ladder's core-lemma count falls from 286,766 at width 50 to 268,551 at the boundary,
which I reported as P3a failing. The validator re-ran it under two further solver seeds and got
strictly monotone ladders both times. So P3a's failure is not robust: it fails on the default seed
and holds on seeds 1 and 2. A one-seed result should not have been reported as a property of the
problem, and the protocol fixed no seed panel, which the repository's own seed policy asks for.

## E6, low: the L5 control is a ceiling, and the six targets are three negation pairs

Three further problems with L5, all mine:

- The formula overlap of 0.998 is a ceiling, not a null. The validator's random-subset null gives
  0.62, so a threshold of 0.5 could not discriminate: **P5a was non-diagnostic as written**.
- Overlap measured on core *lemmas* rather than original clauses is 0.48, not 0.93.
- The six targets I chose are three negation pairs, which by this wave's own L2 are structurally
  related, so part of the overlap is the symmetry L2 establishes rather than shared reasoning [pcc:unverified].

## E8, low: "refuted" overstates what L4 tested

The projective arm moved propagations per conflict by only 1.30 times. A manipulation that barely
moves the quantity the hypothesis is about cannot strongly refute it. The sound claim is narrow:
naming the slope rather than clearing its denominator does not explain the gap. The wording now says
that and no more.

## E3, low: a false claim about what the study checks

`PROTOCOL.md` and the write-up said every cell has a target abscissa above the factor-base bound,
"which this study checks". No code checks it, and it is false for many cells: the L3 ladder uses
targets with abscissa 2 and 5 at widths 10 and 20. The validator reports that no target is wrongly
refuted on any cell actually used, so no result changes, but the claim was wrong and is withdrawn
[pcc:unverified].

## E5, E7, E9, E10, E11, low to informational

- **E5.** P3b's exponent is 0.14 on an unmatched arm; under a matched rule it is 0.28, still outside
  the band, so the failure stands either way.
- **E7.** P6a could not have been met even by unrelated curves, the kernel choice among several
  2-torsion points was arbitrary, and P6b held by a single curve's margin.
- **E9.** `[pcc:unverified]` was missing from 10 of 14 paragraphs carrying figures. Added.
- **E10.** "My own hypotheses" cannot be reconstructed from the record. The four I proposed in the
  discussion that preceded the wave were L1, L4, L5 and L6; L2 and L3 came from the same discussion
  and are equally mine. The claim is therefore vaguer than it sounded and is stated plainly now.
- **E11.** No CNF or proof hashes were retained for this wave's cells, unlike Item C's. Recorded as
  a gap, not repaired, since re-running every cell to hash it would not change any figure.

## What validation confirmed

Every recomputable number matched to the digit: all 24 panel boundaries and their retained rows, the
counting bound and its M31 arithmetic, L2 over 540 rows plus a mutation control and 10,110 further
small curves with no violation, L4's conflict, decision and propagation counts with both encoders
agreeing with the census on 66 cells, L5's overlaps, and L6's Vélu construction on 12 kernel choices.
The claim that a fourth-root asymptotic is impossible for this predicate is sound.
