# Claim map and self-review

Read alongside the [paper](../../papers/pencil-retention/retention.pdf).
The new parts are §§9–12 and 20. For self-containment we adapt
the timing and graph arguments of [#7959](https://github.com/isogeny-labs/crypto/pull/7959).
The [protocol](PROTOCOL.md) was committed at 30fbfb58d5 before proof.

| Claim | Argument | Scope |
|---|---|---|
| Path criterion, lower bound on purchases and infeasible controls | §§2–4 use components, endpoint misses, closed pairs and a potential | One prescribed difference. Rank means spanning the entire incidence space. |
| Obstruction before sum three | §5 counts untouched translates of a short interval on extended tapes | Applies also to any subgraph whose omitted edges cannot be claimed reliably. |
| Lengths concentrate to within bounded mean absolute deviation | §§6–8 charge deficits against excess in the unconditional mean | X near F and Y near B in units of p draws. Long second blocks have probability O(1/A). |
| One unreliable submission is expensive | §9 selects the first low-confidence claim after fixing record and future | The verifier checks even terms whose coefficients cancel. |
| Most labels have many opposite gaps | §10 tests reduced fractions and disjoint lists on one deterministic prefix | The expectation for deficient labels requires no independence across labels. |
| Almost all first edges need reliable positions | §11 counts bad sums column by column, then applies §§5,8,9 | [Lean](proof/README.md) checks the deterministic inequality (6) for arbitrary selected rows. Its application and all probability estimates are written arguments. |
| Short states are rare | §12 counts correct positions over possible records before integrating over coins | The list may include edges never requested. The count allows free message boundaries. |
| Deadline, mean and matching implementations | §§13–18 bound risks and lengths, §§19–20 give precision and a complete work ledger | Both controls in §20 share the same path. No optimality result for the scan. |

## Attempts to break the argument

1. **Conditioning on the stopping rule.** Stop at the first hit of
   a designated coupon. At any finite hitting time the last draw is
   certainly that coupon. Treating it as uniform after conditioning
   gives a false answer. Sections 7 and 10 use fixed longer prefixes.
   Section 12 unions over messages and times on an unconditioned tape.
2. **Choosing gaps after seeing the stream.** Choosing a missing
   coupon whenever possible makes its omission nearly certain in a
   sparse stream. No per-selected-label coupon law is used. Count
   all deficient labels first. A single sum can witness many rows,
   but at most one per column by injectivity. The charge is divided
   by the number of columns.
3. **Correlated guesses.** Repeating the same dubious assertion
   does not make its errors independent. One selected low-confidence
   claim already risks failure. Conversely high-confidence claims
   need not all be true. Intersect the effective graph with actual
   observations and count a large correct subset by Markov's inequality.
4. **Where evidence lives.** Two distinct receipts in reverse orders
   have identical presence bits and require different indices.
   Accessible trace handles or iterative verifier queries invalidate
   the message argument. A paid final scan can complete an irrevocable
   edge list without making decisions for the sampler.
5. **Changing the task.** One direct edge at rank one suffices.
   Requiring full rank or allowing a new target after sampling changes
   the objective. Independent plans fail the stated cap already from
   isolated endpoints and closed pairs. This separates adaptivity
   from the cost of retaining evidence.
6. **Space versus work.** The switch is measured before the new sum.
   Slots and counters survive, temporary tables are cleared and rebuilt.
   Both policies still use O(p) workspace words and O(1+N) sealed
   trace words. Local costs fit only under the specified word prices
   and gδ/L→∞. Neither a smaller peak nor a speedup follows.

Independent review should concentrate on the posterior reduction
in §9, the distance indexing and exceptional intervals in §§10–11,
and the two distinct timeout cases in §§13–18. The earlier projected
span lemma in §16 belongs to #7959. The new [replay](proof/checks.txt)
covers the omissions argument alone. No empirical comparison or
cryptographic conclusion is made.
