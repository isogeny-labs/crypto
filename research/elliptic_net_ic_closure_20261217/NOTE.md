# The net-evaluation route into prime-field index calculus is closed at the exponent level

Date: 2026-12-17. Claude Code, branch `claude/enet-ic-closure-20261217`, PR #8558.
Instrument: `src/cryptanalysis/elliptic_net_ic_closure.rs` (6 unit tests).
Follows PR #8504 (nets versus summation polynomials) and PR #8503 (the
`L[1/2]` assessment). A lower-bound argument about a *route*: no curve was
measured, no implementation benchmarked, nothing claimed as a speed-up.
Everything is `[pcc:unverified]`.

## 1. The gap this closes

PR #8504 established the identity — for `m = 3`, exactly, with no extra factor —

```
S_3(x_1, x_2, x_3) = prod_{eps in {±1}^3 / ±1} W_eps(P_1, P_2, P_3)
```

and concluded in its §4 that nets buy index calculus nothing new. Two of its
three sub-arguments are airtight:

- **Solving.** The determinantal (net) system keeps the `y_i` and the curve
  equations as extra variables; eliminating them returns `S_{m+1}`. The degree
  data that govern the solving degree are unchanged. This is the standing
  "index calculus via nets is equivalent to Semaev" statement of
  `RESEARCH_ECDLP_STATE_OF_THE_ART.md` §8.4, now with an explicit identity.
- **EDS residues / statistics.** Closed negatively already
  (`RESEARCH_EDS_RESIDUE.md`, `EXP-NET-001`).

The third was an assertion:

> Nets evaluate `S_m` at given points in `O(m)` field operations through the
> recurrence, instead of expanding a polynomial of degree `2^{m-2}` per
> variable. That helps sieving-style membership tests (is this tuple a
> decomposition?) but the bottleneck of index calculus on prime-field curves is
> not evaluation.

This is the one place where the net has a real computational advantage over
`S_m`, so "the bottleneck is not evaluation" deserves more than a sentence —
especially since the owner's standing amendment asks precisely whether the net
mechanism yields a better index calculus.

## 2. The obstruction

Let `F` be a factor base on `E(F_q)`, `q` prime, and consider `m`-term
decompositions `R = P_1 + ... + P_m` with `P_i in F`. There are
`binom(|F| + m - 1, m) ~ |F|^m / m!` multisets. For a constant fraction of
targets `R` to possess **any** such decomposition one needs that count to reach
the group order:

```
|F|^m / (m! q)  >~  1        i.e.        |F|^m  >~  m! q .          (*)
```

But `|F|^m` is exactly the size of the tuple space an enumerate-and-test route
must traverse. So that route's cost is bounded below by `m! q`, against matched
Pollard rho at `sqrt(pi q / 4)`.

**The `m`-dependence cancels identically.** Raising `m` shrinks the admissible
`|F|` by precisely the factor that keeps `|F|^m` pinned at `m! q`; there is no
`m` at which the tuple space is small and decompositions still exist. At 131
bits, the least `log2 |F|` permitted by (*) and the resulting enumeration:

| m | least log2 \|F\| | log2 enumeration | log2 rho |
|--:|--:|--:|--:|
| 2 | 66.0 | 132.0 | 65.3 |
| 3 | 44.5 | 133.6 | 65.3 |
| 4 | 33.9 | 135.6 | 65.3 |
| 5 | 27.6 | 137.9 | 65.3 |
| 6 | 23.4 | 140.5 | 65.3 |

and across sizes, taking the floor as `q` (dropping the small `m!` slack, which
only works against the enumerator):

| field bits | log2 rho | log2 enumeration floor | test route loses by |
|---:|---:|---:|---:|
| 64  | 31.8  | 64.0  | 2^32.2  |
| 131 | 65.3  | 131.0 | 2^65.7  |
| 160 | 79.8  | 160.0 | 2^80.2  |
| 256 | 127.8 | 256.0 | 2^128.2 |
| 384 | 191.8 | 384.0 | 2^192.2 |

**A decomposition test that costs nothing still loses to rho by a full square
root.** The bound is deliberately generous: the test is free, solving costs
nothing, there is no linear algebra, and no relation is ever recomputed. It is
also balance-free — it assumes nothing about how `|F|` is chosen, unlike the
usual `|F| = q^{1/(m+1)}` analysis, which it therefore subsumes.

### Why this does not contradict index calculus working at all

