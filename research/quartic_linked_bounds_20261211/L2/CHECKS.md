# Finite checks for L2

The [model](MODEL.md) and its SHA-256 digest predate the new checks. The [proof](NOTE.md) supplies the general result. The examples below are abstract finite incidence systems. They make no claim about the frequency of particular curve geometries.

Run in this directory with Rust 1.100.0 or a compatible compiler. No external crates or solver are used.

```sh
sha256sum -c FROZEN.sha256
rustc --edition=2021 -D warnings -O check.rs -o /tmp/l2-check
/tmp/l2-check > /tmp/l2-observed.txt
diff -u finite.txt /tmp/l2-observed.txt
```

## Enumeration of walk positions

For each cyclic group of order 5, 7, 11 and 13 the checker enumerates every subset S and every horizon from two through floor(r/2). For each start, nonzero generator and multiplier in {1, 2, 3, −1}, it counts the actual hit pairs by taking the binomial coefficient of the number of hits. It tests the offset envelope against these counts. It also sums the envelope over generators and checks the exact identity with the offset count times |S|(|S|−1). All 49,440 subset and horizon combinations passed.

## Adaptive histories

For r equal to 29 and 43, the checker computes an exact optimal success probability over a small adversarial decision process. There are four off-base labels a, b, c, d. Positions 0, 2, 7, 11, 16 admit supports {a}, {a,b}, {c}, {c,d}, {d} respectively. The other entries of each triple are base labels. Other positions miss. Every exposed label is treated as root-connected. A trial tests linkage before exposing its support.

At each history the decision maker can spend a unit to expose a chosen label or select a multiplier and a walk length through the remaining budget. A new start is drawn only after that choice. Conditional on the choice, the worst allowed start law assigns mass 1/(r−1) to every start except a least valuable one. This follows by filling the largest rewards to their probability caps first. The walk runs through its planned prefix or to the first link. The state records remaining work and the entire exposed set. Earlier events cannot increase the set of available actions or change the reward at that state, so backward induction also covers history-dependent choices. Arbitrary random mixtures cannot exceed the maximum. All computations use integer numerators with denominator (r−1) to the power of remaining work.

The DP is computed directly from walk outcomes. A separate calculation checks its value against the conditional and averaged bounds. For the direct term it uses the maximum number of supported positions on any set of at most 2(W−1) labels, valid for this process before the last paid trial. It counts the incidence sets and signed offset union independently of the DP. It also compares with two restricted controls, one that disallows line queries and another that additionally erases exposure between walks.

| Quantity | Observed |
| --- | ---: |
| Scenarios over two primes, three budgets, three menus | 18 |
| Scenario and nonzero generator pairs | 630 |
| Conditional upper bounds strictly below one | 614 |
| Strict gains from keeping history with queries disabled | 490 |
| Strict gains from adding charged queries to retained history | 584 |
| Conditional or average bound violations | 0 |

All 18 average upper bounds were below one. The [exact fractions](finite.txt) use each scenario's own denominator. This is a targeted test of the argument including cases where adaptivity changes the outcome.

## Negative controls

- With r = 11 and a singleton direct hit at zero, choosing the stride after seeing a nonzero start can force a hit in two positions for all ten possible starts. The preselected-stride direct bound is 2/10.
- If a singleton menu depends on the generator, taking its inverse makes the lag-one displacement equal to one for every generator. With the set {0,1}, the correlation sum becomes ten against the fixed-menu prediction of two.
- Consecutive one-step walks can link via a carried label with no lag pair inside either walk. Freezing the dictionary before the entire process would omit that history. The theorem refreshes the dictionary before every start.
- The checker tests overlapping offsets modulo 11 and disjoint offsets modulo 101. Equal offsets are identified up to sign.

These tests do not constitute a Lean formalization. The finite identities, the conditional probability argument, the degree-three exceptional mass estimate and the asymptotic implications have written proofs. The current environment has no Lean or Lake executables. A machine-checked proof still needs a formal history filtration, stopping-budget lemma, finite group incidence identity and the geometric sampling bound.
