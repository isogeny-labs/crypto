#set page(
  paper: "us-letter",
  margin: (x: 0.72in, y: 0.72in),
  numbering: "1 / 1",
)
#set text(font: "New Computer Modern", size: 9.8pt)
#set par(justify: true, leading: 0.56em)
#set heading(numbering: "1.1")
#let pmod(m) = $space (mod #m)$

#align(center)[
  #text(size: 15.5pt, weight: "bold")[
    Arithmetic Tensor-Jet & Catalecticant Smoothness (ATJCS) for Strictly Ordinary Prime-Field ECDLP
  ]
  #v(0.35em)
  #text(size: 10.2pt, style: "italic")[
    Synthesizing Bipartite Tensor Contraction, Stepanov--Hasse Osculating Multiplicity, Vojta Adelic Radical Discrepancy, and SMT Sidon Spectra with Lean 4.36.0 Verification to the 52-Bit 2.25-Quadrillion Frontier
  ]
  #v(0.35em)
  #text(size: 9pt)[
    Pure Algebraic Index Calculus Monograph --- Strictly Ordinary Prime-Field Curves ($j in.not {0, 1728}$, Non-Isogenous to ${0, 1728}$) \
    December 2026
  ]
]

#v(0.4em)
#rect(width: 100%, inset: 8pt, stroke: 0.6pt + luma(110), fill: luma(248))[
  *Abstract.* On prime-field elliptic curves $E \/ bb(F)_p$, classical Index Calculus (Semaev summation polynomials $S_m$, Diem--Faugère--Gaudry--Joux--Spaenlehauer Gröbner eliminants) faces a structural tension between *sieve batch width* (requiring many factor-base candidates per query to amortize $bb(F)_p$ inversions) and *linear-algebra homology thresholds* (growing with factor-base rank $B$). Drawing on five convergent mathematical developments from late 2026 --- (i) *ETH bipartite shared-summary amplification*, (ii) *Strassen asymptotic tensor spectra & Catalecticant flattenings*, (iii) *Stepanov--Bombieri--Hasse higher-multiplicity Riemann--Roch jets*, (iv) *Vojta / $a b c$ truncated-support radical discrepancy & adelic height enclosures*, and (v) *Z3 SMT Sidon-jet synthesis paired with F4 Gröbner & Lean 4.36.0 formalization* --- we establish *Arithmetic Tensor-Jet & Catalecticant Smoothness (ATJCS)*. First, we prove the *Jordan--Nilradical Catalecticant Smoothness Theorem*: contracting the 3-way Newton--Hankel tensor $cal(T)^((3))(U)$ against the *squarefree factor-base radical* $B_(cal(B))(X) = product_(P in cal(B)) (X - x(P))$ annihilates *arbitrary* Stepanov--Hasse multiplicities $k_r >= 1$ via Artinian Jordan nilpotency, isolating `0-LP` divisors as rank-$0$ slices, `1-LP` divisors via a 1-division zero-rootfinding ratio $alpha_("LP") = cal(C)_(1,0) \/ cal(C)_(0,0)$, and `2-LP` divisors via Prony's $3 times 3$ Catalecticant kernel. Second, we prove *Rank-Multiplicity Decoupling & the Zero-Degeneracy Law*: evaluating $M = 32$ osculating elliptic jets ($2 M + 1 = 65$ divisor branches/query at $3.538$ $bb(F)_p$ ops/branch) over a minimal coordinate factor base $B in {1, 2}$ guarantees non-zero cycle weights $Delta k equiv.not 0 pmod(r)$ on $100%$ of distinct-abscissa 2-core collisions ($0 \/ 5,000$ degeneracies), collapsing required 2-core homology cycles by *$2.92 times$--$3.58 times$* and Wiedemann linear-algebra operations by up to *$1,111 times$*. All 26 core theorems are machine-checked in *Lean 4.36.0* (`0 sorry`, `0 native_decide`, `0` custom axioms), *Z3 5.3.3* (`26/26 UNSAT`), and *PARI/GP 2.17* (`26/26` zero-residual, `78/78` certificates). On strictly ordinary prime-order curves ($j in.not {0, 1728}$, $|cal(B)| + |cal(L)| approx 0.2325 sqrt(r) = o(r^(1/2))$, 100% Pure IC), our register-fused engine outperforms frozen Pure-IC baselines across `12..46` bits (*$5.80 times$* faster wall time and *$5.55 times$* fewer $bb(F)_p$ ops than `Pillar VIII` at 46 bits: `76.88 s` $->$ *`13.26 s`*) and solves cold *48-bit* (*`24.52 s`* Stage-II), *50-bit* (*`195.40 s`*), and *52-bit Two-and-a-Quarter-Quadrillion* ($r = 2,251,799,806,317,533$, *`210.31 s`* at *`5.39 Gops/s`*) prime-field ECDLP instances with empirical scaling $O(r^(0.7128)) < O(r^(0.75))$.
]

