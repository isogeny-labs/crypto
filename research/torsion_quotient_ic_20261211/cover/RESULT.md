# Result: no measured decomposition advantage from the cover-induced base

Date: 2026-12-11.  Pre-registration: `PLAN.md` (written before any solver output was read).

## Overall verdict

**No measured cover-induced decomposition advantage in either regime.**  The regimes must be
distinguished:

- **Original random-target / unsuccessful-attempt cells:** negative; no map advantage.
- **Planted satisfiable m=2 cells:** negative, with **12/12 planted relations recovered and
  group-law verified**; map, interval, and random have identical full F4 degree/matrix sequences.
- **Planted satisfiable m=3 cells:** negative, with the recovery gate now closed.  The original
  `-c 0` rational parametrizations failed on non-generic staircases, but explicit reduced-GB recovery
  in the unchanged original variable frame recovered and group-law verified **all nine real planted
  relations** (and all three controls).  Complete F4 degree and matrix sequences are unchanged.

Thus the barrier falsifier is not met in either the unsuccessful or satisfiable regime.  All **24/24**
planted relations are now explicitly recovered; the earlier instrumentation-only inconclusive status
is superseded by the recovery-gate section below.  The detailed planted section follows the original
report below.

### Original random-target / unsuccessful-attempt verdict

**Negative for the pre-registered toy-scale experiment.**  The squaring/map-image factor base
shows **no consistent, growing, validated per-attempt degree or cost advantage** over the interval
and random baselines and the shape-matched random-system control.

The strongest simple statement is exact within these runs:

- at **m=2**, all four arms have identical maximum step degrees, F4 round counts, pair counts,
  row counts, and reported maximum matrix dimensions at every B;
- at **m=3**, map and interval have identical values of all those statistics at every B;
- the maximum step degree is the same in all four arms at every cell: **B+2 at m=2** and
  **B+8 at m=3** on this ladder;
- map/interval row-count ratio is **1.000 at every (m,B)**.  Map/control row-count ratios at m=3
  are **1.000, 0.8453, 0.9838** for B=4,6,8, so the small B=6 difference does not grow.

All six shape-matched controls completed and produced nontrivial F4 matrices.  Thus the degree/F4
meter is validated for every map/control comparison.  There is no map-specific degree drop to
attribute to the A10 shared-factor mechanism.

This is not an asymptotic impossibility proof.  It is a negative result on one curve, one fixed
target, three small base sizes, and the direct membership presentation specified below.

## Construction and validation actually performed

Curve and cover:

- `p=2003`, `E: Y^2=X^3+1962X^2+78X`, `#E=1964=4*491`.
- The ordered 2-torsion roots are `r1=2`, `r2=39`, `r3=0`.
- `C: y^2=(x^2-2)(x^2-39)x^2`, `pi(x,y)=(x^2,y)`.
- Forty sampled rational cover points map to `E` with zero mismatches.  The three roots are
  distinct and nonzero except for the intended `r3=0`, so the sextic is squarefree over the
  algebraic closure.

The target was frozen by the plan's deterministic rule: the first canonical order-491 generator is
`G=(1214,452)`, and `R=[17]G=(637,849)`, also of order 491.

Bases contain only on-curve, non-2-torsion x-fibres, with both point signs included.  Hence B
x-fibres means exactly `|F|=2B` points in every real arm.  The interval arm is the lowest B such
x-coordinates (equivalently `{x < 9}`, `{x < 17}`, `{x < 29}` on the allowed on-curve set for
B=4,6,8), not a raw set of integers including non-curve x-values.  The map arm scans small s and retains distinct `s^2`
that occur on `E`:

| B | map x-values | map preimages s |
|---|---|---|
| 4 | 4, 9, 16, 25 | 2, 3, 4, 5 |
| 6 | 4, 9, 16, 25, 49, 64 | 2, 3, 4, 5, 7, 8 |
| 8 | 4, 9, 16, 25, 49, 64, 81, 100 | 2, 3, 4, 5, 7, 8, 9, 10 |

The exact interval and random bases are in `bases.tsv`; random seeds are in `validation.txt` and
`cover.rs`.

**Membership presentation:** every real arm uses the direct polynomial
`prod_{v in V}(x_i-v)`, of degree B.  There are no auxiliary s-variables.  The control has exactly
the map arm's variable count, equation count, degrees, and monomial supports, with deterministic
random nonzero coefficients (membership polynomials remain monic).

