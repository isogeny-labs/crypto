# Portable adaptive order certificates

This package certifies an interval for the minimum specialization work over interleavings of fixed axis chains. The adaptive Lean search obtains a lower bound from an optimistic edge model and an upper bound from a legal witness. An additional replay replaces one unresolved interval on the optimistic route with its exact edge weight.

The schema-1 exporter retains the final edge intervals and writes the dynamic program's minimum lower-model suffix cost as the floor at each count state. Each row lists the legal edges in chain order. The header records the chains, the selected upper-model witness, and the starting lower and upper claims. The exporter decodes the generated certificate, checks the graph, and checks that the decoded intervals match the final model before it emits JSON.

Under the field-residue premise, `exportAdaptiveWitnessInput_sound` proves that an accepted export decodes to a valid graph and that every legal interval contains its actual replay weight. `solveAt_lowerTable` establishes the terminal zero and Bellman inequalities. The graph-only reviewer checks the table and witness. With the original polynomial and domains, the hybrid reviewer checks structural bounds and replays the remaining obligations, and the full reviewer replays each edge. [Export proof](projected/CheckOrderCertificate.lean) · [Dynamic program](projected/WitnessCeilingDP.lean)

## Two-chain fixture

| Additional replay budget | Lower claim | Upper claim | Hybrid edge replays | Full edge replays |
| ---: | ---: | ---: | ---: | ---: |
| 0 | 272 | 278 | 4 | 12 |
| 1 | 272 | 272 | 5 | 12 |

Both budgets select witness `[2, 3, 0, 1]`. The additional replay measures weight 24 at count state `[0, 1]` on chain 1. An independent Python calculation in the source workspace reproduced all twelve edge weights, all nine Bellman floors, and the minimum across all six legal orders. The package check verifies deterministic emission and acceptance by both Lean reviewers. It then raises the starting floor by one and requires rejection. [Input bundle](projected/order-certificates/witness-input.json) · [Budget-zero export](projected/order-certificates/adaptive-0.json) · [Budget-one export](projected/order-certificates/adaptive-1.json)

## Reproduce

Run `./check.sh` with Lean 4.19.0 and jq available. Set `LEAN` to an absolute executable path to use a particular installation. The script compiles the standalone imports and checks the three export-related theorems' axiom lists.

With the compiled imports on `LEAN_PATH`, the CLI invocation is:

```sh
fixture=projected/order-certificates
lean --run projected/CheckOrderCertificate.lean "$fixture/replacement-witness.json" \
    export-adaptive-witness "$fixture/witness-input.json" 1 > adaptive-order.json
lean --run projected/CheckOrderCertificate.lean adaptive-order.json hybrid "$fixture/witness-input.json"
lean --run projected/CheckOrderCertificate.lean adaptive-order.json inputs "$fixture/witness-input.json"
```
