# Pre-registered plan: cover-induced factor bases and decomposition cost

Date: 2026-12-11.  This file is written before generating or reading any experimental result.

## Question and hypothesis

Let `E/F_2003: Y^2 = X^3 + 1962 X^2 + 78 X = X(X-r1)(X-r2)` and let
`C: y^2 = (x^2-r1)(x^2-r2)(x^2-r3)`, with `r3=0` and `pi(x,y)=(x^2,y)`.
The only possible advantage relevant here is a cheaper decomposition algebra at matched
factor-base size and arity.  We test the cheapest decisive cell: the factor base induced on
`E` by the squaring map, not a genuine Mumford/Cantor system on `C`.

**Hypothesis.** At matched numbers of on-curve x-fibres and matched arity, the squaring/map-image
base gives no lower per-attempt constrained-Semaev solving cost than an interval or random base.
Any apparent drop in F4/msolve degree is expected to be a shared-factor/special-coefficient syzygy
(the A10 failure mode), not a reusable decomposition speedup.  The shape-matched random-system
control is therefore decisive for interpreting a degree drop.

## Frozen arms and presentations

`B` always denotes the number of distinct, non-2-torsion x-coordinates on `E`; the corresponding
point factor base contains both signs and has size `2B`.  All arms use exactly the same `B` and
the same target `R`.

1. **map**: scan `s=0,1,...` in `F_2003`, take `x=s^2`, discard duplicates, x-values not on `E`,
   and 2-torsion x-values, and stop at `B`.  Thus this is an actual on-curve image base for a
   canonical small set `S`.
2. **interval**: the lowest `B` non-2-torsion x-coordinates on `E` in integer representative order
   (a truncated `{x < threshold}` base after removing x-values with no point on `E`).
3. **random**: `B` distinct non-2-torsion on-curve x-coordinates sampled without replacement by a
   fixed-seed deterministic RNG.
4. **control**: a shape-matched random system paired with the map arm.  It has the same variables,
   equation count, equation degrees, and monomial supports; every nonzero coefficient is replaced
   by a deterministic random nonzero field coefficient (membership leading coefficients remain
   monic).  It has no curve, target, common-root, or factor-base coefficient structure.

The **primary membership presentation is direct** in every real arm:
`M_V(x_i) = prod_{v in V}(x_i-v)`, of degree `B`.  No auxiliary `s_i` and no equation `x_i=s_i^2`
are used.  This keeps variable count and membership degree identical across arms.  The control uses
the same direct presentation.  Base membership is by x-fibre; sign selection is not an algebraic
unknown, as in the usual x-only Semaev decomposition system.

The fixed target is selected deterministically before any solver run: find the first point `G` of
prime order 491 in the canonical point enumeration and set `R=[17]G`.  The same `R` is used in all
real cells.  Random-base and random-control seeds are fixed in the Rust source and raw metadata.

## Systems and validation

For arity `m`, the real system in `x_1,...,x_m` is

- `S_{m+1}(x_1,...,x_m,x(R)) = 0`, and
- `M_V(x_i)=0` for `i=1,...,m`.

Thus there are `m+1` equations in `m` variables.  `S_3` is
`(e2-b)^2-4(e1+a)(e3+c)`.  `S_4` is generated in Rust as the Sylvester resultant
`Res_X(S_3(x1,x2,X),S_3(x3,x4,X))`, expanded with exact arithmetic mod 2003, with any detected
repeated/common factor removed before use.  Its total and per-variable degrees are recorded.

Before trusting a system, the Rust harness must:

- verify all three 2-torsion roots and the cover equation/map on sample points;
- verify `S_3` and the expanded `S_4` on random group-law decompositions;
- for `S_4`, compare its x4 root set with the group-law fibre on random triples, including sign
  choices, rather than merely checking that a few known relations vanish;
- verify every membership polynomial has exactly its specified roots in `F_2003`;
- record polynomial degrees, monomial counts, base x-values, map preimages `S`, target, and seeds.

## Frozen ladder and execution rules

The primary ladder is the full Cartesian product

