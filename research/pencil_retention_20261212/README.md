# Memory at the first switch

[Paper](../../papers/pencil-retention/retention.pdf) · [Protocol](PROTOCOL.md) · [Claim map and review](REVIEW.md) · [Lean](proof/README.md) · [Leads](LEADS.md)

Follow [#7959](https://github.com/isogeny-labs/crypto/pull/7959) on
one fixed incidence difference. The two implementations make the
same purchases and choose the same path. Only the party responsible
for finding trace positions changes.

| Evidence at final submission | Bits carried just before sum two |
|---|---|
| Sampler gives receipt indices | (1/2+o(1))p log₂ p, sharp to leading order |
| Checker supplies indices in a paid pass | At most (p−1)/2+O(log p) |

The first lower bound holds in expectation and with high probability
for all qualifying policies. Both upper bounds hold on every path
for the given implementations. See §§1–2 for the joint deadline,
mean and failure conditions and §§19–20 for the price assumptions.
Both keep a separate sealed trace and pay for verification.

This is an analytic draft for a synthetic index-calculus model.
Independent mathematical review is pending. There are no new runs,
cryptographic conclusions or claims of a generic complexity advantage.
