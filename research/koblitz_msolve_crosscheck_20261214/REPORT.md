# msolve 0.9.4 on the exported Boolean Koblitz decomposition systems

Cross-check against an external Gröbner engine, as `AGENTS.md` section 15
requires. Date 2026-12-14, branch `opencode/koblitz-msolve-crosscheck-20261214`,
PR #8277, Conductor `T-806`. Protocol: [`PROTOCOL.md`](PROTOCOL.md), written
and committed before the first run. Run directory (inputs, raw msolve output,
status): [`run-20261214T1128Z/`](run-20261214T1128Z/). Command to repeat it:
`exp compute -- bash research/koblitz_msolve_crosscheck_20261214/run.sh
target/release/examples <outdir> 1800`.

Every number below is from this session's own run and is unverified
`[pcc:unverified]`. Wall time is a practicality note, not a result: the host
is shared and the runs were not isolated. No speed-up and no algorithmic
consequence is claimed.

## Table

msolve 0.9.4 (`msolve 0.9.4-2 amd64`), `msolve -f <input> -o <output> -v 2 -t 1`,
one thread, 30-minute limit, on a shared AMD Threadripper PRO 9975WX.

| System | Variables | Finished | Solving degree it reports | Answer | Agreement with the repository's engine | Evidence |
|:--|--:|:--|:--|:--|:--|:--|
| `root1` | 35 | yes | 4 | no solution (unit ideal, output `[-1]`) | agrees: inherited F4 and F6-IC both `hit: false` | `run-20261214T1128Z/msolve/root1.msolve_t1.{log,out}` |
| `root2` | 35 | yes | 4 | no solution (`[-1]`) | agrees: both `hit: false` | `msolve/root2.msolve_t1.{log,out}` |
| `root3` | 35 | **default command: no, it crashed** (exit 139, twice); with `-g 2`: yes | 4 (F4 finished in every run) | with `-g 2`: a 40-element basis, so solutions exist; the list of solutions was not obtained | agrees: both `hit: true` | `msolve/root3.msolve_t1.log`, `root3.msolve_t1_rerun.log`, `root3.msolve_g2_t1.{log,out}` |
| `root4` | 35 | yes | 4 | no solution (`[-1]`) | agrees: both `hit: false` | `msolve/root4.msolve_t1.{log,out}` |
| `root5` | 35 | yes | 4 | no solution (`[-1]`) | agrees: both `hit: false` | `msolve/root5.msolve_t1.{log,out}` |
| `root6` | 35 | yes | 4 | no solution (`[-1]`) | agrees: both `hit: false` | `msolve/root6.msolve_t1.{log,out}` |
| `root7` | 35 | yes | 4 | no solution (`[-1]`) | agrees: both `hit: false` | `msolve/root7.msolve_t1.{log,out}` |
| `root8` | 35 | yes | 4 | no solution (`[-1]`) | agrees: both `hit: false` | `msolve/root8.msolve_t1.{log,out}` |
| `chain_m4_n6_l5` (`m = 4`, `ell = 5`, smallest cell) | 32 | yes | 4 | no solution (`[-1]`) | agrees: the exporter's exact solution count is 0 | `msolve/chain_m4_n6_l5.msolve_t1.{log,out}`, `chain_exports.jsonl` |
| `chain_m4_n13_l5` (`m = 4`, `ell = 5`, registered size) | 46 | **no**: 30-minute limit reached | 4 was still in progress | none | not decidable: no answer | `msolve/chain_m4_n13_l5.msolve_t1.log` (partial output kept) |
| `chain_m5_n6_l2` (`m = 5`, smallest cell) | 28 | yes | 4 | no solution (`[-1]`) | agrees: exact solution count 0 | `msolve/chain_m5_n6_l2.msolve_t1.{log,out}` |
| `chain_m5_n11_l2` (`m = 5`, registered size) | 43 | yes | 4 | no solution (`[-1]`) | agrees: exact solution count 0 | `msolve/chain_m5_n11_l2.msolve_t1.{log,out}` |

