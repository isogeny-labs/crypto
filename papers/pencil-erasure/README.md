# How much must a verifier remember after erasure?

**Anonymous analytic draft. Independent review pending. Unsubmitted.**

[Paper](erasure.pdf) · [Frozen comparison](../../research/pencil_erasure_20261212/PROTOCOL.md) ·
[Claim map and self-review](../../research/pencil_erasure_20261212/REVIEW.md) ·
[Lean reproduction](../../research/pencil_erasure_20261212/proof/README.md)

The paper studies the combined peak storage of a synthetic relation
collector, archive and verifier after permitting erasure on abort.
The signed-list argument uses cancellation and two additional slots.
The simple-path control leaves the typical visibility question open.
No empirical or cryptographic performance claim is made.

Run `make compact` here with pdfLaTeX, TikZ, Poppler and Ghostscript.
The shared build checks references and box warnings. Lean replay is
separate. No experimental input is needed.

## Before submission

- [ ] Independent review of the state argument, probability and audit model.
- [ ] Recheck the geometry, scheduling and resource estimates.
- [ ] Independently replay Lean and inspect its correspondence to §§7 and 9.
- [ ] Check related work, overlap, attribution, authorship and venue requirements.
