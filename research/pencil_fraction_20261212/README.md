# One pair at a fixed price ratio

[Illustrated paper](../../papers/pencil-fraction/fraction.pdf) · [Frozen protocol](PROTOCOL.md) · [Claim map](REVIEW.md) · [Lean and replay](proof/README.md) · [Leads](LEADS.md)

Keep λ, the limiting ratio of the refresh price to the cost of p draws,
fixed as the field grows. For λ between 50,000 and 1,000,000 and g
growing in word units, the draft bounds the limiting upper ratio of
adaptive to precommitted expected work by 1−10^(−7). The saving is
at least one part in ten million, including all purchases. This is
a small asymptotic guarantee for high fixed prices. The result leaves
lower price ratios open.

Normalize expected work by gp. Two isolated pairs force the
precommitted lower bound. A policy that secures a short path at each
endpoint before the third purchase gives the upper bound. Both
classes may stop on success. The paper charges repeats and retries.

When λ subsequently grows, the precommitted correction above 3λ is
(1+log(4λ))/2+o(1). That result needs a fourth block on rare histories.
See §9 for the simultaneous failure estimate. The earlier growing-price
adaptive result is used separately for the comparison in §10.

Synthetic incidence output only. No empirical timings, cryptographic
claims or external sign-off.