"Solving degree" is the largest degree in the verbose table of F4 rounds.
Largest matrices: about `60100 x 62600` for every root system, `9455 x 14059`
for `chain_m4_n6_l5`, `28088 x 32513` for `chain_m5_n11_l2`, and `187388 x
154177` for the last completed round of `chain_m4_n13_l5`.

Wall time, for practicality only: 37–52 s per finished root system, 93–105 s
for the two crashed `root3` runs, under 1 s and 1 s for the smallest chained
cells, 1 s for `chain_m5_n11_l2`, and the full 1800 s for `chain_m4_n13_l5`
(`run-20261214T1128Z/status.tsv`).

## What the table says

- **Root systems.** On the eight root systems msolve reports the same answers
  as the repository's engines: seven have no solution and `root3` has
  solutions. The agreement is with `hit` of arms `f4` and `f6p` in
  `research/gb_cas_comparison_20261011/reports/run-20261011T1806Z/raw/bool_n17_ours.jsonl`,
  and with the same verdicts from today's probe run
  (`run-20261214T1128Z/n17_probe_ours.jsonl`). [pcc:unverified]
- **`root3` crash.** With the protocol's command, msolve 0.9.4 exits with a
  segmentation fault (status 139) after its F4 rounds complete, at the step
  that prints "Staircase is not generic and too many normal forms need to be
  computed". It did so in both runs of the default command
  (`root3.msolve_t1.log`, `root3.msolve_t1_rerun.log`), and wrote no output
  file. The earlier comparison's command, which adds `-g 2` (print the reduced
  Gröbner basis and skip the parametrisation), finishes and prints a 40-element
  basis with free variables `x10`, `x12`, `x33`, `x35`
  (`root3.msolve_g2_t1.out`). So msolve's list of solutions for `root3` was
  not obtained on this machine with this version; its Gröbner basis was.
  [pcc:unverified]
- **Chained cells.** The smallest cells for `m = 4, ell = 5` and for `m = 5`,
  and the registered size for `m = 5`, are decided by msolve at degree 4 with
  no solution, in agreement with the exact solution count the exporter
  computes. The registered size for `m = 4, ell = 5` (`n = 13`, 46 variables)
  did not finish in 30 minutes; msolve was still reducing degree-4 matrices
  when the limit was reached, so this cell has no msolve answer here.
  [pcc:unverified]
- **Comparison with the earlier external run.** The committed record
  `research/gb_cas_comparison_20261011/` ran msolve 0.6.5 on the same eight
  input files and reports the unit ideal for seven systems and a non-trivial
  basis for `root3`; the answers in this run match it. That record kept only
  the printed basis, so this run adds the degree steps for the first time.
  [pcc:unverified]

## Inputs and their SHA-256

All files are in `run-20261214T1128Z/inputs/` (also `sha256sum.txt` there).
The eight `root*.ms` files are byte-identical copies of the committed inputs
`research/gb_cas_comparison_20261011/reports/run-20261011T1806Z/inputs-bool-n17/`
(35 variables, characteristic 2, 34 cubic generators and 35 field equations
`x_i^2 + x_i`).

| File | SHA-256 |
|:--|:--|
| `root1.ms` | `2e576d4207bbb53eeaf8e7132e693ff269b0bed67c7f2ef9d70916a1d41ad024` |
| `root2.ms` | `805ace13d15d82db6d545191b3e2928e5370ad7af2bdad1a68d2d719342621d7` |
| `root3.ms` | `26144e8f0266431cadef0e35e3099046ea9799e974aefd8a14f01307a3ebc3c7` |
| `root4.ms` | `5bae721f7657e92ee1aa5590023aac6df77c15020ba3908756526eb3df98b4a3` |
| `root5.ms` | `d102021dc6dacd8395939ca86e4751b9b1277f110b30424129f30e57c1079fcc` |
| `root6.ms` | `5cfbadca5fa01117dccfefc1127853fd2eecdb1981124c8f98293c44026d030b` |
| `root7.ms` | `e83a9fad3aa17fb5b22c0848540692bdf278841ff7ea45a91c767f6503ecc255` |
| `root8.ms` | `74f3dc874e0de4522cb6eb80d2e8e42a2b44a5808435c3c5490fe3c07d740f43` |
| `chain_m4_n6_l5.ms` | `525aed9bf16f392017ce76f0d4871165265121ba1404c5c3b4e827f0161ac6a1` |
| `chain_m4_n13_l5.ms` | `49cf074c770308013261b63d4eb1ed09887fc1976c01de910dcba4aa921f0f1e` |
| `chain_m5_n6_l2.ms` | `13ab4f760326e08fee9533308d0efcf76692c9f500f1f5c79023af371944fe82` |
| `chain_m5_n11_l2.ms` | `92d0a0804bc44337a0e82d530b7efb9137d32cbbb34d400254149b3996307fbc` |

