# PKM auxiliary curve: the best (smoothest) auxiliary curve and its search cost

**Date:** 2026-12-19 · **Branch:** `opencode/pkm-aux-best-20261219` · **PR:** #8620 ·
**Protocol:** [`PROTOCOL.md`](PROTOCOL.md) (committed before any cell) ·
**Class:** construction/accounting measurement, `[pcc:unverified]`; no speed claim
vs rho, no exponent claim.

Closes the open item `HEUR-PF-PKM-AUX-CURVE-SEARCH` (evidence `none`; action:
*prove, or measure on a scaling family without censoring*). The 2026-12-18
answer recorded that PKM's auxiliary-curve search is size-match selection,
never smoothness optimisation; this measures the candidates on the scaling
family `p_k = 3·2^k+1` (`k = 8, 12, 18, 30` → `p = 769, 12289, 786433,
3221225473`), `t = 7`, bound `B = 13`, target smooth size `S₀ = 128 = 2⁷`.

## Verdicts

| Question | Verdict | Class |
|:--|:--|:--|
| **P1** `z2xz8` vs `any` `2^t` draw | **supported**: mean curves tried ratio `z2xz8/any` = 0.172, 0.095, 0.280, 0.169 (all ≤ 1/3; target ≤ 1/3) | measured |
| **P2** CM Method 2 is smoothness-best | **supported literally, but the literal measure is not cyclic** — the best CM `smooth_part` (the smooth part of the *order*) is `p−1` at 3 of 4 primes and exceeds Method 1's best `S` at all 4; the group is not cyclic. Refined to the cyclic subgroup (the object PKM needs): CM is best at 3 of 4 primes, **Method 1 wins at p = 12289** (cyclic S 728 vs CM 338) | measured |
| **P3** supersingular boundary | **supported**: at control `p = 14680063 ≡ 3 (mod 4)`, `y²=x³+x` has `#E = p+1 = 7·2²¹`; a point of exact order `2⁷` is found at `x = 3` (2 points tried). Not applicable at `p_k ≡ 1 (mod 4)` | measured |

## 1. The `2^t` tower draw (t = 7, 16 seeds each)

| p | family | mean tried | median | min | max | mean search_gae | mean wall_ms |
|---:|:--|---:|---:|---:|---:|---:|---:|
| 769 | any | 97.6 | 62 | 19 | 336 | 1,069 | 0 |
| 769 | z2xz8 | 16.8 | 8 | 1 | 62 | 589 | 0 |
| 12289 | any | 107.7 | 82 | 10 | 292 | 2,265 | 1 |
| 12289 | z2xz8 | 10.2 | 10 | 1 | 21 | 366 | 0 |
| 786433 | any | 71.6 | 50 | 8 | 287 | 2,826 | 0 |
| 786433 | z2xz8 | 20.1 | 18 | 1 | 54 | 1,427 | 0 |
| 3221225473 | any | 88.9 | 42 | 3 | 269 | 12,940 | 1 |
| 3221225473 | z2xz8 | 15.0 | 10 | 1 | 55 | 5,582 | 1 |

The `X₁(2,8)` family cuts the mean curves tried by 3.6–10.5× — consistent with
the Haar gain ≈ `2³` measured at `p = 14680063` (4.8–13×, README
`pkm_aux_seed_panel_20261101`). Seed spread is 2–3 orders of magnitude
(single seeds must not be quoted; the 16-seed mean is the instrument).

## 2. Smooth Method 1 (bound 13, S₀ = 128, seeds 1..16)

| p | mean tried | median | min | max | min S | max S | best curve (a, b, order) | degrees | tried |
|---:|---:|---:|---:|---:|---:|---:|---|---|---:|
| 769 | 6.8 | 6 | 1 | 24 | 150 | 784 | (715, 509, 784) | [2,2,2,2,7,7] | 1 |
| 12289 | 10.1 | 9 | 1 | 22 | 128 | 728 | (9650, 8638, 12376) | [2,2,2,7,13] | 16 |
| 786433 | 5.3 | 4 | 1 | 16 | 128 | 1375 | (464821, 273805, 785125) | [5,5,5,11] | 3 |
| 3221225473 | 7.1 | 6 | 1 | 18 | 143 | 1404 | (1772406185, 464459466, 3221167716) | [2,2,3,3,3,13] | 10 |

Method 1 is cheap and flat in `p` at this fixed `S₀` (mean 5–10 curves tried;
no growth visible over 24 bits of `p`), and its returned `S` is checked cyclic
(`search_aux` verifies the exact order on a random point).

## 3. Method 2 CM curves (class-number-1, bound 13)

### 3a. Literal `smooth_part` of the order (what the CLI prints)

| p | #CM curves | best `smooth_part` | D | order | curve (a,b) |
|---:|---:|---:|---:|---:|---|
| 769 | 22 | 819 | −3 | 819 | (0, 129) |
| 12289 | 24 | 12288 | −3 | 12288 | (0, 4737) |
| 786433 | 30 | 786432 | −3 | 786432 | (0, 709212) |
| 3221225473 | 28 | 3221225472 | −3 | 3221225472 | (0, 1364496334) |

The best-smooth order at 12289/786433/3221225473 is `p−1 = 3·2^k` (the
`j = 0` curve, `D = −3`): fully 13-smooth. **But `smooth_part` is the smooth
part of `#E'`, not the order of a cyclic subgroup.** Sampling the exponent
(`cyclic_check.py`) shows these groups are not cyclic: e.g. at
`p = 3221225473` the exponent is `98304 = 3·2¹⁵`, not `3221225472 = 3·2³⁰`.

