# Target-dependent implicit labelled base: exhaustive toy result

Standing: `[pcc:unverified]` producer evidence only. This is a finite public-toy
implementation/coverage/cost observation. It is not a PCC claim, a general
random-target descent result, a growing-size comparison, or a wall-clock
speedup. No leaderboard, benchmark, or validation-gate row is added.

## 1. Construction and custody

The registered fixture is `icv1-fp7-tm5-7bc8be1d` (EC1
`EC1P7Cfphf080843839af`): `y^2=x^3+3x+17` over `F_101`, prime order 107,
generator `G=(0,44)`. The evaluator enumerates all 106 nonidentity targets. Its
fixture scalar is used only to construct the public point and compare the
returned answer; solver entry points receive public coordinates and public
seeds/labels only.

For four public anchors `A_i=a_iG`, the candidate is

```text
B_Q = { R != O : exists i, S3(x(R),x(Q),x(A_i)) = 0 }.
```

The native implementation evaluates the specialised S3 quadratic, including linear
degeneracy, lifts and canonicalises the ordinate, and recovers a public signed
source `R=epsilon Q+delta A_i`. Membership and source recovery use only public
coordinates and public group arithmetic. Each target receives a fresh base; no
relation or recovered scalar is shared between targets.

The base digest hashes only ordered public `(x,y)` coordinates. There are 53
distinct digests over 106 targets, and every target/negation pair has the same
digest. Thus the 53 count is exactly the negation-pair count, not a static-base
relabel or a label-only digest. Base size ranges from 6 to 8, with 816 entries
across all targets. `[pcc:unverified]`

## 2. Correctness and coverage

Deterministic pre-panel checks pass 8/8 and warnings-denied Clippy passes. They
cover the exhaustive curve order and generator, every field square-root branch,
S3 roots against signed group sums including degeneracy, public membership
against direct signed enumeration, negative membership, target-changed
coordinate digests, extraction kill with partial cost, rho identity and the
following call, seed replay, and relation recovery.

| Arm | Recoveries passing both checks | Bounded failures | Wrong recoveries |
| --- | ---: | ---: | ---: |
| Candidate implicit base | 86/106 | 20 query-cap exhausted | 0 |
| APS one-relation control | 100/106 | 6 query-cap exhausted | 0 |
| Same-target negation-map rho | 68/106 | 38 attempt-exhausted | 0 |

Every accepted scalar passes both the separately charged `[k]G=Q` replay and
the evaluator-only known-answer comparison. `[pcc:unverified]` Failed targets remain in the raw
records and in every expected-work total. `[pcc:unverified]`

## 3. Full failure-charged cost

Expected work per recovery is the sum of setup, extraction, relation search,
recovery, and verification over **all 106 targets**, divided by recoveries
passing both checks. The rho reference is its mean total over the same 106 targets, as
frozen before outcomes. Units are GAE under `group_adds + w*native_ops`.

| Arm | Total group adds | Total native ops | Expected work w=0 / 0.1 / 1 | Expected / rho w=0 / 0.1 / 1 |
| --- | ---: | ---: | --- | --- |
| Candidate | 7,416 | 67,326 | 86.232558 / 164.518605 / 869.093023 | 0.313240 / 0.562825 / 1.951033 |
| APS | 25,707 | 51,733 | 257.070000 / 308.803000 / 774.400000 | 0.933807 / 1.056428 / 1.738456 |
| Rho | 29,181 | 18,037 | 429.132353 / 455.657353 / 694.382353 | 1.558824 / 1.558824 / 1.558824 |

Rho mean work at w=0/0.1/1 is 275.292453 / 292.308491 / 445.452830. The frozen
candidate kill rule at w=0 does not fire (`candidate_kill=null`). Candidate
ordering reverses at w=1 and APS ordering reverses by w=0.1. Rho itself has 38
attempt-exhausted targets. These band and control-completion limits block any
comparative promotion despite the w=0 observation. `[pcc:unverified]`

### Exclusive phase totals

| Arm | Setup GAE/native | Extraction GAE/native | Search GAE/native | Recovery GAE/native | Verify GAE/native |
| --- | --- | --- | --- | --- | --- |
| Candidate | 4,134 / 0 | 2,104 / 17,248 | 488 / 49,820 | 0 / 258 | 690 / 0 |
| APS | 24,432 / 2,785 | 0 / 0 | 458 / 48,648 | 0 / 300 | 817 / 0 |
| Rho | 24,847 / 529 | 0 / 0 | 3,774 / 17,036 | 0 / 472 | 560 / 0 |

### Query and mechanism counters

