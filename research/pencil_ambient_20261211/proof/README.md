# Lean reproduction and proof boundary

Use the [toolchain pin](lean-toolchain), Lean 4.34.1 with its bundled Std.
In this directory run the following with the release binaries on PATH.

```sh
set -eu
dest=$(mktemp -d)
lean -o "$dest/Frame.olean" Frame.lean
LEAN_PATH="$dest" leanchecker --fresh -v Frame
```

Run the repository declaration audit from the repository root.

```sh
tools/lean/proof-gate.sh research/pencil_ambient_20261211/proof/Frame.lean
```

[Receipts](checks.txt) include the source hash, axiom reports, gate verdict and
fresh replay result. Five theorems passed. No trusted native proof or
nonstandard axiom was reported.

## Reading the formal statement

* Section 3 groups the components of a direction pair by axis. The written
  derivative argument supplies the four equations in `relation`.
  `kernelPlane` proves both third coordinates vanish from these equations
  and determinant nonvanishing. `witnesses` supplies two actual solutions
  with a nonzero projection on each required axis. Linearity then implies
  the span assertion in the paper.
* Section 4 normalizes the hidden coordinates relative to z. The written
  equations for the Jacobian give the premises of `recover` with n=d−1.
  The variables (x,y) represent the hidden components of w and (s,t)
  those of the second solve. N acts on pairs and needs only injectivity.
  `recover` proves both denominators nonzero and the two vectors exactly
  equal to the ordered unit directions. `nonzero` and `divide` are the
  field lemmas used to justify cancellation.

Polynomial differentiation, identification of the coordinate equations,
existence and computation of bases and solves, the geometric claims,
the distribution, pivot counts, probability and resource estimates are
written proofs. The checker does not verify the entire theorem.
