# A finite bound for arbitrary witness blocks

Lean 4.34.1 with bundled Std. From the repository root run

```sh
tools/lean/proof-gate.sh research/pencil_archive_20261212/proof/Archive.lean
```

From this directory repeat the independent replay with

```sh
dest=$(mktemp -d)
lean -o "$dest/Archive.olean" Archive.lean
LEAN_PATH="$dest" leanchecker --fresh -v Archive
```

[Source](Archive.lean) · [Gate, axiom checks and replay](checks.txt)

For each state choose m distinct products and at most w allowed
positions per product. Keys and sets of positions may depend on the
state. They need not come from disjoint or aligned blocks. If every
distinct tape in a list has length n+m over an alphabet of size p
and fits at least one listed state's answers, then
`Archive.stateCount` bounds the list length by the number of listed
states times w^m p^n.

- `volume`, `allWords` and `wordBound` bound concatenated enumerations
  and cover every residual word.
- `restore` reconstructs one deleted coordinate. `residual` proves
  that all other requirements survive deletion with their shifted
  positions, using distinctness of products.
- `recover` proves inclusion in the reverse enumeration even with
  repeated occurrences and arbitrary choices of witnesses.
  `expandBound` counts the branches. `stateCount` sums over states.

The paper applies this with m+n=p. The bridge from reachable states
to allowed slots, the membership bound for wide blocks, probability,
online representation and the single-target collector are written
arguments. No assertion of overall formal verification.
