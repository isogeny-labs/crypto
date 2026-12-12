# How long can a quadratic pencil be reused?

**Anonymous analytic draft · external review pending · not submitted**

[Paper](batch.pdf) · [Frozen question](../../research/quadratic_batch_20261212/PROTOCOL.md) · [Self-review](../../research/quadratic_batch_20261212/REVIEW.md) · [Proof map](../../research/quadratic_batch_20261212/proof/README.md)

The paper derives exact finite laws and two asymptotic regimes for
a synthetic polynomial source of incidence rows. It gives a direct
checked baseline, with no inference of a cryptographic advantage.

| Sections | Scope |
|---|---|
| 1–3 | Main claims, receipt semantics, support, repeated-pair control from the [#7905 review](https://github.com/isogeny-labs/crypto/pull/7905#issuecomment-7645290361) |
| 4 | Every finite batch length, including a partial final batch |
| 5–8 | Conditional mixing, component exploration, isolation and means |
| 9 | Two long batches and a bound on retries |
| 10–11 | Word model, verified outputs, costs and open ranges |

Run `make compact` with GNU Make, pdfLaTeX, Ghostscript and Poppler.
The target runs the shared paper checks. Inspect source links with
`pdfinfo -url batch.pdf`. See the proof map for Lean replay.

Before submission, obtain independent mathematical review, check the
probability arguments and formal instantiations, and complete a novelty
audit. No measurements are required for this analytic model. Any claim
about a different output requires separate evidence.
