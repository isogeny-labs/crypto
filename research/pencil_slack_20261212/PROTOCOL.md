# One policy for both bills

[Tracking draft #7951](https://github.com/isogeny-labs/crypto/pull/7951).
Frozen before proof. Written mathematics, Lean and typesetting only.

## Access and charges

Fix distinct labels s,t before sampling over the odd prime field
of size p. Each installation costs h≥1 including the first and
reveals an independent uniform b. No preview, choice or return.
Each sequential receipt X²−bX+u costs g≥1 for an independent
uniform u. Only distinct roots supply a signed incidence row.
Return a checked combination of observed rows giving e_s−e_t or
report failure. Every history must terminate within the cap.

Allow arbitrary observed-prefix decisions and private randomness.
Compare independent schedules (including unequal, random, zero
or infinite planned lengths), a separate information control
buying both first sums up front before draws without return, and
full rank first. Permit early success and terminal failure equally.
Bill the unconditional mean including every failed path. Charge
all installations, repeated draws, input, roots, rejections, coins,
control, price and threshold arithmetic, movement, storage, graph
work, output and independent verification. Use the logical word
model in #7938 including exact price comparisons. No shared setup.

## Predictions and tests

Let q=h/(gp)→∞ with q=o(log p), L=log q and A=log L.
Fix rational β>1 and rational γ>0. Put η=q^(−β),
T=βL+log 2 and σ=A^(−γ). Require failure probability ≤η
and every bill ≤3h+gp(T+σ). Assume gσ/L→∞ in word units.

Test a necessary cap of at least 3h+gp(T−o(σ)).
Test the following optimal means after subtracting 3h and
dividing by gp, within bounded additive error.

| Access | Prediction |
|---|---|
| Ordinary adaptive | 2A−1.5 log A |
| Paid preview | 2A−2 log A |
| Precommitted | (T+log(1/σ))/2 |
| Full rank first | Infeasible at this cap |

A better eligible policy or a necessary unbounded excess defeats
the corresponding prediction. Seek matching bounds or a sharp
corrected obstruction. Require a single policy per class for both
bills. Check failure events beyond two untouched labels, their
overlap, long conditional waits, early exits and adaptive changes
of allocation. A union bound costing more than ησ cannot by
itself establish feasibility.

## Sources checked (KB)

KB unavailable (no tool and scripts/research-kb status reported no
executable). Reviewed [#7938 §§3–9](https://github.com/isogeny-labs/crypto/pull/7938)
including the finite tree, alternate walk test, horizon and word
bill, [#7947 §§4–9 and leads](https://github.com/isogeny-labs/crypto/pull/7947)
on hidden sums, integrated deficits and unbounded waits, and
[Duminil-Copin, Introduction to Bernoulli percolation](https://www.ihes.fr/~duminil/publi/2017percolation.pdf)
§1, Fig. 2 and (1.1) for the contour method. The planar counting
argument needs a fresh dependence analysis. No priority claim,
experiments, benchmark inference or cryptographic conclusions.