Index calculus does not enumerate; it **solves**. At the standard balance
`|F| = q^{1/(m+1)}` only a `q^{-1/(m+1)}` fraction of targets decomposes, which
(*) would forbid for an enumerator, but a Gröbner solve finds the needle without
traversing the haystack — relation collection and linear algebra both land at
`q^{2/(m+1)}`, below rho for `m >= 4` before the solving constant is charged.
The instrument asserts both facts (`solve_regime_matches_the_standard_balance`,
`solve_regime_can_beat_rho_but_test_regime_never_can`). The net's `O(m)`
evaluation does not reduce the solving cost — by #8504 §2 the system eliminates
to `S_{m+1}` with the same degree data — so it lands on the side of the ledger
that cannot pay.

## 3. Scope: what remains open

Three mechanisms can turn a net into an attack. Stating them separately matters,
because this note closes two and not the third.

- **solve** — closed by #8504 §2/§4 (equivalence to `S_{m+1}`, degrees unchanged).
- **test** — closed here, at the exponent level, for every `m` and every `|F|`.
- **sum** — **not closed.** Zhang's §5 evaluates an aggregate over an
  exponentially large index set through the Tate-curve theta structure of the
  `sigma`-normalized net (`W_v = (units)^{quadratic(v)} * Theta(Z_v, t)`) without
  visiting each term. The enumeration floor (*) counts terms, so it says nothing
  about summation. Its only known instantiation has a constant refuted by
  cryptanalysis #2973 (ZS-2: the scale-group product does not concentrate;
  `gamma = 1.127, 2.221, 3.298` at `d = 1, 2, 3`, giving `c = 3.63..3.68`, no
  better than `sqrt12`), but whether the mechanism can be aimed at an
  *index-calculus* aggregate rather than Zhang's digit spheres is formally
  untested. That is the only surviving net-side question.

This note also does **not** bear on the cube-root goal
(`reference/prime-goal/GOAL_LOWMEM_CUBEROOT.md`): a tableless relation source
with hit probability `n^{-1/3}` per group operation is not an `m`-term
factor-base decomposition, so the density premise (*) does not constrain it.

## 4. Consolidated status of the elliptic-net line

| Route | Status | Evidence |
|---|---|---|
| Exponent `1/2` of Theorem 1.1 | unrefuted, Lean-verified | I1: 508-module clean-room rebuild, 0 `sorryAx` (crypto #8529) |
| Section 5 degeneration | verified on a toy | I2: `F_47` order-49, all checks passed (crypto #8529) |
| Constant below `sqrt12` | **closed negatively** | constant map #2970 + ZS-2 #2973 |
| Short weight tables | **closed at the exponent** | ZS-1a #2969, `H_min ∝ B^1.97` |
| Nets -> IC by solving | **closed** | #8504 §2/§4 |
| Nets -> IC by testing | **closed (this note)** | §2 above |
| Nets -> IC by summing | open, unexercised | — |

## 5. Method and limits

The instrument computes in `log2` throughout, with `log2(m!)` summed from
integer factors; no field arithmetic is involved, because the claim is about
counting, not about any curve. The multiset count `~ |F|^m / m!` is the standard
first-order estimate and the argument uses only its order of magnitude; the
`m!` is retained on the enumerator's side, where it is unfavourable to the
enumerator, and dropped from the headline table, which is favourable to it.
Condition (*) is a necessary condition for a constant decomposition rate, not a
sufficient one, so it is a genuine lower bound on the test route. No claim is
made about `o(1)` terms or about non-prime fields.

## Sources checked

- `crypto:research/elliptic_net_summation_20261216/NETS_AND_SUMMATION_POLYNOMIALS.md` (PR #8504), §2, §3, §4, §5
- `crypto:research/elliptic_net_lhalf_ideas_20261216/ASSESSMENT.md` (PR #8503), §2, §4, §6
- `crypto:research/elliptic_net_lhalf_i1i2_20261217/README.md` (PR #8529) — I1 and I2 outcomes
- `cryptanalysis:ecdlp-ideas/zhang-l-half-sphere-sums-20261216/zs2-scale-groups/REPORT.md` (PR #2973)
- `cryptanalysis:ecdlp-ideas/zhang-l-half-sphere-sums-20261216/constant-map/REPORT.md` (PR #2970)
- `cryptanalysis:ecdlp-ideas/zhang-l-half-sphere-sums-20261216/zs1a-weight-tables/RESULT.md` (PR #2969)
- `crypto:research/notes/ecdlp-general/RESEARCH_ECDLP_STATE_OF_THE_ART.md` §8.4
- I. Semaev, ePrint 2004/031; K. Stange, arXiv:0710.1316; Gaudry, Diem (per #8504 §7)
