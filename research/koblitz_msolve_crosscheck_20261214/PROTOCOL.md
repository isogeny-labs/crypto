# Protocol: msolve 0.9.4 on the exported Boolean Koblitz decomposition systems

Written and committed before the first msolve run (2026-12-14, branch
`opencode/koblitz-msolve-crosscheck-20261214`, PR #8277, Conductor `T-806`).
This is an external cross-check required by `AGENTS.md` section 15. It is
descriptive: the result is what msolve answers on each exported system and
whether that agrees with the repository's own engine record. Wall time is a
practicality note only; no speed-up or algorithmic consequence is claimed.

## Question

For each Boolean decomposition system the repository already exports, does
`msolve` 0.9.4 finish, what solving degree does it report, what does it
answer, and does that agree with the result the repository's own engines
recorded for the same system?

## Systems

1. **Root systems, `n = 17`, eight targets.** The eight msolve inputs
   `root1.ms` … `root8.ms` (35 variables, 34 cubic generators plus the 35 field
   equations `x_i^2 + x_i`, characteristic 2) committed at
   `research/gb_cas_comparison_20261011/reports/run-20261011T1806Z/inputs-bool-n17/`.
   They are re-exported in this run by `examples/gb_cas_export.rs bool` from a
   node dump produced exactly as `research/gb_cas_comparison_20261011/run.sh`
   produces it (`KIC_F4_NODE_DUMP=<file> f6_ic_probe --a 1 --n 17 --dim 6
   --targets 8 --engines f4 --reps 1`). The SHA-256 of each re-exported file is
   compared with the committed file; msolve runs on the re-exported file if the
   hashes are equal, and otherwise on both, with the difference reported.
2. **Chained systems (the larger deciding cells).** Only through the existing
   exporter `examples/ic_next10_06_chain_export.rs`, which writes the chained
   `m`-summand Weil-descent system with field equations as an msolve input over
   GF(2) and selects its draw exactly as `dreg_ladder --unsat-index K` does.
   No new algebraic encoder is written. The cells are `m = 4, ell = 5` and
   `m = 5`; for each, the smallest `n` for which the exporter yields an
   unsatisfiable draw is used. If the exporter yields no such draw, or the
   export does not build, the cell is recorded as not attempted with the gap.

## Command and limits

- `msolve` 0.9.4 (`/usr/bin/msolve`, Debian package `msolve 0.9.4-2`), one
  thread, verbose level 2, through the machine's compute slice:
  `exp compute -- timeout 1800 msolve -f <input> -o <output> -v 2 -t 1`.
- Time limit: 30 minutes (1800 s) of wall time per system. A run that reaches
  the limit is recorded as "did not finish"; its partial verbose output is kept.
- Threads: one (`-t 1`), so every system is comparable with the others and with
  the single-threaded records of the earlier comparison.
- Each run writes `<system>.msolve_t1.out` (the basis msolve prints with `-o`)
  and `<system>.msolve_t1.log` (stdout and stderr, which carry the degree steps
  and matrix sizes). Nothing is overwritten; a rerun gets a new suffix.
- The machine is shared and not isolated, so the wall times are not used for
  any comparison; only the finishing state, the reported degree and the answer
  are read.

## Readings

- **Finished:** msolve exited with status 0 and printed a basis.
- **Solving degree:** the largest degree of a step in the verbose log. If the
  log reports the degree by another name, that name is quoted.
- **Answer:** a one-element basis `[1]` means the unit ideal, so the system has
  no solution; any other basis is reported with its length, and the number of
  solutions is read off its free variables.
- **Agreement:** for the root systems, against
  `research/gb_cas_comparison_20261011/reports/run-20261011T1806Z/raw/bool_n17_ours.jsonl`
  (`hit` of arm `f4`, the inherited F4, and of arm `f6p`, F6-IC, per target):
  `hit: false` must correspond to the unit ideal and `hit: true` to a
  non-trivial basis. For the chained systems, against the exact solution count
  the exporter prints and against any committed record of the same draw.

## Seeds policy

No new random input is generated and no new seed is chosen. Every input is a
frozen public fixture of the repository: the eight committed root systems, the
deterministic node dump of `f6_ic_probe` named above, and the chained draws
selected by `ic_next10_06_chain_export` with its documented default seed
(`20261006`) and unsatisfiable draw index 0. No seed manifest is required
under `isogeny-labs/experiment-seeds/v1`; the hashes of all inputs are
recorded.

## Success and stop conditions

The run is complete when every system has one of: a finished msolve answer
with its solving degree, or a recorded limit hit with the partial output kept.
A disagreement between msolve and the repository record on any system is
reported as such, not resolved by rerunning with other options.

## Sources checked (KB)

Revision `d47bbc4827ae4884b5df841f6110b2f2`, refreshed 2026-11-20,
`hybrid_current: false`. Queries: "msolve Boolean decomposition system Koblitz
cross-check", "msolve does not finish Gröbner basis binary Koblitz
decomposition negative", "gb_cas_export msolve input export", "inherited F4
versus msolve Koblitz decomposition oracle". Hits read:
`source:573af7cacb30f75ce8a23663984233c8`
(`crypto:research/notes/ecc2k130/m83_solver_matrix_20260927/RESULTS.md`),
`source:fd4810bc1bd06a6eca5bcc4222f32381` (`prog_groebner` paper section),
`source:3ba920b16f1fda56d5e85b66012f608f`
(`crypto:docs/session-logs/2026-10-29.md`, msolve 0.6.5 used as reference),
`source:d6a1186b61a04985b87e930cae476f05`
(`crypto:papers/ecdlp-index-calculus-program/sections/groebner.tex`). They
confirm that the earlier external comparison ran msolve 0.6.5 and kept only the
printed basis, without the verbose degree steps; this run adds those for
0.9.4 on the same committed inputs. Gap: the KB has no entry newer than
2026-11-20, so any later msolve run in this repository is not covered.
