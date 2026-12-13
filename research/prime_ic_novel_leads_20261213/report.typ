#set page(paper: "us-letter", margin: (x: 0.52in, y: 0.45in))
#set text(font: "Helvetica Neue", size: 8.5pt, fill: rgb("#0f172a"))
#set par(justify: true, leading: 0.48em)
#set heading(numbering: "1.")

#align(left)[
  #text(size: 14.5pt, weight: "bold")[Prime-Field ECDLP Index Calculus: Three Novel Leads]
  #v(2pt)
  #text(size: 9pt, fill: rgb("#475569"))[
    Study `PRIME-IC-NOVEL-LEADS-20261213` · Conductor `T-13997` · PR `#8125` · 2026-12-13 · Pure Rust + Lean 4.35.0 (`PASS 10 thm 0 trusted`) · All empirical numbers `[pcc:unverified]`
  ]
]
#line(length: 100%, stroke: 0.6pt + rgb("#cbd5e1"))

= Executive Summary & Verdicts

We audited the Isogeny Labs ECDLP index-calculus corpus via `research-kb` MCP (`rev 45fa3ffafaf4`, `50,582` documents, `485,790` passages) and the 155-lead atlas, then designed, implemented in zero-dependency pure Rust (`10/10` tests, `0` clippy warnings, `0`-byte replay diff), formally proved in Lean 4.35.0 (`10` theorems, `0` trusted axioms), and measured three distinct leads on authorized public toy prime-order ordinary curves (`p <= 4099`, `j != 0, 1728`; all numbers `[pcc:unverified]`):

- *Lead 1 — Riemann-Roch Rational-Graph Factor Bases (`g(x)y = h(x)` via Binary Miller-Divisor Trees):* Eliminates the exponential `(d-1)!` splitting-search wall of polynomial split-graph bases (`y = h(x)`, PRs `#2736`/`#2755`). Setup FPM drops `3.23x..717.0x` across `d = 3..8` and scales deterministically to `d = 32` (`B = 64`, `9,984` FPM, `100%` certified `gcd(h,g)=1`), where polynomial split-graphs fail (`0` hits under cap). At `m = 2`, coordinate-only cold `eval_point(E, G, Q)` recovers `216/216` scalars, beating polynomial split-graph in cold FPM at `p = 1009` (`1.41x`) and `p = 4099` (`1.14x`, setup `10.4x` lower). At `m = 3`, rational graphs halve the `w`-degree (`deg_w = d - 1` vs `2d - 1` for norm `N(x)`) with `100%` bijection through `d = 8`. *Honest boundary:* in total FPM, `O(B)` Montgomery batch-subtraction (`98,792` FPM at `p=4099`) remains `8.48x` cheaper and matched negation Pollard rho (`10,986` FPM) remains `76.2x` cheaper.
- *Lead 2 — Projective Resultant-Coefficient Varieties `V_k` & Exact `S_7` `3|3` Bond Rank (`KN-OPEN-007`):* Proves that the empirical `(d+2)(d+4)/8` law (`3, 15, 45`) on `2|(m-2)` cuts is `h_{V_2}(d/2) = C(d/2+2, 2)` with `V_2 = P^2`. At `k = 3`, the 4-root group relation `R_2+R_3+R_4=R_1` forces the 5 coefficients of `S_4(x_1,x_2,x_3,X)` onto a *unique quartic hypersurface* `V_3 subset P^4` (`h_{V_3}(1..8) = [5, 15, 35, 69, 121, 195, 295, 425]`, `200/200` held-out zeros, `198..200/200` random `P^4` nonzeros across `p = 101, 1009, 4099`). Computing `12 x 12` Sylvester resultants without materializing the `33^6 = 1.29e9`-entry tensor yields the first exact `S_7` `3|3` bond rank: *`425` out of `35,937`* (`84.56x` exact compression, `8/8` cross-cut symmetry). Balanced `k|k` cuts achieve square-root exponent compression (`2^{k^2}` vs `2^{2k^2}`) but remain super-polynomial in `d = 2^{2k-1}`, closing sublinear-in-`d` contraction.
- *Lead 3 — Decisive Closure of `LEAD-TRF-miller-cocycle-nonhom-transfer` (`IDEA-20261017-e3a6f1`):* Across six prime-order curves with `gcd(N, p-1) = 1` (`p in {257..4099}`), exact 4-term local-jet evaluation confirms K1 Weil reciprocity (`6,000/6,000`, exact odd-prime tame-symbol sign `-1`) and K2's previously unreviewed EDS ratio `U([k]P) = c * (psi_{k-1}/psi_k) * C^k` (`10,944/10,944`, `100%`). Exhaustive character-sum evaluation over all `a in [1..N-1]` yields `max |S(a,b)|/sqrt(p) in [1.9908, 1.9971] < 2.000`, confirming the exact Weil-Deligne constant `2` and sitting strictly below all 40 matched uniform random null draws (`emp_p = 1.000`), while planted linear controls spike to `16.57..62.87`. The non-homomorphic transfer lead closes cleanly.

