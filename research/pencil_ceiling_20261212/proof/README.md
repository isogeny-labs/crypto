# The integer exposure bound

[Ceiling.lean](Ceiling.lean) · [Gate, axioms, replay and digest](checks.txt)

Use Lean 4.34.1 with bundled Std. From the repository root run

```sh
tools/lean/proof-gate.sh research/pencil_ceiling_20261212/proof/Ceiling.lean
```

From this directory reproduce the independent replay with

```sh
dest=$(mktemp -d)
lean -o "$dest/Ceiling.olean" Ceiling.lean
LEAN_PATH="$dest" leanchecker --fresh -v Ceiling
```

## Interface to §§27–30

Ceiling.classify covers both second exits on normal first histories.
All variables are natural numbers.

| Lean | Written quantity |
|---|---|
| n | total receipt horizon before clipping |
| i, j, l | numbers of first, second and third crossings |
| x, y, z | actual suffix draw counts at the extended clipped horizon, after removing p startup draws per color |
| f, m, u | pf, pm and pκ in the paper |
| bill | p times the weighted suffix exposure |

Exit means either a second cutoff with at least 37n/100 suffix draws
or a positive-span inequality with k certified second steps, 2k at
most the nonvertical count and k times the second suffix at least n.
The span, parity and two-axis conditions are supplied by the geometry.
The quota hypothesis holds by upward rounding.

- four and many bound second exposure using the two possible exits.
- nonvertical handles five or more nonvertical crossings by comparing
  suffix lengths. mixed prices the four-crossing case with a second edge.
- pay saves an amount proportional to circuit length for summation.
- classify gives the critical bound for the (2,0,4) profile or a
  stronger length-dependent bound for every remaining profile.

The path geometry, policy-to-hypothesis bridge, probability estimates,
lower bound and full resource accounting are written arguments. No
result about the entire collector is asserted by the Lean file.
