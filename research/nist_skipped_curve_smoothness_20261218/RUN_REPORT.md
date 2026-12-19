# Run report — NIST/ANSI skipped-curve smoothness

**Run hash ID:** `sha256:8c8d07c1638a2bff2f7e12e3d458f192c64dc0f6f55b9dac5c4d96fd33e33532`
(digest of `results/rust_verifier.json`).

## Scope

Independent check of the arithmetic property distinguishing skipped candidates
in the NIST/ANSI lrand48 prime-curve streams. The work evaluated curve-level
invariants, then validated the significant `n−1` smoothness characteristic on
independent prime-order candidates. No ECDLP weakness, performance or pcc
claim is made.

## Reproduction

```sh
cargo run --release --bin nist_skipped_smoothness
cargo test --release --bin nist_skipped_smoothness
```

The verifier reads `data/curves.json` and `data/factorizations.json`, recomputes
all smoothness values, runs 50,000 stream-matched bootstrap trials with seed
12345, verifies the factorization products, and writes
`results/rust_verifier.json`.

## Completed checks

- Reference data: 10 published and 11 skipped candidates, including p384 and
  p521 published curves.
- Independent control: 71 prime-order, correct-bit-length candidates from a
  resumed 60,000-position scan over the p239, p192, p224 and p256 lrand48
  streams.
- Published `n−1`: mean 7.10 small factors, mean log2 smooth fraction 0.098.
- Skipped `n−1`: mean 5.45 small factors, mean log2 smooth fraction 0.083.
- Independent `n−1`: mean 4.31 small factors, mean log2 smooth fraction 0.059.
- Stream-matched bootstrap: published smoothness is a significant outlier
  (original Python analysis p = 0.00174 and 0.00116; native Rust verifier
  p = 0.00190 and 0.00104, 50,000 trials each, seed 12345); skipped is not
  significant (original p = 0.12012 and 0.11526; Rust p = 0.11986 and 0.11342).
- `n+1` does not show the same smoothness pattern, and `n−1` smoothness is
  essentially uncorrelated with small-Elkies count (correlation about −0.13).
- Exact P-256, P-224 and prime192v1 factorization products verified by the
  native Rust verifier.

## Sources and implementation history

- `seeds.go` and Valsorda's bounty post supplied the lrand48 streams and
  candidate lists.
- PARI/GP 2.17.3 `ellsea` computed candidate orders.
- The first long scan was interrupted by a harness restart. It was resumed
  from `curve_validation_cache.json` and 48 resumable shard files under
  `scan_resume/`; `resume_scan.py` was used only for collection. Final
  verification is native Rust, not the collection scripts.
- The independent prime-order set is `data/curves.json`'s `independent` array.
  No candidate was added merely because it supported the hypothesis.

## Model and execution record

- Analysis and implementation: **Kimi K3.1 Pro, OpenCode harness**.
- Host: Linux x86-64, AMD Threadripper PRO (64 threads), 91 GiB RAM. Long
  curve-counting and build jobs ran through the machine's `exp` cgroup wrapper
  (`exp compute` / `exp build`); the verifier itself is deterministic and needs
  no network or special hardware.
- Literature/hypothesis memos: **claude-mythos-5-1**, high effort, submitted
  through the user's Delphi Anthropic Message Batches API (four prompts).
- Validation: local Rust verifier, assertions, and 50,000-trial deterministic
  bootstrap. Exact command outputs are in `results/`.

## Test results and an unrelated base failure

- `cargo check --bin nist_skipped_smoothness`: PASS.
- `cargo run --release --bin nist_skipped_smoothness`: PASS; all assertions
  and factorization products verified; `results/rust_verifier.json` generated.
- `cargo test --release --bin nist_skipped_smoothness`: **3/3 PASS**.
- `cargo test --release --lib`: fails before running tests with pre-existing
  unresolved imports `crate::field::{Fp,Fq}` in
  `src/cryptanalysis/elliptic_net_lhalf/summation.rs` (lines 352 and 713).
  This PR does not touch that module; the failure is recorded as a base-tree
  issue, not silently treated as a pass.

## Limits and open items

- The `n−1` result supports an arithmetic selection characteristic consistent
  with Pocklington-friendly primality certification. It does not prove the
  original generator's intent and does not explain every skipped candidate.
- The small-Elkies and class-number-proxy results remain secondary and are not
  presented as a primary selection rule.
- No full generalization to other curve families or other generators is made.
- `[pcc:unverified]` until independent review; no PCC claim was minted.
