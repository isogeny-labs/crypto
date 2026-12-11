# Torsion-quotient coordinates for prime-field index calculus: exact toy-scale verification and the barrier accounting

Date: 2026-12-10. Harness: `tors.rs` (Rust, exact arithmetic mod p, no floating point in any verdict).
Raw output: `results.txt` (all experiments), `yield.txt` (yield + prime-order control).
Scope: prime-field ECDLP, summation-polynomial index calculus, relation generation/solving.
Prior record tested: `ledger/proposals/IDEA-20260905-05648a.yaml` (torsion-quotient coordinate =
Semaev on E/C), with the fences of `RESEARCH_PRIME_FIELD_LEADS_20261031.md`.

## Objects

- Toy Edwards curve with rational Z/8: `p = 3001`, `d = 76`, `#E = 3032 = 8 * 379`, 379 prime.
  T8 = (410,410), T4 = (1,0), T2 = (0,-1). Edwards->Weierstrass map verified as a bijective
  homomorphism on 1600 pairs and on all 3032 points.
- Quotients by cyclic C of order k = 2,4,8 built as chains of Velu 2-isogenies. Each 2-isogeny
  with kernel (t0,0) on `y^2 = x^3 + a x^2 + b x + c`, after shifting x = Z + t0:
  `x' = Z + b2/Z`, `y' = y (1 - b2/Z^2)`, codomain `y^2 = x'^3 + a2 x'^2 - 4 b2 x' - 4 a2 b2`.
  (The commonly quoted codomain `x^3 - 2a x^2 + (a^2-4b) x` belongs to the normalization
  `x' = x + a + b/x`; the mismatch was caught by the chain test and fixed symbolically in sympy.)
  Every quotient map verified as a homomorphism on 625 point pairs.
- Non-cyclic full rational 2-torsion: `p = 2003`, `y^2 = x^3 + 1962 x^2 + 78 x`, `#E = 1964 = 4*491`.
  Here the quotient by E[2] is realised by `[2]` itself, so the coordinate is `t(P) = x(2P)`:
  **one doubling, no Velu evaluation at all.**
- Automorphism control: `j = 0`, `p = 307`, `y^2 = x^3 + 7`, coordinate `u = x^3` (deck group mu_6).
- Odd translation deck groups: rational C of order 3 and 5 on `p = 307`, Velu x-coordinate
  `t(P) = x + sum_{Q in C*} (x(P+Q) - x_Q)`, verified invariant under C-translation on every point.

## Stage 0 — explicit coordinates (all points, exact)

- k = 2: `x' o phi_{<T2>} = (320 y^2 + 320)/(3000 y^2 + 1) = 2B (1+y^2)/(1-y^2)` with `2B = 320`.
  3030/3030 points match, 0 mismatches. This is the closed form derived by hand:
  with `X = B(1+y)/(1-y)`, `x' = X + B^2/X = 2B(1+y^2)/(1-y^2)`.
- k = 4: the delta=1 normalization is singular for every triple, because the true Möbius map has
  delta = 0. The gamma=1 fit gives **`x' o phi_{<T4>} = 769 + 1592/(xy)^2`**, 3028/3028 points
  match, 0 mismatches. So `(xy)^2` is indeed the order-4 torsion-quotient coordinate, up to an
  inverse Möbius map. (Functionality check: 379 distinct u-values, no u with conflicting v.)

## Stage 1 — the relation locus in t IS Semaev on E/C (exhaustive fibre equality)

For every pair of attained generic t-values, the set of t3 produced by the group law on
`P1+P2+P3 = O` was compared with the exact root set of `S_3^{E/C}(t1,t2,.)`, where for
`y^2 = x^3 + a x^2 + b x + c` we use `S_3 = (e2-b)^2 - 4(e1+a)(e3+c)` (derived from the
line-intersection identities `e1 = lam^2 - a`, `e2 = b - 2 lam nu`, `e3 = nu^2 - c`).

