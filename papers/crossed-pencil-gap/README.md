# A quartic gap with every pencil member integral

[Eight-page paper](crossed.pdf) · [Study](../../research/pencil_crossed_20261211/) · [PR #7856](https://github.com/isogeny-labs/crypto/pull/7856)

Anonymous analytic draft. Self-review complete. External review, novelty
and prior-art assessment, authorship and submission clearance remain open.
No posting or submission. No priority claim.

## Contribution and sources

This mathematical extension of [#7851](https://github.com/isogeny-labs/crypto/pull/7851)
removes the grid and all reducible members. It treats two sampling laws
separately. The parameter exclusion controls the finer geometry. Conditional
on each certified pencil the cost statement concerns uniform presentations.
The earlier normalized kernel, support estimates and density argument are
adapted here with their hypotheses rechecked. The axes are now recovered
without knowing the parameter.

| Result | Source |
|---|---|
| Distribution, theorem, constants | [§1](crossed.tex) and [frozen protocol](../../research/pencil_crossed_20261211/QUESTION.md) |
| Integrality, base, symmetry | [§§2–3](geometry.tex) |
| Collisions and discriminant diagram | [§§4–5](discriminant.tex) |
| Hidden plane and axes | [§§6–7](recovery.tex) |
| Certificate, kernel and leading keys | [§§8–9](kernel.tex) |
| Probability of retained pivot visits | [§§10–11](density.tex) |
| Full accounting and transport | [§§12–14](ledger.tex) |
| Failure cases and proof boundary | [Self-review](../../research/pencil_crossed_20261211/REVIEW.md) and [Lean](../../research/pencil_crossed_20261211/proof/README.md) |

## Reproduce

Run `make compact` here with pdfLaTeX, TikZ, Times fonts, Ghostscript and
Poppler. This invokes the shared clean build and reference and layout
checks. Use `pdfinfo -url crossed.pdf` to inspect pinned links. The Lean
guide gives the exact audit and fresh replay commands.

The proof uses standard plane Bézout and elementary multivariate resultant
properties. No measurements are needed for its analytic claims. Any timing
comparison would require separate controls. There is no statement about
general pencils or single-target complexity. The finite audit in
[#7834](https://github.com/isogeny-labs/crypto/pull/7834) remains pending.
