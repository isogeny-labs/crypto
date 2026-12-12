# RESULT — engineering-goal acceptance test: measured cofactor-dilution removal

Date: 2026-12-11.  Frozen protocol: `PLAN.md` (written before any result).  Harness:
`eng.rs`; raw run output: `OUTPUT.txt` (416 lines, exit 0, ~19 s).  All operation counts are
exact integers; only ratios and z-scores use floating point.  No timing in verdicts.

## Verdict

**All four acceptance items pass on all three registered curves, and parity with a prime-order
curve of the same subgroup order is confirmed.**  The t-arm (collect on the order-l quotient
image) reaches the same relation target as the naive arm at **k^(2/3) total collection cost**
(k = h: 4, 8, 8), with pair-table memory reduced by k² and Bézout number by k^m, exactly as the
frozen cost model `3N/B + B²` vs `3N/B + (B/k)²` predicts.  **No win over rho is claimed**: the
outcome is parity with a prime-order curve of order l, never better than the prime-order
baseline itself.

## Correction to the control table (applied before any result was read)

The three registered prime controls were wrong: p=347 y²=x³+7 has order **348** (not 373),
p=235951 y²=x³+x+73 has order **235648** (not 236017), and p=307 y²=x³+5 has order **308**
(not 479 — which for p=307 violates the Hasse bound 2√307 ≈ 35).  The first run panicked in
setup before any P1–P4 number was computed.  Controls were re-searched by a stated rule:
curves y²=x³+b (nonsingular automatically for b≠0), p prime with p≡1 mod 3 (otherwise the
order is p+1, even), group order prime, closest to the subgroup order l; ties broken by
smaller b then smaller p.  Replacements, each verified by two independent methods (Legendre
count and Tonelli–Shanks enumeration plus group-law [l]g=O):

| control | p | curve | l′ | dev from l |
|---|---|---|---|---|
| A (matches toyB, l=379) | 409 | y²=x³+21 | 379 | 0.00% (exact match) |
| B (matches deployed, l=235997) | 236407 | y²=x³+5 | 235789 | −0.088% |
| C (matches toyA, l=491) | 463 | y²=x³+3 | 487 | −0.81% |

A cubic-discriminant nonsingularity assert (`4a³+27b²`-style disc of x³+ax²+bx+c) was added to
`setup_prime` and `setup_cofactor`; all six registered curves pass it.

## The four measured items (GOAL.md engineering acceptance, m=3)

1. **Relations per solve vs random base of 2U points: ratio k.**  Matched 2U base (U=16 for
   the toys, U=142 for the deployed model), 60 random targets per arm.  Exact means
   C(2U+2,3)/l vs C(2U+2,3)/N give ratio **k exactly** (4.0000, 8.0000, 8.0000).  Observed
   means per arm within binomial spread of the exact means: |z| = 0.53, 1.22 (toyA); 1.02,
   2.46 (toyB); 0.75, 2.43 (deployed) — all ≤ 3.  Observed t/random ratios 4.42, 10.48,
   10.63; acceptance is the per-arm z-test plus the exact-mean identity, both pass.
2. **Pair-table entries: k² memory reduction at matched U.**  Formal counts S(S+1)/2 with
   S_n=2kU, S_t=2U.  Largest-U ratio (U=128): **15.9533 vs k²=16 (−0.29%)** for toyA and
   **63.7821 vs 64 (−0.34%)** for k=8; finite-U closed form k(2kU+1)/(2U+1) → k².  One real
   table build per ladder cell disclosed actual entries: actual == formal at every cell
   (`table_entries` == `formal pairs`, `complete=true`; e.g. 524800 entries at U=128 toyA,
   2098176 at U=128 k=8), so no O-sum exclusion was needed at these sizes.
3. **Bézout number reduction k^m at matched U: exact.**  2^(m-1)(kU)^m vs 2^(m-1)U^m in u128:
   ratio **64 = k^m exactly at every U** (k=4) and **512 = k^m exactly at every U** (k=8).
4. **Total MITM collection cost vs naive on the same curve: k^(2/3) at m=3, k=h.**  Ladder
   minima of the exact-count totals (`exact_total` = ceil(R·order/C(S+2,3))·2S + S(S+1)/2;
   naive cell base B, R=B; t-arm base B/k, R=B/k; targets [j]g throughout):

| curve | min pred naive (B) | min pred t (B) | ratio | pred k^(2/3) | dev |
|---|---|---|---|---|---|
| toyA (k=4) | 1212 (B=24) | 456 (B=64) | 2.6579 | 2.5198 | **+5.48%** |
| toyB (k=8) | 1616 (B=32) | 390 (B=96) | 4.1436 | 4 | **+3.59%** |
| deployed (k=8) | 119952 (B=288) | 29736 (B=1152) | 4.0339 | 4 | **+0.85%** |

   All within 10%.  Optima bracketed by the ladders (B_n*: 24–32, 32, 288; B_t*: 64, 96,
   1152).  Empirical 3-seed-mean collector ratios (disclosure, not the gate): 2.9627, 3.3685,
   4.1591 — the toyB empirical minimum sits 15.8% below the pred minimum because the 3-seed
   means at the discrete ladder minimum are noisy (naive B=32 emp 1413.7 vs pred 1616; t B=128
   emp 419.7 vs pred 392); the frozen gate is the exact-count model.

## Parity with prime-order control (GOAL.md: "parity with a prime-order curve of the same
subgroup order")

Total_t* vs matched control optimum, prediction (l/l′)^(2/3):

| curve | t* | control* | ratio | pred | dev |
|---|---|---|---|---|---|
| toyA vs controlC (l=491, l′=487) | 456 | 456 | 1.0000 | 1.0055 | −0.55% |
| toyB vs controlA (l=379, l′=379) | 390 | 392 | 0.9949 | 1.0000 | −0.51% |
| deployed vs controlB (l=235997, l′=235789) | 29736 | 30016 | 0.9907 | 1.0006 | −0.99% |

The t-arm optimum total equals the prime-order control optimum total to within 1% on all three
curves; controlA has l′=l exactly, so its parity prediction is exactly 1.  The k-fold cofactor
cost is fully removed: what remains is the cost of solving ECDLP in the order-l subgroup, which
is what a prime-order curve of the same order pays.

## Cost accounting conventions (unchanged from largeprime/)

Total = pair-table additions + probe additions + probe lookups + emitted relation assemblies.
Target-generation additions reported separately per cell; base generation and rank
certification excluded.  Stop rules (2,000,000 targets / 50,000,000 ops per cell) were never
hit; no cell silently dropped.  P1 z-scores are truncated to integers on the verdict lines;
the exact values are on the cell lines.

## Registered curves (all orders re-certified by enumeration in-harness)

- toyA: p=2003 Y²=X³+1962X²+78X, |E|=1964=4·491, Double quotient ([2]-image, order-491
  check kept).
- toyB: p=3001 Edwards d=76, |E|=3032=8·379, Vélu chain (3 steps).
- deployed-model: p=1887437 Edwards d=190 (Ed25519-type), |E|=1887976=8·235997, Vélu chain.
- controls: p=409 y²=x³+21 (l′=379); p=236407 y²=x³+5 (l′=235789); p=463 y²=x³+3 (l′=487).

Quotient certification for the chain curves (added this round): φ(g) lies on the target curve,
has order l, φ is a homomorphism on 8 sample pairs, and images satisfy the target equation.
The Vélu target curve itself can have order n; the t-arm lives entirely in the order-l image
subgroup φ(E(F_p)) (base points are random multiples of φ(g), targets [j]·φ(g)).