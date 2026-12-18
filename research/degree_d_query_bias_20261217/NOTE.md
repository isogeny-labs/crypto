# Degree-D algebraic query bias: what is provable, what is measured, what is open

`[pcc:unverified]` — nothing here is minted as a claim. Lead
`LEAD-EXO-low-degree-algebraic-query-bound` (crypto-autoresearcher lead
atlas, `knowledge/leads/ecdlp/exotic/`, `disposition: open_next_step`,
`best_measured: null`, `last_reviewed: 2026-11-03`). Protocol frozen in
`PROTOCOL.md` before any measurement.

## 0. The lead

Cost model: group operations, equality tests, and tests
`f(coords(X_1..X_t)) = 0` with `deg f <= D`. Conjecture:

    success probability <= O(T^2/N + T*D/sqrt(N)),   hence   T >= sqrt(N)/D.

`next_action` asks to prove the single-test case and to measure a degree-`D`
statistic against the `D/sqrt(N)` ceiling at `2^20..2^26`.

## 1. Why this lead rather than another net experiment

PR #8558 closed two of the three mechanisms by which an elliptic-net route
could feed index calculus — *solve* (nets are Semaev polynomials, #8504 §2)
and *test* (the enumeration floor `|F|^m >~ m! q` beats a free test by a
square root) — and said plainly that the third, the **summation aggregate**
of Zhang §5, was untouched, because a bound that counts terms says nothing
about a routine that never visits a term. PRs #8561 and #8564 then closed the
*practical* constant from the other side (`kappa` from the Appendix-A
Gaussian-sum ledger, with a `>= 2` per-dimension Gram floor against a
rho-competitive budget of `0.86` at 256 bits).

A degree bound is the one statement that would cover all three mechanisms at
once, because it prices the *object* rather than the *route*: Zhang's gate is
a polynomial test on point coordinates, and this lab has measured its
closed-form numerator degree growing as `(index)^2`
(`research/elliptic_net_lhalf_i1i2_20261217/toy/sphere_checkpoint.json`:
`deg_N` = 33310 / 268974 / 940274 at index 0 / 3 / 6, fitted exponent 1.95).

## 2. Multiplier invariance (proved, and checked to machine precision)

**Lemma 1.** Let `N` be prime, `P` of order `N`, `S` any subset of `F_q`, and
`b` invertible mod `N`. Put `T_b(k) = 1` iff `x(bkP) in S` (`T_b(0) = 0`; the
identity has no abscissa). Then as multisets

    { |sum_k T_b(k) e_N(jk)| : j != 0 }  =  { |sum_k T_1(k) e_N(jk)| : j != 0 }.

*Proof.* `T_b(k) = T_1(bk)`; substituting `k' = bk`, a bijection of `Z/N`,
gives `sum_k T_1(bk) e_N(jk) = sum_{k'} T_1(k') e_N(j b^{-1} k')`. So the
`b`-spectrum at `j` is the `1`-spectrum at `j b^{-1}`, and `j -> j b^{-1}`
permutes the nonzero residues. ∎

**Corollary 2 (t = 1 is safe, by a square root to spare).** If `S` is the
zero set of a nonzero `f` of degree `<= D`, then at most `2D` residues `k`
pass, because `x(kP) = x(-kP)` and `<P>` of odd prime order has no 2-torsion
but `O`. So any single-point degree-`D` test has advantage `<= 2D/N` —
smaller than the conjectured ceiling `D/sqrt(N)` by a factor `sqrt(N)/2`.

**Lemma 3 (one multiplier suffices).** A `t`-point test with multipliers
`(b_1..b_t)`, `b_1` invertible, has the same spectrum multiset as one with
`(1, b_2/b_1, ..., b_t/b_1)`. Same substitution. ∎

**Corollary 4 (a degree-`c^2` test with advantage `2/sqrt(N)`).** Take the
attacker-computable test "`x(cR) = r`", written as a polynomial in `x(R)`:

    f(u) = phi_c(u) - r * psi_c(u)^2,     deg f = c^2.

Since `x(cR) = phi_c(u)/psi_c(u)^2`, we have
`f(u) = psi_c(u)^2 * (x(cR) - r)`, so
`chi(f(x(R))) = chi(psi_c)^2 * chi(x(cR) - r) = chi(x(cR) - r)` wherever
`psi_c != 0` — and `psi_c` vanishes only at `c`-torsion abscissae, which do
not lie in a subgroup of odd prime order `N` other than at `O`. By Lemma 1
this has the *same spectrum* as the degree-1 test `chi(x(R) - r)`, so

    Z = 2   exactly,  for a test of degree c^2.

At `c = 64` that is a degree-4096 test whose conjectured ceiling is `2c^2 =
8192` and whose true value is `2`: the ceiling is loose by a factor `c^2 =
4096`. This is the cleanest statement in the note that **degree does not
determine bias**. The one natural family that lets an attacker build a
high-degree coordinate test without knowing any discrete log — iterating the
group law inside the test — is exactly the family Lemma 1 annihilates.

Measured at 20 bits (`N = 1047173`), `r` a random orbit abscissa:

| `c` | degree `c^2` | measured `Z` | random `f` of that degree |
| ---: | ---: | ---: | ---: |
| 1 | 1 | 2.0021 | 2.002 |
| 2 | 4 | 2.0017 | 4.795 |
| 3 | 9 | 2.0017 | 4.610 |
| 8 | 64 | 2.0017 | 4.812 |
| 64 | 4096 | 2.0021 | not swept |

A degree-4096 test and a degree-1 test give the same number to four figures,
while a *random* degree-64 test sits at the random level. Degree is not the
variable that controls the bias.

So the conjecture says nothing at `t = 1`, and at `t = 2` it has exactly one
essential parameter, `c = b_2/b_1`.

**Checked.** `Z = max_{j!=0}|S(j)|/sqrt(N)` for a degree-8 `f` at 20 bits is
bit-identical (`4.999275`) at `b = 1, 2, 7, 187394, N-1, (N+1)/2`. The
spectrum is permuted, not changed.

## 3. Bezout is not the obstruction (measured)

The pair map `R -> (x(R), x(cR))` lands in a plane curve `C_c` of degree
`~ c^2 + 1`, because `x(cR) = phi_c(x)/psi_c(x)^2` with `deg phi_c = c^2`. A
degree-`D` curve `{f = 0}` not containing `C_c` meets it in at most
`D * deg C_c ~ D c^2` points over the algebraic closure, which already
exceeds `N` once `c ~ sqrt(N/D)`. **Counting therefore cannot bound a
two-point test**, and a degree-`c^2+1` test exists that passes identically
(`f = v*psi_c(u)^2 - phi_c(u)`).

What is actually realised is far smaller. At 20 bits (`N = 1047173`),
32 draws per cell, counting `k <= (N-1)/2`:

| `D` | `c` | zeros, random `f` | zeros, product of `D` lines | Bezout `D c^2` |
| ---: | ---: | ---: | ---: | ---: |
| 8 | 1021 | 0.50 mean, max 2 | 3.97 mean, max 7 | 8 339 528 |
| 8 | 32768 | 0.25 mean, max 2 | 3.62 mean, max 8 | 8 589 934 592 |
| 8 | 523586 | 0.47 mean, max 2 | ~4 mean | 2 193 138 395 168 |

The realised count tracks `D`, not `D c^2`: about `1/2` for random `f` (the
Poisson expectation `N/q` halved by the `k <-> N-k` fold) and about `D/2` for
a product of `D` lines (each line contributing about one rational zero).
Across `c = 1` to `(N-1)/2` the count does not move. Bezout is loose by a
factor `~ c^2` — up to `2.2e12` permitted against `<= 10` realised — because
the geometric intersection points are overwhelmingly not `F_p`-rational
abscissa pairs of the orbit.

## 4. Where the conjecture's content actually is

Sections 2 and 3 together say the conjecture is not a counting statement. Its
content is the **Fourier** side: that the mixed character sum obeys the Weil
bound,

    sum_k chi(f(x(kP), x(ckP))) e_N(jk)  =  O(D sqrt(N)),

whose normalised form is exactly the conjectured advantage `O(D/sqrt(N))`.
That reframes the lead's theorem program:

- **Non-adaptive single test:** reduces to Bombieri/Weil plus a *degeneracy
  classification* — ruling out `f` composed with the correspondence being
  constant or a perfect power along `C_c`. This is bookkeeping over known
  results, not a new analytic input. It is not carried out here.
- **Adaptive tuples (the part the lead flags):** genuinely open. Adaptivity
  lets `f` be chosen after earlier answers, and a union bound over degree-`D`
  polynomials has size `q^{O(D^2)}`, which swamps `sqrt(N)`.

Stating that split is the contribution of this note; neither half is proved
here.

## 4a. The measured law: `Z = min(2D, random level)`

The sweep's central number is not a p-value. Pooling 21 cells per degree per
size (families R, C and B together):

| `D` | mean `Z`, 20 bits | mean `Z`, 22 bits | sd | Weil cap `2D` | random level |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 1 | 2.0019 | 2.0010 | 0.0003 | 2 | 4.88 / 5.14 |
| 2 | 3.7527 | 3.8342 | 0.04 | 4 | 4.88 / 5.14 |
| 4 | 4.802 | 5.115 | 0.22 | 8 | 4.88 / 5.14 |
| 8 | 4.846 | 5.125 | 0.22 | 16 | 4.88 / 5.14 |
| 16 | 4.899 | 5.255 | 0.21 | 32 | 4.88 / 5.14 |
| 32 | 4.916 | 5.197 | 0.20 | 64 | 4.88 / 5.14 |
| 64 | 4.995 | 5.127 | 0.23 | 128 | 4.88 / 5.14 |

**Why `2D`.** `chi(f(x(R)))` is the quadratic character along the double
cover `w^2 = f(x(R))` of `E`. `f(x(R))` has `2D` simple zeros and a pole of
even order `2D` at `O`, so the cover is branched at exactly the `2D` zeros
and Riemann-Hurwitz gives genus `g = 2*1 - 1 + 2D/2 = D + 1`. Weil then caps
the twisted sum at `(2g - 2) sqrt(p) = 2D sqrt(p)`.

**The cap is attained, to four figures.** `Z` normalises by `sqrt(N)`, not
`sqrt(p)`. Correcting for that, the `D = 1` cells give

    |S| / sqrt(p)  =  2.000601   (20 bits, 21 cells, spread +-0.0003)
                   =  2.000304   (22 bits, 21 cells, spread +-0.0001)

against the cap of exactly `2`, converging as `N` grows and **identical for
every linear `f`**. The instrument is reading the Weil constant, not a
statistic. `D = 2` gives `3.750` and `3.833` against a cap of `4`, rising
with `N`.

**Where it stops binding.** From `D = 4` on, `2D` exceeds the random level
`sqrt(2 ln(N/2))` and the measured `Z` is pinned at that random level,
flat to within its own scatter across a 16-fold range of `D`. The crossover
is at `2D ~ sqrt(2 ln N)`, i.e. `D ~ 2.5` at these sizes.

So for these families the conjectured ceiling is **true, attained where it
binds, and loose by a factor `~ 2D/sqrt(2 ln N)` everywhere else** — a factor
26 already at `D = 64`, 22 bits. The sharper empirical statement is

    advantage  =  O( sqrt(log N) / sqrt(N) ),   independent of D,

for `D` above the crossover. If that survived adversarial `f`, the lead's
`T >= sqrt(N)/D` would improve to `T >= sqrt(N / log N)`: degree would buy
**nothing**, and every algebraic-test route — nets included — would sit at the
rho barrier regardless of the degree it is willing to pay for.

**No family stands out, and the index-calculus one least of all.** Splitting
the `D >= 4` cells (where the Weil cap has released, so any excess would be
visible) by family, against each size's own null 95th percentile:

| family | 20 bits: mean `Z`, above `p95` | 22 bits: mean `Z`, above `p95` |
| --- | --- | --- |
| R, random `f` (n=80) | 4.888, 4/80 = 5% | 5.177, 3/80 = 4% |
| C, `x^D - 1` (n=5) | 4.963, 1/5 | 5.024, 0/5 |
| B, factor base (n=20) | 4.890, 0/20 = 0% | 5.144, 2/20 = 10% |

Chance alone puts 5% above `p95`. Family R lands on 5% and 4%. Family C's
`1/5` at 20 bits is one cell of five and is `0/5` at 22. Family B — the test
`"x lies in this factor base"` that an index-calculus relation search actually
performs — sits at the random level at both sizes. **Within the families a
real attacker can build, degree-`D` coordinate tests leak nothing beyond the
random level.**

**It is not yet known to survive adversarial `f`, and section 3 shows
adversarial structure exists**: at `t = 2` the test
`f = v psi_c(u)^2 - phi_c(u)` of degree `c^2 + 1` passes identically. The
families measured here are random, cyclotomic-like and factor-base — the ones
an index-calculus search actually uses — not the worst case.

## 5. What it would mean for the net line, if the conjecture held

**Conditional, not a closure.** If a degree-`D` algebraic test has advantage
`O(D/sqrt(N))`, constant advantage needs `D >~ sqrt(N)`. With the lab's
measured gate-degree exponent `2`, a box of side `Y` carries `D ~ Y^2`, so
constant advantage needs `Y >~ N^{1/4}` and the aggregate's own degree is
then `>~ sqrt(N)`.

The step from degree to cost is the weak link and is stated as an assumption,
not a fact: evaluating a degree-`D` polynomial need not cost `D` (`x^D` costs
`log D`). It does cost at least linear in the degree for the *dense* theta and
lattice aggregates Zhang §5 and Appendix A actually use, whose coefficient
arrays are written out. Under that assumption the net route costs `>~
sqrt(N)`, i.e. matched rho, covering the summation aggregate that #8558 left
open along with solve and test.

This is the one route by which the elliptic-net line could still be settled
in one statement rather than one mechanism at a time, and it is why the lead
is worth more rounds than another constant-front experiment.

## 5a. Two things the knowledge base changed about this note

**The null design is the whole experiment, and the lab has already been burnt
by it.** `LEAD-EXO-dl-character-sum-pseudorandom`
(`source:d0a797a26898aa7a758d8fba9f81b948`) records a character-sum constant
measured at **exactly this size range**, `2^20-2^26` (`EV-ECDLP-f83a17`),
coming out "flat at about 1.28-1.34" — an apparent 30% excess over random.
The 2026-11-04 re-read against a negation-matched null (protocol
`HPSEUDO-SYMNULL-20261104`) marked it **EXPLAINED**: the run keyed its set by
`(x, y)` so the set was negation-closed and its character sums real, while
the recorded null was an asymmetric uniform subset. Against negation-closed
nulls the ratio is `1.040 [0.999, 1.092]` and `0.993 [0.972, 1.017]`. *The
recorded `R ~ 1.3` was a null mismatch, not a bias.*

This protocol cannot repeat that error: the null is a **permutation of the
observed half-sequence**, so negation-closure, the `+1/-1` counts and the
zero count are matched by construction rather than by argument. It is worth
saying plainly that had the null been drawn freely, this sweep would have
reported a spurious excess of the same shape.

**The conjecture's first term is already machine-verified here.**
`Ecdlp.GenericGroup.generic_dlog_query_bound`
(`lean:3eae205e76256aa6405e37f0fb9a19a1`, `keyai-lean-verification`,
`Ecdlp/Proved/GenericGroupBound.lean`, **machine-verified**, axioms
`Classical.choice`, `Quot.sound`, `propext`) proves `p <= q*q` for an
injective family of **affine** functions solving every `x` — the Shoup-style
`q >= sqrt(p)`. That is exactly the `T^2/N` term of the lead's conjecture,
for degree-1 tests. So the conjecture is a degree-`D` generalisation of a
statement the lab has already checked at degree 1, and the open content is
precisely the `T*D/sqrt(N)` term. A Lean statement of the degree-`D` case
would extend an existing proved file rather than start a new one.

## 6. Sources checked

Lead atlas (`crypto-autoresearcher`, decrypted read-only from the vault):
`knowledge/leads/ecdlp/exotic/LEAD-EXO-low-degree-algebraic-query-bound.yaml`,
`LEAD-EXO-coordinate-statistic-leakage.yaml`,
`LEAD-EXO-elliptic-net-eds.yaml` (`exhausted_at_scale`; `KN-FIND-002`: the net
oracle is GGM-simulable with `O(log N)` overhead — which closes net *oracle*
algorithms but not Zhang's route, since that exploits the explicit field
representation rather than oracle access), `knowledge/leads/ecdlp/README.md`,
`coverage.tsv`. In `crypto`:
`research/prime_fourier_flatness_exp7_20261007/{RESULT.md,PROTOCOL.md}`,
`research/elliptic_net_lhalf_ideas2_20261217/IDEAS.md`,
`research/elliptic_net_lhalf_i1i2_20261217/toy/sphere_checkpoint.json`. PRs
#8504, #8558, #8561, #8564.

`research-kb` (catalog revision `60cbb2d67f504d5689d28ad66770ed53`, refreshed
2026-12-15, 252,733 documents): `kb_status`, then `search_knowledge` on
"Kohel Shparlinski character sum multiples elliptic curve equidistribution
degree" (1 hit: the lead itself), the negative form "no bias found abscissa
predicate Fourier flatness matched null elliptic curve discrete log" (6 hits;
the decisive one is `source:d0a797a26898aa7a758d8fba9f81b948`,
`LEAD-EXO-dl-character-sum-pseudorandom`, and
`paper:323b58256e59c4db4cbd4f95f6b7a7692becac3f65c6af0a22b81fefed600429`,
EXP7's RESULT), and "Weil bound tight degree D polynomial test advantage
square root barrier algebraic group model" (2 hits, neither on point);
`search_theorems` on "generic group discrete log lower bound square root
query" (`lean:3eae205e76256aa6405e37f0fb9a19a1`, machine-verified).

No hit anywhere parameterises a coordinate statistic **by degree**, which is
what this sweep adds.
