# How much of the third sample must we reserve?

[Draft #8016](https://github.com/isogeny-labs/crypto/pull/8016).
Frozen before proof. Written mathematics, Lean checking and typesetting only.

## Fixed boundary and prices

Keep #8011's odd prime field and distinct s,t fixed before sampling.
Pay h per independent uniform installation b without preview, choice
or return. Pay g per sequential X²−bX+u with fresh independent uniform u.
Only distinct roots give signed incidence rows. Require one checked
combination for e_s−e_t. Allow arbitrary prefix decisions, coins, early
success and terminal abort. Fix D=1000 and a public integer
1≤r≤√L. Require successful minima of H=⌈p(log r + D)⌉ draws on
each of the first two colors and Q=⌈Dp/r⌉ on the third.
These are lower bounds. Report actual work even if it buys more.

Use #8011's word prices and exact price comparisons. Set q=h/(gp)→∞,
q=o(log p), L=log q, A=log L, fixed rational β>1, η=q^(−β),
T=βL+log 2, δ=η^(1/3), gδ/L→∞ and fixed rational 0<C<6/2^(4/3).
Require failure ≤η and work ≤3h+gp(T+Cδ) on every history.
Require unconditional mean work ≤3h+gp(2A−1.5 log A+O(1)).
Add a hard cap pZ on third draws, including failures.

Isolate the trusted recorder. No input reread, sampler access,
feedback or prefix queries. Abort may erase. Freeze before submission.
Require exact independent verification of any one proposed simple
s-to-t path through #8011's public cap P* (§§20,33) by one paid
sequential scan. Require all rows observed. No repeated labels,
cancellations or other probes. Compare bare decisions and, on acceptance,
any genuine occupied local block per term for integer width 1≤w≤p.
Charge the entire sampler, recorder, archive, list, checker, channels,
copies, positions, working output and transients. Bill every operation,
including clearing, transmission and failed histories.

## Predictions and falsifiers

Set F=A−(log A)/2. Predict that every admissible policy needs
Z≥T/3−F/2−O(1), and some policy achieves Z≤T/3−F/2+O(1).
Constants may depend on fixed parameters and the mean allowance,
uniformly over r and w. A cheaper feasible policy or a necessary
larger term refutes the corresponding bound. Test a sparse ceiling,
the leading term alone, and removing or increasing the correction.
Contrast with expected third draws.

For the converse try positive mass of first exit by p(F+O(1)),
an unpreviewed second sum and a four-label component with both
exterior first rows absent. Check simultaneous counts, collisions,
stopping, erasure and overlap with the two untouched endpoints.
Subtracting all failures again would invalidate this route.

For the construction try truncating only normal third allocations
at p(T/3−F/2+K) for fixed K. Check endpoint hits, timeouts and
the smaller remaining horizon. Audit short circuits by span and
parity, especially four third crossings. A missing cost, insufficient
margin or loss under rounding invalidates the construction.

Retain mean length O(√p), cap O(√(p/(ηδ))), tail O(p/x²)
above √p and combined peak O(p) bits for decisions or
O(p(1+log(p/w))) with blocks. Charge all attempts.

## Sources checked (KB)

KB unavailable. No KB tool and scripts/research-kb status reported
no executable. Read [#8011](https://github.com/isogeny-labs/crypto/pull/8011)
on the quota lead, span and full pricing, and
[#7959](https://github.com/isogeny-labs/crypto/pull/7959)
on translated components and the two switch deficits.
[Duminil-Copin (1.1)](https://www.ihes.fr/~duminil/publi/2017percolation.pdf)
counts contours with independent edges. The adaptive sample
requires joint avoidance estimates. No priority or cryptographic claim.