- `m = 2, 3`;
- `B = 4, 6, 8`;
- arms = map, interval, random, control.

This gives 24 attempted cells unless a cell is not generated because a validation gate fails; any
such event is reported.  There are no optional heavier cells in the primary verdict.  Each cell is
run once, single-threaded, with the same installed `/usr/bin/msolve` and the same options
(`-v 2 -t 1 -c 0 -d 0`; no genericity-induced extra variable).  The actual msolve version is
recorded (the environment reports 0.9.4, despite the initial 0.6.x description).

**Stop rule:** no solver cell may exceed 20 minutes wall time or 16 GiB address-space/RSS limit.
A timeout, memory failure, msolve failure, or non-generic-staircase exit is retained as an attempted
unfinished cell, never silently discarded.  Raw input, stdout/stderr, output (if any), resource
usage, and a row in the results table are retained for every attempt.  No cell is rerun with tuned
options for the primary comparison.

## Metrics (fixed before reading results)

For every cell record:

1. completion/status and msolve exit code;
2. wall time and peak RSS from `/usr/bin/time -v`;
3. every msolve F4 step degree, the **maximum step degree**, matrix row/column dimensions, numbers
   of pairs and other reported statistics available at verbosity 2;
4. first-fall degree **only if** it is directly identifiable from solver output or an independent
   exact Macaulay computation; otherwise `NA`, not guessed from the maximum degree;
5. input variable/equation counts, total and per-variable degrees, monomial counts, and direct
   membership degree `B`;
6. a deterministic parser version and the untouched raw logs, so that missing statistics remain
   distinguishable from zero.

The main cost statistics are wall time and the solver-reported matrix/step work at matched `(m,B)`.
Msolve does not promise a portable field-multiplication count; if none is printed, that metric is
`NA`.  Matrix dimensions are not converted into a fictitious exact multiplication count.

For a descriptive exponent, fit `alpha = slope(log(cost), log(B))` over completed cells of an arm
at fixed arity, separately for wall time and for any available work proxy.  The group meet-in-the-middle
reference at fixed arity is `B^(m-1)` (`alpha=1` at m=2 and `alpha=2` at m=3).  Algebraic wall time
and group operations are not claimed to have identical units; this is a falsifier screen, not a
proof of an asymptotic theorem.  Three toy sizes cannot establish an asymptotic exponent.

## Meter validation rule

A degree/time comparison is **validated only for cells whose shape-matched random control also
completes under the identical limits and yields nontrivial solver statistics**.  If the control is
absent, trivial without matrices, or unfinished while a real arm appears better, that comparison is
inconclusive and cannot support a speedup.  A real-arm degree drop accompanied by a comparable or
larger drop in the control is treated as a generic presentation/degree effect.  A drop unique to the
map arm is investigated for shared factors/common roots before any positive interpretation.

## Prediction and falsifier

**Prediction:** map has no consistent per-attempt advantage over both interval and random; maximum
step degrees and costs either match within toy-run noise or the apparent differences also occur in
the random control / arise from special shared-factor syzygies.  No map-arm exponent below the MITM
reference is expected.

**Falsifier (all conditions required):** at matched `(m,B)`, map has lower cost than both real
baselines; its fitted per-attempt exponent is below the corresponding MITM floor; the advantage
survives the completed shape-matched control and is not explained by shared factors or accidental
common roots; and the map/baseline cost ratio decreases as `B` grows.  A single faster small cell,
a degree-only drop, or a control timeout is not a falsifier.

## Verdict and fallback

- **Positive** only if the full falsifier survives the validated meter (toy-scale evidence would
  still not be an asymptotic claim).
- **Negative** if the primary completed cells and controls show no growing validated advantage.
- **Inconclusive** if heavy cells or failed controls prevent the required matched comparison.

If m=3 is too heavy, the frozen fallback is the complete m=2 degree/cost comparison for map,
interval, random, and control at B=4,6,8.  RESULT.md must state exactly which cells finished and
which metrics were unavailable.  The genuine genus-2 Mumford/Cantor stretch is subordinate and will
not be attempted unless the primary experiment and reporting are complete.
