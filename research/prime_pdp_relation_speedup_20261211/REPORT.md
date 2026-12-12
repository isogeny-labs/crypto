# Prime-field PDP relation finding: direct cost reduction search

Date: 2026-12-11. Conductor: T-201. Branch: `research/prime-pdp-relation-cost reduction-20261211`.
PR: #7876. Tier: **toy**. Every measured value is `[pcc:unchecked]`.

## 1. Scope

The task is to find a **drastic cost reduction for finding relations in the point-decomposition problem
(PDP) over prime fields**, excluding the external asymptotic papers from the approach. The object
is concrete: given `E/F_p`, a small-abscissa factor base, and a residual `R`, produce factor-base
points whose group sum is `R`, with every candidate checked by exact curve arithmetic.

The direct baseline is the measured root-finding/MITM family: per-target work grows with the
factor-base size, and generic six-sum decomposition remains far above the cube-root budget. This
study does not invoke any external asymptotic algorithm. It tests three direct mechanisms:
factor-base box selection, cheap coordinate-only predictors, and a precomputed batch decomposition
table.

## 2. Derived leads and outcomes

### Lead A — target-specific dilation or shifted-box selection (tested; obstructed)

Two ways to change the factor-base box were measured exactly:

- **Dilation:** `E_u: y² = x³ + a u⁴ x + b u⁶`, `(x,y) ↦ (u²x,u³y)`. A decomposition on the
  dilated model is mapped back by `u^{-2}, u^{-3}` and checked on the original curve.
- **Shift:** use the abscissa interval `[s, s+B)` on the same curve.

On the selection panel, both can reduce the smallest successful box dramatically for individual
targets (examples: base `B = 16` to dilated `B = 4`; base `B = 32` to dilated `B = 2`; a target
with no base hit in the grid obtains one after dilation). Every dilated hit used for the control
transported back to the original target exactly.

**Obstruction:** the search for that box is not free. The full dilation/shift scan costs orders of
magnitude more group additions and root computations than one base oracle call, and the best box
can overfit a small pilot. This is not a cost reduction unless a cheap, generalizable predictor exists.

### Lead B — cheap coordinate-only predictors (tested; no per-relation win)

Two predictors were tested without any oracle search during selection:

- per-target dilation minimizing the presented target's x-coordinate;
- a shifted box centered on the target's x-coordinate, plus a shared pilot-selected dilation.

The centered box sometimes raises coverage sharply (for example `m = 3` at `p = 101` and `251` in
the predictor panel). But when the complete relation count is charged, **cost per found relation is
nearly flat**. Examples from the 16-target tradeoff panel:

| p | m | B | base relations / cost per relation | centered relations / cost per relation |
|--:|--:|--:|--:|--:|
| 1019 | 3 | 5 | 96 / 20.67 | 124 / 20.13 |
| 1019 | 3 | 11 | 336 / 20.33 | 228 / 19.93 |
| 1019 | 3 | 22 | 892 / 20.16 | 356 / 19.87 |
| 4093 | 3 | 16 | 688 / 20.02 | 228 / 19.86 |
| 4093 | 3 | 32 | 1,096 / 20.03 | 368 / 20.13 |

The centered box changes coverage and the number of relations per target, not the work per
relation. The same flatness appears at `m = 2` (about 8 group additions per relation in both arms).
This falsifies box selection as a drastic relation-finding cost reduction, even where its coverage signal
is real.

### Lead C — precomputed batch decomposition table (positive at batch scope)

For relation collection, one can enumerate the generic tuples once and store one canonical
decomposition for every reachable point. Each later target is then a hash lookup plus exact group
verification. This is a different accounting regime from per-target PDP: setup is shared across the
relation batch.

Measured on the toy panel (all lookups checked):

| p | m | table entries | build group adds | per-entry setup cost | direct oracle group adds / relation | ratio |
|--:|--:|--:|--:|--:|--:|--:|
| 101 | 2 | 24 | 56 | 2.33 | 8.00 | 3.43× lower |
| 101 | 3 | 12 | 44 | 3.67 | 22.00 | 6.00× lower |
| 251 | 2 | 94 | 240 | 2.55 | 8.50 | 3.33× lower |
| 251 | 3 | 12 | 44 | 3.67 | 22.00 | 6.00× lower |
| 1019 | 2 | 470 | 1,260 | 2.68 | 8.00 | 2.99× lower |
| 1019 | 3 | 426 | 2,534 | 5.95 | 20.33 | 3.42× lower |