Polynomial checks before solving:

- `S3`: total degree 4, per-variable degrees `(2,2,2)`, 11 monomials before target
  specialization; 999 random affine group-law decompositions checked, zero mismatches.
- `S4 = Res_X(S3(x1,x2,X),S3(x3,x4,X))`: total degree **12**, per-variable degrees
  `(4,4,4,4)`, **345 monomials** before target specialization and **125** afterward.  It was
  primitive-normalized in Rust.  Thirty-two exact univariate-slice gcd checks found no repeated
  factor.  It satisfied 1,000 random group-law decompositions and, more strongly, **100 exact
  generic x4-fibre comparisons** including all sign choices, with zero mismatches.
- Every real membership polynomial was evaluated over all of `F_2003` and had exactly its intended
  B distinct roots.

The independent `symbolic_check.py` is a symbolic check only, not part of the experiment
implementation.  Its optional multivariate finite-field gcd did not finish within 120 seconds and
was stopped (`symbolic_check.txt`); it is not used.  The completed Rust generic-slice checks and
group-law fibre tests are the validation used for the reported systems.

## Solver protocol and meter

Installed solver: **msolve 0.9.4** (the initial environment description said 0.6.x).  Every cell
used the frozen command options `-v 2 -t 1 -c 0 -d 0`, one thread, a 1200-second timeout, and a
16-GiB address-space limit.  No failed cell was rerun with genericity repair or tuned options.

Recorded for every cell: external and msolve wall time, peak RSS, every F4 step degree, every F4
matrix dimension in the raw log, selected pairs, msolve's reported maximum matrix, pairs reduced,
rows reduced, zero reductions, and GM criterion count.  `results.tsv` is the parsed summary;
`logs/`, `time/`, `inputs/`, and `outputs/` are the untouched per-cell records.

**Not measured:** msolve 0.9.4 does not print a first-fall degree or a portable count of field
multiplications.  Both are `NA`; no first-fall value was inferred from zero reductions or maximum
degree, and no multiplication count was fabricated from matrix dimensions.  The matrices below
are msolve's F4 matrices, not a separately constructed full Macaulay matrix.

## Every attempted cell

`dmax` is the maximum F4 step degree.  `matrix` is msolve's own `max. matrix data` entry;
independent maxima of round rows and columns, and all round dimensions, are in `results.tsv` and
the raw logs.  `pairs` and `rows` are msolve's `#pairs reduced` and `#rows reduced`.  Time is
msolve's reported overall elapsed seconds (0.01-second print resolution); peak RSS is from GNU
time in KiB.  Process exit status was 0 in every row, including the one explicitly unfinished row.

