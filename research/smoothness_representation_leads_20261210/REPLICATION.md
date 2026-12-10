# Replication and power, revision 2.1 (2026-12-10)

The errata withdrew the note's central inference and kept the measurements.
This file replicates the measurements, states their power, and records one
instrument check on the *actual* open question (the solving degree of the
descended system). Nothing here revisits the withdrawn claims.

## 1. Doubling quotient, replicated

`screen/doubling.py --p <p> --alpha <a>` at `p ∈ {100003, 131071, 199999}` and
`B = round(p^a)` for `a ∈ {1/3, 1/4}` — seven configurations including the
original. `[pcc:unverified]`; `screen/doubling_results*.json`.

| family | configs | min `kappa` | max `kappa` |
|:--|--:|--:|--:|
| `x_interval` | 7 | 0.953 | 0.984 |
| `x_ap` | 7 | 0.943 | 0.980 |
| `x_mu` | 7 | 0.953 | 0.982 |
| `x_dickson` | 7 | 0.949 | 0.980 |
| `x_random` | 7 | 0.957 | 0.980 |
| `log_interval` | 7 | 0.067 | 0.205 |

The exponent-defined control is exact at every configuration:
`|V+V| = 2|V| - 1` (values 91, 35, 91, 37, 101, 41, 115 against
`2|V|-1` = 91, 35, 91, 37, 101, 41, 115).

**Reading.** The dichotomy replicates: every `x`-defined family is Sidon-like,
and the exponent-defined family is an arithmetic progression in the group.
**What this does not mean** (ERRATA E1, E2): it is not a hardness result, and
it does not say structured bases need the logarithm. Subspace, orbit and coset
bases are counterexamples to that stronger claim, and algebraic shortcuts are
invisible to `kappa`. The measurement is a diagnostic for *additive* structure
only.

## 2. Conditional information, replicated

`screen/conditional.py --p <p>` at `p = 100003, 131071, 199999`, 20 pairs each,
50 stratum-preserving permutations. `[pcc:unverified]`.

| quantity | value |
|:--|--:|
| tests | 60 (20 pairs x 3 instances) |
| exceedances of the null `p99` | 3 |
| expected under the null at 1% | 0.6 |
| pairs exceeding on more than one instance | 1 (`k mod 7` given the 4-term character sum, on 2 of 3) |
| excess of that pair above its band | `0.00000` and `0.00010` bits |
| null `p99` range across pairs | `0.00043` to `0.06014` bits |

**Reading.** Three exceedances in 60 correlated tests, one pair repeating on two
instances with an excess at or below `10^-4` bits. That is at most a marginal
effect at about `0.0015` bits — `0.2%` of the `0.65`-bit ceiling — and it does
not replicate on the third instance. No usable signal.

**Power, stated explicitly.** Resolution depends on the label alphabets: pairs
with small alphabets resolve `0.0005-0.004` bits; the four pairs conditioned on
the 256-cell label resolve only `0.06` bits. So the correct summary is "no
conditional signal above the pair's own resolution was detected", with
resolutions spanning two orders of magnitude. A signal of `0.01` bits would be
invisible to the coarse pairs and visible to the fine ones.

## 3. Solving-degree probe (instrument check, not a result)

`screen/probe_semaev.sage` builds the direct presentation
`S_{m+1}(x_1..x_m, x_R) = 0`, `L(x_i) = 0` with `L = prod_{a in V}(X - a)`, and
computes a degrevlex Gröbner basis for planted (decomposable) and random
targets. `[pcc:unverified]`.

| `p` | `m` | `|V|` | planted targets | random targets | max GB degree | time |
|--:|--:|--:|:--|:--|--:|--:|
| 101 | 2 | 3 | solved | inconsistent | 1 | < 0.03 s |
| 101 | 3 | 3 | solved | mixed | 1-2 | < 0.01 s |
| 1009 | 2 | 6 | solved | inconsistent | 2 | < 0.01 s |
| 1009 | 3 | 6 | solved | inconsistent | 2-3 | < 0.01 s |
| 10007 | 2 | 14 | solved | inconsistent | 2 | < 0.01 s |
| 10007 | 3 | 14 | solved | mixed | 2-3 | 1.5-2.0 s |

The pipeline is validated: planted targets are recovered, and random targets are
refuted or decomposed according to whether a decomposition exists. At
`p = 10007`, `m = 3`, the algebraic solve takes about 1.8 s while enumeration is
`B^2 = 484` group additions, so the direct presentation is already slower than
enumeration at that size. `[pcc:unverified]`

**Non-conclusion, stated in advance of any use of these numbers.** These are
toy sizes with an overdetermined system (`m+1` equations in `m` unknowns,
`deg L = |V| <= 22`). They say nothing about the asymptotic solving-degree
slope, which is the actual open question
(`RESEARCH_ALGEBRAIC_IC_LOWER_BOUND.md` section 5, bar `c < (m-1)/2`). That
question requires the *tower* presentation at sizes where the system is not
trivially overdetermined, and this probe does not touch it. The probe is
recorded because it validates the instrument and because a negative at toy
scale must not be mistaken for evidence about the slope.

## 4. Status of the leads after replication

- **L2** — three instances, 60 tests, no signal above each pair's resolution.
  The close condition as written ("conditional MI <= null p99 for every pair on
  every instance") is *not* formally met, because 3 of 60 exceed; the honest
  status is "no signal above resolution, with one marginal pair to re-test at
  higher permutation count".
- **L4** — replicated at seven configurations; the constructible families are
  all Sidon-like. The lead's close condition is met for the measured families,
  with the errata's caveat that this is not a hardness statement.
- **L7** — instrument validated; the slope measurement itself is not done and
  requires the tower presentation.
