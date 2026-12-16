# One pair under a reliability deadline

[Draft #7938](https://github.com/isogeny-labs/crypto/pull/7938).
Frozen before proof.

## Access and prices

Fix different s,t in F_p before observing anything, for odd prime p.
Pay h for each installation revealing a fresh independent uniform
coefficient b. No preview, selection or return. Draw sequential
X²−bX+u receipts with fresh independent uniform u for g each.
Both prices are at least one. Count repeats, failed draws and
abandoned work. Distinct roots give one signed incidence difference.
Return a checked combination for e_s−e_t using observed indices.
Compare imposing rank p−1 as well.

Include local word costs of input, setup, control and rounding,
root extraction, rejection, storage, data movement, graph operations,
reconstruction and independent checking. No shared work or free
optimizer. Specify growth of g for any sharp constants.

## Joint criterion

Let q=h/(gp) grow without bound with q=o(log p). For fixed β>1
allow failure at most q^(−β), with a hard cap on every history.
Both policy classes may terminate on success or report terminal
failure at any time, never resuming after failure. Precommitted
block lengths are independent of observations, including randomized,
unequal, zero and infinite lengths. Adaptive policies can use the
observed prefix and private coins for every next decision. Minimize
the cap, then the unconditional expected work of a policy meeting
that cap up to stated slack. Include all failure savings and costs.

Test whether isolation of either endpoint forces a deadline of
3h+gp(β log q+log 2+o(1)). A smaller feasible cap, additional cuts
of the same order for every policy, or omitted word costs could
defeat that prediction. Test whether the adaptive mean correction
2gp log log q survives at this deadline, and whether precommitment
requires (β/2)gp log q. A cheaper competitor or quota violations in
a proposed policy would defeat these conclusions. Compare #7934's
constant-confidence cap, uncapped completion, and full rank.
A tighter obstruction or a corrected tradeoff is acceptable.

## Sources checked (KB)

No research-kb MCP tool. scripts/research-kb status reported no
executable. Read the [#7934 paper](https://github.com/isogeny-labs/crypto/blob/5d82cc5feb54859e1862c618be39aacb05774c41/papers/pencil-fourth/fourth.pdf),
especially §§3–9, and its [leads](https://github.com/isogeny-labs/crypto/blob/5d82cc5feb54859e1862c618be39aacb05774c41/research/pencil_fourth_20261212/LEADS.md).
Its adaptive walk uses unbounded waits and retries. Neither is
available for free at a hard deadline. Reviewed the dual circuit
argument of [Duminil-Copin, Introduction to Bernoulli percolation](https://www.ihes.fr/~duminil/publi/2017percolation.pdf),
§1, Fig. 2 and (1.1). Independent bond sampling does not hold here.
No novelty claim.

Written mathematics, Lean checking and typesetting only. No runs
on data, earlier checkpoint exceptions, paid compute or cryptographic
performance claims.
