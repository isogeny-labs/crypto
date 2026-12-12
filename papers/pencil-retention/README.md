# The memory cost of naming receipts

Anonymous analytic draft for [#7962](https://github.com/isogeny-labs/crypto/pull/7962).
[PDF](retention.pdf) · [Protocol, review and formal scope](../../research/pencil_retention_20261212/README.md)

The paper prices the state passed between two purchases for one
synthetic incidence certificate. It compares explicit trace indices
with a paid terminal membership scan. See §§1–2 and 19–20 for the
quantifiers and costs. There is no experimental or cryptographic
performance claim.

Build from this directory with `make compact` using the shared
paper.mk, pdfLaTeX with TikZ, Poppler and Ghostscript. Each section
is a separate TeX input. The PDF contains links to the frozen
protocol and proof files.

Before submission obtain independent review of the probability
and cost arguments, a wider literature audit and a submission
decision. The current Lean replay covers equation (6).
