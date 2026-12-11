# Built-in genericity repair after the -d4 recovery pass

Date: 2026-12-11. Written after the `-c0 -d4` pass and before reading any `-c2` solver output.

The `-c0 -d4` pass preserved all 24 complete F4 degree and matrix sequences but left the same nine
real planted m=3 cells unfinished. The next solver-side instrument is msolve 0.9.4's documented
**`-c 2`**: if the staircase is insufficiently generic, msolve may change variable order and then
add a random linear form with a new, DRL-smallest variable. This is the repair explicitly requested
by the prior failure logs. `-d 4` remains enabled. No mathematical input, base, target, membership
polynomial, prediction, or arm is changed.

Run all 24 byte-identical planted inputs with `-v 2 -t 1 -c 2 -d 4` under the same 1200-second and
16-GiB limits. Store raw files under `genericity_inputs/`, `genericity_logs/`, `genericity_outputs/`,
and `genericity_time/`; do not overwrite earlier passes.

For each cell record recovery, maximum and full F4 degree sequence, full matrix sequence and matrix
work, rows/zero reductions, pairs, wall time, and RSS. Compare complete F4 degree and matrix sequences
with both the original planted run and the `-d4` run. Any degree change is an instrument fault and is
reported, not interpreted as an algebraic improvement.

No user-defined linear change is applied. Msolve's own diagnostic and output variable list are retained
so any internal reorder/added variable is visible. Recovery requires a completed nonempty solution
representation and renewed exact Rust certification that the planted x-tuple satisfies the original
byte-identical system and its signed points sum to the original R. If msolve uses an internal frame,
its completed output is accepted only as a representation mapped back to the named original variables;
the original-system certificate is the pullback correctness gate. Empty output, explicit failure, or
a missing/changed original-variable representation gives recovery=no.

If all cells recover with unchanged F4 degree sequences, the recovery gate is closed. Otherwise the
remaining cells and exact diagnostics are reported. First-fall and field multiplications remain NA
unless directly printed.
