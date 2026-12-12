# The directed obstruction in a rectangle

Lean 4.34.1, bundled Std only. From the repository root use

```sh
tools/lean/proof-gate.sh research/pencil_visibility_20261212/proof/Visibility.lean
```

From this directory reproduce the independent replay with

```sh
dest=$(mktemp -d)
lean -o "$dest/Visibility.olean" Visibility.lean
LEAN_PATH="$dest" leanchecker --fresh -v Visibility
```

[Source](Visibility.lean) · [Axiom reports, gate and replay](checks.txt)

## Exact scope for §§5–6

Index interior face centers by 1≤i≤m, 1≤j≤n. The exterior layer
has bottom or left coordinate zero and top or right coordinate
n+1 or m+1. Start on the bottom or right. Finish on the left or
top. Each dual arc is a unit grid step. North and west are charged.
The hypothesis `Balance` requires the sum over arcs of the potential
at the tail minus that at the head to equal one for every integer
potential equal to one on starts and zero on finishes.

- `truncate` and `advance` close reachability under following an
  arc. Reaching a previously used point takes a shorter prefix.
- `nonpositive` bounds total flux for a potential nondecreasing
  along arcs. `crossing` uses the indicator of the reachable set
  to derive a contradiction if no finish is reachable.
- `drift` computes the signed displacement and bounds both forward
  displacements by the charge. It also proves distinctness of origins.
- `obstruction` assumes balance, unit arcs and both side ratios at
  most two. It derives a nonempty vertex-simple directed crossing
  with at least a third of the steps charged. A length-r crossing
  starts within 2r sites of the bottom-left or top-right corner
  on the indicated side.

The planar construction of the arc list from the failed primal
crossing and its balance identity are written arguments. The proof
does not formalize the missing-coupon, finite-field, sampling or
resource estimates.
