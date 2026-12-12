# Checked algebra and limits

The pin is Lean 4.34.1 with Std. In this directory run

```sh
dest=$(mktemp -d)
lean -o "$dest/Pencil.olean" Pencil.lean
LEAN_PATH="$dest" leanchecker --fresh -v Pencil
```

At the repository root run
`tools/lean/proof-gate.sh research/quadratic_batch_20261212/proof/Pencil.lean`.
[Replay summary](checks.txt) includes the source hash. The count
includes generated declarations.

## Paper map

* §2, `Pencil.receipt` proves the two root equations equivalent to sum
  and product for distinct elements over an arbitrary field.
* `Pencil.edge` ranges over all constants of permitted pencils.
  `Pencil.reflect` realizes a reflection, using a zero-length walk for
  a fixed point. `Pencil.one` classifies all destinations for one
  coefficient including the starting label.
* `Pencil.translate` realizes every nonnegative multiple of a coefficient
  difference by iterating two reflections. `Pencil.two` proves arbitrary
  reachability with two distinct coefficients when every field element
  is a natural multiple of one. The representatives 0 through p−1
  discharge this assumption in the prime field.
* This concerns support. It does not assume the sampled prefix has
  acquired all support edges. The counts using odd characteristic,
  path shape and rank, all sampling, probability, cost and asymptotic
  claims are written arguments. The related path certificate proof in
  [#7905](https://github.com/isogeny-labs/crypto/pull/7905) is separate.
