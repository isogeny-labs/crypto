# Resume: crypto @ opencode/aps-scale-56-64-20261217

<!-- Written for a fresh session with none of this conversation. A reader must
     be able to continue the work from this file and the checkpoint alone. -->

## Goal

Extend the Amadori (APS) single-relation technique for prime-field ECDLP so it
is usable at scale (owner request, 2026-12-17). Goal 3 of the ledger
(`docs/ACTIVE.md`): scale extension of the merged hybrid/join/native
single-relation solver — 56-bit primary panel, 60-bit memory-gated, 64-bit
blocked by arithmetic. PR **#8537** (draft, branch
`opencode/aps-scale-56-64-20261217`, worktree
`/home/adamburan/work/wt-goal3-scale-20261217`).

## Lead / hypothesis

The hybrid/join pair-table memory scales as s²/4 insertions (s ≈ (3r)^{1/4},
doubling every 4 bits). The 52-bit probe measured peak RSS 7,887,328 KiB
(= 8.08 GB), implying B ≈ 277.8 B/entry — outside the protocol's [40, 200]
band, so K-D fired: "model wrong, recompute and amend before any panel run".
The excess is explained by per-key Vec allocations (Rust Vec first alloc =
4 × 16 B = 64 B → ~80 B glibc chunk per key regardless of the 16 B payload),
hashbrown growth transients, both tables alive during the join loop, and
11-attempt churn fragmentation — all captured by the two-point empirical fit
RSS(s) = F + B·s²/4.

**Resolved (K-D discharged, amendment 2 drafted):** the fit through
RSS(48) = 1,978,812 KiB (s = 5,392; calibration rerun of the merged
`rh-20261216` A3-48 rep0, byte-identical counted fields) and RSS(52) gives
**B = 277.5 B/entry, F ≈ 9.1 MiB**. Projections: RSS(56) ≈ 32.25 GB ≤
37.4 GB gate → **56-bit panel proceeds**; RSS(60) ≈ 128.9 GB ≫ 37.4 GB →
**60-bit blocked** (K-B), joining 64-bit (≈ 516 GB, also > 91G machine RAM).
Effective cap note: the runtime parent `experiments.slice` memory.max is
42,949,672,960 B (40 GiB = 42.95 GB), tighter than the slice unit's
`MemoryMax=44G`; every verdict holds under both readings.

## Spec

