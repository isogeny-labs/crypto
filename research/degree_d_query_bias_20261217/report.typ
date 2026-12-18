#set page(width: 21cm, height: 29.7cm, margin: 2cm)
#set text(font: "DejaVu Sans", size: 9.5pt)
#set par(justify: true)
#show heading: it => block(above: 1.1em, below: 0.6em)[#text(weight: "bold", it.body)]

#text(size: 15pt, weight: "bold")[Bias of degree-$D$ algebraic coordinate tests at $N = 2^20 .. 2^26$]

#text(size: 9pt)[Lead `LEAD-EXO-low-degree-algebraic-query-bound` (crypto-autoresearcher lead atlas, `best_measured: null`). Protocol frozen before measurement. `[pcc:unverified]` — no claims minted. 2026-12-17.]

= Question

The lead conjectures that an algorithm making $T$ queries, where a query may be a group operation, an equality test, or a test $f(op("coords")) = 0$ with $deg f <= D$, succeeds with probability $O(T^2 \/ N + T D \/ sqrt(N))$, so $T >= sqrt(N) \/ D$. This measures the single-test case. The existing 8–14 bit sweep (`prime_fourier_flatness_exp7_20261007`) cannot: there $sqrt(N) <= 101$, so the ceiling $D \/ sqrt(N)$ exceeds 1 for every $D >= 16$ and forbids nothing.

The statistic is $Z = max_(j != 0) |sum_k chi(f(x(k P))) e_N (j k)| \/ sqrt(N)$, whose normalised form makes the conjectured ceiling exactly $Z = O(D)$.

= Populations and null

#table(columns: 6, stroke: 0.4pt, align: (right, right, right, right, right, right),
  table.header[*bits*][*$p$*][*$N$*][*cells*][*nulls*][*null mean $Z$*],
  [20], [1,048,573], [1,047,173], [147], [2048], [4.881],
  [22], [4,194,301], [4,191,427], [147], [192], [5.138],
)

The null is a permutation of the observed half-sequence, so the $+1 \/ -1 \/ 0$ counts and the $x(k P) = x(-k P)$ symmetry are matched by construction. This is not a detail: `LEAD-EXO-dl-character-sum-pseudorandom` measured this same size range against a freely drawn null, reported a 1.28–1.34 excess, and the 2026-11-04 re-read marked it EXPLAINED as exactly this mismatch.

Positive control (a symmetric log-aware predicate): $Z = 651, 1303$, exceeding every null draw at 2 of 2 sizes.

= Result: $Z = min(2 D, "random level")$

#table(columns: 4, stroke: 0.4pt, align: right,
  table.header[*$D$*][*20 bits*][*22 bits*][*Weil cap $2D$*],
  [1], [2.002], [2.001], [2],
  [2], [3.753], [3.834], [4],
  [4], [4.802], [5.115], [8],
  [8], [4.846], [5.125], [16],
  [16], [4.899], [5.255], [32],
  [32], [4.916], [5.197], [64],
  [64], [4.995], [5.127], [128],
)

$chi(f(x(R)))$ is the quadratic character along the double cover $w^2 = f(x(R))$ of $E$. That cover is branched at the $2D$ simple zeros of $f(x(R))$ (the pole at $O$ has even order $2D$), so Riemann–Hurwitz gives genus $D + 1$ and Weil caps the twisted sum at $(2g - 2) sqrt(p) = 2 D sqrt(p)$.

*The cap is attained.* Normalising by $sqrt(p)$ rather than $sqrt(N)$, the $D = 1$ cells give $|S| \/ sqrt(p) = 2.000601$ at 20 bits and $2.000304$ at 22 bits, spread $plus.minus 3 times 10^(-4)$ over 21 cells each, against a cap of exactly 2 — identical for every linear $f$. The instrument is reading the Weil constant, not a statistic.