This is a genuine measured **batch relation-source** gain at toy scale, **in group-addition units
only**. Root computations, hash-table inserts/lookups, allocations, and memory bandwidth are not
priced, so it is not a fully charged performance claim. It is not a
single-target or asymptotic cost reduction: setup enumerates the tuple population, memory is proportional
to the reachable-point table, and the table supplies one canonical relation per reachable point.
The result is useful only when enough relations are collected to amortize that setup.

**State-based construction.** A second builder replaces the tuple census by a DP over reachable
partial sums, retaining one witness per state. It produces the identical key set and valid witnesses
on every cell, with fewer group additions at `m = 3` (for example `p = 1019`: 1,344 versus 2,534).
Per stored relation, the DP builder costs 2.00–3.15 group additions on the panel, against 8.00–22.00
for the direct per-target oracle. This is still a `|G|`-state construction, not a sub-state-space
algorithm, but it removes the full tuple enumeration from the batch setup.

**Rank control.** On prime-order fixtures, the stored decompositions were converted to relation rows
(using an independent direct log table only to assign the known right-hand sides) and reduced over
the subgroup order. Full rank was reached at `p = 101` (`m = 2,3`), `p = 251` (`m = 2`), and
`p = 1019` (`m = 2,3`). The `p = 251, m = 3` fixture supplied **zero usable rows** on its tiny box,
so table coverage is curve-dependent and the positive batch result is not a universal full-rank
claim. Raw outcomes are in `rank_panel`.

### Lead D — what would still be needed for a drastic cost reduction

The missing object is now precise: a **cheap predictor or shared structure that lowers work per
relation**, not merely a box with higher coverage. The next discriminating experiments are:

1. a coverage predictor trained on a pilot and evaluated on a large held-out panel, with selection
   cost included and a null model;
2. a batch table that also tracks relation independence/rank, so its low per-entry cost is shown to
   translate into usable relations rather than duplicates;
3. a table construction below the DP's `|G|`-state space — the exact point at
   which this batch route would become more than a constant-factor component gain. The DP builder
   already removes the full tuple census and is the measured baseline for that next step.

## 3. Evidence and reproduction

Native crate: `research/prime_pdp_relation_cost reduction_20261211/native/`.

```
cargo test --release   # 10/10 inherited arithmetic/oracle tests pass
cargo run --release    # all hard checks pass
```

Artifacts:

- `native/runs/raw-result.json` — `selection_panel`, `coverage_panel`, `holdout_panel`,
  `predictor_panel`, `tradeoff_panel`, `batch_panel`, and `rank_panel`, with explicit per-target
  counters and the table's rank outcomes;
- `native/runs/run-output-20261211.txt` — the complete console record;
- `pipeline.svg` — the visual summary.

The selection panel's transport control maps every tested dilated decomposition back to the
original target and checks equality. The held-out panel charges the complete pilot search and
records cases where the selected model fails to generalize (including a zero-coverage held-out
arm). The tradeoff panel reports both target coverage and total relation counts; the batch panel
checks every returned tuple by group re-addition. No external asymptotic paper is used.

## 4. Decision

- **No drastic single-target PDP cost reduction was found.** Box selection and cheap predictors change
  coverage, but their selection cost or flat per-relation cost prevents a cost reduction claim.
- **A batch table gives a measured 3–6× lower setup cost per stored relation on the toy panel;
  the state-based DP builder reaches 6.45× at `p = 1019, m = 3`.**
  This is a positive component result at batch scope, with setup and memory explicitly retained.
- The general prime-field relation-finding exponent is unchanged. The next work must either find a
  non-enumerative table construction or demonstrate a cheap, held-out predictor that lowers total
  work per relation.

## 5. Sources checked

KB revision `d47bbc4827ae4884b5df841f6110b2f2`, last_refresh 2026-11-20. Queries covered prime-field
PDP relation finding, root-finding baselines, and decomposition oracles. The direct prior-art
boundary was read from local committed records:

- `research/notes/index-calculus/RESEARCH_RESIDUAL_WALKS.md` §10.4–10.5 (the measured S3/S4 and
  meet-in-the-middle oracle costs);
- `docs/ml-dataset/PRIME-ROOT-CHAIN.md` (signed-prefix S3 root search and group-lift verification);
- `research/cuberoot_engine_mitm_20261208/README.md` (the generic six-sum reference);
- `papers/rootfinding-decomposition/README.md` (the direct-subtraction root-finding baseline and its
  scope limits).

The external asymptotic papers excluded by the request are not used as mechanisms or evidence here.
