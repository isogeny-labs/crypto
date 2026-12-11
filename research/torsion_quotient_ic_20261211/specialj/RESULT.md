# Special-j prime-field decomposition: result

Date: 2026-12-11. Lead: `LEAD-ICP-xline-symmetry-special-j`.

## Verdict

**No measured special-j point-decomposition speedup.** The frozen falsifier was not triggered. At every matched size, j0, j1728, generic, and the exact-support random controls have identical complete F4 degree sequences and matrix dimensions, not merely identical maxima. The 18 satisfiable planted-relation cells give the same null result. The automorphism fold is exactly the predicted constant column reduction (6 at j0 and 4 at j1728 when negation is included), but it gives no additional degree or work advantage at matched folded unknown count.

All **78/78** reported cells exited successfully: 0 timeouts, 0 errors, 0 memory-limit events. The largest external harness time was **0.120648 s**, and the largest reported RSS was **6,772 KiB**. These sub-second timings are scheduling-noise dominated; no wall-time advantage is claimed.

This is a toy-scale measurement, not an asymptotic proof for large fields or every target.

## Setup and validation

The initially proposed primes were changed before any solver result was read because p=1009 had no j1728 curve passing the large-prime-subgroup gate. The deterministic first feasible primes were 1021, 10093, and 100129; see `PLAN.md` and `prime_search.txt`.

| size | p | arm | A | B | #E | large prime ell | h |
|---|---:|---|---:|---:|---:|---:|---:|
| S1 | 1021 | j0 | 0 | 10 | 1069 | 1069 | 1 |
| S1 | 1021 | j1728 | 2 | 0 | 1082 | 541 | 2 |
| S1 | 1021 | generic | 1 | 6 | 991 | 991 | 1 |
| S2 | 10093 | j0 | 0 | 15 | 10267 | 10267 | 1 |
| S2 | 10093 | j1728 | 5 | 0 | 10018 | 5009 | 2 |
| S2 | 10093 | generic | 1 | 38 | 10069 | 10069 | 1 |
| S3 | 100129 | j0 | 0 | 3 | 99597 | 33199 | 3 |
| S3 | 100129 | j1728 | 3 | 0 | 100676 | 25169 | 4 |
| S3 | 100129 | generic | 1 | 13 | 100069 | 100069 | 1 |

For every curve, 64 deterministic random group-law relation tuples satisfied S3 and 64 satisfied S4, with zero mismatches. The Rust closed-form resultant equals sympy's resultant exactly. S4 has degree 4 in each x-variable and total degree 12; it is primitive as a polynomial in x4 with integer content 1, and a generic numeric univariate slice has nonzero discriminant and gcd 1 with its derivative (`sympy_check.txt`, `sympy_primitive_check.txt`). Thus no repeated resultant factor or nonunit content was carried into the systems. Every planted target is in the correct order-ell subgroup and its planted x-tuple evaluates the specialized Semaev polynomial to zero (`planted_targets.txt`). Each generating automorphism was checked as a homomorphism on 16 pairs at every prime (`automorphism_checks.txt`).

### Coefficient-vanishing control

Before substituting the target, the S4 monomial-support sizes are:

| arm | un-specialized S4 support |
|---|---:|
| generic | 439 |
| j0 (A=0) | 191 |
| j1728 (B=0) | 225 |

Thus the expected coefficient blocks do vanish in the un-specialized polynomial. In the actual constrained systems, however, target specialization gives the full support `{0,1,2}^2` (**9 monomials**) at m=2 and `{0,1,2,3,4}^3` (**125 monomials**) at m=3 for **all three curve arms**. The random controls preserve exactly those supports and replace every Semaev coefficient by deterministic nonzero random field elements. Consequently there is no constrained-support loss to which a solver drop could be attributed—and, in fact, no drop occurred. All 18 matched-group checks, including complete matrix sequences and reduction counts, are `true` in `matched_checks.txt`.

## (a) Interval-membership Semaev systems

