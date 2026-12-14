# Validator report: native prime-field PDP certification (study 20261213)

- Study: `research/prime_pdp_native_certification_20261213` on branch `claude/pdp-unsat-certification-17971988538224`
- Validated commit: `0ea75752c76e2c85bb262776c0052130dd8fa8fe` (clean tree; git status --short empty before and after; nothing under /home/user/crypto was written by the validator (builds used CARGO_TARGET_DIR in scratch from git archive of the commit))
- **Standing: pass_with_errata**  (disposition: validated, with errata)
- Scratch directory with all code and outputs: `/tmp/claude-0/s/445972754893/scratchpad/validator_pdp`

## Do I believe the central claim?

Yes for the measured facts. The three certified cells (p=4093: B=20 Q=(2415,3424); B=55 Q=(2775,1337) and (2775,2756)) reproduce byte-for-byte and are proof-checked; the census table reproduces exactly; the 5.4 s vs 3195 s comparison holds as a comparison of two chains (mine: 6.13 s). Three claims in the text do not hold as written: the 'boundary' is B=57 not B=55, 'every non-vacuous UNSAT cell of this fixture' is certified is false, and 'the wall was an artefact of the encoder' is not isolated. The encoder is also over-constrained in one corner that does not touch any certified cell.

## Checks

| # | check | result |
|--:|---|---|
| 1 | freeze integrity and protocol order | pass_with_errata |
| 2 | census recomputed with independent code | pass_with_errata |
| 3 | certificates re-emitted, re-solved, re-checked | pass |
| 4 | soundness test, harder than the study's | pass_on_p4093_fail_in_general (see E3) |
| 5 | witnesses re-verified with my own group law | pass |
| 6 | encoding-size table | pass |
| 7 | honesty of 'what this does not show' and of README sentences | fail_with_errata (E1, E2, E4, E5, E7, E9) |
| 8 | shortcut, tautology, trivially-true UNSAT | no shortcut found |

### Check 1: freeze integrity and protocol order - pass_with_errata

- sha256sum -c FREEZE.sha256 in the working tree: PROTOCOL.md OK, NOTES_SETUP.md OK, tool/src/main.rs OK, tool/src/pdp_cnf.rs OK (rc 0)
- git show 2df1e05311:.../PROTOCOL.md | sha256sum = a5346248d1edf6de98ee0bd0b2260d49bacd8a65d1972e3e366d10ec11f38e52 = FREEZE.md value; PROTOCOL.md has exactly one commit (2df1e05311, 2026-12-13 22:08:43) and git diff 2df1e05311 HEAD on it is empty
- first cell data commit 4ce2601682 at 22:35:49, 27 minutes after the protocol commit; cells/cert_p4093_B55_boundary.json at 1f68505dd6 22:37:50
- post-data edits to cells/cert_*.json (703c32d21b) parsed old vs new: no value changed, keys added only (cnf_sha256, emitter_note), reformatting
- git status --short empty at HEAD 0ea75752c76e2c85bb262776c0052130dd8fa8fe

Notes: See errata E6 (FREEZE.md misdescribes main.rs changes) and E8 (binary 07c3928f that wrote the cell records is not available; rebuilt binary 4d82f3ea binds only through CNF identity).

### Check 2: census recomputed with independent code - pass_with_errata

- own code: /tmp/claude-0/s/445972754893/scratchpad/validator_pdp/vcensus.py, vlib.py, vsweep.py; output /tmp/claude-0/s/445972754893/scratchpad/validator_pdp/sweep_B1_70.json (every B from 1 to 70). Own group law, sanity-checked: closure, commutativity, associativity on 20000 random triples, N*P=O for N=4124 on 50 points; 4123 affine points = study's count
- B=20: |FB|=20, 10 x, 850 sums, 3273 non-decomposable (study: same). B=50: 54/27/4111/12 (same). B=55: 60/30/4121/2 (same). B=60: 66/33/4123/0 (same). All 11 grid rows of cells/boundary_p4093.json match on fb, fb_x, census_sums, non_decomposable and first_nd
- B=55 non-decomposable targets: (2775,1337) and (2775,2756): confirmed. Both decomposable at B=58
- count is monotone non-increasing over all B=1..70
- (2415,3424) is on the curve, non-decomposable at B=20, decomposable at B=55

Notes: Refutes the label 'boundary at B=55': B=53,54,55,56,57 all have exactly these 2 non-decomposable targets; the first B with 0 is 58. The largest B with a positive count is 57 (E2). The study sampled B in steps of 5 only (B=56 and B=57 were never swept).

