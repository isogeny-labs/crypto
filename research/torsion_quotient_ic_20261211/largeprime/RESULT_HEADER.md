# RESULT — m=2 residual partial relations and torsion composition

Date: 2026-12-11.  Frozen protocol: `PLAN.md` (written before results).  Harness:
`largeprime.rs`; analysis: `summarize.rs`.  Combined raw log: `results.txt`; derived output:
`summary.txt`.  All arithmetic and ranks are exact; only regressions and normalised ratios use
floating point.

## Verdict

**Yes, the single-large-prime variation lowers the measured exponent of the prime-field IC
relation-collection baseline.**  With B approximately N^(1/3), total collection cost has fitted
exponent **1.0319 [0.9845, 1.0794]** in the plain arm and **0.6569 [0.6308, 0.6830]** in the
single-LP arm.  The matched plain-minus-LP slope improvement is **0.3750 [0.3262, 0.4238]**.
This agrees with the predicted (1+beta)/2, approximately 2/3, and is not merely a constant gain.

**Torsion composition adds no further exponent improvement.**  On the full-Z/8 quotient, the
corresponding exponents are **1.0333 [0.9690, 1.0975]** plain and **0.6970 [0.6692, 0.7248]**
single-LP when measured against the prime subgroup order l=N/8.  The torsion-minus-prime plain
slope difference is 0.0013 [-0.0702, 0.0729].  The single-LP difference is **0.0401
[0.0058, 0.0749]**: this small positive finite-ladder offset is disclosed, is below the frozen
0.05 falsifier threshold, and is in the direction of the quotient being *more* expensive, not
better.  Collision measurements and the matched toy control support the Stage-1 prediction of
prime-order parity after replacing N by l.  The only asymptotic gain over using the unquotiented
cofactor group is therefore the constant k=8, not a new exponent.

**No speedup over rho is claimed.**  Both measured total-collection exponents for the growing-B
single-LP arms are above 1/2.  Cost-per-independent-relation exponents are reported below as
secondary diagnostics; they are not attack exponents.  Linear algebra and a full ECDLP solve were
not benchmarked.

## Collector and exact accounting

For R=aG+bQ with known a,b and fixed unknown q=log_G(Q), each of the 2B residuals is R+sP_v,
s=+/-1.  A hit R+sP_v=tP_w gives the exact row

  a + b q + s f_v - t f_w = 0 (mod l).

A miss is canonicalised under negation and stored as a+bq+s f_v=log(L).  Subtracting two partials
with the same residual x-fibre eliminates L.  Every previous member of a bucket is paired, so the
reported collision count is exactly the all-pairs count.  Rows are canonicalised up to a nonzero
scalar, duplicate rows are removed, and rank is computed by incremental exact Gaussian elimination
over F_l.  Every emitted row also passes a certificate using retained base logs and the fixed
secret; those logs are never used to collect relations or determine rank.

Collection cost is exactly

  residual additions + target-generation additions + factor-base lookups
  + large-prime lookups + emitted relation assemblies.

Rank/duplicate certification is audit work and is excluded from collection cost.  Curve setup and
base generation are also excluded; all components are printed in the raw log and in the all-cell
table.  Each arm stops after a complete target at exact rank B+1.

The double-large-prime variant is **not feasible without changing this constructor**: an m=2
residual miss has exactly one unknown point.  No genuine row with two large primes occurs, and no
artificial second residual was relabelled as a double-LP relation.

## Ladders and fitted exponents

Prime ladder: six exactly counted prime-order curves near 2^12, 2^14, 2^16, 2^18, 2^20, 2^24.
Torsion ladder: four exactly counted Edwards curves with #E=8l near 2^15, 2^18, 2^21, 2^24,
using the full cyclic Z/8 Velu quotient and regressing against l.  Three target seeds per size and
arm.  Realised beta=log(B)/log(l) is 0.333232..0.336442 on the prime ladder and
0.329636..0.333611 on the torsion ladder.

Intervals are pooled OLS Student-t 95% intervals with n-2 degrees of freedom, as pre-registered.

