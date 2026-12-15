# msolve on the exported prime-field polynomial systems

Cross-check against an external Gröbner engine, as `AGENTS.md` section 15
requires: the prime-field counterpart of #8277
(`research/koblitz_msolve_crosscheck_20261214/`). Date 2026-12-14, branch
`opencode/prime-field-msolve-crosscheck-20261214`, PR #8314, Conductor `T-828`.
Protocol: [`PROTOCOL.md`](PROTOCOL.md), written and committed before the first
run. Run directory (inputs, raw msolve output, status):
[`run-20261214T2216Z/`](run-20261214T2216Z/).

Every number below is from this session's own run and is unverified
`[pcc:unverified]`. Wall time is a practicality note, not a result: the host is
shared and the runs were not isolated. No speed-up and no algorithmic
consequence is claimed.

**msolve version.** `/usr/bin/msolve` is the Debian package `msolve 0.9.4-2`;
the binary's `--version` and help banner print `0.11.0`. Both are recorded in
`run-20261214T2216Z/msolve_binary.sha256` with the binary's SHA-256
(`d4ac0375…58d249`). This report says "msolve" and means that binary.

## Table

msolve, `msolve -f <input> -o <output> -v 2 -t 1`, one thread, 30-minute limit
per system, on a shared AMD Threadripper PRO 9975WX. "Largest degree step" is
the largest degree in the verbose table of F4 rounds, as in #8277; "F4 rounds"
counts the lines of that table, which for one system includes the rounds of the
signature-based F4 it tries before handing over to F4. "Basis F4 computed" is
the `size of basis` the log reports for the Gröbner basis F4 computed. The
table is written by `examples/prime_msolve_crosscheck_reduce.rs` from
[`reduced.jsonl`](run-20261214T2216Z/reduced.jsonl), except the last row.

