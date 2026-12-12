# Pencil reuse and one checked target

[Tracking draft #7913](https://github.com/isogeny-labs/crypto/pull/7913). Analytic question fixed before proof.

## Law, output and controls

Work over an odd prime field of order p. Fix distinct labels s,t in
advance. Each sequential receipt gives the coefficients b,c of a monic
quadratic X²−bX+c. Only two distinct field roots earn a signed incidence
row, oriented by representative order. The requested output is a
verified linear combination of observed rows giving e_s−e_t. Check
receipt indices and actual roots. Count failed attempts, repetitions,
dependent rows and unfinished streams. Keep exceptional labels, including
fixed points of any involution. Distinguish first feasibility T from
first rank p−1, F. Never share setup across targets.

Use fresh independent uniform c throughout. Compare fixed b, independent
fair choices between two distinct fixed b values, independent uniform
b per attempt, and independent uniform b per consecutive block of L
attempts. Include partial blocks. Compare against the repeated-pair
control from the [review of #7905](https://github.com/isogeny-labs/crypto/pull/7905#issuecomment-7645290361).
Use paired transformations with complete reversal and independent
streams for the law. Replaying a prefix gives no additional evidence.

## Predictions and falsifiers

Derive the exact pushforward and attainable rank in each case. Equal
one-draw statistics may hide different waiting laws. A different
target or full-rank tail at matched budgets defeats a marginal-only
transfer. Seek finite laws and bounds at every L, sharp scales at
fixed confidence and in mean for a growing intermediate regime
(including L of order √p) and long batches beyond p log p. Test
whether intermediate reuse preserves the order of p attempts to one
target and p log p to full rank. Seek the limiting long-batch law
and a separation at equal success. A missing edge on a required path,
a repeated pencil or a partial final block can invalidate a heuristic.
Bound the effect of rare histories on expectations. Identify any
range where estimates leave a gap.

## Accounting and evidence

Compare direct processing of identical polynomial receipts at a fixed
budget with requiring full rank and with a charged representation
change. Include generation, validation, setup, rejection, extraction,
graph or matrix work, data movement, storage and independent output
checks in a specified word model. Distinguish expected, hard-cap and
conditional prices. No experimental or cryptographic claim. Written
proofs, Lean checking and typesetting only. No experiments, paid
resources or checkpoint exception. Store evidence here and manuscript
under papers/quadratic-batch.

## Sources checked (KB)

KB unavailable. No MCP tool loaded and scripts/research-kb status
reported no executable. Used the 2026-11-22 lead atlas and the
[prior paper](https://github.com/isogeny-labs/crypto/blob/5846b9dabc187486b17bf6c8067859c6f5fffc48/papers/relation-target/target.pdf)
and review cited above. The prior certificate criterion survives arbitrary
streams but its rank balance requires independent uniform pairs. The
[Frieze–Karoński text](https://www.math.cmu.edu/~af1p/BOOK.pdf),
Theorem 4.1, uses ordinary random graphs. Its edge count cannot be
identified with the number of polynomial draws. No novelty claim.
