# Counting witnesses after arbitrary selection

Use Lean 4.34.1 and Std from this directory.

```sh
dest=$(mktemp -d)
lean -o "$dest/Omissions.olean" Omissions.lean
LEAN_PATH="$dest" leanchecker --fresh -v Omissions
```

From root run
`tools/lean/proof-gate.sh research/pencil_retention_20261212/proof/Omissions.lean`.
The [record](checks.txt) gives the audit, version, axiom check,
digest and fresh replay status.

## Interface to §11

Fix the entire first history, including any extended prefix used
by the proof. Use the list vs of distinct omitted labels with
at least d marks, is for distances 1 through r, and bad for a
list of the witnessed second sums, once each. The Boolean hit
represents a marked distance. For each positive distance i,
the function f i sends v to a+(v−s)/i. It is injective on all
labels because 1≤i≤r<p.

`many` bounds the count from below by row degrees. `peel`
separates one column. `distinct` proves that the marked rows of
a fixed column map to distinct witnesses. `forced` combines
these facts and the inclusion into bad to prove

    vs.length * d ≤ is.length * bad.length.

There is no independence assumption on vs. This selection property
matters because the algorithm already saw the first tape. The
field injection, coupon statistics, posterior reduction, counting
of messages, graph estimates and costs are written steps.