| m | B | arm | status | dmax | F4 rounds | matrix | pairs | rows | msolve s | peak KiB |
|---:|---:|---|---|---:|---:|---|---:|---:|---:|---:|
| 2 | 4 | map | no solution | 6 | 5 | 17 x 15 | 23 | 47 | 0.00 | 7488 |
| 2 | 4 | interval | no solution | 6 | 5 | 17 x 15 | 23 | 47 | 0.00 | 7424 |
| 2 | 4 | random | no solution | 6 | 5 | 17 x 15 | 23 | 47 | 0.01 | 7604 |
| 2 | 4 | control | no solution | 6 | 5 | 17 x 15 | 23 | 47 | 0.00 | 7608 |
| 2 | 6 | map | no solution | 8 | 7 | 21 x 27 | 39 | 79 | 0.00 | 7508 |
| 2 | 6 | interval | no solution | 8 | 7 | 21 x 27 | 39 | 79 | 0.00 | 7468 |
| 2 | 6 | random | no solution | 8 | 7 | 21 x 27 | 39 | 79 | 0.00 | 7516 |
| 2 | 6 | control | no solution | 8 | 7 | 21 x 27 | 39 | 79 | 0.00 | 7452 |
| 2 | 8 | map | no solution | 10 | 9 | 25 x 39 | 55 | 111 | 0.00 | 7556 |
| 2 | 8 | interval | no solution | 10 | 9 | 25 x 39 | 55 | 111 | 0.00 | 7460 |
| 2 | 8 | random | no solution | 10 | 9 | 25 x 39 | 55 | 111 | 0.00 | 7488 |
| 2 | 8 | control | no solution | 10 | 9 | 25 x 39 | 55 | 111 | 0.00 | 7496 |
| 3 | 4 | map | no solution | 12 | 10 | 62 x 125 | 187 | 375 | 0.00 | 7492 |
| 3 | 4 | interval | no solution | 12 | 10 | 62 x 125 | 187 | 375 | 0.00 | 7584 |
| 3 | 4 | random | no solution | 12 | 10 | 62 x 125 | 187 | 375 | 0.00 | 7480 |
| 3 | 4 | control | no solution | 12 | 10 | 62 x 125 | 187 | 375 | 0.00 | 7536 |
| 3 | 6 | map | no solution | 14 | 14 | 122 x 259 | 513 | 1027 | 0.01 | 7552 |
| 3 | 6 | interval | no solution | 14 | 14 | 122 x 259 | 513 | 1027 | 0.01 | 7436 |
| 3 | 6 | random | no solution | 14 | 14 | 122 x 259 | 513 | 1027 | 0.01 | 7536 |
| 3 | 6 | control | no solution | 14 | 14 | 162 x 259 | 607 | 1215 | 0.01 | 7500 |
| 3 | 8 | map | no solution | 16 | 62 | 198 x 498 | 480 | 973 | 0.02 | 7488 |
| 3 | 8 | interval | no solution | 16 | 62 | 198 x 498 | 480 | 973 | 0.02 | 7480 |
| 3 | 8 | random | **unfinished: non-generic staircase** | 16 | 67 | 521 x 524 | 571 | 1157 | 0.02 | 7428 |
| 3 | 8 | control | no solution | 16 | 18 | 187 x 499 | 492 | 989 | 0.04 | 7424 |

The single unfinished cell computed its Gröbner basis (basis size 3) but rational parametrization
reported `Staircase is not generic` and `Computation failed`; its output file is empty.  Its F4/GB
statistics are valid and reported, but its full solving cost is not.  Msolve returned process exit
0 despite this failure, so status was determined from the log, not the exit code alone.

No cell exceeded 0.062 seconds of external process wall time or 7,608 KiB peak RSS.  There were no
timeouts or memory-limit failures.

## Exact relation diagnostic and limitation

A post-run Rust group-law enumeration (`relation_counts.tsv`, not a pre-registered solver metric)
found zero unordered point decompositions of the fixed target in every real cell except
**m=3, B=8, random**, which has exactly one.  This is consistent with the 23 `No solution` outputs
and with the non-generic finite-solution staircase in the remaining cell.

Consequently, the map-arm measurements on this ladder are costs of unsuccessful decomposition
attempts (the usual outcome at these tiny bases), not a relation-positive map-arm output phase.
This limits the scope of the negative verdict; it does not conceal a map advantage, since map and
interval have identical F4 behavior and all controls completed.

## Descriptive exponents and falsifier check

Using `#rows reduced` as a solver-reported work proxy, log-log least-squares slopes over B=4,6,8
are:

| m | map | interval | random | control | MITM reference m-1 |
|---:|---:|---:|---:|---:|---:|
| 2 | 1.242513 | 1.242513 | 1.242513 | 1.242513 | 1 |
| 3 | 1.448350 | 1.448350 | 1.681827* | 1.497548 | 2 |

`*` includes GB work from the unfinished m=3/B=8 random parametrization.

The m=3 slopes are non-monotone toy-scale fits (map rows are 375, 1027, 973), not asymptotic
estimates.  Although some are numerically below the reference 2, the falsifier requires a map
advantage over **both** real baselines that survives the control and grows with B.  That fails
immediately: map equals interval everywhere, and map/control moves back toward 1 at B=8.
High-resolution external wall-time slopes are dominated by process startup and timer noise at
10–60 ms and are not evidence; they are retained in `slopes.tsv` for completeness.

## Satisfiable / planted-relation cells

The follow-up addendum `PLAN_PLANTED.md` was written before any planted solver output was generated
or read.  It adds 24 new cells at the same `(m,B)` and with the same arms, original bases, direct
membership polynomials, msolve 0.9.4 options, thread count, and resource limits.  Original cells and
raw outputs were not modified.

### Planting and correctness gate