| Counter | Candidate | APS | Rho |
| --- | ---: | ---: | ---: |
| Membership calls | 424 | 0 | 0 |
| Root lifts / source recoveries | 840 / 840 | 0 / 0 | 0 / 0 |
| Ambiguous sources | 24 | 0 | 0 |
| Relation queries | 2,434 | 2,381 | 0 |
| Failed queries | 2,348 | 2,281 | 0 |
| Zero relations | 86 | 101 | 0 |
| Unusable `B=0` relations | 0 | 1 | 0 |
| Rho steps | 0 | 0 | 3,774 |
| Rho restarts | 0 | 0 | 191 |
| Rho identity exits | 0 | 0 | 13 |
| Rho fruitless collisions | 0 | 0 | 200 |

The candidate therefore exercises real target-dependent membership, extraction,
source recovery, failed queries, and one-relation recovery. A relation on one
target is never used as evidence of descent on another. `[pcc:unverified]`

## 4. Reproduction and visual evidence

Final protocol/freeze:

- `PROTOCOL.md` SHA-256
  `0e070c3b581adf5f3911d5aac87ef7d5fadfb174ed405b9f7ebe200980c726d9`.
- `seed-manifest.json` SHA-256
  `b4308adda78f79b4f21b85007c0eb2352b484962e9af7f845bec82dc9787e249`.
- `FREEZE.v5.json` SHA-256
  `fb1bccacd20abe22f2270a3e7f29f59a4729c6a0abc15ab25349460c64686f18`.

Final artifacts:

| File | Bytes | SHA-256 |
| --- | ---: | --- |
| `runs/panel-v5/results.json` | 271,870 | `5898c2085daac8f22859cc4217e2726da9e39677441985fe7bbdf3b94992e589` |
| `runs/panel-v5/RESULTS.svg` | 1,905 | `953eb5eba2ab41dccfe5557428ac1c32ba72533834d127249846356f973bda4d` |
| `runs/panel-v5/RESULTS.pdf` | 2,469 | `6a64acfeda2614f69293c8d7e2cd9a7fdbd465a5a52b4cf1309013f75c9490a9` |
| `runs/panel-v5/RESULTS.png` | 73,516 | `ce50018352e3978072024d535f2c9e08f45a1b0bbae40efc8fb0a949bb6714d9` |

The replay's JSON/SVG/PDF are byte-identical to the final panel. A separate
v4/v5 comparison after removing only `freeze_sha256` and `protocol_sha256`
accepts every mathematical record. This is same-source deterministic replay,
not independent verification or a noise estimate. The SVG/PNG was visually
inspected and is unclipped. `file` recognizes the PDF as PDF 1.4 with two pages;
this model cannot directly read PDF input.

Commands from this directory:

```sh
cargo test --release --manifest-path native/Cargo.toml
cargo clippy --release --manifest-path native/Cargo.toml -- -D warnings
cargo run --release --manifest-path native/Cargo.toml -- run --root . \
  --freeze FREEZE.v5.json --out runs/panel-v5
cargo run --release --manifest-path native/Cargo.toml -- run --root . \
  --freeze FREEZE.v5.json --out runs/panel-v5-replay
cmp runs/panel-v5/results.json runs/panel-v5-replay/results.json
cmp runs/panel-v5/RESULTS.svg runs/panel-v5-replay/RESULTS.svg
cmp runs/panel-v5/RESULTS.pdf runs/panel-v5-replay/RESULTS.pdf
rsvg-convert -w 1000 -h 620 runs/panel-v5/RESULTS.svg \
  -o runs/panel-v5/RESULTS.png
```

No wall time was collected and no unisolated local timing comparison was made.
The pre-run and post-run checkpoints are under
`s3://clyde-frog/checkpoints/crypto/research__target-dependent-implicit-base-20261211/`.
Raw evidence is stored under
`s3://clyde-frog/store/target_dependent_implicit_base_20261211/` with the same
relative panel paths; `SHA256SUMS` binds the local and downloaded bytes.

## 5. Preserved implementation history

- V1 was unused pre-review custody and is preserved as
  `PROTOCOL.v1.md`/`FREEZE.json`.
- V2 panicked before results on an intra-iteration rho identity. Its exact
  no-result transcript is `runs/panel-v2.stderr.log`; it is not a scientific
  negative.
- V3 fixed rho and completed/replayed the panel, but its SVG footer named the
  wrong freeze file. V3 raw output is preserved.
- V4 changed only that footer to the actual freeze SHA-256. V5 contains only
  prose-lint and versioned-custody edits. Scientific inputs, seeds, budgets,
  counters, and verdict are unchanged.

## 6. Sources and scope

The pre-freeze source review is in `PROTOCOL.md` §8: KN-OPEN-020
(`source:b410da74d4c42000353bf4e5beb39c57`), the APS native report/source,
paired-S3/S3-discriminant controls, APS 2018 DOI
`10.1016/j.ffa.2018.01.009`, and the ecdb fixture record. KB revision was
`d47bbc4827ae4884b5df841f6110b2f2` (ready, lexical current, hybrid not built,
refresh 2026-11-20); current committed files supplement it.

The scoped implementation and exhaustive toy census are complete. Any broader
statement requires a new protocol with stronger matched-rho completion,
independent replay, growing sizes, and full applicable validation gates.
