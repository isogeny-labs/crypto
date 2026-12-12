# How much information must a streaming sampler ever hold?

[Tracking draft #7973](https://github.com/isogeny-labs/crypto/pull/7973).
Frozen before proof. Written mathematics, Lean and typesetting only.

## Requested comparison

Use [#7966](https://github.com/isogeny-labs/crypto/pull/7966).
Fix distinct s,t over an odd prime field of size p before sampling.
Each independent uniform installation b costs h≥1 without preview,
selection or return. Each sequential X²−bX+u receipt costs g≥1 for
fresh independent uniform u. Distinct roots alone yield a signed
incidence row. Commit one list of observed oriented edges and
coefficients summing to e_s−e_t, or declare terminal failure.
Only the independent checker reads the sealed trace, supplying
positions and verifying all claims in one paid terminal scan.
Any invalid claim fails. No feedback, probes or revision. Allow
arbitrary prefix decisions, private coins and early success.

Charge the maximum number of bits accessible to the sampler
at any instant including preprocessing, layout, tables, reconstruction,
timing, handles, retained coins, control and partial output.
Allow variable lengths and arbitrary encodings. No hidden channel.
A write-only stream is allowed only in the irrevocable terminal
submission. Charge this output and compare a buffered list.
Report verifier and trace separately. Use #7966 word prices,
including exact price comparisons. Charge every path including
failures, all setup, input, misses, repeats, thresholds, coins,
roots, storage, movement, graph work, packing, clearing and checks.

Set q=h/(gp)→∞, q=o(log p), L=log q, A=log L, fixed rational
β>1, η=q^(−β), T=βL+log 2, δ=η^(1/3), gδ/L→∞, fixed rational
0<C<6/2^(4/3). Require failure ≤η, path bill ≤3h+gp(T+Cδ) and
unconditional mean ≤3h+gp(2A−1.5 log A+D) with fixed D≥0.

## Predictions and falsifiers

Test Θ(p) bits in expectation and for the best worst-case peak.
An eligible smaller policy or a forced superlinear cost refutes
the respective prediction. Seek high-probability and quantile
bounds with D dependence. Test a deterministic cut before the
first switch. Account for replacement by fresh suffix draws,
posterior guesses, delayed or early switches and two-sided gaps
over future sums. Never insert a selected length into a uniform
coupon law. Test direct product addressing and implicit traversal.
Seek the same implementation retaining O(e^(−D)pμ log(1/μ))
bits before sum two for sufficiently large fixed D, μ=√A/L.
Compare explicit indices, independent schedules and rank first.

## Sources checked (KB)

KB connector and executable unavailable. Reviewed #7966 §§5–9
and 17–26 for ordinary access, deficit estimates and timing.
[Choudhari and Gupta et al., §2](https://arxiv.org/abs/1810.07259)
use random-access neighbors, a next-neighbor cursor and streamed
tree edges. Their general graph running guarantee does not give
our deterministic deadline or allow early output here.
[Vigna §4](https://arxiv.org/abs/1206.4300) describes low bits
and unary high gaps for monotone sequences. No priority claim
or empirical or cryptographic conclusion.
