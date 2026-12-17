# Cost ledger for the summation-polynomial relation predicate

Date: 2026-12-17. OpenCode session (T-707), branch
`research/ecdlp-net-summode-ledger-20261217`, companion to PR #8527 (the
elliptic-net mode for Semaev's summation polynomials). Every number is an
unverified assertion `[pcc:unverified]`.

## The question

PR #8527 delivered the net mode as the decomposition predicate of the
algebraic track "in net form" and recorded, honestly, that it is **not**
asserted to cost less: the verdict costs `2^(m-1)` determinants of size `m`
against as many additions for the sign sums by the group law — but the count
was never measured (open thread in the mode's own notes). The Zhang-line
assessment named this mode the "remaining live value" of the elliptic-net
line: nets as a Semaev relation generator, attacking the index-calculus half
of the 2026-12-17 amendment after ZS-2 closed the constant half.

Question: **as a relation predicate for index calculus, does the net mode
have a cost advantage, and where?** The companion note of PR #8504
(`research/elliptic_net_summation_20261216/NETS_AND_SUMMATION_POLYNOMIALS.md`
§4) already argued the two sides of the answer: solving with nets is
equivalent to Semaev (the degree data is unchanged), and evaluation is not
the bottleneck of prime-field index calculus. This ledger puts numbers on the
evaluation side, on the mode's own terms.

## What was measured

`src/cryptanalysis/elliptic_net_lhalf/summation_ledger.rs`, tests
`summation_ledger_smoke` (always on), `summation_ledger_full` and
`summation_ledger_lift_setup` (opt-in, `--ignored`). Unit: multiplications
and inversions in `F_p` counted by the module's `Counted` wrapper, plus the
structural count of group additions (or net-value calls); the weighted column
is one reading, `mul + 20 inv`, as in the fast-path ledger. Four arms decide
the same predicate — "some sign vector gives `sum_i v_i P_i = O`", i.e.
`S_m(x) = 0` — on identical pre-lifted points with pairwise distinct
abscissae:

| arm | mechanism |
|:--|:--|
| `sign-sum` | the sign sums by the group law, early exit at the first `O` — the oracle the mode's tests use |
| `net-verdict` | the mode's sign-class loop of `net_value` determinants, early exit at the first zero — the verdict of `relation` without its per-call lift |
| `net-product` | the full product of `net_value` over every sign class, no early exit — the cost of `S_m` as a value through the mode |
| `split-match` | the classical meet-in-the-middle verdict: split into groups of `a = ceil(m/2)` and `b = m - a`, enumerate the `2^(a-1)` and `2^(b-1)` partial-sum classes, declare `S_m = 0` when an abscissa of one group meets an abscissa of the other |

`split-match` is the classical zero-set test of `S_m` without evaluating the
polynomial: `S_3 = (x1-x2)^2 (x3-r1)(x3-r2)` and
`S_4 = Res_y(S_3(x1,x2,y), S_3(x3,x4,y))` factor that way, and in general the
roots of `S_m(x_1..x_{m-1}, X)` are the abscissae of the signed partial sums
(Semaev 2004). It is the cold, per-tuple form of the lab's meet-in-the-middle
oracles: no table, no amortization.

Instances: the mode's own fixtures — short Weierstrass curves
`y^2 = x^3 + ax + b` over `F_47, F_61, F_71, F_101`, four `(a, b)` pairs each,
16 curves. Tuples: every ordered tuple of distinct abscissae of the first five
lifting points (`m = 2..5`), plus planted satisfiable tuples from the fixed
seed `LEDGER_SEED = 0x5E66_1D01` (8 per `m >= 3`; at `m = 2` every
satisfiable tuple has equal abscissae, so none is planted — with distinct
abscissae `S_2 = x_1 - x_2` never vanishes). 5,504 tuples, deterministic, no
other random stream.

Controls, asserted on every tuple before any count is compared: the four
verdicts agree; the two early-exit arms exit at the same sign class; the
product's vanishing agrees with the group law; every reconstructed witness is
re-checked to sum to `O` by the group law. Lifts are excluded from every arm
and measured once per abscissa as setup: **15 mul + 1 inv per abscissa**
(Tonelli–Shanks plus the lift), one-time per factor-base element, identical
for every arm that needs points.

## The result (all 16 curves, weighted `mul + 20 inv` per tuple)

Unsatisfiable tuples (full cost, no early exit):

| m | sign-sum | net-verdict | ratio | net-product | ratio | split-match | ratio |
|--:|--:|--:|--:|--:|--:|--:|
| 2 | 51.0 | 159.0 | 3.1x | 161.0 | 3.2x | **0.0** | — |
| 3 | 204.0 | 592.0 | 2.9x | 596.0 | 2.9x | **51.0** | 0.25x |
| 4 | 609.2 | 1939.6 | 3.2x | 1947.6 | 3.2x | **102.0** | 0.17x |
| 5 | 1614.8 | 5804.7 | 3.6x | 5820.7 | 3.6x | **254.3** | 0.16x |

Satisfiable tuples (early exit; the planted witness sits at a random class,
so the means mix exit positions):

| m | sign-sum | net-verdict | net-product | split-match |
|--:|--:|--:|--:|--:|
| 3 | 111.8 | 380.4 | 574.6 | **52.0** |
| 4 | 310.8 | 1076.9 | 1926.1 | **103.0** |
| 5 | 866.2 | 3252.6 | 5799.8 | **255.5** |

The ordering `split-match < sign-sum < net-verdict <= net-product` holds at
every inversion price: the two comparisons that decide the question are
ordered with `inv` at weight 0 (mul alone: `m = 5` unsat, split-match 72,696
< sign-sum 463,056 < net-verdict 3,438,216) and with `inv` at infinite weight
(the inv counts alone: 13,152 < 83,424 < 211,200). The verdict does not
depend on the price put on an inversion.

At `m = 2` the split-match verdict is a single abscissa comparison: zero field
operations. The group-law arm still pays for the two sign classes' additions,
and the net arm for two `2 x 2` determinants.

Raw totals (all curves, both classes) are in the run transcript
`/tmp/opencode/enet-ledger/full_ledger.txt` (454 rows); the per-curve rows are
reproducible with `rustc --edition 2021 --test
src/cryptanalysis/elliptic_net_lhalf.rs` and
`--ignored summation_ledger_full --nocapture`.

## The recurrence route (arm E)

The named next step after the first ledger was the Stange-recurrence
evaluation route of #8504 §4, which claims nets evaluate `S_m` at given
points in `O(m)` field operations through the recurrence rather than by
expanding a polynomial of degree `2^{m-2}` per variable. Arm E measures it:
every sign-class net value through Stange's identity

```text
W_t * W_{c_i} = (x(R_v) - x(R_u)) * W_u^2 * W_v^2,
```

with `t` the all-plus transversal, `u_i`/`v_i` the plus/minus position
indicators of the class (`u_i + v_i = t`, `u_i - v_i = c_i`), `R_u`/`R_v` the
subset sums of the base points (a dynamic program over all `2^m` subsets, one
group addition each), and `W_u`/`W_v` the small-index net values. The
sigma-normalization makes every weight-at-most-two indicator closed-form `1`
(checked on all 16 fixtures by `summation_ledger_closed_form_seeds`, and by
`summation_ledger_recurrence_identities`, which also verifies the identity
itself); only weight `>= 3` needs a determinant. A degenerate pairing (a
subset sum is `O`, where `x(R)` is a pole) or a vanishing transversal falls
back to `net_value` for that class. The control
`summation_ledger_recurrence_matches_determinants` checks the recurrence
values equal the direct determinants class by class (1,280 tuples over four
curves) and that the zero set equals the group law.

Weighted `mul + 20 inv` per tuple, all 16 curves:

| m | class | recurrence | net-product (determinants) | ratio | split-match (decision) | ratio |
|--:|:--|--:|--:|--:|--:|
| 2 | unsat | 140.0 | 161.0 | 0.87x | 0.0 | — |
| 3 | unsat | 355.0 | 596.0 | 0.60x | 51.0 | 7.0x |
| 4 | unsat | 1509.9 | 1947.6 | 0.78x | 102.0 | 14.8x |
| 5 | unsat | 5085.9 | 5820.7 | 0.87x | 254.3 | 20.0x |

(For satisfiable tuples the same ordering holds: recurrence 453.6 / 1661.5 /
5038.0 vs net-product 574.6 / 1926.1 / 5799.8 at `m = 3 / 4 / 5`.)

Two things follow. First, **for net-value evaluation the recurrence is
cheaper than the determinants, but only by 1.1–1.7x, and the win shrinks with
`m`** (1.68x at `m = 3` down to 1.14x at `m = 5`). The win comes entirely
from the closed-form seeds: at `m = 3` every pairing has both indicators of
weight `<= 2`, so every `W_u`, `W_v` is `1`; from `m = 4` on most pairings
need a weight-`>= 3` determinant, and the subset-sum lattice (`2^m`
additions) plus the transversal determinant are charged in full. So #8504's
`O(m)`-per-value claim is confirmed in direction — the recurrence does
evaluate values more cheaply than determinants — but the cold per-tuple cost
is `O(2^m)` (the lattice), not `O(m)`, and the advantage is modest at the
sizes index calculus actually uses.

Second, **for the relation predicate the recurrence is far worse than
split-match** (7x at `m = 3`, 20x at `m = 5`): the decision needs only the
partial sums of one fixed split, while the recurrence builds the whole
`2^m`-subset lattice and evaluates every class. The recurrence's value is for
the use case that wants the individual net values — the theta/sphere
summation of the `L[1/2]` preprint, the Zhang line's mechanism — not for the
relation generator this ledger is about.

## Verdict

**The net mode has no cost advantage as a relation predicate.** Measured:

1. The determinant verdict is **~3x the sign sums** at every `m >= 3`
   (2.9x–3.6x weighted; 7.4x in mul alone at `m = 5`), confirming the mode's
   own expectation with a factor.
2. The classical meet-in-the-middle zero-set test is **4–6x cheaper than the
   sign sums and 18–60x cheaper than the net determinants**, cold and per
   tuple, with the ordering invariant in the inversion price.
3. The mode's `S_m`-as-a-value route (`summation_value`) is the most
   expensive arm: the full `2^(m-1)`-determinant product with no early exit.
4. The Stange-recurrence route (arm E) evaluates net values **1.1–1.7x more
   cheaply than the determinants** — the closed-form seeds help only while
   both pairing indicators stay of weight `<= 2`, which is all pairings at
   `m = 3` and rarely from `m = 4` on — and is **7–20x more expensive than
   split-match for the decision**, because it builds the whole `2^m`-subset
   lattice to evaluate every class. #8504's `O(m)`-per-value claim holds in
   direction but the cold per-tuple cost is `O(2^m)`, not `O(m)`.

So the evaluation route of "nets as a Semaev relation generator" closes with
measured numbers, in agreement with the two prior assessments: PR #8504 §4
("index calculus via nets is equivalent to Semaev"; "the bottleneck of index
calculus on prime-field curves is not evaluation") and
`RESEARCH_ECDLP_STATE_OF_THE_ART.md` §8.4 (EDS/nets equivalent to Semaev; no
advantage over generic sqrt(n) for prime fields). The mode's remaining value
is what the mode's notes always claimed it to be: a correctness-verified
predicate with structure the group law does not carry natively — confluent
coefficients (`|v_i| >= 2`, the multiplicity patterns `S_m` handles only
through degenerations), general-rank net values, and the `NoLift` discipline
over the field of the curve. None of that is a cost advantage.

Two honest caveats:

- **Scope.** This is the cold per-tuple verdict, which is the comparison the
  mode's notes set up. It is not a comparison against the lab's warm
  pair-table or subtract oracles, which amortize setup across tuples; those
  answer a different question (relation *generation* over a factor base) and
  are where any real index-calculus gain would have to come from.
- **What would reopen the question.** A relation-generation mechanism that
  evaluates many net values sharing structure — the Stange-recurrence route
  (PR #8504 §4 claims `O(m)` field operations through the recurrence, versus
  the `O(m^3)` determinant measured here), or the theta/sphere summation of
  the `L[1/2]` preprint (the mode's §5 companion, under test in the Zhang
  line's sphere job). Neither is the per-tuple predicate measured here. The
  recurrence route is the next discriminating step if the line continues:
  the ledger's harness (arms, controls, counting) extends to it directly.

## Sources checked

- PR #8527 and its research note
  `research/elliptic_net_summation_mode_20261217/README.md` (the mode, its
  criterion, its open threads).
- `research/elliptic_net_summation_20261216/NETS_AND_SUMMATION_POLYNOMIALS.md`
  (PR #8504): the `m = 3` identity, the confluent case, §4's solving/
  evaluation assessment.
- `research/notes/ecdlp-general/RESEARCH_ECDLP_STATE_OF_THE_ART.md` §8.4–8.5.
- I. Semaev (2004), ePrint 2004/031: the summation polynomials and their
  zero sets, from the repository's notes of it, not re-read.
- Sources checked (KB): research-kb, revision `60cbb2d6` (refreshed
  2026-12-15). Queries: "elliptic net summation polynomial Semaev relation"
  (hit `source:0796a6e7` = the state-of-the-art note §8.4, used above),
  "nets do not help index calculus negative result elliptic" (hit
  `source:2ba569c6` = the circa-2015 survey note: prime-field IC bottleneck is
  the Gröbner/point-decomposition step — consistent, not contradicted).
  The KB is lexical (`hybrid_current=false`).