For each real cell, the canonical smaller-y point was attached to each base x-fibre.  The first
lexicographic m-combination of distinct fibre indices with affine sum was selected, and the target
was set to `R=P_1+...+P_m`.  Because `x(R)=x(-R)`, this plants a root of the original x-only Semaev
convention.  For example, the nested map base uses `R=(225,1010)` at m=2 and `R=(1151,599)` at m=3
for every B.  All selected points, indices, and targets are in `planted_systems.tsv` and
`planted_validation.txt`.

The satisfiable control uses the map cell's planted points, target, and unchanged membership
polynomials.  Its target-specialized Semaev coefficients are random nonzero field elements with one
coefficient deterministically adjusted to make the planted x-tuple a root, preserving the exact
support and degrees.  This one-root conditioning is necessary: the original all-random control has
no base-point relation that could be planted.  The two control regimes are therefore not conflated.

All **24/24** planted inputs passed exact Rust certification: every planted point is on E and in the
stated base, the signed group sum equals R, and every input polynomial vanishes at the planted
x-tuple.  After solving, `solution_found=yes` requires a completed nonempty msolve solution
representation; `recovered=yes` additionally requires the independent planted-root and group-law
certificate.  A completed parametrization represents the whole input solution set, so it contains
the certified planted rational root.  No claim is made to have decoded all parametrization
coordinates by hand.

Recovery results:

- **m=2: 12/12 solution_found and recovered**, across map, interval, random, and control.
- **m=3 controls: 3/3 solution_found and recovered.**
- **m=3 real arms: 0/9 recovered under the frozen protocol.**  Every one computed a Gröbner basis
  (`size of basis 3`, `#terms in basis 14`) and then reported `Staircase is not generic` and
  `Computation failed`; output is empty and `solution_found=no`.  The planted relation remains
  mathematically certified, but it was not recovered by a completed msolve solution representation.
- Overall: **15/24 recovered**, 24/24 planted-certified.  There were no planted `No solution`
  results, timeouts, or memory failures.  All process exit codes were 0, including the nine explicit
  parametrization failures.

### Pairwise comparison

At **m=2**, map, interval, and random have identical full step-degree sequences and identical full
F4 matrix sequences at every B.  The planted control has the same degree sequence and maximum
matrix, with only two additional reduced rows and one additional reduced pair.  Values below are
`rows / zero reductions / pairs / matrix work`, where auxiliary matrix work is the sum of
`rows*columns` over F4 rounds (the final basis-reduction matrix is separately retained in the TSV).

| B | dmax, all arms | map = interval = random | planted control | map/control rows |
|---:|---:|---|---|---:|
| 4 | 6 | 46 / 12 / 22 / 899 | 48 / 12 / 23 / 911 | 0.958333 |
| 6 | 8 | 78 / 20 / 38 / 2409 | 80 / 20 / 39 / 2421 | 0.975000 |
| 8 | 10 | 110 / 28 / 54 / 4879 | 112 / 28 / 55 / 4891 | 0.982143 |

Thus there is no map advantage over either real baseline, and the small row difference against the
control moves toward one rather than growing.

At **m=3**, the maximum degree is again identical in every arm: 12, 14, 16 for B=4,6,8.  Map and
random have identical complete degree and matrix sequences at every size.  Map and interval are
identical at B=4,6; at B=8 their trajectories differ only in some final low-degree rounds, with
matrix work differing by 136 entries out of about 1.75 million.  Recovery is shown separately so
that the completed control cannot validate a full-cost claim for the unfinished real arms.

| B | arm | dmax | rounds | rows | zero red. | pairs | matrix work | recovered |
|---:|---|---:|---:|---:|---:|---:|---:|---|
| 4 | map = interval = random | 12 | 10 | 353 | 117 | 175 | 44962 | no (parametrization) |
| 4 | control | 12 | 10 | 377 | 124 | 187 | 45352 | yes |
| 6 | map = interval = random | 14 | 19 | 1053 | 326 | 525 | 497582 | no (parametrization) |
| 6 | control | 14 | 14 | 1215 | 402 | 606 | 291061 | yes |
| 8 | map = random | 16 | 67 | 1157 | 247 | 571 | 1753781 | no (parametrization) |
| 8 | interval | 16 | 67 | 1151 | 245 | 568 | 1753645 | no (parametrization) |
| 8 | control | 16 | 31 | 1677 | 423 | 835 | 1614262 | yes |

