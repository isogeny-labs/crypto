# Two sequential exceptional lists

Use Lean 4.34.1 with bundled Std. Run the repository check at the root.

```sh
tools/lean/proof-gate.sh research/pencil_floor_20261212/proof/Reflection.lean
```

Replay from this directory.

```sh
dest=$(mktemp -d)
lean -o "$dest/Reflection.olean" Reflection.lean
LEAN_PATH="$dest" leanchecker --fresh -v Reflection
```

[Receipt](checks.txt) · [Source](Reflection.lean)

## What the proof checks

Use field addition for `plus` and the three reflections for a,b,c.
The symbols j,k denote the second and third sums. The predicates
p,q allow a first or second edge at the argument vertex. The list
w covers the first support and t. The list z covers the second support.
They may overcount and may have repetitions.

- `avoids` turns absence from a list of sums into disjointness of
  the reflected set. `stable` proves closure under an involution.
- `obstruction` starts from a walk using any allowed old moves and
  all final moves. Unless the first reflection takes s to t, one
  of two exceptional lists must contain its corresponding sum.
  This includes every walk length and arbitrary restrictions on
  the old moves. It follows by induction on reachability in an
  explicit set of at most eight labels.
- `volume` and `prices` give list lengths 2|w| and 4(|w|+|z|).
  The first list does not involve z or the second reflection.
  Thus z can depend on the second sum in the application.

Field identities, row span, the choice of measurable lists, probability
bounds, implementation and the rest of the paper are written arguments.
