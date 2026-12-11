# Checked portion of the argument

Use Lean 4.34.1 ([pin](lean-toolchain)) with Std. From this directory run

```sh
set -eu
dest=$(mktemp -d)
lean -o "$dest/Crossed.olean" Crossed.lean
LEAN_PATH="$dest" leanchecker --fresh -v Crossed
```

Run the repository gate from the root.

```sh
tools/lean/proof-gate.sh research/pencil_crossed_20261211/proof/Crossed.lean
```

[Receipts](checks.txt) include the source hash and fresh replay verdict.
Six theorems passed the axiom audit with no trusted exceptions. Dependencies
were limited to propext, Classical.choice and Quot.sound.

* In §4, `collision` uses k=d−1 as a natural number, n and d as field
  scalars and c=dtv. From the two cleared critical values, slope and
  distinctness it proves both ratios differ from one and derives the
  degree-(d+1) collision equation. The earlier critical equations supply
  nonzero coordinates and the root-of-unity constraints in writing.
* In §6, `plane` starts from the four coefficient equations and the
  two transverse equations. It proves that both components lie in the
  hidden plane and have nonzero determinant. The determinant argument
  uses a live relation and an invertible mixture, allowing zero entries.
* In §7, `axes` starts from the two Jacobian equations after normalizing
  the third direction. Injectivity gives both coordinate pairs and the
  determinant certificate for all nonzero v, including unknown v.
  The remaining theorems justify cancellation and nonvanishing of powers.

The polynomial model, existence of the relation, derivatives, counting,
discriminant, integrality and stabilizer proofs, probability arguments,
kernel and operation estimates remain written proofs. No machine check
of the entire theorem or implementation is claimed.
