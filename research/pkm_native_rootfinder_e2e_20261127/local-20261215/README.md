# Rust PKM end-to-end results

**Scan had the lowest median PKM time on both factor bases across all three selected 13-bit curves.** For the degree-32 Vélu base, 144 complete calls took 575.35 ms with scan and 299,520.78 ms with F4. The ratio of totals was 520.6×. Including process startup, exit and independent parent verification, the same comparison was 1,613.75 ms versus 300,615.21 ms, or 186.3×. The matched negation rho reference was faster than every PKM variant. [pcc:unverified]

## Median time per target in milliseconds

Each row covers 144 measured executions. The full method includes setup, unsuccessful relation trials, linear algebra, recovery and in-child verification. Process plus audit adds process overhead and the parent's independent scalar check. Both exclude construction of the public target. The two columns are separate measurements and must not be added together.

| Base and method | Full method | Process plus audit | Peak RSS, KiB |
|---|---:|---:|---:|
| Vélu scan | 3.478 | 10.598 | 18,016 |
| Vélu scan duplicate | 3.315 | 10.490 | 18,008 |
| Vélu resultant-GCD | 5.805 | 11.983 | 18,076 |
| Vélu F4 | 2,037.713 | 2,044.133 | 22,540 |
| Interval scan | 3.859 | 11.746 | 17,948 |
| Interval resultant-GCD | 6.352 | 13.044 | 17,992 |
| Interval F4 | 13,943.541 | 13,974.275 | 35,388 |
| Negation rho | 0.378 | 7.303 | 14,364 |

## Paired Vélu comparison

Each curve has 48 matched observations per arm from eight targets and six rounds. The ratio and descriptive 95% interval use ECBench's paired method-call totals, with F4 divided by scan. The last column divides the duplicate scan total by the original scan total.

| Curve seed | Scan median, ms | Resultant-GCD median, ms | F4 median, ms | F4 / scan [95% interval] | Duplicate / scan |
|---|---:|---:|---:|---:|---:|
| 20261185 | 3.017 | 5.917 | 1,841.388 | 564 [489, 650] | 1.383 |
| 20261221 | 2.446 | 5.017 | 2,034.512 | 728 [649, 818] | 1.028 |
| 20261276 | 5.556 | 6.233 | 2,340.739 | 406 [369, 446] | 1.008 |

**Use scan first for this panel.** On the third curve, resultant-GCD divided by scan was 1.090 [0.967, 1.228]. The interval includes parity. That curve also favored resultant-GCD when the harness priced otherwise unpriced work at 0.1 or 1 group-addition equivalent per operation. At zero weight, the measured group-operation counts tie across backends on each base. The original decision rule therefore remains unmet. Retain resultant-GCD as a candidate and avoid changing the global default on this evidence alone. [pcc:unverified]

## Verification and scope

The three plans matched the archived arms, public targets and all scheduled execution seeds. All 1,152 measured answers and 192 warmups verified. Native full replay passed for all 1,152 measured records. Each audit reported zero problems. The curves reuse the historical selection. This comparison cannot establish scaling, global backend superiority, or the gain attributable to a patch. The earlier 3.695× result compared factor bases in a separate experiment. [pcc:unverified]

All records earned L0 on a virtualized Intel Xeon Platinum 8573C host. ECBench pinned the measured child but could not move all other threads or read CPU and memory pressure. Zero pairs met L2. Timing and intervals are descriptive local observations. The first curve's duplicate scan total differed by 38%, illustrating sensitivity to outliers. No formal Iso Lab qualification or cloud execution occurred. [pcc:unverified]

## Reproduction and files

The release build used Rust 1.99.1, four build jobs, no default features, and the locked dependency set at commit 07fc6ef5662ed2f8ac4d2e36c8f945f608a1d8c2. The input specifications and historical plans are in inputs. The three run directories contain the sealed records. The verify files contain the full audit receipts. The table, band, resources and pairwise JSON files give detailed comparisons. In summary.csv, curve 0 pools all three curves. The raw summary uses one row per arm and curve plus the pooled rows.

The archived run.sh records the commands used in this workspace. To reproduce the summary, compile summarize.rs with Rust 2021 and the release build's serde_json library, then run it from the extracted directory. The plans argument checks the schedule. To conduct a fresh run, use a new output folder containing the script and inputs, adjust the helper path in the script, and call it from the repository root. Existing session directories are never overwritten.

## Check the archive

The local run used the owner's explicit exception for the cloud checkpoint and expired deadline. No S3 upload or formal benchmark record is asserted. The native comparison files include descriptive intervals for the method timer. Below L2, they cannot establish a timing claim.

From this directory, verify the archive, then check the original files and rebuild the summary using the measured checkout's release dependencies. Set DEPS to that checkout's absolute target/release/deps directory. The formatted Rust source here corresponds to the original source retained in the archive.

```sh
sha256sum -c runs.tar.xz.sha256
tar -xJf runs.tar.xz
(cd runs && sha256sum --quiet -c SHA256SUMS)
rustc +1.99.1 --edition 2021 summarize.rs -L "dependency=$DEPS" --extern serde_json="$(find "$DEPS" -name 'libserde_json-*.rlib' -print -quit)" -o runs/summarize
(cd runs && ./summarize plans && ./summarize > regenerated.csv)
diff -u summary.csv runs/regenerated.csv
```

To reproduce the archive from a fresh extraction before adding files, use the following command.

```sh
tar --sort=name --mtime='2026-12-15 00:00:00Z' --owner=0 --group=0 --numeric-owner --mode='u+rwX,go+rX,go-w' --format=gnu -cf - runs | xz -6 -T1 > repacked.tar.xz
cmp runs.tar.xz repacked.tar.xz
```
