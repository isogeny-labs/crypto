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