The chained inputs were written by the existing exporter
`examples/ic_next10_06_chain_export.rs` (`--seed 20261006 --unsat-index 0`,
draws 204, 3, 0 and 0; `run-20261214T1128Z/chain_exports.jsonl`). No new
encoder was written. The msolve binary's hash is in
`run-20261214T1128Z/msolve_binary.sha256`.

![msolve 0.9.4 outcome per system](msolve_crosscheck.svg)

The same figure as PDF: [`msolve_crosscheck.pdf`](msolve_crosscheck.pdf) (made
with `rsvg-convert -f pdf` from the SVG; this host has no typesetting
toolchain, so the PDF holds the figure and its caption, not this report's
text).

## Reproducibility gap in the exporter

The protocol asked for the eight root systems to be re-exported by the current
`examples/gb_cas_export.rs bool` and compared with the committed files. The
re-export produced **no** root system (`run-20261214T1128Z/reexport_roots.jsonl`
is empty, `root_hash_compare.tsv` reads `none` for all eight). Cause, as
observed: the node dump of today's `f6_ic_probe --a 1 --n 17 --dim 6 --targets 8
--engines f4 --reps 1` holds 1,205 lines, and none is a system in which all 35
variables occur, which is the exporter's test for a root. The first reduced node
of each target now has fewer than 35 occurring variables, so the engine
specialises variables before its first reduction. The committed files from
2026-10-11 therefore remain the frozen workloads, and msolve ran on those. The
gap: `gb_cas_export bool` on the current probe output yields no system.

## Not attempted, and why

- **`chain_m4_n13_l5` beyond 30 minutes.** The protocol's limit was reached.
  A longer limit is a new run, not part of this protocol.
- **The list of solutions of `root3` from msolve.** The default command
  crashes; `-g 2` gives the basis only.
- **A benchmark record (`bench.record/v1`) and its S3 data.** This run reports
  no speed result, and this session has no AWS credentials, so
  `tools/benchrec.py` cannot upload raw data. The local
  `python3 tools/benchrec.py gate` fails on a progress report that predates
  this branch; the sparse gate (`tools/benchrec_sparse_gate.py --base
  origin/main`) also fails on an unchanged historical record
  (`benchmarks/records/20261105T0828Z-icb-large-prime-n53-s1-archive.json`).
  Both failures are inherited from the base and are not caused by this branch.
- **A resume checkpoint in S3.** No upload token
  (`~/.config/checkpoint/upload-token`) and no AWS credentials on this host.
- **Magma, FGb, Singular, OpenF4.** Outside this task, which is the msolve
  cross-check. Magma is not installed here.
- **A committed closure record for the exact chained draws.** The repository's
  closure study of `m = 4, ell = 5` at `n = 13`
  (`research/dreg_closure_m4_20261018/RESULTS.md`) measured other draws (seed
  20261016); it reports degree 4 on its four unsatisfiable draws, which is the
  degree msolve was working at here. The reference used in the table is the
  exact solution count the exporter prints for each draw.

## Seeds policy

No new random input and no new seed. The inputs are frozen public fixtures:
the eight committed root systems and the draws that
`ic_next10_06_chain_export` selects with its documented default seed.

## Sources checked (KB)

See the end of [`PROTOCOL.md`](PROTOCOL.md): revision `d47bbc4827ae`, refreshed
2026-11-20, four queries, four sources opened.

## Next step

Run `chain_m4_n13_l5` (and the other three unsatisfiable draws of that cell)
with a longer limit, for example two hours, so the registered `m = 4, ell = 5`
cell gets an msolve answer; and report the `root3` segmentation fault upstream
to msolve with the input file and log.
