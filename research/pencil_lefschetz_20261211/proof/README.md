# Lean verification

Use [Lean 4.34.1](lean-toolchain) with bundled Std on PATH. Run here.

```sh
set -eu
dest=$(mktemp -d)
lean -o "$dest/Lefschetz.olean" Lefschetz.lean
LEAN_PATH="$dest" leanchecker --fresh -v Lefschetz
```

Run the repository gate from the root.

```sh
tools/lean/proof-gate.sh research/pencil_lefschetz_20261211/proof/Lefschetz.lean
```

[Recorded output](checks.txt) includes the source hash, audit and replay.
Five named theorems and six defining equations passed with no trusted
exceptions. Axioms reported are confined to propext, Classical.choice
and Quot.sound.

## From the paper to the statements

* §3 supplies the vertical equations multiplied by the respective
  coordinates and the equalities of the value and y derivative.
  In `onePoint`, u and w denote the two nth powers. The theorem
  proves equality of the coordinates over a field. It needs no
  power identities beyond those supplied equations.
* §11 sets b=−qY and U=XB−YA in a polynomial ring. `firstStep`
  proves the cancellation identity. `residual` and `chain` encode
  the recursion and the descending sum of shifted U terms.
  `unwind` identifies the full remainder. `lastTerm` and
  `pivotRemainder` identify the term left after peeling off all
  preceding shifts, with Lean's j equal to the paper's j minus one.
  These results hold over any commutative ring.

The passage to coordinates, jet and discriminant geometry, recovery,
leading monomials, actual pivot order, probability, counts and all
cost bounds remain written arguments. There is no formalization of
the entire kernel or of the full theorem.