### Check 3: certificates re-emitted, re-solved, re-checked - pass

- binary: built by me from git archive of 0ea75752c7 with CARGO_TARGET_DIR in scratch: sha256 4d82f3eafde20e601d3bcf485a924f19f1bde8aa8f0cc7e38e1cea35cc03e19e, cmp-identical to the repo's tool/target/release/pdp-native-cert (same hash) and equal to FREEZE.md's rebuilt-binary hash. Solver sha256 b887b6cd...23865 and drat-trim sha256 90d1ed9f...3cf4 equal FREEZE.md
- B=20 Q=(2415,3424) cs/foldc: CNF sha256 740372a6ead1dcdd5d4b8bba4549739f601a0ec50052d5e129a315c137341656 = cells/cert_p4093_B20.json. CaDiCaL 3.0.1 rc 20 'UNSATISFIABLE', wall 6.13 s (cpu 6.11 s; study 5.46 s real); DRAT 25524624 B (same), sha256 ee6adcca3eea28c41c8fdabeedead3ca8607eb65e1f7f0ce76ebbe2168a5ce6d. drat-trim: 'c detected empty clause; start verification via backward checking', '33237 of 53730 clauses in core', '101176 of 210354 lemmas in core using 7720985 resolution steps', '0 RAT lemmas in core', 's VERIFIED', verification time 5.348 s (study 4.549 s)
- B=55 Q=(2775,1337): CNF sha256 b39511abae2b6a23c774cc256aac30f22132652d3735b37219f4797f23063c5d = record. rc 20, wall 46.88 s (study 43 s), DRAT 169328555 B (same) sha256 af3fe60e01c8b501013e34399fbb03f0f4e1acd7d1f79d0f79fc9c767e48041d; drat-trim '45450 of 74610 clauses in core', '339659 of 1007185 lemmas in core using 35093010 resolution steps', '0 RAT', 's VERIFIED', 37.501 s (study 37 s)
- B=55 Q=(2775,2756): CNF sha256 3841a7e6d1f2263e15b5bd1e8cb56f521e96c677b68f447c2ba96bec4f947fc5 (no hash recorded by the study; equals the producer's scratch copy). rc 20, wall 37.95 s (study 34 s), DRAT 140818315 B (same) sha256 645d1c5b5b843367b09c0cd61af5860afe9e52466d3ea0d6b544ba266c9ca6bc; drat-trim '298678 of 849591 lemmas in core using 26575767 resolution steps', '0 RAT', 's VERIFIED', 27.880 s (study 26 s)
- all three DRAT files are byte-identical to the producer's scratch copies (sha256 equal): deterministic chain
- files: /tmp/claude-0/s/445972754893/scratchpad/validator_pdp/cells/ (b20, b55a, b55b: .cnf .drat .solver.out .dt.out), driver /tmp/claude-0/s/445972754893/scratchpad/validator_pdp/runcell.py; hashes /tmp/claude-0/s/445972754893/scratchpad/validator_pdp/hashes_validator.txt
- EXTRA, beyond the dispatch: B=57 (the true census boundary) cs/foldc, both targets: CNF sha256 63c8b6199e84a7c4aa39ac17c74416b8637c7e2d48778f5d6b0eb1a93c18c055 and 7d9912c81d63056e8788910ae4a60beffad09cb198301f1e54f4e1e9ae960c06; solver rc 20 in 36.9 s and 40.8 s; drat-trim 's VERIFIED' in 30.042 s and 30.664 s, '0 RAT lemmas in core' (files /tmp/claude-0/s/445972754893/scratchpad/validator_pdp/cells57/)

Notes: All three certificates stand. My wall times are 5 to 20 percent above the study's (single runs, shared host). Ratio of lane record to my B=20 solve: 3195/6.13 = 521; chain 3773.7/11.49 = 328 (study: 590 and 380).

### Check 4: soundness test, harder than the study's - pass_on_p4093_fail_in_general (see E3)

- p=4093, solver verdict vs my census, no proofs: /tmp/claude-0/s/445972754893/scratchpad/validator_pdp/soundness_p4093.json, vsound4093.log: 65 cells, 0 disagreements. B=20: 14 SAT (6 random x>=B, 4 x<B, 4 single-representation) + 15 UNSAT (10 random x>=B, 4 x<B, plus the lane target (2415,3424)); B=50: all 12 non-decomposable + 12 SAT chosen as non-decomposable at B=45 (so they need x in 45..49 points); B=57: both non-decomposable + the 10 targets non-decomposable at B=52 (need x in 53..56 points). Total 36 SAT, 29 UNSAT, max solve 72.5 s
- exhaustive acceptance at p=4093 B=20 (vtriple.py, vtriple.log): every one of the 960 strictly ordered triples over the 20-point factor base, asserted by unit clauses into the CNF for its own sum as target (850 targets): 960/960 SAT; the same triples with the first two swapped: 960/960 UNSAT; 1700 wrong triples (wrong sum, or x>=B): 1700/1700 UNSAT
- B=55 acceptance (vtriple55.py, vtriple55.log): 600 random ordered triples (150 with a point of x>=50), CNF built for the exact sum: 600/600 SAT; 300 with a wrong target: 300/300 UNSAT
- small-prime full matrix (vsmall.py, vsmall.log): every affine target x B in 12/12/8/2 values x all 4 encodings for p=61 (a=1,b=1), p=61 (a=3,b=7), p=29 (a=1,b=1), and 60 random targets at p=509: 6328 cells (4313 census-SAT, 2015 census-UNSAT). 6320 agree; 8 disagree. All 8 are one curve and one B: p=61 a=1 b=1 B=12, targets (11,1) and (11,60), all four encodings, census SAT / solver UNSAT
- the 8 are a true over-constraint: Q=(11,1) has exactly one decomposition (0,1)+(7,31)+(11,60), all on the curve, x strictly increasing, all x<12, sum (11,1) by my group law and by a collinearity check (P1,P2,-R collinear; R,P3,-Q collinear). With the study's own binary, fixing the three summand words to that triple by unit clauses gives UNSATISFIABLE (demo/ in scratch). Control (0,1) on the same curve and B: SATISFIABLE
- cause, from the source: tool/src/pdp_cnf.rs lines 693-720 and 631-690: the second chain step is (-Q)+P3 with the clause nonzero(x(P3)-x(Q)) asserted; the comment at line 706 'the chain is only used where dx != 0, which the x ordering guarantees' holds for the first step only. A decomposition with P3 = -Q (so P1+P2 = 2Q) is therefore rejected whenever x(Q)<B. My prediction from this rule (venc_semantics.py and the loop in the log) lists exactly {(11,1),(11,60)} at p=61 B=12 and no other target on any curve/B tested
- for the p=4093 fixture the set of targets lost to this clause is EMPTY for every B from 1 to 70 (my census, re-derived per B). All three certified targets have x>=2415, far above B, so the clause is vacuous for them

Notes: p=4093 comparison: 0 disagreements in 65 solver cells and 4520 triple tests (960+960+1700 at B=20, 600+300 at B=55). The same instrument fails the general claim 'neither over- nor under-constrained' at p=61 B=12, which is the study's own P1 curve and B (the study's 6+6 first-in-order sample cannot reach x=11 targets). No under-constraint (SAT for a non-decomposable target) was seen in 2044 census-UNSAT solver cells (2015 small-prime, 29 at p=4093) and in 3000 wrong-triple, wrong-target and order-violation tests.