| coordinate | k | generic fibres | fibre pairs checked | mismatches | relation fibre sizes |
|---|---|---|---|---|---|
| x on E (control) | 1 | 1515 | 1,148,370 | 0 | {1,2}, max 2 |
| cyclic C | 2 | 757 | 286,903 | 0 | max 2 |
| cyclic C | 4 | 378 | 71,631 | 0 | max 2 |
| cyclic C | 8 | 189 | 17,955 | 0 | max 2 |
| non-cyclic C = E[2], t = x(2P) | 4 | 245 | 30,135 | 0 | max 2 |

Per-variable degree is therefore `2^(m-2) = 2` at m = 3 for every translation-type deck group,
independent of k, and the polynomial is Semaev's on the quotient curve. This confirms (S1) and
(S2) of IDEA-20260905-05648a exhaustively on the toy curve, and extends them to non-cyclic C.

### Deck-type discriminator (new measurements)

| coordinate | deck group | deck order | relation fibre size (= per-variable degree at m=3) |
|---|---|---|---|
| x (Kummer) | <-1> | 2 | 2 |
| t = x' o phi_C, C order 3 | <-1> x Z/3, translation | 6 | **2** (histogram {1:49, 2:1176}) |
| t = x' o phi_C, C order 5 | <-1> x Z/5, translation | 10 | **2** (histogram {1:30, 2:435}) |
| u = x^3 on j = 0 | mu_6, automorphism | 6 | **6** (histogram {3:54, 4:54, 5:162, 6:1215}) |

The degree is decided by the TYPE of the deck elements, not their number: translation deck groups
of order 6 and 10 give degree 2, while the automorphism deck group of order 6 gives degree 6.
The corpus only registered the x^3 versus (xy)^2 pair; the odd-order translation arms are new.

## Stage 3 — relations per target at matched unknown count U = 16, 60 targets, exact enumeration

`#E = h*l`, h = 8, l = 379. t-system: base of U fibres (2kU points), relations counted on the
quotient base of 2U points. x-system: the same point set. random-2U: naive random base of 2U
points on the same curve. Exact means from KN-FIND-007 (`C(B+m-1,m)/N`).

| k | m | t relations/target (mean) | x same base | bundles x/t (pred k^(m-1)) | t/random (pred k) | t/prime-order tie (pred k/h) |
|---|---|---|---|---|---|---|
| 1 | 3 | 1.883 (1.974) | 1.883 | 1.000 (1) | 1.000 (1) | 0.125 (0.125) |
| 2 | 3 | 3.950 (3.947) | 15.217 | 3.852 (4) | 2.097 (2) | 0.250 (0.250) |
| 4 | 3 | 7.317 (7.895) | 109.800 | 15.007 (16) | 3.885 (4) | 0.500 (0.500) |
| 8 | 3 | 15.733 (15.789) | 929.233 | 59.061 (64) | 8.354 (8) | **1.000 (1.000)** |
| 1 | 2 | 0.167 (0.174) | 0.167 | 1.000 (1) | 1.000 (1) | 0.125 |
| 2 | 2 | 0.417 (0.348) | 0.767 | 1.840 (2) | 1.786 (2) | 0.250 |
| 4 | 2 | 0.583 (0.697) | 2.267 | 3.886 (4) | 2.500 (4) | 0.500 |
| 8 | 2 | 1.500 (1.393) | 11.450 | 7.633 (8) | 6.429 (8) | **1.000** |
| 4 non-cyclic | 3 | 11.767 (12.187) | 175.917 | 14.950 (16) | 3.696 (4) | **1.000** (h=4) |
| 4 non-cyclic | 2 | 1.117 (1.075) | 4.467 | 4.000 (4) | 3.941 (4) | **1.000** |

Prime-order control: curve over p = 311 with prime order l' = 347 (within 10% of l = 379),
random base of 2U = 32 points: m = 3 gives 16.767 relations/target (exact mean 17.245).
Ratio of exact means t(k=8) / prime-order = 15.789/17.245 = 0.9156 = 347/379 exactly, i.e. the
tie is 1.00 after the prescribed l correction. Observed counts agree with the exact means within
the binomial spread at 60 targets; the bundle ratios track k^(m-1) and the t/random ratios track k.

## The cost accounting, sharpened

