# The price of retaining a relation witness

**Anonymous analytic draft. Unsubmitted. Independent review pending.**

[Paper](archive.pdf) · [Protocol](../../research/pencil_archive_20261212/PROTOCOL.md) ·
[Claim map and self-review](../../research/pencil_archive_20261212/REVIEW.md) ·
[Lean replay](../../research/pencil_archive_20261212/proof/README.md)

We price the full archive for one synthetic incidence certificate.
The draft distinguishes complete replay from trusted witness summaries.
It includes the earlier collector argument with attribution. It makes
no claim of empirical improvement or cryptographic performance.

Use `make compact` in this directory with pdfLaTeX, TikZ, Poppler and
Ghostscript. The shared build checks references and overfull boxes.
The proof replay is separate. No experimental input is required.

## Before submission

- [ ] Independent audit of the counting, stochastic and geometric arguments.
- [ ] Confirm the word costs, peak definition, guard and verifier assumptions.
- [ ] Replay the proof independently and review its correspondence to §7.
- [ ] Review related literature, overlap with earlier drafts, attribution, authorship and venue requirements.
