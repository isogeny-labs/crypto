# How many missing edges must a sampler remember?

Anonymous analytic draft for [#7966](https://github.com/isogeny-labs/crypto/pull/7966).
[PDF](scan.pdf) · [Protocol, claim map and proof](../../research/pencil_scan_20261212/README.md)

A single prescribed synthetic incidence certificate is checked in
one paid pass after edge commitment. The expected and worst-case
orders of first-switch storage match under the assumptions of §1.
Only the finite counting implication in §13 has a new Lean proof.
Peak storage, optimal constants and the least feasible mean
allowance remain open. No experiments or cryptographic claims.

Build with `make compact` from this directory using the shared
paper.mk, pdfLaTeX, TikZ, Poppler and Ghostscript. Each section
is a separate TeX input. The PDF links to the frozen protocol
and proof files.

Before submission obtain independent mathematical review,
a wider literature audit and a submission decision. No performance
measurements are used in the theorem.