| ladder | metric | arm | n | slope | 95% interval | R^2 |
|---|---|---|---:|---:|---|---:|
| prime | total cost | plain | 18 | 1.031943 | [0.984516, 1.079371] | 0.992536 |
| prime | total cost | single-LP | 18 | **0.656912** | **[0.630788, 0.683035]** | 0.994402 |
| prime | cost/independent relation | plain | 18 | 0.708327 | [0.660817, 0.755837] | 0.984237 |
| prime | cost/independent relation | single-LP | 18 | 0.333296 | [0.307594, 0.358998] | 0.979269 |
| Z/8 quotient | total cost | plain | 12 | 1.033255 | [0.968976, 1.097534] | 0.992264 |
| Z/8 quotient | total cost | single-LP | 12 | **0.697036** | **[0.669241, 0.724832]** | 0.996807 |
| Z/8 quotient | cost/independent relation | plain | 12 | 0.703956 | [0.639921, 0.767992] | 0.983604 |
| Z/8 quotient | cost/independent relation | single-LP | 12 | 0.367738 | [0.339620, 0.395855] | 0.988360 |

Matched log-cost-difference fits:

| ladder | plain-minus-single slope | 95% interval | R^2 |
|---|---:|---|---:|
| prime | 0.375032 | [0.326221, 0.423843] | 0.943126 |
| Z/8 quotient | 0.336219 | [0.263956, 0.408482] | 0.914864 |

Independent-fit slope differences (normal approximation using the two standard errors):

| comparison | slope difference | approximate 95% interval |
|---|---:|---|
| torsion minus prime, plain | 0.001312 | [-0.070244, 0.072867] |
| torsion minus prime, single-LP | 0.040125 | [0.005756, 0.074493] |

At the largest prime size (N=15,100,229, B=247, exact rank 248), the three plain total costs are
110,846,325 / 98,833,667 / 82,182,439 operations, versus 438,984 / 459,251 / 403,256 for
single-LP.  Thus the measured toy-size ratio is about 204..252x.  Costs per independent relation
are 446,961 / 398,523 / 331,381 plain versus 1,770 / 1,852 / 1,626 single-LP.  These are finite
IC-baseline measurements, not a comparison with rho.

## Collision and yield normalisation

For M partials and U=(l-1)/2-B non-base x-fibres, the birthday expectation is C(M,2)/U.
Observed/expected below uses sums over all completed single-LP cells in the row, not a fit.

| arm/group | cells | partials | observed collisions | expected collisions | observed/expected | full-yield/expectation |
|---|---:|---:|---:|---:|---:|---:|
| prime ladder | 18 | 519,898 | 7,137 | 7,195.950 | **0.991808** | 0.975194 |
| Z/8 quotient ladder | 12 | 139,750 | 3,264 | 3,415.758 | **0.955571** | 1.097984 |
| toy Z/8 quotient, l=379 | 6 | 768 | 335 | 301.788 | **1.110049** | 0.859701 |
| matched prime toy, l=373 | 6 | 787 | 309 | 335.561 | **0.920845** | 0.746543 |

Small-count cells fluctuate (for example one low-count torsion cell has ratio 0.614 and one toy
quotient cell 1.546), but there is no persistent deviation.  The full-yield ratios in the two toy
rows are based on only 47 and 44 full relations and are correspondingly noisy.

## Registered Z/8 toy and matched prime control

The toy is p=3001, Edwards d=76, #E=3032=8*379, quotient by the full Z/8 torsion.  The control
found by the frozen search is the prime-order curve over p=347, y^2=x^3+7, #E=373 (1.6% below
379).  Mean costs over three seeds:

| B | arm | quotient mean cost | prime mean cost | quotient/prime | cost/rank quotient | cost/rank prime |
|---:|---|---:|---:|---:|---:|---:|
| 8 | plain | 1707.33 | 1785.00 | 0.9565 | 189.70 | 198.33 |
| 8 | single-LP | 546.00 | 463.33 | 1.1784 | 60.67 | 51.48 |
| 16 | plain | 1567.33 | 2035.67 | 0.7699 | 92.20 | 119.75 |
| 16 | single-LP | 665.00 | 769.33 | 0.8644 | 39.12 | 45.25 |

