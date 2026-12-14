# Six leads on the prime-field PDP census and certification lane

**Class.** Measurements and one proof on the prime-field point decomposition problem (PDP). No
operation count moves, no leaderboard row changes, and enumeration remains the charged oracle. The
protocol ([PROTOCOL.md](PROTOCOL.md)) was frozen before any data ([FREEZE.md](FREEZE.md)). Every
result sentence is `[pcc:unverified]`.

## Answer first

**Seven of seventeen preregistered predictions held, after independent validation corrected my tally
from eight ([ERRATA.md](ERRATA.md), E1). Of the six ideas, which all came from one discussion and are
all equally mine, three are now refuted: two by this wave's own data and one by a counting argument
that rules the idea out a priori. The surviving positive is a proof, not a measurement
[pcc:unverified].**

**Read [ERRATA.md](ERRATA.md) before the figures.** Validation reproduced every recomputable number
to the digit and could not break L2, but raised eleven errata, including one that is mine and
serious: the L4 encoder was appended to the instrument after the freeze and I did not disclose it.

| lead | held | outcome |
|---|---|---|
| L1 boundary scaling | 1 of 4 | the fourth-root reading is refuted and provably impossible; a cube-root form fits over this range |
| L2 negation symmetry | 3 of 3 | holds: 540 rows over 9 curves, zero violations |
| L3 proof complexity | 0 of 3 | all three fail on the frozen design; the ratio holds only on a post hoc controlled ladder, and the monotonicity failure is a single-seed artefact |
| L4 the encoding gap | 1 of 3 | naming the slope explains none of the gap; the test had little power over its own mechanism |
| L5 core reuse | 1 of 2 | holds, but the threshold was non-diagnostic: a random-subset null already gives 0.62 |
| L6 the quotient curve | 1 of 2 | the frame lane's isogeny advantage does not carry over |

![the six leads](six_leads.svg)

Left: every panel curve's boundary against the prime, with the panel medians, the counting bound, the
post hoc coverage model and the refuted fourth-root reading. Middle: the controlled proof-complexity
ladder. Right: the L4 comparison, measured against the band each prediction demanded.

## L1: the boundary width is not a fourth-root law, and could not have been

Item C measured the census boundary at 57 for one curve at p = 4093, and the lane's note gives 40 at
p = 1021. Those two points imply an exponent of 0.255, which matched the repository's own
coverage-regime rule and looked like a law. A panel of eight curves per prime at three primes kills
it [pcc:unverified].

| prime | panel boundaries | median | spread |
|---|---|---|---|
| 1021 | 24 to 42 | 33.0 | 0.27 |
| 4093 | 40 to 72 | 59.0 | 0.27 |
| 16381 | 80 to 116 | 89.5 | 0.20 |

P1a held, every curve has a finite boundary. P1b, P1c and P1d all failed: the fitted exponent is
0.36 against my band of 0.20 to 0.30, the median at the new prime is 89.5 against my predicted 78 to
85, and the curve-to-curve spread is 20 to 27 percent of the median against my band of under 15. The
boundary is substantially a property of the curve, so quoting one for a single curve says little
about the prime, and both published points sit inside their own panel's range.

**A second-reader review on the pull request then showed the fourth-root reading was not merely
unsupported but impossible.** At most two affine points lie over each abscissa, and the census takes
three strictly increasing abscissae below the width, so at most `8*C(B,3)` targets can ever be
covered. Full coverage needs `8*C(B,3)` to reach the group order, which by Hasse puts the first
full-coverage width at `Omega(p^(1/3))`. I reproduced the review's arithmetic exactly, including on
the repository's own M31 benchmark curve, where the fourth-root width of 216 can reach at most 0.617
percent of the targets [pcc:unverified]. The counting bound also holds against this wave's panels,
with a slack of 3.0 to 3.7 between the necessary width and the measured one.

What fits over this range, with no fitted constant, is the coverage estimate: a width-B factor base
holds about B points, triples with increasing abscissa number about B^3/6, and covering every one of
p points takes about p ln p sums, giving a boundary of about `(6 p ln p)^(1/3)`.

| prime | measured median | model | ratio |
|---|---|---|---|
| 1021 | 33.0 | 34.9 | 0.95 |
| 4093 | 59.0 | 58.9 | 1.00 |
| 16381 | 89.5 | 98.4 | 0.91 |

