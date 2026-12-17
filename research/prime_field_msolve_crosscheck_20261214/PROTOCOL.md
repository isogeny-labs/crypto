# Protocol: msolve on the exported prime-field polynomial systems

Written and committed before the first msolve run (2026-12-14, branch
`opencode/prime-field-msolve-crosscheck-20261214`, draft PR #8314, Conductor
`T-828`). This is the prime-field counterpart of the binary-curve cross-check
of PR #8277 (`research/koblitz_msolve_crosscheck_20261214/`), and it is an
external cross-check required by `AGENTS.md` section 15. It is descriptive:
the result is what msolve answers on each exported system and whether that
agrees with what the repository's own engine recorded for the same system.
Wall time is a practicality note only; no speed-up and no algorithmic
consequence is claimed. Every number is the author's own `[pcc:unverified]`.

## Question

For each prime-field polynomial system the repository already exports, does
`msolve` finish, what solving degree does it report, what does it answer, and
does that agree with the result the repository's own engine recorded for the
same system? Where the repository recorded no engine result for a system, the
report says so; none is inferred.

## Systems

The repository holds about 2,800 committed msolve inputs
(`git ls-tree -r origin/main | grep '\.ms$'`), spread over dozens of studies.
They cannot all be run under the limit below, so the systems are fixed here,
before the run, in four groups. No new encoder is written: every input comes
from an existing exporter or is a committed input file.

- **A. Coordinate systems (9).** Written by `examples/gb_cas_export.rs
  coordinate` from `ic_coordinate_degree::degree_cas_systems`: the
  deterministic `F_1019` order-251 fixture (`montgomery-u-semaev`,
  `montgomery-u-aa`, `weierstrass-x-semaev`, `montgomery-affine-slope`,
  `quotient-w-squarefree`, `quotient-w-raw-norm`, `edwards-y-semaev`,
  `edwards-affine-bilinear`, `montgomery-u-unsatisfiable-control`).
- **B. Dense random systems, standard cases (13).** Written by
  `examples/gb_cas_export.rs fp` (same generator and seeds as
  `f4_fp_bench`): the 13 cases of `FP_CASES`. The SHA-256 of each file is
  compared with the file of the same name committed at
  `research/gb_cas_comparison_20261011/reports/run-20261011T1806Z/inputs-fp/`.
- **C. Dense random systems, large cases (5).** The 5 cases of
  `FP_LARGE_CASES`, written by the same exporter with `GB_CAS_LARGE=1` and
  `GB_CAS_ONLY=<case>`.
- **D. One summation-polynomial system.** The committed file
  `research/unconditional_ic_fp_20261129/f4_vs_msolve/cg_b13_i0.ms`: the full
  `m = 3` Semaev decomposition system `S_4(X_1, X_2, X_3, x_R)` with
  `X_i^20 = 1` at `b = 13`, instance 0. It is the only committed msolve input
  of that study.

Groups A, B and C are the workloads of the exporter the task names; group D
is one representative of the summation-polynomial systems. The tower and
other summation-polynomial inputs (for example the PKM Kummer systems of
`research/ic_next10_20261014/03-pkm-degree/` and
`research/pkm_m3_n21_20261018/systems/`) are not run here; the reason is
recorded in the report under "Not attempted".

## Command and limits

- `msolve` at `/usr/bin/msolve` (Debian package version `0.9.4-2`; the
  binary's `--version` prints `0.11.0`; both are recorded, with the binary's
  SHA-256, in the run directory). One thread, verbose level 2, through the
  machine's compute slice:
  `exp compute -- timeout 1800 msolve -f <input> -o <output> -v 2 -t 1`.
- Time limit: 30 minutes (1800 s) of wall time per system. A run that reaches
  the limit is recorded as "did not finish"; its partial verbose output is
  kept.
- Threads: one (`-t 1`), for every system.
- Each run writes `<system>.msolve_t1.out` (the file written with `-o`) and
  `<system>.msolve_t1.log` (stdout and stderr, which carry the degree steps
  and matrix sizes). Nothing is overwritten; a rerun gets a new suffix.
- The machine is shared and not isolated, so wall times are not used for any
  comparison. Only the finishing state, the reported degree and the answer
  are read.

## Readings

- **Finished:** msolve exited with status 0 within the limit and wrote an
  output.
- **Solving degree:** the largest degree of a step in the verbose log, as in
  PR #8277. If the log reports the degree by another name, that name is
  quoted.
