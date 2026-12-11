# L3 · maximum over strides

Freeze before implementation or numerical checks. This is a theoretical follow-up to the L2 proof in PR #7833 at 8a72f285699d3f7522d0e5450cbada3a036fb9d3. The two proposed arguments are a geometric second-moment bound and an abstract concentrated-support obstruction.

Inherit L2 in full, including the prime order, generator distribution, base size, timing of choices, conditional start law, persistent history, charging and success requirement. Let m be the size of the public multiplier family. The primary question is whether taking the maximum of the sums of lag incidences over individual strides yields an exponent strictly above 1/4 when m is of order r^(1/6). Require a bound uniform in the curve, base and menu subject to the frozen hypotheses. Average over the L2 generator law. No claim about every individual generator is required.

Distinguish two readings of the L2 representation hypothesis.

* In the unrestricted counting model each ordered triple may denote up to a fixed constant of classes. Only sizes, membership and timing are imposed. A counterexample here must respect the per-triple limit, including shared off-base labels, but need not arise from divisor arithmetic.
* For the actual geometric model each class comes from a sum of three signed point classes with coefficients ±1 and one of a bounded number of fixed offsets independent of the input generator, target and walk. Allow arbitrary filtering and coordinate permutations. This includes the ordinary and signed complement triples. Keep the same family of adaptive policies as L2.

For the first model test the maximum against the sum and the single-stride mean. For the second, account for actual curve structure, arbitrary fixed subsets of the curve of size O(√p), repeated points and all allowed sign patterns. No independence between lags or between choices for the same generator may be assumed. A bound on an incidence estimate alone cannot assert that recovery is achievable.

Require a checkable written argument, a dependency-free independent finite checker for the maximal estimate and adversarial menus, negative controls for dropped hypotheses, and clean replay of the package. Use the L1 and L2 archives for provenance. Report theoretical and finite evidence separately and publish the scoped finding as a follow-up to the ready L2 review.
