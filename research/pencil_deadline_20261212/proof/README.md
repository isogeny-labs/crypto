# Finite deadline obstruction

[Lean source](Deadline.lean) · [Gate and replay](checks.txt)

Lean 4.34.1 with its bundled Std, no external libraries. From here run

```sh
dest=$(mktemp -d)
lean -o "$dest/Deadline.olean" Deadline.lean
LEAN_PATH="$dest" leanchecker --fresh -v Deadline
```

From repository root run
`tools/lean/proof-gate.sh research/pencil_deadline_20261212/proof/Deadline.lean`.
The gate also audits generated declarations.

## Map to the deadline lower bound in §3

* `Deadline.tallyBound` adds lower bounds with an additive error over
  the ordinary children of a node.
* `Deadline.one` counts failures with at least one untouched endpoint.
  The two named branches can clear their respective flags. The
  remaining d children do not change them. This gives at least
  (d+1)^n bad leaves at depth n whenever a flag is initially set.
* `Deadline.both` uses both single-flag bounds on the named branches
  and keeps the overlap term through the ordinary branches. Starting
  with both flags set, bad leaves plus d^n number at least 2(d+1)^n.

For the application take d=p−2. Condition on private and installation
tapes, excluding endpoint loops and the direct pair among the first
three coefficients. At every draw exactly two different constants
touch the endpoints. List the others in representative order. A state
may include the entire prefix, next action and counters. After stopping,
use dummy draws with two named outcomes. Use unit terminal loss when
either flag remains, zero otherwise. Divide the count by p^n. An early
success must have touched both labels. A later success after n draws
requires using fewer than three installations under the cap and is
subtracted separately in the paper.

The field reduction, probability interpretation, short-history bound,
contour arguments, upper policies, mean estimates and billing are
written mathematics. The checker does not establish those steps.
