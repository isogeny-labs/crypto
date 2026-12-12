# Which rows lie on short simple paths?

[Illustrated paper](../../papers/pencil-visibility/visibility.pdf) · [Frozen protocol](PROTOCOL.md) · [Claim map and review](REVIEW.md) · [Lean scope](proof/README.md) · [Leads](LEADS.md)

Follow-up to [#8005](https://github.com/isogeny-labs/crypto/pull/8005).
One synthetic index-calculus target is fixed before purchasing any
random matching. The verifier can only judge a simple path, once.
An aborted collector may erase its record. Every success requires
at least 100p receipts on each of the three colors.

The draft derives the following optimal orders for combined peak bits
in expectation and in the worst reachable history, with exact universal
verification on submission.

| Evidence | Order |
|---|---|
| Bare acceptance | p |
| Any occupied local block of width w per accepted term | p (1 + log(p/w)) |
| Exact receipt positions (w = 1) | p log p |

The key is that on a positive fraction of histories a linear number
of different first-color rows can each occur on some short simple
path for the **same pair**. They need not all lie on one path.
Only the actual proposal is paid for and checked.

The full price and failure assumptions in [the protocol](PROTOCOL.md)
are essential to the comparison. The lower bounds use no mean-work cap.
The sampler analysis includes unsuccessful histories. The proof does
not show a generic complexity advantage or cover arbitrary sparse
sampling. No experiment, empirical speedup, priority or cryptographic
claim. Independent review pending.
