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

The sixteen declarations use only propext, Classical.choice and Quot.sound.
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

## Section 9 and the uniform bound

The four inclusive sums in `layers` count the multiplicities of deleted
terms. One accumulates all layer degrees through the allowed exponent a,
two sum over b and r, and the last accumulates the degrees through d−2.

| Lean declaration in PencilGap | Scope |
| --- | --- |
| wTriangleCount, wTriplesCount, wHitsCount, momentCount | Evaluate successive inclusive sums starting with the weight m(m+1) of a degree-m layer. |
| momentRatio | Three times the weighted sum equals n times the full hit count for every natural n. |
| partialMono, lossBound | Pointwise bounds on the number of bad mixtures per layer give a total loss bounded by the weighted sum. |
| someMixture | For more than n mixtures, if at most m mixtures lose layer m and the full count splits into retained and lost events, some mixture retains at least two thirds. |

The finite-field proof that the coefficient of the degree-m layer has
at most m−1 roots among allowed mixtures is in the paper. So are the
bijection from actual pivot events to compositions and the partition
of hits by layer. The formal averaging lemma is conditional on these
inputs. The frozen cohorts do not test this extension.

## Section 10 and the support ledger

- `entryBalance` counts one indexed key using residues, with zero for
  absence. The two possible contributions are an emitted entry and a
  cancellation. Together they account for pivot visits and current-only
  copies.
- `mergeBalance` sums this identity over an arbitrary list of pairs of
  current and pivot values for a common modulus and multiplier.
- `peakComparison` gives the ratio inequality after clearing the factor
  eight, conditional on the first-block lower bound and centered occupancy
  in the uniform construction.

These declarations do not formalize the Rust loop or allocator. The
identification of the dense index model with the two-way merge, telescoping
across rows, structural storage bounds and asymptotics remain on paper.