`work` is the frozen counted-work metric `sum(rows*columns)` over all reported F4 matrices including final reduction. “Largest matrix” is the matrix with the most entries. All six entries in each row—j0, j0-control, j1728, j1728-control, generic, and generic-control—have exactly the same complete degree/matrix sequence; the table therefore shows their common values.

| size | p | m | B | max F4 degree | largest matrix (its degree) | work | rows reduced | zero reductions | pairs reduced |
|---|---:|---:|---:|---:|---|---:|---:|---:|---:|
| S1 | 1021 | 2 | 4 | 6 | 17 x 15 (4) | 912 | 47 | 11 | 23 |
| S2 | 10093 | 2 | 6 | 8 | 21 x 27 (6) | 2422 | 79 | 19 | 39 |
| S3 | 100129 | 2 | 8 | 10 | 25 x 39 (8) | 4892 | 111 | 27 | 55 |
| S1 | 1021 | 3 | 3 | 12 | 99 x 125 (12) | 20123 | 153 | 49 | 76 |
| S2 | 10093 | 3 | 4 | 12 | 62 x 125 (12) | 45353 | 375 | 123 | 187 |
| S3 | 100129 | 3 | 5 | 13 | 115 x 160 (9) | 130232 | 739 | 245 | 369 |

Every primary random-target interval system had reduced Groebner basis `1`, i.e. no decomposition over the small interval. These are valid unsuccessful random-target attempts, but they motivated the separately labelled planted-relation addendum below. Per-cell wall times, RSS, basis sizes, and all matrix data are in the appendix and raw logs.

### Planted successful decompositions (post-primary addendum)

For each arm, full automorphism orbits were selected inside the order-ell subgroup, and R was the sum of the first m canonical representatives. Thus every system has a certified relation. The common values for j0, j1728, and generic are:

| size | m | folded U | max F4 degree | largest matrix | work | rows reduced | zero reductions | pairs reduced |
|---|---:|---:|---:|---|---:|---:|---:|---:|
| S1 | 2 | 4 | 6 | 17 x 15 | 907 | 46 | 12 | 22 |
| S2 | 2 | 6 | 8 | 21 x 27 | 2417 | 78 | 20 | 38 |
| S3 | 2 | 8 | 10 | 25 x 39 | 4887 | 110 | 28 | 54 |
| S1 | 3 | 3 | 12 | 99 x 125 | 19768 | 131 | 43 | 64 |
| S2 | 3 | 4 | 12 | 62 x 125 | 45028 | 353 | 117 | 175 |
| S3 | 3 | 5 | 13 | 115 x 160 | 129907 | 717 | 239 | 357 |

Again, no special-j degree or work drop occurs on satisfiable systems.

msolve 0.9.4 `-v 2` does not print per-matrix ranks. I therefore report the exact matrix dimensions, rows reduced, zero reductions, and pair counts, and do not claim a separately measured rank equality. There is no degree or printed-reduction-count drop to classify as elliptic.

## (b) Exact automorphism fold

For every p and every `U` in `{3,4,5,6,8}`, all selected orbits were full and collision-free:

| arm | full rational Aut order | point atoms -> folded unknowns | x atoms -> folded x unknowns | additional fold on the x-line |
|---|---:|---|---|---|
| j0 | 6 | `6U -> U` | `3U -> U` | 3 |
| j1728 | 4 | `4U -> U` | `2U -> U` | 2 |
| generic | 2 | `2U -> U` | `U -> U` | 1 |

For example at U=5, j0 folds **30 point atoms to 5** and **15 x-values to 5**; j1728 folds **20 to 5** and **10 x-values to 5**; generic folds **10 to 5** and has **5 x-values**. The 6/4 expectation is correct for point columns including negation. Negation is already invisible on the x-line, so claiming an additional 6/4 x-coordinate fold would double-count the sign.

The representative-restricted systems at matched U have exactly the same degrees and work as the interval table for every arm. At S1, the raw full-orbit comparison is:

