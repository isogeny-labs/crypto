# Weighted directions

Use Lean 4.34.1 and Std. From here run

```sh
dest=$(mktemp -d)
lean -o "$dest/Directions.olean" Directions.lean
LEAN_PATH="$dest" leanchecker --fresh -v Directions
```

From the repository root use
`tools/lean/proof-gate.sh research/pencil_threshold_20261212/proof/Directions.lean`.
The [record](checks.txt) contains the audit, target axioms, source
hash and replay status.

## Interface to the first check

The six directions have three opposite pairs. Choose the up and
down pair across the third matching. Through a turn, only immediate
reversal is excluded. Each such word gets a product of nonnegative
integer weights, a per third step and one otherwise. A closed
simple circuit starting at a given face supplies such a word.
Closure and self-avoidance only reduce the relevant sum.

`paths` counts weighted suffixes after a specified heading.
`scale` and `row` control a single transition using factors one
and c. `suffix` propagates the bound through arbitrary lengths.
`freeStart` allows every initial direction. `thirdPrefix` sets
a=128J² and c=4J, proving that at length n+1 the total is at most
2(a+16J)^(n+1) for each integer J≥1.

In the paper divide by (a+32J)^(n+1). The remaining geometric
ratio is below one even though the third prefix vanishes.
The probability comparison, graph lift, isolation bounds, limiting
optimization, timing and cost theorems are written arguments.
