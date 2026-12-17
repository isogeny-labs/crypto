# Retrospective export of the two existing tables

This is an in-sample archival conversion. The original local study had no prospective experiment.protocol/v1 registration, no external seed-manifest freeze and no pre-run S3 receipt. No old result is promoted. The canonical freeze is explicitly after the observations. The predeclared stopping rule refers to the full panel in [FOLLOWUP.md](../FOLLOWUP.md). The analysis hash refers to summary.awk, pinned before the clean replay that regenerated known values. The 60-second conversion budget concerns packaging only. [pcc:unverified]

Each row is a printed summary cell from one seed, degree, subset size and column. The rows are dependent. The same deterministic candidate is repeated because the seed labels the entire table. The historical generator consumes one sequential SplitMix64 stream per table. It lacks domain-separated per-case streams. There is no new random sampling, statistical test, timing claim or independent replication.

The export retains the 36 printed means and cell counts for the all-case triple strata. The full tables, including interior and degree-eight controls, remain in the parent. Verification checks the two input hashes, reconstructs each row, and compares actual values as well as validating the shared JSON schemas. A successful export validation establishes internal integrity only.