At matched U: relations per solve are multiplied by k, and the membership polynomial degree drops
from kU to U, so the Bezout number `2^(m-1) (kU)^m` drops by **k^m** (512 at k=8, m=3).

Total MITM relation collection at arity m = 3, base of B points, N = h*l:
- naive on the cofactor curve: `3N/B + B^2` (targets needed 3N/B^2 at per-target cost B, pair table B^2);
- torsion quotient: the search runs on the quotient base of B/k points, so
  `Total_t(B) = 3N/B + (B/k)^2`, minimised at `B ~ (N k^2)^(1/3)`, giving
  `Total_t = const * N^(2/3) * k^(-2/3)`.
- With the full 2-primary torsion (k = h): `Total_t = const * l^(2/3)` — **exactly the prime-order
  cost at the subgroup size, independent of h.** Naive costs `const * (h*l)^(2/3)`, so the gain over
  naive on the same curve is `h^(2/3)` at m = 3 (4x at h = 8), and the pair-table memory drops by k^2.

## The barrier verdict

The relation phase of prime-field Semaev index calculus costs `m! * p^((1+e)/m)` when one
decomposition attempt costs `p^(e/m)`; it beats rho iff `e < m/2 - 1` (m = 3: e < 0.5, measured
e = 1.97 group MITM and 2.19 algebraic in the 2026-10-31/11-01 record).

Because the t-system is *literally* the Semaev system of E/C (Stage 1, exhaustive), every solver,
solving degree, first-fall degree and per-attempt exponent of the t-system is that of the quotient
curve. Hence:

1. **No torsion or isogeny coordinate changes e, d_reg, or any exponent.** The measured slope
   e ~ 2 at m = 3 applies verbatim to every torsion-quotient arm.
2. **Every isogeny is injective on the prime-order subgroup G** whenever gcd(deg phi, l) = 1; if
   l divides the degree, the kernel meets G and the instance is destroyed rather than filtered.
   So no isogeny supplies a lossy, sum-compatible quotient of G. Every exact sum-compatible filter
   built from rational torsion or isogenies factors through `E(F_p) -> E(F_p)/G`, of order h:
   at most log2(h) bits, worth at most h — a constant.
3. **The whole family is exhausted**: any coordinate whose deck group is generated by negation and
   rational torsion translations is Semaev on E/C (any rational C, cyclic or not, any order), and
   the total relation phase is `Theta(l^(2/3))` with MITM at m = 3 against rho's `Theta(l^(1/2))`.
   A large smooth cofactor does not help: the cost depends on l alone once k = h.

So the torsion/isogeny family cannot break the prime-field barrier. It gives a real, measured
constant — up to `h` more relations per solve, `h^m` smaller Bezout systems, `h^(2/3)` cheaper
relation collection at m = 3 on cofactor curves such as Curve25519/Ed25519 — and exactly parity
with a prime-order curve of the same subgroup order. It is cofactor-dilution removal, not an attack.

## Formal core (general proofs, not toy-restricted)

**Proposition (torsion-quotient identity, any rational C).** Let `E/F_q`, let `C` be any finite
F_q-rational subgroup, `phi : E -> E' = E/C` the separable quotient, `t = x' o phi`. If
`P_1 + ... + P_m = O` then `sum phi(P_i) = O`, so `(t(P_i))` lies on `V(S_m^{E'})`. Conversely, if
`sum phi(P_i) = O` then `sum P_i = c in C`, and replacing `P_1` by `P_1 - c` leaves every t-value
unchanged and gives a genuine relation. Hence the t-image of the relation locus IS `V(S_m^{E'})`;
since Semaev's `S_m` is irreducible, the reduced summation polynomial of t equals it up to a
nonzero scalar, and `deg_{t_i} S_m^t = 2^(m-2)` for every C — cyclic or not, of any order.
(Exhaustively verified above for |C| = 1,2,4,8 cyclic and |C| = 4 non-cyclic; degree read-off
additionally verified for |C| = 3,5.)

**Rigidity lemma (no lossy isogeny on the target subgroup).** Let G be of prime order l and
`psi` any isogeny. Then `ker(psi) ∩ G` is a subgroup of G, hence O or G. So `psi` is either
injective on G (no compression, no filter) or kills G (the DLP instance is destroyed, not
filtered). No isogeny yields a nontrivial lossy map on G.

