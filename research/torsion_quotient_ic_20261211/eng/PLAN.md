# PLAN — engineering-goal acceptance test: measured cofactor-dilution removal

Date: 2026-12-11.  Written before any result is read.  Harness: `eng.rs` in this directory.
Frozen contract: GOAL.md "Engineering goal" acceptance criteria + REPORT.md lines 100–106
(cost model `3N/B + B^2` vs `3N/B + (B/k)^2`).  Prime-field ECDLP, toy-scale exact arithmetic
only; no deployed-curve claims; no timing in verdicts (exact integer counts only).

## The four predictions (all at m = 3)

- **P1 relations/solve x k.**  Matched base of 2U points: t-arm = quotient images of U generic
  fibres (2U points on E/C, order l); random arm = 2U random points on E(F_p) (order N = h l).
  Exact means: `C(2U+2,3)/l` vs `C(2U+2,3)/N`; ratio = N/l = **k** exactly.  Observed over
  ntargets random targets accepted within binomial spread (REPORT already certified this).
- **P2 pair-table entries / k^2.**  Matched U: naive full-fibre base (2kU points) vs t-arm
  quotient base (2U points).  Exact entry counts `C(2kU+1,2)`-style pair enumerations (pairs
  i<=j, i.e. S(S+1)/2 for base size S); ratio -> k^2 as U grows; closed form k^2 with the
  exact finite-U integer ratio reported.
- **P3 Bezout number / k^m.**  Matched U: `2^(m-1) (kU)^m` vs `2^(m-1) U^m`; ratio = k^m
  exactly (u128 exact integer arithmetic; 512 at k=8, m=3).
- **P4 collection cost x k^(2/3).**  m=3 MITM relation collection, base of B points
  (naive, on E(F_p)) vs B/k points (t-arm, on E/C); each arm collects one relation per
  unknown of its own group (R = B naive, R = B/k t-arm).  Frozen accounting per arm:
  - targets needed = R / yield_mean, yield_mean = C(S+2,3)/order (exact mean, S = base size);
  - per-target cost = S probe additions + S probe lookups (MITM 1+2 split: precomputed
    negations, probe T - x_i against the sorted pair table, canonical i <= j <= l);
  - pair-table build = S(S+1)/2 group additions (all pairs i<=j, including doublings);
  - Total(B) = targets_needed * 2S + S(S+1)/2.  First term is arm-independent to leading
    order: targets_n * 2B = targets_t * 2(B/k) because yield_t(B/k) = yield_n(B)/k^2 to
    leading order (quotient yield C(S+2,3)/l at base B/k).  Minimised over the ladder,
    Total_naive/Total_t -> **k^(2/3)** (4 at k=8); Total_t* = const * l^(2/3), independent
    of h — the prime-order-parity claim.
  - Empirical collection actually runs each cell: targets [j]*g tried until R relations or
    the cell cap; every addition, lookup and assembly counted exactly.  The exact-mean
    Total(B) is the predicted value; empirical/predicted agreement is disclosed.

## Curves (registered in round 1; orders certified by enumeration in-harness)

| cell | p | curve | N | h=k | l | role |
|---|---:|---|---:|---:|---:|---|
| toy A | 2003 | Y^2=X^3+1962X^2+78X | 1964 | 4 | 491 | full 2-torsion (Z/2)^2, t=x(2P) quotient |
| toy B | 3001 | Edwards d=76 | 3032 | 8 | 379 | cyclic Z/8, Velu chain quotient |
| deployed-model | 1887437 | Edwards d=190 (Ed25519 type) | 1887976 | 8 | 235997 | b21, main P4 ladder |
| control A | 409 | y^2=x^3+21 | 379 | 1 | 379 | matched prime control for toy B (exact l match) |
| control B | 236407 | y^2=x^3+5 | 235789 | 1 | 235789 | matched prime control for deployed-model |
| control C | 463 | y^2=x^3+3 | 487 | 1 | 487 | matched prime control for toy A |

**Correction (2026-12-11, applied before any result was read).**  The originally registered
controls (p=347 y^2=x^3+7, p=235951 y^2=x^3+x+73, p=307 y^2=x^3+5) had orders 348, 235648,
308 — none prime; the first run panicked in setup before any P1-P4 number was computed.
Replacements chosen by rule: y^2=x^3+b (nonsingular for b!=0), p prime with p==1 mod 3, group
order prime, closest to the subgroup order l; ties by smaller b then smaller p.  Each verified
by Legendre count and Tonelli-Shanks enumeration plus group-law [l]g=O.  See RESULT.md.

## Ladders (B = naive base size = relations needed; t-arm base = B/k)

- toy A (k=4): B in {8,16,24,32,48,64,96,128}; predicted optima B_n* ~ (12N)^(1/3) ~ 29,
  B_t* ~ k(12N)^(1/3) ~ 72.
- toy B (k=8): B in {16,32,48,64,96,128,192,256}; optima ~33, ~133.
- deployed-model (k=8): B in {64,128,192,224,256,288,320,384,512,768,1024,1152,1280,1536,2048};
  optima ~283, ~1131.
- controls: same ladders restricted below the naive optimum (no t-arm; parity check only).

## Verdicts and tolerances

- P1: observed t/random ratio vs exact-mean k, within binomial spread (REPORT criterion).
- P2, P3: exact integer ratios vs k^2, k^m — within 10% required.
- P4: ladder minimum ratio vs k^(2/3), within 10%; Total_t* vs const*l^(2/3) with the
  constant reported per curve and compared across curves and against the matched prime
  control (parity: Total_t*/Total_control* ~ (l/l')^(2/3)).
- Every cell prints exact operation components; stop rule: cell cap 2,000,000 targets or
  50,000,000 operations; unfinished cells reported, none silently dropped.