# Validator report: six-lead wave `research/prime_pdp_six_leads_20261214/`

**Standing: pass_with_errata.**

Validated commit: `35cf0fbfdb545a4237064e5ea7fec3d202dd607b`, taken from a `git archive` extract in
`/tmp/claude-0/s/445972754893/scratchpad/validator_six/src_head/`. The working tree moved while I worked
(`59d8c8c7fd`, then `100b6fd4ab`). The later commits add a figure, REPORT.pdf and REPORT.typ, six README
lines and a `.jsonl` to `.json` conversion. I did not validate any of that.

Machine-readable twin: `/tmp/claude-0/s/445972754893/scratchpad/validator_six/validator-report.json`.
My code and logs are in the same directory (`v_*.py`, `*.log`, `*.json`).

## Answer on the accounting

The numbers behind the wave are real. Every figure I could recompute matched the artefacts exactly: all
24 L1 boundaries and every retained row, 540 L2 rows, every L3, L4 and L5 proof statistic and clause
count, all L6 rows, and the counting-bound arithmetic. No certificate failed.

I do not accept "8 of 17" as stated. P3c counts as held only on a controlled ladder that is not in the
protocol. On the preregistered ladder it failed, so the count is 7 of 17. Three outcomes are also not
robust: P3a flips with the solver seed, P3c flips with the design, and P5a's threshold is below a
random baseline.

| lead | producer | my recomputation |
|---|---|---|
| L1 | 1 of 4 | 1 of 4, all numbers reproduced |
| L2 | 3 of 3 | 3 of 3, proof re-derived, exhaustive check reproduced, could not be broken |
| L3 | 1 of 3 | 0 of 3 on the preregistered ladder (P3c spread 12.84); P3a fails on the default seed only |
| L4 | 1 of 3 | 1 of 3, statistics reproduced exactly |
| L5 | 1 of 2 | 1 of 2, but P5a is non-diagnostic |
| L6 | 1 of 2 | 1 of 2, P6b by a margin of one curve |

## Checks

### 1. Freeze integrity

- `sha256sum -c FREEZE.sha256` on the extract: `PROTOCOL.md: OK`, `tool/src/main.rs: FAILED`,
  `tool/src/pdp_cnf.rs: FAILED`. The recorded hashes equal the files at freeze commit `8a5d4fc4d1`
  (01:18:04). Both files changed in `f29f823169` (01:19:58): `pdp_cnf.rs` +103 lines, `main.rs` +3/-2.
  The edit is append-only (`encode_cell_projective`, `add_affine_projective`, an optional `projective`
  argument to `emit`). The census, enumeration, panel and slope-encoder code is untouched. This is E2.
- `PROTOCOL.md` was committed in `8a5d4fc4d1`, before any `cells/` file (first in `f29f823169`). Its
  sha256 `c58818ad...` is identical in all eight commits.
- The committed binary hashes `d5f2990f31be7238d709c0c526fa8dfbd580cfc4d3754141bf76c58216694a83`. I
  hashed it before rebuilding, and a clean `cargo build --release` of the same sources gives the same
  hash. Solver `b887b6cd...` and checker `90d1ed9f...` match the Item C record.

### 2. L1 (pass)

- **Census.** My code is in `v_census.py`. It builds points from a squares table, uses an incremental
  census and its own group law. It was checked against a brute-force triple loop (84 cases, 0
  mismatches) and the fixture (4,123 points, 2 non-decomposable at B=57, 0 at B=58). On all 24 panel
  curves the boundaries and every retained row (B, factor-base cardinality, count) match
  `l1_boundary_censoring.json` and `boundary_rows_all.jsonl`.
- **Medians and spreads.** 33.0 / 59.0 / 89.5 and 0.2727 / 0.2712 / 0.2011.
- **Boundary rule.** The boundary is insensitive to the doubling rule: the chord-only variant gives the
  same 24. All 24 are interior transitions (first zero at boundary+1, inside the window).
- **Panel recurrence.** `PROTOCOL.md` says only "a fixed recurrence from (1, 1)". The multipliers
  (a <- 3a+1, b <- 5b+2, skip singular) exist only in `main.rs`, which the freeze pins and which is
  unchanged. My own `panel()` reproduces all 24 pairs.
- **Counting bound.**
  - Necessary B = 11, 16, 25, and slack 3.0, 3.688, 3.58.
  - For M31: r = 2147487637 is within Hasse. 8C(216,3) = 13,250,880 (0.617 percent), 8C(1173,3) =
    2,146,452,368 and 8C(1174,3) = 2,151,951,392. The smallest B with 8C(B,3) >= r-1 is 1174.
  - I did not verify that r is the true order of that curve.
