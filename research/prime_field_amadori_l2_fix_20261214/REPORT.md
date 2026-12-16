# Amadori lead L2 — divisor-solver instrument fix and rerun (EXP-AMO-L2)

Protocol (frozen, unchanged): `research/prime_field_amadori_leads_20261214/experiments/EXP-AMO-L2-PROTOCOL.md`.
Instrument: `research/prime_field_amadori_leads_run_20261214/native/src/bin/amo_l2.rs`
(at `73b97a0cf31a7feeb89b5ebc266bb157e8d136f7` before the fix).
Everything below is a local exact computation on the three toy cells and is `[pcc:unverified]`.

## 1. The defect

The instrument records `F_V mod M != 0` at a `(g,s,t)` whose quartic vanishes on four
abscissae of `V`. That cannot happen for a monic quartic dividing a squarefree `F_V`, so
the recorded remainder system, not the check, was wrong.

**Evidence (cell `T101`, seed 0, tuple `(g,s,t) = (35,0,33)`, roots 6, 39, 99, 71).**
With `p = 101`, `a = 59`, `b = 6`, `g^2 = 13`:

- the instrument's own coefficient list of `M` was `[m0..m4] = [1, 41, 53, 0, 1]`, i.e.
  `X^3` coefficient `2s = 0` and `X^2` coefficient `53`;
- the product of the four linear factors is `X^4 - e1 X^3 + e2 X^2 - ...` with
  `e1 = 6+39+99+71 = 13` and `e2 = 66`;
- with the instrument's coefficient list its `M` evaluated to
  `[17, 35, 46, 92] != 0` at the four roots while `F_V` evaluated to `[0,0,0,0]`
  there, so that `M` does not divide `F_V`.

So the solver's quartic was not the norm. In `remainder()` the coefficients were built as
`m2 = s^2 + 2t - g^2` and `m3 = 2s`. The norm

`M(X) = (X^2 + sX + t)^2 - g^2 (X^3 + aX + b)`

has coefficients `t^2 - g^2 b`, `2st - g^2 a`, `s^2 + 2t`, `2s - g^2`, `1`. The `-g^2 X^3`
term had been written into the `X^2` slot. The unit test
`symbolic_remainder_matches_numeric_division` repeated the same wrong list in its
"numeric division" half, so it compared the system with itself and passed. The stale
`numeric_check` records were also copied into every cell by thread-local counters that
were never reset.

**Fix** (`amo_l2.rs`): `m2 = s^2 + 2t`, `m3 = 2s - g^2` in `remainder()` and in the two
numeric copies (probe record and unit test); thread-local diagnostics reset per cell; the
unit test now also checks the built quartic against the elementary symmetric values of
its own roots; the oracle set is stored in sorted abscissa order (the comparison
previously read `false` for an ordering reason only).

## 2. Fix proven on the smallest cell (`T101`, seed 0)

| quantity | before | after |
|:--|--:|--:|
| `(g,s,t)` solutions of the system | 8 | 282 |
| oracle zero-sum tuples | 141 | 141 |
| L2 four-root tuples equal to the oracle | no (0 of 141) | yes (141 = 141, 0 missing, 0 extra) |
| oracle parabolas annihilating the remainder equations | 0 of 141 | 141 of 141 |
| numeric `F_V mod M` at the recorded tuple | `[18,80,23,71]` | `[0,0,0,0]` |
| cross-part subset = Split4 = Expanded4 sets | no (0) | yes (16 = 16 = 16) |

Every oracle tuple gives two solutions `(g,s,t)`: the function and its negative. The
unfixed binary rerun on this branch reproduces the committed 2026-12-14 records
byte for byte (`before/L2/`).

## 3. Rerun on the protocol's cells

Command (one thread): `exp compute -- env RAYON_NUM_THREADS=1 target/release/amo_l2 <out>`
from the worktree root, output `L2/`. Cells: `T101`, `T211`, `T1009`, seeds 0, 1, 2.
No timeout on any cell. Raw records: `L2/T*-rep*.json`, `L2/summary.json`.

