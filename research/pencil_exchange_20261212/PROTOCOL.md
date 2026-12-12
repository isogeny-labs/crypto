# What does a smaller third quota cost on average?

[Draft #8018](https://github.com/isogeny-labs/crypto/pull/8018).
Frozen before proof. Written mathematics, Lean checking and typesetting only.

## Fixed boundary and prices

Keep #8016's odd prime field and distinct s,t fixed before sampling.
Pay h per independent uniform installation b without preview, choice
or return. Pay g per sequential X²−bX+u with fresh independent uniform u.
Only distinct roots give signed incidence rows. Require one checked
combination for e_s−e_t. Allow arbitrary prefix decisions, coins, early
success and terminal abort. Fix D=1000 and a public integer
1≤r≤√L. Require successful minima of H=⌈p(log r + D)⌉ draws on
each of the first two colors and Q=⌈Dp/r⌉ on the third.
These are lower bounds. Report actual work even if it buys more.

Use #8016's word prices and exact price comparisons. Set q=h/(gp)→∞,
q=o(log p), L=log q, A=log L, fixed rational β>1, η=q^(−β),
T=βL+log 2, δ=η^(1/3), gδ/L→∞ and fixed rational 0<C<6/2^(4/3).
Require failure ≤η and work ≤3h+gp(T+Cδ) on every history.
Write F=A−(log A)/2. For public integer ⌈F⌉≤R≤⌊L/100⌋ impose
at most ⌊p(T/3−R/2)⌋ third draws on every path, including failures.
No separate mean constraint.

Isolate the trusted recorder. No input reread, sampler access,
feedback or prefix queries. Abort may erase. Freeze before submission.
Require exact independent verification of any one proposed simple
s-to-t path through #8016's public cap P* (§§20,33) by one paid
sequential scan. Require all rows observed. No repeated labels,
cancellations or other probes. Compare bare decisions and, on acceptance,
any genuine occupied local block per term for integer width 1≤w≤p.
Charge the entire sampler, recorder, archive, list, checker, channels,
copies, positions, working output and transients. Bill every operation,
including clearing, transmission and failed histories.

## Predictions and falsifiers

Test the optimum unconditional mean

    3h + gp (R + max{log(L/R), H/p} + O(1)).

Require bounded error uniformly in R, r and w. A cheaper admissible
policy by an unbounded multiple of gp or a necessary larger term
refutes the respective bound. Compare near F, the transition around
2A, R near its upper limit and binding versus nonbinding successful
minima. Report average and worst third spending separately.

Vary the first switch threshold in the four-label obstruction.
Test very early exits by forcing endpoint hits from the second tape.
Subtract shortfalls before charging third misses. Check simultaneous
counts on deterministic prefixes and disjointness from untouched
endpoints. Try translated intervals at scale L/R for the second
deficit and charge long first histories only once.

For achievability, test a fixed increase above R on the first tape.
Try adapting #8016 near F and shorter alternating walks with a
rotated span for larger R. Reject a construction losing the price
to rounding, timeouts, bounded second baselines, short or long
circuits, verification or failed histories. Do not grant a free
exact logarithm comparison.

Retain mean length O(√p), cap O(√(p/(ηδ))), tail O(p/x²)
above √p and peak O(p) bits for decisions, O(p(1+log(p/w)))
with blocks.

## Sources checked (KB)

KB unavailable. No KB tool and scripts/research-kb status reported
no executable. Used [#8016](https://github.com/isogeny-labs/crypto/pull/8016)
on tighter quotas, switching and short circuits, and
[#7959](https://github.com/isogeny-labs/crypto/pull/7959)
on translated components. [Duminil-Copin (1.1)](https://www.ihes.fr/~duminil/publi/2017percolation.pdf)
counts independent contours. Our adaptive exposure requires a
separate proof. No novelty or cryptographic claim.
