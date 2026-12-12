# How long is one relation certificate?

[PR #7994](https://github.com/isogeny-labs/crypto/pull/7994) · [Illustrated paper](../../papers/pencil-length/length.pdf) · [Frozen protocol](PROTOCOL.md) · [Review map](REVIEW.md) · [Lean and replay](proof/README.md) · [Leads](LEADS.md)

Fix the two labels before collecting synthetic incidence rows. Count
each submitted term, including repetitions, cancellations and failed
submissions. On explicit failure without submission count zero.
Also measure the support of the net successful combination.

Write R* = √(p/(ηδ)). For the [stated prices and limits](PROTOCOL.md)
the draft derives the following optimal orders for both counts.

| Quantity | Order |
|---|---|
| Unconditional mean | √p |
| Worst-case cap | R* |
| Probability of exceeding r for √p ≤ r ≤ cR* | p/r² |
| Second raw moment | p log q |

The tail comparison uses sufficiently small fixed c. One policy
attains the upper orders and satisfies the earlier mean allowance
for sufficiently large fixed D. Its mean work is
3h + gp(2A − 1.5 log A + O(1)).

The number of terms differs from the number of paid receipts. The
construction uses O(p) sampler and O(p) checker words, plus O(1+N)
sealed trace words for N draws. It does not claim the compact peak of
#7986. Independent mathematical review remains open. No experiments
or end-to-end comparison with generic algorithms.
