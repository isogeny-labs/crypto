# The price of leaving the first pencil

[Paper](../../papers/pencil-commitment/commitment.pdf) · [Frozen comparison](PROTOCOL.md) · [Claim map and self-review](REVIEW.md) · [Lean](proof/README.md) · [Leads](LEADS.md)

For a single prescribed incidence difference, the second sum
determines where the first receipts will be needed. Leaving the
first pencil early can leave gaps on both sides of an endpoint.
Those rare events make the second block expensive. Using both
directions gives a matching policy in the synthetic model.

Write q=h/(gp), L=log q, A=log L. For growing q=o(log p)
and g at least a constant times A in word units, the draft finds
an optimal adaptive mean of 3h+gp(2A−1.5 log A+O(1)).
Buying the first two sums together and seeing both before any draws
changes the coefficient 1.5 to 2. This extra access is a separate
control. The leading cost 3h is unchanged. [pcc:unverified]

Written proof with two finite inequalities checked in Lean.
Independent mathematical review pending. No sampling, timing,
cryptographic inference or shared computations.
