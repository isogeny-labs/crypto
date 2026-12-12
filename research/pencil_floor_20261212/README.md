# Peak memory under a single-target deadline

[PR #7986](https://github.com/isogeny-labs/crypto/pull/7986) · [Illustrated paper](../../papers/pencil-floor/floor.pdf) · [Frozen protocol](PROTOCOL.md) · [Claim map](REVIEW.md) · [Formal proof](proof/README.md) · [Next leads](LEADS.md)

What storage does a sampler need to certify one prescribed incidence
difference from sequential synthetic relations? Keep the failure and
path limits of #7979, first dropping the mean-work constraint entirely.

| Evidence rule and mean constraint | Optimal expected and worst-case peak in bits |
|---|---|
| Paid terminal scan, deadline alone | Θ(p/L) |
| Same scan, extra allowance D above the two baselines | Θ(p/(1+min(D,L))) |
| Explicit indices, either regime | Θ(p log p) |

Here L = log(h/(gp)) and the second line holds uniformly from a
sufficiently large constant D upward. The [protocol](PROTOCOL.md)
fixes the other asymptotics. The draft also bounds the probability of
a small peak, allowing arbitrary randomized mixtures. With the path
deadline alone the construction uses 3h + Θ(gpL) mean work. The
logarithmic memory saving relative to fixed D spends additional work.

Peak here counts accessible sampler state. The scan implementation
separately uses O(p) checker words and O(1+N) sealed trace words for
N draws. All their work is billed. This is a written mathematical
result awaiting independent review. No empirical or cryptographic
conclusion follows.
