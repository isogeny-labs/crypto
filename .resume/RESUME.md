# Resume: crypto @ opencode/prime-field-pkm-exponent-20261211 (draft PR #7809)

## Goal

Find the cube-root index-calculus algorithm on generic prime-field curves
F_p (no rho/BSGS, no special curves j=1728/0, not the E(F_{p^6}) weak cover
of PR #7790). Route of record (owner, 2026-12-11): attack the exponent via
the PKM-tower m>=4 exponent route — total ~ r^(2/(m+1)), so m=5 gives the
cube root r^(1/3), resting on the F4 solving degree being bounded or
o(N/log N).

## Lead / hypothesis

H1a (viability): the F4 solving degree D of the PKM-tower Kummer/Dickson
systems is bounded or grows o(N/log N). Evidence so far [pcc:unverified]:
m=4, D did not rise N=12 -> N=16 (note 12.9); m=2 line: D=5 through N=18,
D=6 at N=20, stays 6 at N=22 (note 11.7 / round 2), D=6 at N=24 (this
round, note 18.2) — no rise over N=20/22/24. N=28 died three times
(OOMs under contention + a step-30 memory wall) and is recorded INCOMPLETE
(note 18.6); the bounded-D line rests on N=20/22/24. The m=3 N=21 cell now
in flight is the first m>=3 deep-step measurement.

## Spec

- Note: research/notes/index-calculus/RESEARCH_PKM_TOWER_ORACLE.md
  (exponent formula 3.7; B' sizing 16.8; decisive-cell projections 17;
  round 9 = section 18, patched this session: 18.2 incomplete-N=28 outcome,
  18.5 current gaps, 18.6 the N=21 run + the disk-backed echelon).
- Runner: examples/pkm_tower_pilot.rs (CLI: --p, --engine tower, --kinds
  kummer, --m, --t-min/--max-t-m3, --planted/--random, --budget, --seed,
  --out, --disk-b DIR, --disk-echelon DIR (new, uncompiled), --per-task N,
  --reuse-out PATH). Default seed 0x504B4D54 = 1347112276 (deterministic).
- Engine: src/cryptanalysis/f4_fp_tower.rs (sparse tower F4; B' reducer
  block dominates memory ~93% of peak per 16.8; disk-backed B' via BStore;
  disk-backed echelon via EchelonStore, commit 0f7361dea51, identity unit
  test with in-flight file assertion, NOT yet compiled).

## State

Branch opencode/prime-field-pkm-exponent-20261211 off origin/main (merged
origin/main 2026-12-12, merge commit 0c0b592a432; session-log conflict
resolved keeping both sides in time order); draft PR #7809 open (tracking
record, MERGEABLE). Session logs: docs/session-logs/2026-12-11.md (entries
through 07:20Z) and docs/session-logs/2026-12-12.md (this round's entries
from 18:40Z).

Landed and verified (previous rounds):
- N=24 cell completed: D=6, inconsistent refutation, 30 steps, muladds
  42,213,401,164,349, B' peak 1.36e9 entries, 2303 s wall (64 threads).
  Evidence: research/pkm_m2_n24_20261211/rows.jsonl.
- Disk-backed B' phases 1+2 (mmap sparse file per elimination, identity
  unit tests) + per_task override + reuse histogram; clippy clean.
- N=24 disk rerun #1 (T=4): muladds EXACT match to the RAM reference
  (identity at scale). Rerun #2 (T=130): verdict D=6/inconsistent match.
  Evidence: research/pkm_m2_n24_20261211/rows_disk*.jsonl.
