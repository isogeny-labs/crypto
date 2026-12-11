# Special-j summation-system experiment: frozen plan

Date: 2026-12-11. Lead: `LEAD-ICP-xline-symmetry-special-j`.
All verdict arithmetic and all experiment harnesses will be in Rust. Python is allowed only for symbolic/plotting checks. No git is used.

## Question and hypothesis

Do the rational automorphisms of `j=0` (`y^2=x^3+B`) or `j=1728` (`y^2=x^3+A x`) make prime-field point decomposition algebraically cheaper, once the smaller/different monomial support caused by vanishing coefficients is controlled?

**Hypothesis.** There is no elliptic special-j drop in Groebner/F4 solving degree or matrix work. Any drop visible against a generic curve is reproduced by a random-coefficient system with exactly the same monomial support (coefficient-block vanishing). The full rational automorphism group folds point-factor-base columns by a constant orbit factor, but does not lower the degree of the Semaev equation.

## Frozen primary cells

The three matched size cells use the same prime in every arm:

| size | p | m=2 interval degree B | m=3 interval degree B |
|---|---:|---:|---:|
| S1 | 1021 | 4 | 3 |
| S2 | 10093 | 6 | 4 |
| S3 | 100129 | 8 | 5 |

Here `p = 1 mod 12`, so both required automorphism groups are rational. **Pre-result setup amendment:** the initially proposed primes 1009, 10009, 100057 were replaced before any solver cell ran because 1009 had no j1728 curve satisfying the large-prime-subgroup gate. The Rust feasibility scan (`prime_search.txt`) selected the first prime `p=1 mod 12` above each nominal size for which all three arms pass that gate: 1021, 10093, 100129. No outcome-dependent selection was performed. The interval is `I_B={0,1,...,B-1}` and membership is `F_B(T)=prod_{u in I_B}(T-u)`. At `m=2` the equations are `S_3(x1,x2,x(R))=F_B(x1)=F_B(x2)=0`; at `m=3` they are `S_4(x1,x2,x3,x(R))=F_B(x1)=F_B(x2)=F_B(x3)=0`. Thus all arms at a cell have identical variable count, input degree list, interval, target-selection rule, and msolve options.

Primary curve arms:

1. `j0`: `y^2=x^3+B`, `B != 0`.
2. `j1728`: `y^2=x^3+A x`, `A != 0`.
3. `generic`: `y^2=x^3+A x+B`, `A,B != 0`, discriminant nonzero, and `j` not 0 or 1728.
4. `random`: for each curve system, a shape-matched random-coefficient control obtained by replacing every nonzero coefficient of the target-specialized Semaev polynomial by an independent deterministic nonzero field element, preserving its exact monomial support; the three membership polynomials are unchanged. The generic curve's control is the primary random arm. The j0 and j1728 controls are the decisive coefficient-vanishing controls.

Curve coefficients are selected deterministically by scanning from 1 upward in each arm and minimizing cofactor `h=#E(F_p)/ell`, where `ell` is prime and is the order of a large subgroup; ties use the first coefficient tuple. Require `ell >= p/4` and `h <= 16`; if no such curve exists, use the curve with largest prime factor `ell` subject to `ell >= p/8`, and flag the relaxed cell. The actual coefficients, `#E`, `ell`, and `h` are setup data, not outcomes. A deterministic generator of the order-`ell` subgroup and `R=[1+seed mod (ell-1)]G`, with seed 0x5eed, give the target. No target is chosen by looking at solver output.

`S_4` is constructed in Rust as the `X`-resultant of `S_3(x1,x2,X)` and `S_3(x3,x4,X)`, using the stated short-Weierstrass formula, and checked against the group law on deterministic random relation tuples before any solver comparison. Expanded monomial supports and zero coefficient blocks are recorded for every arm.

## Solver metrics (measurement a)

Run `/usr/bin/msolve -t 1 -v 2 -g 2` on every primary cell/arm/control. Record, without discarding failures:

- external wall time and maximum resident set size;
- every reported F4/Macaulay matrix dimension (and rank, nnz, or pair count if msolve prints it);
- maximal reported Groebner-step degree, separately from any FGLM/parametrization phase;
- counted work, defined a priori as `sum(rows*cols)` over the reported Groebner matrices, plus total reported rows, columns, nonzero entries, and pairs when available; if a field is not printed it is `NA`, not estimated;
- input Semaev support size and the support difference from generic;
- exit status, timeout, memory-limit status, and output Groebner basis size/degree when available.

A drop is classified as **coefficient-block vanishing** if the special arm loses monomials relative to generic and its support-matched random control shows the same drop. It is **elliptic** only if the drop is absent in that control (or occurs with identical full support) and reproduces on the curve. Solver failures are not degree drops.

