# Extend the PDP cold-mechanism scaling to bigger prime fields

Task T-293, 2026-12-12. PR #7923. Cold lane: #7898 -> #7899 -> #7910 -> this.

Ladder beyond p=2^22 into p ~ 2^24..2^28: the density-1 winner is both-lazy
bounded across the whole ladder (5.9x, 4.8x, 5.2x below the full table),
matching the 2^22 measurement. Below-DP is confirmed at 2^24 where the DP is
still measurable (split 16,640 states vs DP 8,513,280; construction 33,280
vs 48,192,560 — 512x fewer states, 1448x cheaper) and carried by a derived
analytic bound where the DP is infeasible (named gap, never silent). At the
2^24 multiplier-2 cell (density 0.54) right-lazy wins — the map's density
cutoff moves with the box, as the crossover study predicted. All witnesses
re-checked by exact group law.

- `REPORT.md` — design, declared falsification target, cells, decision.
- `native/` — Rust crate; `cargo test --release` 20/20, `cargo run --release` all hard checks pass.
- `native/runs/` — raw JSON (deterministic across runs).
- `pipeline.svg` — visual summary.

All values group-addition units, `[pcc:unverified]`.