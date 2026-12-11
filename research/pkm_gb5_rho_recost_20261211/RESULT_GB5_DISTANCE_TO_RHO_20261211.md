# GB-5 — `pkm-semaev` vs `rho.negation`, best engine, distance to rho

**Date:** 2026-12-11 · **Branch:** crypto `claude/gb5-pkm-rho-recost-20261211` ·
**PR:** isogeny-labs/crypto#7828 · **Status:** measured, replay-audited.

## Verdict

Re-costing `pkm-semaev` against the matched Pollard-rho reference with its best
engine, over a ladder of small prime curves, every arm **completing a full solve**
(`[k]G = Q` checked by the harness) and every record replay-audited:

- **`pkm-semaev` costs more than `rho.negation` at every curve across the entire
  §5a band.** The native `ecbench band` ranks 20/20 curves `rho < grid` and 20/20
  `rho < resgcd_hn` — the order holds at every weight (0, 0.1, 1 GAE/op).
- **Best engine = enumeration (`grid`).** `grid` vs `resgcd_hn` is *unresolved* at
  every curve (equal at w=0, `grid` strictly cheaper once the oracle work is
  priced) — so `grid` is never worse. `resgcd+half+ntt` overtakes the grid only
  near t≈14 (merged `RES-pkm-ecbench-resgcd-m3-scaling-20261210`; ~4–6 h/call,
  durable-host-blocked). The whole **Gröbner** family (the GB-1..GB-4 axis,
  tower-F4 included) loses to enumeration for this decomposition, so **GB-5's
  verdict holds independent of the GB-4 Gröbner-engine sweep.**
- **The distance to rho grows once the oracle is priced.** pkm-semaev's cost is
  almost entirely its oracle's field-multiplications, which the counted unit
  leaves unpriced; rho's cost is priced group-operations. The finite ladder shows
  this growth but does **not** identify an asymptotic exponent (see Caveats).

## Distance to rho (geomean over 5 curves per size)

| bits | log2 r | w=0 (oracle free) | w=0.1 GAE/op | w=1 GAE/op |
|-----:|-------:|------------------:|-------------:|-----------:|
| 14 | ~13.5 | 13.3× | 1,183× | 5,908× |
| 16 | ~15.4 | 4.6× | 1,555× | 7,496× |
| 18 | ~17.7 | 4.4× | 7,966× | 31,162× |
| 20 | ~19.6 | 5.1× | 44,261× | 168,382× |

(`grid` arm; `resgcd_hn` equals `grid` at w=0 and is larger at w>0: 48,725× at
b14 to 1,063,066× at b20 at w=1.)

- **At w=0**, where pkm-semaev's oracle field-mults are given away free, it still
  costs 2.5–43× rho per curve (4–13× by size) in priced group-operations alone.
- **At w=1**, the priced distance **grows ~28.5× from 14→20 bit** (5.9k → 168k)
  as the enumeration is priced. This is finite priced-cost growth, not a measured
  asymptotic exponent: the endpoint log-log slope of the ratio against r is 0.812
  (a pure r^{1/6} ratio would grow only ~1.99× across this ladder), and t varies
  across the cells (5, 5, 6, 7), so the six-bit ladder does **not** identify the
  exponent. The growth is consistent with pkm-semaev's p^{2/3+o(1)} per-target
  cost sitting above rho's p^{1/2}, but does not measure it (see Caveats). The w=0 column does not grow (it omits the oracle, which is the
  part that scales); it is a lower bound the harness marks `lower bound: yes`.

## Why: the cost is unpriced oracle work

| arm | unpriced native ops (14→20 bit) | charged GAE |
|:--|--:|--:|
| `grid` (pkm-semaev) | 1,691,212 → 602,867,682 | 1,353–7,768 |
| `rho.negation` | 60 → 5,245 | 94–1,988 |

`grid`'s unpriced enumeration field-mults are 10⁴–10⁵× rho's unpriced
canonicalisations and grow 357× over the ladder (rho's grow 87×). At w=1 that
603 M-op term dominates everything, which is the whole distance.

## Method

Native `ecbench` only (no Rust change; the lab's native-tool routing rule).
`ic.pipeline` → `solve_ic_prime` builds the same `ic_framework::pkm_semaev`
oracle as `ic bench`. Arms on SHA-pinned, interleaved workloads: `rho`
(`rho.negation`, floor); `grid` (`oracle=pkm-semaev:m=3,engine=exhaustive`);
`resgcd_hn` (`engine=resgcd,gcd=half,mul=ntt`). Factor base
`prime-isogeny:t≈bits/3`; `prime_search` at 14/16/18/20 bits × 5 seeds,
`solver_budget_seconds=0` (deterministic, replayable). Tools: `run`,
`verify --replay-all`, `band --weights 0,0.1,1 --ranks`, `table`, `compare`.

## Caveats

- **Pre-asymptotic.** Every cell is below the calibrated range (log2 r < 2^25);
  the harness marks each row "S has not reached its constant," and fixed set-up is
  12–63% of rho's S. The w=0 distances are noisy (|V| varies per seed: the per-
  curve w=0 distance spans 2.5–43×). The *priced* (w=1) growth with size is the
  stable signal, read as finite priced-cost growth, not as an identified exponent.
- **Large t blocked.** t≈14, where resgcd+half+ntt overtakes the grid, is
  hours/call — durable-host-unreachable from this session; those rows stand on the
  merged snapshot, not re-measured here.
- **`ecbench trend` not fitted:** it needs per-curve ci95 (multi-round); this
  single-round design yields none, so the per-size geomean table above is the
  trend evidence.
- **KB-first:** `research-kb` MCP not connected this session (as in GB-3);
  fallback = GB-3's prior-art pass, the deep-research report (every prime-field IC
  arm stays above matched rho), and the merged RES-pkm records.
- **Order, controls, seeds (independent audit, aburan28, 2026-12-11).** All 20
  workloads run the three arms in one fixed order (rho, grid, resgcd_hn), round 0,
  interleaved but **not** counterbalanced, with no A/A arm, `allow_busy=true` and
  no CPU pinning. The comparison here rests only on the **counted, deterministic
  operation counts** (replay-identical, 15/15 per cell), which this does not
  affect; it does mean no wall-timing may be attributed to the arms, so wall
  numbers stay descriptive. The 5-seed panel (101–505) is reused across the four
  sizes, so the cells are not independent cross-size draws, and the plan alone is
  not itself evidence of solver-side isolation between arms. No M31 / GF(2^m) cell is
  included (prior non-M31 evidence only), and no source-exact rebuild/replay was
  performed in this session. For any prospective *timing* claim, a predeclared
  counterbalanced order, an A/A arm, an independent per-size seed panel and
  isolation evidence under `experiment-seeds/v1` would be required.

## Scope

Diagnostic distance-to-rho report, **not** a leaderboard/benchmark row (no cell
crosses below rho; one that did would enter the validation gate). Not a GB-4
substitute.

## Provenance

- ecbench binary SHA-256 `7025df2570c70dd64a4e29ab20b6919846c54a0c5318b27da938a8d971bbf154`.
- crypto branch `claude/gb5-pkm-rho-recost-20261211`.
- Evidence: `sessions/cell_b{14,16,18,20}_t{5,5,6,7}/` (session.json, records.jsonl,
  spec.json, plan.json, host.json, replay_receipt.json — every cell
  `verify --replay-all`: 15/15 identical, 0 problems), `band.json`, `band.md`,
  `table.md`, `analysis.json`, `distance_to_rho.png`.
