# Removing an arbitrary early set

Lean 4.34.1 with bundled Std. From the repository root run
`tools/lean/proof-gate.sh research/pencil_joint_20261212/proof/Pruning.lean`.
From this directory replay with

```sh
dest=$(mktemp -d)
lean -o "$dest/Pruning.olean" Pruning.lean
LEAN_PATH="$dest" leanchecker --fresh -v Pruning
```

The [record](checks.txt) gives the gate, version, digest, axiom audit
and replay status.

## Map to §§13 and 15

- `injective_count` counts an injection from distinct entries
  into a containing list. `split` separates a column of deletions.
- `exceptions` bounds rows with at least a threshold of losses
  by counting their deleted incidences over all columns. The early
  list contains both labels of every reliable edge. For affected
  slopes use columns j and label maps λ ↦ s−jλ. For affected rows
  use columns (i,j) and maps v ↦ s−(j/i)(v−s). Both are injective
  for each column. Use floor of the respective cutoff plus one.
- `erase` bounds the union of three deletion tests.
  `survivors` combines it with the two orientations of an
  unordered edge. Take size = r² and pairs the coprime pairs.
  Early means a label in the early set, crowded means a slope
  in the template, and loop means a fixed point. Encode a label
  by its unordered orbit and side, extending this to the singleton
  orbit for the loop. Distinct labels on the same side give distinct
  orbits. The coupons list is the deduplicated surviving set.
  At least r²/32 distinct coupons remain when r²≥64 and the stated
  deletion budgets hold.

The predicates may be fully dependent. Field calculations,
the fraction count, posterior reduction, probability estimates,
integration and resource bounds are written mathematics.
