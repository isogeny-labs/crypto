# A quartic gap under uniform ambient coordinates

[Read the paper](ambient.pdf) · [Tracking PR #7851](https://github.com/isogeny-labs/crypto/pull/7851) · [Study](../../research/pencil_ambient_20261211/)

Anonymous analytic draft, self-reviewed. External mathematical review,
a prior-art and novelty audit, authorship and submission authorization
remain open. No submission or priority claim.

## Claim map

This is a mathematical extension of [#7844](https://github.com/isogeny-labs/crypto/pull/7844)
to uniform invertible changes of all three variables. The new recovery
procedure uses only the common arrays and d,p. It recovers the coordinates
up to a common scalar on every promised sample. The lower bound on the
cost ratio is probabilistic. There is no measurement, speed comparison,
claim over all pencils or single-target conclusion.

| Claim | Committed source |
|---|---|
| Sampling, theorem and geometry | [§§1–2](ambient.tex) and [frozen rules](../../research/pencil_ambient_20261211/QUESTION.md) |
| Recognition and figure | [§§3–4](recovery.tex) and [Lean map](../../research/pencil_ambient_20261211/proof/README.md) |
| Certificate, normalized kernel and pivot correspondence | [§§5–6](kernel.tex) |
| Counting over the full matrix product | [§§7–8](density.tex) |
| Finite constants, support, storage and transport | [§§9–11](ledger.tex) |
| Boundary checks | [Self-review](../../research/pencil_ambient_20261211/REVIEW.md) |

## Reproduce

Run `make compact` here with pdfLaTeX, TikZ, Times fonts, Poppler and
Ghostscript. This invokes the shared `make check` and compresses the PDF.
Use `pdfinfo -url ambient.pdf` to inspect the pinned proof and question
links. The formal audit and fresh replay commands are in the Lean map.
No measurements are needed for the analytic claims. Any future timing
study would require a separate protocol. The checkpoint-dependent work in
[#7834](https://github.com/isogeny-labs/crypto/pull/7834) is still pending.
