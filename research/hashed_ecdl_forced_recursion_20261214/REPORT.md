# Forced small recursion of `hashed-ecdl-tensor`: correctness and counted cost

2026-12-15 (UTC), OpenCode subagent, branch
`opencode/hashed-ecdl-forced-recursion-20261214`, PR #8351. Protocol:
`PROTOCOL.md` in this directory, frozen before the run. Every number below is
`[pcc:unverified]`.

This is a correctness and cost observation on **forced cells only**. It is
not a measurement of the hashed factor-base method at any size where its
recursive step could be used, and it says nothing about ECDLP, Pollard rho or
any curve.

## Result

**Correctness.** Forced on the smallest cells, the recursive step returned the
same count as independent direct contraction on all 12 cell/layer
combinations run (table below). The assertions in the test
`forced_recursion_counted_cost_against_direct_contraction` compare the two
values as ring elements, and the test passed. The crate's existing forced
tests also pass unchanged in the same run:

- `forced_small_packet_recursion_matches_independent_direct_contraction`
  (eight one-edge cells, one forced layer);
- `coupled_nested_contraction_preserves_old_packet_creation_precision` (two
  layers);
- `three_nested_contractions_reach_the_third_child_and_match_direct_count`
  (three layers, visit counts `[1, 20, 412, 9_080]`);
- the coupled-port, port-mass and symmetric-child controls.

**Cost.** On these cells the forced recursive path costs far more counted
steps than direct contraction: between about 4,700 and 82,000 times at one
layer, about 564,000 times at two layers on the one-edge cell and about
5,676,000 times at two layers on the two-edge cell. No cell was cheaper.

| cell | layers | count | direct steps | forced steps | forced / direct |
| --- | ---: | ---: | ---: | ---: | ---: |
| A tables 3/3, labels 0/3 | 1 | 2 | 18 | 84,622 | 4,701 |
| A tables 3/3, labels 3/0 | 1 | 2 | 18 | 1,120,638 | 62,258 |
| A tables 2/2, labels 0/3 | 1 | 1 | 15 | 83,274 | 5,552 |
| A tables 2/2, labels 3/0 | 1 | 1 | 15 | 1,033,998 | 68,933 |
| A tables 1/2, labels 0/3 | 1 | 0 | 14 | 85,158 | 6,083 |
| A tables 1/2, labels 3/0 | 1 | 0 | 14 | 1,061,898 | 75,850 |
| A tables 0/3, labels 0/3 | 1 | 0 | 12 | 77,794 | 6,483 |
| A tables 0/3, labels 3/0 | 1 | 0 | 12 | 987,618 | 82,302 |
| B tables 2/3, labels 0/3 | 1 | 1 | 15 | 83,442 | 5,563 |
| B tables 2/3, labels 0/3 | 2 | 1 | 15 | 8,459,046 | 563,936 |
| C tables 6/6, labels 0/3 (two edges) | 1 | 2 | 30 | 370,840 | 12,361 |
| C tables 6/6, labels 0/3 (two edges) | 2 | 2 | 30 | 170,290,436 | 5,676,348 |

Ratios in the table are rounded from the exact step counts, which are the
record. Every cell has one or two edges, which direct contraction sums in 12
to 30 steps; the recursive path pays for packing, mode generation, child
construction and Hermite reconstruction regardless of that size.

## What the unit is

The unit is `Meter::used`, the crate's own count of charged primitive steps.
The crate calls it a diagnostic inventory, not a calibrated cost. A step is
not the same work in both paths, so these are counted-step ratios only. No
wall time was recorded. The second run of the test reproduced all 12 lines
byte for byte.

## What the documentation says about real sizes

`docs/hashed-ecdl.md` ("Algorithm and finite-size behavior") and the crate
`README.md` give the reason the recursion is not used at real sizes:

- The implementation transcribes the source's admission guards literally.
  The recursive branch is entered only when `u > 0`, and the source sets
  `u = floor(ceil(log2(s)) / 131072)` for network-size parameter `s`. The
  document calls the resulting threshold "astronomical": `u` is zero for all
  practically addressable networks.
- On a 64-bit host this is a hard boundary rather than a practical one. The
  size parameter has at most 64 significant bits, so `u` is zero for every
  representable edge count. The test
  `usize_backend_cannot_enter_the_strict_source_branch` checks this at
  `usize::MAX` and passes in this run.
- So at every size the implementation takes the manuscript's finite-size
  fallback: direct summation, or the functional path for built-in encodings.
  `last_backend` reports `Direct`, `Functional` or `Recursive`, and the
  document says a functional leaf is not a measured fast contraction.
- The forced tests "bypass size/shrink admission only and compare the same
  kernel, modes, packet entries and reconstruction with independent direct
  contraction". The crate `README.md` and `FINITE_SIZE.md` add that no
  practical or asymptotic performance result is claimed and that scientific
  performance validation of the source packet recursion remains open.

The sibling lead record `LEAD-EXO-hashed-factor-base-tensor-ecdl` says the
same about the replayed executions: all 416 rows of the counted-S v2 run
(306 verified, 110 exhausted) used the finite fallback with `root_u = 0`, so
"the recursive kernel was unexercised" refers to those measured cells, not to
the forced unit tests. The forced tests exercise the kernel on one- and
two-edge cells; no run has exercised it on an admitted size, because no such
size is reachable in this representation.

## Sources checked

- Repository: `docs/hashed-ecdl.md`, `crates/hashed-ecdl-tensor/README.md`,
  `src/contraction.rs`, `src/contraction/recursive.rs`,
  `src/contraction/coupled_controls.rs`, read in full where relevant.
- KB `source:07e5d98af18cd266c589f5df3951c24a`
  (`crypto-autoresearcher:knowledge/leads/ecdlp/exotic/LEAD-EXO-hashed-factor-base-tensor-ecdl.yaml`):
  which cells were replayed and what "unexercised" refers to.
- KB `source:292a4a43a6b9a268efa5131d2ce21443` (crypto session log
  2026-11-01) and `source:3c48fa20f4b3458f7eb6af0410f228be`
  (`DEC-20261031-77e2b3`): the 10--16-bit rows never exercised the recursive
  recurrence; `root_u = 0` on 64-bit builds.

## Run

- Source commit under test: `ea15ddad637aee35088fd9450a76ddf3880422c1` plus
  the added test (committed in the same PR).
- `cargo test --release -p hashed-ecdl-tensor -j 4` through `exp build`:
  303 passed, 0 failed (`cargo_test_release.log`).
- The cost test with `--nocapture`, twice (`forced_cost_nocapture.log`,
  `forced_cost_rerun.log`).
- `rustc 1.100.1 (20ddd0171 2026-11-25)`, release profile, one test thread,
  AMD Threadripper PRO 9975WX, confined to the batch CPU pool by `exp`.
- The sparse checkout had to add two research directories
  (`curve25519_subex_pivot_20261125`, `bounded_treewidth_multiplier_sat_20261208`)
  because the crate's existing tests compile fixtures from them with
  `include_str!` / `include_bytes!`.

SHA-256 of the raw outputs: `SHA256SUMS`.

## Not attempted

- Any admitted-size run: impossible in this representation (see above).
- Wall-clock timing, an external-tool comparison, or a comparison with any
  other unit.
- Any curve, relation or ECDLP instance: the cells are fixed truth tables.

## Next step

The lead record's option (a), an independent audit of correctness and of the
complexity proof of the source recursion, is the remaining check that this
observation does not provide; the cost of the kernel at a size where it could
win cannot be measured natively until the size parameter exceeds 64 bits.
