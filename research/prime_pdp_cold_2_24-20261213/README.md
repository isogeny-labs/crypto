# Cold single-target PDP at 2^24: the cold-winner map flips with scale

Task T-675, 2026-12-13. PR #8094. Extends T-253/T-269 to the rank-closure
scale.

At 2^24 (p=16777259, prime order n=16773749): **cold, rho wins** (6353 vs
split 122663 / lazy 135453). **Warm, the split arm crosses at N=21** (query
393/target vs rho 6217). **The both-lazy arm never crosses** (23081/target,
~59x the split arm's query) -- the p=4093 cold-winner (both-lazy, PR #7898)
flips to full-split at this scale. The cold-winner map is scale-dependent
and must be quoted per scale. All arms 300/300 found, every decomposition
re-checked by exact group law.

- `REPORT.md` — design, declared falsification target, measurements, decision.
- `native/` — Rust crate; `cargo test --release` 20/20.
- `native/runs/` — raw JSON.

All values group-addition units, `[pcc:unverified]`.
