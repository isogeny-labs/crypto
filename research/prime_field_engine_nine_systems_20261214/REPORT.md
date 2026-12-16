# The repository engine on the nine `F_1019` coordinate systems

**Date:** 2026-12-16. Branch `opencode/prime-field-engine-nine-20261214`, PR #8341.
Protocol: [`PROTOCOL.md`](PROTOCOL.md), written before the first run. This closes
the open item of PR #8314. Every number is the author's own `[pcc:unverified]`.

## Result

The repository's Gröbner engine agrees with `msolve` on all nine systems: the
same status (inconsistent or not) and the same number of solutions in the prime
field on each. [pcc:unverified]

| System | msolve: solutions in `F_1019` | Engine: solutions | Agreement | Engine solving degree / degree reached | Engine field operations (top-level F4) | Engine wall (ms) | Input SHA-256 prefix |
|:--|:--|:--|:--|--:|--:|--:|:--|
| `edwards-affine-bilinear` | 2 | 2 | agree | 2 / 3 | 13752 | 11 | `2db998a6a3eb` |
| `edwards-y-semaev` | 2 | 2 | agree | 3 / 4 | 104 | 4 | `9f7850d3638f` |
| `montgomery-affine-slope` | 2 | 2 | agree | 2 / 3 | 3237 | 9 | `1c9757ff4654` |
| `montgomery-u-aa` | 2 | 2 | agree | 3 / 4 | 108 | 5 | `5deef6d9ecf2` |
| `montgomery-u-semaev` | 2 | 2 | agree | 3 / 4 | 108 | 5 | `5deef6d9ecf2` |
| `montgomery-u-unsatisfiable-control` | none (no solution) | none (inconsistent) | agree | 2 / 4 | 115 | 2 | `3702b50a369f` |
| `quotient-w-raw-norm` | 2 | 2 | agree | 3 / 16 | 300 | 5 | `3871be2fd020` |
| `quotient-w-squarefree` | 2 | 2 | agree | 3 / 4 | 108 | 5 | `70a952ddaf37` |
| `weierstrass-x-semaev` | 2 | 2 | agree | 3 / 4 | 108 | 5 | `4be75ec59992` |

- `montgomery-u-aa` and `montgomery-u-semaev` are the same file (same hash);
  the fixture manifest of PR #8314 marks the first as a duplicate. Both rows
  are kept so the count matches the nine inputs.
- The engine's `f4_fp::solve` (degree-bounded F4 with substitution) and the
  top-level `f4_fp::f4` saw the same parsed polynomials. Every solution the
  engine reports satisfies the system's own equations
  (`solutions_satisfy_equations: true` in each record).
- The engine's solving degree (2 or 3) is not comparable with the largest
  degree step `msolve` reported for these systems (5 to 16): the two programs
  run different algorithms, and the repository's engine substitutes variables
  during the run. No ratio is given.
- Wall time is a practicality note from a shared, loaded host, one thread on
  CPU 40.

## Reader check

Before the nine systems were read, the reader was checked on the 18 dense
systems of PR #8314 whose answer the repository has recorded
(`check/`): `f4_fp::f4` reports the unit ideal exactly on the four systems
`msolve` found inconsistent (`overdet_*`), and a basis of the recorded length
on each of the other 14 (11, 12, 17, 21, 29, 39, 60, 67, 76, 128, 205, 223,
426, 767). The pass condition of the protocol is met. The example's six unit
tests pass. [pcc:unverified]

While building this, the reader had two defects that its first tests did not
catch (a leading `+` on a term, and a sign that follows another term); both
were fixed and the tests were extended to cover them.

## Files

- `examples/prime_engine_nine_systems.rs`: the `msolve`-format reader and the
  two engine calls (SHA-256 `d80cdb150ab0f16e`…).
- `runs/`: the nine engine records. `check/`: the 18 reader-check records.
- `inputs/`, `inputs.sha256`, `msolve_answers.json`: from PR #8314, unchanged.

## Not done

- No comparison of solving degree or cost between the engine and `msolve`
  (different algorithms and units).
- No run at other sizes; the nine systems are all over `F_1019`.
- No benchmark record: this host has no cloud credentials, and the run reports
  no speed result.
