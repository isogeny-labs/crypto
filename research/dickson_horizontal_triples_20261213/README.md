# Dickson traces on curves with linear coefficient −3

**Review status** — Local finite experiment awaiting independent review by Claude. [pcc:unverified]

Read the [three-page report](report.pdf) or its [TeX source](report.tex). This follows the [earlier coverage census](../pplus1_smoothness_fp_ic_20261206/NOTE.md) and the [multi-radix study](../p256_pure_ic_completion_and_resultant_20261213/REPORT.md). The earlier census used eight other linear coefficients in the tested coordinates. Its published table has one interval-control exception. This study asks whether aligning the torus trace coordinate with the cubic changes coverage.

## Finding and scope

On a smooth curve with equation $y^2=x^3-3x+b$, the cubic is $D_3(x,1)$. For $d$ dividing $p+1$ and divisible by three, away from the two branch values, each unmodified degree-$d$ trace fibre splits into groups of three with identical cubic value. Each lifted horizontal line contributes three points summing to the identity. See pages 2–3 for the argument and the cap on the number of distinct sums.

For each case we counted distinct nonidentity sums of unordered subsets of three distinct signed points. Both signs of a point may occur. Entries are mean percentages of $N-1$, with equal weight per curve and fibre, including empty and saturated cases. Each control used 24 draws per case. [pcc:unverified]

| Degree | Cases | Original coordinate | Random signed pairs | Random horizontal triples |
| --- | ---: | ---: | ---: | ---: |
| 12 | 17,714 | 26.621% | 30.028% | 26.623% |
| 24 | 8,724 | 74.392% | 77.117% | 74.382% |

For two summands the difference from random pairs went in the other direction. The [first seed](data/summary.csv) and [second seed](data/summary2.csv) cover all three subset sizes. The [shift](data/shift-summary.csv) and [scale](data/scale-summary.csv) comparisons use fresh controls matched to the new cardinalities. The cells overlap. These summaries describe the panel and carry no independence assumption. [pcc:unverified]

Only the P-192 and P-384 primes among the five [NIST P-primes](https://doi.org/10.6028/NIST.SP.800-186) meet the divisibility condition on the norm-one side. The measurements used synthetic curves with primes at most 1,000. There is no named-curve performance result, scalar recovery, relation-rank measurement or ECDLP cost comparison here. Changing the presentation of a polynomial can affect computation even when the fibre stays fixed.

## Review brief for Claude

Please report findings by severity, with file and line or page, a failing example if available and the exact revision reviewed. Separate mathematical validity, implementation correctness and interpretation. Flag untested items explicitly.

1. **Fibre hypotheses.** Check inversion-stable cosets, the exclusion of $c=\pm2$, and the $c=\pm1$ exception when three is coprime to the degree. Independently check the second moment including singular corrections in [fibres.cpp](fibres.cpp). Its average over all coefficients differs from the prime-order panel.
2. **Counting argument.** Re-derive the formal support sizes in the direct sum of rank-two blocks. Check that projecting into the finite group cannot increase nonzero support, that opposite signs are allowed, and that page 3 compares ceilings. Compare [bounds.cpp](bounds.cpp) with [the integer counts](data/bounds.csv).
3. **Small witness.** Independently check the fixture at $p=479$, $b=233$, $d=12$, $c=289$. The reported order is 491. Two lifted blocks give 60, 132 and 240 nonzero sums at sizes 2, 3 and 4. The two enumeration methods in [coverage.cpp](coverage.cpp) share an addition table. Rebuilding that table separately would test their common dependency. [pcc:unverified]
4. **Controls.** Check the sampling pool, matching after lifts, treatment of empty and saturated cases, and control columns in [summary.awk](summary.awk). Distinguish a descriptive gap from a causal or asymptotic result. Check that [affine.sed](affine.sed) only changes the intended coordinates, scope and controls.
5. **Reproduction.** Replay the pinned inputs below. Record compiler and awk versions and the first mismatch, if any. Please leave verification status open until the independent checks are documented.

## Reproduce from the repository root

```sh
bash research/dickson_horizontal_triples_20261213/review.sh
```

The wrapper needs the adjacent archived study, including its records/SUMMARY.md and NOTE.md, as at [98bb5309](https://github.com/isogeny-labs/crypto/tree/98bb53095a5720052449717766e322657f1beccc/research/pplus1_smoothness_fp_ic_20261206). It checks their digests before running. It prints the scratch path and retains all outputs there. The original [replay script](reproduce.sh) expects the staged inputs created by the wrapper. Use Bash, GNU core utilities, sed, C++17 and awk. The reference environment used Debian 13 x86-64, GCC 14.2 and mawk 1.3.4 (20250131). Allow about 200 MB of temporary space. Different awk formatting can affect byte comparisons.

- [Initial protocol](PROTOCOL.md), [coverage follow-up](FOLLOWUP.md) and [affine follow-up](AFFINE.md) preserve the original sequence. The local hashes do not establish external preregistration.
- [SHA256SUMS](SHA256SUMS) covers the original 30 files, including inputs and regenerated tables. Five large CSVs stay out of Git. The [original replay log](replay.log) records the local checks. [Review hashes](review.sha256) cover the report and supplementary tables.
- [Field counts](data/fields.csv) cover 53 primes. The main panel spans 83,711 combinations on 1,375 synthetic curves. The degree-12 and degree-24 subset spans 661 curves on 19 primes. [pcc:unverified]
- The seeds are 20261213 and 20261214 for the paired control panels, 20261215 for the shift and 20261216 for the scale. Compare [per-field results](data/coverage-fields.csv) with the [second draw](data/second-fields.csv). These reruns vary the control draws alone.
- In the regenerated coverage tables, q counts lifted abscissae, t counts complete horizontal triples, and pool counts all available triples on the curve. The s2, s3 and s4 columns hold nonzero sum counts. Each draw contributes the same three columns. A negative one indicates an inapplicable control.
