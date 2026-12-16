# Claim map and adversarial review

[Paper](../../papers/pencil-visibility/visibility.pdf) · [Protocol at freeze](https://github.com/isogeny-labs/crypto/blob/a99c46189d0449b44d6ec430c51c9df03b5a9ff0/research/pencil_visibility_20261212/PROTOCOL.md) · [Formal scope](proof/README.md) · [Replay](proof/checks.txt)

## Claim map

| Sections | Step | Evidence and boundary |
|---|---|---|
| 1–3 | Single fixed target and common prices | Exact verification of every admissible alternative on the frozen record. One actual proposal. The history may abort. |
| 4 | Positive probability of a faithful patch | Condition on a nonzero first difference. Choose the slope and target location by events on the pre-drawn triple. The remaining uniform translation excludes all opposite-side collisions. |
| 5–6 | Directed obstruction | The primal cut gives the flux identity by face cancellation. Lean derives a simple dual crossing, displacement, charge and start localization from flux, unit arcs and aspect bounds. The coupon count is written. |
| 7 | Many rows visible at once | Two monotone crossings retain a specified first-color departure. Bound expected missing marks and apply Markov. Transfer to actual successes by subtraction. |
| 8 | Information in occupied blocks | Canonical proposals per visible row fix position constraints. Count extended tapes over all small records. This saves a logarithmic factor only for sufficiently narrow blocks. |
| 9–10 | Information in bare acceptance | Combine prefix-state counting with the conditional crossing for one missing coupon at a time. Apply the second moment bound to the total number missed. |
| 11–15 | Achievable storage | Adapt the first-hit recorder and guard of [#8001](https://github.com/isogeny-labs/crypto/pull/8001) and the scan in [#8005](https://github.com/isogeny-labs/crypto/pull/8005). Check order, signs, simplicity, endpoints and the requested rows. |
| 16 | Exposure sensitivity | A written extension covers 40p and a vanishing exceptional mass. A lifted path with repeated original labels and the two-color geometry show where the method can fail. |
| 17–24 | Reachability and length | Restate the earlier affine, circuit and local search bounds. These arguments are reused, with no independent replication claimed. |
| 25–34 | Reliability and full price | Specialize the earlier collector to the successful exposure rule. Include guard failure, rounding, truncation, unconditional means, bit peaks and submission. |

## Points checked

- **Quantifiers.** The archive determines answers to alternatives. Counting those answers grants no second scan or sampler feedback. Correctness limited to the actual chosen submission would invalidate both arguments.
- **Projection.** A repeated original label can hide an entire detour. The good square excludes short periods and aliases across sides. The two rectangles meet at their common corner. Departure from that corner forces the mark.
- **Directed dependence.** South and east dual steps need no missing coupon. Charge only outgoing blocked steps. A single missing site can explain two of them. Vertex simplicity excludes reusing a crossed edge. The joint bound uses exact avoidance on independent tapes and needs no independent-bond assumption.
- **Stopping and erasure.** Presample extensions. For blocks, sum the probability bound for a fixed record over short encodings. For decisions, partition by current combined state before observing any continuation. Conditioning on eventual success or eventual peak could bias the remaining tape.
- **One disagreement at a time.** Each ambiguous mark may use a different paired past. Exclude only that mark on the future first tape, keep its known hit from the past and discard other past hits in the crossing estimate. Simultaneously forbidding a large set could destroy the estimate. A single exposed disagreement precludes success of the common state.
- **Endpoints of the price range.** At width p the assignment count alone proves nothing. The decision argument remains linear. At width one, occupied blocks give exact positions. Intermediate widths use uniform bounds. Abort permits clearing and cannot undo earlier peaks.
- **Construction.** At fixed parameters in the asymptotic regime the first two minima and timeout allocations eventually exceed 100p. The first third-color check uses 101p. The guard can only abort. Include both copies at freeze and charge the largest admissible proposal. The sampler and recorder each see the receipt once.

## What still needs review

Check the flux construction, the conditional probability bridge and
the composition with the inherited circuit and cost estimates independently.
The new Lean proof checks the finite obstruction given its stated inputs.
It does not certify the full paper. The lower event has probability bounded
away from zero. No high-probability result or unrestricted lower bound
is claimed. The constant 40 in §16 is an additional analytic consequence,
not the frozen comparison. See [leads](LEADS.md).
