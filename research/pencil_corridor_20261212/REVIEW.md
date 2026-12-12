# Claim map and self-review

[Paper](../../papers/pencil-corridor/corridor.pdf) · [Pre-proof protocol](PROTOCOL.md)
at [c9067cd](https://github.com/isogeny-labs/crypto/commit/c9067cdaa8b11cf45307e7ec846c86ff78635f01).
The draft supports the frozen predictions within the ranges below.
Independent review remains open.

## Where to check the argument

| Sections | Dependency and claim | Evidence |
|---|---|---|
| 1–2 | Combined peak includes all temporary storage, checker and submission. Only sealed trace storage is separate. Failed lists count. | Definitions |
| 3–16 | Lower bounds from #7986 on the sampler alone apply to the combined peak and its expectation. Endpoint exposure, early switching, reflection, explicit positions and mean budget interpolation allow randomized mixtures. | Reproduced reasoning, earlier reflection proof linked in §12 |
| 17–19 | #7994 geometry adapted to a square minimizing the larger coordinate. Both affine destinations must be excluded. Residual risk outside the untouched event is at most (C+o(1))ηδ. The tail lower bound stops at a sufficiently small multiple of R*. | Written |
| 20–21 | Scan one residue per row to compute a bounded walk. Charge an empty square and degeneracies. Use #7994's torus lift and contour count. | Written |
| 22 | New locality argument. Cap even omitted vertex distances. Apply full cuts and bound the depth of the first globally open crossing. Each contact pays for at most one layer. | [Lean scope](proof/README.md) and [replay](proof/checks.txt) for the finite argument conditional on trails |
| 23–24 | New simultaneous bound using connected sets of missing edges on fixed tape prefixes. Generate both sides of every box. Pay for repeats before sorting. | Written |
| 25–32 | Combine #7986 activation and #7994 exposure with the local bound. Protect endpoint hits throughout. Charge reference aborts, dictionary failures and length checks. Compute unconditional mean. | Written |
| 33–37 | Compact dictionaries from #7986. New restricted search, cycle deletion and independent paged checker. Include padding, position lists, arithmetic, submission and clearing. | Written word model |
| 38 | One policy per budget setting. Bounds hold for sufficiently large p, fixed admissible β,C and, for the mean extension, D at least max(60,2D₀). | Synthesis |

## Attempts to break the transfer

- In a path of three vertices, deleting the middle vertex disconnects the ends. A global distance bound alone says nothing about that induced graph. A chain of missing edges may be a tree with no circuit. The proof needs both short closed circuits for the torus argument and small connected components for the artificial boundary.
- The two lifted edges of a single product are absent together. Multiplying their absence probabilities would understate risk. Section 23 counts distinct color and product pairs and uses prefixes fixed before testing for connection. Stopping at the first hit would otherwise make the last observed receipt a biased sample.
- A two-color detour can be long even alongside a direct third edge. An arbitrary search tree gives no shortness guarantee. Section 35 uses breadth-first layers and checks the bound before allocating the output.
- A direct array of one position per possible product uses order p log p bits. Binary search per receipt can multiply the scan price by log p. Section 36 allocates pages only for requested blocks, fills all copies at the first hit and checks each term even when it cancels.
- Endpoint failure already spends almost all the allowance. Section 31 compares the empty-square risk with the remaining margin, including aborts on bad histories. It never charges all failures to an independent length tail.

## Review still needed

Check the stopped-history lower bounds, torus disk and contact hypotheses,
joint exposure estimates and bit packing independently. Lean does not
formalize these bridges or the asymptotic theorem. The scan model supplies
a trusted immutable trace of O(1+N) words for N receipts. Requiring the
sampler to identify receipts before the scan changes the memory order.
A total storage claim must specify the evidence retained. No optimum
leading constant, empirical speedup or discrete-logarithm conclusion follows.
