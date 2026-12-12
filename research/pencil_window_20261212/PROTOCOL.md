# Critical reuse window for a checked incidence target

Tracking draft [#7921](https://github.com/isogeny-labs/crypto/pull/7921).
Question and comparison fixed before proof.

## Model

Use the receipt law and word accounting of [#7913](https://github.com/isogeny-labs/crypto/pull/7913).
For odd prime p and fixed real y, set L=floor(p log p+yp) with L positive.
Choose distinct s,t in advance. Each block of L coefficients X²−bX+c has
a fresh independent uniform b and independently uniform constants c.
Only two distinct field roots supply a signed incidence difference.
Require a checked linear combination equalling e_s−e_t, including
provenance against observed coefficients. Compare first feasible time
T with first rank p−1, F. Keep all draws, repetitions, double roots,
failed rows, exceptional positions, partial blocks and later retries.

## Competing hypotheses

* Complete-first-block approximation versus missing edges of both
  matchings at time L+p log p+xp with x ≤ y. A positive limiting
  chance of an extra cut that changes success falsifies completeness.
* Independent uniform edges in block three versus one shared reflection
  and fresh constants. A different failure law or mean falsifies transfer.
  Test whether finitely many additional attempts can affect fixed
  quantiles yet fail to describe expected delay.
* Predict a bounded number of missing edges at 2L and a nontrivial
  target versus rank separation at the p scale. Derive the joint law,
  confidence corrections, finite error control and quantitative tails.
  Check uniform integrability wherever means are inferred. Resolve or
  bound ties at limiting quantiles. Retain the repeated-coefficient
  histories even when their probability vanishes.

## Boundary and checks

Use identical sequential polynomial access. Compare direct certificate
processing with waiting for full rank at equal success. Price sampling,
recognition, setup, root extraction, rejection, storage, movement,
search, reconstruction and fresh validation. Keep budget and total
work distinct. Use independent streams for laws and paired identical
prefixes only as controls. No repetitions count as new evidence.

Synthetic written mathematics, Lean proof checks and typesetting only.
No cryptographic inputs, sampling experiments, paid resources or new
checkpoint exception. Store checks here and manuscript under
papers/pencil-window. Include counterexamples and limits of applicability.

## Sources checked (KB)

KB unavailable. No MCP status tool was loaded and scripts/research-kb
status reported no executable. Used the 2026-11-22 lead atlas, the
[prior paper, especially §9](https://github.com/isogeny-labs/crypto/blob/f5d122477c6472888feb746b0d522db501869206/papers/quadratic-batch/batch.pdf)
and [Frieze–Karoński](https://www.math.cmu.edu/~af1p/BOOK.pdf) §10,
Lemma 10.2 on Poissonization of draws with a blank coupon. Here horizons
are deterministic and joint absences require direct control. No priority
claim or external data.
