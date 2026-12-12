# Feasibility at the first scale beyond untouched labels

[Draft #7955](https://github.com/isogeny-labs/crypto/pull/7955).
Freeze before proof. Written mathematics, Lean and typesetting only.

## Information and billing

Odd prime p, distinct labels s,t fixed before sampling. Pay h≥1
for each independent uniform installation b, including the first,
without preview, selection or return. Sequential X²−bX+u receipts
cost g≥1 with fresh independent uniform u. Distinct roots alone
give signed incidence rows. Output a checked combination of observed
rows for e_s−e_t or terminal failure. Allow early success and
explicit failure equally. Charge all paths in the unconditional
mean and enforce the cap on every path.

Compare lengths fixed independently of observations (including
mixtures, unequal, zero, infinite and uncompleted blocks) against
all observed-prefix decisions with private coins. Include full
rank first separately. Use the logical word model and exact price
comparisons of #7951. Charge all installations, draws, repetitions,
coins, control and threshold arithmetic, input, roots, rejection,
storage, movement, graph work, reconstruction and independent
verification. No free setup, cross-target sharing or unpriced retry.

## Predictions and falsifiers

Assume q=h/(gp)→∞ with q=o(log p), L=log q, fixed rational β>1,
η=q^(−β), T=βL+log 2, δ=η^(1/3), gδ/L→∞. Require failure ≤η.
Test the following infimum caps after subtracting 3h and dividing
by gp, to additive o(δ).

| Class | Candidate |
|---|---|
| Independent | T+C*δ with C*=6/2^(4/3) |
| Adaptive | T+o(δ) |
| Full rank first | Infeasible on this scale |

Test whether just one first-switch decision on rare histories
can give the adaptive upper bound, and price its mean. A cheaper
eligible schedule, a larger necessary correction or a residual of
order δ after normalization would change the predictions. Treat
all six possible isolated pairs and their overlaps, extremes of
the allocation, early exits and longer boundary circuits.

For each fixed rational C>C* ask for the optimal independent mean
at cap 3h+gp(T+Cδ), through o(gp). Test whether a deterministic
allocation with equal first two lengths is optimal at this
precision. Derive the centered optimization and check mixtures.
Use the same policy for both bills. In particular a proof using a
fixed positive third prefix does not establish a vanishing third
mean. Seek matching corrected obstructions if necessary.

## Sources checked (KB)

KB unavailable. No tool and scripts/research-kb status reported no
executable. Reviewed [#7951 §§3–4, 10–14 and leads](https://github.com/isogeny-labs/crypto/pull/7951)
for padded horizons, closed pairs, variable exposure and the
limitations of the former fixed-margin bounds, and
[Duminil-Copin, Introduction to Bernoulli percolation](https://www.ihes.fr/~duminil/publi/2017percolation.pdf)
§1, Fig. 2 and (1.1) for the contour method. The anisotropic
finite graph needs its own counting and dependence estimates.
No priority claim, experiments, checkpoint exemptions or
cryptographic conclusion.
