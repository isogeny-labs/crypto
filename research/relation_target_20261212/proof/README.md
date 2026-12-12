# Scope of formal verification

Use Lean 4.34.1 (commit 5045d0056413266e57c625dcd7c365b10e377c52)
with Std. From this directory, using a new output location, run

```sh
dest=$(mktemp -d)
lean -o "$dest/Relation.olean" Relation.lean
LEAN_PATH="$dest" leanchecker --fresh -v Relation
```

From the repository root, run
`tools/lean/proof-gate.sh research/relation_target_20261212/proof/Relation.lean`.
See [audit and replay](checks.txt). The audit includes generated
equations and recursors as well as the named theorems.

## Manuscript map

* §2, `RelationCost.certificate`. For any vertex type, field and adjacency
  predicate, finite linear span of edge differences contains the desired
  difference iff there is an undirected path. Rows are functions on column
  tests. Equality of such functions agrees with vector equality on finite
  labels by testing each indicator. Take adjacency in the stored orientation.
  Span allows arbitrary scalars, zero and sums. Reversing a path negates
  its functional. The cut test is the indicator of the reachable set.
* §3, `RelationCost.balance`. Take es to list the unordered pairs once,
  t the target pair and gap(h,e) the 0/1 disconnection indicator before
  inserting e. Histories are newest first. `words` sums all words of
  the stated length, including repeats. The symmetry hypothesis holds by
  extending the endpoint pairing to a permutation of vertices and acting
  on unordered pairs. The rank step follows from the written forest
  argument. The theorem equates the exact sum of prefix ranks to the
  sum of truncated waiting times, for every length on the valid stream.
  Divide by the number of words. The manuscript extends this to failures.
* The rank count, symmetry instantiation, probability limits, finite
  recursions, tail estimates, implementation costs and transfer conditions
  remain written arguments. No machine-checked timing or probability
  statement is implied.
