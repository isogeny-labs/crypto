# Formal map

Use Lean 4.34.1 with Std. In this directory run

```sh
dest=$(mktemp -d)
lean -o "$dest/Window.olean" Window.lean
LEAN_PATH="$dest" leanchecker --fresh -v Window
```

At the repository root run
`tools/lean/proof-gate.sh research/pencil_window_20261212/proof/Window.lean`.
See the [record](checks.txt). Fresh replay and the audit are distinct.

* §§3–4. `Window.cutTest` takes any old graph A and new edges B on a
  common vertex type, an onto label function b to old components and
  the equivalence of old path connectivity with equal labels. It proves
  connectivity after union exactly when no component predicate stable
  on B separates the endpoints. `projectPath` and `liftPath` justify
  the contracted graph in both directions. Apply it to the actual
  components after two blocks. This includes repeated coefficients.
* §5. `Window.nearPeriods` gives the finite arithmetic bound from
  positive smaller side m, 2m ≤ p, 4d ≤ m and the stated growth inequality
  for every allowable multiplier. In the paper the integer n is the
  number of translations of defect at most d. The growth input combines
  a written sumset proof and overlap counting. The theorem handles
  defect zero as well.
* The polynomial and path construction, instantiation of these hypotheses,
  finite probability formulas, limiting and tail analysis, coefficients,
  cost model and controls are written arguments. The formal checks do
  not certify those additional steps.
