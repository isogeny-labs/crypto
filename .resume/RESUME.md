# Resume: crypto @ research/lead19-validation-gate-20261214

## Goal
Land the LEAD-19 cofactor-projected factor base improvement (measured lever
S(A')/S(B) = 1.29/1.58/3.36 on the three random-binary Table B rows) through
the validation gate: replay certificate on a second host, validator report,
VALIDATION.json, leaderboard Table B regeneration with the projected recipe,
benchmarks entry, and the m=3 rows. Draft PR crypto#8265. Conductor T-786.

## Lead / hypothesis
LEAD-ICB-cofactor-projected-ladder-base (crypto-autoresearcher vault, read via
research-kb source:473ec6ce69310199be96657f416b1e9a; disposition
open_next_step, reviewed 2026-10-31). Next action per the card: land the three
primary rows through the validation gate (independent replay certificate on a
second host, validator report recomputing S, the paired ratios and the section
5a band, and a VALIDATION.json naming the matched negation rho), then measure
the m=3 rows on the projected base with the --base-arms option already in
place. Evidence: crypto:research/lead19_projected_base/ (README.md,
PROTOCOL.md frozen 2026-10-23, two task cards with receipts, raw records,
frozen comparison).

## Spec
- Frozen protocol: research/lead19_projected_base/PROTOCOL.md (sha256
  0a1f10c2cf7f7203683795ba83e50524205525b9bf6761a60f90f2fcb46019ca, bound by
  both cards). Commands (PROTOCOL §4): build ic at the bound commit;
  `ic boundary --regime char2 --char2-degrees 15,18,21,24,27 --repeats 5
  --seed 123212651130 --s4-max-degree 0 --base-arms raw,projected,subgroup
  --out …/char2.json`; the prime24 control; the card-2 extension with
  --repeats 20.
- Bound commit: 1cb4924a9aec75ea575969ce248619a558dabdd2 (card 2; both cards'
  receipts pin target/release/ic sha256 373c0f1d02abc29465c4d434754f5e9c732e3ff82bcb836364d1655ca2d1e2ec).
  Current main has drifted (8 commits touching ic_boundary.rs/boundary.rs/
  binary_ecc since), so the replay builds at the bound commit in the detached
  worktree ~/work/replay-build-lead19.
- Raw records (artifact store, hydrated and digest-verified against
  .artifacts.json): char2.json (sha256 28f21f76…, 1,483,663 B),
  char2_repeats20.json (sha256 57ebfdd1…, 5,689,230 B); prime24.json is
  committed (343,554 B).
- Gate schema: docs/VALIDATION_GATE.md; fixtures
  scripts/fixtures/validation_gate/positive/.

## State
- Conductor: T-786 claimed (stale T-510 cancelled — dead claim on
  docs/ACTIVE.md, artifact commit nonexistent).
- ACTIVE line + session log + draft PR #8265 opened (body lint-clean).
- Replay binary built at 1cb4924a: ~/work/replay-build-lead19/target/release/ic
  (37,460,360 B, sha256 f2e8bc5e… — this host's build; the bound binary
  sha256 373c0f1d… is the original host's and will not reproduce across
  toolchains; the certificate pins this host's binary and the counters must
  repeat bit for bit).
- No S3 credentials on this host (no token, no AWS profile): crypto's
  scripts/checkpoint.sh cannot upload; checkpointing via the git-ref fallback
  (this file rides the checkpoint ref).

## Next steps
1. Run the three frozen commands from the bound binary (exp compute,
   taskset 4-31,36-63), outputs to research/lead19_projected_base/replay/
   (NEW directory — never overwrite the frozen records).
2. Compare replay counters bit-for-bit against the frozen records; run the
   PROTOCOL §6 stop checks.
3. Write the Rust replay comparator (src/bin/ or a lib module) + test; it
   emits the replay certificate (status, independent, scalars_verified, runs).
4. Rust validator recompute of the headline numbers from the raw records
   (S per arm/rung, paired ratios, §5a band, yield ceilings) -> validator
   report; VALIDATION.json naming the matched negation rho.
5. Leaderboard regeneration (scripts/build_ic_leaderboard.py SOURCES ->
   the records), benchmarks/ entry, progress-timeline point.
6. m=3 rows with the existing arms (boundary.rs has a summand-count option —
   confirm the exact flag during the run).

## Runs in flight
None yet. The three replay runs launch after this checkpoint pushes; each is
under 2 minutes of CPU on the bound binary (original wall: 36.9 s, 21.5 s,
66.6 s).

## Stop and success conditions
Success: every replayed counter bit-for-bit equal to the frozen records
(the runs are deterministic in the seed); PROTOCOL §6 stop checks pass; the
three gate artifacts check under scripts/validation_gate.py; the leaderboard
regenerates with the B recipe. Stop/diagnose: any counter drift (the code
drifted since the bound commit only in later commits — a drift here means the
bound binary itself is not reproducible on this toolchain; report it and keep
the in-process A as the baseline per PROTOCOL §6.3); any verified:false row.
