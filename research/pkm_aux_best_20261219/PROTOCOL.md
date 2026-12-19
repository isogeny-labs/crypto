# PKM auxiliary curve: the best (smoothest) auxiliary curve and its search cost

**Date:** 2026-12-19 · **Branch:** `opencode/pkm-aux-best-20261219` (PR #8620) ·
**Status:** pre-registered before any measured cell.

## Question

For PKM's isogeny-tower factor base at a fixed prime `p` — an auxiliary curve
`E'/F_p` carrying a cyclic rational subgroup `G = ⟨Q⟩` of order `S = ∏ q_j`
(small prime degrees `q_j`), the factor base `V = x(R' + G)`, `|V| = S` — which
auxiliary-curve construction gives the **best** curve (largest smooth part,
cheapest to find, smallest degrees), and what does finding it cost?

This closes the open item `HEUR-PF-PKM-AUX-CURVE-SEARCH` (*"Cost of finding
PKM's auxiliary curve"*, evidence `none`; action: *prove, or measure on a
scaling family without censoring*). The 2026-12-18 answer recorded that PKM's
auxiliary-curve search is size-match selection, never smoothness optimisation,
and that the smoother auxiliary-curve question is open. We measure it.

## Scaling family and parameters

`p_k = 3·2^k + 1` (prime, `p ≡ 1 mod 4`), the PKM cell family:

| k | p |
|---:|---:|
| 8 | 769 |
| 12 | 12289 |
| 18 | 786433 |
| 30 | 3221225473 |

(`786433` is the pilot prime; `3221225473` is the frozen `m = 3, N = 21` cell
prime.) All four are `≡ 1 mod 4`, so the supersingular `y² = x³ + x` shortcut
does not apply to the family; control prime `p = 14680063 = 7·2²¹ − 1 ≡ 3 mod 4`
tests the boundary where it does.

Fixed parameters (frozen here, before measuring):

- **2^t tower height** `t = 7` (`N = 21` at `m = 3`: the frozen cell height),
  seeds `0 … 15` per family.
- **smooth-search bound** `B = 13`, **target smooth-part size** `S₀ = 128 = 2⁷`
  (the frozen cell's `|V| = 2⁷`; feasible at every `p_k`, since `128 ≤ p/4`
  for `p ≥ 769`).
- **Method 1 seeds** `1 … 16`, `max-curves 100000`.
- **CM Method 2**: the class-number-1 CM orders for the given `p`, bound `B = 13`.

## Arms

| arm | construction | tool |
|:--|:--|:--|
| `2t-any` | classic `2^t` ordinary draw: random `E'` until `2^t \| #E'` and a point of order `2^t` (`AuxFamily::Any`) | `pkm_aux_seed_panel --family any` |
| `2t-z2xz8` | the `X₁(2,8)` family (`AuxFamily::Z2xZ8`) | `pkm_aux_seed_panel --family z2xz8` |
| `smooth-m1` | Method 1: random `E'` until the `B`-smooth cyclic part reaches `S₀`, degrees from the factorisation | `pkm-smooth-tower search` |
| `cm-m2` | Method 2: the class-number-1 CM curves of `F_p` (13 orders in which `p` splits) | `pkm-smooth-tower cm` |
| `ss-control` | supersingular `y²=x³+x` at `p ≡ 3 (mod 4)`: `#E = p+1`, first-draw order-`2^t` point | `pkm-aux-search supersingular-j1728` (P-192) / arithmetic for the control prime |

## Measured quantities (per arm, per p, per seed — no censoring)

Every attempted draw/curve is reported, not only successes.

- `curves_tried` (and `orders_failed`), group-operation counts (`search_gae`,
  `count_gae`, `build_gae`), wall time;
- the discovered curve `E'` (a, b, order) and its **smooth part** `S` with the
  degree multiset;
- for `2^t` arms: the reached `aux_order`, `curves_tried`, GAE;
- verification: the chosen/best curve's Vélu tower `V` satisfies `|V| = S`,
  `L(x) = c` on all of `V`, and no other root below the bound
  (`pkm-smooth-tower` `verify()`; `isogeny_tower` checks).

## "Best" criterion (frozen)

Ordered: (1) largest achievable `B`-smooth part `S` (√ a qualifying curve with
`S ≥ S₀`); (2) among those, fewest curves tried; (3) smallest maximum degree
in the chain. "Best construction" = smallest curves-tried (median over seeds)
to a qualifying curve; separately the best smooth part any construction finds
within its budget.

## Pre-registered predictions (falsifiable)

- **P1 (family gain)**: at every `p_k`, the `z2xz8` `2^t` draw has mean
  `curves_tried` ≤ 1/3 that of `any` (the Haar-model gain is ≈ 8×, and the
  2026-11-01 panel at `p = 14680063` measured 4.8–13×).
- **P2 (CM is smoothness-best)**: at every `p_k`, some CM curve has smooth
  part `≥ S₀` with zero random-search curves tried, and the best CM smooth
  part exceeds the best Method 1 smooth part found within 16 seeds.
- **P3 (supersingular boundary)**: at the `p ≡ 3 (mod 4)` control prime, the
  supersingular `y²=x³+x` gives a point of order `2^t` from the first draw
  with `v₂(p+1) ≥ t` (so the ordinary search is dominated there); it does not
  apply at the `p_k ≡ 1 (mod 4)` family.

A prediction refuted is reported as refuted; infeasible cells are recorded as
gaps with the exact resource that failed.

## Verdicts and reproduction

- Row-level JSONL under `research/pkm_aux_best_20261219/data/`; commands in
  `run.sh`; deterministic in `(p, family, t, seed, bound, S₀)`.
- Report: `REPORT.md` (and the session-log entry `docs/session-logs/2026-12-19.md`).
- All numbers `[pcc:unverified]` unless exact; no speed claim vs rho; this is a
  construction/accounting measurement.
