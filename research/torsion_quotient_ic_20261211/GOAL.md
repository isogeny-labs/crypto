# GOAL: break the prime-field index-calculus barrier — or certify its persistence

Date: 2026-12-11. Owner goal statement for the next phase, derived from this round's closures
(`REPORT.md`, `PRYM.md`). Two sufficiency conditions survive everything measured; each is stated
here as a gate with success criteria, pre-registered experiments and falsifiers. A third, purely
engineering goal, is the positive that already survived.

## Goal statement

For `E/F_p` with prime-order subgroup `G`, order `l`: produce a relation-collection and
decomposition pipeline, counted in group-operation equivalents, that beats parallel rho
(`0.886 * l^(1/2)` time, `O(1)` memory) at a size where the measurement is meaningful; or certify
that no pipeline inside the closed families can. No attack on any deployed curve is claimed before
the gate below is passed on counted work.

## The barrier arithmetic (the gate any candidate must pass)

Let `|F| = l^beta` (base-size exponent), `e` the per-attempt decomposition exponent (one attempt
costs about `l^(beta*e)`), `m` the arity. Then:

- relations needed ~ `|F|` (one per unknown atom log);
- yield per random target ~ `|F|^m / (m! * l)` (accepting any lift for cover routes; on plain E the
  target set has size l, same formula);
- relation-phase cost ~ `m! * l^(1 + beta*(1 - m + e))`;
- linear algebra ~ `|F|^2 = l^(2*beta)` at best (dense), sparse only if `beta <= 1/4`.

Gates, both necessary:

- **G1 (base size / linear algebra): `beta < 1/2`, and `beta <= 1/4` for sparse linear algebra.**
  Measured closed for every family tried: subfield bases of embedded extensions (`beta = 1`,
  solver-independent, `ext.rs`); interval bases are pseudo-generic (C4); torsion-quotient and
  map-image bases sit at the same `beta` as the underlying curve.
- **G2 (decomposition): `beta * (1 - m + e) < -1/2`, i.e. `beta > 1 / (2*(m - 1 - e))`.**
  For MITM-class decomposition (`e ~ m/2`) this is `beta > 1/(m - 2)`. With G1's `beta <= 1/4`:
  **`m >= 7` is necessary**, and at m = 7 the window is `beta in (1/5, 1/4]` with per-attempt cost
  `l^(beta * 3.5)`. Measured against this: Semaev decomposition slope `e ~ 2` at m = 3 (vs the
  `e < 0.5` needed); algebraic solving degrees grow with the base; membership is Bézout-blocked at
  `degree >= |F|` for one-coordinate presentations.

## Surface A — a factor base with beta < 1/2 plus sub-MITM decomposition

The only candidate family left standing is the **lattice-describable** one (windowed-tree /
generalized arithmetic progressions / rank-r representations): membership is an archimedean
inequality, not a polynomial identity, so the Bézout block does not apply directly. The governing
question (IDEA-20260808-486ae2) is whether the reachable-box exponent `eps(m)` of the associated
small-root method exceeds `m / (2*(m-1))`, which is the sub-MITM bar at matched base.

Pre-registered experiment A:

1. Fix a size ladder `l` in {2^18, 2^22, 2^26} and base sizes `|F| = l^beta` with `beta in {1/4,
   1/5, 1/6}`; construct lattice-describable bases of each beta (rank-1 to rank-3 generalized APs).
2. Measure, with a shape-matched random control first (validated meter): the per-attempt
   decomposition cost exponent at m = 3 and m = 4, and the reachable-box exponent eps(m).
3. Compare against the G2 window: `beta > 1/(2*(m-1-e))`.

Success: a counted per-attempt exponent `e` at m = 3 or 4 inside the window at beta <= 1/4, with
the control passing. Falsifier: eps(m) <= m/(2(m-1)) at every reachable m, or measured `e` above
the window with no growth. Stop rule: no cell beyond 30 minutes; report every cell.

## Surface B — a relation constructor with non-known-scalar coefficients and target attachment

Every relation produced from public endomorphism / ideal-lattice / Hecke / isogeny data acts as a
known scalar on G, so it folds columns but supplies none of the Omega(|F|) relations (lattice lead;
Hecke D_K = -39 doubling-row control). A break of Surface B needs an identity that:

- (i) produces a relation `sum a_i log P_i + b log Q = 0` involving a prescribed target Q (or the
  unknown atom logs) with `b != 0`;
- (ii) has coefficients `(a_i, b)` **not** all known scalars — otherwise it is a fold;
- (iii) is certified (group-law or certificate check) and its distinct-equation count grows with
  attempts;
- (iv) reaches rank above the matched decomposition rate on the toy fixtures.

Pre-registered experiment B: enumerate the certified public-data identities available on the toy
fixtures (endomorphisms, Hecke/Atkin-Lehner, isogeny kernel identities, Prym witnesses with a
target-attachment mechanism) and classify each relation by (i)-(iv). Success: at least one family
passing all four gates with rank growth. Falsifier: every identity reduces to known scalars (the
recorded expectation, from the Hecke control and the rigidity lemma). Stop rule: classification is
desk work; the rank-growth test runs only on families passing (i)-(iii).

## Engineering goal — the positive that already survived

Deliver cofactor-dilution removal as a measured constant for cofactor curves (Curve25519/Ed25519
type): implement the torsion-quotient base selection (`t = x(2P)` when full 2-torsion is rational,
Vélu coordinate otherwise) in the IC pipeline, and measure end-to-end on a matched toy cofactor
curve at matched unknowns:

- relations per solve vs a random base of 2U points (predicted ratio k, already measured to within
  binomial spread);
- pair-table entries U^2 vs (kU)^2 (k^2 memory reduction);
- Bézout number reduction k^m at matched U;
- total MITM collection cost vs naive on the same curve (predicted k^(2/3) at m = 3, k = h).

Acceptance: all four measured within 10% of the closed-form predictions, on at least two toy
cofactor curves and one deployed-model curve at toy size, with exact operation counts. This is
engineering, not an attack: the outcome is parity with a prime-order curve of the same subgroup
order, never a win over rho.

## Closure criterion

If experiments A and B both falsify (expected, given this round's closures), the goal closes as a
**no-go certification**: the closed families plus the two gates bound every known route, and the
statement to publish is the gate arithmetic itself — a break requires beta in (1/(m-2), 1/4] with
m >= 7 and per-attempt exponent below the MITM floor, or a non-known-scalar relation constructor
with target attachment.
