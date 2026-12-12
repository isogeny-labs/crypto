# Single-target relation accounting, fixed before the proof

[Tracking PR #7905](https://github.com/isogeny-labs/crypto/pull/7905) follows [#7865](https://github.com/isogeny-labs/crypto/pull/7865).

## Boundary

Fix n ≥ 2 labels, a finite field and distinct s,t before the first draw.
Each independent candidate fails with probability 1−q, 0 < q ≤ 1.
Otherwise it returns a uniform unordered pair with replacement and
the canonical signed incidence row on those endpoints. Input is a
sequential stream with public random-access receipts for seen draws.
Return a checked combination of seen rows giving e_s−e_t. Only the
fixed pair matters. Neither secrets nor cryptographic inputs occur.

Define T as the earliest feasible certificate and F as first rank n−1.
Keep every failure, duplicate and dependent row in the bill. For exact
laws use finite-horizon probabilities and means. Compare fixed success
p in (0,1), including the median, and 1−n^(−a) for each fixed a>0 as
n grows. Test q fixed and track whether scaling remains valid for q
depending on n. No endpoint, component or successful-instance filtering.

## Comparisons and accounting

* Direct baseline at a deterministic budget m takes the prefix, checks
  the records, builds an adjacency list, searches from s, and verifies
  a signed path or reports failure. Compare with requiring full rank
  before returning the same output. Allow adaptive stopping separately.
* In a word model count accesses, arithmetic, checks, failed draws,
  comparisons, writes, search, certificate construction, independent
  verification, storage and setup. One word holds a label, field element
  or receipt address. Attempt generation is a priced external service.
  Analyze a per-candidate charge, a per-valid-row charge, up-front
  conversions and final checks separately. Charge the entire setup to
  this one target. Compare hard caps and expected bills explicitly.
* Pair representations on identical prefixes, including the transformed
  target. Charge finding and checking the map and undoing its effects.
  Compare fresh independent streams by their laws, never paired wins.
  Include a repeated-fixture control with correct one-draw marginals.

## Predictions and falsifiers

Expect order n/q attempts for a typical target and n log(n)/q for full
rank. Seek sharp constants, finite laws and tail comparisons. A different
scale or success probability under the same input law refutes that
prediction. Test whether expected rank gains recover the target tail.
Equal prefix rank alone might fail to determine membership. A verified
change in membership under an invertible simultaneous change defeats
the representation control. Compare per-row costs against fully priced
direct access at matched success. Losing the gain when a stage is
bypassed or setup is included defeats a claimed end-to-end advantage.
Treat the d³, d⁴ and d⁷ kernel costs in #7865 only as conditional prices.
Define the missing transfer obligations.

## Evidence and resources

Analytic derivations, counterexamples, Lean proof checking and paper
builds only. No sampling, experiments, external spending, new performance
claims or checkpoint exceptions. Store proof and review here and paper
under `papers/relation-target`. Independent review is separate.

## Sources checked (KB)

KB unavailable. No MCP status tool was exposed and `scripts/research-kb
status` reported no executable. Consulted the 2026-11-22 lead atlas,
the #7865 lead register and PR descriptions for #7830 (sparse synthetic
benchmarks) and #7794 (multigraph control). None supplies independent
observations here. The [Frieze–Karoński text](https://www.math.cmu.edu/~af1p/BOOK.pdf)
dated 2026-08-07, Theorems 2.14 and 4.1 and equations (2.10), (2.17),
gives the ordinary random-graph reference laws and tree bounds.
Here attempts can fail and pairs repeat, so a simple-graph edge count
cannot be substituted for attempts without proof. No novelty claim.
