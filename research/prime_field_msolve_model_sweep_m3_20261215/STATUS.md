# Status: attempted, not runnable as specified (2026-12-16)

The three-term export (`coordinate-sweep-m3` in `examples/gb_cas_export.rs`,
`src/cryptanalysis/ic_coordinate_degree_three_term.rs`) compiles but has not
produced an input for `msolve`. No measurement exists. [pcc:unverified]

What was run: the five base sizes of the protocol ladder at `p = 1019`
(`B = 2, 3, 4, 6, 8`).

| Base size | Outcome |
|:--|--:|
| 2, 3, 8 | pass the planted-solution check, then run for more than ten minutes on one core without writing a file |
| 4, 6 | stop at the enumeration check: `edwards-y-semaev: the planted solution does not satisfy the system` |

Two defects, neither fixed:

- The three-term equation for the model `edwards-y-semaev` is wrong as
  written. The protocol allows leaving that model out; the other models were
  not exported at these sizes because the check runs for all models first.
- A step after the planted-solution check is very slow for the sizes that
  pass it. Which function it is was not identified: `perf` cannot open
  events on this host.

The exporter source is committed as it stands so the work is not lost. The
task line in `docs/ACTIVE.md` stays open.

Next step: correct the `edwards-y` equation (or remove that model), find the
slow step, then export and run `msolve` on the ladder.
