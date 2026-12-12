# When a third pencil is not enough

**Anonymous analytic draft · external review pending · not submitted**

[Paper](confidence.pdf) · [Protocol](../../research/pencil_confidence_20261212/PROTOCOL.md) · [Audit](../../research/pencil_confidence_20261212/REVIEW.md) · [Proof map](../../research/pencil_confidence_20261212/proof/README.md)

Matched-confidence budgets for synthetic polynomial incidence streams,
including repeated coefficients and an explicitly priced direct method.
No cryptographic input or experimental result.

| Scope | Source |
|---|---|
| Question, normalization and profile | §§1–3 |
| Boundary rigidity, exceptions and moving estimates | §§4–7 |
| Plateau, ties, fourth block | §§8–10 |
| Fresh controls, complete billing and early checks | §§11–13 |

Run `make compact` with GNU Make, pdfLaTeX, Ghostscript and Poppler.
The shared paper checks precede compression. Inspect source links with
`pdfinfo -url confidence.pdf`. Follow the proof map for Lean replay.

Before submission, obtain independent mathematical review of the
exceptional-set bounds, tie estimates and cost assumptions, and perform
a novelty audit. No measurements enter the derived laws. A practical
performance claim would require separate evidence.
