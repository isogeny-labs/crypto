# Can a sampler afford to forget observed edges?

[Tracking draft #7966](https://github.com/isogeny-labs/crypto/pull/7966).
Frozen before proof. Written mathematics, Lean and typesetting only.

## One target and one pass

Fix distinct labels s,t before sampling over an odd prime field
of size p. Each independent uniform installation b costs h≥1.
No preview, selection or return. Each sequential X²−bX+u receipt
costs g≥1 for fresh independent uniform u. Distinct roots alone
give a signed incidence row. Commit one list of observed oriented
edges and coefficients summing to e_s−e_t or declare terminal
failure. Only the independent checker reads the sealed trace,
supplying indices and checking every claim in one paid terminal
pass. No revision, probe or feedback. Any invalid claim fails.
Allow early success, private coins and arbitrary prefix decisions.

Measure S in bits just before learning the second sum, zero if no
switch. Charge all channels from the first block, including handles,
timing, layout, partial output and retained randomness. Arbitrary
encodings and variable lengths allowed. Use #7962 word charges,
including exact price comparisons, roots, misses, repeats, thresholds,
storage, movement, packing, reconstruction and verification.
Separate peak and trace space. Bill every path including failures.

## Predictions and falsifiers

Set q=h/(gp)→∞, q=o(log p), L=log q, A=log L, fixed rational
β>1, η=q^(−β), T=βL+log 2, δ=η^(1/3), gδ/L→∞ and fixed rational
0<C<6/2^(4/3). Require failure ≤η, path bill ≤3h+gp(T+Cδ) and
mean ≤3h+gp(2A−1.5 log A+D) with a bounded additive allowance D.
Track dependence on D and distinguish a sufficient allowance for
construction from necessity.

With F=A−0.5 log A and μ=exp(−F), test S=p/L^(1+o(1)) as the
optimal scale in expectation and with high probability and seek a
matching worst-case construction. Test the stronger order
pμ log(1/μ) in expectation and for worst-case storage. An eligible
smaller code, or a forced larger cost, refutes the respective scale.
Compare #7962's bitmap and explicit indices. Include independent
schedules and full rank first. Test a sparse missing-set code with
paid handling of atypical sets and timeouts. The converse must allow
deliberate omissions, posterior guesses and correlations across
unseen sums. Never assume exact membership queries or uniform
samples after conditioning on selected state or length. If a gap
remains quantify it and isolate the missing extremal statement.

## Sources checked (KB)

No KB connector available and scripts/research-kb status reported
no executable. Read [#7962](https://github.com/isogeny-labs/crypto/pull/7962)
§§5–12 and 20 and its leads for the posterior and geometry argument,
and [Vigna §4](https://arxiv.org/abs/1206.4300) on the Elias
representation of sorted nonnegative integers with a known upper
bound. The latter prices exact storage only. No priority claim or
cryptographic conclusion.
