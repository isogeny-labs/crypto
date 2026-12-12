# Self-review of the analytic draft

External review remains open. Each section number points to the
[manuscript](../../papers/quadratic-batch/batch.pdf).

| Risk | Check |
|---|---|
| Incomplete or ambiguous receipts | §2 and [Lean](proof/README.md) check distinct roots against sum and product. At x=b/2 a reflection is a stay. The double root earns no edge. |
| Confusing possible rows with rows in hand | Two distinct coefficients support a path. A prefix with just one observed edge of that path may still miss the target. No support edge is supplied for free. |
| Ignoring target position | For the path in §2 take labels 0 and 1 or 0 and 4. They require one and six different edges respectively. The first fixed pencil cannot reach the latter pair. |
| Transferring the repeated-pair control | §3 credits the [#7905 reviewer](https://github.com/isogeny-labs/crypto/pull/7905#issuecomment-7645290361). Condition on a successful block, then subtract the unused portion of that block. At L=1 the formula gives 2p for q=(p−1)/(2p). At p=3 each matching has one pair and the control agrees exactly. |
| Missing partial blocks or repetitions | §4 averages powers of each transition, including self-transitions. Taking a power of the average instead would incorrectly refresh every draw. At m=0 the mass is on the singleton partition. |
| Treating within-block edge counts as independent | §5 sandwiches increasing events with Poisson counts. It conditions on the entire pencil schedule before splitting counts. Neither artificial graph is an independent research observation. |
| Weak mixing at the largest intermediate L | At fixed positive m/p there are at least a constant times log²p blocks. The entry frequency threshold times the number of blocks grows at least as √log p, and the squared Fourier threshold times that count grows as log^(3/2)p. Both exceptional bounds beat every fixed power loss. |
| Losing the fixed target after conditioning | §6 analyzes sizes conditionally, then uses affine symmetry only after removing the conditioning. The permutation need not preserve an individual pencil. |
| Using weak convergence for a moving quantile | §7 controls joint isolated vertices and larger components relative to the rare-event scale. The extra condition p exp(−x) → 0 applies to the full-rank equivalent only. |
| Unbounded waits on bad histories | §§8–9 use independent restarts to dominate the integrated tail. A rare repeated pencil can affect an additive mean estimate for very large L, so only a relative mean equivalent is claimed there. |
| Hiding processing cost | §10 gives an identical-input direct baseline. The table is initialized for one target. Root checks and receipt reads are charged again for the output. Exact uniform draws have a declared price. The order bound concerns words, not machine time. |

The finite matrix law can be large and is only an analytic device.
The actual certificate procedure does not construct this matrix.
No simulations, empirical findings or cryptographic claims are included.
