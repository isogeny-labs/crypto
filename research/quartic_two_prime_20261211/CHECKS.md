# Two-prime replay and verification status

[Protocol](MODEL.md) frozen in [c5fa2116](https://github.com/isogeny-labs/crypto/commit/c5fa2116ad6fb6568a981e8900b80aebd16d0978) before the new counts. The [main proof](README.md) and [analytic argument](DISTRIBUTION.md) have a different role from the finite enumeration. The native checks do not certify the asymptotic estimate or its outside theorems.

## Reproduce

Use a fresh copy of this directory with a native 64-bit Rust compiler. The recorded build used rustc 1.100.0 (0ef1bc386), without crates, external data, floating-point arithmetic or network access.

```sh
sha256sum -c SHA256SUMS
sha256sum -c FROZEN.sha256
rustc --edition=2021 -D warnings -C overflow-checks=yes -O check.rs -o check
./check > replay.txt
diff -u finite.txt replay.txt
```

## Counts and witnesses

The intervals are the exact [L8 windows](https://github.com/isogeny-labs/crypto/blob/aa2026b73867915348cfce37a2408ecad1f1c78c/research/quartic_weil_family_20261211/MODEL.md) at the indicated fields. They are separate finite examples, with no requirement that all four fields lie in one dyadic block. The last column counts additional two-prime candidates excluded because $p\mid c$.

| p | L8 ordinary with first order prime | Both prime, ordinary | Excluded nonordinary |
|---:|---:|---:|---:|
| 257 | 12 | 2 | 0 |
| 521 | 26,497 | 4,359 | 8 |
| 1153 | 448,258 | 42,374 | 32 |
| 4099 | 21,548,245 | 2,213,413 | 559 |

For each ordinary two-prime row the L8 geometric theorem supplies at least the indicated number of distinct field and plane-quartic Jacobian polynomial pairs, with an unspecified choice of sign for each. This is a finite existence certificate relying on the mathematical argument. It is not an enumeration of curve equations. For example, the first pair at 4099 has $(a,b,c)=(2,8,-20487)$ with orders 68904198217 and 68837031983. Both pass trial division. See the [transcript](finite.txt) for the first witness in every field.

[check.rs](check.rs) uses segmented prime sieves covering each entire relevant interval. One direction begins with the positive prime and enumerates the allowed even b by intersecting integer intervals. The other starts with the opposite prime and enumerates the congruence $x\equiv-y\pmod{4(p+1)}$ in $[y-2C,y+2C]$ clipped to the rounding window. It reconstructs the coefficients and checks both polynomial values and the rounding inequality. The complete sorted pair arrays are compared and duplicates rejected. These directions share the primality flags. Independent trial division checks both entries in the first, every 100,003rd thereafter and last pair of each nonempty field. All four one-prime counts must match the previously recorded L8 values.

## Order concentration

| p | Distinct positive / opposite | Peak multiplicities | Load of top sets | Retained after removing both |
|---:|---:|---:|---:|---:|
| 257 | 2 / 2 | 1 / 1 | 1 / 1 | 0 |
| 521 | 3757 / 3749 | 3 / 3 | 103 / 97 | 4166 |
| 1153 | 37417 / 37481 | 4 / 4 | 935 / 968 | 40570 |
| 4099 | 1609968 / 1611353 | 6 / 6 | 55957 / 55999 | 2102587 |

Sort the observed orders of each sign by descending multiplicity, breaking ties by smaller order. Take 1% of the distinct orders of each sign, rounded up. The individual load is maximal for that cardinality by sorting. After the original load comparison we also counted the exact complement of the union of the selected sets. The number removed lies between the larger single load and the sum of the loads. These artificial sets neither identify nor model the actual exceptional primes in L7.

## Same-bin test

The columns below refer only to complete bins. Recompute both signed residue histograms directly from the prime flags without reading either pair list. Their cellwise dot product must reproduce the count of same-bin pairs before the ordinarity test. The two counts after the test use the explicit rejected pairs. The smallest field has no complete bins and still contributes to the full enumeration.

| p | Bins | Pairs before | Retained | Minimum-overlap lower bound before |
|---:|---:|---:|---:|---:|
| 257 | 0 | 0 | 0 | — |
| 521 | 58 | 2132 | 2127 | 98 |
| 1153 | 228 | 21115 | 21094 | 735 |
| 4099 | 1023 | 1105341 | 1105072 | 115037 |

For this diagnostic use **unweighted counts**, with $n$ reduced cells and vectors $l,r$. The transcript gives $L=\sum l$, $M=\sum r$, $LL=\sum l^2$, $MM=\sum r^2$ and overlap $U=\sum\min(l_i,r_i)$. Two integer lower bounds on the dot product are the nonnegative ceilings of
$$
\frac{LM-\sqrt{(nLL-L^2)(nMM-M^2)}}{n},\qquad \frac{U^2}{n}.
$$
The first follows by centering at the empirical means and applying Cauchy–Schwarz. The second uses $l_i r_i\ge\min(l_i,r_i)^2$. Rounding down the square root before the integer ceiling is exact. Subtracting the worst-case ordinarity loss $\min(L,M)$ and clipping at zero leaves **zero** from either diagnostic in every nonempty field. The centered diagnostic is already zero before that subtraction. These sparse finite cases do not demonstrate the concentration proved asymptotically for log-prime sums.

The balanced control $(2,2,2,2)$ on both sides gives dot product 16 and both bounds 16. Disjoint controls $(2,2,0,0)$ and $(0,0,2,2)$ give dot product zero despite identical totals. For all residues in each field the checker verifies that the sign map is an involution preserving units. The nonordinary L8 control at $p=521$, $(2,-284,-521)$, has a prime first order but fails the middle-coefficient condition.

## Actual quartics and external inputs

[curves.rs](curves.rs) is the [L8 witness checker](https://github.com/isogeny-labs/crypto/blob/aa2026b73867915348cfce37a2408ecad1f1c78c/research/quartic_weil_family_20261211/curves.rs) reused unchanged. It counts points over extensions through degree three, checks smoothness, reconstructs the polynomial by Newton's identities and checks the order independently by effective divisors. For $y^3+y=x^4+ux^2+vx+w$ the actual and opposite orders are as follows.

| p | $(u,v,w)$ | Actual | Opposite |
|---:|---|---:|---:|
| 5 | 1,1,4 | 149 | 127 |
| 7 | 1,2,0 | 397 | 227 |
| 11 | 0,2,8 | 881 | 1831 |

These small equations illustrate observable signs outside the frozen family. The first has zero trace. The latter two meet the nonzero-trace, ordinary and mod-two geometric criterion.

The [distribution proof](DISTRIBUTION.md) uses Theorem 1.1(ii), (1.1) and (1.4) in [arXiv:2411.05770v2](https://arxiv.org/pdf/2411.05770v2), checked against the authors' PDF dated 23 January 2026. The proof uses maximal linear phases, including the exceptional measure for starts. The moving-modulus argument, geometry, sign and transfer steps are written mathematics. There are no Lean declarations or kernel checks. No finite first-link success, timing or recovery claim is made. [pcc:unverified]
