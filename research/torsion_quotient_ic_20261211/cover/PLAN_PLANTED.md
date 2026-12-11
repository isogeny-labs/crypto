# Planted-relation addendum: satisfiable cover cells

Date: 2026-12-11. Written after the original 24 random-target cells and before generating or reading
any planted-cell solver result. The original `PLAN.md`, inputs, logs, and outcomes remain unchanged.

## Purpose and prediction

The original fixed target had no map-arm decomposition, so those cells measured unsuccessful
attempts. This addendum tests whether a map-base advantage appears specifically on satisfiable
systems. The prediction remains **no map-specific degree or work advantage**. Satisfiability itself
may change degree trajectories, but any map advantage must survive the interval/random baselines
and the planted shape-matched control.

## Frozen cells, bases, and targets

Run the full Cartesian product `m=2,3`, `B=4,6,8`, arms `map,interval,random,control`: 24 new cells.
The three real arms use exactly the original base x-sets from `bases.tsv`, including both point
signs, and exactly the original direct membership polynomials `prod_(v in V)(x_i-v)` of degree B.
No auxiliary variables are introduced.

For each real `(m,B,arm)`, attach the canonical point `(x,y)` with the smaller square-root y to each
base x-fibre. Enumerate m-combinations of distinct base-fibre indices in lexicographic order and
select the first whose affine point sum is not O. Set

`R = P_1 + ... + P_m`.

Since `x(R)=x(-R)`, the planted x-tuple is a root of the original convention
`S_(m+1)(x_1,...,x_m,x(R))=0`. Record the selected indices, points, target, and exact group sum.
Targets necessarily vary by cell because each is planted in its own base.

### Satisfiable shape-matched control

The original control randomized every coefficient and therefore has no base-point relation that
could be planted or group-law verified. For the satisfiable control, use the map arm's planted
points, target, base, and **unchanged map membership polynomials**. Replace every nonzero
coefficient of the target-specialized map Semaev polynomial by a deterministic nonzero random field
element, then adjust one coefficient so that the polynomial vanishes at the planted x-tuple. Choose
the adjustment deterministically and reject an adjustment that would erase a monomial. Thus the
control has exactly the map cell's variables, equation degrees, and monomial supports and has a
planted rational root, but random Semaev coefficients apart from the one-root conditioning. It is a
**planted shape control**, distinct from the original all-random control.

## Validation and recovery gate

Before running a cell, Rust must certify:

- every planted point is on E and belongs to the stated original base;
- the selected x-coordinates are distinct and the affine sum equals the recorded R;
- the specialized Semaev polynomial and every membership polynomial vanish at the planted x-tuple;
- for the control, the conditioned random polynomial and all membership polynomials vanish there,
  and its support/degrees equal those of the map cell.

After msolve, record three separate flags:

1. `solution_found`: msolve completed without a genericity/other failure and returned a nonempty
   solution representation (not `[-1]`, not an empty output);
2. `planted_certified`: Rust re-verifies the planted input root and the signed group-law sum R;
3. `recovered`: both flags are true.

Because a completed msolve rational parametrization represents the input solution set, a certified
planted rational root is contained in that representation. `recovered=yes` does not claim that a
human-readable list of all coordinates was decoded. A no-solution result, empty output, or failed
parametrization gives `recovered=no`, even though the relation was planted.

## Solver protocol and metrics

Use the original protocol verbatim: installed `/usr/bin/msolve` 0.9.4, one thread,
`-v 2 -t 1 -c 0 -d 0`, no genericity repair, a 1200-second hard timeout, and a 16-GiB address-space
limit. No tuned rerun is allowed. New raw files go under `planted_inputs/`, `planted_logs/`,
`planted_outputs/`, and `planted_time/`; original raw files are not overwritten.

For every cell record status/exit code, solution-found and recovered flags, external and msolve wall
time, peak RSS, the full F4 step-degree sequence and maximum, F4 round count, every F4 matrix
row/column dimension, msolve's reported maximum matrix, pairs reduced, rows reduced, zero
reductions, GM criterion count, basis size/terms when printed, first-fall degree if directly
available (otherwise `NA`), and field multiplications if directly available (otherwise `NA`).

Produce matched map/interval/random/control ratios and all six pairwise arm comparisons at each
`(m,B)`, including equality of full degree and matrix sequences. Fit the same descriptive three-size
row-count and external-wall slopes as before, without treating them as asymptotic estimates.

## Falsifier, verdict, and stop rule

A satisfiable-cell positive requires a map degree/work advantage over both real baselines that
survives the completed planted control, has verified recovery, and grows over the size ladder. A
single matrix fluctuation, wall-time noise, a failed control, or a recovery failure is not positive.
The original unsuccessful-attempt verdict and the new satisfiable verdict will be reported
separately before the combined overall verdict.

No cell may exceed 20 minutes or 16 GiB. Every attempted cell, including timeout, memory, msolve,
genericity, parsing, or recovery failure, must appear in `RESULT.md` and the raw TSV. If a matched
control or baseline is unfinished, that pairwise cost conclusion is inconclusive rather than
positive. The Mumford/Cantor stretch remains subordinate and is not part of this addendum.
