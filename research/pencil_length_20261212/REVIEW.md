# Claim map and self-review

[Paper](../../papers/pencil-length/length.pdf) · [Protocol](PROTOCOL.md) · [Formal proof boundary](proof/README.md)

## Evidence by claim

| Sections | Claim and dependency | Evidence |
|---|---|---|
| 1–4 | Arbitrary net support connects the prescribed pair. Deadline leaves at most three purchases. Independent schedules and full rank first fail the controls | Written, with timing and controls adapted from #7986 |
| 5–6 | Affine coordinates of both parity classes, second moment on a square, short primitive periods blocking both destinations | Written |
| 7 | On each fixed good triple the padded untouched risk has the same value. Only the residual failure can erase the long-distance tail outside that event | Written |
| 8 | Two-copy graph and quotient geometry, parity, short circuits and local duplicate exclusions | Written, adapted from #7986 |
| 9 | Each distance layer has a trail from the reference path to a live crossing. Bound the number of layers by the reference length plus ten times the attached missing count | Trail existence is written. Lean checks the first contact, cover, slot count and resulting distance bound |
| 10 | Count connected edge sets on deterministic prefixes. Extend the detour guarantee to every later connected check | Written |
| 11–14 | Adaptive allocation, exposure and disconnection at the extended horizon | Written, repriced from #7986 with full retention and a different horizon |
| 15–18 | Length abort, matching orders, extra mean work, precision, two searches, output and verification | Written |
| 19–20 | Raw moments, counterexamples and interpretation | Written consequences. The last figure is schematic |

[Lean receipt](proof/checks.txt) records the gate, axiom check, source
digest and fresh replay. It covers Layers.lean. Earlier formalizations
linked in the paper are background. The full theorem requires
independent mathematical review.

## Checks against misleading transfers

- A short path is forced by the support of any successful combination
  via a component indicator. The same need not hold for a failed
  submission. Equation (3) charges failures separately before taking
  a tail. Cancelling terms only increase submitted length.
- The target on the other side of the lift cannot be omitted. When
  a=s+t a direct edge can coexist with a distant even destination.
  Section 6 blocks both with a single small-denominator test.
- Charging all η against rare slopes would yield only √(p/η).
  Conditioning on favorable sums after a decision to continue could
  bias the geometry. Use the full presampled triple, even on early
  exits, and subtract only the residual outside the padded event.
- Odd intersection with a circuit on a torus need not separate two
  vertices. The argument rules out long all-closed circuits before
  using a short disk. A single closed edge can cross many distance
  layers. Only a live edge has a unique lower layer value.
- Each coupon can open two lifted edges. Charging independent misses
  for both would double the exponent. Section 10 uses a factor of
  one half. It fixes the route by the sums alone and tests three
  extended deterministic prefixes before selecting an actual check.
- A connection at the horizon need not survive an earlier length
  veto as a success. Section 15 couples to a policy without that veto
  and charges the extra event. Section 14's disconnection estimate
  alone would miss it. The length threshold is computed with integer
  comparisons, leaving constant fractions of the slack for veto and work.
- A depth-first tree can use an entire long segment despite an
  available direct edge. The implementation checks the lift and
  then uses a shortest observed path on labels. No reference path,
  ideal geometry or hidden trace is supplied to the sampler.
- Setup, repeated checks, failed purchases, reconstruction, buffer,
  trace writes, verification and precision are charged. Explicit
  receipt positions change storage, while the number of terms is
  unchanged. This is a different resource question from #7986.

## Review priorities

Check the sequential padding law, the passage from cut circuits to
trails, the connected-set count under two-copy dependence, and the
short-circuit exposure on the first timeout. The coefficient of the
tail, the transition near the optimal cap and simultaneous compact
storage are open.
