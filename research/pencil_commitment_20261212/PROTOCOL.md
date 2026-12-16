# What must be spent before seeing the second pencil?

[Tracking draft #7947](https://github.com/isogeny-labs/crypto/pull/7947).
Frozen comparison before proof.

## Model

For odd prime p set distinct s,t before any observations. Each
installation including the first costs h≥1 and gives a fresh
independent uniform b in F_p. No preview, selection or return.
At the current installation pay g≥1 per sequential receipt X²−bX+u
for a fresh independent uniform constant u. Distinct roots alone
give a signed incidence row. Return a checked combination of
observed receipts giving e_s−e_t. Charge every failure, repeated
purchase, early success and retry. Require almost sure completion.

Allow private coins and arbitrary observed-prefix decisions. Compare
precommitment independent of all observations, including randomized,
unequal, zero and infinite lengths, with success checks in either
class. Separate the requirement to reach rank p−1 first. If preview
is studied as an information control, keep it separate from admissible
policies and charge the same purchases.

Include thresholds, setup, control, input, roots, rejections, reads,
writes, storage, graph operations, reconstruction and independent
checking in the logical word model of #7942. No free tables or
shared work. State price growth for the claimed error.

## Predictions and falsifiers

Let q=h/(gp) tend to infinity with q=o(log p). Set L=log q and
A=log L. Test a total mean of 3h+gp(2A−(3/2)log A+O(1)).
Candidate first and second expected lengths divided by p are
A−(log A)/2 and A−log A respectively, within bounded error.
Can using both directions of the path at each endpoint pay for rare
short components? Can exposing only the first tape before switching
force a real penalty relative to earlier knowledge of the second
coefficient? Distinguish an optimal joint price from individual
lower bounds and quantify the tradeoff. Include the iterated limit
of large fixed prices after the field limit.

A cheaper eligible policy, unavoidable larger residual or uncontrolled
selection effect would defeat the predicted expansion. In particular
check rare payments on short histories and potential savings from
success before the third purchase. A corrected expansion or sharp
obstruction is acceptable. No new leading total saving follows
solely from an improved correction.

## Sources checked (KB)

No research-kb tool and scripts/research-kb status reported no
executable. Reviewed [#7934 §§3–7](https://github.com/isogeny-labs/crypto/pull/7934)
on translated untouched sets and one-sided paths,
[#7942 §§9–10 and leads](https://github.com/isogeny-labs/crypto/pull/7942)
on iterated limits and the missing adaptive correction, and
[Duminil-Copin, Introduction to Bernoulli percolation](https://www.ihes.fr/~duminil/publi/2017percolation.pdf)
§1, Fig. 2 and (1.1). Planar contour counting is useful but this
finite process has dependent edges. No priority claim.

Written synthetic mathematics, Lean checking and typesetting only.
No experiments, earlier checkpoint exceptions, paid computation or
cryptographic conclusions.