`research/prime_field_amadori_leads_20261214/experiments/EXP-AMO-SCALE-PROTOCOL.md`
— frozen protocol (commit `778edf60eb`) + amendment 1 (commit `8c9b150955`,
driver reality) + **amendment 2** (K-D recomputation: measured memory model,
fitted B/F, gate outcome, 60-bit blocked declaration, record-storage scheme —
drafted in the working tree, uncommitted at the time of writing; commit it
with the probe/probe48 records). Frozen rules: preserve frozen text (declare
deviations, don't rewrite); no PCC/leaderboard/speed claims without repo
gates; every number `[pcc:unverified]`; no deployed-curve attack; no M31
evidence; inventory signature is a seal, not custody.

## State

- **Goal 1+2 merged** (PRs #8406, #8511, #8512, #8534): native solver
  12/12 cells + 9/9 rungs; receipts + hybrid enumeration; episode
  `E-9b6989a0492b`. Goal 3 step 1 (independent replay of the merged 36-record
  `runs/rh-20261216` panel on main) PASSED — 36 verified, 0 skipped, 0 failed.
- **52-bit memory probe COMPLETE** (`runs/scale-20261217/probe/`): peak RSS
  **7,887,328 KiB = 8.08 GB** at s = 10,784 (table_inserts = 29,073,664 = s²/4
  exactly; frozen counting anchor holds). Hybrid/join 11 attempts each,
  found=true, case-level cold_total 1.983e10 ns (per-attempt ≈ 1.80e9; join −
  hybrid = −1,537 ns); native censored at 300 s. RSS log
  `runs/scale-20261217/probe-rss-time-v.txt` (sibling of the sealed dir).
- **48-bit RSS calibration COMPLETE** (`runs/scale-20261217/probe48/`,
  sibling RSS log `probe48-rss-time-v.txt`): peak RSS **1,978,812 KiB =
  2.03 GB** at s = 5,392, wall 7:03; hybrid/join 4 attempts found=true;
  native censored. **Determinism check passed**: the rerun reproduces the
  merged `rh-20261216` A3-48 rep0 hybrid record exactly —
  `attempts_used = 4`, `costs.cold_field = 1,671,737,630`,
  `costs.cold_group = 130`, `costs.cold_total = 1,671,737,760 ns` — so the
  calibration is the same computation as the independently replayed merged
  panel, with peak RSS the only new observable.
- **K-D discharged**: two-point fit B = 277.5 B/entry, F ≈ 9.1 MiB; gate
  outcome 56 passes / 60 blocked (see Lead above). Amendment 2 written with
  these figures + the record-storage decision.
- **Record storage (amendment 2 §5)**: probe records (112,524,877 B each)
  exceed GitHub's 100 MB hard limit → committed as `<name>.json.xz` (`xz -9`;
  hybrid round-trip sha256 verified against RECORDS.sha256:
  `9260faef…d6d328`); probe48 records (≈ 54.7 MB each, under the limit)
  committed loose per AGENTS.md §13 no-pre-compress rule (merged `rh-20261216`
  precedent, same label); seals + run-summary + RSS logs always plain; PR
  #8537 gets the `large-file-ok` label (merged PR #8512 precedent). Replay of
  `.xz` dirs hydrates with `xz -d` beside the seals.
- **Checkpoint**: S3 unavailable on this box (no AWS creds; `isogeny` profile
  `AllAccessDisabled`). Use `/home/adamburan/work/wt-ecdlp-l12-20261215/
  scripts/checkpoint.sh` (git transport → `refs/heads/checkpoints/crypto/
  <branch>` on origin). Latest pushed snapshot: `20261217T144149Z-…` (pre-
  amendment-2; push a fresh one after the commit).

## Memory decomposition (code-level, done)

Peak arm = hybrid/join (native arm is pure 4-subset enumeration, no tables;
arms run sequentially so peak = max single arm). Dominant structures per table
(2 tables alive at once in `hybrid_solve`, `src/cryptanalysis/aps_hybrid.rs:59`):

- `PairTable` entries: hashbrown, 48 B entries + load-factor padding ≈ 55–70 B.
- Payload `Vec<(usize,usize)>` per key: Rust Vec first allocation = 4 elements
  × 16 B = **64 B** → ~80 B glibc chunk per non-empty key regardless of 16 B
  payload → ~14.5M keys/table ≈ 1.2 GB (the big one).
- Hash array 805 MB/table at capacity 2²⁴; growth transient +400 MB/table.
- `keys` vec 232 MB; digest keys-collect +232 MB; 11-attempt churn
  fragmentation.
- `LADDER_CAP = 64`: dsm = 64 × s × 32 B = 22 MB at 52 bits — NOT the cause.
- `BasePoint` = 32 B; dsm = 64 × s × 32 B.

All terms scale with entry count → the clean two-point fit; measured
**B = 277.5 B/entry** (0.271 KiB/entry), F ≈ 9.1 MiB. Unit note: GNU
`/usr/bin/time` `kbytes` is KiB; the earlier shorthand "≈ 271 B/entry"
conflated KiB with decimal B. Every K-D/gate verdict is unchanged at 277.5.

## Next steps

1. **DONE**: replay tests (both PASS), commit + push of amendment 2 +
   records (`e1a04a7642`), checkpoint push (`20261217T153120Z-e1a04a76427b`)
   + gate, 56-bit panel launch (durable job, rep 0 since 15:31:33Z), PR
   #8537 body + `large-file-ok` label (label via REST: `gh pr edit
   --add-label` fails on the Projects-classic deprecation error).
2. **DONE**: PR #8536 merged 15:45:14Z (`7e445af8fc`) — the fix was an empty
   trigger commit on the PR branch, because gate reruns replay the original
   event payload (stale body) forever. #8537 gate passed on `94217fb3ad`
   (`50089716750`); `origin/main` merged into the branch (`1febed7f1c`,
   session-log conflict kept both sides in time order); gate on the merge
   head in flight (`50093410525`) — confirm green.
3. **Monitor the 56-bit panel** (rep 0 → rep 1 → rep 2, ≈ 1.5–2 h per
   invocation, 6 h cap each; stop-on-failure; resume-skip on
   `run-summary.json`). Check the arm records as they land; if any invocation
   OOMs: K-A (stop at 56, clean negative, frontier stays 48 bits) — reduce
   footprint, never raise caps.
4. After all three replicates: `aps_receipt_replay` on each sealed panel dir
   + the hydrated probe dir on the merged tree; evaluate K-A/K-B/K-C per
   protocol; check measured peak RSS against the amendment-2 §4 sanity band
   [26, 40] GB (observed trajectory so far is lower — the fit over-
   extrapolated; the frozen 37.4 GB gate already passed); write the run
   report + scaling graph (research-visuals: this is the thread's first
   multi-point dataset).
5. Then mark PR #8537 ready + `gh pr merge 8537 --auto --merge`; then G3.3
   (PCC promotion) and optional G3.4 (corpus-pin refresh; pre-existing red
   checks on main: workflow corpus pin `58565150...` ≠ main's corpus
   `30944e68...`, not in the ruleset required set — report don't patch).

## Runs in flight

- **56-bit panel: rep 0 running** (durable job `g3-scale-20261217`, since
  2026-12-17T15:31:33Z; hybrid arm, ≈ 20 min CPU at 15:53Z). Fixture A3-56,
  `base_size = 21564` (matches predicted s56 ≈ 21,560). RSS observed:
  7.8 → 15.6 → 10.5 → 12.1 GB, service peak 16.4 GB — below the projected
  32.25 GB and the [26, 40] GB sanity band (observation; the frozen gate
  passed at amendment-2). Zero oom/max events; process in the compute slice.
  On completion: per-arm records land atomically (hybrid → join → native);
  after all 3 replicates replay each sealed dir + hydrated probe dir,
  evaluate K-A/K-B/K-C, check peak RSS vs the band, write the run report +
  scaling graph.
- **Replay tests: DONE, both PASS** — hydrated probe dir and probe48
  in place, `RESULT: PASS (3 verified, 0 skipped, 0 failed)` each.
- **Probe-record compression: DONE** — all three `.xz` files built
  (`runs/scale-20261217/probe/`: hybrid 21,721,028 B, join 21,720,160 B,
  native 21,720,092 B); all three `xz -d` round-trips match their
  `RECORDS.sha256` entries.
- **56-bit panel**: NOT launched — waits for the commit + checkpoint.
- Calibration finished (exit 0); probe finished earlier (exit 0); replay job
  `g3-replay-20261217` finished PASS earlier.

## Stop and success conditions

- **Stop (block) the panel** if a 56-bit invocation OOMs (K-A: clean
  negative at 56, frontier stays 48 bits; reduce footprint, not caps — ask
  the user before changing limits), or if measured 56-bit peak RSS lands
  outside the amendment-2 §4 sanity band [26, 40] GB (record the deviation,
  recheck the blocked-class arithmetic before any future gated run).
- **Success**: amendment 2 committed with the fitted model and gate outcome;
  56-bit panel 3 replicates × 3 arms complete with seals; replay PASS on
  probe (hydrated) + panel dirs; K-A/K-B/K-C evaluated per protocol; PR
  #8537 updated with `large-file-ok`; session-log entry appended.
- 60-bit and 64-bit hybrid/join are **blocked** pending a space-reduced /
  streaming table implementation (separate future goal) — not a cap raise.

## Constraints (frozen, carry forward)

- No new smaller-field trials for M31; preserve old schedules/seed manifest
  (blob `028c3a55d2b5241a80a81c6351d89923fd837400`); no new comparison claims
  until receipt gaps close; preserve frozen protocol text (declare deviations,
  don't rewrite).
- Every touched file rustfmt-clean; draft PR first, auto-merge when ready
  (`gh pr merge <n> --auto --merge`); direct pushes to main declined.
- Session-log entry appended after every finished piece (fetch origin/main
  first, keep other sessions' entries).
- Long runs via `exp` wrapper; durable jobs `--durable --name`; resume
  checkpoint pushed before any run (git transport on this box); if a job
  OOMs, reduce footprint, not caps (ask user before changing limits).
- Records: AGENTS.md §13 — loose in git when under GitHub's 100 MB limit
  (no pre-compression), `large-file-ok` label on the PR; `.xz` only when the
  file cannot be pushed at all; S3 `tools/artifacts` unavailable (no creds).
- Non-claims: no PCC claim, leaderboard row or speed claim without gates;
  every number `[pcc:unverified]`; no deployed-curve attack; no M31 evidence;
  inventory signature is a seal, not custody.

## Key paths

- Worktree: `/home/adamburan/work/wt-goal3-scale-20261217` (branch
  `opencode/aps-scale-56-64-20261217`, base origin/main — moves frequently;
  always `git fetch origin main` before branching/log work).
- Protocol: `research/prime_field_amadori_leads_20261214/experiments/EXP-AMO-SCALE-PROTOCOL.md`
- Runs: `research/prime_field_amadori_leads_20261214/runs/scale-20261217/`
  (probe/ + sibling RSS log; probe48/ + sibling RSS log; panel/ to come)
- Panel launch script: `/tmp/opencode/g3/panel-run.sh` (per-replicate
  invocations, resume-skip on run-summary.json, stop-on-failure; syntax-
  checked, not launched)
- Driver: `examples/aps_pair_root_join_check.rs` (record writer hardcodes
  `to_vec_pretty` :137; `rh_finalize` :2218 writes run-summary.json last)
- Core: `src/cryptanalysis/aps_pair_root_join.rs` (`build_pair_table` :775,
  `PairTable` :773, `LADDER_CAP = 64` :1414), `src/cryptanalysis/aps_hybrid.rs`
  (`hybrid_solve` :59), `src/cryptanalysis/aps_receipts.rs` (`materialize` :62)
- Replay tool: `src/bin/aps_receipt_replay.rs` (plain `*.json` only; verifies
  RECORDS.sha256 + signed inventory → hydration must reproduce exact bytes)
- Ledger: `docs/ACTIVE.md`; session log: `docs/session-logs/2026-12-17.md`
- PR body drafts: `/tmp/opencode/g3/pr-body.md` (#8537),
  `/tmp/opencode/g3/pr8536-body-new.md` (#8536)
- Checkpoint script with git transport:
  `/home/adamburan/work/wt-ecdlp-l12-20261215/scripts/checkpoint.sh`

## Repo state

- Branch at `9b6568f0cc` (pushed); commits `a30b5dac8c`, `c94347e0fa`,
  `778edf60eb`, `9b37a6ce1c`, `8c9b150955`, `9b6568f0cc`. Working tree:
  amendment 2 (protocol), RESUME.md, session log (to be written), untracked
  `runs/scale-20261217/` (probe + probe48 records, seals, RSS logs, `.xz`
  blobs).
- PR #8537 open (draft) — needs `large-file-ok` label + body update; PR
  #8536 (session-log entry) auto-merge armed, gate rerun `50067512960` was
  pending — confirm merged.
- Release build complete; binaries at `target/release/examples/aps_pair_root_join_check`
  and `target/release/aps_receipt_replay`.
- Conductor: `conductor_check_conflicts` returned `allow_with_warning` for
  the commit scope on 2026-12-17 (advisory overlap with other repos'
  `docs/ACTIVE.md` leases; not this repo) — proceed.