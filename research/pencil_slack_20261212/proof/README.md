# Exposure on an adaptive tree

With pinned Lean 4.34.1 and Std, run from this directory

```sh
dest=$(mktemp -d)
lean -o "$dest/Exposure.olean" Exposure.lean
LEAN_PATH="$dest" leanchecker --fresh -v Exposure
```

From the root use
`tools/lean/proof-gate.sh research/pencil_slack_20261212/proof/Exposure.lean`.
See [checks](checks.txt) for the version, audit, hash and replay.

## Mathematical interface

Fix coefficients and a private tape. A state contains the complete
history, including which purchase supplies the next draw. Each
entry of `next` is one constant allowed by a specified avoidance
event. Multiplicity is essential. The terminal predicate can
add arbitrary conditions, such as crossing a given circuit oddly.
`count` counts accepted words of length n. `Product` certifies
a realized accepted path with the product of the local lengths of
these lists, including the list at the root.

`Exposure.witness` proves that if count is positive some accepted
path has product at least count. At each node take a child with
largest remaining count and apply induction. `Exposure.exposure`
deduces the upper bound for any uniform cap on accepted products.

For a p-ary experiment divide by p^n. At a node with d forbidden
constants the normalized factor is 1−d/p. The written argument
uses 1−d/p ≤ exp(−d/p) and a lower bound on the sum of d/p on
every accepted path. This is what permits different allocations
without multiplying the failure estimate by their number.

The probability interpretation, graph lift, geometric inequalities,
thresholds, means and complete cost theorem are written arguments.
