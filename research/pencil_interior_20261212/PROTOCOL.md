# Mean work at the adaptive deadline

[Tracking draft #7959](https://github.com/isogeny-labs/crypto/pull/7959).
Frozen before proof. Written mathematics, Lean and typesetting only.

## Information and prices

Fix different labels s,t before sampling in an odd prime field
of size p. Pay h≥1 per installation, including the first, revealing
a fresh independent uniform sum b. No preview, choice or return.
Pay g≥1 for each sequential X²−bX+u receipt with fresh independent
uniform u. Distinct roots alone give a signed incidence row.
Require an independently checked combination of observed rows for
e_s−e_t or explicit terminal failure.

Allow private randomness and all observed-prefix decisions.
Compare independently precommitted lengths including mixtures,
a separate control revealing the first two sums upon paying for
both upfront before any draws, keeping their original order, and
full rank first. Permit early success or terminal failure equally.

Count every path in the unconditional mean and enforce the cap
on every history. Use #7955 logical word prices and exact comparisons.
Charge all installations, receipts, input, rejections, roots,
repetitions, restarts, coins, control, threshold arithmetic, storage,
movement, graph work, output and independent verification. No free
tables or shared setup.

## Predictions and falsifiers

Let q=h/(gp)→∞ with q=o(log p), L=log q, A=log L, rational β>1,
η=q^(−β), T=βL+log 2, δ=η^(1/3) and gδ/L→∞. Require failure ≤η
and total work ≤3h+gp(T+Cδ) for fixed rational 0<C<6/2^(4/3).
Test optimal mean work less 3h in units gp within bounded error.

| Access | Prediction |
|---|---|
| Ordinary | 2A−1.5 log A |
| Paid preview | 2A−2 log A |
| Independent or rank first | Infeasible at this cap |

Seek joint attainment even with only o(gpδ) extra allowance above
3h+gpT. One policy must meet both criteria in each feasible class.
Test requiring first-color hits before switching, walks in either
direction, capped waits and rare fallback allocations. Check all
separating circuits at the ηδ scale and account for large conditional
expenditures. A cheaper eligible policy or an unavoidable unbounded
excess changes the predictions. Seek sharp corrected bounds if needed.

## Sources checked (KB)

KB unavailable. No tool and scripts/research-kb status reported no
executable. Reviewed [#7955 §§4–10](https://github.com/isogeny-labs/crypto/pull/7955)
for the isolated pair threshold and exact arithmetic,
[#7951 §§5–14](https://github.com/isogeny-labs/crypto/pull/7951)
for extended tapes, adaptive exposure and cutoff policies,
[#7947 §§5–9](https://github.com/isogeny-labs/crypto/pull/7947)
for two-sided gap probabilities and reciprocal waits, and
[Duminil-Copin, Introduction to Bernoulli percolation](https://www.ihes.fr/~duminil/publi/2017percolation.pdf)
§1, Fig. 2 and (1.1) for the planar contour idea. The finite dependent
case needs separate bounds. No priority claim, experiments, prior
checkpoint exemptions or cryptographic conclusions.