### Check 5: witnesses re-verified with my own group law - pass

- 36 SAT cells, models read from CaDiCaL's 'v' lines through the emitted .vars.json by my own parser (vlib.read_witness), then on-curve, x<B, strictly increasing x, exact sum under two associations: 36/36 true (soundness_p4093.json, field witness_check)
- examples: B=20 Q=(1503,389): (5,1985)+(9,763)+(15,3); B=57 Q=(1876,1556): (5,2108)+(26,858)+(54,804); B=57 Q=(3060,2155): (5,2108)+(28,3905)+(55,2076). The last two need x=54 and x=55, i.e. the top of the factor base
- the study's recorded witness for (2,1758): (4,1603)+(9,3330)+(19,2148) re-verified true by my code

Notes: The study itself re-checked one witness (cells/agreement_p4093_B20.json witness_recheck) and called P2 'held on the witness taken' (E5).

### Check 6: encoding-size table - pass

- re-emitted all four combinations at p=4093 B=20 Q=(2415,3424) (sizes/): sb/div 31434 vars 103860 clauses; cs/div 26946 / 88614; sb/foldc 20562 / 68976; cs/foldc 16074 / 53730. Ratios to sb/div 1.0, 0.8532, 0.6641, 0.5173: all equal to cells/encoding_sizes_p4093_B20.json
- the cs/foldc CNF sha256 equals the certified B=20 CNF (740372a6...)
- P3 order claim sb/div > cs/div > sb/foldc > cs/foldc holds; 53730/103860 = 0.5173 > 0.35, so P3 failed on its bound, exactly as the study reports