## Automorphism fold (measurement b)

Use deterministic automorphism-stable generic point factor bases, excluding ramified/small orbits. On j0 the full rational automorphism group has order 6: `(x,y)->(zeta^e x, +/- y)`, `zeta^3=1`. On j1728 it has order 4: `(x,y)->((-1)^e x, i^f y)` with the sign included. Generic uses the sign group of order 2.

For folded sizes `U=3,4,5` at each primary prime, construct exactly `U` full point orbits and record raw atoms, distinct atoms after folding, orbit-size histogram, and collisions. The expected point-column counts are `6U -> U` on j0, `4U -> U` on j1728, and `2U -> U` generically. Also report the **x-only** counts: because negation is already invisible on the x-line, the expected additional folds are `3U -> U` and `2U -> U`, not 6 and 4. This distinction is part of the confound control.

A column fold does not by itself define a new Semaev ideal. To test degree without silently changing coordinates to `x^3` or `x^2`, use a representative-restricted system: the same Semaev polynomial and target, but membership roots are one canonical x representative per full point orbit. Run these systems at matched `U` for all three curve arms and both arities at the three primary sizes. Compare special j with generic at matched folded unknown count. At S1 only, also run the unfolded full-orbit membership system, resources permitting, to separate the effect of deleting duplicate columns/roots from special j. (The S1 prime is 1021 after the pre-result feasibility amendment above.) These restricted systems are not claimed to be equivalent decomposition algorithms; they measure whether the representative fold itself lowers the solver degree.

Prediction: exact constant orbit division; no special-j degree advantage at matched folded `U`. Any raw unfolded/folded difference must track the changed membership degree and also appear in the generic arm.

## Branch-set/Mobius computation (measurement c)

On a small prime field with `p=1 mod 12`, choose j0, j1728, and generic cubics with three rational roots. Enumerate a projectively normalized complete set of `PGL_2(F_p)` maps in Rust. For `M(x)=(a x+b)/(c x+d)`, act on `P^1`, including infinity and poles, and retain exactly those maps permuting the four-element branch set (three cubic roots plus infinity). Record the group order and explicit maps. Expected orders: 12 at j0, 8 at j1728, and 4 generically (twice the full curve-automorphism orders 6,4,2). Repeat at a second small prime as an accidental-extra-symmetry check. Also identify the induced x-line actions of the curve automorphisms, so the branch-preserving Mobius group is not conflated with the automorphism group itself.

## Falsifier and verdict rules

The null hypothesis is falsified only by a special-j degree/rank/work drop that:

1. appears against generic at matched `p,B,m`;
2. is absent in the exact-support random control, so it is not coefficient-block vanishing;
3. occurs in at least two sizes and has a nondecreasing absolute degree gap or growing work ratio; and
4. is not an msolve genericity/failure artifact and survives the folded-size comparison.

A one-cell matrix-size fluctuation, a smaller support, a constant orbit-count reduction, or wall-time noise is not an elliptic speedup. A valid positive would need both the curve data and controls. Otherwise the verdict is no measured special-j decomposition speedup (or inconclusive for uncompleted cells).

## Stop rule and reproducibility

No cell may exceed 20 minutes wall time or 16 GiB memory. Enforce a 1200-second hard timeout and a 16-GiB address-space limit; kill and report the cell as `timeout` or `memory/other failure`. Do not retry with more resources. Infrastructure parse failures may be rerun only with identical mathematical input and are labelled. All attempted cells, including failures and empty systems, appear in `RESULT.md`; raw logs and inputs are retained under `specialj/raw/`. Fixed seeds, one msolve thread, and deterministic curve/base generation are used throughout.

## Post-primary planted-relation addendum (written after the 60 primary results)

All primary interval targets produced the reduced basis `1` (no relation). Those are valid random-target decomposition attempts, but they do not measure a successful decomposition. Before running any positive-case solver cell, I therefore add the following exploratory check; it does not alter or replace the frozen primary outcomes.

At every primary `(p,m,U=B)` and curve arm, restrict the automorphism-stable representative base to the order-`ell` subgroup by enumerating `[h]E(F_p)`, select the first `U` full automorphism orbits in that subgroup, and use their canonical representatives. Set `R=P1+...+Pm` from the first `m` representatives (deterministically shift the selection if the sum is O), so a genuine relation in the correct large subgroup is planted. Keep the same `S_{m+1}` and `U`-root representative membership polynomials. Run j0, j1728, and generic with identical msolve/resource settings. Record all 18 cells and compare special j with generic; the already completed exact-support random controls remain the coefficient-vanishing controls for polynomial shape, while these planted cells specifically control for satisfiability across curve arms. Prediction unchanged: no special-j degree or matrix-work drop at matched `U`.
