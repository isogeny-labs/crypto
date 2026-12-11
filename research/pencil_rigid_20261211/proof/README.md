# Finite density check

Use the [pinned Lean release](lean-toolchain) with its bundled Std library.
With that release on PATH, run here in a clean checkout.

```sh
set -eu
dest=$(mktemp -d)
lean -o "$dest/Density.olean" Density.lean
LEAN_PATH="$dest" leanchecker --fresh -v Density
```

From the repository root, also run the declaration audit.

```sh
tools/lean/proof-gate.sh research/pencil_rigid_20261211/proof/Density.lean
```

[Receipts](checks.txt) retain compiler axiom reports, gate verdicts, fresh
replay result and source hash. Eight named theorems and one generated
equation passed. The only dependencies reported were propext, Classical.choice
and Quot.sound. No trusted native decision procedure was used.

## Link to the paper

* In §7, put one list of H row totals and one of p−2 column totals per
  nonzero shear. The rows count surviving slopes for each possible hit.
  The columns count hits at each slope. Summing the same binary entries
  gives equal totals. `layerSum` bounds the row sum from below.
  `massCap` bounds the column sum from above in terms of winners, including
  ties at half. `halfSlopes` combines these without an independence premise.
* In §8, `regularHalf` checks the regular fraction. `acrossShears` and
  `quarterPresentations` apply the per-slope multiplicity and sum over
  (p−1)² lists. `density` discharges the threshold arithmetic and joins
  these results from the explicit margin hypotheses.
* `finiteCost` proves the cleared ratio inequality given the equalities for
  B and H, half the hits, their visit cost and the centered upper bound.

The identification of these lists with polynomial division, the root
bound, matrix counts and bijections, binomial sums, actual operation counts,
universal upper bound and all geometry are written arguments. Lean proves
the conditional combinatorics and arithmetic. It does not check the
implementation of an elimination algorithm or the entire theorem.