Within ten percent over a sixteen-fold range of primes, and its exponent agrees with the counting
bound. It is labelled **finite-range only**, as the review asks: three primes cannot establish an
asymptotic law, and the model is post hoc, written after the panels landed.

Also at the review's request, every boundary row is retained with its factor-base cardinality in
`cells/l1_boundary_censoring.json`, and each curve is classified. All 24 are interior transitions
with a zero miss-count observed inside the window, so none is right-censored at the window's end;
the concern is valid for the scanner in general and does not touch this data.

## L2: non-decomposability is invariant under negating the target

This is a proof, not a measurement. The factor base takes both square roots at each abscissa below
the width, so it is closed under negation; negation fixes the abscissa, so it preserves the strict
ordering; therefore if three factor-base points sum to a target, their negatives sum to its negation.
The non-decomposable set is a union of pairs together with the self-negative points, those with
y = 0.

Checked exhaustively on 9 curves at p = 4093 over widths 1 to 60, that is 540 rows: zero closure
violations in the non-decomposable set, zero in the census, and the residual count even in every row.
The odd count of 4,043 at width 10 on the fixture is explained exactly by its three two-torsion
points [pcc:unverified].

**Consequence**, stated as a consequence and not as a measurement: certifying one target of each
negation pair suffices, halving the certification work at any width.

**A correction to my own idea, recorded before the data:** this is a symmetry between cells, not
inside one. The target enters the formula as a constant, so it cannot be added to a single cell as a
symmetry-breaking predicate. The saving is in how many cells are run.

## L3: proof complexity, and a flaw in my own ladder

The first ladder took the first non-decomposable target at each width. That target changes as the
width grows, so width was confounded with target, and the core-lemma count rose and then fell. The
controlled ladder fixes one target that is non-decomposable at every width.

| width | clauses | core clauses | core lemmas | resolution steps |
|---|---|---|---|---|
| 10 | 48,510 | 23,047 | 42,307 | 1,131,051 |
| 20 | 53,730 | 31,616 | 80,464 | 3,966,091 |
| 30 | 58,950 | 34,803 | 106,838 | 6,396,454 |
| 40 | 63,126 | 40,020 | 163,381 | 12,307,746 |
| 50 | 71,478 | 45,382 | 286,766 | 27,406,316 |
| 57 | 75,654 | 46,224 | 268,551 | 27,735,554 |

P3a failed even controlled, with core lemmas dipping at the boundary width, but that failure is not
robust: validation re-ran the ladder under two further solver seeds and got strictly monotone ladders
both times, so the dip is a single-seed artefact and the protocol fixed no seed panel (ERRATA.md, E4)
[pcc:unverified]. Resolution steps are monotone on every seed.
P3c failed on the frozen design, at a spread of 12.8 against a limit of 10. It holds only on the
controlled ladder, at 4.6, and that ladder is not in the protocol, so it is post hoc (ERRATA.md, E1). P3b failed: fitting resolution steps against the prime at fixed width gives 0.14
against my band of 0.5 to 4.0, and the three points are not even monotone. That arm is confounded
in the same way, since each prime used a different curve and a different target, and a clean version
needs matched targets across primes, which this design does not provide.

## L4: naming the slope explains none of the gap

Item C's chain decides a cell in 5.4 s where the lane's record is 3,195 s, with only a 2.7-fold
difference in clause count. My hypothesis was that propagation distance, not formula size, carried
the difference, and that naming a slope per addition was the reason. I built a second encoder that
clears the slope's denominator instead, checked it against the census in both directions first, four
of four, and ran both on the identical cell.

| arm | clauses | time | conflicts | propagations per conflict |
|---|---|---|---|---|
| slope named | 53,730 | 5.11 s | 98,172 | 271 |
| slope cleared | 71,626 | 5.14 s | 74,846 | 353 |

P4a held, the sizes are within a factor of 1.33. P4b and P4c failed: I predicted at least five times
the time and five times the propagations per conflict, and got 1.006 and 1.30 [pcc:unverified]. The
sound reading is narrow, as validation notes: naming the slope rather than clearing its denominator
does not explain the gap. It is not a refutation of the propagation idea in general, because the
manipulation moved propagations per conflict by only 1.30 times and so had little power over the
very quantity the hypothesis is about (ERRATA.md, E8). What remains open is the membership encoding, the
bit-blasted arithmetic, the solver version, and the lane's Jacobian chain, which is a different
construction from either variant here.