- GAG protocol frozen + merged (PR #7822, 81782b7101); run blocked-on
  vault KEY + compute window.

This session (2026-12-12):
- N=28 recorded INCOMPLETE (3 deaths: two OOMs under three-cell contention,
  a manual kill at the T=130/T=4 switch, a step-30 memory-wall death with a
  56.7 GB B' and nq 129K). Histograms kept:
  research/pkm_m2_n28_20261211/{reuse,reuse_t4,reuse_t130}.jsonl.
- N=21 T=4 attempt reached step 27 (B' 295.5 GB block, I/O-bound ~200 MB/s,
  30-80 h projected); killed for the T=32 restart. 26-dump histogram:
  research/pkm_m3_n21_20261211/reuse_t4_partial.jsonl.
- N=21 T=32 cell relaunched 11:35:55Z (pid 2839407, --per-task 32, budget
  604800 s): steps 1-24 dumped by 17:04Z; step 25 in progress at 18:42Z
  (RSS ~21 GB, climbing toward the ~45 GB echelon peak; avail 19 GB;
  tenants: msolve ~21-27 GB, VLLM 30.5 GB; swap full 39/39 — the kernel
  reclaims the B' page cache instead of OOMing, watch for thrash).
- Disk-backed echelon implemented (commit 0f7361dea51): EchelonStore
  (Ram | Disk) maps the triangular pivot matrix (row l = nq - l entries at
  the prefix-sum offset) into a sparse file through DiskB/MmapRegion;
  --disk-echelon DIR pilot flag; resident fallback on mapping failure;
  identity unit test `disk_backed_echelon_is_identity_with_the_resident_one`
  asserts the mapping was taken (in-flight pkm-ech-* file seen at the
  residue/eliminate_done progress callbacks). NOT compiled: a guarded
  `cargo check --lib --tests --example pkm_tower_pilot` (self-kills if
  avail < 6 GB) was launched at ~18:47Z in the background.
- Note 18.2/18.5 patched + new 18.6 (commit e6e34229986); pcc lint-prose
  clean on the new text. ACTIVE.md line added for the task.

Decisive m>=4 cells exceed this host resident: m=3 N=21 ~130-150 GB, m=4
N=20 ~240-380 GB (note 17); host 91 GB total. The enablers are the
disk-backed B' on the 1.8 TB free nvme (/dev/nvme0n1p2) and the new
disk-backed echelon (the resident ~nq^2/2 echelon is the anonymous OOM wall
disk-backed B' does not solve).

S3 checkpoint push is blocked from this host: no CHECKPOINT_UPLOAD_TOKEN, no
token file, no AWS profile; RESUME.md and the session log (in-repo, branch
pushed) are the durable record.

## Next steps

1. Full lib suite capped rerun (/tmp/opencode/full_test2.log,
   --test-threads=8): 6078+ passed, no failures at 01:30Z; collect the final
   result as the pre-push verification of the echelon change (the touched
   modules already passed 72/72 separately).
2. The restarted N=21 cell (pid 112783, --disk-echelon): steps 1-26 redo
   (~9 h at T=32 under the current contention), then 27-33. Collect D from
   rows_t32de.jsonl at completion (watcher /tmp/opencode/watch_n21de.sh ->
   watch_de.log exits on rows_t32de.jsonl or process death).
3. Patch the solving degree into note 18.6 and the PR #7809 body; commit
   the final evidence (the dead run's record stays: reuse.jsonl 26 dumps,
   watch.log; the restart writes reuse_t32de.jsonl / rows_t32de.jsonl).
4. Launch the m=4 N=20 cell: --max-t-m4 5, --disk-b + --disk-echelon, high
   T; the echelon disk-backing is its enabler. Decide T from the N=21
   measured nq/B'/I/O profile.
5. GAG lane (graph algorithms for prime-field IC): the planner
   reconstruction design + KB source set is committed at
   research/gag_planner_reconstruction_20261212/PLAN.md (the vault-KEY-free
   path of the frozen protocol PR #7822). Implementation can start now;
   measurement waits for a compute window (no overlap with PKM cells or
   heavy compiles). If the owner supplies the vault KEY, the sibling study's
   planner replaces the reconstruction.

## Runs in flight

- N=21 m=3 cell WITH disk-backed echelon (pid 112783, launched 2026-12-13T01:18:12Z,
  budget 604800 s): restart of the dead run (pid 2839407, died mid-step-27
  01:14-01:16Z under the machine's memory collapse, avail 20->2 GB at load
  264; no D). Same frozen parameters plus `--disk-echelon target/pkm_diskb`,
  NEW evidence files: research/pkm_m3_n21_20261211/{reuse_t32de.jsonl,
  rows_t32de.jsonl, run_t32de.log}. The dead run's record: reuse.jsonl
  (26 dumps, steps 1-26) and watch.log. Watcher: /tmp/opencode/watch_n21de.sh
  -> watch_de.log. Command:
  `setsid nohup ./target/release/examples/pkm_tower_pilot --p 3221225473
  --engine tower --kinds kummer --m 3 --controls tower --t-min 7 --max-t-m3 7
  --planted 0 --random 1 --budget 604800 --disk-b target/pkm_diskb
  --disk-echelon target/pkm_diskb --per-task 32 --reuse-out .../reuse_t32de.jsonl
  --out .../rows_t32de.jsonl > .../run_t32de.log 2>&1 &`
  (standalone setsid nohup — chained launches race the job cleanup).
- Full lib suite capped rerun (/tmp/opencode/full_test2.log, --test-threads=8):
  6078+ passed, no failures, still running at 01:30Z.
- The release pilot binary (target/release/examples/pkm_tower_pilot, built
  2026-12-12T21:00Z) has --disk-echelon; wiring verified end-to-end (dir
  created, files unlinked, rc=0).
- Shared-host rules: tenants cycle heavily (g3p2round2 16 cores 1d21h+, msolve,
  VLLM, audits, GPU walks; load reached 264); postgres resident; /tmp tmpfs
  holds other sessions' lane artifacts — not touched. The disk-backed echelon
  keeps the cell's anon at ~10-15 GB, robust to this churn; still no heavy
  compiles next to a cell unless guarded (the 01:10:39Z and 01:14Z deaths).

## Stop and success conditions

Zero automatic retries. Stop conditions: cell exits with a row (degree
recorded), OOM (record RSS trajectory), or container reclaim (relaunch with
the same frozen command; determinism makes reruns valid). Success for the
N=21 cell: a solving degree D at m=3 (the r^(1/2) stepping stone); it is
mechanism-line evidence, not the decisive m>=4 result.

## Open questions

- What is D at m=3, N=21 (the in-flight cell)? A rise would break the
  bounded-D pace for m=3; no rise extends it.
- Does the T=32 I/O win hold at step 27 (the 295 GB B' block) — the 8x
  cold-read cut vs the ~5x compute-bound slowdown?
- Can the disk-backed echelon keep m=4 N=20 within nvme throughput once
  compiled and identity-tested?
- Will the N=21 cell survive step 25-27's RSS peak against msolve + VLLM
  tenants and full swap, or does it need the --disk-echelon restart?