#v(2pt)
#align(center)[
  #image("REPORT.svg", width: 93%)
]

#pagebreak()

= Key Measurements (`[pcc:unverified]`)

== Lead 1: Setup Scaling (`p = 4099`) & Coordinate-Only Cold `eval_point(E, G, Q)` E2E

#table(
  columns: (auto, auto, auto, auto, auto, auto, auto),
  inset: 4.5pt,
  align: (center, center, right, center, right, right, right),
  stroke: 0.4pt + rgb("#cbd5e1"),
  fill: (_, row) => if row == 0 { rgb("#f1f5f9") } else { white },
  [*`d` (`B`)*], [*RR Cert*], [*RR-Tree FPM*], [*Poly Found*], [*Poly Trials*], [*Poly FPM*], [*Speedup*],
  [3 (6)], [true], [408], [true], [2], [1,319], [3.23x],
  [5 (10)], [true], [852], [true], [4], [4,356], [5.11x],
  [6 (12)], [true], [1,113], [true], [112], [101,441], [91.14x],
  [8 (16)], [true], [1,626], [true], [793], [1,165,827], [716.99x],
  [10 (20)], [true], [2,229], [false], [500 cap], [1,064,055], [>477x],
  [16 (32)], [true], [4,089], [false], [500 cap], [2,575,448], [>629x],
  [32 (64)], [true], [9,984], [false], [500 cap], [9,417,045], [>943x],
)

#v(4pt)
#table(
  columns: (auto, auto, auto, auto, auto, auto, auto),
  inset: 4.5pt,
  align: (left, left, center, center, right, right, right),
  stroke: 0.4pt + rgb("#cbd5e1"),
  fill: (_, row) => if row == 0 { rgb("#f1f5f9") } else { white },
  [*Panel*], [*Arm*], [*`d` (`B`)*], [*Rec*], [*Mean `S`*], [*Mean Cold FPM*], [*Setup FPM*],
  [`p=1009, r=1013`], [`rr-qq-same2-opt`], [6 (12)], [12/12], [6.870], [*212,213.8*], [*3,144.2*],
  [`p=1009, r=1013`], [`poly-split-graph-m2`], [5 (10)], [12/12], [5.464], [299,965.7], [31,014.9],
  [`p=1009, r=1013`], [`batch-subtraction-m2`], [10 (20)], [12/12], [91.930], [22,058.2], [4,358.0],
  [`p=1009, r=1013`], [`matched-negation-rho`], [—], [12/12], [15.772], [7,124.7], [0.0],
  [`p=4099, r=4049`], [`rr-qq-same2-opt`], [8 (16)], [8/8], [8.374], [*837,445.6*], [*1,626.0*],
  [`p=4099, r=4049`], [`rr-qq-all4-wide`], [16 (32)], [8/8], [*5.540*], [3,424,559.1], [4,089.0],
  [`p=4099, r=4049`], [`poly-split-graph-m2`], [5 (10)], [8/8], [8.256], [952,882.2], [16,982.5],
  [`p=4099, r=4049`], [`batch-subtraction-m2`], [16 (32)], [8/8], [232.820], [98,792.1], [1,626.0],
  [`p=4099, r=4049`], [`matched-negation-rho`], [—], [8/8], [12.217], [10,986.1], [0.0],
)