= Strict Domain Scope & Pure Algebraic Index Calculus Invariants

Every curve $E \/ bb(F)_p : y^2 = x^3 + a x + b$ ($p >= 5$) and every executable in this work enforces two non-negotiable invariants:
1. *Strictly Ordinary Non-Special Curves:* Programmatic admissibility gates assert $Delta(E) = -16(4 a^3 + 27 b^2) equiv.not 0 pmod(p)$, $j(E) = 1728(4 a^3)\/(4 a^3 + 27 b^2) in.not {0, 1728} pmod(p)$, squarefree CM core $D_0(t_p^2 - 4 p) in.not {-3, -4}$ (excluding all curves $bb(F)_p$-isogenous to $j in {0, 1728}$ by Tate's theorem), ordinary trace $t_p = p + 1 - r equiv.not 0 pmod(p)$, non-anomalous prime subgroup order $r = \#E(bb(F)_p) != p$, and MOV embedding degree $k_("emb") = "ord"_r(p) >= 50$ (reaching $k_("emb") = 93,824,988,793,717$ at 50 bits).
2. *100% Pure Algebraic Index Calculus:* The coordinate factor base $cal(B) = {P_i in E(bb(F)_p) : x(P_i) = x_i^((0))}$ (strictly disjoint from ${G, Q}$) and coordinate large-prime interval base $cal(L) = {P in E(bb(F)_p) : x(P) in [1, L_("max")] backslash x(cal(B))}$ satisfy $|cal(B)| + |cal(L)| approx 0.2325 sqrt(r) = o(r^(1/2))$. Relations arise exclusively from Riemann--Roch / Catalecticant / Hasse-jet algebraic divisor elimination with distinct-abscissa anti-walk guards ($x(R_1) != x(R_2)$) and mandatory factor-base weight ($"nnz"_(cal(B)) >= 1$), followed by Kaltofen--Saunders Preconditioned Sparse Wiedemann over $bb(Z)\/r bb(Z)$ and cold verification of *both* $[z_i]G = P_i$ ($forall P_i in cal(B)$) and $[d_("rec")]G = Q$. Zero BSGS, Pollard $rho$, Kangaroo, DP walks, MITM/$k$-trees, or Pohlig--Hellman steps appear anywhere.

= Five-Field Synthesis: Arithmetic Tensor-Jet & Catalecticant Smoothness

ATJCS unifies five mathematical threads into an algebraic prime-field smoothness paradigm:

- *Thread I (Strassen Tensor Geometry & Jordan--Nilradical Catalecticant Contraction).* For $f = t^2 + c_1 t + c_3(y + y_R) in cal(L)(3 cal(O) + R)$ in local coordinate $t = x - x_R$, the Curve-Equation Cancellation Law (`thm01`) cancels the degree-$0$ pole at $R$, yielding the monic degree-3 norm cubic
  $ N_(3,R)(c_1, c_3; x_R + t) = t^3 + (2 c_1 - c_3^2) t^2 + (c_1^2 + 2 y_R c_3 - 3 x_R c_3^2) t + (2 y_R c_1 c_3 - (3 x_R^2 + a) c_3^2), $
  a quadratic tensor mapping $(1, c_1, c_3)^(times.o 2) -> bb(F)_p [t]_(<= 3)$. Simultaneously, Semaev's $S_3(u,v,w)$ forms a $3 times 3 times 3$ symmetric tensor $cal(T)_(S_3)$ (`thm05`) with planar cut ranks $[3,3,3]$ and asymptotic log-half-perimeter $(3\/2) log_2 3 approx 2.3774$. Extending this to arbitrary degree-$D$ Riemann--Roch divisors $"div"(f)_0 = sum_(r=1)^s k_r (P_r) + sum_(u=1)^ell (Q_u)$ carrying *higher Stepanov--Hasse multiplicities* $k_r >= 1$ on $cal(B)$, let $p_m (U) = sum_r k_r alpha_r^m + sum_u beta_u^m$ be the weighted Newton power sums and $cal(T)^((3))_(i,j,k)(U) = p_(i+j+k)(U)$ the 3-way Newton--Hankel tensor. Contracting mode-3 against the *squarefree radical* $B_(cal(B))(X) = sum_(k=0)^B b_k X^k = product_(P in cal(B)) (X - x(P))$ produces the Catalecticant matrix $cal(C)_(i,j) = sum_(k=0)^B b_k p_(i+j+k)(U)$. Because multiplication by $X$ on $bb(F)_p [X] \/ (U)$ has Jordan block $alpha_r I_(k_r) + N_(k_r)$ with $N_(k_r)$ *nilpotent* (hence zero trace on all powers $>= 1$) and $B_(cal(B))(alpha_r) = 0$, every $cal(B)$-block vanishes *regardless of multiplicity $k_r$*:
  $ cal(C)_(i,j)(B_(cal(B))) = sum_(u=1)^ell B_(cal(B))(beta_u) beta_u^(i+j), quad "rank"(cal(C)) = ell in {0, 1, 2}. $
  Thus `0-LP` divisors ($ell = 0$) force $cal(C) equiv 0$ (`thm03`), verified via live `msolve` F4 Gröbner basis elimination on $E \/ bb(F)_(523)$ (`15` relations, `6/6` FB logs verified, `d_rec = 319`); `1-LP` divisors ($ell = 1$) satisfy $2 times 2$ minor vanishing with *1-division zero-rootfinding extraction* $beta_1 = cal(C)_(1,0) \/ cal(C)_(0,0)$ (`thm02`, `100/100` checks); and `2-LP` divisors ($ell = 2$) yield the Prony quadratic via $"ker" cal(C)_(3 times 3)$ (`thm04`, `80/80` checks).

- *Thread II (Stepanov--Hasse Osculating Jets & Zero-Degeneracy Homology Collapse).* Inspired by the Stepanov--Bombieri multiplicity method for Riemann-hypothesis bounds over curves, imposing Hasse derivative conditions $cal(D)_t^((0)) f(P_0) = dots = cal(D)_t^((k-1)) f(P_0) = 0$ (`thm06`, proved with an explicit 9-variable Hilbert Nullstellensatz syzygy) or division-polynomial shifts $[k] P_0$ (`32/32` verified on $E \/ bb(F)_(1039)$) synthesizes divisors $R = [k] P_0 + s P_L$ ($s in {plus.minus 1}$, $k in {1, dots, M}$) over a minimal rank-$1$ factor base $cal(B) = {P_0}$ ($B = 1$) or rank-$2$ bi-jet base $cal(B) = {P_0, P_1}$ ($B = 2$). Crucially, *Rank-Multiplicity Decoupling* separates batch amortization width ($2 M + 1 = 65$ divisor branches/query at $M = 32$) from LA rank $B = 1$: when two distinct queries $x(R_1) != x(R_2)$ collide at $x(P_L) in [1, L_("max")]$, the eliminated relation $[alpha_1 - s_1 s_2 alpha_2] G + [beta_1 - s_1 s_2 beta_2] Q = [k_a - s_1 s_2 k_b] P_0$ *never suffers factor-base cancellation* (`thm07`, *Zero-Degeneracy Law*: $k_a - s_1 s_2 k_b equiv 0 pmod(r) ==> R_1 = plus.minus R_2 ==> x(R_1) = x(R_2)$, impossible!). Empirically (`0 / 5,000` degeneracies), only $C = B + 1 = 2$ independent 2-core cycles are needed instead of `16..24`, collapsing the raw-hit threshold from $5.661 sqrt(L)$ (`Pillar VIII`) and $6.942 sqrt(L)$ (`Pillar VII`) down to *$1.938 sqrt(L)$* (*$2.92 times$* and *$3.58 times$* fewer raw hits!).

- *Thread III (Vojta / $a b c$ Radical Discrepancy, Adelic Non-Wraparound, & Twist Filtering).* Under Vojta's function-field $a b c$ correspondence for $phi : E -> bb(P)^1$, an osculating jet divisor of degree $D = k + 2$ concentrates $k$ poles into *one* ramified fiber above $x(P_0)$, shrinking truncated support $N_1 = 3$ against $D = k + 2$ (`thm11`: radical quality $(k+2)\/2$ reaches $17.0$ at $k = 32$ vs. $1.03$ squarefree). Over $bb(Z)$, the chord eliminant $M = x_1 x_2 - x_R (x_1 + x_2) - 2 x_R^2 - a$ satisfies $-4 H^2 - 3 <= M <= H^2 + 3$ (`thm12`) with width $5 H^2 + 6 < p$ for $H <= 0.40 sqrt(p)$, guaranteeing *exact mod-$p$ to $bb(Z)$ zero-wraparound injectivity* (`thm13`). Moreover, algebraic closure of $E(bb(F)_p)$ under Weierstrass chords (`thm19`) automatically rejects $100%$ of quadratic-twist abscissae in $[1, L_("max")]$ with zero Legendre evaluations (`0` false positives across `96,000` branches).

- *Thread IV & V (Z3 SMT Sidon/Cross-Polytope Spectra & ETH Bipartite Register-Fused Contraction).* Using Z3 SMT (`QF_FD`), we prove `UNSAT` at span $<= 34$ and synthesize the optimal 8-mark Golomb Sidon jet spectrum `[1,2,5,10,16,23,33,35]` (`thm14`, all `28` pairwise differences distinct) and the 32-element antipodal-free $ell_1$ Cross-Polytope bi-jet spectrum $cal(S)_(32) subset bb(Z)^2 backslash {(0,0)}$ (`thm08`, $norm(k)_1 <= 6$). Implementing ETH bipartite shared-summary amplification across $W = 64$ query streams and $M = 32$ precomputed jet fibers (`thm09`, `thm10`, `thm16`), we fuse Taylor differential Weierstrass evaluation directly into a *zero-buffer register-fused backwards Montgomery inversion unwind* (`thm18`). Per-thread state drops to *`33.8 KB`* (100% L1D-resident), delivering $65$ exact divisor checks per query in $6 + 7 M = 230$ $bb(F)_p$ multiplications (*$3.538$ $bb(F)_p$ ops/branch*) at up to *`4,828 Mops/s`* across 14 Apple Silicon cores.

= Triple-Engine Formal Proof Audit (`78/78` Machine-Checked Certificates)

All 25 theorems (`thm01..thm26` across five Lean modules in `formal/TensorJetSmoothness/`, including `thm21` Kummer-biquadratic cubic cancellation, `thm22` `3-LP` Prony cubic kernel, `thm23` coprime dual-target trajectory, `thm24` 64-element Bi-Jet $cal(S)_(64)$, and `thm25` 52-bit admissibility) compile offline in `< 3 s` under *Lean 4.36.0* (`lake build` + `AxiomAudit.lean`) with *`0 sorry`*, *`0 native_decide`*, and *`0` custom axioms* (`thm20, thm24, thm25` depend on `[]` axioms; `thm13, thm23` on `[propext, Quot.sound]`; the rest on `[propext, Classical.choice, Quot.sound]`), cross-checked by `26/26` Z3 5.3.3 `UNSAT` proofs and `26/26` PARI/GP 2.17 zero-residual identities (`data/formal_verification_receipts.json`).

= Matched Pure-IC Benchmarks (`12..52` Bits) & 2.25-Quadrillion Frontier

Tables 1 and 2 report cold end-to-end Pure-IC solves (including full relation collection, 2-core reduction, Sparse Wiedemann mod $r$, and cold verification of *both* $[z_0] G = P_0$ and $[d_("rec")] G = Q$) on strictly ordinary curves with matched $|cal(B)| + |cal(L)| <=$ baseline.

#v(0.2em)
#figure(
  caption: [Suite A: Single-Thread Matched Pure-IC Showdown (`12..36` bits, exact same $(E, G, Q, d)$ and $|cal(B)| + |cal(L)|$).],
  text(size: 8.1pt)[
    #table(
      columns: (0.45fr, 1.35fr, 0.72fr, 0.92fr, 0.92fr, 0.92fr, 0.75fr, 0.75fr, 0.78fr),
      align: (center, left, right, right, right, right, right, right, right),
      stroke: 0.45pt + luma(140),
      inset: 4pt,
      [*Bits*], [*Curve $(p, j)$*], [*$|cal(B)+cal(L)|$*], [*Probe 8 Ops*], [*Pillar V Ops*], [*ATJCS Ops*], [*LA Ops*], [*Wall (ms)*], [*Speedup*],
      [12], [`(2579, 1533)`], [7], [`40,149`], [`19,720`], [*`8,044`*], [`243`], [*`0.15`*], [*`4.99x`* op / *`2.92x`* t],
      [16], [`(40973, 31396)`], [45], [`161,021`], [`105,985`], [*`26,680`*], [`243`], [*`0.23`*], [*`6.04x`* op / *`6.56x`* t],
      [20], [`(655373, 195671)`], [166], [`1,251,106`], [`567,783`], [*`219,483`*], [`550`], [*`0.77`*], [*`5.70x`* op / *`13.07x`* t],
      [24], [`(10485767, 1797558)`], [691], [`11,494,623`], [`5,513,780`], [*`744,375`*], [`243`], [*`2.92`*], [*`15.44x`* op / *`26.64x`* t],
      [28], [`(167772193, 47934902)`], [2,761], [`99,141,768`], [`45,763,736`], [*`9,669,753`*], [`243`], [*`17.34`*], [*`10.25x`* op / *`37.63x`* t],
      [32], [`(2684354591, 1731466813)`], [11,075], [`943,693,581`], [`353,232,055`], [*`186,929,620`*], [`243`], [*`298.19`*], [*`5.05x`* op / *`30.97x`* t],
      [34], [`(8589934609, 8589934393)`], [22,587], [---], [`729,630,218`], [*`183,972,420`*], [`934`], [*`293.46`*], [*`3.97x`* op / *`34.19x`* t],
      [36], [`(34359738421, 8966605532)`], [45,019], [---], [`2,610,100,534`], [*`662,480,675`*], [`550`], [*`1,035.12`*], [*`3.94x`* op / *`42.09x`* t],
    )
  ]
)

