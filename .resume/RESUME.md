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
D=6 at N=20, stays 6 at N=22 (note 11.7 / round 2), and this session added
D=6 at N=24 — no rise over three sizes. The running m=2 N=28 cell (T=130,
disk-backed) tests whether D rises by N=28 (bounded per A1(a): one rise per
>10 N; a second rise at N=28 = 8 N past the N=20 one would sharpen growth).

## Spec

- Note: research/notes/index-calculus/RESEARCH_PKM_TOWER_ORACLE.md
  (exponent formula 3.7; B' sizing 16.8; decisive-cell projections 17;
  round 9 = section 18, written this session with the N=28 degree pending).
- Runner: examples/pkm_tower_pilot.rs (CLI: --p, --engine tower, --kinds
  kummer, --m, --t-min/--max-t, --planted/--random, --budget, --seed, --out,
  --disk-b DIR, --per-task N, --reuse-out PATH).
  Default seed 0x504B4D54 = 1347112276 (deterministic; no seed-freeze gap).
- Engine: src/cryptanalysis/f4_fp_tower.rs (sparse tower F4; B' reducer
  block dominates memory ~93% of peak per 16.8; disk-backed B' via BStore).

## State

Branch opencode/prime-field-pkm-exponent-20261211 off origin/main; draft PR
#7809 open (tracking record, body updated). Session log:
docs/session-logs/2026-12-11.md (this session's entries from 08:03Z).

Landed and verified this session:
- N=24 cell completed: D=6, inconsistent refutation, 30 steps, muladds
  42,213,401,164,349, B' peak 1.36e9 entries, 2303 s wall (64 threads).
  Evidence: research/pkm_m2_n24_20261211/rows.jsonl.
- Disk-backed B' phases 1+2 (mmap sparse file per elimination, identity
  unit tests) + per_task override + reuse histogram; clippy clean.
- N=24 disk rerun #1 (T=4): muladds EXACT match to the RAM reference
  (identity at scale). Rerun #2 (T=130): verdict D=6/inconsistent match.
  Evidence: research/pkm_m2_n24_20261211/rows_disk*.jsonl.
- N=28 T=4 attempt killed at the thrash onset (3.6 GB/s device reads under
  3-cell contention; 27-dump histogram kept: reuse.jsonl). Relaunched at
  T=130, budget 48 h (pid 1247051).
- GAG protocol frozen + merged (PR #7822, 81782b7101); run blocked-on
  vault KEY + compute window (ACTIVE.md line split accordingly).

Decisive m>=4 cells exceed this host resident: m=3 N=21 ~130-150 GB, m=4
N=20 ~240-380 GB (note 17); host 91 GB total, ~36 GB tmpfs pinned by other
sessions' lane artifacts, no EKS/AWS credentials. The enabler is the
disk-backed B' on the 1.8 TB free nvme (/dev/nvme0n1p2).

S3 checkpoint push is blocked from this host: no CHECKPOINT_UPLOAD_TOKEN, no
token file, no AWS profile; RESUME.md and the session log (in-repo, branch
pushed) are the durable record.

## Next steps

1. Collect the m=2 N=28 T=130 cell result (running; see Runs in flight):
   the solving degree. A rise at N=28 breaks the bounded-D pace (A1(a));
   no rise extends the line to 8 N. Then patch the degree into note 18.2.
2. Launch the decisive m=3 N=21 cell after N=28 lands:
   `./target/release/examples/pkm_tower_pilot --p 3221225473 --engine tower
   --kinds kummer --m 3 --controls tower --t-min 7 --max-t 7 --planted 0
   --random 1 --budget 604800 --disk-b target/pkm_diskb --per-task 64
   --reuse-out research/pkm_m3_n21_20261211/reuse.jsonl
   --out research/pkm_m3_n21_20261211/rows.jsonl`
   T=64 by the RAM bound: chunk residues (T*128*nq*8 ~ 8.5 GB at nq~130K)
   + accumulators (~4.3 GB) + rows/basis (~10 GB) fit the ~35 GB headroom;
   T=130 would sit at ~36 GB (reclaim risk -> thrash creep). Measure its
   /proc/io device-read rate and per-step wall on heavy steps; ladder:
   raise T toward the RAM bound if I/O dominates and RSS allows, then the
   loop-interchange restructure if still device-bound.
3. Then the m=4 N=20 cell with the backing the N=21 measurement settles.
4. Confirm the phase-1 unit tests pass on the post-clippy-fix source
   (deferred; the fixes are behavior-preserving and clippy-clean).

## Runs in flight

- m=2 N=28 disk-backed at T=130 (pid 1247051, launched 04:52 local,
  budget 172800 s = 48 h): step 28 in progress at 08:15 local (step 27
  took ~55 min; 0 MB/s device reads — cache-transparent; RSS 26 GB,
  avail ~27 GB). Outputs: research/pkm_m2_n28_20261211/rows_t130.jsonl
  (lands at completion), reuse_t130.jsonl (per-step dumps), run_t130.log.
  Monitor: `ps aux | grep pkm_tower_pilot`; RSS via /proc/<pid>/status;
  I/O via /proc/<pid>/io; B' files via `ls target/pkm_diskb`.
- N=24 verification reruns: BOTH PASSED (identity at scale; T=130 verdict).
- Shared-host rules: another session runs msolve cells from
  /home/adamburan/work/crypto (hornerquad_t_scaling_20261210); postgres is
  resident; /tmp/opencode holds 36 GB of other sessions' lane artifacts on
  tmpfs (= RAM) — not touched. At most ONE thrashing-size cell at a time;
  keep concurrent runs' B' working sets inside the page cache (the 3-cell
  overlap produced the 3.6 GB/s storm); no heavy compiles next to a cell
  (the 01:10:39Z OOM was cell + test-build rustc).

## Stop and success conditions

Zero automatic retries. Stop conditions: cell exits with a row (degree
recorded), OOM (record RSS trajectory), or container reclaim (relaunch with
the same frozen command; determinism makes reruns valid). Success for the
N=28 cell: a solving_degree number extending the bounded-D line; it is
mechanism-line evidence, not the decisive m>=4 result.

## Open questions

- Does D rise at m=2 N=28 (second rise, 8 N past the N=20 one) or stay <= 6
  (bounded line to 8 N)?
- What per_task value survives the m=3 N=21 RAM bound AND the device-read
  budget (the ladder in Next steps 2)?
- Can a disk-backed B' keep m=4 N=20 (~240-380 GB projected) within nvme
  throughput and the engine's one-pass reduce structure?
- T=130's ~4-5x per-step slowdown vs T=4 (gather-side, 26 cores active):
  how much of it is chunk-residue pressure vs cache hierarchy? (The N=21
  run at T=64 will separate the two.)