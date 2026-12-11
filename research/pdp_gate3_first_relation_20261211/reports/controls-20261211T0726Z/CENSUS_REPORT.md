# PDP-gate 3 deterministic RCB rational census

Standing: `[pcc:unverified]` producer evidence only. This is a finite public-toy correctness/census result, not an F4, solving-degree, first-relation-cost, EKS-performance, end-to-end ECDLP, or matched-rho result.

[SVG](census.svg) · [PDF](census.pdf) · [aggregate JSON](summary.json) · [raw archive](../../runs/controls-20261211T0726Z.tar.xz) · [protocol](../../PROTOCOL.md).

## Result

The substituted complete RCB system passed every frozen rational-soundness control at p=769 and p=12289, t=2,3:

| Observable | Count |
|---|---:|
| Executed census cells | 12 |
| Explicit absent-plantC skips | 4 |
| Candidate tuples evaluated | 9,024 |
| Accepted reference encodings | 168/168 |
| Field-equation checks | 105,768 |
| CLI numeric-RCB pair checks | 1,092 |
| Missing reference tuples | 0 |
| Spurious rational acceptances | 0 |
| Field-equation failures | 0 |
| Numeric-RCB failures | 0 |
| Target-check failures | 0 |

The candidate uses two substituted general-a RCB Algorithm-1 additions with three free ordinates. Its composed target equations have total degree at most ten. The independent checker rejects the zero projective vector and verifies every accepted signed tuple against the full-point target. [pcc:unverified]

The old generic chart's x-only terminal S3 can produce sign-forgetting candidates; those are charged and rejected by the full-point target check. No such candidate was accepted by the RCB system in these cells. This finite observation does not measure `D_quot`, closure slack, F4 degree, or first-relation work.

## Controls and reproduction

All 13 native unit tests passed before the CLI census, including exhaustive p=769 RCB pair parity, projective scaling, canonical census controls, old-chart spurious rejection, mutated-target rejection, and reducer controls. The reporter adds a reducer/PDF test.

```sh
CARGO_BUILD_JOBS=1 CARGO_INCREMENTAL=0 CARGO_PROFILE_DEV_DEBUG=0 \
  cargo test --no-default-features --example pdp_gate3 \
  --example pdp_gate3_first --example pdp_gate3_analyze

research/pdp_gate3_first_relation_20261211/controls.sh \
  research/pdp_gate3_first_relation_20261211/runs/controls-20261211T0726Z

CARGO_BUILD_JOBS=1 CARGO_INCREMENTAL=0 CARGO_PROFILE_DEV_DEBUG=0 \
  cargo run --no-default-features --example pdp_gate3_census_report -- \
  research/pdp_gate3_first_relation_20261211/runs/controls-20261211T0726Z \
  research/pdp_gate3_first_relation_20261211/reports/controls-20261211T0726Z/summary.json \
  research/pdp_gate3_first_relation_20261211/reports/controls-20261211T0726Z/census.svg \
  research/pdp_gate3_first_relation_20261211/reports/controls-20261211T0726Z/census.pdf
```

The raw archive is deterministic and content-addressed in `s3://clyde-frog/store`; `runs/.artifacts.json` pins archive SHA-256 `e1f37a696a4e5bd6d0f0901ac2269ff8af04c034ef5b81c630c371fb70855405`. Remote verification reported no problems. The SVG was rendered and visually inspected after correcting a footer overlap; the PDF text was independently extracted and checked.

## Decision and remaining obstruction

The direct RCB encoding survives the frozen finite rational-soundness controls. This admits the representation for a future admitted solver comparison; it is not evidence of a lower-cost relation oracle.

The requested first-relation/cost comparison remains unexecuted. It requires the committed source/protocol, a successful resume checkpoint, and the EKS/isolation route specified in `PROTOCOL.md`. No unisolated local timing or counted-work comparison is substituted. The m=4 admission gate remains closed.

The finite PDP-gate 2 whole-union kill is preserved unchanged and is not promoted to an asymptotic lower bound.