The order ratio is 379/373=1.0161 and its square root is 1.0080.  Three-seed cost ratios are too
noisy to estimate a precise constant, and are not used for an exponent claim.  Importantly, the
predicted k=8 is the quotient's cofactor-dilution gain relative to the full group of order 8l,
**not** an 8x quotient-versus-matched-prime gain.  The matched-prime data and the two ladders show
no such extra gain.

## Curve setup records

All accepted curves were certified by complete exact point enumeration.  For the final prime run,
BSGS in the Hasse interval was used only to screen rejected candidates; every accepted order was
then confirmed by enumeration.  The torsion curves were enumerated during the search itself.

| ladder/cell | p | curve parameters | total #E | prime subgroup l | B |
|---|---:|---|---:|---:|---:|
| prime b12 | 3691 | y^2=x^3+2 | 3793 | 3793 | 16 |
| prime b14 | 14747 | y^2=x^3+x+113 | 14797 | 14797 | 25 |
| prime b16 | 58991 | y^2=x^3+x+94 | 59149 | 59149 | 39 |
| prime b18 | 235951 | y^2=x^3+x+73 | 236017 | 236017 | 62 |
| prime b20 | 943729 | y^2=x^3+11 | 945151 | 945151 | 98 |
| prime b24 | 15099527 | y^2=x^3+x+194 | 15100229 | 15100229 | 247 |
| Z/8 total-b15 | 29501 | Edwards d=296 | 29576 | 3697 | 15 |
| Z/8 total-b18 | 235951 | Edwards d=76 | 236296 | 29537 | 31 |
| Z/8 total-b21 | 1887437 | Edwards d=190 | 1887976 | 235997 | 62 |
| Z/8 total-b24 | 15099527 | Edwards d=83 | 15103336 | 1887917 | 124 |
| registered toy | 3001 | Edwards d=76 | 3032 | 379 | 8,16 |
| toy prime control | 347 | y^2=x^3+7 | 373 | 373 | 8,16 |

## Stop rule, repetitions, and limitations

- **84/84 frozen collection cells completed; none hit the 20-minute or 2,000,000-target limit.**
  The slowest final collection cell was 17.701 s.  The slowest final setup search was 67.760 s.
  A post-run Rust audit re-checked every cost-component sum, single-LP lookup count, distinct-count
  bound, and exact rank=B+1; all assertions passed.
- An initial prime setup implementation exhaustively counted every rejected candidate.  That
  buffered run was stopped after nearly 20 minutes, before any result output, and supplied no data.
  Its empty log is retained as `prime_aborted_empty.txt`.  The final streaming run used the
  enumeration-certified BSGS screen described above.
- The fast setup was validated by repeating all 24 toy cells: every exact operation/relation/rank
  count was identical to the original toy run; only setup labels and timings differed.  The repeat
  is retained in `toy_results_fast.txt` and is not counted as an independent set of frozen cells.
- These are small prime-field toy curves, not deployed-curve benchmarks.  OLS intervals describe
  this finite ladder only.  No linear-algebra exponent, memory wall, or full attack runtime is
  inferred.

Reproduction:

  rustc -O largeprime.rs -o largeprime
  ./largeprime prime > prime_results_fast.txt
  ./largeprime torsion > torsion_results.txt
  ./largeprime toy > toy_results.txt
  cat prime_results_fast.txt torsion_results.txt toy_results.txt > results.txt
  rustc -O summarize.rs -o summarize
  ./summarize results.txt > summary.txt

## Every frozen cell

`N` is always the prime subgroup order used in the fit (l=N/8 for quotient cells).  `cost/rank`
uses exact rank B+1.  Collision ratio is observed/birthday-expected and is NaN for plain cells,
which do not store partials.  Seeds are printed in decimal (4097, 8194, 12291).  All rows are
complete.