*The cap stops binding at $D = 4$.* Beyond the crossover $2 D tilde.op sqrt(2 ln N)$ the measured $Z$ pins to the random level and stays flat across a 16-fold range of $D$, while the conjectured ceiling rises to 128. For these families the ceiling is loose by a factor $tilde.op 2 D \/ sqrt(2 ln N)$ — a factor 26 already at $D = 64$.

= Two-point tests: Bézout is not the obstruction

With $t = 1$ provably safe (multiplier invariance, NOTE.md §2), the conjecture's content is at $t >= 2$, where one multiplier $c$ remains. The pair map $R |-> (x(R), x(c R))$ lands in a curve of degree $tilde.op c^2 + 1$, so Bézout permits $D c^2$ intersections — more than $N$ once $c tilde.op sqrt(N \/ D)$.

#table(columns: 5, stroke: 0.4pt, align: right,
  table.header[*$D$*][*$c$*][*zeros, random $f$*][*zeros, $D$ lines*][*Bézout $D c^2$*],
  [8], [1], [0.31], [3.88], [8],
  [8], [1,021], [0.62], [3.97], [8,339,528],
  [8], [32,768], [0.25], [3.62], [8,589,934,592],
  [8], [523,586], [0.47], [3.50], [2,193,138,395,168],
  [16], [1], [0.56], [8.09], [16],
  [16], [1,021], [0.38], [7.59], [16,679,056],
  [16], [32,768], [0.66], [8.59], [17,179,869,184],
  [16], [523,586], [0.53], [8.53], [4,386,276,790,336],
)

The realised count tracks $D$, not $D c^2$: about $1\/2$ for random $f$ and about $D\/2$ for a product of $D$ lines, flat across $c = 1$ to $(N-1)\/2$. Bézout is loose by a factor $tilde.op c^2$, reaching $10^(12)$ against counts below 10, because the geometric intersection points are overwhelmingly not $FF_p$-rational abscissa pairs of the orbit. Counting cannot bound a two-point test; the content is the Weil bound on the mixed character sum.

#figure(image("bias.svg", width: 100%), caption: [Left: measured peak against the conjectured $O(D)$ ceiling, with each size's matched-null level dashed. Right: realised two-point zero counts against the Bézout ceiling.])

= Preregistered verdict

Decision rule, frozen in PROTOCOL.md §7: 84 cells, Bonferroni $alpha = 0.05\/84 = 0.0005952$; a lead requires a cell at or below $alpha$ *and* reproduction on an independent curve; "closed at the random level" requires every cell inside its null band *and* a pooled slope of $Z$ against $log_2 D$ within $2 sigma$ of zero.

- Cells at or below $alpha$: *0*.
- Pooled slope: $0.3853 plus.minus 0.0185$ ($20.8 sigma$, $n = 294$).
- Recorded verdict: *INCONCLUSIVE*.

The slope arm fails, so the frozen rule returns INCONCLUSIVE and that is what is recorded. The reason is diagnosable and is *not* a leak: the slope is produced entirely by the $D = 1$ and $D = 2$ cells sitting #emph[below] the null band — pinned to the Weil cap, which is below the random level there — and rising #emph[to] it. A leak would be $Z$ #emph[above] the band; the counts above the null 95th percentile are

  - 20 bits: 5 of 147 above the null $p_95$ (chance alone gives ~7), 47 below $p_05$.
  - 22 bits: 5 of 147 above the null $p_95$ (chance alone gives ~7), 44 below $p_05$.

The slope criterion was mis-specified for a statistic that saturates: it tests for any $D$-dependence, while the $D$-dependence present is the Weil cap releasing. A revised protocol should test the one-sided excess above the band, and fit $Z = min(2D, Z_"rand")$ rather than a line. The recorded verdict is left unchanged.

= Scope

Measured for random, cyclotomic-like and factor-base families — the degree-$D$ tests an index-calculus search performs — not for adversarial $f$. Adversarial structure exists: at $t = 2$ the test $f = v psi_c (u)^2 - phi_c (u)$, of degree $c^2 + 1$, passes identically. This sweep needs every discrete log by construction and is therefore a diagnostic, not an attack; no cost comparison to rho is made.