| m | arm | full x-base B | full degree/work | representative U | folded degree/work |
|---:|---|---:|---|---:|---|
| 2 | j0 | 12 | 14 / 13480 | 4 | 6 / 912 |
| 2 | j1728 | 8 | 10 / 4892 | 4 | 6 / 912 |
| 2 | generic | 4 | 6 / 912 | 4 | 6 / 912 |
| 3 | j0 | 9 | 17 / 2001401 | 3 | 12 / 20123 |
| 3 | j1728 | 6 | 14 / 240820 | 3 | 12 / 20123 |
| 3 | generic | 3 | 12 / 20123 | 3 | 12 / 20123 |

The raw degree decrease after representative restriction is explained by the smaller membership polynomial and occurs generically at matched U. It is not a special-j solving-degree advantage. No invariant-coordinate substitution (`x^3` or `x^2`) was used, so this test does not confuse column folding with the higher-fibre-degree coordinate change identified in the parent report.

## (c) Branch-set Möbius groups

A complete projectively normalized enumeration of `PGL2(F_p)`, including poles and infinity, gave:

| p | j0 branch stabilizer | j1728 branch stabilizer | generic branch stabilizer |
|---:|---:|---:|---:|
| 109 | 12 | 8 | 4 |
| 157 | 12 | 8 | 4 |

These are exactly twice the full curve-automorphism orders 6, 4, and 2. Explicit maps are retained in `mobius.txt`. The curve-automorphism actions on x itself have orders 3, 2, and 1; negation acts trivially on x. The larger branch-preserving Möbius group must not be conflated with the curve automorphism group.

## Scope and reproducibility

- Harness: `specialj.rs`; exact std-only modular arithmetic, polynomial/resultant construction, curve selection, orbit enumeration, Möbius enumeration, msolve execution, timeout/memory enforcement, and raw JSON capture.
- Summary/checker: `summarize.rs`; `summary.csv`, `summary.md`, and `matched_checks.txt` are generated from `results.jsonl`.
- Inputs, outputs, verbose logs, GNU time logs, and per-cell JSON: `raw/`.
- Other raw outputs: `setup.txt`, `folds.csv`, `mobius.txt`, `planted_targets.txt`, `automorphism_checks.txt`, `sympy_check.txt`, `sympy_primitive_check.txt`.
- Reproduce with `rustc -O specialj.rs -o specialj && ./specialj check && ./specialj run`, then `rustc -O summarize.rs -o summarize && ./summarize`. Existing per-cell result files are skipped on resume.

No speedup over rho, no asymptotic exponent change, and no attack on deployed curves is claimed. The supported conclusion is limited to these matched toy systems: special j gives a constant automorphism-column fold and no measured algebraic decomposition gain beyond it.

## Appendix: every attempted experiment cell

All statuses are `ok`. “Basis” is the msolve reduced-basis length and total term count; basis `1 x 1` is the unsatisfiable basis `{1}`. The complete per-step matrix lists are in `results.jsonl` and `raw/*.result.json`.

