# Sparse rank protocol for #7834

This specification precedes measurement. [The argument](README.md) concerns
the field total. This study also records sparse storage and support work.

## Inputs and cohorts

Use X>Y>Z throughout. The unit of evidence is one base pencil over one
field at one degree. No policy or replay creates another case. For each
(d,p) below the first three pairs are related presentations of one case,
including a generator-order control. Put U=X+Y+Z and

    A = X^d − X Z^(d−1) − Z^d
    G = U^d − U Z^(d−1) − 2 Z^d
    F = A − G/2.

1. Mixed input (F,G), the analytic witness.
2. Unmixed input (A,G), isolating the effect of the generator mixture.
3. Reversed input (G,F), testing row and selector dependence.

The fourth input is an independent structured control on the same (d,p).
Use (X^d+Y^d+Z^d, product of Y−iZ) for the first d distinct integers
0 ≤ i < p with 1+i^d nonzero modulo p. If fewer than d exist, log that
fact and skip this control without replacement. Otherwise the lines meet
off the smooth first form and each cuts d simple points on it.

| Cohort | Ordered (d,p) list |
| --- | --- |
| Development | (3,5), (4,17), (5,19), (7,23), (8,29) |
| Holdout | (4,23), (6,29), (7,31), (9,37), (11,41) |

For replication only, use the original symmetric grid from #7831 on
(3,7) and (6,13) in development. Report separately. No pooling across
families, primes or policies. Keep every attempted record including
preparation failures. Do not substitute other primes.

## Two distinct ways a prime can be exceptional

For A,G test squarefreeness of both univariate factors over the field by
Euclidean gcd with the derivative. Independently test whether the sole
possible common root −dc/(d−1) satisfies both polynomial equations for
c=1,2. A nonconstant gcd excludes all three related inputs for that (d,p)
from the geometric class. Retain the common root. Test line controls
independently of the gcd.

For every admitted mixed input compute q=g/f at X=1 through total degree
d−2 as in the argument. If any coefficient vanishes, **keep the case**.
Flag it as outside the all-coefficients-nonzero lower-bound construction.
Predict the first-block hit count in degree d+k by

    sum over a=0,…,k of (k−a+1) times the number of nonzero q terms
    of total degree at most a.

For every coefficient-full case this reduces to binom(k+4,4). Compare a
triangular division recurrence with the finite geometric sum in the proof.
Retain the zero positions. Do not infer a geometric singularity from a
coefficient cancellation.

## Sparse operations and work ledger

Run given, center and rebase from identical dense coefficient arrays per
presentation. Follow [#7831's setup and inverse checks](https://github.com/isogeny-labs/crypto/blob/a949b57eded9debb4668924deea1bb20a8775acb/research/pencil_rank_gap_20261211/PROTOCOL.md),
including failed selectors. Begin each policy afresh. Convert both forms
in lex order, testing each coefficient for zero. Create each multiplier
row by copying and shifting its nonzero keys without a sort.

Use sorted vectors of (column,residue) pairs and a direct pivot table by
leading column. The [specified rank loop](README.md) merges a current
row and a scaled pivot into a fresh vector. Compare the next two keys
once whenever both are present. Copy current-only entries. For every
pivot entry multiply by the current leading coefficient and subtract
from the matching value or zero. Test that result for zero and append
only nonzeros. Count unmatched new keys as insertions and canceled keys
as deletions. Charge the leading cancellation. Normalize in place. Check
that keys increase strictly, the first key matches the table index, the
leading coefficient is one, and all remaining values are nonzero. Check
each Hilbert dimension. Do not reuse ranks across degrees.

Record setup and every degree per input and policy. Report separately

- field additions/subtractions including negations, multiplications and
  inversions, and their unit-weight sum from input through output checks,
- zero and equality tests on field values, key comparisons, pivot probes,
  key shifts, vector entries written including copies, insertions and
  deletions, pivot hits and pivot entries visited by block,
- support per stored pivot, peak current support, peak live sparse entries
  including input vectors, stored pivots, the current row and merge output
  simultaneously, without counting a referenced pivot twice,
- lengths of the direct pivot table and dense setup arrays, and process
  high-water RSS when available. Distinguish logical sizes from allocation.

No conversion of comparisons or bytes to field work. Input generation,
class certification, enumeration and checker replay are validation outside
the field metric. Report their outcomes and process limits separately.
No wall-time claim.

## Falsifiers and audit

- Require the complete-intersection dimensions in all frames. Rebase
  preserves the sorted pivot set at every degree. For the mixed given
  arm require the predicted first-block hits and constant first-block
  support equal to the support of F. Each first-block hit costs twice
  this support. For mixed center require zero hits and the exact field
  total in the argument. Do not predict wins on other inputs.
- Exhaust rational projective points and member parameters. Transport
  base and singular incidence sets back through all ambient and parameter
  maps, including the mixture and reversal between related inputs. Use
  the symmetric grid to plant a missing rebase map in development. Require
  a singular-witness mismatch, and keep the witness. For a second negative
  control alter one recorded pivot visit count by one in a temporary
  copy of each cohort. Require checker rejection and preserve diagnostics.
- Use a separate Rust checker with dense unnormalized rows, independent
  input generation and pivot-event reconstruction. Reconstruct both
  field and support costs. Distinguish same-author replay from external
  review. Inspect development before opening holdout. Stop on discrepancy,
  timeout or missing records. A revised protocol after seeing holdouts
  needs fresh holdouts.
- One CPU, no paid resources, 180 seconds per process per cohort. Preserve
  source, commands, stdout, stderr, failed cases, checked tables and visual
  reports. The earlier checkpoint exceptions are spent. Satisfy the
  repository checkpoint requirement before any new research run.
