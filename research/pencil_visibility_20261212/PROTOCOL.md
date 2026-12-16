# Short simple paths under a dense sampling rule

[Draft #8009](https://github.com/isogeny-labs/crypto/pull/8009).
Frozen before proof. Written mathematics, Lean checking and typesetting only.

## Fixed boundary and prices

Keep #8005's odd prime field and distinct s,t fixed before sampling.
Pay h per independent uniform installation b without preview, choice
or return. Pay g per sequential X²−bX+u with fresh independent uniform u.
Only distinct roots give signed incidence rows. Require one checked
combination for e_s−e_t. Allow arbitrary prefix decisions, coins, early
success and terminal abort. Require 100p receipts on each of the three
installations on success.

Use #8005's word prices and exact price comparisons. Set q=h/(gp)→∞,
q=o(log p), L=log q, A=log L, fixed rational β>1, η=q^(−β),
T=βL+log 2, δ=η^(1/3), gδ/L→∞ and fixed rational 0<C<6/2^(4/3).
Require failure ≤η and work ≤3h+gp(T+Cδ) on every history.
No mean cap in the converses.

Isolate the trusted recorder. No input reread, sampler access,
feedback or prefix queries. Abort may erase. Freeze before submission.
Require exact independent verification of any one proposed simple
s-to-t path through #8005's public cap P* (§§20,33) by one paid
sequential scan. Require all rows observed. No repeated labels,
cancellations or other probes. Compare bare decisions and, on acceptance,
any genuine occupied local block per term for integer width 1≤w≤p.
Charge the entire sampler, recorder, archive, list, checker, channels,
copies, positions, working output and transients. Bill every operation,
including clearing, transmission and failed histories.

## Predictions and tests

A row is visible if some admissible path uses it. Seek constants c,C₀>0
giving at least cp visible rows on paths of length ≤C₀√p with probability
at least c on independent fixed 100p prefixes per color. Test an
injective patch of the lift, directed rectangle crossings and marked
first-color rows. Count boundary exits, corners and shared missing
coupons. Reject any argument losing the mark under projection.

Test expected and reachable worst peak orders p(1+log(p/w)) bits with
blocks and p for bare acceptance. Use terminal counting for witnesses
and a common random continuation from the first p draws for decisions.
Test the conditioning on one missing mark, second moments and early
aborts. Separate fixed prefixes from adaptive policies. Compare signed
lists and sparse schedules. A cheaper admissible policy or necessary
loss refutes the corresponding order. Require mean work at most
3h+gp(2A−1.5 log A+O(1)), expected length O(√p), path cap
O(√(p/(ηδ))) and tail O(p/r²) above √p in the construction.

## Sources checked (KB)

KB unavailable. No MCP status tool and scripts/research-kb status
reported no executable. Read [#8005](https://github.com/isogeny-labs/crypto/pull/8005)
§§7–10, 16, 20–24 and its leads on invisible supports, state sharing,
and the two-copy lift. [Duminil-Copin, (1.1) and Figs. 4–5](https://www.ihes.fr/~duminil/publi/2017percolation.pdf)
counts planar contours and explains undirected rectangle duality.
The directed corner crossing with dependent steps needs its own proof.
[Roughgarden, proof of Theorem 1.10](https://arxiv.org/abs/1509.06257)
uses prefix state transfer for a different worst-input problem.
No priority, experimental or cryptographic claim.
