# Three Novel Prime-Field ECDLP Index-Calculus Leads: Riemann-Roch Rational-Graph Bases, Semaev `S_7` `3|3` Projective Varieties, and the Miller-Cocycle Primitive `U(R)`

**Study ID:** `PRIME-IC-NOVEL-LEADS-20261213` · **Conductor Task:** `T-13997` · **Pull Request:** `https://github.com/isogeny-labs/crypto/pull/8125` · **Date:** `2026-12-13`  
**Standing:** Scoped pure-Rust research study on authorized public toy prime-order ordinary curves (`p <= 4099`, `j != 0, 1728`). Every measured number carries `[pcc:unverified]` standing pending independent replay; no new `PCC-*` ledger ID is minted.  
**Artifacts:** Pure-Rust crate `native/` (`10/10` `--release` tests, `0` clippy warnings, `0`-byte bitwise replay diff), raw receipt `results.json` (`sha256: 7270eba38ec576b4fad384909e793b23eae93554373b6b0fa588a87e00f29361`), Lean 4.35.0 module `lean/PrimeIcNovelLeads.lean` (`PASS 10 thm 0 trusted`), visual chart `REPORT.svg` (`REPORT.png`), compiled `REPORT.pdf`, and MCP prior-art receipt `SOURCES.md`.

---

## 1. Executive Summary

Across the Isogeny Labs ECDLP index-calculus corpus (`isogeny-labs/crypto`, `isogeny-labs/cryptanalysis`, `crypto-autoresearcher` lead atlas, and `research-kb` MCP revision `45fa3ffafaf44b8d8af56eca5f65eef1`), three genuinely novel or unexamined mathematical directions were constructed, formally proved in Lean 4, and measured end to end in pure Rust (`[pcc:unverified]`):

1. **Lead 1 — Riemann-Roch Rational-Graph Factor Bases (`g(x)y = h(x)`) via Binary Miller-Divisor Trees:**
   - **Problem resolved:** Polynomial split-graph bases `y = h(x)` (`LEAD-ICP-split-graph-secant-presentation`, `cryptanalysis` PRs `#2736`/`#2755`) require complete splitting of `h(x)^2 - f(x)`, imposing an exponential `(d-1)!` construction wall past `d = 6` (`B = 12`).
   - **Construction:** By Riemann-Roch on `E`, *every* distinct-abscissa zero-sum factor base `B` of size `2d` is cut out with zero residual by a unique rational graph `g(x)y = h(x)` (`deg h <= d`, `deg g <= d - 2`, `gcd(h, g) = 1`), built deterministically in `O(d^2)` field ops by a balanced **Binary Miller-Divisor Tree** with zero Frobenius trials and zero curve scans.
   - **Measured outcomes (`[pcc:unverified]`):**
     - **Setup:** Cuts cold setup FPM below Gray-Frobenius polynomial split-graph by `3.23x` (`d=3`), `5.11x` (`d=5`), `91.1x` (`d=6`), and `717.0x` (`d=8`: `1,626` vs `1,165,827` FPM), and scales deterministically to `d = 10, 16, 24, 32` (`B = 20..64`, `2,229..9,984` FPM, `100%` certified) where polynomial split-graph hits `0` successes under cap.
     - **Algebraic solvers (`m=2` and `m=3`):** Preserves exact degree `d = B/2` in `x`, zero spurious pole roots (proved in Lean), and `100%` exact bijection at `m=2` (all 4 signs + doubles `2P=R` via the degree-4 tangent quartic `Delta_Q(m)=0`) and `m=3` (same-sign parabola quotient-Horner, confirming exact `w`-degree halving `deg_w(RR) = d - 1` vs `deg_w(Norm) = 2d - 1` through `d = 8`).
     - **Coordinate-only cold `eval_point(E, G, Q)` E2E (`216/216` verified recoveries on `p in {131, 1009, 4099}`):** At `p = 1009` (`d=6`) and `p = 4099` (`d=8`), `rr-qq-same2-opt` reduces total cold FPM below `poly-split-graph-m2` (`d=5`) by `1.41x` (`212,214` vs `299,966`) and `1.14x` (`837,446` vs `952,882`, setup `10.4x` lower), while `rr-qq-all4-wide` (`d=16, B=32`) lowers walk trials `2.77x` (`170.2` vs `471.8`) and group-step `S` to `5.540` (`2.21x` below rho in group steps).
     - **Honest obstruction & boundary:** In total charged field ops (`FPM`), `O(B)` Montgomery batch-inversion subtraction (`98,792` FPM at `p=4099`) remains `8.48x` cheaper than `rr-qq-same2-opt`, and matched negation Pollard rho (`10,986` FPM) remains `76.2x` cheaper (`9.0x` below batch subtraction). This is a genuine **setup and algebraic-presentation advance** inside the split-graph lane, not a sub-rho ECDLP algorithm.

