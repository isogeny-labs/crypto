# Peak space for one streaming certificate

Anonymous analytic draft for [#7973](https://github.com/isogeny-labs/crypto/pull/7973).
[Paper](stream.pdf) · [Protocol, claim map and proof](../../research/pencil_peak_20261212/README.md)

The paper prices the maximum accessible sampler bits during
collection, reconstruction and streaming submission of a single
synthetic incidence difference. The independent checker and sealed
trace have separate space accounts. The formal proof covers the
finite transcript implication of §9. Exact leading constants,
the smallest feasible mean and the joint tradeoff across allowances
remain open. No experiment or cryptographic conclusion.

Build from this directory with `make compact` using the shared
paper.mk, pdfLaTeX, TikZ, Poppler and Ghostscript. Each section
has a separate input. The PDF links to the protocol and proof.

Independent mathematical review, a wider literature audit and
a submission decision are still needed. No performance measurements
are used.