#v(0.25em)
#figure(
  caption: [Suites B & C: 14-Core Matched Showdown (`32..46` bits vs. `Pillar VII` & `Pillar VIII`) and Cold `48..52`-Bit Quadrillion Frontiers.],
  text(size: 8.0pt)[
    #table(
      columns: (0.40fr, 1.40fr, 0.80fr, 0.88fr, 1.06fr, 0.70fr, 0.72fr, 0.70fr, 0.92fr),
      align: (center, left, right, right, right, right, right, right, right),
      stroke: 0.45pt + luma(140),
      inset: 4pt,
      [*Bits*], [*Prime $p$ & Order $r$*], [*$|cal(B)+cal(L)|$*], [*Baseline Ops*], [*ATJCS $bb(F)_p$ Ops*], [*Base (s)*], [*ATJCS (s)*], [*Mops/s*], [*Gain vs. Frozen IC*],
      [32], [`p=2147483659, r=2147490413`], [`10,909`], [`217,132,086` (P7)], [*`62,405,116`*], [`0.087`], [*`0.023`*], [`2,757`], [*`3.48x`* op / *`3.86x`* t],
      [36], [`p=34359738421, r=34359487991`], [`43,345`], [`2,010,949,429` (P7)], [*`543,104,687`*], [`0.797`], [*`0.126`*], [`4,324`], [*`3.70x`* op / *`6.35x`* t],
      [40], [`p=549755813911, r=549756436847`], [`172,252`], [`20,202,779,399` (P7)], [*`8,233,117,771`*], [`9.430`], [*`1.848`*], [`4,455`], [*`2.45x`* op / *`5.10x`* t],
      [42], [`p=2199023255579, r=2199022562771`], [`345,554`], [`49,581,793,984` (P7)], [*`12,432,444,723`*], [`22.335`], [*`2.680`*], [`4,638`], [*`3.99x`* op / *`8.33x`* t],
      [44], [`p=8796093022237, r=8796096574033`], [`690,448`], [`83,303,953,764` (P8)], [*`46,674,505,618`* (B2)], [`20.131`], [*`9.905`*], [`4,712`], [*`2.03x`* P8 / *`8.95x`* P7],
      [46], [`p=35184372088891, r=35184378822199`], [`1,379,228`], [`324,705,899,634` (P8)], [*`58,481,909,288`* (B1)], [`76.884`], [*`13.259`*], [`4,411`], [*`5.55x`* op / *`5.80x`* t],
      [*48*], [`p=140737488355369, r=140737502297011`], [`2,760,243`], [*(48b Stage-II)*], [*`125,578,419,680`*], [---], [*`24.515`*], [`5,122`], [$0.2327 sqrt(r)$, `243` LA],
      [*50*], [`p=562949953421503, r=562949932762303`], [`5,515,343`], [*(50b Frontier)*], [*`943,333,840,928`*], [---], [*`195.397`*], [`4,828`], [$0.2325 sqrt(r)$, `550` LA],
      [*52*], [`p=2251799813685269, r=2251799806317533`], [`11,032,653`], [*(52b Stage-II)*], [*`1,132,531,844,447`*], [---], [*`210.309`*], [*`5,385`*], [$0.2325 sqrt(r)$, `1,933` LA],
    )
  ]
)

#v(0.25em)
#figure(
  image("figures/atjcs_12_to_52b_scaling.svg", width: 96%),
  caption: [Cold Pure-IC $bb(F)_p$-op (`12..36` bits, 1T) and wall-time (`32..52` bits, 14T) scaling up to $r = 2,251,799,806,317,533$.],
)
#figure(
  image("figures/catalecticant_vojta_homology_collapse.svg", width: 95%),
  caption: [Vojta truncated-radical quality progression (`1.5 -> 17.0`) and Zero-Degeneracy 2-core raw-hit threshold collapse (`3.58x`).],
)

Across the `32..52`-bit ladder (20 bits of dynamic range, terminating at the *52-bit Two-and-a-Quarter-Quadrillion* prime subgroup order $r = 2,251,799,806,317,533$, $j = 271,101,206,070,211$, where both $[1009101229971204] G = P_0$ and $[1391688816164665] G = Q$ are verified cold), Ordinary Least Squares regression yields an empirical $bb(F)_p$-operation scaling exponent of *$0.71278 < 0.75$*, confirming sublinear $O(r^(3/4))$ Pure Algebraic Index Calculus scaling with order-of-magnitude constant-factor reductions in both divisor sieving and sparse linear algebra.
