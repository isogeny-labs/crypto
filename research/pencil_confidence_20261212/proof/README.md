# Scope of the formal checks

Lean 4.34.1 with Std. In this directory run

```sh
dest=$(mktemp -d)
lean -o "$dest/Budget.olean" Budget.lean
LEAN_PATH="$dest" leanchecker --fresh -v Budget
```

From the repository root run
`tools/lean/proof-gate.sh research/pencil_confidence_20261212/proof/Budget.lean`.
See [audit and replay](checks.txt). Counts include defining equations.

* §2 and §§6–7, `Budget.avoid`. Enumerate the p constants exactly
  once in es. Forbid the union of the specified bridge lists. The
  theorem counts all words of j draws with replacement, allowing
  repetitions and blanks. Divide by p^j. Identifying disjoint lists
  and independence across blocks are written steps.
* §4, `Budget.reflectedBoundary`. Lift the periodic membership
  indicator to integers. A jump at h+1/2 has opposite constant values
  on strips of width n=2R+1. Reflection of label v is s−v. At most
  2R disagreements on the whole circle imply fewer than n on those
  disjoint strips. The formal theorem finds a jump at distance less
  than n from s−h−1/2. Its lemmas prove oscillation from the count
  and locate an adjacent change on an integer interval.
* The extraction of the parity geometry, counting of exceptional
  configurations, analytic approximations, tie laws and ledger are
  written proofs outside Lean. No machine-checked asymptotic or
  cryptographic claim is implied.