2. **Lead 2 — Projective Resultant-Coefficient Varieties `V_k` and First Exact `S_7` `3|3` Bond Rank (`KN-OPEN-007`):**
   - **Algebraic explanation:** Proves why `S_5` (`2|2`) and `S_6` (`2|3`) have exact ranks `15` and `45` matching `(d+2)(d+4)/8` (`crypto:research/semaev_s6_bond_rank_20261212/`): the `2|(m-2)` resultant is homogeneous of degree `D = d/2 = 2^{m-2}` in the three projective coefficients `(c_2:c_1:c_0) in P^2` of `S_3(x_1, x_2, X)`, whose image `V_2 = P^2` has zero homogeneous syzygies (`h_{V_2}(1..8) = [3, 6, 10, 15, 21, 28, 36, 45]`).
   - **First-ever determination of `V_3 subset P^4` and `S_7` `3|3` (`[pcc:unverified]`):** The four roots of `S_4(x_1, x_2, x_3, X)` satisfy `R_2 + R_3 + R_4 = R_1` (proved in Lean), forcing its 5 coefficients `(a_4:...:a_0) in P^4` onto a **unique quartic hypersurface** `V_3 subset P^4`. Across all three primes `p in {101, 1009, 4099}`, exact `F_p` linear algebra measures `h_{V_3}(1..8) = [5, 15, 35, 69, 121, 195, 295, 425]` (`first_syzygy_deg = 4`, count `1`, vanishing on `200/200` held-out triples and rejected by `198..200/200` random `P^4` points), matching `h_{V_3}(D) = C(D+4, 4) - C(D, 4) = (2D^3 + 3D^2 + 7D + 3)/3`.
   - **Exact `S_7` `3|3` middle-bond rank:** Computed directly via `12 x 12` Sylvester resultants without materializing the `33^6 = 1.29e9`-entry tensor (`8/8` cross-cut symmetry verified on every prime): **`425`** out of full unfolding side `33^3 = 35,937` (**`84.56x` exact compression**), identical across all three primes. For balanced `k|k` cuts, `h_{V_k}(2^k) = O(deg(V_k) * 2^{k^2} / k!)` gives square-root exponent compression relative to `(2^{2k-1}+1)^k ~ 2^{2k^2}` yet still grows super-polynomially in `d = 2^{2k-1}` (cubic in `d` on `3|(m-3)` cuts), closing sublinear-in-`d` tensor contraction.

3. **Lead 3 — Decisive Closure of `open_unexamined` Atlas Lead `LEAD-TRF-miller-cocycle-nonhom-transfer` (`IDEA-20261017-e3a6f1`):**
   - **Exact algebraic resolution (`[pcc:unverified]`):** Using an exact 4-term local curve jet at `R` to evaluate monic `f_{N,P}(R)` cleanly across all intermediate poles, we verify across six prime-order curves with `gcd(N, p-1) = 1` (`p in {257, 1009, 1237, 2003, 2347, 4099}`):
     - **K1 (Weil reciprocity):** `6,000/6,000` (`1,000/1,000` per curve) exact equality with the odd-prime tame-symbol sign `(-1)^N = -1`: `U(R) U(S) / U(R+S) = -g_{monic,R,S}(P)`.
     - **K2 (previously unreviewed EDS formula):** `10,944/10,944` (`100%` of all consecutive steps across all 6 curves) exact confirmation of `U([k]P) = c * (psi_{k-1}(P) / psi_k(P)) * C^k` (while `psi_{k+1}/psi_k` fails at `2/k2_total`).
   - **Spectral & equidistribution closure (K3 / H1 + Weil-Deligne constant `2`):** Exhaustive character-sum scans over *all* `a in {1, ..., N-1}` and `b in {1, 2, 3, (p-1)/2}` measure `max |S(a, b)| / sqrt(p) in [1.9908, 1.9971] < 2.000` on all six curves — confirming the exact Weil-Deligne constant `2` (`scout-padic-tropical.md` C2), sitting strictly *below* every one of 40 matched uniform random null draws (`null_mean = 2.727..3.186`, `emp_p = 1.000` on all 6 curves), while planted linear controls spike to `16.57..62.87` and first-difference collision rates match `1/(p-1)`. This closes `LEAD-TRF-miller-cocycle-nonhom-transfer` cleanly: `U(R)` is *more* equidistributed than a random map and carries zero Fourier/character-sum transfer leakage.