In particular, the smaller map row count against the control at B=6,8 is **not** a matrix-work
advantage: map's matrix work is larger at both sizes.  Combined with identical map/random behavior,
no map-specific degree or work drop survives.  Nevertheless, because the real m=3 parametrizations
failed, these are F4/Gröbner comparisons, not completed successful-solve cost measurements.

The descriptive row-count slopes are:

| m | map | interval | random | control | recovery qualification |
|---:|---:|---:|---:|---:|---|
| 2 | 1.260724 | 1.260724 | 1.260724 | 1.224851 | all recovered |
| 3 | 1.777158 | 1.770149 | 1.777158 | 2.201354 | all real arms unfinished at parametrization |

Auxiliary matrix-work slopes at m=3 are map 5.327837, interval 5.327733, random 5.327837, and
control 5.116251.  Three-point toy slopes and sub-second wall times are not asymptotic evidence;
the m=3 real row slopes in particular do not satisfy the recovery requirement for a positive.

### Every planted cell

The table gives msolve's reported maximum matrix, external high-resolution wall time, msolve wall
time, and peak RSS.  The **complete step-degree sequence and every F4 matrix dimension** for every
cell are in `planted_results.tsv`; all six pairwise arm comparisons, including full-sequence equality,
are in `planted_pairwise.tsv`.  First-fall degree and field multiplications remain `NA` because
msolve does not expose them.

| m | B | arm | status | recovered | dmax | rounds | max matrix | rows | zero red. | pairs | matrix work | ext s | msolve s | peak KiB |
|---:|---:|---|---|---|---:|---:|---|---:|---:|---:|---:|---:|---:|---:|
| 2 | 4 | map | finite | yes | 6 | 5 | 17 x 15 | 46 | 12 | 22 | 899 | 0.077672 | 0.010000 | 7440 |
| 2 | 4 | interval | finite | yes | 6 | 5 | 17 x 15 | 46 | 12 | 22 | 899 | 0.025046 | 0.000000 | 7328 |
| 2 | 4 | random | finite | yes | 6 | 5 | 17 x 15 | 46 | 12 | 22 | 899 | 0.026707 | 0.000000 | 7540 |
| 2 | 4 | control | finite | yes | 6 | 5 | 17 x 15 | 48 | 12 | 23 | 911 | 0.048005 | 0.000000 | 7520 |
| 3 | 4 | map | unfinished_nongeneric | no | 12 | 10 | 62 x 125 | 353 | 117 | 175 | 44962 | 0.056503 | 0.000000 | 7496 |
| 3 | 4 | interval | unfinished_nongeneric | no | 12 | 10 | 62 x 125 | 353 | 117 | 175 | 44962 | 0.035801 | 0.000000 | 7456 |
| 3 | 4 | random | unfinished_nongeneric | no | 12 | 10 | 62 x 125 | 353 | 117 | 175 | 44962 | 0.027644 | 0.000000 | 7364 |
| 3 | 4 | control | finite | yes | 12 | 10 | 62 x 125 | 377 | 124 | 187 | 45352 | 0.020984 | 0.000000 | 7424 |
| 2 | 6 | map | finite | yes | 8 | 7 | 21 x 27 | 78 | 20 | 38 | 2409 | 0.022407 | 0.000000 | 7408 |
| 2 | 6 | interval | finite | yes | 8 | 7 | 21 x 27 | 78 | 20 | 38 | 2409 | 0.024663 | 0.000000 | 7456 |
| 2 | 6 | random | finite | yes | 8 | 7 | 21 x 27 | 78 | 20 | 38 | 2409 | 0.026458 | 0.000000 | 7500 |
| 2 | 6 | control | finite | yes | 8 | 7 | 21 x 27 | 80 | 20 | 39 | 2421 | 0.025263 | 0.000000 | 7436 |
| 3 | 6 | map | unfinished_nongeneric | no | 14 | 19 | 307 x 310 | 1053 | 326 | 525 | 497582 | 0.038887 | 0.010000 | 7480 |
| 3 | 6 | interval | unfinished_nongeneric | no | 14 | 19 | 307 x 310 | 1053 | 326 | 525 | 497582 | 0.036961 | 0.010000 | 7404 |
| 3 | 6 | random | unfinished_nongeneric | no | 14 | 19 | 307 x 310 | 1053 | 326 | 525 | 497582 | 0.035736 | 0.010000 | 7456 |
| 3 | 6 | control | finite | yes | 14 | 14 | 162 x 259 | 1215 | 402 | 606 | 291061 | 0.033367 | 0.010000 | 7412 |
| 2 | 8 | map | finite | yes | 10 | 9 | 25 x 39 | 110 | 28 | 54 | 4879 | 0.030403 | 0.000000 | 7492 |
| 2 | 8 | interval | finite | yes | 10 | 9 | 25 x 39 | 110 | 28 | 54 | 4879 | 0.033563 | 0.000000 | 7400 |
| 2 | 8 | random | finite | yes | 10 | 9 | 25 x 39 | 110 | 28 | 54 | 4879 | 0.018656 | 0.000000 | 7556 |
| 2 | 8 | control | finite | yes | 10 | 9 | 25 x 39 | 112 | 28 | 55 | 4891 | 0.025355 | 0.010000 | 7572 |
| 3 | 8 | map | unfinished_nongeneric | no | 16 | 67 | 521 x 524 | 1157 | 247 | 571 | 1753781 | 0.075149 | 0.040000 | 7448 |
| 3 | 8 | interval | unfinished_nongeneric | no | 16 | 67 | 521 x 524 | 1151 | 245 | 568 | 1753645 | 0.160037 | 0.120000 | 7420 |
| 3 | 8 | random | unfinished_nongeneric | no | 16 | 67 | 521 x 524 | 1157 | 247 | 571 | 1753781 | 0.033610 | 0.020000 | 7528 |
| 3 | 8 | control | finite | yes | 16 | 31 | 439 x 437 | 1677 | 423 | 835 | 1614262 | 0.147521 | 0.120000 | 7428 |

