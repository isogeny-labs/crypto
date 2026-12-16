# One target at polynomially small failure

[PR #7926](https://github.com/isogeny-labs/crypto/pull/7926). Analytic comparisons fixed before proof.

## Input and output

For odd prime p and fixed real y take L=floor(p log p+yp)>0.
Draw independent uniform constants in X²−bX+c. Each batch of L
attempts uses an independent uniform b. Compare with refreshing b
on every attempt. Fix two distinct labels in advance. Only a split
polynomial with distinct roots supplies a signed incidence difference.
Return a checked combination of indexed rows producing the prescribed
difference. Compare requiring rank p−1 first on the same input.
Respect sequential access, retain all attempted receipts including
failures, repetitions, partial batches, exceptional positions and retries.
No amortization across targets. Count independent histories separately.
Paired presentations of a given prefix are controls only.

## Predictions and falsifiers

Study T for first feasibility and F for full rank. Invert failure
c p^(−a) for fixed c>0 and 0<a<2. Expect the short extra wait law
from #7921 to predict the required cap below exponent one. A persistent
floor from repeated coefficients would defeat extrapolation to smaller
failure. At exponent one derive the failure profile after two blocks
plus xp attempts for fixed x>0. Separate near-integer reflection shifts,
small components and coefficient repetitions. Determine the transition
through the end of block three, equality cases and a later-block regime.
Use bounds for histories omitted from each leading term. A surviving
mechanism of the same order refutes a proposed constant. Check both
independent-edge and marginal-rate shortcuts.

## Costs and evidence

Use a word model and explicit sampling and refresh prices. Charge
recognition, setup, roots, rejected candidates, data movement, peak
storage, linear algebra, certificate construction and independent
checks. Distinguish fixed caps from expected work with early stopping.
Test complete cost including the best demonstrated direct baseline
at matched success. A gain erased by paid setup or direct access
does not establish a total improvement.

Written proofs, typesetting and Lean checking only. No experimental
runs, prior exceptions, external spending or cryptographic claims.
Store evidence here and paper under papers/pencil-confidence.

## Sources checked (KB)

KB unavailable. No MCP tool and scripts/research-kb status reported
no executable. Used the lead atlas for 2026-11-22, [#7921 §§2–9](https://github.com/isogeny-labs/crypto/blob/31b8a7c04d198e42eb12f4932607e6f3dbbf6e9b/papers/pencil-window/window.pdf),
[#7913 §7](https://github.com/isogeny-labs/crypto/blob/f5d122477c6472888feb746b0d522db501869206/papers/quadratic-batch/batch.pdf)
and [Frieze–Karoński](https://www.math.cmu.edu/~af1p/BOOK.pdf)
Lemma 10.2 on blank coupons. The earlier fixed-step mixture does not
supply a moving-threshold law. Verify all imported steps used here
by derivation and bound the effect of fixed counts. No priority claim.
