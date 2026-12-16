# A state shared by several prefixes

Lean 4.34.1 and bundled Std. No other dependencies.
From the repository root run

```sh
tools/lean/proof-gate.sh research/pencil_erasure_20261212/proof/Erasure.lean
```

From this directory repeat the replay with

```sh
dest=$(mktemp -d)
lean -o "$dest/Erasure.olean" Erasure.lean
LEAN_PATH="$dest" leanchecker --fresh -v Erasure
```

[Source](Erasure.lean) · [Gate, axiom reports and replay](checks.txt)

## Interpretation for §§7 and 9

- In `Rule`, E is an unordered pair of distinct labels. T carries a
  row identity and coefficient. V is the vector space of label sums.
  Step adds the signed row. Start at zero and target the prescribed
  difference. Use coefficients +1 and −1 for pos and neg, so applying
  them in succession leaves the accumulator unchanged. The proof
  abstracts precisely these identities and does not need field axioms.
- `extension` proves the exact validity criterion after appending the
  two terms. `test` derives membership equivalence from an accepted
  list within the sampler cap and an exact decision predicate up to
  the cap plus two. It quantifies over possible lists on the same
  archive. No such tests are executed by the collector.
- H ranges over histories in one state at the cut. F ranges over
  common futures. `Productive` requires an accepted short list and a
  single predicate correct for every history given that future.
  An erased future has no obligation. `agreement` equates final row
  presence and `resolve` puts any disagreement in the suffix.
- `splitCount` partitions a list by a Boolean test. Given 2m or more
  distinct keys in one prefix, `denseCell` derives a fixed list of
  at least m distinct keys either in all prefixes or in every productive
  suffix. The latter list is independent of the chosen future.

The state interpretation, productive suffix bridge, probability,
witness outputs and resource bounds are written arguments. This is
a finite structural proof, not a formalization of the asymptotic result.
