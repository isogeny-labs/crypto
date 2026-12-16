# Prime-field cube-root ECDLP: new decomposition-oracle leads

Task T-194, 2026-12-11. PR #7867.

The recorded cube-root lane is blocked by the decomposition oracle: generic balanced 3+3 MITM costs
about `p^1/2` per residual, while the Kaarelson mirror's counting engine uses a partial-sum DP and a
lexLeast walk. This study derives new leads and executes the first: an **algebraic Semaev-chain
counting oracle** with exact prefix constraints, cross-checked against the DP and brute force and
used in end-to-end toy scalar recovery, including the general-m chain at m=6 on the smallest fixture. A content-addressed root cache across lexLeast prefixes is
also implemented and measured.

- `REPORT.md` — the derived leads, S3 quadratic derivation, cost model, measured evidence,
  falsification conditions, remaining gap, and source receipts.
- `native/` — standalone Rust crate. `cargo test --release`: 10/10. `cargo run --release`: all hard
  checks pass; writes `native/runs/raw-result.json` and `native/runs/run-output-20261211.txt`.

Scope: toy/synthetic prime-field curves only; no deployed target, no cube-root or rho claim;
`[pcc:unverified]` throughout. The general algorithm remains open; the report names the next
discriminating experiments.
