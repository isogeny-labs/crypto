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

| ladder | curve | N | B | seed | arm | status | targets | residual adds | target adds | F lookups | LP lookups | full | partials | collisions | distinct | rank | cost | cost/rank | collision ratio | seconds |
|---|---|---:|---:|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| prime | prime-b12 | 3793 | 16 | 4097 | plain | complete | 244 | 7808 | 8549 | 7806 | 0 | 46 | 0 | 0 | 24 | 17 | 24209 | 1424.0588 | NaN | 0.001 |
| prime | prime-b12 | 3793 | 16 | 4097 | single-LP | complete | 20 | 640 | 696 | 640 | 638 | 2 | 638 | 128 | 56 | 17 | 2744 | 161.4118 | 1.1842 | 0.002 |
| prime | prime-b12 | 3793 | 16 | 8194 | plain | complete | 183 | 5856 | 6306 | 5855 | 0 | 59 | 0 | 0 | 30 | 17 | 18076 | 1063.2941 | NaN | 0.001 |
| prime | prime-b12 | 3793 | 16 | 8194 | single-LP | complete | 13 | 416 | 452 | 416 | 404 | 12 | 404 | 47 | 32 | 17 | 1747 | 102.7647 | 1.0854 | 0.000 |
| prime | prime-b12 | 3793 | 16 | 12291 | plain | complete | 143 | 4576 | 4979 | 4574 | 0 | 55 | 0 | 0 | 28 | 17 | 14184 | 834.3529 | NaN | 0.001 |
| prime | prime-b12 | 3793 | 16 | 12291 | single-LP | complete | 14 | 448 | 494 | 448 | 442 | 6 | 442 | 39 | 24 | 17 | 1877 | 110.4118 | 0.7523 | 0.000 |
| prime | prime-b14 | 14797 | 25 | 4097 | plain | complete | 809 | 40450 | 32613 | 40448 | 0 | 135 | 0 | 0 | 71 | 26 | 113646 | 4371.0000 | NaN | 0.012 |
| prime | prime-b14 | 14797 | 25 | 4097 | single-LP | complete | 23 | 1150 | 921 | 1150 | 1150 | 0 | 1150 | 68 | 38 | 26 | 4439 | 170.7308 | 0.7589 | 0.000 |
| prime | prime-b14 | 14797 | 25 | 8194 | plain | complete | 282 | 14100 | 11420 | 14100 | 0 | 84 | 0 | 0 | 43 | 26 | 39704 | 1527.0769 | NaN | 0.005 |
| prime | prime-b14 | 14797 | 25 | 8194 | single-LP | complete | 20 | 1000 | 811 | 1000 | 994 | 6 | 994 | 72 | 40 | 26 | 3883 | 149.3462 | 1.0757 | 0.000 |
| prime | prime-b14 | 14797 | 25 | 12291 | plain | complete | 663 | 33150 | 26781 | 33146 | 0 | 116 | 0 | 0 | 59 | 26 | 93193 | 3584.3462 | NaN | 0.008 |
| prime | prime-b14 | 14797 | 25 | 12291 | single-LP | complete | 22 | 1100 | 884 | 1100 | 1096 | 4 | 1096 | 66 | 36 | 26 | 4250 | 163.4615 | 0.8109 | 0.001 |
| prime | prime-b16 | 59149 | 39 | 4097 | plain | complete | 1435 | 111930 | 66497 | 111928 | 0 | 148 | 0 | 0 | 76 | 40 | 290503 | 7262.5750 | NaN | 0.025 |
| prime | prime-b16 | 59149 | 39 | 4097 | single-LP | complete | 39 | 3042 | 1804 | 3042 | 3036 | 6 | 3036 | 134 | 73 | 40 | 11064 | 276.6000 | 0.8590 | 0.004 |
| prime | prime-b16 | 59149 | 39 | 8194 | plain | complete | 2018 | 157404 | 93517 | 157401 | 0 | 221 | 0 | 0 | 111 | 40 | 408543 | 10213.5750 | NaN | 0.038 |
| prime | prime-b16 | 59149 | 39 | 8194 | single-LP | complete | 38 | 2964 | 1779 | 2964 | 2958 | 6 | 2958 | 163 | 87 | 40 | 10834 | 270.8500 | 1.1008 | 0.001 |
| prime | prime-b16 | 59149 | 39 | 12291 | plain | complete | 1633 | 127374 | 75629 | 127373 | 0 | 140 | 0 | 0 | 71 | 40 | 330516 | 8262.9000 | NaN | 0.019 |
| prime | prime-b16 | 59149 | 39 | 12291 | single-LP | complete | 38 | 2964 | 1755 | 2964 | 2964 | 0 | 2964 | 140 | 73 | 40 | 10787 | 269.6750 | 0.9416 | 0.001 |
| prime | prime-b18 | 236017 | 62 | 4097 | plain | complete | 4748 | 588752 | 248988 | 588749 | 0 | 302 | 0 | 0 | 152 | 63 | 1426791 | 22647.4762 | NaN | 0.124 |
| prime | prime-b18 | 236017 | 62 | 4097 | single-LP | complete | 50 | 6200 | 2614 | 6200 | 6200 | 0 | 6200 | 189 | 97 | 63 | 21403 | 339.7302 | 1.1600 | 0.003 |
| prime | prime-b18 | 236017 | 62 | 8194 | plain | complete | 3078 | 381672 | 161463 | 381669 | 0 | 204 | 0 | 0 | 103 | 63 | 925008 | 14682.6667 | NaN | 0.081 |
| prime | prime-b18 | 236017 | 62 | 8194 | single-LP | complete | 71 | 8804 | 3756 | 8804 | 8800 | 4 | 8800 | 349 | 182 | 63 | 30517 | 484.3968 | 1.0632 | 0.004 |
| prime | prime-b18 | 236017 | 62 | 12291 | plain | complete | 3787 | 469588 | 198156 | 469586 | 0 | 273 | 0 | 0 | 138 | 63 | 1137603 | 18057.1905 | NaN | 0.098 |
| prime | prime-b18 | 236017 | 62 | 12291 | single-LP | complete | 70 | 8680 | 3695 | 8680 | 8676 | 4 | 8676 | 309 | 158 | 63 | 30044 | 476.8889 | 0.9685 | 0.004 |
| prime | prime-b20 | 945151 | 98 | 4097 | plain | complete | 14086 | 2760856 | 823071 | 2760854 | 0 | 581 | 0 | 0 | 293 | 99 | 6345362 | 64094.5657 | NaN | 0.444 |
| prime | prime-b20 | 945151 | 98 | 4097 | single-LP | complete | 110 | 21560 | 6374 | 21560 | 21556 | 4 | 21556 | 466 | 237 | 99 | 71520 | 722.4242 | 0.9477 | 0.013 |
| prime | prime-b20 | 945151 | 98 | 8194 | plain | complete | 11157 | 2186772 | 650895 | 2186770 | 0 | 480 | 0 | 0 | 241 | 99 | 5024917 | 50756.7374 | NaN | 0.817 |
| prime | prime-b20 | 945151 | 98 | 8194 | single-LP | complete | 115 | 22540 | 6671 | 22540 | 22540 | 0 | 22540 | 546 | 275 | 99 | 74837 | 755.9293 | 1.0156 | 0.054 |
| prime | prime-b20 | 945151 | 98 | 12291 | plain | complete | 12899 | 2528204 | 752680 | 2528201 | 0 | 487 | 0 | 0 | 245 | 99 | 5809572 | 58682.5455 | NaN | 1.571 |
| prime | prime-b20 | 945151 | 98 | 12291 | single-LP | complete | 130 | 25480 | 7552 | 25480 | 25480 | 0 | 25480 | 709 | 361 | 99 | 84701 | 855.5657 | 1.0320 | 0.043 |
| prime | prime-b24 | 15100229 | 247 | 4097 | plain | complete | 104732 | 51737608 | 7369408 | 51737603 | 0 | 1706 | 0 | 0 | 854 | 248 | 110846325 | 446960.9879 | NaN | 17.612 |
| prime | prime-b24 | 15100229 | 247 | 4097 | single-LP | complete | 282 | 139308 | 19850 | 139308 | 139306 | 2 | 139306 | 1210 | 608 | 248 | 438984 | 1770.0968 | 0.9415 | 0.187 |
| prime | prime-b24 | 15100229 | 247 | 8194 | plain | complete | 93379 | 46129226 | 6573722 | 46129221 | 0 | 1498 | 0 | 0 | 750 | 248 | 98833667 | 398522.8508 | NaN | 16.377 |
| prime | prime-b24 | 15100229 | 247 | 8194 | single-LP | complete | 295 | 145730 | 20727 | 145730 | 145726 | 4 | 145726 | 1334 | 674 | 248 | 459251 | 1851.8185 | 0.9485 | 0.365 |
| prime | prime-b24 | 15100229 | 247 | 12291 | plain | complete | 77647 | 38357618 | 5465961 | 38357617 | 0 | 1243 | 0 | 0 | 622 | 248 | 82182439 | 331380.8024 | NaN | 17.701 |
| prime | prime-b24 | 15100229 | 247 | 12291 | single-LP | complete | 259 | 127946 | 18250 | 127946 | 127932 | 14 | 127932 | 1168 | 595 | 248 | 403256 | 1626.0323 | 1.0776 | 0.182 |
| torsion | Z8-quotient-total-b15 | 3697 | 15 | 4097 | plain | complete | 164 | 4920 | 5696 | 4916 | 0 | 42 | 0 | 0 | 21 | 16 | 15574 | 973.3750 | NaN | 0.001 |
| torsion | Z8-quotient-total-b15 | 3697 | 15 | 4097 | single-LP | complete | 13 | 390 | 457 | 390 | 386 | 4 | 386 | 39 | 22 | 16 | 1666 | 104.1250 | 0.9621 | 0.000 |
| torsion | Z8-quotient-total-b15 | 3697 | 15 | 8194 | plain | complete | 282 | 8460 | 9732 | 8458 | 0 | 58 | 0 | 0 | 30 | 16 | 26708 | 1669.2500 | NaN | 0.001 |
| torsion | Z8-quotient-total-b15 | 3697 | 15 | 8194 | single-LP | complete | 11 | 330 | 382 | 330 | 326 | 4 | 326 | 37 | 21 | 16 | 1409 | 88.0625 | 1.2802 | 0.000 |
| torsion | Z8-quotient-total-b15 | 3697 | 15 | 12291 | plain | complete | 136 | 4080 | 4699 | 4079 | 0 | 40 | 0 | 0 | 20 | 16 | 12898 | 806.1250 | NaN | 0.001 |
| torsion | Z8-quotient-total-b15 | 3697 | 15 | 12291 | single-LP | complete | 13 | 390 | 457 | 389 | 387 | 2 | 387 | 25 | 16 | 16 | 1650 | 103.1250 | 0.6135 | 0.000 |
| torsion | Z8-quotient-total-b18 | 29537 | 31 | 4097 | plain | complete | 1181 | 73222 | 51430 | 73218 | 0 | 153 | 0 | 0 | 77 | 32 | 198023 | 6188.2188 | NaN | 0.017 |
| torsion | Z8-quotient-total-b18 | 29537 | 31 | 4097 | single-LP | complete | 27 | 1674 | 1165 | 1674 | 1670 | 4 | 1670 | 80 | 42 | 32 | 6267 | 195.8438 | 0.8460 | 0.001 |
| torsion | Z8-quotient-total-b18 | 29537 | 31 | 8194 | plain | complete | 803 | 49786 | 34802 | 49784 | 0 | 98 | 0 | 0 | 50 | 32 | 134470 | 4202.1875 | NaN | 0.011 |
| torsion | Z8-quotient-total-b18 | 29537 | 31 | 8194 | single-LP | complete | 26 | 1612 | 1161 | 1612 | 1612 | 0 | 1612 | 86 | 46 | 32 | 6083 | 190.0938 | 0.9761 | 0.001 |
| torsion | Z8-quotient-total-b18 | 29537 | 31 | 12291 | plain | complete | 1194 | 74028 | 51676 | 74024 | 0 | 160 | 0 | 0 | 82 | 32 | 199888 | 6246.5000 | NaN | 0.017 |
| torsion | Z8-quotient-total-b18 | 29537 | 31 | 12291 | single-LP | complete | 28 | 1736 | 1199 | 1735 | 1733 | 2 | 1733 | 109 | 56 | 32 | 6514 | 203.5625 | 1.0703 | 0.001 |
| torsion | Z8-quotient-total-b21 | 235997 | 62 | 4097 | plain | complete | 5384 | 667616 | 281853 | 667612 | 0 | 318 | 0 | 0 | 160 | 63 | 1617399 | 25673.0000 | NaN | 0.151 |
| torsion | Z8-quotient-total-b21 | 235997 | 62 | 4097 | single-LP | complete | 76 | 9424 | 3964 | 9424 | 9416 | 8 | 9416 | 338 | 177 | 63 | 32574 | 517.0476 | 0.8993 | 0.003 |
| torsion | Z8-quotient-total-b21 | 235997 | 62 | 8194 | plain | complete | 4267 | 529108 | 223749 | 529106 | 0 | 236 | 0 | 0 | 119 | 63 | 1282199 | 20352.3651 | NaN | 0.098 |
| torsion | Z8-quotient-total-b21 | 235997 | 62 | 8194 | single-LP | complete | 57 | 7068 | 2995 | 7068 | 7060 | 8 | 7060 | 198 | 104 | 63 | 24397 | 387.2540 | 0.9371 | 0.002 |
| torsion | Z8-quotient-total-b21 | 235997 | 62 | 12291 | plain | complete | 4498 | 557752 | 235606 | 557751 | 0 | 267 | 0 | 0 | 134 | 63 | 1351376 | 21450.4127 | NaN | 0.086 |
| torsion | Z8-quotient-total-b21 | 235997 | 62 | 12291 | single-LP | complete | 77 | 9548 | 3994 | 9548 | 9546 | 2 | 9546 | 375 | 192 | 63 | 33013 | 524.0159 | 0.9708 | 0.003 |
| torsion | Z8-quotient-total-b24 | 1887917 | 124 | 4097 | plain | complete | 23819 | 5907112 | 1461918 | 5907108 | 0 | 773 | 0 | 0 | 387 | 125 | 13276911 | 106215.2880 | NaN | 2.803 |
| torsion | Z8-quotient-total-b24 | 1887917 | 124 | 4097 | single-LP | complete | 152 | 37696 | 9323 | 37696 | 37692 | 4 | 37692 | 713 | 360 | 125 | 123124 | 984.9920 | 0.9474 | 0.150 |
| torsion | Z8-quotient-total-b24 | 1887917 | 124 | 8194 | plain | complete | 21103 | 5233544 | 1296146 | 5233542 | 0 | 586 | 0 | 0 | 294 | 125 | 11763818 | 94110.5440 | NaN | 4.135 |
| torsion | Z8-quotient-total-b24 | 1887917 | 124 | 8194 | single-LP | complete | 142 | 35216 | 8736 | 35216 | 35210 | 6 | 35210 | 635 | 322 | 125 | 115019 | 920.1520 | 0.9669 | 0.159 |
| torsion | Z8-quotient-total-b24 | 1887917 | 124 | 12291 | plain | complete | 16210 | 4020080 | 994281 | 4020077 | 0 | 712 | 0 | 0 | 235 | 125 | 9035150 | 72281.2000 | NaN | 6.915 |
| torsion | Z8-quotient-total-b24 | 1887917 | 124 | 12291 | single-LP | complete | 140 | 34720 | 8569 | 34720 | 34712 | 8 | 34712 | 629 | 320 | 125 | 113358 | 906.8640 | 0.9854 | 0.106 |
| toy-quotient | toy-Z8-quotient | 379 | 8 | 4097 | plain | complete | 31 | 496 | 728 | 493 | 0 | 21 | 0 | 0 | 11 | 9 | 1738 | 193.1111 | NaN | 0.000 |
| toy-prime | toy-matched-prime | 373 | 8 | 4097 | plain | complete | 42 | 672 | 1030 | 672 | 0 | 24 | 0 | 0 | 14 | 9 | 2398 | 266.4444 | NaN | 0.000 |
| toy-quotient | toy-Z8-quotient | 379 | 8 | 4097 | single-LP | complete | 5 | 80 | 111 | 80 | 77 | 3 | 77 | 25 | 16 | 9 | 376 | 41.7778 | 1.5465 | 0.000 |
| toy-prime | toy-matched-prime | 373 | 8 | 4097 | single-LP | complete | 7 | 112 | 171 | 112 | 112 | 0 | 112 | 26 | 14 | 9 | 533 | 59.2222 | 0.7445 | 0.000 |
| toy-quotient | toy-Z8-quotient | 379 | 8 | 8194 | plain | complete | 22 | 352 | 516 | 347 | 0 | 18 | 0 | 0 | 9 | 9 | 1233 | 137.0000 | NaN | 0.000 |
| toy-prime | toy-matched-prime | 373 | 8 | 8194 | plain | complete | 28 | 448 | 711 | 445 | 0 | 19 | 0 | 0 | 10 | 9 | 1623 | 180.3333 | NaN | 0.000 |
| toy-quotient | toy-Z8-quotient | 379 | 8 | 8194 | single-LP | complete | 6 | 96 | 152 | 95 | 89 | 6 | 89 | 17 | 13 | 9 | 455 | 50.5556 | 0.7858 | 0.000 |
| toy-prime | toy-matched-prime | 373 | 8 | 8194 | single-LP | complete | 6 | 96 | 159 | 96 | 92 | 4 | 92 | 20 | 13 | 9 | 467 | 51.8889 | 0.8505 | 0.000 |
| toy-quotient | toy-Z8-quotient | 379 | 8 | 12291 | plain | complete | 38 | 608 | 915 | 605 | 0 | 23 | 0 | 0 | 12 | 9 | 2151 | 239.0000 | NaN | 0.000 |
| toy-prime | toy-matched-prime | 373 | 8 | 12291 | plain | complete | 23 | 368 | 582 | 366 | 0 | 18 | 0 | 0 | 9 | 9 | 1334 | 148.2222 | NaN | 0.000 |
| toy-quotient | toy-Z8-quotient | 379 | 8 | 12291 | single-LP | complete | 10 | 160 | 238 | 160 | 159 | 1 | 159 | 89 | 32 | 9 | 807 | 89.6667 | 1.2825 | 0.000 |
| toy-prime | toy-matched-prime | 373 | 8 | 12291 | single-LP | complete | 5 | 80 | 132 | 80 | 76 | 4 | 76 | 18 | 12 | 9 | 390 | 43.3333 | 1.1242 | 0.000 |
| toy-quotient | toy-Z8-quotient | 379 | 16 | 4097 | plain | complete | 18 | 576 | 427 | 573 | 0 | 46 | 0 | 0 | 24 | 17 | 1622 | 95.4118 | NaN | 0.000 |
| toy-prime | toy-matched-prime | 373 | 16 | 4097 | plain | complete | 42 | 1344 | 1030 | 1342 | 0 | 82 | 0 | 0 | 43 | 17 | 3798 | 223.4118 | NaN | 0.000 |
| toy-quotient | toy-Z8-quotient | 379 | 16 | 4097 | single-LP | complete | 5 | 160 | 111 | 160 | 153 | 7 | 153 | 55 | 38 | 17 | 646 | 38.0000 | 0.8183 | 0.000 |
| toy-prime | toy-matched-prime | 373 | 16 | 4097 | single-LP | complete | 7 | 224 | 171 | 224 | 218 | 6 | 218 | 138 | 82 | 17 | 981 | 57.7059 | 0.9918 | 0.000 |
| toy-quotient | toy-Z8-quotient | 379 | 16 | 8194 | plain | complete | 15 | 480 | 356 | 476 | 0 | 48 | 0 | 0 | 25 | 17 | 1360 | 80.0000 | NaN | 0.000 |
| toy-prime | toy-matched-prime | 373 | 16 | 8194 | plain | complete | 11 | 352 | 293 | 351 | 0 | 34 | 0 | 0 | 17 | 17 | 1030 | 60.5882 | NaN | 0.000 |
| toy-quotient | toy-Z8-quotient | 379 | 16 | 8194 | single-LP | complete | 4 | 128 | 102 | 128 | 111 | 17 | 111 | 33 | 28 | 17 | 519 | 30.5294 | 0.9351 | 0.000 |
| toy-prime | toy-matched-prime | 373 | 16 | 8194 | single-LP | complete | 5 | 160 | 130 | 160 | 144 | 16 | 144 | 54 | 40 | 17 | 664 | 39.0588 | 0.8916 | 0.000 |
| toy-quotient | toy-Z8-quotient | 379 | 16 | 12291 | plain | complete | 19 | 608 | 455 | 608 | 0 | 49 | 0 | 0 | 25 | 17 | 1720 | 101.1765 | NaN | 0.000 |
| toy-prime | toy-matched-prime | 373 | 16 | 12291 | plain | complete | 14 | 448 | 348 | 447 | 0 | 36 | 0 | 0 | 18 | 17 | 1279 | 75.2353 | NaN | 0.000 |
| toy-quotient | toy-Z8-quotient | 379 | 16 | 12291 | single-LP | complete | 6 | 192 | 138 | 192 | 179 | 13 | 179 | 116 | 55 | 17 | 830 | 48.8235 | 1.2597 | 0.000 |
| toy-prime | toy-matched-prime | 373 | 16 | 12291 | single-LP | complete | 5 | 160 | 132 | 159 | 145 | 14 | 145 | 53 | 39 | 17 | 663 | 39.0000 | 0.8630 | 0.000 |
