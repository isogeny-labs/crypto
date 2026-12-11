# A quartic presentation gap without projective symmetry

[Read the paper](rigid.pdf) · [Study](../../research/pencil_rigid_20261211/) · [PR #7844](https://github.com/isogeny-labs/crypto/pull/7844)

Anonymous analytic draft. Self-review complete. External review, a full
literature comparison, authorship and submission clearance remain open.
No submission or claim of priority.

## Reproduce

Run `make compact` here with pdfLaTeX, TikZ, the standard Times fonts,
Poppler and Ghostscript. This runs the shared clean build and layout checks
and embeds a compact PDF. Use `pdfinfo -url rigid.pdf` to inspect the
links to the pinned study and formal source.

| Claim | Source |
|---|---|
| Distribution and rules | [Frozen question](../../research/pencil_rigid_20261211/QUESTION.md) and [§§1–2](rigid.tex) |
| Full stabilizer, smoothness, weaker test and figure | [§3](geometry.tex) |
| Normalized kernel, ceiling and shift algorithm | [§§4–5](work.tex) |
| Truncated quotient, counting, transport and storage | [§§6–9](density.tex) |
| Conditional Lean results and receipts | [Reproduction guide](../../research/pencil_rigid_20261211/proof/README.md) |
| Adversarial checks and literature limits | [Self-review](../../research/pencil_rigid_20261211/REVIEW.md) |

The theorem concerns one shear distribution and a fixed rank algorithm.
It does not settle the uniform ambient-coordinate case, the minimum cost
of Hilbert functions or single-target complexity. It uses no experimental
data. The checkpoint-dependent audit in [#7834](https://github.com/isogeny-labs/crypto/pull/7834)
remains pending.
