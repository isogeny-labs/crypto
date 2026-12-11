# GB-5 — re-cost `pkm-semaev` vs `rho.negation` with the best engine; distance to rho

Workspace ACTIVE item GB-5 of the "Faster Gröbner bases for the lab's F_p
systems" program (GB-1 froze the system set, GB-2 built the f4_fp/msolve
reference table, GB-3 produced leads L1–L5, GB-4 tests each lead — unowned).
GB-5 takes the best pkm-semaev engine and re-costs it against the matched
Pollard-rho reference, reporting each row's **distance to rho** (the §5a band),
per the success criterion (distance remaining, not a pass/fail gate).

## What "best engine" means here

pkm-semaev decomposes a target over a factor base and solves the resulting
Semaev system. Three engine families have been measured in this lab:

- **Enumeration** (`engine=exhaustive`, the "grid"): the practical floor at the
  small factor bases IC uses. RES-pkm-aux-curve-isogeny-20261123: "no solver
  beats enumeration by more than a constant."
- **Resultant-GCD** (`engine=resgcd[,gcd=half][,mul=ntt]`): the asymptotic best;
  half-GCD + multi-prime NTT overtake the grid only near t≈14 (merged
  RES-pkm-ecbench-resgcd-m3-scaling-20261210; one oracle call there is ~4–6 h,
  durable-host-blocked).
- **Gröbner** (`f4_fp`, `f4_fp_tower`, msolve — the GB-1..GB-4 axis): tower-F4
  (L1) is the best Gröbner engine, but the whole Gröbner family still loses to
  enumeration for this decomposition. **So the GB leads L1–L5 make the Gröbner
  solver faster without changing pkm-semaev's best-engine choice or its
  distance to rho.** GB-5's verdict therefore holds regardless of GB-4.

At the field sizes that complete locally, enumeration (grid) is the best engine;
resgcd+half+ntt is carried as a secondary to confirm it is not better here and
to point at the large-t regime (blocked).

## Design

Matched ecbench comparison on a ladder of small prime curves. Every arm
**completes a full verified solve** (recovers [k]G = Q; the harness checks it),
so total counted cost is comparable — unlike the merged diagnostic sweep, which
capped the ic arms with `max_trials` to measure per-call cost only.

- **Arms** (same SHA-pinned workloads, interleaved):
  - `rho` — `rho.negation` (reference / floor).
  - `grid` — `ic.pipeline`, `oracle=pkm-semaev:m=3,engine=exhaustive` (best engine here).
  - `resgcd_hn` — `ic.pipeline`, `oracle=pkm-semaev:m=3,engine=resgcd,gcd=half,mul=ntt` (asymptotic best; secondary).
- **Factor base** `prime-isogeny:t=T,seed=0,aux=ordinary`, T ≈ bits/3 (IC-optimal |V| ~ p^{1/3}).
- **Curves** `prime_search` at 14, 16, 18, 20 bits (add 22 if it completes under
  budget), ≥3 seeds per size for the trend fit, 1–2 targets each.
- **Completion** `solver_budget_seconds=0` (no wall budget → deterministic,
  replayable) with `max_trials` set high enough to complete.

## Measurement (native tools only — verified-tooling rule)

1. `ecbench run` → verified complete solves.
2. `ecbench verify --dir … --replay-all` → replay certificate (every cell identical, 0 problems).
3. `ecbench band` → the §5a band: each arm's unpriced native work charged at
   each weight (0, 0.1, 1 GAE/op), pairs ranked only where the order holds at
   every weight. The crux: grid's dominant `solver_F_p_multiplications_(grid)_uncharged`
   is unpriced at w=0 and fully priced at w=1, so the distance to rho grows
   sharply across the band while rho (≈30 unpriced canonicalisations) barely moves.
4. `ecbench table` → mean S per arm, ratio to the floor and to the rho reference.
5. `ecbench trend` → how the paired distance-to-rho ratio moves across curves
   (ln ratio vs ln r, ln n) = the exponent gap.
6. `ecbench amortize` → the multi-target window vs batch rho.

## Expected / falsifiable

Prior (merged + smoke, 14-bit): grid completes at S≈18.8 vs rho S≈1.1 at w=0
(~17× distance). Prediction: distance to rho is > 1 at every size and weight and
**grows with field size** (pkm-semaev's p^{2/3+o(1)} per target above rho's
p^{1/2}), and grows further from w=0 to w=1 as the enumeration mults are priced.
**Falsifier:** any runnable cell where a pkm-semaev engine's S ≤ rho's across the
whole §5a band — would be a genuine IC-beats-rho row (none expected).

## Scope / limits

- Diagnostic distance-to-rho report, **not** a leaderboard/benchmark row unless a
  cell crosses below rho (none expected); if one did it would enter the
  validation gate. Not a GB-4 substitute (GB-4 is the Gröbner-engine sweep).
- Large t (≈14, where resgcd+half+ntt overtakes the grid) is hours/call —
  durable-host-blocked from this session; those rows stand on the merged
  snapshot, not re-measured here.
- KB-first: `research-kb` MCP not connected this session (as in GB-3); fallback =
  GB-3's prior-art pass, the deep-research report ("no prime-field IC arm beats
  matched rho"), and the merged RES-pkm-velu-resgcd / RES-pkm-ecbench records.
