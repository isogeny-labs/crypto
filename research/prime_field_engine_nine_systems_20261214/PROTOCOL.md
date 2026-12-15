# Protocol: the repository engine on the nine `F_1019` coordinate systems

Written and committed before the first engine run (2026-12-14, branch
`opencode/prime-field-engine-nine-20261214`, draft PR #8341, Conductor `T-861`).
It closes the open item of PR #8314
(`research/prime_field_msolve_crosscheck_20261214/REPORT.md`, "Next step"):
msolve answered all nine coordinate systems of group A, and the repository
had no engine result to compare them with. This run produces that result.
The study is descriptive. Every number is the author's own `[pcc:unverified]`.
Wall time is a practicality note on a shared host; no speed-up and no
algorithmic consequence is claimed.

## Question

For each of the nine coordinate systems, what does the repository's own
Gröbner engine answer, does it agree with the answer msolve gave on PR #8314,
and what did the engine spend in its counted unit?

## Systems

The nine `.ms` files of PR #8314's run directory
(`run-20261214T2216Z/coordinate/`), copied byte for byte into
[`inputs/coordinate/`](inputs/coordinate/) and checked against the SHA-256
values in that run's `inputs.sha256`
([`inputs.sha256`](inputs.sha256)). msolve is not run again: its answers are
copied from that run's `reduced.jsonl` into
[`msolve_answers.json`](msolve_answers.json) without change.

`montgomery-u-aa.ms` and `montgomery-u-semaev.ms` have the same SHA-256
(`5deef6d9…c7c2`); the fixture manifest of PR #8314 marks `montgomery-u-aa`
as `duplicate_of: montgomery-u-semaev`. Both are run, and the report says so.

## Engine and command

- Engine: `crypto_lib::cryptanalysis::f4_fp::solve` (degree-bounded F4 with
  substitution), the reference the SAT cross-check of PR #8312 used, called
  as `examples/prime_engine_nine_systems.rs` does: grevlex, degree bound 60,
  `with_budget(30 min)`. The same example also calls the top-level
  `f4_fp::f4` once per system to record the basis length, the solving degree
  and the largest matrix. Both calls see the same parsed polynomials.
- Input: the `.ms` text file. No library function reads that format, so the
  example carries a reader (section "Reader").
- One thread (`RAYON_NUM_THREADS=1`, `OMP_NUM_THREADS=1`), started through
  `exp compute -- taskset -c <one CPU outside 0-3,32-35> …`.

## Reader and its check

The reader parses the msolve input grammar as the exporter writes it
(`examples/gb_cas_export.rs`, `write_msolve`): a variable list, the modulus,
then polynomials of `c*x^e*y*…` terms joined by `+` or `-`, separated by
`,`. It is checked in two ways before the nine systems are read:

1. Unit tests (`cargo test --release --example prime_engine_nine_systems`).
2. The 18 dense systems of groups B and C of PR #8314, whose answer the
   repository has recorded: files copied into `check/recorded/` by hash, run
   through the same reader and `f4_fp::f4`. Pass condition: `f4_fp::f4`
  reports the unit ideal exactly on the four systems msolve found
  inconsistent and a basis of the length msolve reported on each other one
  (lengths 11, 29, 76, 12, 21, 39, 67, 128, 223, 17, 205, 426, 767, 60).
  If this fails, the reader is wrong and no result on the nine systems is
  reported until it is fixed.

## Cost unit

The engine's counted unit is `field_ops`, the `F_p` multiplications of row
reduction summed over the F4 runs of the substitution tree (`SolveReport`).
Also recorded: `f4_runs`, `solving_degree`, `degree_reached`, `max_rows`,
`max_cols`, and the top-level basis length. Wall time (`ms`, and the shell's
`time`) is a note.

## Outcomes

- **Agree.** The engine reports the unit ideal where msolve reported no
  solution, or the same number of solutions in the prime field as msolve.
- **Disagree.** Any other combination. Reported as such with both answers;
  nothing is adjusted to make them agree.
- **Undetermined.** The engine returns `Undetermined` or `timed_out` within
  the 30-minute limit. Recorded as "no engine answer", not as agreement or
  disagreement.

## Verification of solutions

Each solution the engine reports is substituted into the polynomials parsed
from the system's own input file by the example's own evaluator, which does
not call the engine's `eval`; a solution is kept only if every polynomial
vanishes. The example prints each solution, so the points can be compared
with msolve's points from PR #8314.

## Stop conditions

- The limit is 30 minutes per system; a system past it is "undetermined".
- A reader-check failure stops the run (above).
- A run that crashes or is killed is recorded with its exit status and not
  rerun at a higher limit.

## Not attempted

- A timing comparison with msolve. The msolve run and this run were not
  isolated or paired, and this protocol claims no speed result.
- A term-by-term comparison of the two bases. Only the basis length and the
  solution sets are compared.

## Sources checked (KB)

`kb_status`: revision `d47bbc4827ae`, refresh 2026-11-20, ready. Queries
`f4_fp engine coordinate systems F_1019 msolve cross-check` and
`gb_cas_export coordinate planted solution native F4 run` (repo `crypto`).
The useful hit is `source:d6a1186b61a04985b87e930cae476f05`
(`crypto:papers/ecdlp-index-calculus-program/sections/groebner.tex`): it
names `f4_fp` as the engine the repository compares with msolve, which is
the engine used here. Repository records read: PR #8314's `REPORT.md` and
`PROTOCOL.md`, PR #8312's `examples/prime_field_sat_cnf.rs`,
`research/ic_coordinate_rosetta_20261127/degree_study/CAS_REPLAY.md` as cited
by PR #8314.
