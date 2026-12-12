# A fixed fraction of one target's bill

[Draft #7942](https://github.com/isogeny-labs/crypto/pull/7942).
Frozen before proof.

## Boundary

Fix distinct labels s,t before sampling in the odd prime field F_p.
Every installation costs h≥1 and reveals a fresh independent uniform
coefficient b, with no preview, selection or return. Every constant
u is fresh independent uniform and costs g≥1. Only distinct roots
of the sequential receipt X²−bX+u supply a signed incidence row.
Return a checked combination of observed rows for e_s−e_t.
Keep all failures, repeated coefficients, early wins and retries.
No shared setup, optimizer or unpaid control. Charge setup, roots,
input, rejection, decisions, thresholds, storage, movement, graph
search, reconstruction and independent checking in the word model
of #7938. Separate conditions for growing and bounded g.

Require almost sure completion. Compare expected total work divided
by gp as p grows with h/(gp) tending to fixed finite λ>0, initially
with g growing. Precommitted schedules choose all lengths independently
of the stream, including mixtures, unequal lengths, zero and infinite
blocks. Adaptive decisions can use the observed prefix and private
coins. Both can stop early on success. Compare full rank first and
hard caps at fixed confidence separately. Compare large λ only after
the field limit with the previous growing-price regimes.

## Prediction and falsifiers

Test whether using observed relation yield can save a fixed positive
fraction of the total expected bill on an explicit interval of prices.
Seek an adaptive upper bound strictly below a lower bound valid for
every precommitted schedule. Test a lower bound from closed sets at
an endpoint, and upper constructions using observed paths and charged
restarts. Push the threshold down wherever certified constants allow.
A matching precommitted construction would defeat a proposed gap.
Failure probabilities with hidden price-dependent constants, unpaid
rare histories, or a saving only after subtracting a common cost do
not by themselves establish the target. A tight quantitative
obstruction is an acceptable outcome.

## Sources checked (KB)

No research-kb MCP tool. scripts/research-kb status reported no
executable. Reviewed [#7930 §8](https://github.com/isogeny-labs/crypto/pull/7930),
[#7934 §§3–8 and leads](https://github.com/isogeny-labs/crypto/pull/7934)
and [#7938 §§5–9](https://github.com/isogeny-labs/crypto/pull/7938).
These leave the bounded price constant unresolved. Their contour
arguments require new numerical bounds in the fixed-price limit.
Reviewed [Duminil-Copin, Introduction to Bernoulli percolation](https://www.ihes.fr/~duminil/publi/2017percolation.pdf),
§1, Fig. 2 and (1.1) on counting dual circuits. The finite quotient
and repeated coupons require separate analysis. No novelty claim.

Written mathematics, Lean checks and typesetting only. No experimental
runs, checkpoint exceptions, paid resources or cryptographic conclusions.
