# A quartic presentation gap for sparse Macaulay ranks

**Analytic draft. No approval to post or submit.**
[Paper](gap.pdf) · [Source](gap.tex) · [Study](../../research/pencil_sparse_gap_20261211/README.md) · [PR #7834](https://github.com/isogeny-labs/crypto/pull/7834)

The proposed mathematical contribution is a matching upper and lower
order bound for one specified sparse kernel. The lower bound uses early
dense pivots, even when later fill-in is ignored. The explicit construction
has no nonidentity diagonal base symmetries in the centered coordinates.
The result ranges over primes above the degree and does not classify all
automorphisms. The operation count is an accounting result for this
algorithm. No speed comparison, solver result, or end-to-end complexity
improvement is asserted.

## Build and evidence

Run `make compact` with pdfLaTeX and Ghostscript. This runs `make check` before subsetting the embedded fonts. The paper contains analytic bounds
only. Sections 1–6 use the specification and construction at
`crypto:research/pencil_sparse_gap_20261211/{PROTOCOL.md,README.md}`.
The coefficient bound, prime-size argument using the classical prime
number theorem and constants in sections 2, 3, 7 and 8 are derived in
`crypto:papers/sparse-pencil-gap/gap.tex`. The limits 1/500 and 71/140
bound the leading ratio and are not claimed to be optimal.

[Reproduction and ledger](../../research/pencil_sparse_gap_20261211/REPRODUCE.md)
describes the two Rust programs. All finite measurements remain outstanding.
The predecessor [#7831](https://github.com/isogeny-labs/crypto/pull/7831)
counts dense suffixes and supplies no sparse measurements.

## Before submission

- [ ] Audit novelty against sparse Gaussian elimination, Macaulay matrix
      methods, generic coordinates, fill-in and truncated multivariate division.
      Add a reviewed literature comparison and bibliography.
- [ ] Obtain external review of the triangular quotient, geometric promises,
      prime exclusions, scope of the supremum and accounting.
- [ ] Complete the finite audit with checkpoint access, paired field and
      support ledgers, negative controls and the separately frozen holdouts.
      Rebuild the PDF with links to evidence and a plot.
- [ ] Review the formal proof map and close or explicitly delimit every gap.
- [ ] Obtain owner clearance for any external posting.