| cell | base | arm | support | status | max F4 degree | largest matrix (degree) | work sum(r*c) | rows reduced | zero red. | seconds | max RSS KiB | basis |
|---|---|---|---:|---|---:|---|---:|---:|---:|---:|---:|---:|
| S1_fullorbit_m2_generic | fullorbit B=4 | generic | 9 | ok | 6 | 17 x 15 (deg 4) | 912 | 47 | 11 | 0.030656 | 4740 | 1 x 1 |
| S1_fullorbit_m2_j0 | fullorbit B=12 | j0 | 9 | ok | 14 | 33 x 63 (deg 12) | 13480 | 175 | 43 | 0.025436 | 5276 | 1 x 1 |
| S1_fullorbit_m2_j1728 | fullorbit B=8 | j1728 | 9 | ok | 10 | 25 x 39 (deg 8) | 4892 | 111 | 27 | 0.029674 | 5436 | 1 x 1 |
| S1_fullorbit_m3_generic | fullorbit B=3 | generic | 125 | ok | 12 | 99 x 125 (deg 12) | 20123 | 153 | 49 | 0.031015 | 5256 | 1 x 1 |
| S1_fullorbit_m3_j0 | fullorbit B=9 | j0 | 125 | ok | 17 | 254 x 699 (deg 16) | 2001401 | 1297 | 227 | 0.049568 | 6772 | 1 x 1 |
| S1_fullorbit_m3_j1728 | fullorbit B=6 | j1728 | 125 | ok | 14 | 122 x 259 (deg 11) | 240820 | 1027 | 308 | 0.016691 | 5812 | 1 x 1 |
| S1_interval_m2_generic | interval B=4 | generic | 9 | ok | 6 | 17 x 15 (deg 4) | 912 | 47 | 11 | 0.031739 | 4856 | 1 x 1 |
| S1_interval_m2_genericctl | interval B=4 | genericctl | 9 | ok | 6 | 17 x 15 (deg 4) | 912 | 47 | 11 | 0.026396 | 4872 | 1 x 1 |
| S1_interval_m2_j0 | interval B=4 | j0 | 9 | ok | 6 | 17 x 15 (deg 4) | 912 | 47 | 11 | 0.077540 | 4760 | 1 x 1 |
| S1_interval_m2_j0ctl | interval B=4 | j0ctl | 9 | ok | 6 | 17 x 15 (deg 4) | 912 | 47 | 11 | 0.032684 | 4812 | 1 x 1 |
| S1_interval_m2_j1728 | interval B=4 | j1728 | 9 | ok | 6 | 17 x 15 (deg 4) | 912 | 47 | 11 | 0.049038 | 4880 | 1 x 1 |
| S1_interval_m2_j1728ctl | interval B=4 | j1728ctl | 9 | ok | 6 | 17 x 15 (deg 4) | 912 | 47 | 11 | 0.030018 | 4772 | 1 x 1 |
| S1_interval_m3_generic | interval B=3 | generic | 125 | ok | 12 | 99 x 125 (deg 12) | 20123 | 153 | 49 | 0.014690 | 5264 | 1 x 1 |
| S1_interval_m3_genericctl | interval B=3 | genericctl | 125 | ok | 12 | 99 x 125 (deg 12) | 20123 | 153 | 49 | 0.013755 | 5316 | 1 x 1 |
| S1_interval_m3_j0 | interval B=3 | j0 | 125 | ok | 12 | 99 x 125 (deg 12) | 20123 | 153 | 49 | 0.018686 | 5328 | 1 x 1 |
| S1_interval_m3_j0ctl | interval B=3 | j0ctl | 125 | ok | 12 | 99 x 125 (deg 12) | 20123 | 153 | 49 | 0.014802 | 5224 | 1 x 1 |
| S1_interval_m3_j1728 | interval B=3 | j1728 | 125 | ok | 12 | 99 x 125 (deg 12) | 20123 | 153 | 49 | 0.017812 | 5316 | 1 x 1 |
| S1_interval_m3_j1728ctl | interval B=3 | j1728ctl | 125 | ok | 12 | 99 x 125 (deg 12) | 20123 | 153 | 49 | 0.019593 | 5468 | 1 x 1 |
| S1_planted_m2_generic | planted_repfold B=4 | generic | 9 | ok | 6 | 17 x 15 (deg 4) | 907 | 46 | 12 | 0.018196 | 4796 | 2 x 6 |
| S1_planted_m2_j0 | planted_repfold B=4 | j0 | 9 | ok | 6 | 17 x 15 (deg 4) | 907 | 46 | 12 | 0.120648 | 4420 | 2 x 6 |
| S1_planted_m2_j1728 | planted_repfold B=4 | j1728 | 9 | ok | 6 | 17 x 15 (deg 4) | 907 | 46 | 12 | 0.027669 | 4740 | 2 x 6 |
| S1_planted_m3_generic | planted_repfold B=3 | generic | 125 | ok | 12 | 99 x 125 (deg 12) | 19768 | 131 | 43 | 0.028740 | 5308 | 3 x 14 |
| S1_planted_m3_j0 | planted_repfold B=3 | j0 | 125 | ok | 12 | 99 x 125 (deg 12) | 19768 | 131 | 43 | 0.011787 | 5412 | 3 x 14 |
| S1_planted_m3_j1728 | planted_repfold B=3 | j1728 | 125 | ok | 12 | 99 x 125 (deg 12) | 19768 | 131 | 43 | 0.022820 | 5412 | 3 x 14 |
| S1_repfold_m2_generic | repfold B=4 | generic | 9 | ok | 6 | 17 x 15 (deg 4) | 912 | 47 | 11 | 0.019845 | 4876 | 1 x 1 |
| S1_repfold_m2_j0 | repfold B=4 | j0 | 9 | ok | 6 | 17 x 15 (deg 4) | 912 | 47 | 11 | 0.014359 | 4744 | 1 x 1 |
| S1_repfold_m2_j1728 | repfold B=4 | j1728 | 9 | ok | 6 | 17 x 15 (deg 4) | 912 | 47 | 11 | 0.019972 | 4856 | 1 x 1 |
| S1_repfold_m3_generic | repfold B=3 | generic | 125 | ok | 12 | 99 x 125 (deg 12) | 20123 | 153 | 49 | 0.010780 | 5308 | 1 x 1 |
| S1_repfold_m3_j0 | repfold B=3 | j0 | 125 | ok | 12 | 99 x 125 (deg 12) | 20123 | 153 | 49 | 0.012306 | 5368 | 1 x 1 |
| S1_repfold_m3_j1728 | repfold B=3 | j1728 | 125 | ok | 12 | 99 x 125 (deg 12) | 20123 | 153 | 49 | 0.009395 | 5360 | 1 x 1 |
| S2_interval_m2_generic | interval B=6 | generic | 9 | ok | 8 | 21 x 27 (deg 6) | 2422 | 79 | 19 | 0.024756 | 4764 | 1 x 1 |
| S2_interval_m2_genericctl | interval B=6 | genericctl | 9 | ok | 8 | 21 x 27 (deg 6) | 2422 | 79 | 19 | 0.018696 | 5388 | 1 x 1 |
| S2_interval_m2_j0 | interval B=6 | j0 | 9 | ok | 8 | 21 x 27 (deg 6) | 2422 | 79 | 19 | 0.016650 | 4856 | 1 x 1 |
| S2_interval_m2_j0ctl | interval B=6 | j0ctl | 9 | ok | 8 | 21 x 27 (deg 6) | 2422 | 79 | 19 | 0.039762 | 5344 | 1 x 1 |
| S2_interval_m2_j1728 | interval B=6 | j1728 | 9 | ok | 8 | 21 x 27 (deg 6) | 2422 | 79 | 19 | 0.019787 | 5264 | 1 x 1 |
| S2_interval_m2_j1728ctl | interval B=6 | j1728ctl | 9 | ok | 8 | 21 x 27 (deg 6) | 2422 | 79 | 19 | 0.018650 | 5316 | 1 x 1 |
| S2_interval_m3_generic | interval B=4 | generic | 125 | ok | 12 | 62 x 125 (deg 12) | 45353 | 375 | 123 | 0.031703 | 5304 | 1 x 1 |
| S2_interval_m3_genericctl | interval B=4 | genericctl | 125 | ok | 12 | 62 x 125 (deg 12) | 45353 | 375 | 123 | 0.021001 | 5232 | 1 x 1 |
| S2_interval_m3_j0 | interval B=4 | j0 | 125 | ok | 12 | 62 x 125 (deg 12) | 45353 | 375 | 123 | 0.025792 | 5268 | 1 x 1 |
| S2_interval_m3_j0ctl | interval B=4 | j0ctl | 125 | ok | 12 | 62 x 125 (deg 12) | 45353 | 375 | 123 | 0.025950 | 5304 | 1 x 1 |
| S2_interval_m3_j1728 | interval B=4 | j1728 | 125 | ok | 12 | 62 x 125 (deg 12) | 45353 | 375 | 123 | 0.042432 | 5256 | 1 x 1 |
| S2_interval_m3_j1728ctl | interval B=4 | j1728ctl | 125 | ok | 12 | 62 x 125 (deg 12) | 45353 | 375 | 123 | 0.030808 | 5248 | 1 x 1 |
| S2_planted_m2_generic | planted_repfold B=6 | generic | 9 | ok | 8 | 21 x 27 (deg 6) | 2417 | 78 | 20 | 0.059853 | 5412 | 2 x 6 |
| S2_planted_m2_j0 | planted_repfold B=6 | j0 | 9 | ok | 8 | 21 x 27 (deg 6) | 2417 | 78 | 20 | 0.020723 | 5448 | 2 x 6 |
| S2_planted_m2_j1728 | planted_repfold B=6 | j1728 | 9 | ok | 8 | 21 x 27 (deg 6) | 2417 | 78 | 20 | 0.058821 | 5344 | 2 x 6 |
| S2_planted_m3_generic | planted_repfold B=4 | generic | 125 | ok | 12 | 62 x 125 (deg 12) | 45028 | 353 | 117 | 0.035535 | 5424 | 3 x 14 |
| S2_planted_m3_j0 | planted_repfold B=4 | j0 | 125 | ok | 12 | 62 x 125 (deg 12) | 45028 | 353 | 117 | 0.045267 | 5316 | 3 x 14 |
| S2_planted_m3_j1728 | planted_repfold B=4 | j1728 | 125 | ok | 12 | 62 x 125 (deg 12) | 45028 | 353 | 117 | 0.047060 | 5344 | 3 x 14 |
| S2_repfold_m2_generic | repfold B=6 | generic | 9 | ok | 8 | 21 x 27 (deg 6) | 2422 | 79 | 19 | 0.024533 | 5416 | 1 x 1 |
| S2_repfold_m2_j0 | repfold B=6 | j0 | 9 | ok | 8 | 21 x 27 (deg 6) | 2422 | 79 | 19 | 0.019964 | 5240 | 1 x 1 |
| S2_repfold_m2_j1728 | repfold B=6 | j1728 | 9 | ok | 8 | 21 x 27 (deg 6) | 2422 | 79 | 19 | 0.030007 | 5376 | 1 x 1 |
| S2_repfold_m3_generic | repfold B=4 | generic | 125 | ok | 12 | 62 x 125 (deg 12) | 45353 | 375 | 123 | 0.018775 | 5316 | 1 x 1 |
| S2_repfold_m3_j0 | repfold B=4 | j0 | 125 | ok | 12 | 62 x 125 (deg 12) | 45353 | 375 | 123 | 0.033788 | 5260 | 1 x 1 |
| S2_repfold_m3_j1728 | repfold B=4 | j1728 | 125 | ok | 12 | 62 x 125 (deg 12) | 45353 | 375 | 123 | 0.028660 | 5280 | 1 x 1 |
| S3_interval_m2_generic | interval B=8 | generic | 9 | ok | 10 | 25 x 39 (deg 8) | 4892 | 111 | 27 | 0.021743 | 5248 | 1 x 1 |
| S3_interval_m2_genericctl | interval B=8 | genericctl | 9 | ok | 10 | 25 x 39 (deg 8) | 4892 | 111 | 27 | 0.027780 | 4828 | 1 x 1 |
| S3_interval_m2_j0 | interval B=8 | j0 | 9 | ok | 10 | 25 x 39 (deg 8) | 4892 | 111 | 27 | 0.015755 | 5304 | 1 x 1 |
| S3_interval_m2_j0ctl | interval B=8 | j0ctl | 9 | ok | 10 | 25 x 39 (deg 8) | 4892 | 111 | 27 | 0.014726 | 5284 | 1 x 1 |
| S3_interval_m2_j1728 | interval B=8 | j1728 | 9 | ok | 10 | 25 x 39 (deg 8) | 4892 | 111 | 27 | 0.015758 | 5304 | 1 x 1 |
| S3_interval_m2_j1728ctl | interval B=8 | j1728ctl | 9 | ok | 10 | 25 x 39 (deg 8) | 4892 | 111 | 27 | 0.017833 | 5404 | 1 x 1 |
| S3_interval_m3_generic | interval B=5 | generic | 125 | ok | 13 | 115 x 160 (deg 9) | 130232 | 739 | 245 | 0.042684 | 5212 | 1 x 1 |
| S3_interval_m3_genericctl | interval B=5 | genericctl | 125 | ok | 13 | 115 x 160 (deg 9) | 130232 | 739 | 245 | 0.021040 | 5732 | 1 x 1 |
| S3_interval_m3_j0 | interval B=5 | j0 | 125 | ok | 13 | 115 x 160 (deg 9) | 130232 | 739 | 245 | 0.021701 | 5804 | 1 x 1 |
| S3_interval_m3_j0ctl | interval B=5 | j0ctl | 125 | ok | 13 | 115 x 160 (deg 9) | 130232 | 739 | 245 | 0.021087 | 5880 | 1 x 1 |
| S3_interval_m3_j1728 | interval B=5 | j1728 | 125 | ok | 13 | 115 x 160 (deg 9) | 130232 | 739 | 245 | 0.018395 | 5928 | 1 x 1 |
| S3_interval_m3_j1728ctl | interval B=5 | j1728ctl | 125 | ok | 13 | 115 x 160 (deg 9) | 130232 | 739 | 245 | 0.014330 | 5856 | 1 x 1 |
| S3_planted_m2_generic | planted_repfold B=8 | generic | 9 | ok | 10 | 25 x 39 (deg 8) | 4887 | 110 | 28 | 0.019720 | 5380 | 2 x 5 |
| S3_planted_m2_j0 | planted_repfold B=8 | j0 | 9 | ok | 10 | 25 x 39 (deg 8) | 4887 | 110 | 28 | 0.021731 | 5312 | 2 x 6 |
| S3_planted_m2_j1728 | planted_repfold B=8 | j1728 | 9 | ok | 10 | 25 x 39 (deg 8) | 4887 | 110 | 28 | 0.015508 | 5296 | 2 x 6 |
| S3_planted_m3_generic | planted_repfold B=5 | generic | 125 | ok | 13 | 115 x 160 (deg 9) | 129907 | 717 | 239 | 0.025957 | 5256 | 3 x 13 |
| S3_planted_m3_j0 | planted_repfold B=5 | j0 | 125 | ok | 13 | 115 x 160 (deg 9) | 129907 | 717 | 239 | 0.018084 | 5808 | 3 x 14 |
| S3_planted_m3_j1728 | planted_repfold B=5 | j1728 | 125 | ok | 13 | 115 x 160 (deg 9) | 129907 | 717 | 239 | 0.022241 | 5952 | 3 x 14 |
| S3_repfold_m2_generic | repfold B=8 | generic | 9 | ok | 10 | 25 x 39 (deg 8) | 4892 | 111 | 27 | 0.022790 | 5296 | 1 x 1 |
| S3_repfold_m2_j0 | repfold B=8 | j0 | 9 | ok | 10 | 25 x 39 (deg 8) | 4892 | 111 | 27 | 0.016803 | 5288 | 1 x 1 |
| S3_repfold_m2_j1728 | repfold B=8 | j1728 | 9 | ok | 10 | 25 x 39 (deg 8) | 4892 | 111 | 27 | 0.022715 | 5392 | 1 x 1 |
| S3_repfold_m3_generic | repfold B=5 | generic | 125 | ok | 13 | 115 x 160 (deg 9) | 130232 | 739 | 245 | 0.024184 | 5708 | 1 x 1 |
| S3_repfold_m3_j0 | repfold B=5 | j0 | 125 | ok | 13 | 115 x 160 (deg 9) | 130232 | 739 | 245 | 0.033914 | 5260 | 1 x 1 |
| S3_repfold_m3_j1728 | repfold B=5 | j1728 | 125 | ok | 13 | 115 x 160 (deg 9) | 130232 | 739 | 245 | 0.020290 | 5848 | 1 x 1 |