### Check 7: honesty of 'what this does not show' and of README sentences - fail_with_errata (E1, E2, E4, E5, E7, E9)

- README.md lines 20-24 vs line 120-121: the headline says 'every non-vacuous UNSAT cell of this fixture now has an externally checked proof' and the title says 'the whole p = 4093 question is certified', while the last limitation bullet says 3,273 non-decomposable targets at B=20 were not attempted. My census: 3273 at B=20, 12 at B=50 (only 2 of them still non-decomposable at B=55), 116 at B=45 and so on, none certified
- README line 63: 'B = 55 is this fixture's boundary: the largest width at which the UNSAT question is not vacuous' is false: B=56 and B=57 have the same two targets (sweep_B1_70.json)
- README line 20: 'The wall was an artefact of the encoder, not of the problem' is stated as established; README lines 86-88 and 116 say the cause is not isolated (different emitter, solver 3.0.1 vs 2.1.3, host). Structurally the study's encoder uses an existential slope word with l*(x2-x1)=y2-y1 and no inversion chain, the lane's tranche-5 note describes a 12-bit Fermat chain; the README does not mention this difference. I could not run the solver-version control (a CaDiCaL 2.1.3 build from the vendored cadical-sys 0.7.0 was denied by the permission classifier and not retried)
- README line 94: 'P2 held on the witness taken': P2 as frozen demands every SAT verdict re-checked (12 of 12 where SAT); one witness is recorded. README lines 77 and 93 give 'p = 61, B = 12 ... 6 of 6' where the protocol demanded 12 targets per curve, and no p=61 agreement artefact exists in cells/ (only gates_p61.json and agreement_p4093_B20.json)
- README line 102-104: P5 is called 'the study's central negative result about the previous record'; the lane's chain was not run, so nothing is shown about its record
- [pcc:unverified]: README contains it 5 times (line 8 blanket 'Every number below is', and inline at lines 34, 69, 106, 157). The headline table, lines 20-31, 63, 93-101 and 108-109 carry no inline tag
- honest items: README states the cause of the gap is not isolated (lines 86-88, 116), that no ordering of charged cost changes, that p=1021 is untouched, that 3,273 B=20 cells are unattempted (line 120), and that P3 and P5 failed. tools/pcc/pcc.py lint-prose --stdin on README.md: 0 findings

### Check 8: shortcut, tautology, trivially-true UNSAT - no shortcut found

- drat-trim reports 'detected empty clause; start verification via backward checking' and a core of 33237 of 53730 (B=20) / 45450 of 74610 and 46708 of 74610 (B=55) original clauses and 0.3 to 1.0 million lemmas: not the 'trivial UNSAT' path and not a unit-propagation refutation
- the CNF for a non-decomposable target and for a decomposable target differ only in the target's constant bits; the same circuit gives SAT for 36 targets with valid witnesses, including 10 at B=57 that need the top x values, and UNSAT only where my independent census says non-decomposable (and in the x(Q)<B corner of E3)
- the UNSAT answers for the three certified cells are also true by my independent exhaustive census, which does not use the encoder, so they cannot be false negatives
- the encoder has no explicit curve equation; the curve enters only through the factor-base constants in the membership disjunctions, which is sound because membership forces on-curve; slope is an existential word with l*dx=dy and dx!=0, unique when it exists
- limits: encoder-to-problem equivalence is shown empirically (exhaustive at p=61 and at B=20 on all 960 triples, random at B=55 and in the 65 solver cells), not by a formal proof; the field gates the study ran are exhaustive only at p=61 (I re-ran all 12: 0 wrong, 0 conflicts, 0 unsettled)

## Errata

