# Storage of receipt evidence for one prescribed difference

[Draft #8001](https://github.com/isogeny-labs/crypto/pull/8001).
Frozen before proof. Written analysis, Lean checking and typesetting only.

## Fixed boundary

Use the odd prime field with p labels and distinct s,t fixed before any
draw. Pay h per independent uniform installation b without selection,
preview or return. Pay g per sequential X²−bX+u with fresh uniform u.
Only distinct roots give signed incidence rows. Allow adaptive prefix
choices, private coins, early success and terminal failure. Require a
checked combination of observed rows for e_s−e_t.

Keep #7998's word prices, including exact price comparisons. Take
q=h/(gp)→∞, q=o(log p), L=log q, A=log L, fixed rational β>1,
η=q^(−β), T=βL+log 2, δ=η^(1/3), gδ/L→∞ and fixed rational
0<C<6/2^(4/3). Require failure ≤η and work ≤3h+gp(T+Cδ)
on every history. No mean cap in the converse.

## Controls and trust

1. Keep #7998's full sealed trace as control. Also allow any lossless encoding.
2. Separately an isolated trusted recorder sees installations and receipts
   online once. No reread of inputs, sampler communication or feedback.
   It must answer every possible edge query per installation exactly at
   any prefix, even aborts. Report absence or any occupied local block
   of w consecutive draws numbered from the start (last possibly short).
   Fix any integer 1≤w≤p in advance. Include w=1 for positions.
3. Allow exact membership alone. As a stretch remove prefix queries and
   keep universal terminal decoding, including failures. Distinguish
   reachable terminal histories from arbitrary inputs.

Commit one entire immutable list before one paid sequential pass by
an independent verifier. Check every term and the sum. Invalid claims
fail. Count every submitted term even on failure. Charge combined peak
bits for the sampler, recorder, retained evidence, channels, timing,
indexes, temporary copies, layouts, verifier and working output. No
free storage. Bill initialization, reads, writes, movement, arithmetic,
clearing, transmission and all failures.

## Predictions and falsifiers

Test joint expected and reachable worst peak order p(1+log(p/w))
bits, p for membership. Separately test universal recorder capacity
p log(1+pL/w) on arbitrary tapes up to floor(p(T+Cδ)) draws and at
most three installations. Compare raw replay at the same boundary.
Test whether an independent sampler guard can cap space using only
residual risk. Require the construction to keep unconditional mean
work at most 3h+gp(2A−1.5 log A+O(1)), expected length O(√p),
path cap O(√(p/(ηδ))) and tail O(p/r²) above √p.

An indistinguishable pair requiring disjoint answers refutes a code.
Any necessary extra resource, excess risk or cheaper admissible policy
refutes the corresponding prediction. Reject bounds using a uniform
law at a selected stopping time, unpriced replay or an implicit side
channel. Distinguish weaker auditability from compression.

## Sources checked (KB)

KB unavailable. No MCP status tool and scripts/research-kb status
reported no executable. Used [#7998](https://github.com/isogeny-labs/crypto/pull/7998)
§§2–3, 8, 25, 31–37 and its leads for exposure, mean work, space,
slack and verification. [Vigna, Quasi-Succinct Indices](https://arxiv.org/abs/1206.4300)
uses contiguous low fields and unary upper gaps on monotone inputs.
Receipt witnesses in product order need not be monotone. No priority
claim or cryptographic inference.