### 3b. Cyclic refinement — the usable "best" (what PKM's `G = ⟨Q⟩` needs)

`cyclic_check.py`: for every CM curve, sampled group exponent (60 random
points), 13-smooth part of the exponent, and an **explicit point of exact
order S** verified (`S·Q = O`, `(S/q)·Q ≠ O` for every prime q | S):

| p | best cyclic S | curve (D, a, b) | order | exponent (sampled) | degrees | exact-order point |
|---:|---:|---|---:|---:|---|---|
| 769 | 819 | D=−27, (527, 124) | 819 | 819 (cyclic) | 3²·7·13 | verified |
| 12289 | 338 | D=−4, (10055, 0) | 12506 | 12506 | 2·13² | verified |
| 786433 | 1536 | D=−3, (0, 709212) / D=−12 twin | 786432 | 1536 | 2⁹·3 | verified |
| 3221225473 | 98304 | D=−3, (0, 1364496334) / D=−12 twin | 3221225472 | 98304 | 2¹⁵·3 | verified |

Cyclic-aware comparison with Method 1's best 16-seed S:

| p | CM best cyclic S | Method 1 best S | winner |
|---:|---:|---:|:--|
| 769 | 819 | 784 | CM |
| 12289 | 338 | **728** | **Method 1** |
| 786433 | 1536 | 1375 | CM |
| 3221225473 | 98304 | 1404 | CM |

So with the cyclic requirement enforced, CM (Method 2) is best at 3 of 4
primes and Method 1 is best at `p = 12289`.

### 3c. Tower builds (`pkm-smooth-tower cm --min-size 128`)

`cm_aux_from` picks the first qualifying CM curve and the smallest prefix of
its smooth degrees reaching `S₀`; `isogeny_tower_on` + `verify` then check
the Vélu tower (`|V| = S`, `L = c` on all of `V`):

| p | tower | S | degrees | verified |
|---:|---|---:|---|---|
| 769 | **FAILED** `no R' with 2R' ∉ G` | — | — | — |
| 12289 | built | 338 | [2, 13, 13] | true |
| 786433 | built | 637 | [7, 7, 13] | true |
| 3221225473 | built | 130 | [2, 5, 13] | true |

At `p = 769` the first cyclic-capable qualifying CM curve has `S = n = 819`
(whole group) — no `R'` with `2R' ∉ G` exists; this is a real limitation of
the first-qualifying selection, not an absence of CM curves (the D=−27
cyclic-819 curve is exactly that curve; another CM curve with a smaller `S`
prefix could be used — not built here).

## 4. Supersingular control (p = 14680063, ≡ 3 mod 4)

`#E(y² = x³ + x) = p+1 = 14680064 = 7·2²¹` (`v₂ = 21`). A point of exact order
`2⁷` was found at `x = 3` (2 points tried: `x = 1` gave a `2²`-order point,
`x = 3` gave `2²¹`). At the scaling family
`p_k ≡ 1 (mod 4)` the j=1728 curve is ordinary, so this shortcut does not
apply (boundary condition recorded).

## Answer: the best auxiliary curve

At the frozen cell prime `p = 3221225473`, the best auxiliary curve found by
the two smooth constructions is the CM `j = 0` curve

```
E': y² = x³ + 1364496334  over F_3221225473   (D = -3)
#E' = 3221225472 = 3·2^30,   group exponent 98304 = 3·2^15
cyclic subgroup S = 98304 = 2^15 · 3   (explicit point of exact order verified)
```

with **zero random-search curves tried** (CM enumeration is deterministic) and
`|V| = S = 98304` for the bound-13 factor base — versus Method 1's best
16-seed `S = 1404` at ~7 curves tried and `t=7` `z2xz8`'s `S = 128` at mean 15
curves tried (mean search 5,582 GAE). The `D = −12` curve twin has the same
cyclic capacity. The smooth part of the order is *not* usable as-is: the
`j = 0` group is not cyclic (`3·2^30` vs exponent `3·2^15`).

## Limits / open threads

- The cyclic refinement is a post-hoc diagnostic of the pre-registered P2;
  the literal P2 (order smooth part) is supported, the cyclic-aware verdict
  is mixed (3/4 CM).
- Whether a smoother auxiliary curve changes the F4 solving degree `D` of the
  tower system is **not tested** here (the open "smoother auxiliary-curve
  map" question of `research/projective_chain_f4_20261128/RESULTS_EXTENSION.md`).
- Only bound 13, `t = 7`, and seeds 1..16 / 0..15; larger `S` could be reached
  with more Method 1 seeds or other bounds.
- The p=769 `cm --min-size 128` failure is a selection-order limitation of
  `cm_aux_from`, not a mathematical obstruction (an explicit cyclic S=819
  point exists).

## Reproduce

```sh
# build (worktree target):
cargo build --release --example pkm_aux_seed_panel --bin pkm-smooth-tower --bin pkm-aux-search
python3 research/pkm_aux_best_20261219/run.py            # writes data/
python3 research/pkm_aux_best_20261219/cyclic_check.py   # cyclic refinement
python3 research/pkm_aux_best_20261219/summarize.py      # tables above
```

Artifacts: `data/panel_<p>_<family>.jsonl` (2^t), `data/smooth_<p>.jsonl`,
`data/cm_list_<p>.json`, `data/cm_<p>.json`, `data/ss_control.json`,
`data/best_cyclic_curves.json`.