# Result: no measured decomposition advantage from the cover-induced base

Date: 2026-12-11.  Pre-registration: `PLAN.md` (written before any solver output was read).

## Verdict

**Negative for the pre-registered toy-scale experiment.**  The squaring/map-image factor base
shows **no consistent, growing, validated per-attempt degree or cost advantage** over the interval
and random baselines and the shape-matched random-system control.  The barrier falsifier is not met.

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

## Files and reproduction

- `PLAN.md`: frozen hypothesis, cells, metrics, falsifier, and stop rule.
- `cover.rs`: exact arithmetic, polynomial/resultant generation, validation, runner, parser,
  relation diagnostic, and analysis.  No external crates.
- `validation.txt`, `bases.tsv`, `systems.tsv`: setup and validation records.
- `inputs/*.ms`, `logs/*.log`, `logs/*.status`, `time/*.time`, `outputs/*.out`: all raw cells.
- `results.tsv`: complete parsed per-cell metrics, including full step-degree sequences.
- `relation_counts.tsv`: post-run exact group-law diagnostic.
- `ratios.tsv`, `slopes.tsv`: matched ratios and descriptive slopes.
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
```

The runner refuses to overwrite existing cell logs.  The genuine genus-2 Mumford/Cantor stretch was
**not attempted**; the primary induced-base experiment is complete and did not justify displacing
it with the stretch.
