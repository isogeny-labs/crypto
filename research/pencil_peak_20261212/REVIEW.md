# Claim map and self-review

[Paper](../../papers/pencil-peak/stream.pdf) · [Protocol](PROTOCOL.md)
frozen at 3f965d6165 before proof.

The comparison follows [#7966](https://github.com/isogeny-labs/crypto/pull/7966).
Sections 2–8 inherit the ordinary timing estimates, §§17–23 adapt the
policy and geometry to delayed collection, and §28 uses a variant
of the earlier sparse packing. The new peak argument needs neither
a random external query nor a requirement to answer every membership test.

| Sections | Claim and mechanism | Scope |
|---|---|---|
| 1–4 | Component criterion, early success, cap and two infeasible controls | Written. Rank first spans the entire incidence space. |
| 5–8 | Untouched translates, two-sided gaps and bounded excess | Written. P_F is O(1+D) with a factor independent of fixed D. |
| 9 | Conditional prefix reliability forces high confidence on one transition | [Blocks.first, miss_bound and localize](proof/Blocks.lean) for arbitrary finite transition counts. [Interface and audit](proof/README.md). |
| 10 | Small input/output state pairs rarely certify many distinct hits | Written. Union over pairs on prepared tapes. |
| 11–12 | The independent suffix still leaves two-sided gaps across many future sums | Written. Remove all locally reliable early edges before the gap test. Charge inaccurate claims against the failure limit. |
| 13–14 | Tail inequality (6), truncated inverse moment, expected and worst-case lower bounds, strict control | Written. First hold k fixed, then take the large-field limit. |
| 15–17 | Startup assignment, endpoint exceptions, walk lengths and timeouts | Written. Two allocations of the allowance. |
| 18–22 | Lift, decision tree, projected span, reliability and mean | Written. Earlier exposure and span results linked in §§19–20. The new exposure subtracts d from each color length. |
| 23–25 | Precision, paid word operations, staggered collection and rank access | Written. Includes overflow and old and new representations simultaneously. |
| 26–27 | Contract intact chunks, charge damaged ones, traverse ports, lift and stream signed path | Written. Buffer and verifier costs separate. |
| 28–29 | Joint small-switch implementation, quantile example and one family ruling out a fixed linear floor with high probability | Written. Uniformity through d≤√A is used only in the slowly truncated mixture. |

## Attempts to break the argument

1. **Selection after observing the stream.** A stopped hit is
   certain, whereas a coupon after p predetermined draws can
   still be missing. The state transcript fixes every transition.
   It allows independent words inside cells, not uniform words
   over the original alphabet after conditioning. Section 10
   returns to unconditional words before counting short state pairs.
2. **Leaking information.** A readable trace, an uncounted
   data-dependent coin offset or feedback from the checker
   would break the replay of a cell from its entry state alone.
   An early departure before the cuts is included separately.
   Conditioning on the eventual peak could bias the suffix.
   G_k depends only on the prefix, so §11 avoids that selection.
3. **Forgetting is reversible by chance.** A coupon absent from
   the credible prefix can arrive later. The test grants the
   full independent suffix up to a deterministic later time.
   It charges a risky claim only if evidence from the prefix is
   actually needed. Correlated guesses need only one selected
   claim. The factor 100^k is harmless for fixed k only.
4. **Apparent startup savings.** Discarding endpoint receipts
   for d epochs in all colors increases the dominant untouched
   term by a factor about exp(3d). Retaining those products on
   every draw is essential. All other boundaries lose at most
   the stated startup exposure per crossed edge. In §21 the
   normal exponent 27/20 exceeds 4/3 even after an o(L) loss.
   On a first timeout the special rhombus independent of the
   first tape is charged jointly with that timeout.
5. **Hidden words.** One pointer per piece or a label per
   search frame can violate the bit bound. The frozen directory
   uses one word per order-log-p flags and one shared lookup
   table. Parent and cursor are local ports. A damaged chunk
   stays split even if all but one edge remain. A contracted
   chunk must have every internal edge. The terminal walk uses
   those edges and the stored parent ports. An explicit buffered
   list can add up to O(p log p) bits for this implementation.
6. **Overflow and cost.** Each age test uses the deterministic
   activated group and a fixed tape segment. The old and new
   arrays fit at once before swapping. Damage is bounded using
   all missing constants on fixed suffixes. These probabilities
   are unconditional and fit the remaining error allowance.
   Work includes startup, checks, clearing, trace movement,
   verification and failures. No full local Rust suite, S3
   validation or measurements are prerequisites of this argument.
7. **Confidence.** A policy that chooses a very small peak
   occasionally can pay with more startup work on those paths.
   The mixture has bounded mean and stays within the common cap.
   A universal fixed positive linear threshold with probability
   tending to one would incorrectly rule it out.

Review priorities are the posterior reduction in §§9–12, the
timing margins after startup in §§19–22 and the packed traversal
in §§24–27. The finite transcript check alone does not formalize
those connections or the asymptotic result.
