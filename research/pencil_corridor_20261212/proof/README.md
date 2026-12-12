# Local distance layers

Lean 4.34.1 with bundled Std. From the repository root run

```sh
tools/lean/proof-gate.sh research/pencil_corridor_20261212/proof/Corridor.lean
```

Replay from this directory with

```sh
dest=$(mktemp -d)
lean -o "$dest/Corridor.olean" Corridor.lean
LEAN_PATH="$dest" leanchecker --fresh -v Corridor
```

[Checked source](Corridor.lean) · [Receipt](checks.txt)

## Formal boundary for §22

Use primal edges as E. Two edges are near when they share a face.
Let live mean open in the entire graph. Take depth to be near-edge
distance to the reference walk. List each connected missing component
in fixed order, so adjacent missing edges have identical lists.

- The definitions and counting helpers through `ports` come from
  [#7994](https://github.com/isogeny-labs/crypto/pull/7994).
  A cut trail touches the walk and ends on a globally live crossing.
  `firstLive` follows it only through missing edges to its first
  live contact. `cover` and `ports` count candidate contact slots.
- `depthCover` proves that every missing edge reached this way
  has representatives of every intervening depth in its component.
  This works even when a trail repeats edges.
- `inside` bounds the depth of the first live contact by the
  component size bound. It includes the last step to a live edge.
- `localRoute` needs a distance difference of at most one only
  for live edges inside that radius. Taking the lower and upper
  endpoint distances in the restricted graph, capped even on
  unreachable vertices, gives the bound in §22. The argument
  permits large jumps on live edges outside the retained region.

Existence of the global cut trails, the capped-distance substitution,
the geometric inclusion, probability bounds and implementation
costs are written arguments. No full formalization is claimed.