**Filter corollary.** Let `chi` be a group homomorphism used as an exact sum-compatible filter.
If `G` is not contained in ker(chi), chi is injective on G and compresses nothing. If
`G subset ker(chi)`, chi is constant on G and its only information is the cofactor coset: at most
log2(h) bits, worth at most h. Every exact torsion/isogeny filter is therefore a constant.

**AF-1 gain criterion (analysis refinement, recorded after the b = 12 cell only).** In a k-list
collector, one label level cuts candidate generation by M and retains a fraction delta of
representations, so the gain per level is `M * delta`. A sub-MITM exponent requires
`M * delta -> infinity` with N; a constant `M * delta > 1` is only a constant gain. The measured
statistic of AF-1 is therefore `M * delta`, with null 1.

## AF-1 outcome (2026-12-11): the approximate-filter gap is a measured null

Plan and frozen predictions: `PLAN_AF.md`. Code: `af.rs`, `af_dense.rs`.
Data: `af_results.txt`, `af_dense_results.txt`.

**Compatibility battery** (100,000 random pairs per filter per size, prime-order curves at
b = log2 N = 12, 16, 20, 24; filters = top 1/2/3/4 bits of x, low 4 bits, x mod 7, random null):

- `M * delta` (the per-level k-list gain factor) lies in **0.988 .. 1.016** over all 28 cells,
  every |z| <= 1.9, with no trend in N or M. Null is exactly 1; a sub-MITM exponent needs
  `M * delta -> infinity`. Nothing is above 1 beyond sampling error.
- Positive control on the Z/8 cofactor curve: the exact cofactor homomorphism reads
  **delta = 1.00000** (M * delta = 8, a constant, as the filter corollary requires).
- Top bits of the torsion-quotient coordinate on the same curve: delta = 0.12299 against null
  0.125 (M * delta = 0.984) — an interval filter on E/C, null exactly as the Stage-1 identity
  predicts. Random nulls read 0.994 .. 1.014.

**Counted arity-4 collectors** (plain MITM versus a label-filtered two-level tree, same base and
targets): filtering never wins. Sparse regime (B = N^(1/4)), cost per relation, plain versus best
filtered cell: b=12: 67.5 vs 427.5; b=16: 425.0 vs 4294.2; b=20: 1650.0 vs 6425.3;
b=24: 13000.0 vs 51374.0. Most filtered cells at M >= 4 find zero relations.
Dense regime (B = N^(1/3), 16.5 and 39.1 representations per target), plain versus filtered:
b=12: 25.66 vs 148.53 / 466.78 / 269.65 at M = 2/4/8; b=16: 51.28 vs 368.12 / 920.46 / 1446.50.
Retention matches delta^2 = 1/M^2 at b = 16 (measured/null = 1.099, 0.876, 1.078). The single
outlier, b = 12 at M = 8 (retention 3.50x null, 34 relations), does not reproduce at b = 16 and
still loses 10x on cost; it is a small-base label-collision artifact, not a growing bias.

**Verdict.** No coordinate- or torsion-derived filter has approximate sum-compatibility above the
random null, in either regime, so no Wagner/HGJ/BCJ-style list reduction is available from them.
The only exact filter is the cofactor homomorphism, worth at most h and giving no gain in the
sparse regime. Together with the Stage-1 identity (every torsion/isogeny coordinate is Semaev on
E/C) and the rigidity lemma (no isogeny is lossy on the prime-order subgroup), the whole
torsion/isogeny/filter family is closed for breaking the prime-field barrier. The two unfenced
directions that remain are extension-field embedding and non-decomposition relation constructors.

## Odd-order Stage 1, completed (2026-12-11, `odd.rs` / `odd_results.txt`)

