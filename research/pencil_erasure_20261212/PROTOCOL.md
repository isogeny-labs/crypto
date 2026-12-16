# One signed list after abort erasure

[Draft #8005](https://github.com/isogeny-labs/crypto/pull/8005).
Frozen before proof. Written mathematics, Lean checks and typesetting only.

## Boundary

Use #8001's odd prime field, distinct labels s,t fixed before sampling.
Pay h per independent uniform installation b without preview, selection
or return. Pay g for each sequential X²−bX+u with fresh independent
uniform u. Only distinct roots yield signed incidence rows.
Allow arbitrary observed prefix policies, private coins, early success
and terminal failure. Require a checked combination for e_s−e_t.

Keep #8001's exact word prices. Set q=h/(gp)→∞, q=o(log p),
L=log q, A=log L, fixed rational β>1, η=q^(−β), T=βL+log 2,
δ=η^(1/3), gδ/L→∞ and fixed rational 0<C<6/2^(4/3).
Require failure ≤η and work ≤3h+gp(T+Cδ) on every path.
No mean constraint in the converses.

## Audit rules

Use an isolated trusted online recorder. No reread, sampler access,
feedback or prefix queries. An explicit terminal abort may erase
everything. On submission freeze the record before the verifier sees
any list. Require one exact independent paid sequential scan for any
one proposed complete list. The public verifier limit is the public
sampler term cap plus two. Use the earlier bounded cap in the upper
construction. Reject if the sum is wrong or any term was unobserved,
including cancelling pairs. Repetitions are allowed. Test bare
acceptance and, on acceptance, supply any genuine occupied block
per term, numbered locally within its installation. Fix integer
width 1≤w≤p beforehand. No other queries. Compare exact lossless
replay and unrestricted edge answers at submission. Stretch to
simple paths without repeated vertices.

Charge combined peak bits including all states, channels, transients,
layouts, archives, copies, clearing, submission, answers and verifier.
Bill every operation and failure. Count all submitted terms.

## Predictions and ways to refute them

Test expected and reachable worst peak orders p(1+log(p/w)) bits
with block witnesses, p for acceptance alone, p A log p and p L log p
respectively for raw replay. Seek high probability at the mean scale.
Require a joint construction with mean work at most
3h+gp(2A−1.5 log A+O(1)), mean length O(√p),
cap O(√(p/(ηδ))) and tail O(p/r²) above √p.

Try terminal counts for narrow blocks and shared random suffixes
from fixed dense cuts for wide blocks. Test whether a cancelling
pair recovers a membership test without actual probes. Reject a
transfer that needs answers after an abort, relies on uniform
stopped words, exceeds the list limit or changes what is checked.
A cheaper admissible policy or a necessary resource loss refutes
the corresponding order. For simple paths seek a lower bound or
a precise separation and identify the missing geometry.

## Sources checked (KB)

KB unavailable. No MCP status tool and scripts/research-kb status
reported no executable. Reviewed [#8001](https://github.com/isogeny-labs/crypto/pull/8001)
§§4–16, its leads and finite state count. Its repeated-root continuation
can abort under this rule. [Roughgarden, Theorem 1.10 proof](https://arxiv.org/abs/1509.06257)
passes the memory state from one prefix to a continuation, with a
worst-input guarantee on a different problem. Here success is averaged
over independent receipts. [Vigna](https://arxiv.org/abs/1206.4300)
assumes monotone inputs for the high/low index representation.
Retain #8001's shrinking masks. No novelty or performance claim.
