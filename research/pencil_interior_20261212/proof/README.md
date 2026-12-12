# A span bound protecting both second-block exits

Use Lean 4.34.1 and Std from this folder.

```sh
dest=$(mktemp -d)
lean -o "$dest/Span.olean" Span.lean
LEAN_PATH="$dest" leanchecker --fresh -v Span
```

From root run
`tools/lean/proof-gate.sh research/pencil_interior_20261212/proof/Span.lean`.
The [receipt](checks.txt) records version, audit, axiom check, digest
and replay.

## Map to §12

Double horizontal coordinates relative to the enclosed black endpoint.
The two arcs between extremal face centers are lists of vertical,
left and right dual steps. Their horizontal changes are 0, −3 and
3 respectively. The nonvertical count is the number of crossings
against the last two colors combined. The arcs form a `Box` with
extrema congruent to −2 modulo 3.

* `movement` and `twice` count the required travel out and back.
* `firstHit` uses the face grid and strict containment of 0 and 2.
  Width at least six forces at least four nonvertical steps.
* `eitherWalk` uses containment of the endpoint and the end of
  one of two possible alternating walks of length k in color b.
* `exposure` combines the two stopping conditions including rounding.
* `boundary` gives 3n ≤ 2(ix+jy+rz)+8 in integer draw units.
  Divide x,y,z,n by p to recover the notation of the paper.

The formal result assumes the projected extrema, arc displacements,
contained coordinates and the stated inequalities on draw counts.
The construction of the projection, disk separation, probability
estimates, switching rules and work accounting are written arguments.
