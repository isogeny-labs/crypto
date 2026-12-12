# Cold single-target PDP decomposition cost

Task T-253, 2026-12-12. PR #7898. Lane: PR #7876 -> #7887 -> #7889 -> #7896 -> this.

Lazy split search (left half precomputed, right-half 2-sums generated on
demand, stop at the first verified hit) cuts the cold single-target PDP
decomposition cost from 1689 to 865 group additions on the p=4093 prime-order
fixture at density 1 (1.94x lower), on 200/200 matched targets, every
witness re-checked by exact group law. The miss case flips to the full table
(cold miss totals 160 vs 120); derived crossover at density d ~ 0.39.
Direct first-hit k-SUM is dominated 29x.

- `REPORT.md` — mechanism, declared falsification target, panels, decision.
- `native/` — Rust crate; `cargo test --release` 19/19, `cargo run --release` all hard checks pass.
- `native/runs/` — raw JSON (deterministic across runs).
- `pipeline.svg` — visual summary.

All values toy tier, group-addition units, `[pcc:unverified]`.