| System | Field; variables x equations | Finished | Largest degree step (F4 rounds) | Basis F4 computed | msolve's answer | Agreement with the repository's record |
|:--|:--|:--|:--|:--|:--|:--|
| `edwards-affine-bilinear` | F_1019; 7 x 9 | yes | 5 (8) | 7 | 2 solutions in the prime field (degree of ideal 2); every one satisfies the input equations | no repository engine record. Designed outcome of the fixture: `planted_solution` (a property of the input, not an engine result) |
| `edwards-y-semaev` | F_1019; 2 x 3 | yes | 5 (2) | 2 | 2 solutions in the prime field (degree of ideal 2); every one satisfies the input equations | no repository engine record. Designed outcome of the fixture: `planted_solution` (a property of the input, not an engine result) |
| `montgomery-affine-slope` | F_1019; 5 x 7 | yes | 6 (4) | 5 | 2 solutions in the prime field (degree of ideal 2); every one satisfies the input equations | no repository engine record. Designed outcome of the fixture: `planted_solution` (a property of the input, not an engine result) |
| `montgomery-u-aa` | F_1019; 2 x 3 | yes | 5 (2) | 2 | 2 solutions in the prime field (degree of ideal 2); every one satisfies the input equations | no repository engine record. Designed outcome of the fixture: `planted_solution` (a property of the input, not an engine result) |
| `montgomery-u-semaev` | F_1019; 2 x 3 | yes | 5 (2) | 2 | 2 solutions in the prime field (degree of ideal 2); every one satisfies the input equations | no repository engine record. Designed outcome of the fixture: `planted_solution` (a property of the input, not an engine result) |
| `montgomery-u-unsatisfiable-control` | F_1019; 2 x 3 | yes | 5 (5) | 1 | no solution (unit ideal, `[-1]`) | no repository engine record. Designed outcome of the fixture: `inconsistent` (a property of the input, not an engine result) |
| `quotient-w-raw-norm` | F_1019; 2 x 3 | yes | 16 (4) | 2 | 2 solutions in the prime field (degree of ideal 2); every one satisfies the input equations | no repository engine record. Designed outcome of the fixture: `planted_solution` (a property of the input, not an engine result) |
| `quotient-w-squarefree` | F_1019; 2 x 3 | yes | 5 (2) | 2 | 2 solutions in the prime field (degree of ideal 2); every one satisfies the input equations | no repository engine record. Designed outcome of the fixture: `planted_solution` (a property of the input, not an engine result) |
| `weierstrass-x-semaev` | F_1019; 2 x 3 | yes | 5 (2) | 2 | 2 solutions in the prime field (degree of ideal 2); every one satisfies the input equations | no repository engine record. Designed outcome of the fixture: `planted_solution` (a property of the input, not an engine result) |
| `cubic_n3_p29` | F_29; 3 x 3 | yes | 8 (5) | 11 | 1 solutions in the prime field (degree of ideal 27); every one satisfies the input equations | agrees: `f4_fp` records a basis of the same length (11) |
| `cubic_n4_p31` | F_31; 4 x 4 | yes | 10 (7) | 29 | 2 solutions in the prime field (degree of ideal 81); every one satisfies the input equations | agrees: `f4_fp` records a basis of the same length (29) |
| `cubic_n5_p31` | F_31; 5 x 5 | yes | 12 (9) | 76 | 1 solutions in the prime field (degree of ideal 243); every one satisfies the input equations | agrees: `f4_fp` records a basis of the same length (76) |
| `overdet_n10_m15_p65521` | F_65521; 10 x 15 | yes | 5 (3) | 1 | no solution (unit ideal, `[-1]`) | agrees: `f4_fp` records `inconsistent: true` |
| `overdet_n12_m24_p65521` | F_65521; 12 x 24 | yes | 4 (2) | 1 | no solution (unit ideal, `[-1]`) | agrees: `f4_fp` records `inconsistent: true` |
| `overdet_n6_m9_p101` | F_101; 6 x 9 | yes | 4 (2) | 1 | no solution (unit ideal, `[-1]`) | agrees: `f4_fp` records `inconsistent: true` |
| `quad_n4_p31` | F_31; 4 x 4 | yes | 6 (4) | 12 | 2 solutions in the prime field (degree of ideal 16); every one satisfies the input equations | agrees: `f4_fp` records a basis of the same length (12) |
| `quad_n5_p31` | F_31; 5 x 5 | yes | 6 (4) | 21 | 2 solutions in the prime field (degree of ideal 32); every one satisfies the input equations | agrees: `f4_fp` records a basis of the same length (21) |
| `quad_n6_p65521` | F_65521; 6 x 6 | yes | 8 (6) | 39 | 1 solutions in the prime field (degree of ideal 64); every one satisfies the input equations | agrees: `f4_fp` records a basis of the same length (39) |
| `quad_n7_p65521` | F_65521; 7 x 7 | yes | 9 (7) | 67 | 2 solutions in the prime field (degree of ideal 128); every one satisfies the input equations | agrees: `f4_fp` records a basis of the same length (67) |
| `quad_n8_p65521` | F_65521; 8 x 8 | yes | 10 (8) | 128 | 2 solutions in the prime field (degree of ideal 256); every one satisfies the input equations | agrees: `f4_fp` records a basis of the same length (128) |
| `quad_n9_p65521` | F_65521; 9 x 9 | yes | 11 (9) | 223 | 2 solutions in the prime field (degree of ideal 512); every one satisfies the input equations | agrees: `f4_fp` records a basis of the same length (223) |
| `quart_n3_p31` | F_31; 3 x 3 | yes | 11 (7) | 17 | 2 solutions in the prime field (degree of ideal 64); every one satisfies the input equations | agrees: `f4_fp` records a basis of the same length (17) |
| `cubic_n6_p65521` | F_65521; 6 x 6 | yes | 14 (11) | 205 | 0 solutions in the prime field (degree of ideal 729 over the algebraic closure) | agrees: `f4_fp` records a basis of the same length (205) |
| `overdet_n14_m28_p65521` | F_65521; 14 x 28 | yes | 4 (6) | 1 | no solution (unit ideal, `[-1]`) | agrees: `f4_fp` records `inconsistent: true` |
| `quad_n10_p65521` | F_65521; 10 x 10 | yes | 12 (10) | 426 | 0 solutions in the prime field (degree of ideal 1024 over the algebraic closure) | agrees: `f4_fp` records a basis of the same length (426) |
| `quad_n11_p65521` | F_65521; 11 x 11 | yes | 13 (11) | 767 | 2 solutions in the prime field (degree of ideal 2048); every one satisfies the input equations | agrees: `f4_fp` records a basis of the same length (767) |
| `quart_n4_p65521` | F_65521; 4 x 4 | yes | 14 (10) | 60 | 1 solutions in the prime field (degree of ideal 256); every one satisfies the input equations | agrees: `f4_fp` records a basis of the same length (60) |
| `cg_b13_i0` | F_5701; 3 x 4 | yes | 29 (396) | 1 | no solution (unit ideal, `[-1]`) | The repository's record for this file states no solution count. It lists the same largest matrix for msolve, `679 x 3055`, and a passed leading-monomial gate against `f4_fp` on this instance (`research/unconditional_ic_fp_20261129/f4_vs_msolve/README.md`). msolve's trace here matches that record; its answer was not compared with a recorded answer. |

