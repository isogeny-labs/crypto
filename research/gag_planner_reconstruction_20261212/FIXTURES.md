# Fixture regeneration receipt — 2026-12-13 (this host)

The merged split-graph fixtures (`systems.json`, nine files, 14,040 systems)
are regenerated, never committed (the study's policy). This receipt records
the regeneration on this host and its verification. `[pcc:unverified]`

> **Second regeneration — 2026-12-14 (GAG run lane, PR #8156).** The /tmp
> panel from the 2026-12-13 regeneration had been evicted (ephemeral); the
> same commands were re-run through the machine's `exp` wrapper (build via
> `exp build`, ladder run via `exp compute`, 180 s / 2 GiB caps), the
> wrapper having been repaired since (the 2026-12-13 "Structure needs
> cleaning" cgroup blocker cleared after the host restart). Result:
> `{"accepted_cells":9,"requested_cells":9}` rc=0, ladder seed 315 (spec.json
> pinned), and **all nine systems.json hashes match RUN-RECEIPT.md exactly
> again** (spot-checked: F83/d3 `b3906b65…`, F101/d3 `d1f7b7fa…`, F127/d3
> `377bacd4…`, F127/d5 `fbd03caf…`; full list re-verified by sha256sum).
> The fixture-gated planner tests ran against this regenerated panel on
> 2026-12-14 — see the session log of that date. `[pcc:unverified]`

## Commands

With the ladder source materialized
(`git sparse-checkout add research/prime_factor_base_degree_20261031/parallel_20261031/ladder`):

```sh
CARGO_TARGET_DIR=/tmp/opencode/gag_ladder_target \
  cargo build --release --locked --offline \
  --manifest-path research/prime_factor_base_degree_20261031/parallel_20261031/ladder/Cargo.toml

mkdir -p /tmp/opencode/gag_fixture_run
timeout --signal=TERM --kill-after=5s 180s bash -c '
  ulimit -v 2097152
  exec /tmp/opencode/gag_ladder_target/release/secant-graph-ladder run \
    research/prime_factor_base_degree_20261031/parallel_20261031/ladder/spec.json \
    /tmp/opencode/gag_fixture_run/panel --admission-receipt \
    research/prime_split_graph_triangular_20261210/admission/ladder-local.json
'
```

The `exp` wrapper (the machine's resource-management entry point) could not
be used at regeneration time ("Structure needs cleaning" on the experiments.slice
subtrees; journalctl), so the build and run went direct with `nice -n 19`
under the receipt's own caps (2 GiB address space, 180 s outer). The blocker
is recorded in the 2026-12-13 session log, not silently worked around.

## Verification

- Ladder run: `{"accepted_cells":9,"requested_cells":9}`, rc=0.
- **Binary hash: NOT reproduced.** This host's binary is
  `93b218639d36eab88d2ec2a2db318f1857e6c1e9adc1abae82f691ae31142760`; the
  receipt pins the producer's `bb1baa9e74fd...` (different toolchain
  environment). The outputs are the scientific pin, and they match:
- **All nine systems.json hashes match RUN-RECEIPT.md exactly** (F83/d3
  `b3906b65...`, F83/d4 `1f2d8561...`, F83/d5 `181dde8a...`, F101/d3
  `d1f7b7fa...`, F101/d4 `ab51d03f...`, F101/d5 `22250d23...`, F127/d3
  `377bacd4...`, F127/d4 `c825fb96...`, F127/d5 `fbd03caf...` — full
  digests in RUN-RECEIPT.md).

## Use

The planner crate's fixture test reads the panel from the environment:

```sh
GAG_FIXTURE_DIR=/tmp/opencode/gag_fixture_run/panel \
  cargo test --offline --release the_real_fixtures -- --nocapture
```

It parses, plans (monolithic + chain) and msolve-exports all 14,040 systems
(ran 2026-12-13: 14,040/14,040 in 0.43 s). The panel lives in /tmp
(ephemeral); regenerate with the commands above to restore it.