# Frames and generators in sparse Lefschetz pencils

[Paper](lefschetz.pdf) · [PR #7861](https://github.com/isogeny-labs/crypto/pull/7861) · [Study](../../research/pencil_lefschetz_20261211/)

Anonymous analytic draft. Self-review complete. No submission or posting.
External mathematical review, novelty assessment, authorship and submission
authorization remain open.

## Claim and source map

This mathematical extension of [#7856](https://github.com/isogeny-labs/crypto/pull/7856)
removes the high-multiplicity endpoints. The kernel comparison now
distinguishes recovery of the axes from recovery of the ordered generators.
The Jacobian selector in the earlier study is replaced by a calculation
with third derivatives. A fixed-generator argument uses a simple pole
to control cancellations even in the identity control.

| Result | Source |
|---|---|
| Theorem and sampling | [§1](lefschetz.tex) and [protocol](../../research/pencil_lefschetz_20261211/QUESTION.md) |
| Geometric incidence and degree bound | [§§2–4](geometry.tex) and [§§5–6](discriminant.tex) |
| Intrinsic axes and full stabilizer | [§§7–8](axes.tex) |
| Policies, kernel and pivot diagram | [§§9–10](kernel.tex) and [§11](mixture.tex) |
| Presentation probabilities, constants, storage | [§§12–13](density.tex) and [§§14–17](ledger.tex) |
| Proof scope | [Self-review](../../research/pencil_lefschetz_20261211/REVIEW.md) and [Lean](../../research/pencil_lefschetz_20261211/proof/README.md) |

## Reproduction

Run `make compact` here with pdfLaTeX, TikZ, Times fonts, Poppler and
Ghostscript. This includes the shared clean build and layout checks.
Inspect embedded links with `pdfinfo -url lefschetz.pdf`. The Lean guide
specifies the release, axiom audit and fresh replay.

The paper uses standard projective intersection and finite morphism
results. No measurements are required for its analytic claims. There is
no assertion of optimality over arbitrary frames, prevalence among all
pencils, timing or single-target complexity. The checkpoint-dependent
audit in [#7834](https://github.com/isogeny-labs/crypto/pull/7834) remains
pending.
