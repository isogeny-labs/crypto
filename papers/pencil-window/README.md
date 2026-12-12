# One target at the third pencil

**Anonymous analytic draft · external review pending · not submitted**

[Manuscript](window.pdf) · [Protocol](../../research/pencil_window_20261212/PROTOCOL.md) · [Review](../../research/pencil_window_20261212/REVIEW.md) · [Formal map](../../research/pencil_window_20261212/proof/README.md)

This study refines the critical regime of [#7913](https://github.com/isogeny-labs/crypto/pull/7913)
for synthetic polynomial receipts. It derives waiting laws and a
word-cost comparison. It does not give a cryptographic result.

| Sections | Sources and scope |
|---|---|
| 1–2 | Statement, derivation of the normalized path and random cuts |
| 3–4 | Contracted graph and finite formulas, Lean cut criterion |
| 5 | Sumset and overlap arguments, Lean arithmetic implication |
| 6–7 | Tail constant from ordinary and shrinking spacings |
| 8–9 | Repeated coefficients, later blocks, means and quantiles |
| 10 | Threshold equality, direct cost and coupon background |

Run `make compact` here with GNU Make, pdfLaTeX, Ghostscript and
Poppler. The shared paper checks run before compression. Inspect
links with `pdfinfo -url window.pdf`. The proof map gives Lean replay.

Before submission, obtain independent review of the small-spacing
and rare-history estimates and formal instantiations, and complete
a novelty audit. No performance data are used or required for the
analytic model. Any application needs separate evidence.