- **Is "fourth-root impossible" sound?** Yes, as an asymptotic statement for this predicate. At most
  two points lie over an abscissa, three strictly increasing abscissae are used, coverage is monotone
  in B, and Hasse gives #E-1 >= p-2sqrt(p). So the boundary is Omega(p^(1/3)). It does not forbid a
  finite-range slope near 0.255, because the bound is loose by a factor of 3 to 3.7. A fourth-root rule
  belongs to a four-summand predicate. The README table says "provably impossible" without the word
  asymptotic.
- **Post hoc model.**
  - The least-squares exponent on the medians is 0.3595. The pairwise exponents are 0.4185 and 0.3005.
  - The model (6 p ln p)^(1/3) gives 34.88 / 58.89 / 98.43, so the ratios are 0.946 / 1.0018 / 0.9092.
    The maximum deviation is 9.1 percent, and the "9.7" in the JSON is (max-min)/mean.
  - A pure p^(1/3) with a fitted constant has a similar spread (11.8 percent). Three primes with a 20 to
    27 percent curve spread cannot separate the log factor from a pure cube root.
  - The model is labelled post hoc and finite-range in the README.

### 3. L2 (pass; could not be broken)

- **Proof re-derived.** The factor base is negation-closed, negation fixes x so the strict order is
  preserved, a negated triple sums to -Q, and the doubling and infinity cases are symmetric. The
  encoder's x(Q) != x(P2) rule is also negation-invariant.
- **Protocol grid.** The fixture plus 8 panel curves at p=4093, widths 1..60, gives 540 rows. There are
  0 closure violations, 0 census violations and 0 odd-parity rows. Per-row counts equal the producer's
  for all 9 curves.
- **Two-torsion.** The fixture's three two-torsion points (x = 2022, 2093, 4071) explain 4,043 = 4,040
  + 3 at B=10.
- **Mutation control.** A factor base keeping only the smaller root is caught: 2,623 closure
  violations at B<=30. The check has power.
- **Break attempts, all with zero violations.**
  - 600 curve-by-rule cases over primes 7..397, 39 of them p = 3 mod 4, with j=0 and j=1728 curves
    forced, in both degenerate-case rules (37,504 rows).
  - Every nonsingular curve over every prime <= 47 at every width 1..p: 10,110 curves, 374,466 rows.

### 4. L3 (numbers reproduce; interpretation does not)

- **Reproduction.** I re-emitted the CNFs, re-ran cadical and drat-trim, and every cell is UNSAT and
  `s VERIFIED`. The controlled ladder equals the log at all six widths. The first-ladder cells and
  both prime-arm cells equal the log too.
- **First ladder confounded?** Yes. The targets are (2,1758), (5,1985), (5,1985), (24,1911), (708,185),
  (2775,1337), so the target changes at 4 of 5 steps.
- **P3c by design.**

  | design | lemma/clause ratios | spread | limit 10 |
  |---|---|---|---|
  | preregistered (first-target) ladder | 0.3856 ... 4.9501 | 12.84 | missed |
  | controlled ladder | 0.8721 ... 4.0119 | 4.60 | held |

  The controlled ladder is not in `PROTOCOL.md` and was added after the first ladder's results. This
  is E1.
- **P3a is seed-fragile (E4).** Core lemmas at B=50 are 286,766 (default), 290,533, 258,524 and
  278,945 (seeds 1 to 3). At B=57 they are 268,551 (default), 329,325, 340,722 and 300,282. In every
  paired seed B=57 is above B=50. The full ladders under seed 1 (45k, 76k, 117k, 151k, 291k, 329k) and
  seed 2 (43k, 72k, 135k, 177k, 259k, 341k) are strictly monotone. Only the recorded default-seed run
  dips.
- **Prime arm confounded too?** Yes, with a refinement.
  - The two end primes share curve (1,1) and target (0,1). The curve is inferred from b=1 and the
    clause counts, since the JSON does not record it. The middle point is the fixture with a different
    target.
  - (0,1) is decomposable at p=4093 on (1,1), so it cannot be matched there.
  - A matched rule (first three non-decomposable targets with x >= 20 on (1,1), B=20) gives mean
    resolution steps 3.65M, 7.32M, 7.96M, which is monotone, with exponent 0.28 (extreme 0.40).
  - P3b still fails, but the README's 0.14 and "not even monotone" are artefacts (E5).

### 5. L4

- **Emitted CNFs.** Clauses are 53,730 and 71,626 (ratio 1.333). The slope CNF's sha256 `740372a6...`
  equals the Item C B=20 cell.
- **Solver statistics.**

  | arm | conflicts | decisions | propagations | per conflict | my cpu time | producer |
  |---|---|---|---|---|---|---|
  | slope | 98,172 | 179,760 | 26,648,047 | 271.4 | 5.47 s | 5.11 s |
  | projective | 74,846 | 148,458 | 26,437,773 | 353.2 | 5.10 s | 5.14 s |

  Counts are deterministic and equal exactly. My time ratio is 0.93 against the producer's 1.006,
  which is ordinary run-to-run spread. Both proofs are `s VERIFIED`. Across 8 other non-decomposable
  targets in the same cell, the median projective/slope time ratio is 0.97 (range 0.69 to 1.83).