---

## 2. Visual Summary

![Prime-Field ECDLP IC Novel Leads Summary](REPORT.svg)

*(Four-panel quantitative figure generated directly by `native/src/main.rs` from `results.json`; bit-exact replay checked `[pcc:unverified]`.)*

---

## 3. Detailed Quantitative Results (`[pcc:unverified]`)

### 3.1 Lead 1A — Setup Scaling (`p = 4099`, Ordinary `y^2 = x^3 + x + 34`, `r = 4049`)

| `d` | `B = 2d` | RR Miller-Tree FPM | Certified `gcd(h,g)=1` | Poly-Split Found | Poly-Split Trials | Poly-Split FPM | Setup Speedup (RR vs Poly) |
|---:|---:|---:|:---:|:---:|---:|---:|---:|
| 3 | 6 | 408 | true | true | 2 | 1,319 | 3.23x |
| 5 | 10 | 852 | true | true | 4 | 4,356 | 5.11x |
| 6 | 12 | 1,113 | true | true | 112 | 101,441 | 91.14x |
| 8 | 16 | 1,626 | true | true | 793 | 1,165,827 | 716.99x |
| 10 | 20 | 2,229 | true | **false** | 500 (cap) | 1,064,055 | >477x (Poly failed) |
| 16 | 32 | 4,089 | true | **false** | 500 (cap) | 2,575,448 | >629x (Poly failed) |
| 24 | 48 | 6,929 | true | **false** | 500 (cap) | 5,365,515 | >774x (Poly failed) |
| 32 | 64 | 9,984 | true | **false** | 500 (cap) | 9,417,045 | >943x (Poly failed) |

### 3.2 Lead 1B & 1C — Component Bijection and Degree Halving (`m = 2` and `m = 3`)

- **`m = 2` (`p = 1009`, 32 frozen targets per `d`, `100%` exact bijection including doubles `2P = R`):**
  - `d = 8 (B = 16)`: `RR-same2` `1,959.2` FPM/tgt, `Norm-all4` `3,726.2`, `RR-all4` `5,274.1`, `BatchSub` `142.8` (`rels: 8 same2 / 19 all4`).
  - `d = 12 (B = 24)`: `RR-same2` `3,873.8` FPM/tgt, `Norm-all4` `7,828.5`, `RR-all4` `11,572.1`, `BatchSub` `216.9` (`rels: 16 / 31`).
  - `d = 16 (B = 32)`: `RR-same2` `6,787.6` FPM/tgt (`2.07x` below `Norm-all4`), `Norm-all4` `14,087.8`, `RR-all4` `21,045.5`, `BatchSub` `318.8` (`rels: 38 / 68`).
- **`m = 3` Parabola Quotient-Horner (`100%` exact bijection on same-sign triples):**
  - `d = 3, 4, 5, 6, 8` (`B = 6, 8, 10, 12, 16`): `deg_w(RR) = 2, 3, 4, 5, 7` versus `deg_w(Norm) = 5, 7, 9, 11, 15` — exact universal law `deg_w(RR) = d - 1` vs `deg_w(Norm) = 2d - 1`. Per-target multipoint Sylvester cost scales from `16,516` FPM (`d=3`) to `25.48M` FPM (`d=8`).