| id | severity | where | effect on measurements |
|---|---|---|---|
| E1 | high | README.md title and lines 20-24 | none |
| E2 | medium-high | README.md lines 22, 38, 63, 100-101; cells/boundary_p4093.json boundary_B; dispatch claim | none; the certified B=55 cells are correct; the claim 'up to its census boundary' is true only after adding the B=57 cells I ran |
| E3 | medium (instrument claim) / none (certified cells) | tool/src/pdp_cnf.rs lines 693-720 (comment at 706), census() doc comment, README lines 74-77 | none on the reported cells; instrument validity claim is overstated |
| E4 | medium | README.md lines 20, 86-88, 116 | none; the 5.4 s versus 3195 s comparison is between chains, not between encoders |
| E5 | low-medium | README.md lines 77, 93-94; cells/agreement_p4093_B20.json | none |
| E6 | low | FREEZE.md 'Post-freeze correction' and hashes table; FREEZE.sha256 | none |
| E7 | low | README.md | none |
| E8 | low | cells/cert_p4093_B55_boundary.json, FREEZE.md | none |
| E9 | low | README.md lines 102-104, protocol P5 | none |

**E1 (high)** - Overclaim. 'every non-vacuous UNSAT cell of this fixture now has an externally checked proof' and 'the whole p = 4093 question is certified' are false and contradict the README's own limitation (3,273 non-decomposable targets at B=20 not attempted). What is certified: one B=20 cell and the boundary cells. Numbers are unaffected; the sentence must be removed or restated.

**E2 (medium-high)** - The census boundary is B=57, not B=55. The study swept B in steps of 5; the two targets (2775,1337) and (2775,2756) are non-decomposable for every B in 53..57 and decomposable from B=58 (my sweep_B1_70.json). The phrase 'largest width at which the UNSAT question is not vacuous' is false at B=55. Under the protocol's own step-5 definition of P4 the grid value 55 is what was asked for, but the README states the unit-resolution claim. Substance holds: I certified both B=57 cells (s VERIFIED, 30 s checks).