- **Census agreement in both directions.**
  - Exhaustive at p=61, curve (1,1), B=12: all 49 targets, both arms, 0 disagreements with the
    encoder-predicate census. The plain census differs at exactly (11,1) and (11,60), the Item C
    over-constraint, which the projective arm inherits.
  - 17 fixture cells at B=20 (9 SAT, 8 UNSAT, including 8 with x<B): 0 disagreements.
  - Every SAT witness (decoded from the model, re-verified with my own group law) passes: 0 failures.
- **Is the refutation sound?** For the narrow claim, yes: clearing the slope's denominator changes
  neither time nor propagation behaviour much, so slope naming is not what separates two encodings. For
  "propagation distance does not matter" it is not. P4c shows the manipulation moved propagations per
  conflict only 1.30 times, so the experiment did not test the mediator. The 590 times compares
  different CNF bytes for the same p=4093, B=20 cell (lane sha `e23f2867...`, here `740372a6...`),
  different solver versions (2.1.3 against 3.0.1) and a 1.25 GB lane proof against 25 MB (E8).

### 6. L5

- **Reproduction.** Core sizes are 26879, 32038, 32424, 34121, 33430, 30605. Median pairwise overlap is
  0.9347, formula overlap 0.9979, ratio 0.9367. All equal the JSON.
- **The control is a ceiling, not a null.**
  - The cores are 0.50 to 0.64 of the formula and the formulas are 99.8 percent identical. Random
    subsets of those sizes overlap at about 0.62 (200 draws, 0.618 to 0.625).
  - The preregistered 0.5 was therefore passable by chance, and 0.935 is high against the proper null.
    This is the opposite of the README's "slightly less shared" reading.
  - At lemma level (drat-trim `-l`, the same proofs) the median core-lemma overlap is 0.48 (range 0.35
    to 0.62), against 0.64 to 0.81 for the same formula under different seeds.
  - So "most of the derivation is target-independent" holds for original clauses only (E6).
- **P5b with exact blocks.** I recovered the membership blocks syntactically (clause indices 0..3795,
  3796..7590, 7591..11385). The largest fraction of any block inside any core is 0.483, and none is
  whole. The producer's proxy is reproduced exactly (0.22 to 0.34). P5b fails under both definitions.
- **Target sample.** The six targets are three negation pairs (each pair sums to 4093) with x = 5, 6,
  11, all below B. The README does not say so. Mirror pairs overlap no more than the others.

### 7. L6 (pass)

- **Script review.** The Vélu formulas in `scripts/l6_quotient.py` are the standard ones (t = 3x0²+a,
  w = x0 t, a' = a-5t, b' = b-7w, phi = (x + t/(x-x0), y(1 - t/(x-x0)²))). There is a harmless dead
  statement in `velu_check`, and the first rational root is taken as the kernel.
- **Vélu checked by property** with my own arithmetic, for 12 kernel choices on 8 curves (3 with full
  two-torsion):
  - phi maps every affine point onto E' (0 failures).
  - The kernel is exactly {T}.
  - Homomorphism holds on 30,000 random pairs (0 failures), and phi(u+T) = phi(u) for all u.
  - #E' = #E.
  - j(E') is a root of Φ₂(j(E), Y) mod 4093 in every case.
  - Examples: (1,1) with T=(103,0) gives E'=(488,1464), and (13,37) with T=(2076,0) gives (2243,2090).
- **Reproduction.** Every producer row reproduces (a', b', both boundaries, all per-width counts).
- **Outcomes.**
  - Seven of eight panel curves are applicable. The N/A curve is (4,7), order 4033 = 37·109 (odd
    composite, not prime).
  - Boundary differences, quotient minus base: -5, +23, +49, +12, 0, +7, -9. P6a: 1 of 7 within 3, so
    it failed.
  - P6b: the quotient is lower on 3 curves and not lower on 4, so it held by one curve.
  - The quotient boundary depends on the kernel on curves with full two-torsion ((1,1): 67/46/65;
    (40,187): 89/81/62; fixture 60/54/50). No verdict flips.
  - The Python census agrees with the Rust census on all 8 base boundaries it scans (E7).
- **P6a has little power.** Only 6 of 28 pairs of distinct panel curves have base boundaries within 3,
  so unrelated curves would fail it too.

### 8. Honesty audit

- **Failed predictions.** All are reported failed except P3c, which is "held once controlled" beside
  its failed 12.8.
- **Post hoc labels.** The L1 model, the L5 control and the censoring classification are labelled. The
  L3 controlled ladder is not. The README omits that the P5b figure is a proxy (the JSON says so).
- **`[pcc:unverified]` (E9).** The protocol requires it on every result sentence. The README has it 6
  times, one a blanket header. 10 of 14 paragraphs with figures carry none, including every L3, L5 and
  L6 result paragraph.
- **PR #8138 review** (`gh api repos/isogeny-labs/crypto/issues/8138/comments`: review `7684538190`
  at 01:25:50Z on head `f84819c65f`, reply `7684612877` at 01:30:29Z). The reply applies the counting
  bound, the finite-range label, the censoring classification with retained rows, the applicability
  note and the not-evaluable rule, the L5 scope, and the reproducibility disclosures. It is also fair
  in volunteering that L3 was not reached by the review and that its ratio prediction "moved from failed
  to held". Gaps:
  1. The review audited `pdp_cnf.rs` blob `ae636040c4` and runner blob `05db31d5d6` as "frozen". Those
     are the post-freeze blobs, and the reply does not correct that.
  2. The review's point that an even-order result does not transfer to the M31 benchmark is answered in
     the reply but not stated in the README or the JSON note.
  3. The review asked that L5 overlap be treated as descriptive. The JSON `reading` still says "an
     incremental solver could keep it", and the README keeps "most of the derivation is
     target-independent".

