# Self-review and failure cases

This is an internal check against the [protocol](PROTOCOL.md). See the
[paper](../../papers/relation-target/target.pdf) for derivations.
Independent mathematical review remains open.

| Possible error | Check |
|---|---|
| Treating a duplicate as an independent gain | The partition self-transition includes failures, duplicates and all edges internal to any component. Even a fresh third side of a triangle has rank gain zero. |
| Equating rank with feasibility | Prefixes su,ut and su,tv have identical ranks after every step. Only the first certifies st. The cut functional also works in characteristic two. |
| Conditioning on the next accepted pair | The symmetry argument is unconditional over prefixes. Given the prefix, a specified pair is already either connected or disconnected. A uniform new pair has the average disconnection probability. |
| Losing a factor of q | At n=2 the tail is (1−q)^m and the mean 1/q. At n=3, after the first valid edge full rank needs a different edge, giving mean (1+3/2)/q. The target needs the extra wait only two thirds of the time, giving 2/q. |
| Treating repeated fixtures as independent | §9 preserves the one-attempt probabilities and gives infinite mean for n>2. It falsifies transfer based on marginal histograms alone. |
| Differentiating a limit without control | The grid slopes are decreasing target tails divided by two. Secants squeeze them at differentiability points and continuity handles the threshold. |
| Using only a weak limit for the mean or a moving quantile | §§5–6 bound nontrivial small components relative to isolation, and integrate a separate variance bound on the left. The additive error integrates to O(log²(n)/n). |
| Letting a fast path skip failed cases | §7 builds and scans the whole budget and charges output verification on success. Adaptive doubling reads each attempt once and pays repeated searches. The direct search is charged on the same input. |
| Confusing an expected bill with a hard work bound | A deterministic cap of m attempts can still incur m valid-row charges. An arm saving one unit per valid row but paying 2mq extra setup loses in expectation. |
| Generalizing the pencil result | Identical dimension calculations can accompany either the independent source or the reused fixture. Conditional history, certificate semantics and cost evidence are missing. |

The proof checker verifies two components only. See [the map](proof/README.md).
The word model charges an external stream and assumes immutable receipts.
It does not estimate random-bit cost, resident bytes or measured elapsed time.
