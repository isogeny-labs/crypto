# Avoiding a fourth pencil

[Paper](../../papers/pencil-fourth/fourth.pdf) · [Frozen comparison](PROTOCOL.md) · [Claim map and self-review](REVIEW.md) · [Lean replay](proof/README.md) · [Next questions](LEADS.md)

For one prescribed pair in the synthetic incidence model of #7930,
put q=h/(gp), where h buys a new pencil and g buys a constant.
Suppose q grows without bound more slowly than log p. Both schedule
classes can stop on success. After subtracting three installation
prices, the draft gives the following optimal orders.

| Cost less 3h | Precommitted lengths | Adaptive lengths |
|---|---|---|
| Mean completion | gp log q | gp log log q |
| Hard cap at fixed confidence | gp | gp |
| Full rank first, either criterion | gp log p | gp log p |

When g grows in word units, the respective mean constants for one
pair are 1/2 and 2. The total cost retains leading term 3h for
that pair. The construction uses data from this target alone.

The proof counts third choices that cannot help even if sampled
without limit. It then uses observed gaps to decide how much to
spend on the second pencil. No performance measurements or
cryptographic conclusion. Independent review pending.