## Errata

| id | severity | summary |
|---|---|---|
| E1 | medium | P3c is counted held on a post hoc controlled ladder; on the preregistered ladder it failed (12.84). Headline is 7 of 17, not 8. |
| E2 | medium | FREEZE.sha256 fails on 2 of 3 files: the whole L4 second encoder was added to the frozen files after the freeze, undisclosed. The edit is append-only and affects only L4. The reviewer pinned the post-freeze blobs as frozen. |
| E3 | low | "Every cell has x(Q) above the bound, which this study checks" is false for the first ladder at B=10..40, all L5 cells, the L4 soundness cells and the prime arm. No code checks it. No effect: no target is wrongly refuted on any cell used (checked B=1..70 on the fixture and both prime-arm curves). |
| E4 | medium | "Core lemmas dip at the boundary width" is a single-seed artefact; seeds 1 and 2 give strictly monotone ladders, so the P3a verdict is not seed-robust. |
| E5 | low | P3b exponent 0.14 and "not monotone" come from an unmatched arm; matched rule gives 0.28 (extreme 0.40). P3b still fails. Prime-arm curve not recorded. |
| E6 | low | L5 control is a ceiling; P5a's 0.5 is below the 0.62 random baseline; lemma-level overlap is 0.48; the six targets are three negation pairs with x<B; "about 30 percent" is the proxy. |
| E7 | low | P6a's band cannot be met by unrelated curves; the kernel choice is arbitrary and unstated; P6b held by one curve; "odd prime order" note vs the composite N/A curve; no M31 non-transfer sentence; Python arm against the Rust-first rule. |
| E8 | low | "Hypothesis refuted" is broader than the evidence: the manipulation did not move the mediator (1.30 times). |
| E9 | low | `[pcc:unverified]` is not on every result sentence. |
| E10 | low | "Four of six leads were my own, three refuted, two by data and one by counting" cannot be reconstructed from the artefacts. |
| E11 | info | No hashes of cell files, CNFs or proofs are recorded and no proof is retained. Build products are committed under `tool/target/`. HEAD moved twice after dispatch. |

## Not checked

- Circuit-level correctness of the inherited Item C encoder. I tested semantic agreement of both
  encoders only (49 + 17 cells).
- The p=1021 external reference of 40. The lane's 3,195 s record is traced to the lane note but not
  re-measured.
- Whether r = 2147487637 is the true order of the M31 curve.
- Anything added after `35cf0fbfdb`.
- p=65521 and the extrapolation 163.
- Timing isolation, and pcc, S3, benchrec, Conductor and VALIDATION.json (unreachable, disclosed by the
  producer).
- The authenticity of the commit timestamps.

Environment: Python 3.13.18, rustc and cargo 1.97.0, 4 cores. Timing runs shared the box with up to 3
other validator jobs.

## Lessons not recorded

The dispatch restricted writes to the scratch directory, so I did not run `tools/lessons.py outcome` or
`add` (they write into `docs/lessons/`). Candidates for the main session:

1. A freeze check must run `sha256sum -c` against the validated commit's extract and diff the freeze
   commit with the validated one for every pinned file. An append-only edit to a pinned file is still
   an undisclosed instrument change.
2. When a producer reruns a failed prediction under a repaired design, recompute the prediction on the
   preregistered design and count that. Sweep solver seeds before accepting any "dip" or monotonicity
   reading.
3. A "control" must be a null, not a ceiling. Compute a random-subset baseline before accepting an
   overlap threshold or a control's reading.
