# Counting residual candidates

Lean 4.34.1 with bundled Std only. From the repository root run
`tools/lean/proof-gate.sh research/pencil_scan_20261212/proof/Coverage.lean`.
Then from this directory run

```sh
dest=$(mktemp -d)
lean -o "$dest/Coverage.olean" Coverage.lean
LEAN_PATH="$dest" leanchecker --fresh -v Coverage
```

See [checks](checks.txt) for the version, gate, axioms, digest and replay.

## Map to the residual set bound

Use lists without repetitions. Rows are unavailable labels outside
the set of labels with many crowded slopes. Columns are nonzero
slopes outside the approximation U. A hit is a positive incidence
whose opposite side meets the auxiliary sample of missing coupons.
Bad includes witnessed slopes, including those caused by leakage.
Exceptional columns are mistakes of the approximation. A regular
column has load at most k and every column has load at most r.
A poor row has fewer than d hits.

- `rows` gives the lower bound on total hits when all rows qualify.
- `splitCol` partitions the total on removing a column.
- `columns` sums loads over bad and exceptional columns, allowing overlap.
- `remove` counts rows discarded by a Boolean predicate.
- `residual` combines both counts with the poor rows restored.
  It bounds the size of the **whole** residual candidate set, even
  though only some rows contribute witnesses.

All predicates may depend on all the data. This finite implication
is the point where the message-dependent selection is allowed.
The norm approximation, concentration, instantiation in the field,
coding bound, stopping rules and bills are written mathematics.