Evidence for every row: `run-20261214T2216Z/msolve/<system>.<run>.{log,out}` and
`run-20261214T2216Z/msolve/status.tsv`. The run is `msolve_t1` for every system
except the five of group C, which are `msolve_t1_rerun` (see "Void attempts").

![Largest degree step per system](msolve_prime_field.svg)

The same figure as PDF: [`msolve_prime_field.pdf`](msolve_prime_field.pdf) (made
with `rsvg-convert -f pdf` from the SVG; this host has no typesetting
toolchain, so the PDF holds the figure, not this report's text).

## What the table says

- **All 28 systems finished**, none near the limit. The longest run took 0.7 s
  of wall time (`quad_n11_p65521`), the `m = 3` Semaev system 0.5 s, and every
  other system under 0.3 s (`run-20261214T2216Z/msolve/status.tsv`).
  [pcc:unverified]
- **Dense random systems (groups B and C, 18 systems).** msolve agrees with the
  repository's engine `f4_fp` on all 18: the four overdetermined systems have
  the unit ideal where `f4_fp` records `inconsistent: true`, and the other
  fourteen have a basis of exactly the length `f4_fp` records. For the 13
  standard cases the `f4_fp` fingerprints printed by today's export equal those
  of the committed record
  (`research/gb_cas_comparison_20261011/reports/run-20261011T1806Z/raw/fp_ours_t1.round{1,2,3}.jsonl`)
  in all three rounds, and the 13 input files are byte-identical to the
  committed ones (`run-20261214T2216Z/fp_hash_compare.txt` is empty).
  [pcc:unverified]
- **What "agrees" does and does not mean.** It means equal status (unit ideal
  or not) and equal basis length. The two bases were not compared term by term:
  the repository's record keeps a fingerprint of its own basis, not its terms.
  [pcc:unverified]
- **Coordinate systems (group A, 9 systems).** The repository has no engine
  result for these; `research/ic_coordinate_rosetta_20261127/degree_study/CAS_REPLAY.md`
  records that no native F4 and no external CAS run was made, and none is
  inferred here. What msolve answers is in the table: the eight systems designed
  with a planted solution each have exactly 2 solutions in `F_1019`, which equals
  the degree of the ideal, and the negative control is the unit ideal. That is
  consistent with the designed outcome of each input, which is a property of the
  fixture, not agreement with the repository's engine. For example
  `montgomery-u-semaev` gives `(u1, u2) = (134, 60)` and `(60, 134)`.
  [pcc:unverified]
- **The solutions were checked against the inputs.** Every point in the table
  was substituted into the equations of the system's own input file and makes
  all of them vanish (`points_satisfy_equations` in `reduced.jsonl`). Two dense
  systems, `cubic_n6_p65521` and `quad_n10_p65521`, have no solution in
  `F_65521`: the eliminating polynomial has no root in the field, while the
  degree of the ideal is 729 and 1024 over the algebraic closure.
  [pcc:unverified]
- **Largest degree step.** `quotient-w-raw-norm` is the coordinate system with
  the largest step, 16; the other eight take 5 or 6. Among the dense quadratic
  systems the step is 6 at `n = 4` and `n = 5`, then grows by one per variable
  from 8 at `n = 6` to 13 at `n = 11`. This is a reading of the logs, not a
  claim about solving degree in general. [pcc:unverified]
- **Comparison with the earlier external run.** The committed record
  `research/gb_cas_comparison_20261011/` ran msolve 0.6.5 on the 13 standard
  inputs and kept the printed basis; today's msolve computes bases of the same
  lengths on the same files. [pcc:unverified]

## Reading msolve's output

Two things about this msolve's output mattered for the table and are recorded
so the next reader does not repeat them.

- **The file written with `-o` is not the basis F4 computed.** Below
  characteristic 2^15 it is the reduced lexicographic Gröbner basis; from 2^15
  on it is a rational parametrisation written as coefficient lists (msolve's
  help text, "Default output file format"). Its length is therefore not
  comparable with a grevlex basis length; the table compares the `size of basis`
  of the verbose log.
- **The parametrisation's reading was fixed by checking, not by reading a
  document.** msolve's tutorial defines the solutions as
  `(−v₁(ϑ)/w′(ϑ), …, −vₙ(ϑ)/w′(ϑ))` for the roots `ϑ` of the eliminating
  polynomial `w`. With that reading, including the minus sign on the last
  coordinate, the points did not satisfy the inputs. With the last coordinate
  equal to `ϑ` and the others equal to `−v_i(ϑ)/w′(ϑ)`, they all do, on every
  system that uses this layout. The reducer encodes the reading that passes the
  check.

## Inputs and their SHA-256

All 28 input files are in the run directory with their hashes in
[`inputs.sha256`](run-20261214T2216Z/inputs.sha256).

- Groups A, B and C were written in this run by `examples/gb_cas_export.rs`
  (`coordinate` for A, `fp` for B, `fp` with `GB_CAS_LARGE=1 GB_CAS_ONLY=<case>`
  for C). The manifest of group A is `run-20261214T2216Z/coordinate/manifest.json`.
- Group D is the committed file
  `research/unconditional_ic_fp_20261129/f4_vs_msolve/cg_b13_i0.ms`, copied
  byte for byte (`run-20261214T2216Z/inputs/cg_b13_i0.ms.blob-id`).

| File | SHA-256 |
|:--|:--|
| `coordinate/edwards-affine-bilinear.ms` | `2db998a6a3eba0c5c4ffd6dd535a3b1e652050cc7e248e518b80dc84f9bb39c1` |
| `coordinate/edwards-y-semaev.ms` | `9f7850d3638fe4d65c343fe9099b6550385fbd6cd6d6914c755e19b838192a47` |
| `coordinate/montgomery-affine-slope.ms` | `1c9757ff4654b4b6f193dea240f2fd76a7896b1b15a6c46f040cd63b7cb57bda` |
| `coordinate/montgomery-u-aa.ms` | `5deef6d9ecf240b0d09263ea45519bf8ebc1b8497728a387abac0ea9e8acf7c2` |
| `coordinate/montgomery-u-semaev.ms` | `5deef6d9ecf240b0d09263ea45519bf8ebc1b8497728a387abac0ea9e8acf7c2` |
| `coordinate/montgomery-u-unsatisfiable-control.ms` | `3702b50a369fc0980405aca4b29481083fc6451f92ca299c12d601025167bbaa` |
| `coordinate/quotient-w-raw-norm.ms` | `3871be2fd020b58e210b8a67f6ed3bb8694bd685478d57317aaf05420865731d` |
| `coordinate/quotient-w-squarefree.ms` | `70a952ddaf3703a499d201a0dc97d4c01cc4b88232eb6aa57d9b23f6c40021d6` |
| `coordinate/weierstrass-x-semaev.ms` | `4be75ec59992069af5a72b3a61e47f9d14c3d9911092f45314929fbb4d57455c` |
| `fp/cubic_n3_p29.ms` | `35219ce217bf0675b0b7d0814c8d0b37bc2d283ec0b8f061473fecf4bc9ce47f` |
| `fp/cubic_n4_p31.ms` | `d58885fa23757d6eb4eaacafde80dca7597050595422c0d1357985fa991cb75b` |
| `fp/cubic_n5_p31.ms` | `9bdb003197d9e3f8004d1db04d21e2adb8f80fe065579f5e557a10f37f9226ca` |
| `fp/overdet_n10_m15_p65521.ms` | `7ef58f7d304573988087441bf8aefb5f470c44178e63c14c6fafff4b141e0c44` |
| `fp/overdet_n12_m24_p65521.ms` | `686a442f2a98f0d7102e07b694005bb81af566b3e83a494cdcea93d7ac09fa78` |
| `fp/overdet_n6_m9_p101.ms` | `7b9c44c82a939a75d7806abe6065e9e2b75b0b621a6ef84e2e8d2ad7b313032d` |
| `fp/quad_n4_p31.ms` | `98648b37def40e9d1d7020a42b7f9dd3180be398d997f8b9cc035c8bce563892` |
| `fp/quad_n5_p31.ms` | `0f90f3afa4093966a3b50359df4e8deddaf5d6821ef144bd0a65f8465c600415` |
| `fp/quad_n6_p65521.ms` | `06028c93d1393c7fb3918a1b86736e0492f7de5b0fcb74e2763d1b67bbfc7d25` |
| `fp/quad_n7_p65521.ms` | `780c535d63f01afc6643a44fba4ac01ded884140a62dc8a9053b8c6328af16a3` |
| `fp/quad_n8_p65521.ms` | `561e74c225b14388ec59ba6b0fd4b5b39920c60b271d8db00226637655acaaed` |
| `fp/quad_n9_p65521.ms` | `8848fa18379c0542f44a7a2445a5356431f885b59f7a4a344a3b888dbec000f8` |
| `fp/quart_n3_p31.ms` | `132c8ee9e5d13aa3bae45f3034cdfe16214bd5099f57847eccb63b1dae85fb70` |
| `fp_large/cubic_n6_p65521.ms` | `eed9a330e97992fff2f6be79dbafd5ab76cf8ddf5bd5eb2c007f647a65e02aab` |
| `fp_large/overdet_n14_m28_p65521.ms` | `f01d3b60e3524e69750a9023884cca62463ebb936b34af60bbce4e9f2b99644a` |
| `fp_large/quad_n10_p65521.ms` | `77277f0e5847a15fe9cc4d99b2b2dd867b9a6bbf9089de0364cee3dbb0d189f9` |
| `fp_large/quad_n11_p65521.ms` | `d5542ffd6d46b9c825063286415463ff9c49f78d56ac4d5497a8feda674a8705` |
| `fp_large/quart_n4_p65521.ms` | `0dae526492f357c2d0237cf2993a08c32dbb153f6c9c2b2fcdcf1830a979b10d` |
| `inputs/cg_b13_i0.ms` | `89e91b635262bdf3f05b4c3f7cce934751d21ada3eb6ac7e925f247f951457ba` |

The exporter also writes Singular, Magma and M4GB inputs. They are not used
here and are not committed; their hashes are in
`run-20261214T2216Z/other_tool_exports.sha256`.

## Void attempts

The first five attempts of group C are kept and are marked `void` in
`reduced.jsonl`: `run-20261214T2216Z/msolve/<case>.msolve_t1.log` holds
"Input file not found" and `status.tsv` the exit status 1. The cause was in the
run, not in msolve: the `exp` wrapper starts jobs with `systemd-run --scope`,
which passes only `PATH` and `TMPDIR`, so `GB_CAS_LARGE` and `GB_CAS_ONLY` did
not reach the exporter and no large input had been written. The export was
repeated with the variables set inside the job; the valid runs are
`<case>.msolve_t1_rerun.{log,out}`. The mis-invoked export's own output is kept
as `run-20261214T2216Z/fp_large_export.void-env-not-passed.jsonl`. Groups A, B
and D needed no environment variable and are unaffected.

## Not attempted, and why

- **The other prime-field msolve inputs of the repository.** About 2,800 `.ms`
  files are committed (`git ls-tree -r origin/main | grep '\.ms$'`), among them
  the PKM Kummer tower systems (`research/ic_next10_20261014/03-pkm-degree/`,
  `research/pkm_m3_n21_20261018/systems/`) and the summation-polynomial systems
  of other studies. They are outside the four groups fixed in the protocol. For
  the PKM `m = 3, N = 21` systems a 30-minute run would add nothing: the
  committed records show msolve 0.6.5 and 0.11.0 inconclusive after 4 to 5.5
  hours (`research/pkm_m3_n21_20261018/README.md`).
- **A term-by-term comparison of the bases.** The repository's records keep
  basis fingerprints and lengths for the dense systems and nothing for the
  coordinate systems.
- **A native F4 run on the coordinate systems.** The frozen degree study is
  checkpoint-gated and its protocol asks for the checkpoint gate first; this
  task ran the external tool only, as its brief required.
- **Magma, FGb, Singular, OpenF4.** Outside this task, which is the msolve
  cross-check. Magma is not installed here.
- **A benchmark record (`bench.record/v1`), its S3 data and a `benchmarks/`
  entry.** This run reports no speed result and compares no timings, so no
  benchmark record applies. In any case this session has no AWS credentials,
  so `tools/benchrec.py` could not upload raw data.
- **A resume checkpoint in S3.** No upload token
  (`~/.config/checkpoint/upload-token`) and no AWS credentials on this host.
- **Dashboard, leaderboard and lab browser.** No IC/rho ratio, curve, factor
  base or frozen result changed, so no panel is owed.

## Seeds policy

No new random input and no new seed. The inputs are frozen public fixtures: the
deterministic `F_1019` fixture of group A, the dense cases of groups B and C
regenerated from `f4_fp_bench`'s fixed seeds, and the committed file of group D.
No input contains a parenthesis.

## Sources checked

See the end of [`PROTOCOL.md`](PROTOCOL.md) for the knowledge-base receipt
(revision `d47bbc4827ae`, refreshed 2026-11-20, four queries, one hit read) and
the repository records. In addition, msolve's own `--help` text ("Default
output file format") and its tutorial, section 6
(https://msolve.lip6.fr/downloads/msolve-tutorial.pdf), were read for the
output layouts.

## Reproduce

```sh
exp build -- cargo build --release --example gb_cas_export -j 4
R=research/prime_field_msolve_crosscheck_20261214/run-<stamp>
target/release/examples/gb_cas_export coordinate $R/coordinate <source-commit>
exp compute -- target/release/examples/gb_cas_export fp $R/fp 1
for c in quad_n10_p65521 quad_n11_p65521 cubic_n6_p65521 quart_n4_p65521 overdet_n14_m28_p65521; do
  exp compute -- env GB_CAS_LARGE=1 GB_CAS_ONLY=$c target/release/examples/gb_cas_export fp $R/fp_large 1
done
for f in $R/coordinate/*.ms $R/fp/*.ms $R/fp_large/*.ms; do
  exp compute -- bash research/prime_field_msolve_crosscheck_20261214/run_one.sh $f $R/msolve 1800
done
exp build -- cargo build --release --example prime_msolve_crosscheck_reduce -j 4
exp compute -- target/release/examples/prime_msolve_crosscheck_reduce $R $R/reduced.jsonl figure.svg table.md
```

## Next step

Give the nine coordinate systems a repository engine record, so that msolve's
answers can be compared with the repository's own engine instead of only with
the fixture's design: run the checkpoint-gated native degree study on the same
nine inputs and reduce both sides as `CAS_REPLAY.md` describes.