**E3 (medium (instrument claim) / none (certified cells))** - The encoder is over-constrained: the second chain step asserts x(P3) != x(Q), so a decomposition with the largest-x summand P3 = -Q (P1+P2 = 2Q) is rejected. Found by my full-matrix test: p=61 a=1 b=1 B=12, targets (11,1) and (11,60) (the study's own P1 curve and B) are census-SAT with the exact triple (0,1)+(7,31)+(11,60), and all four encodings return UNSAT; fixing the triple by units also gives UNSAT. The code comment 'the x ordering guarantees dx != 0' is true for the first step only, and census()'s doc ('same non-degeneracy rules the encoder asserts') is false because census uses the complete group law. The claim 'neither over- nor under-constrained' (README line 77) is therefore false in general. For the p=4093 fixture the affected set is empty at every B from 1 to 70, and all three certified targets have x>=2415>B, so no certificate is affected. A false UNSAT would be possible only for a target with x(Q)<B.

**E4 (medium)** - Causal attribution unsupported. 'The wall was an artefact of the encoder' is not isolated: the emitter, the solver version (3.0.1 vs 2.1.3), the host and the formulation (existential slope without an inversion chain) all differ from the lane's. The study says so itself in two places (README lines 86-88, 116) and asserts the opposite in the headline (line 20). My attempt to run the solver-version control was blocked (not worked around).

**E5 (low-medium)** - P2 as frozen required every SAT verdict's witness re-checked (12 of 12 where SAT); one witness is recorded and README says 'held on the witness taken'. P1's p=61 half is reported as '6 of 6' (protocol: 12 per curve) with no artefact in cells/. I re-verified 36 witnesses, so P2's substance holds; the record does not show it.

**E6 (low)** - FREEZE.md says tool/src/main.rs 'changed only in its module declaration and header comment'. git shows main.rs went c5b86579... (e001a71053, 566a7535d4) to 288ba6d0... at 4ce2601682 (the cell-data commit; +84 lines: the whole 'witness' subcommand and the .vars.json side file in 'emit') to f3f92f75... at 703c32d21b (module line, header). So the witness checker was added after the freeze, together with the data. FREEZE.sha256 pins the final f3f92f75..., not the c5b86579... of FREEZE.md. The CNF bytes are unaffected (all CNFs reproduce).

**E7 (low)** - Only a blanket line 8 and four inline [pcc:unverified] tags; most result sentences (headline, table, P1-P5 lines, boundary table text) carry none inline.

**E8 (low)** - Binding gaps: no cnf_sha256 for the second boundary cell (mine: 3841a7e6d1f2263e15b5bd1e8cb56f521e96c677b68f447c2ba96bec4f947fc5); no DRAT sha256 for any cell (mine above; byte-identical to the producer's scratch copies); the binary that wrote the records (07c3928f...) is not available, the rebuilt binary (4d82f3ea...) reproduces the CNFs byte-for-byte; the cnf_sha256 and emitter_note fields were added after the data (additive, values unchanged); tool/Cargo.toml comment still says the module is included by path from the library (stale).

**E9 (low)** - P5 is presented as a negative result 'about the previous record'. It compares this repository's chain with the lane's recorded numbers; it neither reproduces nor refutes the lane's chain. Timing figures compare different emitters, solver versions and hosts.

## Replay timings against the study's record

| cell | study solve / check | my solve wall / check wall | DRAT bytes (same?) | verdict |
|---|---|---|---|---|
| p=4093 B=20 (2415,3424) | 5.46 s / 4.549 s | 6.13 s / 5.36 s | 25524624 (same) | s VERIFIED |
| p=4093 B=55 (2775,1337) | 43 s / 37 s | 46.88 s / 37.52 s | 169328555 (same) | s VERIFIED |
| p=4093 B=55 (2775,2756) | 34 s / 26 s | 37.95 s / 27.89 s | 140818315 (same) | s VERIFIED |
| p=4093 B=57 (2775,1337), extra | not run by study | 36.9 s / 30.05 s | 143736734 | s VERIFIED |
| p=4093 B=57 (2775,2756), extra | not run by study | 40.8 s / 30.68 s | 158925172 | s VERIFIED |

## Census recomputed (own code), p=4093, a=3493, b=1541, 4123 affine points

| B | |FB| | distinct x | census sums | non-decomposable |
|--:|--:|--:|--:|--:|
| 10 | 10 | 5 | 80 | 4043 |
| 15 | 14 | 7 | 280 | 3843 |
| 20 | 20 | 10 | 850 | 3273 |
| 25 | 24 | 12 | 1428 | 2695 |
| 30 | 30 | 15 | 2466 | 1657 |
| 35 | 32 | 16 | 2754 | 1369 |
| 40 | 38 | 19 | 3452 | 671 |
| 45 | 46 | 23 | 4007 | 116 |
| 50 | 54 | 27 | 4111 | 12 |
| 52 | 54 | 27 | 4111 | 12 |
| 53 | 56 | 28 | 4121 | 2 |
| 55 | 60 | 30 | 4121 | 2 |
| 56 | 62 | 31 | 4121 | 2 |
| 57 | 62 | 31 | 4121 | 2 |
| 58 | 64 | 32 | 4123 | 0 |
| 60 | 66 | 33 | 4123 | 0 |

The study's grid rows (B=10,15,...,60) match every column. B=53..57 all have exactly (2775,1337) and (2775,2756); B=58 has none.

## Not checked

- CaDiCaL 2.1.3 (the lane's solver) on the study's CNFs: build from the downloaded cadical-sys 0.7.0 crate was refused by the permission classifier; not retried or routed around. The downloaded archives remain unbuilt in /tmp/claude-0/s/445972754893/scratchpad/validator_pdp/cad213/
- the lane's p=1021 results, its Z3 arm, and its receipts (not in this repository)
- a second DRAT checker; drat-trim 's VERIFIED' is the only proof-check (backward mode; its 'ignores deletion of unit clause' warnings are the usual CaDiCaL/drat-trim ones and are sound)
- a formal equivalence proof of the encoder to the stated problem; field gates at p=4093 (study ran p=61 only; I re-ran those 12)
- REPORT.typ, REPORT.pdf and the figure beyond the README's own text; ACTIVE.md, PR state, benchrec, VALIDATION.json, pcc claims (out of the dispatch)
- repeat-run timing variance (single runs)
- lessons ledger: lessons.py outcome/test not written because the dispatch forbids repository edits; the brief was read. Applied: L-99ee952350b2 (all my comparison scripts index keys with []), L-f6351b15d194 (sources extracted by git archive from the commit and hashed), L-82881c5b0f5b (git ls-files shows cells/*.json tracked)

## Files

Own code: `vcensus.py`, `vlib.py`, `vsweep.py`, `venc_semantics.py`, `vsound4093.py`, `vsmall.py`, `vtriple.py`, `vtriple_lib.py`, `vtriple55.py`, `runcell.py`, `mkreport.py`

Outputs: `sweep_B1_70.json`, `soundness_p4093.json`, `vsound4093.log`, `vsmall.log`, `vtriple.log`, `vtriple55.log`, `cells/`, `cells57/`, `sizes/`, `demo/`, `hashes_validator.txt`