### 3.3 Lead 1D — Cold Coordinate-Only `eval_point(E, G, Q)` End-to-End ECDLP Ladder

Every arm receives only `(x(Q), y(Q))` and verifies `[d_hat]G == Q` (`216/216` recoveries across all panels; `[pcc:unverified]`):

| Panel (`p`, `r`, targets) | Arm | `d` (`B`) | Recovered | Mean `S = GAE/sqrt(r)` | Mean Cold FPM | Setup FPM | Mean Trials |
|---|---|---:|---:|---:|---:|---:|---:|
| `p=131, r=137` (16) | `rr-qq-same2-wide` | 5 (10) | 16/16 | 6.189 | 21,758.6 | 822.3 | 23.6 |
| `p=131, r=137` (16) | `poly-split-graph-m2` | 3 (6) | 16/16 | 4.368 | 23,488.9 | 1,187.4 | 24.5 |
| `p=131, r=137` (16) | `batch-subtraction-m2` | 5 (10) | 16/16 | 40.454 | 3,667.9 | 348.8 | 17.9 |
| `p=131, r=137` (16) | `matched-negation-rho` | — | 16/16 | 25.684 | 4,276.4 | 0.0 | 11.2 |
| `p=1009, r=1013` (12) | `rr-qq-same2-opt` | 6 (12) | 12/12 | 6.870 | **212,213.8** | **3,144.2** | 154.2 |
| `p=1009, r=1013` (12) | `poly-split-graph-m2` | 5 (10) | 12/12 | 5.464 | 299,965.7 | 31,014.9 | 127.2 |
| `p=1009, r=1013` (12) | `batch-subtraction-m2` | 10 (20) | 12/12 | 91.930 | 22,058.2 | 4,358.0 | 66.6 |
| `p=1009, r=1013` (12) | `matched-negation-rho` | — | 12/12 | 15.772 | 7,124.7 | 0.0 | 35.8 |
| `p=4099, r=4049` (8) | `rr-qq-same2-opt` | 8 (16) | 8/8 | 8.374 | **837,445.6** | **1,626.0** | 447.4 |
| `p=4099, r=4049` (8) | `rr-qq-all4-wide` | 16 (32) | 8/8 | **5.540** | 3,424,559.1 | 4,089.0 | **170.2** |
| `p=4099, r=4049` (8) | `poly-split-graph-m2` | 5 (10) | 8/8 | 8.256 | 952,882.2 | 16,982.5 | 471.8 |
| `p=4099, r=4049` (8) | `batch-subtraction-m2` | 16 (32) | 8/8 | 232.820 | 98,792.1 | 1,626.0 | 222.0 |
| `p=4099, r=4049` (8) | `matched-negation-rho` | — | 8/8 | 12.217 | 10,986.1 | 0.0 | 103.9 |

### 3.4 Lead 2 — Projective Resultant Varieties `V_2`, `V_3` and Exact `S_7` `3|3` Bond Rank

Identical exact values measured across all three primes `p in {101, 1009, 4099}` (`[pcc:unverified]`):

| Degree `D` | `h_{V_2}(D)` / `C(D+2,2)` | `h_{V_3}(D)` / `C(D+4,4)` | `V_3` Nullity | Closed Law `(2D^3+3D^2+7D+3)/3` | Matching Semaev Cut |
|---:|---:|---:|---:|---:|---|
| 1 | 3 / 3 | 5 / 5 | 0 | — | — |
| 2 | 6 / 6 | 15 / 15 | 0 | — | — |
| 3 | 10 / 10 | 35 / 35 | 0 | — | — |
| 4 | **15** / 15 | **69** / 70 | **1** | **69** | `S_5` (`2|2`) = **15** / 81 (`5.40x`) |
| 5 | 21 / 21 | 121 / 126 | 5 | 121 | — |
| 6 | 28 / 28 | 195 / 210 | 15 | 195 | — |
| 7 | 36 / 36 | 295 / 330 | 35 | 295 | — |
| 8 | **45** / 45 | **425** / 495 | **70** | **425** | `S_6` (`2|3`) = **45** / 289 (`6.42x`); **`S_7` (`3|3`) = 425 / 35,937 (`84.56x`)** |

