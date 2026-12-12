# Prime-field PDP relation-finding speedup

Task T-201, 2026-12-11. PR #7876.

Direct search for a drastic speedup in prime-field point-decomposition relation finding, excluding
external asymptotic papers. The study measures dilation/shift box selection, cheap coordinate-only
predictors, and a precomputed batch decomposition table.

- `REPORT.md` — mechanisms, charged measurements, falsification, and the remaining gap.
- `native/` — Rust crate; `cargo test --release` 10/10, `cargo run --release` all hard checks pass.
- `native/runs/` — raw JSON and complete console output.
- `pipeline.svg` — visual summary.

Result: no drastic single-target speedup found; box selection changes coverage but not work per
relation. A batch table gives a measured 3–6× lower setup cost per stored relation at toy scale
  (6.45× with the state-based DP builder at p=1019,m=3),
with setup and memory retained. Toy tier only; `[pcc:unverified]`.