| cell | seed | solutions | L2 tuples | oracle | missing | extra | cross-part L2 | Split4 = Exp4 sets | informative / B=0 | L2 mults | Split4 mults | Exp4 mults | L2 / best native |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| T101 | 0 | 282 | 141 | 141 | 0 | 0 | 16 | 16 | 140 / 1 | 801,975,278 | 3,065,864 | 11,618,328 | 261.58x |
| T101 | 1 | 318 | 159 | 159 | 0 | 0 | 19 | 19 | 158 / 1 | 869,600,177 | 3,131,019 | 11,630,989 | 277.74x |
| T101 | 2 | 292 | 146 | 146 | 0 | 0 | 18 | 18 | 144 / 2 | 813,234,521 | 3,114,907 | 7,751,322 | 261.08x |
| T211 | 0 | 124 | 62 | 62 | 0 | 0 | 6 | 6 | 62 / 0 | 646,585,286 | 2,937,040 | 11,703,380 | 220.15x |
| T211 | 1 | 114 | 57 | 57 | 0 | 0 | 6 | 6 | 57 / 0 | 639,060,729 | 2,938,471 | 11,695,885 | 217.48x |
| T211 | 2 | 124 | 62 | 62 | 0 | 0 | 5 | 5 | 62 / 0 | 646,770,867 | 2,919,964 | 11,696,627 | 221.50x |
| T1009 | 0 | 48 | 24 | 24 | 0 | 0 | 4 | 4 | 24 / 0 | 586,770,922 | 2,939,893 | 11,739,786 | 199.59x |
| T1009 | 1 | 22 | 11 | 11 | 0 | 0 | 2 | 2 | 11 / 0 | 570,102,422 | 2,921,801 | 11,744,276 | 195.12x |
| T1009 | 2 | 26 | 13 | 13 | 0 | 0 | 2 | 2 | 13 / 0 | 572,504,492 | 2,923,586 | 11,743,236 | 195.82x |

- **Set equality:** 9 of 9 cells, L2 = oracle, zero missing, zero extra; cross-part subset
  equals both native arms' sets in 9 of 9 cells.
- **Boundary charts:** no `g = 0` solution in any cell (`g_zero_solutions = 0`);
  `B = 0` tuples: 1, 1, 2 in `T101`, none elsewhere.
  The repeated-root case cannot arise (`F_V` squarefree).
- **Cost:** F4 field operations are more than 99.8% of the L2 total; the remainder equations have
  308 to 410 terms each and F4 reaches solving degree 6 to 13 (about 1,900 rows and
  columns).

## 4. Decision under the protocol

- Parity expectation: met (9 of 9 cells).
- Cost prediction (`<= 1.05x` everywhere, `< 0.90x` at one cell): not met. The ratio is
  `195x` to `278x`, and `>= 1.10x` on nine consecutive cells, which is the protocol's
  condition for a **clean negative for this formulation**: solving the four remainder
  equations of `F_V mod M` by F4 costs about two hundred times the partitioned native
  arms on the same bases.
- The 2026-12-14 "not established (instrument defect)" entry is superseded: the
  formulation is exact on these cells and more expensive than its reference. No
  benchmark, leaderboard or PCC update follows (the protocol authorises none).

## 5. Files

- `L2/` — rerun with the fixed instrument (9 cells, summary).
- `before/L2/` — the unfixed instrument on this branch, byte-identical to the committed
  2026-12-14 records.
- `logs/` — builds, runs and `cargo test --release --lib --bins` (10 lib tests and the
  `amo_l2` test pass).

Sources checked (KB): `research-kb` revision `60cbb2d67f504d5689d28ad66770ed53`,
refreshed 2026-12-15T15:53:51Z, ready. One query (Riemann–Roch divisor, summation
polynomial, factor base membership, norm quartic, F4 remainder) returned only a
literature index (`source:8ff05bcd23839f359eab3eb61042d37a`), nothing on this defect.
The repository's own records were used instead: the protocol, the `m = 3` line-divisor
study `research/aps_followup_20261028/` named there, and `L2/RESULTS.md` of the
2026-12-14 enumeration run.