- **Controls:** Extracted unique quartic syzygy vanishes on `200/200` held-out `S_4` triples at every prime and is nonzero on `198/200` (`p=101`), `200/200` (`p=1009`), and `200/200` (`p=4099`) random `P^4` points. Cross-cut `S_7` symmetry passes `8/8` on every prime. Factor-base-restricted `S_5(B^2, B^2; z)` (`B=12`, `66 x 66` matrix) has exact rank `15`.

### 3.5 Lead 3 — Miller-Cocycle Primitive `U(R)` (`LEAD-TRF-miller-cocycle-nonhom-transfer`)

| `p` (class) | `r = #E(F_p)` | K1 Exact (`-g`) | K2 (`psi_{k-1}/psi_k`) | `max |S|/sqrt(p)` (WD `<= 2`) | `U_Smax` vs Null Mean (`max`, `emp_p`) | Planted Control | `diff_coll` (unif) |
|---|---:|---:|---:|---:|---|---:|---|
| 257 (`fermat-special`) | 281 | 1000/1000 | 277/277 | **1.9908** | 1.904 vs 2.727 (3.407, 1.000) | 16.57 | 0.00361 (0.00391) |
| 1009 (`near-power2`) | 1013 | 1000/1000 | 1009/1009 | **1.9925** | 1.989 vs 2.958 (3.969, 1.000) | 31.70 | 0.00099 (0.00099) |
| 1237 (`random-form`) | 1231 | 1000/1000 | 1227/1227 | **1.9959** | 2.001 vs 2.912 (3.600, 1.000) | 34.98 | 0.00081 (0.00081) |
| 2003 (`safe-prime`) | 2083 | 1000/1000 | 2079/2079 | **1.9924** | 1.954 vs 3.064 (3.600, 1.000) | 43.92 | 0.00048 (0.00050) |
| 2347 (`random-form`) | 2311 | 1000/1000 | 2307/2307 | **1.9947** | 2.010 vs 3.147 (3.651, 1.000) | 47.18 | 0.00043 (0.00043) |
| 4099 (`near-power2`) | 4049 | 1000/1000 | 4045/4045 | **1.9971** | 2.009 vs 3.186 (3.628, 1.000) | 62.87 | 0.00025 (0.00024) |

---

## 4. Formal Verification (Lean 4.35.0)

`lean/PrimeIcNovelLeads.lean` passes `bash tools/lean/proof-gate.sh research/prime_ic_novel_leads_20261213/lean/PrimeIcNovelLeads.lean` with **`PASS 10 thm 0 trusted`** (`0 sorry`, `0 native_decide`, standard axioms only):

- `rr_secant_residual_factorization` — exact `m=2` secant residual polynomial identity;
- `rr_norm_secant_product_identity` — exact identity `Phi_+ * Phi_- = -(h^2 - g^2 f) - g^2(x-r)Q_R`;
- `rr_no_spurious_pole_root` — zero spurious pole roots under `gcd(h, g) = 1`;
- `rr_opposite_sign_vieta_elimination` — exact elimination of `x1 - x2` yielding `W_1 = W_0 = 0`;
- `rr_parabola_residual_factorization` — exact `m=3` parabola residual cubic identity;
- `semaev4_signed_roots_sum_relation` — `R_2 + R_3 + R_4 = R_1` forcing `V_3 subset P^4`;
- `semaev_2cut_veronese_dim` — `4*(k+2)*(k+1) = (2k+2)*(2k+4)` explaining `(d+2)(d+4)/8`;
- `semaev_v3_quartic_hilbert_formula` & `semaev_s7_33_hilbert_425` — exact `V_3` quartic Hilbert polynomial and `425` at `D = 8`;
- `miller_coprime_power_injective` — uniqueness of canonical `N`-th roots when `gcd(N, M) = 1`.

---

## 5. Reproduction Commands

```bash
cd research/prime_ic_novel_leads_20261213/native
cargo test --release
cargo clippy --release --all-targets -- -D warnings
cargo run --release -- --out-dir ..
cd ../../..
bash tools/lean/proof-gate.sh research/prime_ic_novel_leads_20261213/lean/PrimeIcNovelLeads.lean
```
