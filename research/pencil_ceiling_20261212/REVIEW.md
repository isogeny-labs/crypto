# Claim map and self-review

[Paper](../../papers/pencil-ceiling/ceiling.pdf) · [Frozen comparison](https://github.com/isogeny-labs/crypto/blob/2b59f3ef9c068927f1f5be856bb8b7ca48aef0a8/research/pencil_ceiling_20261212/PROTOCOL.md) · [Lean scope](proof/README.md) · [Replay](proof/checks.txt)

## Claims and dependencies

| Sections | Step | Evidence boundary |
|---|---|---|
| 1–3 | One fixed pair, all-path deadline, untouched endpoints | Independent purchases, fixed products, padded words and all purchase savings. |
| 4–7 | First switch within bounded mean deviation of F | Restate the translated-component and hidden-sum argument of [#7959](https://github.com/isogeny-labs/crypto/pull/7959). Its proof allows granting the entire third matching. |
| 8 | Early switch with two specified exterior products missing | One deterministic first prefix, a count over hidden sums, bounded overlap and Chebyshev. |
| 9–10 | Third tail and hard quota lower bound | Four labels closed under all second edges. The relevant histories already touched both endpoints. Only the remaining failure allowance can pay for them. |
| 11–15 | Exact frozen evidence and one scan | Adapt [#8011](https://github.com/isogeny-labs/crypto/pull/8011) and [#8001](https://github.com/isogeny-labs/crypto/pull/8001). Reuse of written analysis gives no new benchmark. |
| 16 | Scope and falsifiers | Sparse cap, leading term, enlarged subtraction and the missing log correction. |
| 17–26 | Output lengths, local geometry, storage and minima | Restate the previous collector bounds for the same fixed target and public cap. |
| 27–28 | Hard quota, two exits and adaptive exposure | The integer quota is computed from the horizon and rounded first baseline. Unused draws are dummy levels for counting only. |
| 29–29a | Short circuit cost | Geometric span and parity give the inputs to Ceiling.classify. The formal proof treats both second exits and separates the critical profile. |
| 30–31 | Joint reliability | Sum by circuit shape. Separate the first timeout. Combine risk with reference, local and guard aborts on the same histories. |
| 32–34 | Actual unconditional work, mean third count, length and checks | Include all attempts, precision, search, output, transmission and clearing. |

## Checks against failure modes

- **Adaptation at the switch.** Counting gaps at the realized stopping time as if it were fixed can bias the estimate. The count uses a longer deterministic tape and controls the number of favorable hidden sums on it. No independence between that count and the early switch is needed.
- **Overlapping risks.** Both first endpoint hits must precede the switch on the chosen event. Any padding preserves these hits. The four-label obstruction then lies outside the entire untouched union. Subtracting η would lose the asserted leading term.
- **Collisions.** Exclude only a bounded number of second sums in §8 after fixing a valid first sum. All exceptions remain in the probability space. Coincident or internal third edges only reduce the number of products to forbid.
- **Hard limit versus mean.** No history may spend past the integer limit. The first timeout uses at most 5/16 of the horizon plus rounding on color three. The normal route has at least 3/8 available. The quota lies strictly between these for large parameters.
- **Dummy observations.** The clipped graph freezes before padding. Unused observations cannot restore connectivity. A triangle at a prescribed endpoint requires first timeout, which uses the full horizon in the extended calculation.
- **Crossing count.** The last sample can be shorter than the second. Use the smaller suffix rate for five or more nonvertical crossings. For four, the second rate is bounded below on either exit. Without a second crossing, parity and the two-axis condition force at least two first crossings.
- **Critical risk.** Do not trade away a fraction of the exponent on the (2,0,4) term. It has fixed length six and a bounded number of possible placements. The integer reserve absorbs its constant. The length penalty is used for the other profiles.
- **Expected work.** A rare first timeout is charged in full. The third continuation estimate uses simultaneous local bounds at fixed prefixes. Connected paths may end early. Truncated failures and guard stops count in risk and work.

Independent review should check the coefficient-count conditioning,
span-to-integer translation, clipped exposure sum, inherited local
search proof and combined cost estimates. Lean assumes the finite
inequalities described in its [scope](proof/README.md). It does not
check the probability or resource conclusions. The O(p) additive
term does not specify a best constant at a fixed mean allowance.