The full fibre identity now covers odd torsion orders with explicitly computed target curves.
For `C = <T>` of odd prime order k, the quotient map is computed with the group law alone:
`x' = x + sum_{Q in C*} (x(P+Q) - x_Q)`, `y' = y + sum_{Q in C*} (y(P+Q) - y_Q)` (x' even and
C-invariant, y' odd and C-invariant), and the target `y'^2 = x'^3 + a2 x'^2 + a4 x' + a6` is fitted
from three images and verified on EVERY point of E(F_p). No recalled Velu coefficient formula is
used: an initial attempt with the remembered `a' = a - 5 sum t_Q`, `b' = b - 7 sum w_Q` coefficients
failed the isogeny point-count identity (#E' = 339 against #E = 297) and was discarded.

| k | p | #E | fitted target (a2, a4, a6) | images off target | #E' = #E | homomorphism | fibre pairs | mismatches |
|---|---|---|---|---|---|---|---|---|
| 3 | 307 | 297 | (0, 182, 157) | 0 / 294 | yes | 900/900 | 1,225 | 0 |
| 5 | 307 | 310 | (0, 193, 267) | 0 / 305 | yes | 900/900 | 465 | 0 |
| 7 | 307 | 301 | (0, 94, 33) | 0 / 294 | yes | 900/900 | 231 | 0 |

Relation fibre sizes are at most 2 in every case (deck orders 6, 10, 14), so the per-variable
degree is `2^(m-2)` and the relation polynomial is Semaev's on the fitted target. The
torsion-quotient identity is now verified for |C| = 1,2,3,4,5,7,8, cyclic and non-cyclic.

## Special-j lead, measured (2026-12-11, `specialj/` workstream)

LEAD-ICP-xline-symmetry-special-j is a **measured null**: 78/78 cells completed (max 0.121 s,
max RSS 6.8 MB), across matched primes 1021, 10093, 100129. j = 0, j = 1728, generic and
exact-support random controls show IDENTICAL complete F4 degree and matrix sequences (m = 2:
max degrees 6, 8, 10 at B = 4, 6, 8; m = 3: 12, 12, 13 at B = 3, 4, 5), including 18
planted-relation cells in the correct large-prime subgroups. Target-specialised monomial supports
are identical across arms (9 at m = 2, 125 at m = 3), so no coefficient-support confound explains
the null. Exact point-column folds are 6U -> U at j = 0 and 4U -> U at j = 1728 (on x-coordinates
alone, 3U -> U and 2U -> U since negation is already quotiented): a constant column factor, never a
degree change. Branch-set Möbius stabilisers have orders 12 / 8 / 4 for j = 0 / j = 1728 / generic
at p = 109 and p = 157, as the lead predicted. Recommended disposition: closed_measured, with the
fold constants recorded as the only content.

## Cover-versus-Semaev experiment, executed (2026-12-11, `cover/` workstream)

The PRYM.md section-4 cell was built and run on the genus-2 double cover
`C : y^2 = (x^2-2)(x^2-39) x^2` of the full-2-torsion toy curve `E/F_2003` (`#E = 1964 = 4*491`),
with `pi(x,y) = (x^2, y)`; forty sampled cover points map to E with zero mismatches. The induced
map-image (squaring) base was compared with interval and random bases and a shape-matched random
-system control, at m = 2, 3 and B = 4, 6, 8, using the direct membership presentation in every
arm. S_4 was validated on 1,000 random group-law decompositions and 100 exact generic-fibre
comparisons with zero mismatches; every membership polynomial was checked to have exactly its
intended roots over F_2003.

**Outcome: negative on the pre-registered ladder.** Maximum step degrees are identical in all four
arms at every cell (B+2 at m = 2, B+8 at m = 3); map/interval row-count ratio is 1.000 at every
(m, B); map/control row ratios at m = 3 are 1.000, 0.8453, 0.9838, so the one intermediate
difference does not grow. All six controls produced nontrivial matrices, so the meter is validated
and there is no map-specific degree drop to attribute to the A10 shared-factor mechanism. All 24
cells finished in under 0.062 s and 7.6 MB; one random-arm cell completed its Groebner basis but
failed rational parametrization on a non-generic staircase and is reported unfinished.

**Planted-relation round (satisfiable systems).** 24 further cells with targets planted as sums of
m base points; every planted input certified (points sum to the target, every polynomial vanishes
at the planted tuple). Maximum F4 degrees remain identical across arms in the satisfiable regime
too (6, 8, 10 at m = 2; 12, 14, 16 at m = 3), and at m = 2 map, interval and random have identical
full degree and matrix sequences. At m = 3, map and random are identical everywhere; map's matrix
work EXCEEDS the control's at B = 6, 8, so the map arm avoids no work.

**Recovery gate closed.** The frozen `-c 0` rational parametrization failed on non-generic
staircases for all nine real m = 3 cells. An explicit reduced-Gröbner-basis recovery round
(inputs byte-identical, msolve `-v2 -t1 -c2 -d4 -g2`; the reduced basis of the ORIGINAL m-variable
system, before msolve's extra-variable repair) recovered and group-law verified **all 24 planted
relations, including all nine real m = 3 cells** — recovery is by exact normal-form zero of every
original input polynomial plus sign enumeration and a group-sum check against the original target,
not by process exit status. Every F4 degree sequence and matrix sequence is unchanged
(24/24 "same"), max 0.0486 s and 7,572 KiB.

**Final cover verdict: negative in both regimes.** No map/cover-induced decomposition advantage at
m = 2 or m = 3, successful or unsuccessful; the earlier "inconclusive at m = 3" is superseded. The
one surviving opening from PRYM.md section 3 (a cheaper decomposition algebra at matched base size
and arity) is therefore closed at the measured level for the cover-induced base. First-fall degree
and field-multiplication counts remain NA from msolve. The genuine genus-2 Mumford/Cantor stretch
was not attempted.

## Large-prime residual relations, measured (2026-12-11, `largeprime/` workstream)

LEAD-ICP-residual-partial-relations is **confirmed at the level it was stated**, and its torsion
composition is **closed**. 84/84 frozen collection cells completed (none hit the stop rule); every
emitted row passes an exact certificate, duplicates are removed, and rank is computed by
incremental exact Gaussian elimination mod l. A replay of the toy arm on 2026-12-11 reproduced
every operation, relation and rank count identically.

**Single large primes lower the measured prime-field relation-collection EXPONENT** (B ~ N^(1/3),
six prime-order curves from 2^12 to 2^24, three seeds per size):

| ladder | plain total-cost exponent | single-LP total-cost exponent | matched improvement |
|---|---|---|---|
| prime | 1.0319 [0.9845, 1.0794] | **0.6569 [0.6308, 0.6830]** | 0.3750 [0.3262, 0.4238] |
| Z/8 torsion quotient (against l = N/8) | 1.0333 [0.9690, 1.0975] | **0.6970 [0.6692, 0.7248]** | 0.3362 [0.2640, 0.4085] |

The prime-ladder value agrees with the lead's predicted `(1+beta)/2 ~ 2/3`. At the largest size
(N = 15,100,229, B = 247, exact rank 248) the single-LP arm uses about 200-250x fewer counted
operations than the plain arm. **This is an IC-baseline improvement, not a rho win**: both
exponents are above 1/2, and no linear algebra or full solve was benchmarked. The double-large-
prime variant is not feasible with this constructor — an m = 2 residual miss carries exactly one
unknown point, so no genuine two-large-prime row occurs.

**Torsion composition adds nothing beyond the constant.** Against the prime subgroup order l, the
torsion-minus-prime plain slope difference is 0.0013 [-0.0702, 0.0729], and the single-LP
difference is +0.0401 [0.0058, 0.0749] — below the frozen 0.05 falsifier threshold and in the
direction of the quotient being MORE expensive. Collision/birthday ratios are 0.992 (prime ladder)
and 0.956 (quotient ladder), with no persistent deviation. This is the Stage-1 prime-order parity
prediction holding on a second, independent mechanism: the quotient's only asymptotic gain over
the unquotiented cofactor group is the constant k = 8, and there is no extra gain over a matched
prime-order curve.

## Lead chase, 2026-12-11: the two unfenced directions

### LEAD-ICP-extension-field-embedding — closed, solver-independent (stronger than the recorded H6 obstruction)

The recorded obstruction is cost-model only: Gaudry on `E(F_{p^n})` costs `p^{2-2/n+o(1)}` under the
heuristic H6, against rho's `p^{1/2}` (`formal/CryptoResearch/IC/ExtensionFieldEmbedding.lean` proves
only the real inequality, with H6 explicitly unproved). The stronger statement, measured in
`ext.rs` / `ext_results.txt`, needs no heuristic at all:

For the subfield factor base `F_n = {P in E(F_{p^n}) : x(P) in F_p}` of an embedded prime-field
instance with DLP subgroup of order `l`:
- n even: `|F_n| = 2p - z` (nonsquares of F_p acquire roots in F_{p^2}); validated by the twist
  identity `#E + #E^t = 2p + 2` and the union formula on every test curve;
- n odd: `|F_n| = #E(F_p) - 1`;
- in both cases `|F_n| = Theta(l)`, i.e. `beta = log|F| / log l = 1` (1.00 to 1.47 measured).

Any index calculus needs `Omega(|F|)` relations — one per unknown atom logarithm — so the relation
phase alone costs `Omega(|F|) = Omega(l)`, against rho's `O(sqrt(l))`. Beating rho requires
`beta < 1/2` from the relation count alone, and `beta <= 1/4` for sparse linear algebra. **No
decomposition algorithm, of any exponent, can repair this**: even free relations leave an Omega(l)
relation count. The recorded `revisit_when` (a decomposition exponent below `1/(2n)`) is therefore
unreachable for the embedded instance, and the closure no longer rests on H6.
Dynamic range of the statistic: a genuine Gaudry/Diem instance (DLP in the full group of
`E(F_{q^n})`) has `beta = 1/n` — 0.5 at n = 2, 0.333 at n = 3, 0.25 at n = 4 — so the same
statistic admits the feasible regime. The embedding enlarges the base field without enlarging the
DLP subgroup, and the subfield base is chained to the subgroup size.

### LEAD-ICP-lattice-ic-relation-construction — obstruction identified: public-lattice relations are known-scalar dependencies

On a prime-order subgroup G, every endomorphism of E acts as multiplication by a known scalar
mod l. Hence every relation certified by public endomorphism, ideal-lattice, Hecke or
Atkin-Lehner data is a dependency with KNOWN coefficients: it merges factor-base columns (the
automorphism/GLV fold, a constant at most |Aut| or the GLV factor) but supplies none of the
`Omega(|F|)` random-looking relations index calculus needs. Applying such an identity to the target
R gives `phi(R) = [lambda] R`, a known-scalar identity; expressing `phi(R)` in the factor base is
point decomposition again. So a lattice relation constructor either folds atoms (constant, already
in use) or is a decomposition in disguise. This is exactly what the cited measurement shows:
`experiments/hecke-d39-scalar-closure-20261030/RESULT.md` — the Hecke+Atkin-Lehner rank closure on
the D_K = -39 class is reproduced by doubling rows alone, no IC advantage.
The lead's discriminating test (a certified pipeline with relation density above the matched
decomposition rate on the F43/F97/F101 fixtures, rank-two F25 negative control) remains the right
gate; any positive there must come from a NON-endomorphism mechanism, and the burden is to exhibit
one relation whose coefficients are not known scalars. HNF memory growth
(`problems/lattice-ic-integer-hnf-memory-growth.md`) is an infrastructure blocker, not evidence.

### LEAD-ICP-prym-witness-relation-diversity — duplication cap is generator-specific; only target attachment remains

The owner-brief measurement (4,587,520 attempts on two toy curves; 97 and 67 accepted witnesses
reducing to 13 and 9 distinct equations; ranks 13/15 and 9/15) is still unlocated: not in the
research-kb catalogue (revision d47bbc48) and not in the local worktrees searched on 2026-12-11.
But the chase found a later follow-up that the catalogue does not index:
`research/lead_sweep_20261110/LEAD-ICP-prym-witness-relation-diversity/{PROTOCOL,RESULT}.md`
(100 seeds, synthetic collision harvest in Z_4093, K = 15, no Prym geometry and no target Q):

- distinct/A = 1.0 (mean 95.04 of 97 distinct), and doubling A adds 91.83 distinct equations;
  capped-support positive controls saturate exactly at S = 13 and S = 9. **The duplication cap is a
  property of the witness generator, not of the group or factor-base size.**
- Mean rank is exactly 14.0 = K - 1 in 100/100 seeds, and the frozen criterion "rank 15" was
  unreachable by design: every target-free relation lies in ker(f) of dimension K - 1, so 14 IS
  full rank. The record itself flags criterion (b) as mis-specified and keeps the frozen
  "falsified" verdict without rescoring. **The K-1 versus K gap is precisely the missing target
  row**, not an independent obstruction.

So the lead's recorded duplication/rank obstruction is lifted at the toy level, and what remains is
exactly what the lead names: locate the real Prym records, and supply a mechanism attaching a
prescribed target Q. Any such attachment built from Prym/isogeny identities must additionally
escape the known-scalar dependency obstruction of the lattice section: a target row whose
coefficients are known scalars adds no information about log Q. The follow-up record claims no
sub-sqrt(p) bearing, and neither do we.

## Final state after the lead chase

Every torsion/isogeny/filter route to faster prime-field relation solving is now either measured
or proved to be a constant, and both remaining structural leads are closed or blocked. The one
measured EXPONENT improvement anywhere in this round is not in the torsion family at all: single
large primes lower the relation-COLLECTION exponent from 1.03 to 0.66 (as the residual-relations
lead predicted), still above rho's 1/2, and the torsion quotient does not compose with it.

1. Torsion-quotient coordinates: proved to be Semaev on E/C (any rational C), verified
   exhaustively; gain exactly the cofactor, prime-order parity, no exponent.
2. Approximate filters (AF-1): M*delta = 1.00 +- 0.02 over 28 cells, sparse and dense regimes;
   no sub-MITM list reduction. Exact filters: cofactor only, at most h.
3. Extension-field embedding: beta = 1 for the subfield base; closed solver-independently by the
   relation count Omega(|F|) = Omega(l), with the feasible Gaudry regime (beta = 1/n) as contrast.
4. Lattice/Hecke relation constructors: public-data relations are known-scalar dependencies
   (column folds), consistent with the Hecke D_K = -39 doubling-row measurement.
5. Prym witnesses: the duplication/rank cap is generator-specific (distinct/A = 1.0, rank K-1 = full
   rank without a target row, per the 2026-11-10 follow-up found locally); the real records remain
   unlocated and target attachment is the sole remaining structural obstruction.

A break of the prime-field barrier, if one exists, must therefore come from outside this entire
family: a factor base with beta < 1/2 together with a sub-MITM decomposition (measured closed for
interval, algebraic and torsion bases), or a relation constructor whose coefficients are not known
scalars and which attaches a prescribed target (not demonstrated by any record). The only known
sub-rho online cost on standardised prime-field curves remains generic precomputation
(Bernstein-Lange: online l^(1/3) after an l^(2/3) per-curve table), which uses no curve structure.

## Where a barrier break could still live (unfenced, with falsifiers)

- **Sub-MITM decomposition** (e < m/2 at m = 3). Exact sum-compatible filters are excluded on a
  prime-order group (Theorem C); the only gap is *approximate*/positive-density filters, and the
  measured pseudo-genericity of interval predicates (C4, additive energy ratio 0.993-1.013)
  predicts null. Falsifier: a counted per-attempt slope below 1.5 at m = 3 on a toy ladder.
- **Extension-field embedding** (`LEAD-ICP-extension-field-embedding`, open_next_step): the only
  route that would import the large FGHR/FHJRV torsion-symmetry gains, which are extension-field
  phenomena (KR-IC-955fd6), into a prime-field instance.
- **Non-decomposition relation constructors** (`LEAD-ICP-lattice-ic-relation-construction`,
  `LEAD-ICP-prym-witness-relation-diversity`, both open_blocked): relations not built from point
  decomposition are outside the Stage-1 identity and outside the e-arithmetic.
- `LEAD-ICP-xline-symmetry-special-j` (open_unexamined) remains the registered home for special-j
  Möbius/summation degeneration; the j = 0 measurement above (degree 6 for u = x^3) is the
  automorphism-branch data point for it.

No speedup over rho, no exponent change, and no new attack on any deployed curve is claimed.
All curves here are toy public parameter sets of a few thousand points.
