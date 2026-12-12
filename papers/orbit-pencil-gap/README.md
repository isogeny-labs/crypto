# When changing coordinates cannot remove a generator penalty

**Anonymous analytic draft · external review pending · not submitted**

[Manuscript](orbit.pdf) · [Frozen question](../../research/pencil_orbit_20261211/QUESTION.md) · [Self-review](../../research/pencil_orbit_20261211/REVIEW.md) · [Research leads](../../research/pencil_orbit_20261211/LEADS.md)

For a fixed sparse rank calculation, the first generator determines
whether optimal coordinates permit cubic or quartic field work. The
claim concerns a synthetic family and a specified algorithm. There is
no claim of priority, measured speedup or single-target advantage.

| Scope | Source |
|---|---|
| Quantifiers, law and statement | [Section 1](orbit.tex) |
| All nonmonomial maps | [Section 2](support.tex) and [formal scope](../../research/pencil_orbit_20261211/proof/README.md) |
| Permutations, including zero constants | [Section 3](flags.tex) and [Section 4](cancellations.tex) |
| Ratios and single-target accounting | [Sections 5–6](consequence.tex) |
| Inherited construction, geometry, kernel and ledger | Appendix A2–A17 adapts [#7861](https://github.com/isogeny-labs/crypto/pull/7861) and retains its numbering. |

Run `make compact` here with GNU Make, pdfLaTeX, Ghostscript and
Poppler available. This runs the shared paper checks and rewrites
the output with embedded subsets. Use `pdfinfo -url orbit.pdf`
to inspect the source links. No experimental data are required.
