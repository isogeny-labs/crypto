# Smoother auxiliary curve for F4 + rootfind oracle on the same factor base

**Date:** 2026-12-19 · **Branch:** `opencode/pkm-smooth-f4-20261219` · **PR:** #8626 ·
**Protocol:** [`PROTOCOL.md`](PROTOCOL.md) (frozen before any cell) ·
**Class:** solver/decomposition stage diagnostic, `[pcc:unverified]`; no
pipeline price, no exponent claim.

## Verdicts

| Question | Verdict | Class |
|:--|:--|:--|
| **P1** smoother chain is U-shaped in F4 body | **refuted as stated / partial**: `n_vars` 20→14→12→8→8→6 and `D` 6→7→9→12→15→18 are monotone (not U-shaped); but F4 **work** (`field_ops`) has an interior minimum at B=11 (7.8·10¹⁰) and the 2-power chain B=2 is worst (timed out at 120 s, 8.3·10¹¹ multiply-adds) | measured |
| **P2** rootfind bound | **supported**: `rootfind-floor m=2` charges exactly `2·fb_columns` additions at most per target in every row (1066/533, 978/489, 986/493, 1020/510, 1094/547, 1010/505); all witnesses verify exactly by group addition; hit rate 19–50% over 16 random targets | measured |
| **P3** rootfind vs F4 cost | **supported**: F4 `field_ops` / rootfind charged additions = **7.1·10⁷ – 7.8·10⁸** on the same base (far above the 10× threshold) | measured |

## Setup

`prime_instance_for(20, 1)` (bench-20bit): `p = 1048291`, `y² = x³ + x + 11`,
generator `(1, 123004)`, prime order `r = 1046999`. `m = 2`, `xr = 777777`,
F4 Grevlex `degree_bound = 24`, budget 120 s; rootfind targets
`T_j = [k_j]G` for 16 deterministic scalars.

## Results

| degrees | S | n0 | vars | D | max cols | steps | inconsistent | timed out | F4 field_ops | F4 wall s | aux tried | fb cols | rf hits/16 | rf adds max | rf adds total | witness ok |
|:--|---:|---:|---:|---:|---:|---:|:--:|:--:|---:|---:|---:|---:|---:|---:|---:|:--:|
| 2,2,2,2,2,2,2,2,2,2 | 1024 | 10 | 20 | 6 | 61680 | 27 | false | **true** | 833,067,135,167 | 124.9 | 1815 | 533 | 6 | 1066 | 12122 | true |
| 2,2,3,3,3,3,3 | 972 | 7 | 14 | 7 | 28853 | 33 | true | false | 323,419,906,008 | 39.9 | 621 | 489 | 6 | 978 | 11064 | true |
| 2,2,2,5,5,5 | 1000 | 6 | 12 | 9 | 43925 | 43 | true | false | 137,837,101,779 | 24.3 | 2481 | 493 | 5 | 986 | 12197 | true |
| 3,7,7,7 | 1029 | 4 | 8 | 12 | 43832 | 61 | false | false | 119,734,645,073 | 23.4 | 1059 | 510 | 3 | 1020 | 14491 | true |
| 3,3,11,11 | 1089 | 4 | 8 | 15 | 80981 | 52 | true | false | 78,146,452,753 | 30.5 | 913 | 547 | 6 | 1094 | 13301 | true |
| 7,11,13 | 1001 | 3 | 6 | 18 | 52030 | 55 | true | false | 93,418,713,251 | 25.4 | 155 | 505 | 8 | 1010 | 10910 | true |

(Variables and solving degree climb monotonically as the chain gets smoother;
the F4 multiply-add work is minimised at B = 11; the 2-power chain B = 2 is
the worst — it did not finish within the 120 s budget and its used-work
counter is the largest.) `zero_dim = true` in every row; `pairs_above_bound
= 0` everywhere. Auxiliary-curve search counts drop with smoother chains
(1815 → 155) as in the B ladder.

## Reading

- A smoother (mixed-degree) auxiliary curve trades fewer variables for a
  higher solving degree per equation. The work (`field_ops`) still bottoms at
  an interior `B = 11` on this instance, but the U-shape predicted for the
  *body size* is not there: `n_vars` and `D` are monotone in `B`.
- Our rootfind oracle on the same factor base is **7–8 orders of magnitude
  cheaper in charged work** than F4 for `m = 2` (adds ~ `10³` against F4
  multiply-adds ~ `10¹¹`), with exact witnesses. On this base and `m = 2`,
  the smoother auxiliary curve is an F4-only lever — the rootfind oracle
  does not need it (its cost follows the number of base columns, not the
  chain degrees).
- Rootfind hit rates vary with the base (19–50% over 16 targets); the
  charged additions are bounded by `2·fb_columns` regardless of the chain.

## Reproduce

```sh
cargo build --release --example pkm_smooth_f4_rootfind
bash research/pkm_smooth_f4_rootfind_20261219/run.sh   # writes data/rows.jsonl
```

Artifacts: `data/rows.jsonl` (one JSON object per chain, fields above).