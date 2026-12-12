# Charging distance layers to missing edges

Pinned Lean 4.34.1 with bundled Std. At the repository root run

```sh
tools/lean/proof-gate.sh research/pencil_length_20261212/proof/Layers.lean
```

For a fresh replay in this directory run

```sh
dest=$(mktemp -d)
lean -o "$dest/Layers.olean" Layers.lean
LEAN_PATH="$dest" leanchecker --fresh -v Layers
```

[Checked source](Layers.lean) · [Gate, digest and replay](checks.txt)

## Map to §9

Use primal edges as E and list for each edge the other edges incident
to either of its two faces. This gives at most ten neighbors. The
root list is a fixed complete path. A live edge is open.

- `Touch` allows travel from the root by advancing only from missing
  edges. The bad list contains all missing edges so reached.
- `Trail` represents a walk in the dual cut from a reference edge
  to a live edge. `firstLive` stops at the first live contact, so no
  later edges of the trail need be charged.
- `cover` puts the contact on the reference path or among neighbors
  of the bad list. `ports` counts slots even with repetitions.
- `detour` takes one cut trail per integer layer below the observed
  distance. Give each edge its smaller and larger endpoint distance,
  capping vertex distances at the target distance. Only live edges
  obey the one-step inequality. A live contact's smaller value
  identifies its layer. Inclusion of the whole interval of layer
  numbers in the list of contact values bounds distance by reference
  length plus ten times the bad count.

The existence of trails uses parity and short contractible circuits
on the finite quotient. This geometric input, field calculations,
probability and computational prices are written arguments.
