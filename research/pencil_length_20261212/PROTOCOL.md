# How long must one certificate be?

[Tracking draft #7994](https://github.com/isogeny-labs/crypto/pull/7994).
Frozen before proof. Written mathematics, Lean and typesetting only.

## Access and prices

Keep [#7986](https://github.com/isogeny-labs/crypto/pull/7986)'s
odd prime field of size p and distinct labels s,t fixed before
sampling. Pay h≥1 for every independent uniform installation b.
No preview, selection or return. Pay g≥1 per sequential X²−bX+u
receipt with independent uniform u. Only distinct roots give signed
incidence rows. Allow arbitrary prefix decisions, private coins,
early success or explicit terminal failure. Require one combination
of observed rows giving e_s−e_t.

The trace is sealed. Commit the entire list once before an independent
checker supplies positions and checks every term and the sum in one
paid terminal pass. No feedback, probes or revision. Invalid claims
fail. Count all submitted terms, even repetitions, cancellations and
failed submissions. Count zero on explicit failure without output.
Also distinguish support after combining equal rows. No memory cap.
Report sampler, checker and trace storage separately.

Bill every history. Use the same word operations and exact price
comparisons as #7986. Include setup, draws, repeats, misses, arithmetic,
threshold precision, storage, clearing, traversal, moves, reconstruction,
output and verification. Set q=h/(gp)→∞ with q=o(log p), L=log q,
A=log L, fixed rational β>1, η=q^(−β), T=βL+log 2, δ=η^(1/3),
gδ/L→∞ and fixed rational 0<C<6/2^(4/3). Require failure ≤η
and work ≤3h+gp(T+Cδ) on every path. No mean cap in the main
test. Report unconditional work.

## Predictions, controls and falsifiers

Test optimal expected length Θ(√p), best worst-case length
Θ(√(p/(ηδ))) and a p/r² intermediate tail with the residual
failure cost explicit. Seek one admissible policy meeting both
orders. Cheaper valid submissions or a necessary larger size
would falsify the respective bound. Identify the range and
whether the claims extend to support. As a stretch keep mean
work ≤3h+gp(2A−1.5 log A+D) for sufficiently large fixed D
or reduce total working storage.

Grant the converse complete matchings. Check both endpoint
parities, short lattice periods, rare large distances, early
stops and overlap with untouched labels. Test actual observed
routes with missing constants, two lifts per row, adaptive
allocations, deadline slack and aborts in the upper bound.
Reject any route requiring unpaid search or extra error.
Compare full rank, independent schedules, arbitrary search trees,
shortest paths and explicit receipt positions.

## Sources checked (KB)

KB unavailable. Reviewed #7986 §§2–4, 11 and 19–25 for the
observation rule, residual failure, lift, adaptive exposures
and accounting. Reviewed [Duminil-Copin §1, (1.1)](https://www.ihes.fr/~duminil/publi/2017percolation.pdf)
for surrounding dual circuits. That independent percolation
argument alone supplies no distance bound for this finite
dependent model. No empirical, novelty or cryptographic claim.
