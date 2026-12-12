# One target in the critical window

[Protocol](PROTOCOL.md) · [Paper](../../papers/pencil-window/window.pdf) · [Self-review](REVIEW.md) · [Lean map](proof/README.md) · [Leads](LEADS.md)

Fix an odd prime p, a real y and two distinct labels before sampling.
Hold the linear coefficient for L=floor(p log p+yp) draws. The
comparisons give a certificate for a prescribed difference, with
full rank as a more restrictive stopping policy.

* After two distinct coefficients, missing edges of each matching
  converge to independent Poisson point sets on the path. The mean
  cut count in the limit is exp(−y). The actual mean rank deficit
  has an additional limiting 1/2 from a repeated coefficient.
* A single reflection drives the entire third block. Section 3 gives
  a computable law and §4 gives a deterministic error bound.
* At fixed success the leading target and full budgets agree. The
  early savings are of order p. The expected positive delay beyond
  two blocks grows as log p even though its distribution is tight.
  Sections 6–9 give the constants and account for later retries.

Synthetic analytical results for external review. No new observations
or inference of a cryptographic advantage.
