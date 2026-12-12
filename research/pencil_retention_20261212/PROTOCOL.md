# What must survive the first switch?

[Tracking draft #7962](https://github.com/isogeny-labs/crypto/pull/7962).
Frozen before proof. Written mathematics, Lean and typesetting only.

## One task, two evidence rules

Fix distinct labels s,t before sampling in an odd prime field
of size p. Independent uniform installations b cost h≥1 each
without preview, selection or return. Each sequential receipt
X²−bX+u costs g≥1 for a fresh uniform independent u. Distinct
roots alone supply a signed incidence row. Return a checked
combination of observed rows for e_s−e_t or explicit failure.
Allow private coins, arbitrary prefix choices, early success and
terminal failure equally. Bill all paths in the unconditional mean.

The sampler sees each receipt once. A sealed trace is inaccessible
to the sampler. In the strict model submit explicit indices with
their edges, orientations and signed coefficients. One independent
terminal verification checks all claims, even unused or cancelling
ones. No guesses with feedback, intermediate probes or retries
after submission. Invalid claims are terminal failures.

In the control commit to the same oriented edges with coefficients
before one charged final scan by the checker supplies indices and
verifies membership. No revision of the committed output.
Keep receipt encoding, arrival times and prices the same.

Measure accessible state in bits immediately before learning the
second sum, zero if no switch. Count every channel from the first
block to the continuation, including handles, partial output,
retained coins, counters, addresses and state length information.
Permit variable lengths and arbitrary compression. Account separately
for peak workspace, the sealed trace and total work. Use #7959 word
prices and exact comparisons. Charge input, roots, rejections,
repeats, control, thresholds, coins, storage, movement, graph work,
reconstruction, scans and independent verification. No free setup.

## Predictions and falsifiers

Let q=h/(gp)→∞ with q=o(log p), L=log q, A=log L, η=q^(−β),
T=βL+log 2, δ=η^(1/3), gδ/L→∞ and fixed rational β>1,
0<C<6/2^(4/3). Require failure ≤η, every bill ≤3h+gp(T+Cδ)
and mean ≤3h+gp(2A−1.5 log A+O(1)). Include independent
schedules and full rank first as controls.

Test (1/2+o(1))p log₂ p bits for strict retention in expectation
and with high probability, with a matching worst-case upper bound.
Seek o(p log p) bits with a paid scan. A smaller eligible strict
state or unavoidable larger cost refutes the prediction. Require
a bound uniform over arbitrary encodings, stopping and posterior
guesses. Test whether many distances along the path for unseen sums
force omissions to encounter opposite gaps. Never apply an
independent coupon law conditional on selected omissions.

## Sources checked (KB)

KB unavailable. No tool and scripts/research-kb status reported no
executable. Reviewed [#7959 §§4–9, 12–15](https://github.com/isogeny-labs/crypto/pull/7959)
for near-optimal length bounds, terminal checks and timeouts,
[Roughgarden, Communication Complexity (for Algorithm Designers)](https://arxiv.org/abs/1509.06257)
§1.9.2 proof of Theorem 1.10 for a streaming state as a one-way
message, and Lemma 2.3 for private randomness. The source's
worst-case input bounds do not establish this distributional
storage claim. No priority, experimental or cryptographic inference.
