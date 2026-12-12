# Exact obstruction in §3

Lean 4.34.1 and its Std library only. From this directory run

```sh
dest=$(mktemp -d)
lean -o "$dest/Fourth.olean" Fourth.lean
LEAN_PATH="$dest" leanchecker --fresh -v Fourth
```

From the repository root run
`tools/lean/proof-gate.sh research/pencil_fourth_20261212/proof/Fourth.lean`.
See [checks.txt](checks.txt) for the pin, axioms, gate, replay and hash.

* `Fourth.vanish` evaluates a list of signed terms against a function
  flat on the available edges. Each weight may be any integer.
* `Fourth.obstruct` uses an arbitrary involution r. The witness set A
  contains s, excludes t and r(t), is closed under old edges, and its
  image under r has no old incident edge. The indicator of A union r(A)
  separates the desired output even granting every new edge and stay.
  The certificate requires equality against every integer test function,
  equivalent to coordinate equality by testing indicators and linearity.
* `Fourth.forced` counts third choices that force a fourth purchase.
  List every coefficient once, use r(c,i)=c−i, take G to include both
  orientations of old edges and fix all other tapes. For a policy
  completing almost surely, outside a null set of tapes it completes
  for all p choices, so failure to buy a fourth implies feasibility in
  the enlarged graph. Divide the inequality by p. The witness can vary
  by coefficient. No sampling independence inside the old graph is used.

The field interpretation, passage to probability, frequency estimates,
adaptive pricing, upper constructions and word bounds are written
arguments. The gate also audits generated declarations.
