# Frozen protocol: bias of degree-D algebraic coordinate tests at N = 2^20..2^26

**Frozen 2026-12-17 before any measurement.** Lead
`LEAD-EXO-low-degree-algebraic-query-bound` (crypto-autoresearcher lead atlas,
`knowledge/leads/ecdlp/exotic/`, `disposition: open_next_step`,
`best_measured: null`, `last_reviewed: 2026-11-03`).

## 1. Question

The lead defines a cost model — group operations, equality tests, and tests
`f(coords(X_1..X_t)) = 0` with `deg f <= D` — and conjectures

    success probability <= O(T^2/N + T*D/sqrt(N)),   hence  T >= sqrt(N)/D.

The single-test case (`T = 1`) says a degree-`D` algebraic test on point
coordinates carries advantage `O(D/sqrt(N))`. This protocol measures the
single-test case empirically. It does not attempt the proof.

## 2. Why this size range and not the existing data

`research/prime_fourier_flatness_exp7_20261007/` measured six abscissa
predicates at 8, 10, 12 and 14 bits. There `sqrt(N)` is 16 to 101, so the
conjectured ceiling `D/sqrt(N)` exceeds 1 for every `D >= 16`: it forbids
nothing, and no predicate in that sweep carried a degree parameter at all.
The ceiling only constrains once `sqrt(N) >> D`, which is why the lead names
`2^20` to `2^26`. This protocol keeps EXP7's estimator and its `k <-> -k`
null symmetry so the two sweeps compose.

## 3. Statistic

For a prime-order curve `E/F_p`, `#E(F_p) = N` prime, generator `P`, and
`f in F_p[x]` squarefree of degree `D`, with `chi` the quadratic character of
`F_p` (`chi(0) = 0`), define the mixed character sum

    S_f(j) = sum_{k=1}^{N-1} chi(f(x(kP))) * e_N(j*k),      e_N(t) = exp(2*pi*i*t/N)

and the reported statistic

    Z_f = max_{j != 0} |S_f(j)| / sqrt(N).

`x(kP) = x(-kP)` makes `c_k = chi(f(x(kP)))` symmetric under `k -> N-k`, so
`S_f(j)` is real and even in `j`; only `1 <= j <= (N-1)/2` is scanned. The
DLP-relevant advantage of the test is `max_{j != 0} |S_f(j)| / N = Z_f /
sqrt(N)`, so the conjectured ceiling `O(D/sqrt(N))` is exactly `Z_f = O(D)`,
which is also the Weil / Kohel-Shparlinski bound for this sum. The Weil level
is an upper bound; a *generic* `f` is expected at the random level
`Z ~ sqrt(2*ln(N/2))`, which is far below `O(D)`. The measurement therefore
asks a sharper question than the conjecture: does `Z_f` rise above the random
level at all, and does it grow with `D`.

## 4. Populations

Four short-Weierstrass curves `y^2 = x^3 + a*x + b` over `F_p`, `p` the
largest prime below `2^b` for `b in {20, 22, 24, 26}`, with `(a, b)` the
lexicographically first pair from the frozen seed stream for which
`#E(F_p)` is prime. `#E` is computed as `p + 1 + sum_x chi(x^3+a*x+b)` from
the same quadratic-residue table used by the statistic, and independently
checked by verifying `[N]P = O` and `[N/r]P != O` is vacuous (`N` prime).
Seed: `20261217`. The generator `P` is the point with smallest `x` for which
a square root exists, `y` the smaller root.

## 5. Test families, frozen

Degrees `D in {1, 2, 4, 8, 16, 32, 64}`.

- **R (random)**: monic squarefree `f` with coefficients from the frozen
  stream. 16 draws per `D` at `b <= 22`, 4 draws per `D` at `b >= 24`.
- **C (cyclotomic-like)**: `f = x^D - 1` where squarefree, else `x^D - x - 1`.
  1 per `D`.
- **B (factor-base indicator)**: `f = prod_{i=1}^{D} (x - x(a_i P))` with
  `a_i` from the frozen stream. This is the degree-`D` test "x is the
  abscissa of one of these `D` points", i.e. exactly the factor-base
  membership predicate of index calculus. 4 draws per `D` at `b <= 22`,
  2 at `b >= 24`.

Family B is the reason the lead matters to the index-calculus line: it is the
cheap algebraic test an IC relation search actually performs.

## 6. Null

The null is a random sequence `c'_k in {-1,0,+1}` with `c'_k = c'_{N-k}`,
drawn to match the measured counts of `+1`, `-1` and `0` of the cell it is
compared against, so the `x(kP) = x(-kP)` symmetry and the character's zero
set are both matched (EXP7 flagged the symmetry; matching the zero count is
added here because `f` of degree `D` has up to `D` roots). `Z` is computed
from the null by the same estimator.

- `b in {20, 22}`: 2048 null draws per cell. Empirical p-value
  `(1 + #{null Z >= observed Z}) / (1 + draws)`.
- `b in {24, 26}`: 128 null draws per cell, used to fit a two-parameter
  Gumbel to `Z`; p-values are read from the fit and the empirical band is
  reported beside it. Fitted p-values below `1/129` are labelled as
  extrapolated.

## 7. Decision rule, preregistered

84 cells (4 sizes x 7 degrees x 3 families), Bonferroni
`alpha = 0.05/84 = 5.952e-4`.

- **Lead** if any cell's p-value is at or below `alpha` *and* the same `(f,
  family, D)` reproduces at or below `alpha` on an independent curve of the
  same size generated from seed `20261218`. Both conditions are required; a
  single cell is not a lead.
- **Closed at the random level** if every cell sits inside its null band and
  the fitted slope of `Z` against `log2(D)`, pooled across sizes, is within
  `2 sigma` of zero. This is the outcome that closes the cheap
  coordinate-statistic frontier quantitatively and is the first evidence for
  the single-test lemma at a size where the lemma forbids something.
- **Inconclusive** otherwise, with the reason recorded.

No other outcome is a result. Ratios above 1 against a null percentile are
descriptive only, as in EXP7.

## 8. Instruments and admitted cost

`orbit.py` enumerates `x(kP)` for `k = 1..(N-1)/2` by a two-level outer sum
(`m` small steps, `g` giant steps, vectorised affine addition with batch
modular inverse); `measure.py` builds the quadratic-residue table, evaluates
each `f` by Horner, and computes `Z` by a real FFT of prime length. All
arithmetic is exact over `F_p` in `uint64`, valid because `p < 2^32` makes
every product fit. Reported cost is wall-clock under `exp compute`; this is a
diagnostic that needs every discrete log, so it is not and cannot be an
attack, and no cost comparison to rho is made.

## 9. What a positive would and would not mean

A reproducing cell is a measured distinguisher on `k` from one cheap
algebraic test, which is a live ECDLP lead and feeds
`LEAD-EXO-hnp-advice-leakage`. It would *not* by itself be an attack: turning
a frequency-domain bias into key recovery needs the advice-table machinery of
that lead, and the cost of that step is not measured here.
