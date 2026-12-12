# Formal scope of §4

Use Lean 4.34.1 with Std. From this directory run

```sh
dest=$(mktemp -d)
lean -o "$dest/Refresh.olean" Refresh.lean
LEAN_PATH="$dest" leanchecker --fresh -v Refresh
```

From the repository root run
`tools/lean/proof-gate.sh research/pencil_refresh_20261212/proof/Refresh.lean`.
See the [gate and replay record](checks.txt). The audit includes
generated declarations.

* `Refresh.oneStep` bounds lost potential on a decrement of at most
  two. Scale the harmonic potential by (p+1)! and extend it constantly
  above p. Natural subtraction agrees with the potential difference
  on reachable transitions.
* `Refresh.drift` sums that inequality over all children of any state.
  List each of the p constants exactly once. Each untouched label
  participates for at most one constant, hence the sum of decrements
  does not exceed the current count, the explicit touch hypothesis.
* `Refresh.budget` applies this at every node for every horizon and
  initial state. Its gain function counts summed path increments,
  weighting an early increment by its number of continuations.
  Divide by the scale and number of words. This bounds mean progress
  by n/p even for history-dependent decisions after fixing the private
  and installation tapes. Stopped states have self-transitions.
* Policy interpretation, variance, expected stopping, contours,
  two-color costs, price optimization and word accounting remain
  written proofs. No unrestricted runtime lower bound is formalized.
