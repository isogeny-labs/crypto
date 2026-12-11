# Auxiliary RR5 single-target integration

This bounded Rust interface connects the qualified auxiliary collector to one
persistent `RelationAdapter`. Input supplies one public target by coordinates,
a prime-order curve certificate, auxiliary generator/anchor/depth, presentation,
seed and limits. There is no scalar-hint field. Both presentations reconstruct
the same actual ordered base. Seeded masks depend only on the seed and subgroup
order; the common attempted prefix is identical even if one arm stops earlier.

`--check` validates metadata and reconstructs the base without collection.
`--collect` draws `R=[a]G+[b]Q`, calls the unchanged bounded collector and consumes
its validated relation prefix. The full original collector response is flushed
before consumption, including incomplete traversals, chart refusals and errors.
It neither retries failed masks nor discards duplicate/dependent relations from
the record. Recovery is checked again using the separate auxiliary arithmetic.
The identity target has scalar zero and requires no collection.

JSONL events are `begin`, `base`, then `mask`, `collection`, `attempt_end` per
attempt, and `summary`. A deadline reached after masking emits `attempt_end`
without a collection. Fatal input/setup errors emit `error`; the prior prefix
remains incomplete. Output failures stop immediately. A killed process may have
only a prefix: an external process receipt must retain its exit and resource
failure, and no missing summary may be treated as success. Each emitted event
is capped at 32 MiB. Bounds are 65,536 input bytes, 32 attempts, 60 seconds of
cooperative total budget, 20,000 input terms, 256 assignments and 16 actual base
points, within the existing F7/F31/F127/F8191 whitelist. A hard process/memory
limit belongs to the admitted launcher. Recovery after the cooperative deadline
is retained but exits incomplete. Exit codes: 0 input check or replayed recovery
within budget with no rejected rows; 3 incomplete; 2 input/setup/output-size
error; 1 output I/O failure.

The input generator and anchor are public parameters. Their selection/search
cost is **not** supplied by this interface; a cold experiment must retain and
charge its external receipt. The interface reconstructs the chain and base each
run and never imports base logarithms or a precomputed relation dictionary.

## Accounting boundary

Disjoint diagnostic timers cover validation, chain/base setup, consumer setup,
masking, collection, consumption, independent replay and event emission.
Unattributed time closes the interval to the summary. Input reading/parsing,
final summary serialization and process teardown require an external receipt.
The collector's own deadline starts inside the collection phase; the driver's
cooperative deadline starts before validation and setup.

`work.unit` is `bitop/v1`, but `work.complete` is false and `work.total` is null.
No wall-time conversion or ratio of partial counters is a full cost. The
prime F4 instrumentation omits pair selection, matrix assembly and sorting.
Chain/base arithmetic, field additions, some consumer work and independent
replay are also missing. Memory/control/allocation and instruction-audit
diagnostics remain separate, as required by `docs/units/BITOPS.md`.

Counters are retained without adding overlapping families: consumer setup is
inside consumer total; group/inversion events overlap expanded field products;
adapter inversions include their exponentiation products; collector traversal
figures overlap global F4 snapshots. Global snapshots assume an isolated process.
There are no `counted:` markers or complete-work assertions for those omissions.

The driver refuses `F4_FP_THREAD_OPS=1`, which changes the pinned field counter
to thread-local scope. The optional normalization counter is reported as null
with `norm_ops_available=false` when its `jv_bitops` tally is disabled. A numeric
zero from a disabled counter is not evidence of zero normalization work.

Counter-reporting correction: the original `e0398031c4` software snapshot
reported that disabled counter as zero and did not guard thread-local mode.
Its original validation, archive and source remain unchanged. This affected
diagnostic metadata; every prior total was already unknown and no actual F4
collection experiment was part of that qualification. The correction receives
its own integration identity and [receipt](VALIDATION.counter-metadata.json).

## Immutable sources and reproduction

The dependency revision remains
`bcd25017ba85f8926d9b9e2b6ce585bd9bcf2c91`. This crate is an additive overlay;
it does not modify the qualified collector, CLI or recovery snapshots.
`build.rs` requires that exact dependency HEAD and unchanged dependency paths.
It also requires `AUX_INTEGRATION_REVISION` to be a full commit whose
`Cargo.toml`, `Cargo.lock`, `build.rs`, `src/main.rs` and fixture bytes exactly
match the overlay. Both immutable revisions are emitted in the beginning event.