## L5: the cores are mostly shared, but the control matters

Six non-decomposable targets at one width, each certified, each core extracted by the checker.
Median pairwise overlap, intersection over the smaller core, is 0.935, so P5a held on its band, but
the band could not discriminate: validation's random-subset null already gives 0.62, the same figure
measured on core lemmas rather than original clauses is 0.48, and the six targets are three negation
pairs, so part of the overlap is the symmetry L2 establishes (ERRATA.md, E6) [pcc:unverified]. The
control the protocol did not specify, added here, changes the reading: the six formulas are 0.998
identical, because they differ only in the target constants, so relative to that baseline the cores
are slightly **less** shared than the formulas they come from. Each core is half to two thirds of its
own formula and 93 percent common with the others, so most of the derivation is target-independent.
P5b failed: only about 30 percent of a summand's own clauses reach the core, so no whole membership
block appears in one.

As the review asks, this is **descriptive only**. Clause-set overlap neither certifies cross-target
proof reuse nor rules out amortisation at low overlap; a reuse claim would need semantic alignment
of the namespaces and its own checked proof.

## L6: the isogeny advantage does not carry over

The wave-7 frame study found that plain x-frames on the 2-isogenous curve cover more order-r targets
than on the base curve. The same question for the PDP census, over the panel at p = 4093, answers no.
P6a failed: the boundaries differ by at most 3 on only one of seven applicable curves, and they move
in both directions, higher on four and lower on two. P6b held: the quotient's miss-count at the base
boundary is not lower on a majority. A rational cyclic 2-isogeny needs a rational non-identity
2-torsion point, so one panel curve has none and is recorded as not applicable rather than failed;
no substitute was used for it.

This arm was reimplemented independently, with its own group law and census, and reproduced the Item
C fixture's figures exactly, which cross-checks the Rust census used everywhere else.

## What this wave does not show

- No asymptotic law. Three primes and eight curves each are a finite range, and the counting bound,
  not the fit, is what constrains the exponent.
- The curve panel is a deterministic recurrence, reproducible but not independent random replicates,
  and there is no replicate seed manifest. No paired performance claim is made here [pcc:unverified].
- L3's prime arm and the first L3 ladder are confounded, as described above.
- The cause of Item C's timing gap is still unisolated; L4 only rules out one mechanism.
- The encoder carries the Item C limitation: an UNSAT verdict is sound only for a target whose
  abscissa differs from every factor-base abscissa. The protocol claimed every cell here satisfies
  that and that the study checks it. Both were false: no code checks it and the L3 ladder uses
  targets with abscissa 2 and 5 at widths 10 and 20. Validation reports that no target is wrongly
  refuted on any cell used, so no figure changes (ERRATA.md, E3) [pcc:unverified].
- The instrument changed after the freeze for L4 alone, append-only, and was not disclosed at the
  time (ERRATA.md, E2). No CNF or proof hashes were retained for this wave's cells.

## Reproduction

```
cd research/prime_pdp_six_leads_20261214/tool && cargo build --release
T=target/release/pdp-six-leads
$T panel    4093 8 10 120           # L1 panel
$T boundary 4093 3493 1541 10 120   # L1 with every row retained
$T symmetry 4093 3493 1541 1 60     # L2
$T emit     4093 3493 1541 20 2415 3424 cs foldc out.cnf projective   # L4 second arm
python3 scripts/l6_quotient.py      # L6, an independent reimplementation
```

Solver and checker are the Item C binaries, hashes in `FREEZE.md`.

## Disclosures

No Conductor task, EKS run, S3 checkpoint, benchrec record, VALIDATION.json or pcc claim was
reachable from this runtime, and the shared knowledge base and lead atlas are unreachable. Runs were
taken on an otherwise idle 4-core container with no stronger isolation. The p = 1021 reference enters
L1 as an external number, measured with an emitter not in this repository on a curve whose
coefficients are not recorded here.

Sources checked: `research/prime_pdp_native_certification_20261213/`,
`research/notes/index-calculus/RESEARCH_PRIME_FIELD_PDP_SAT_SMT_CERTIFICATION.md`,
`research/curve25519_wave7_untried_20261122/L3_translated_involution/`, `docs/ACTIVE.md`, and the
second-reader review on pull request #8138.
