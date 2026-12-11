# Proof map for the sparse rank draft

[Analytic paper](../../../papers/sparse-pencil-gap/gap.pdf) ·
[Lean module](HitCount.lean) · [Check output](checks.txt)

Use Lean 4.34.1 (commit 5045d0056413266e57c625dcd7c365b10e377c52).
The only import is the bundled Std library. Commands from this directory,
with the pinned toolchain on PATH, are

```sh
dest=$(mktemp -d)
lean --version
lean -o "$dest/HitCount.olean" HitCount.lean
LEAN_PATH="$dest" leanchecker --fresh -v HitCount
```

From the repository root run

```sh
tools/lean/proof-gate.sh research/pencil_sparse_gap_20261211/proof/HitCount.lean
```

All five declarations use only propext, Classical.choice and Quot.sound.
The core checker accepts these standard foundations. There is no trusted
native evaluation.

| Paper | Lean declaration in PencilGap | Scope |
| --- | --- | --- |
| §8, triangle of terms | triangleCount | For any natural n, the sum of j+1 for 0 ≤ j ≤ n is (n+1)(n+2)/2. |
| §8, one free multiplier exponent | triplesCount | One inclusive sum of triangle counts, with factor 6 cleared. |
| §8, two free exponents | hitsCount | The second inclusive sum gives the fourth-order binomial count in a degree. |
| §8, sum over degrees | throughCount | The third inclusive sum gives the fifth-order binomial count. Set n=d−2. |
| §8, work after first pivots | workLower | For any support at least triangle n and arbitrary nonnegative remaining work, bound 2 × support × through n plus the remaining work from below. The statement clears the denominator 120. |

The recurrence sums over the two free exponents because fixing b,c
leaves total degree k−b−c for the triangular support. This identification
with actual pivot events is on paper. Lean has no definitions of the
Macaulay rows, the truncated quotient or the algorithm's execution trace
in this module. Sections 1–7, the transport of the geometry, survival of
coefficients at the selected primes, the bridge from support to the
recurrence and the final asymptotic ratio have no formal proof here.
The full theorem remains open for formalization.