Use the materialized dependency worktree from the #7840 bundle recipe. Export
this directory from the chosen integration commit into it, then run with that
commit in `AUX_INTEGRATION_REVISION`:

```sh
cargo +1.99.1 test --release --locked --manifest-path research/smooth_p_plus_one_20261123/auxiliary-accounting/Cargo.toml -- --test-threads=1
cargo +1.99.1 build --release --locked --manifest-path research/smooth_p_plus_one_20261123/auxiliary-accounting/Cargo.toml
```

The current qualified integration is
`78d211c10f1b4cba8fbd4c37fd446e2f4661c6e3`. The original qualification
remains bound to `e0398031c4dac6ef0bc2b4ccb5f803bbb743273b`.
In a partial clone, `git archive` may request unrelated attribute objects. The
recorded qualification instead copied the five inputs listed in `build.rs`
with `git cat-file blob "$revision:$crate/$input"`; the guard checked their
bytes independently. No dependency source guard was relaxed.

Qualification uses `CARGO_BUILD_JOBS=2`, `RAYON_NUM_THREADS=1` and
`RUSTFLAGS='-C target-cpu=x86-64'` on x86_64 Linux. These flags alone do not isolate
inherited Cargo configuration or bind runtime shared-library contents. The
[post-merge #7840 audit](https://github.com/isogeny-labs/crypto/pull/7840#issuecomment-7636980895)
remains a runtime-admission requirement: bind effective configuration and
library bytes or an immutable runtime image before performance experiments.
Software tests and an executable `--check` do not grant that admission.

## Recorded software qualification

[VALIDATION.json](VALIDATION.json) binds the exact source, locked dependencies,
binary and [raw archive](evidence/software-qualification.tar.xz). All eight
release tests passed. The executable input check and explicit identity-target
control exited 0 with zero engine calls; the identity control independently
replayed scalar 0. Unknown scalar input exited 2, an output sink failure exited
1, and an altered overlay fixture was rejected at build time (exit 101). The
fixture was restored byte-for-byte. The archive retains the stalled export,
build/test logs, original requests, JSONL, stderr and exits. Its member hashes
can be replayed with `sha256sum -c SHA256SUMS` after extraction.

The receipt also hashes the resolved shared-library files observed after the
controls. This records file provenance; it does not establish isolation from
inherited Cargo or dynamic-loader configuration. The runtime admission flag
remains false. No supported-target F4 experiment or baseline measurement is
contained in this qualification.

[VALIDATION.counter-metadata.json](VALIDATION.counter-metadata.json) binds the
corrected source and binary to its separate
[raw archive](evidence/counter-metadata-qualification.tar.xz). The same eight
release tests passed, including unavailable-counter metadata, and release
compilation passed. Process-wide mode input checking exited 0; thread-local
mode was refused with exit 2 before collection. These controls made zero F4
engine calls. Original qualification artifacts remain byte-for-byte unchanged.

## Controls and sources

Tests inject response/mask seams private to this binary's test module. They
check rejection, attempt limits, persistent rank/deduplication, partial-prefix
recovery, independent replay, identical dense/chained input bases and masks,
stream order, timer closure and output failures. The positive recovery control
uses the explicit known target Q=G and supplied identity relation
O=[n-1]G+Q. It is not a collected relation. The only real collector test uses
its unsupported identity chart and makes zero engine calls. Public CLI calls
always use the qualified collector and seed-bound mask generator.

Sources: Petit–Kosters–Messeng, PKC 2016 sections 3.2/3.4
([primary paper](https://people.maths.ox.ac.uk/petit/files/16PKC_primeECDLP.pdf));
the qualified `auxiliary-collector`, `auxiliary-rr5` and native
`relation_adapter.rs`; and the existing study's `native/src/accounting.rs` and
`accounting/replay.rs` for phase/prefix design. The latter's Dickson bases and
measurements are different workloads and are not imported. KB MCP/CLI was
unavailable in this runtime; the recorded direct-source fallback applies.
This is integration work with no new mechanism claim.

Full primitive coverage, strongest applicable single-target native baselines,
matched cold comparisons, runtime provenance, and budget/pool admission remain
requirements of the larger research goal.
