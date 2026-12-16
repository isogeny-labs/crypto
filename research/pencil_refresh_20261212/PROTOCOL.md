# Paid refresh for one certificate

[Tracking PR #7930](https://github.com/isogeny-labs/crypto/pull/7930).
Frozen question before proof.

## Output, access and decisions

Fix distinct labels s,t in the odd prime field before sampling. Each
installation, including the first, costs h≥1 and supplies a fresh
independent uniform b, with no preview, selection or return to old b.
A draw costs g≥1 and supplies a sequential receipt X²−bX+u at the
current b, with u fresh independent uniform. Only a split polynomial
with distinct roots earns a signed incidence difference, oriented by
representative order. Return a checked combination of observed rows
giving e_s−e_t. Compare the requirement to reach full rank p−1 first.
A fresh installation can coincide with an old value. Pay for it.

Allow history-dependent randomized choices of draw, install and stop.
Give every competing policy access to its observed prefix. Compare
completion in expectation with a hard cap at a preassigned success
probability in (0,1). The fixed-schedule control preselects all block
lengths independently of observations, including any randomization,
but may stop on success or at a hard cap. Keep all repetitions, failed
draws and unfinished histories. Include fresh draws, prior intermediate
and critical blocks, and optimized unequal lengths. Use paired identical
prefixes as controls only. No cost sharing across targets.

## Predictions and falsifiers

Seek tight orders for all prices. Test whether three independent
coefficients with order p draws each can suffice at fixed confidence
for a target, against an obstruction from disconnected components.
Test whether full rank requires order p log p draws even after
adaptive refresh. Seek sharper comparisons when h is comparable to
gp log p or h/g=p^(1+δ), 0<δ<1. In the latter case test whether
adaptive completion of a matching beats every fixed schedule on
the first correction after the mandatory installation costs.
A cheaper eligible fixed schedule or an uncharged decision procedure
would defeat the separation. State any common leading terms.

Give a finite decision formulation. Count input, rejected candidates,
setup, policy decisions, roots, receipt checks, data movement, memory,
graph work, certificate construction and independent verification.
Charge word operations in addition to external prices. Distinguish
input lower bounds from complete constructive bills. State when
coefficient-level results require g growing relative to word cost.

## Sources checked (KB) and resources

KB unavailable. MCP status was absent and scripts/research-kb status
reported no executable. Used the 2026-11-22 lead atlas,
[#7926 §§11–13](https://github.com/isogeny-labs/crypto/blob/b43208742fb4d14ad5c700de943507914beb8a5c/papers/pencil-confidence/confidence.pdf),
[#7913](https://github.com/isogeny-labs/crypto/pull/7913) and
[H. Duminil-Copin, Introduction to Bernoulli percolation](https://www.ihes.fr/~duminil/publi/2017percolation.pdf)
(2018, §1, equation 1.1). The latter counts planar dual circuits.
Neither independent bond probabilities nor infinite-planar topology
can be assumed for the finite pencil process. No novelty claim.

Written mathematics, Lean checks and typesetting only. No experiments,
earlier checkpoint exceptions, paid resources or cryptographic claims.
Keep the audit here and the manuscript in papers/pencil-refresh.
