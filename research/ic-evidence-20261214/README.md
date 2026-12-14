# Archived index-calculus counter checks

This standalone Rust crate reads the existing records in the sibling research directories. It does not run the cryptographic solvers or change a leaderboard. All numerical comparisons below use producer records [pcc:unverified].

From this directory run

```sh
cargo test --release --locked
cargo run --release --locked
```

The only direct dependency is serde_json. The checks use assertions in release builds too. A negative control injects a tied counter and requires the strict comparison to reject it.

## Why the batch comparison holds across prices

For each matched pair from mt_fieldops_v5_20261112, take the smallest IC/BSGS ratio among inversion, multiplication, squaring and hash counts. The BSGS linear and native counters are zero. The IC values in those two coordinates are nonnegative. Thus every IC coordinate is at least that minimum times its BSGS counterpart. Nonnegative common weights preserve the inequality whenever the BSGS total is positive.

The minimum across all pairs for BSGS setting 1.0 is 1.10564940 [pcc:unverified]. The code checks each of four IC methods against each of three BSGS settings per group. This is a statement about the recorded counters. Memory limits, host timing and unrecorded operations remain outside the comparison.

## Other checks

- The Joux–Vitse comparison matches subgroup order and seed. It uses the supplemental completion at p = 1823, seed 17. The common square-root normalization cancels. Each seed gets equal weight in the geometric mean [pcc:unverified]. These are restricted-family controls.
- GHS checks the reported means against the frozen reference. The transfer comparison preserves unresolved lower bounds. Separate prices and reference choices remain distinct.
- Binary selection uses the observed minimum in each family. The decomposition check includes misses in the upper median and tests a hypothetical reuse of the same setup across the archived queries. A shared setup is a different workload from a cold query.
- The K3 check reconstructs the signed alphabet and fixture-8 slot numbering. It checks the submitted word heights and dictionary usage. This cannot establish minimality or projected relation rank. The geometric arithmetic check reconciles walk counts and field-operation components.