== Lead 2: Semaev Projective Resultant Varieties `V_2`, `V_3` & Exact `S_7` `3|3` Bond Rank

Across all three primes `p in {101, 1009, 4099}`, exact `F_p` Gaussian elimination gives identical Hilbert functions `h_{V_2}(1..8) = [3, 6, 10, 15, 21, 28, 36, 45]` and `h_{V_3}(1..8) = [5, 15, 35, 69, 121, 195, 295, 425]`, matching the closed quartic-hypersurface law `h_{V_3}(D) = (2D^3 + 3D^2 + 7D + 3)/3`. Direct `520 x 520` evaluation of `S_7 = Res_X(S_4, S_5)` yields exact rank *`425`* on every prime against full unfolding side `33^3 = 35,937` (`84.56x` exact compression, `8/8` cross-cut symmetry).

== Lead 3: Miller-Cocycle Primitive `U(R)` (`LEAD-TRF-miller-cocycle-nonhom-transfer`)

#table(
  columns: (auto, auto, auto, auto, auto, auto, auto, auto),
  inset: 4.5pt,
  align: (left, right, center, center, right, right, right, right),
  stroke: 0.4pt + rgb("#cbd5e1"),
  fill: (_, row) => if row == 0 { rgb("#f1f5f9") } else { white },
  [*`p` (class)*], [*`r`*], [*K1 (`-g`)*], [*K2 (`psi_{k-1}/psi_k`)*], [*`|S|/sqrt(p)`*], [*Null mean*], [*Planted*], [*`emp_p`*],
  [257 (`fermat`)], [281], [1000/1000], [277/277], [*1.9908*], [2.727], [16.57], [1.000],
  [1009 (`near-2^k`)], [1013], [1000/1000], [1009/1009], [*1.9925*], [2.958], [31.70], [1.000],
  [1237 (`random`)], [1231], [1000/1000], [1227/1227], [*1.9959*], [2.912], [34.98], [1.000],
  [2003 (`safe`)], [2083], [1000/1000], [2079/2079], [*1.9924*], [3.064], [43.92], [1.000],
  [2347 (`random`)], [2311], [1000/1000], [2307/2307], [*1.9947*], [3.147], [47.18], [1.000],
  [4099 (`near-2^k`)], [4049], [1000/1000], [4045/4045], [*1.9971*], [3.186], [62.87], [1.000],
)

= Machine-Checked Lean 4.35.0 Proofs & Artifacts

`lean/PrimeIcNovelLeads.lean` passes `tools/lean/proof-gate.sh` (`PASS 10 thm 0 trusted`, `0 sorry`, `0 native_decide`, standard axioms only), certifying: `rr_secant_residual_factorization`, `rr_norm_secant_product_identity`, `rr_no_spurious_pole_root`, `rr_opposite_sign_vieta_elimination`, `rr_parabola_residual_factorization`, `semaev4_signed_roots_sum_relation`, `semaev_2cut_veronese_dim`, `semaev_v3_quartic_hilbert_formula`, `semaev_s7_33_hilbert_425`, and `miller_coprime_power_injective`. Bitwise replay of `results.json` (`sha256: 7270eba3...f29361`) and `REPORT.svg` (`sha256: d01e2c2f...515ea71`) produces a `0`-byte diff.