No planted cell exceeded **0.160037 seconds** external wall time or **7,572 KiB** peak RSS.  The
20-minute/16-GiB stop rule was never approached.  No failed planted cell was rerun with genericity
repair or altered mathematical input.

**Satisfiable-regime verdict:** negative for completed m=2; no F4/Gröbner map advantage at m=3, but
inconclusive for full m=3 successful-solve cost because all nine real recovery gates fail.  Combined
with the original unsuccessful-attempt null, there is still no measured map-base speedup, while the
m=3 parametrization limitation is explicit.

## Files and reproduction

- `PLAN.md` and `PLAN_PLANTED.md`: frozen original and planted-relation protocols.
- `cover.rs`: original exact arithmetic, polynomial/resultant generation, validation, runner,
  parser, relation diagnostic, and analysis.  `planted.rs`: planted construction, conditioned
  control, recovery verification, runner, parser, and pairwise analysis.  No external crates.
- `validation.txt`, `bases.tsv`, `systems.tsv`: original setup and validation records.
- `inputs/*.ms`, `logs/*.log`, `logs/*.status`, `time/*.time`, `outputs/*.out`: original raw cells.
- `results.tsv`: original parsed metrics, including full step-degree sequences.
- `relation_counts.tsv`: original post-run exact group-law diagnostic.
- `ratios.tsv`, `slopes.tsv`: original matched ratios and descriptive slopes.
- `planted_systems.tsv`, `planted_validation.txt`: planted points, targets, supports, and certificates.
- `planted_inputs/`, `planted_logs/`, `planted_time/`, `planted_outputs/`: all 24 planted raw cells.
- `planted_results.tsv`: planted metrics, recovery flags, full degree sequences, and full matrix
  sequences.  `planted_pairwise.tsv`, `planted_ratios.tsv`, `planted_slopes.tsv`: matched analyses.
  `planted_table.md` and `planted_run_summary.txt` are generated audit summaries.
- `symbolic_check.py`, `symbolic_check.txt`: independent symbolic-check material; not used as an
  experiment implementation or solver.

From a clean copy of this directory:

```sh
rustc -O cover.rs -o cover
./cover generate
./cover run
./cover parse
./cover relations
./cover analyze
./cover planted-generate
./cover planted-run
./cover planted-parse
./cover planted-analyze
```

Both runners refuse to overwrite existing cell logs.  The genuine genus-2 Mumford/Cantor stretch was
**not attempted**.  The original primary run and all planted F4/Gröbner computations are complete;
the nine planted real m=3 rational parametrizations remain explicitly unfinished as documented.
