# Joint working space and certificate length

[Tracking draft #7998](https://github.com/isogeny-labs/crypto/pull/7998).
Frozen before proof. Written mathematics, Lean and typesetting only.

## Model

Keep an odd prime field of size p and distinct s,t fixed before
sampling. Charge h≥1 per independent uniform installation b, with
no preview, selection or return. Pay g≥1 per sequential X²−bX+u
receipt with fresh independent uniform u. Only distinct roots give
signed incidence rows. Allow arbitrary prefix decisions, private
coins, early success and terminal failure. Require one checked
combination of observed rows for e_s−e_t.

Keep the trace sealed. Commit one entire list irrevocably before
an independent checker supplies positions, checks every claim and
verifies the sum in one paid sequential pass. Invalid claims fail.
No feedback, probes or revision. Count every submitted term even
on failure, zero on failure before submission. Charge combined
peak accessible bits including sampler, timing, private state,
indexes, tables, transient copies, whole submission, working
output, checker and supplied positions. Allow arbitrary encodings.
Exclude only inaccessible sealed trace storage and report it
separately. Use #7994's word operations and exact price comparisons.
Bill all histories including setup, rejections, repeats, thresholds,
search, arithmetic, clearing, movement, output, trace and verification.

Set q=h/(gp)→∞, q=o(log p), L=log q, A=log L, fixed rational
β>1, η=q^(−β), T=βL+log 2, δ=η^(1/3), gδ/L→∞ and fixed rational
0<C<6/2^(4/3). Require failure ≤η and path work ≤3h+gp(T+Cδ).
Report unconditional work. No mean cap in the primary question.

## Predictions and controls

Test joint attainment on one policy of O(p/L) peak bits,
O(√p) expected length, O(√(p/(ηδ))) length on every path and
O(p/r²) tail above √p. Test matching converses allowing arbitrary
mixtures and mean peak. Also test uniform order p/(1+min(D,L))
with mean work cap 3h+gp(2A−1.5 log A+D) from sufficiently large
constant D upward. Identify proved ranges.

A necessary loss in any coordinate refutes joint attainment. A
cheaper policy can refute a converse. Charge the cost of finding
the reference walk, artificial boundaries, missing chains, winding,
paired copies, activation, exceptions, overflows, aborts, exact
verification and transmission. Reject a width, work or reliability
estimate that only holds after biased selection of a stopped tape.
Compare explicit positions, unrestricted search, independent
schedules and full rank first.

## Sources checked (KB)

KB unavailable. Reviewed [#7986](https://github.com/isogeny-labs/crypto/pull/7986)
§§9–17 and 26–27 on memory, staggered activation and static rank,
[#7994](https://github.com/isogeny-labs/crypto/pull/7994) §§5–18 on
geometry, distance layers and exposure, and [Duminil-Copin §1](https://www.ihes.fr/~duminil/publi/2017percolation.pdf)
for planar dual contours. The latter alone supplies no finite quotient,
two-copy or boundary guarantee. No priority, empirical or cryptographic claim.
