# Reliability for one prescribed certificate

[Paper](../../papers/pencil-deadline/deadline.pdf) · [Protocol](PROTOCOL.md) · [Claim map and self-review](REVIEW.md) · [Lean replay](proof/README.md) · [Leads](LEADS.md)

Can the same schedule meet a tight deadline and achieve its best
leading mean correction? The draft gives a joint construction for
each policy class in the synthetic signed-incidence model of #7934.

Let q=h/(gp) tend to infinity with q=o(log p), where h buys a pencil
and g buys a constant. Assume g/log q tends to infinity in logical
word units. At failure at most q^(−β), for fixed rational β>1, the
optimal cap for both classes is 3h+gp(β log q+log 2+o(1)).
At this precision the mean excess over 3h is asymptotic to

- (β/2)gp log q for precommitted lengths with early checks
- 2gp log log q for adaptive lengths.

Both means include terminal failure. Both policies pay for all input
and local operations. The adaptive policy shortens its second block
when two observed walks are long enough and otherwise switches at
a deterministic cutoff. It never needs a fourth purchase.

The result concerns a fixed pair in an abstract receipt model. The
paper gives a separate full-rank comparison. No cryptographic
performance result, experimental observation or external review.
