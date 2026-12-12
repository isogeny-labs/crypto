# Recovery-gate closure plan: solver-side non-generic-staircase handling

Date: 2026-12-11. Written before reading any recovery-pass solver output.

## Objective and frozen mathematics

Close the instrumentation-only recovery gap in the 24 planted cells without changing their
mathematical systems. Bases, planted targets, direct membership presentation, polynomial inputs,
predictions, and matched arms are exactly those frozen in `PLAN_PLANTED.md`.

The first and primary recovery instrument is msolve's **`-d 4`** setting with **`-c 0`**. In msolve
0.9.4, `-d 4` requests all normal forms when a staircase is insufficiently generic, allowing the
multiplication-matrix/parametrization path to proceed before any genericity repair. Keeping `-c 0`
forbids variable reordering and random-linear-form introduction. Thus there is no variable-frame
change and no transformed ideal. All other options remain `-v 2 -t 1`; the original planted pass used
`-d 0`, which suppressed this post-Gröbner normal-form handling.

Run all 24 cells, including the 15 already recovered, under `-c 0 -d 4`. Raw files are stored in
`recovery_inputs/`, `recovery_logs/`, `recovery_outputs/`, and `recovery_time/`; earlier files are not
overwritten. Inputs must be byte-identical to `planted_inputs/`.

## Instrument checks and recovery

For every cell record:

- process status, solution-found and recovered flags;
- external and msolve wall time and peak RSS;
- maximum and complete F4 step-degree sequence;
- complete F4 matrix sequence, matrix work `sum(rows*columns)`, rows/zero reductions and pairs;
- whether the complete F4 degree sequence is identical to the original planted `-d 0` run;
- whether the complete F4 matrix sequence is identical, separately from the required degree check.

A degree-sequence change is an **instrument fault to report**, not a new algebraic result. Matrix
sequence changes are also reported even if degrees agree.

Since `-c 0 -d 4` leaves the variable frame untouched, no pullback is needed. `recovered=yes`
requires a completed nonempty msolve solution representation plus renewed exact Rust certification
that the planted x-tuple satisfies the **original input system** and that its signed points sum to
the original target R. The input bytes are also compared with the original planted input. Any empty
output, no-solution result, process failure, or remaining genericity failure gives recovery=no and
is reported by cell.

First-fall degree and field multiplications remain NA unless msolve prints them directly.

## Stop rule and verdict

The 1200-second timeout and 16-GiB address-space limit apply to every cell. No cell may exceed
20 minutes or 16 GiB; all attempts, including failures, are retained. No tuned mathematical rerun
is permitted. If `-d 4` does not close every gate, `RESULT.md` must identify the remaining cells and
failure text precisely; any further variable-frame approach requires its own documented map and
pullback verification.

If all 24 recover with unchanged degree sequences, the recovery gate is closed and the planted m=3
verdict becomes a completed successful-solve comparison. The frozen prediction remains no
map-specific degree or work advantage. Any actual degree difference or map-specific growing work
advantage would be reported rather than hidden by the recovery instrumentation.
