# Claim map and self-review

[Paper](../../papers/pencil-erasure/erasure.pdf) · [Protocol frozen before proof](https://github.com/isogeny-labs/crypto/commit/b58fe6a14e6cb8bbef7168bc68f70c93e3a190b5)
· [Formal scope](proof/README.md)

## Dependencies and evidence

| Sections | Statement and role | Evidence |
|---|---|---|
| 1–2 | Combined peak and exact correctness for any one list up to the public limit, including all terms even when they cancel. | Definitions and synthesis |
| 3, 5–6 | Three purchases are normally needed. A fixed prefix on one of the first two tapes is dense with high probability. | Written adaptation of [#8001](https://github.com/isogeny-labs/crypto/pull/8001) |
| 4 | Count losslessly replayable successful histories at the mean and hard scales, removing all failures from each population. | Written |
| 7 | Validity after adding two opposite terms. Membership follows from a common accepted list. | [Erasure.extension and test](proof/Erasure.lean), exactness and inverse updates explicit. The witness-output consequence is written. |
| 8 | A successful archive fixes a block for each selected present row. Sum over states, without enumerating lists. | Written application of the slot count from #8001 §7 |
| 9 | Productive common suffixes have identical final presence. Disagreement forces a later hit. Dense cells give a fixed list in the past or in every productive future. | [Erasure.agreement, resolve, splitCount and denseCell](proof/Erasure.lean). The state and stopping-time interpretation is written. |
| 10 | Count states only for common past rows. Average conditional suffix bounds over the remaining cells. This gives the linear floor. | Written probability argument |
| 11–15 | Retain first hits, price low fields and masks, guard before a costly epoch, count erasure, and check the entire extended list. | Adapted #8001 construction and cost analysis |
| 16 | An exponential family of different supports has identical simple-path answers even at exact positions. Linear visibility suffices for the narrow-block argument. | Written separation and conditional statement |
| 17–34 | Target length, localized search, adaptive sampling, reliability and full cost ledger. | Reproduced with attribution from #8001 and [#7998](https://github.com/isogeny-labs/crypto/pull/7998). The earlier finite contact proof is linked in §22. |

The new checked result is finite and conditional on its explicit judgment
and update rules. See the [axiom and fresh replay record](proof/checks.txt).
No claim of end-to-end machine verification is made.

## Checks against false transfers

- A continuation of repeated roots can always lead to an unaudited abort.
  We require the predicate only on productive futures. We bound how
  frequently such futures can occur from a cell that needs many hits.
- The sampler has one submission. The comparison with an alternative
  list reasons about a single decision function. It never calls a second
  scan, and cannot be used if the recorder sees the list before freezing.
- A successful anchor fits the sampler cap, leaving room for both terms.
  Their net contribution vanishes. Their occurrence remains mandatory.
  Dropping cancelled claims before verification breaks equation (4).
- The chosen dense tape can be biased. Section 6 uses fixed independent
  extensions. Section 8 selects products from each frozen function and
  permits any valid occurrence. A full-width block gives no exponent
  there. Section 10 supplies the separate lower bound.
- A small state is tested at the cut. The future probability is averaged
  without selecting for successful final outcomes or eventual low peak.
  Charging that probability once per possible state would fail.
- The raw archive converse removes failures even at the rare long horizon.
  It makes no demand on a record erased at abort. The upper construction
  also bills work to clear storage and retains the earlier peak.
- Section 16 concerns exact indistinguishability for a particular family
  of histories. It gives no frequency estimate and no improved algorithm.

## Independent review needed

Audit the passage from the recorded state to the common predicate, the
fixed-cut selection, the uniformity over block widths, and the geometric
and cost estimates reused from earlier papers. Experimental results,
checkpoint exceptions and cryptographic conclusions are outside this work.