- **Answer:** a one-element basis `[1]` (printed by this msolve as `[-1]`)
  means the unit ideal, so the system has no solution over the algebraic
  closure; otherwise the basis length is reported, together with the number
  of solutions and the free variables msolve states in its log and output.
- **Agreement**, per group:
  - **A.** The repository has no committed engine result for these systems
    (`research/ic_coordinate_rosetta_20261127/degree_study/CAS_REPLAY.md`:
    "no native F4 or external CAS run in this continuation";
    `docs/session-logs/2026-12-03.md`: "No native degree-study run, external
    CAS run ... was performed"). The table therefore reads "no repository
    engine record" for every system of group A. Next to it, and labelled as
    such, stands the fixture's designed `expected_outcome`
    (`planted_solution` or `inconsistent`) from the exporter's manifest. That
    is a property of the constructed input, not an engine result, and a match
    with it is not reported as agreement with the repository's engine.
  - **B and C.** Against the repository's own engine `f4_fp`: the field
    `inconsistent` and `basis_len` of the JSON line the exporter prints for
    the case in this run (the exporter runs `f4_fp::f4` on the same system),
    and, for group B, also the committed record
    `research/gb_cas_comparison_20261011/reports/run-20261011T1806Z/raw/fp_ours_t1.round{1,2,3}.jsonl`.
    `inconsistent: true` must correspond to the unit ideal, and
    `inconsistent: false` to a basis of the same length.
  - **D.** Against `research/unconditional_ic_fp_20261129/f4_vs_msolve/`:
    its README records that the `f4_fp` and `msolve -g 2` bases have the same
    leading monomials on this instance. Agreement here means that msolve
    finishes with a non-trivial basis; the basis itself is not compared term
    by term in this run, and the report says so.

## Seeds policy

No new random input is generated and no new seed is chosen. Every input is a
frozen public fixture: the deterministic `F_1019` fixture of group A, the
dense cases of groups B and C, which the exporter regenerates from
`f4_fp_bench`'s fixed seeds, and the committed file of group D. No seed
manifest is required under `isogeny-labs/experiment-seeds/v1`; the SHA-256 of
every input file is recorded.

## Success and stop conditions

The run is complete when every system has one of: a finished msolve answer
with its solving degree, or a recorded limit hit with the partial output
kept. A disagreement between msolve and a repository record on any system is
reported as such, not resolved by rerunning with other options. A crash is
reported with its exit status and log; one rerun with `-g 2` (basis only) is
allowed to obtain the basis, and is labelled a departure from the command
above.

## Sources checked

**Knowledge base.** Revision `d47bbc4827ae4884b5df841f6110b2f2`, refreshed
2026-11-20T01:04:31Z, `hybrid_current: false`. Queries: "montgomery-u-semaev
coordinate degree system F_1019 Gröbner"; "msolve prime field summation
polynomial system no solution"; "gb_cas_export fp dense random systems
f4_fp_bench msolve"; "solving degree semaev summation polynomial prime field
negative result". Hit read: `source:3ba920b16f1fda56d5e85b66012f608f`
(`crypto:docs/session-logs/2026-10-29.md`), which records msolve 0.6.5 at
one thread as the reference for the `gb_cas_export fp` workloads. The other
hits were lead ledgers of `crypto-autoresearcher` with no data on these
systems. Gap: the index stops at 2026-11-20, so later msolve runs in this
repository are not covered by it; they were read from the repository instead.

**Repository.**

- `examples/gb_cas_export.rs` (header and `main`), the exporter.
- `research/gb_cas_comparison_20261011/`: the earlier external comparison on
  the group B inputs, msolve 0.6.5, which kept the printed basis but not the
  verbose degree steps.
- `research/ic_coordinate_rosetta_20261127/degree_study/{PROTOCOL.md,
  CAS_REPLAY.md}`: the group A inputs and the statement that no native or
  external solve is recorded for them.
- `research/unconditional_ic_fp_20261129/f4_vs_msolve/README.md`: the group D
  input and its recorded msolve run.
- `research/pkm_m3_n21_20261018/README.md` and
  `research/notes/index-calculus/PRIME_FIELD_IC_CLOSURE_20261112.md`: the
  tower systems' recorded multi-hour, inconclusive msolve runs.
- `research/koblitz_msolve_crosscheck_20261214/{PROTOCOL.md,REPORT.md}`: the
  format and the command of the binary-curve cross-check, reused here.
