# Resume: crypto @ opencode/aps-scale-56-64-20261217

<!-- Written for a fresh session with none of this conversation. A reader must
     be able to continue the work from this file and the checkpoint alone. -->

## Goal

Extend the Amadori (APS) single-relation technique for prime-field ECDLP so it
is usable at scale (owner request, 2026-12-17). Goal 3 of the ledger
(`docs/ACTIVE.md`): scale extension of the merged hybrid/join/native
single-relation solver — 56-bit primary panel, 60-bit gated on a memory
calibration probe, 64-bit blocked by arithmetic. PR **#8537** (draft, branch
`opencode/aps-scale-56-64-20261217`, worktree `/home/adamburan/work/wt-goal3-scale-20261217`).

## State

- **Goal 1+2 merged** (PRs #8406, #8511, #8512, #8534): native solver
  12/12 cells + 9/9 rungs; receipts + hybrid enumeration; episode
  `E-9b6989a0492b`. Goal 3 step 1 (independent replay of the merged 36-record
  `runs/rh-20261216` panel on main) PASSED — 36 verified, 0 skipped, 0 failed.
- **Protocol frozen**: `research/prime_field_amadori_leads_20261214/experiments/EXP-AMO-SCALE-PROTOCOL.md`
  (commit `778edf60eb`), amended pre-run for driver reality (commit `8c9b150955`,
  "amendment 1"). Session-log entries committed (`9b37a6ce1c`, `9b6568f0cc`).
- **52-bit memory probe COMPLETE** (`runs/scale-20261217/probe/`, records +
  seals; RSS log `runs/scale-20261217/probe-rss-time-v.txt` sibling, unsealed):
  peak RSS **7,887,328 kB = 7.89 GB** at s = 10,784 (table_inserts = 29,073,664 = s²/4
  exactly). Wall 25:11 total. Hybrid/join 11 attempts each, found=true; native
  censored at 300 s. Cold totals: hybrid 1.98e10 ns, join 1.98e10 (parity
  0.008%), native 3.28e10.
- **K-D FIRED**: implied B ≈ 271 B/entry ∉ [40, 200] band → protocol prescribes
  recompute + amend before any panel run. Code-level decomposition done
  (below); empirical second calibration point in progress.

## In progress — K-D recomputation

1. ~~Rewrite this file + `scripts/checkpoint.sh push`~~ (done before this line
   existed; re-push after any edit).
2. **48-bit RSS calibration run** (launched via the exact command below; check
   `/tmp/opencode/g3/probe48-stdout.log` and
   `runs/scale-20261217/probe48-rss-time-v.txt`):

   ```
   /usr/bin/time -v exp compute -- target/release/examples/aps_pair_root_join_check \
     rh --out research/prime_field_amadori_leads_20261214/runs/scale-20261217/probe48 \
     --fixture A3-48 --replicate 0
   ```

   stdout → `/tmp/opencode/g3/probe48-stdout.log`, stderr (the `/usr/bin/time
   -v` RSS report) → `runs/scale-20261217/probe48-rss-time-v.txt` (sibling of
   the unsealed record dir, per amendment 1). Expected ~10–15 min wall, RSS
   ~1–2 GB (s48 = 5,392; s²/4 = 7.27M insertions).
3. **Fit** RSS(s) = F + B·s²/4 against RSS(48) and RSS(52) = 7.89 GB; project
   RSS(56), RSS(60); evaluate the gate: projected peak ≤ 85% of the 44G
   compute cap = **37.4 GB**.
4. **Protocol amendment 2** in `EXP-AMO-SCALE-PROTOCOL.md`: measured RSS
   figures, per-entry decomposition, fitted model, recomputed gate outcome,
   60-bit blocked declaration (outlook: fails — s60 ≈ 43,116 → 464.7M
   insertions × ~271 B ≈ 126 GB ≫ 37.4 GB, possibly > 91G machine RAM at any
   plausible B), updated 64-bit arithmetic (unchanged: blocked, s64 ≈ 86,254
   → 1.854e9 insertions ≈ 500 GB > machine). Do NOT rewrite frozen text;
   append, declare deviations.
5. Commit + push + session-log entry (fetch origin/main first, keep other
   sessions' entries).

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

Effective ~200–270 B/entry, consistent with the 271 B/entry measurement.

## Next after recomputation

1. Settle large-record handling: probe records are 3 × ~112 MB (> 10 MiB
   gate limit; `rh-20261216` records were ~2.5 MB and went loose into git).
   Panel records will also be ~112 MB. Options: `large-file-ok` label on PR
   #8537, or `tools/artifacts` S3 push + `.artifacts.json`. Decide before the
   panel PR.
2. Complete checkpoint (`scripts/checkpoint.sh push`).
3. Launch the **56-bit panel**: durable `exp compute --durable --name
   g3-scale-20261217 --workdir /home/adamburan/work/wt-goal3-scale-20261217
   --log /tmp/opencode/g3/scale.log`, per-replicate invocations
   `--fixture A3-56 --replicate N` N = 0,1,2 each under `timeout 21600` (6 h
   wall cap per invocation), out dir `runs/scale-20261217/panel/` (separate
   top-level run dir from probe — `rh_finalize`/`aps_receipt_replay` are
   non-recursive). 60-bit skipped — gate closed. RSS log beside panel dir
   (sibling). Seal recovery if an invocation is killed (`rh_record_present`
   gives resume safety).
4. `aps_receipt_replay` separately on probe dir and panel dir on the merged
   tree; evaluate K-A/K-B/K-C per protocol.
5. Update PR #8537 body (`gh api repos/isogeny-labs/crypto/pulls/8537 -X
   PATCH -F body=@/tmp/opencode/g3/pr-body.md` — `gh pr edit --body-file`
   fails on the Projects-classic deprecation error), ACTIVE.md, session log;
   report goal status.
6. Then G3.3 (PCC promotion) and optional G3.4 (corpus-pin refresh;
   pre-existing red checks on main: workflow corpus pin `58565150...` ≠
   main's corpus `30944e68...`, not in the ruleset required set — report
   don't patch).

## Constraints (frozen, carry forward)

- No new smaller-field trials for M31; preserve old schedules/seed manifest
  (blob `028c3a55d2b5241a80a81c6351d89923fd837400`); no new comparison claims
  until receipt gaps close; preserve frozen protocol text (declare deviations,
  don't rewrite).
- Every touched file rustfmt-clean; draft PR first, auto-merge when ready
  (`gh pr merge <n> --auto --merge`); direct pushes to main declined.
- Session-log entry appended after every finished piece (fetch origin/main
  first, keep other sessions' entries).
- Long runs via `exp` wrapper; durable jobs `--durable --name`; S3 resume
  checkpoint complete before any run; if a job OOMs, reduce footprint, not
  caps (ask user before changing limits).
- Records over 10 MiB go through `tools/artifacts` (S3 + `.artifacts.json`)
  or need the `large-file-ok` label.
- Non-claims: no PCC claim, leaderboard row or speed claim without gates;
  every number `[pcc:unverified]`; no deployed-curve attack; no M31 evidence;
  inventory signature is a seal, not custody.

## Key paths

- Worktree: `/home/adamburan/work/wt-goal3-scale-20261217` (branch
  `opencode/aps-scale-56-64-20261217`, base origin/main `5011849414` — moves
  frequently; always `git fetch origin main` before branching/log work).
- Protocol: `research/prime_field_amadori_leads_20261214/experiments/EXP-AMO-SCALE-PROTOCOL.md`
- Runs: `research/prime_field_amadori_leads_20261214/runs/scale-20261217/`
  (probe/, probe-rss-time-v.txt, probe48/ + sibling RSS log when done)
- Driver: `examples/aps_pair_root_join_check.rs` (`rh_run_a3_arm` :1347,
  `rh_run_a3_fixture` :1607, native arm :1448–1509)
- Core: `src/cryptanalysis/aps_pair_root_join.rs` (`build_pair_table` :775,
  `PairTable` :773, `LADDER_CAP = 64` :1414), `src/cryptanalysis/aps_hybrid.rs`
  (`hybrid_solve` :59), `src/cryptanalysis/aps_receipts.rs` (`materialize` :62)
- Ledger: `docs/ACTIVE.md`; session log: `docs/session-logs/2026-12-17.md`
- PR body draft: `/tmp/opencode/g3/pr-body.md`

## Repo state

- Branch pushed at `9b6568f0cc`; commits `a30b5dac8c`, `c94347e0fa`,
  `778edf60eb`, `9b37a6ce1c`, `8c9b150955`, `9b6568f0cc`.
- PR #8537 open (draft); PR #8536 (session-log entry) auto-merge armed —
  check merge state.
- Release build complete; binaries at `target/release/examples/aps_pair_root_join_check`
  and `target/release/aps_receipt_replay`.
- Probe run: durable job not used (foreground `exp compute`, completed exit 0).