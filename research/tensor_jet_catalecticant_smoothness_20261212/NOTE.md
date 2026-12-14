# Research Note: Osculating Hasse-Jet Flags, Wronskian Division Polynomials, & Jordan–Nilradical Catalecticants (`12..52` Bits)

**Standing:** `measured-unverified` (`[pcc:unverified]` on empirical Pure-IC runtime and counted-operation benchmarks; `26/26` algebraic theorems compiled in **Lean 4.36.0** with `0 sorry`, `0 native_decide`, and `0` custom axioms).

## 1. Why Elliptic Hasse Jets Unlock Prime-Field Pure-IC Smoothness

On a strictly ordinary non-special short-Weierstrass curve $E/\mathbb{F}_p : y^2 = x^3 + a x + b$ ($j(E) \notin \{0, 1728\} \pmod p$, $D_0(t_p^2 - 4p) \notin \{-3, -4\}$, prime order $r = \#E(\mathbb{F}_p) \ne p$), classical Semaev $S_m$ and squarefree Riemann–Roch smoothness couple **batch sieve amortization width** directly to **factor-base rank $B = |\mathcal{B}|$**.

ATJCS breaks this coupling via the **Osculating Hasse-Jet Flag** around a minimal coordinate anchor $P_1 = (x_1, y_1) \in \mathcal{B}$ ($2 y_1 \not\equiv 0 \pmod p$):

1. **Hasse-Jet Wronskian = Division Polynomial Identity (`thm06`, `thm26`):** Expanding the Weierstrass ordinate in the local étale uniformizer $t = x - x_1$,
   $$y(x_1 + t) = y_1 + d_1 t + d_2 t^2 + \dots \in \mathbb{F}_p[[t]], \qquad d_j = \mathcal{D}_t^{(j)} y(P_1),$$
   yields $2 y_1 d_1 = 3 x_1^2 + a$ (order-1 tangent) and $2 y_1 d_2 + d_1^2 = 3 x_1$ (order-2 Hasse curvature). Eliminating $d_1$ (`thm26`) proves identically over $\mathbb{Z}[a, b, x_1, y_1]$:
   $$(2 y_1)^3 \, \mathcal{D}_t^{(2)} y(P_1) = 3 x_1^4 + 6 a x_1^2 + 12 b x_1 - a^2 = \psi_3(x_1).$$
   More generally, imposing $k$ consecutive Hasse-derivative vanishing conditions $\mathcal{D}_t^{(0)} f(P_1) = \dots = \mathcal{D}_t^{(k-1)} f(P_1) = 0$ on $f \in \mathcal{L}((k+1)\mathcal{O} + R)$ cuts out a 2-dimensional Riemann–Roch pencil whose unique non-constant monic generator has residual zero $P_{\text{res}, k} = R - [k]P_1$, synthesized algebraically by the division-polynomial recurrence $\psi_k(P_1)$.
2. **Jordan–Nilradical Catalecticant Annihilation (`thm02..thm04, thm22`):** Contracting the 3-way Newton–Hankel tensor $\mathcal{T}^{(3)}(U)$ of any divisor $U(X) = \prod_{r=1}^s (X - \alpha_r)^{k_r} \prod_{u=1}^\ell (X - \beta_u)$ against the **squarefree radical** $B_{\mathcal{B}}(X) = \prod_{P \in \mathcal{B}}(X - x(P))$ annihilates **arbitrary** Stepanov–Hasse multiplicities $k_r \ge 1$ via Artinian Jordan nilpotency ($\operatorname{Tr}(N_{k_r}^m) = 0$), leaving $\operatorname{rank}\mathcal{C}(B_{\mathcal{B}}) = \ell \in \{0, 1, 2, 3\}$.
3. **Zero-Degeneracy 2-Core Homology Collapse (`thm07`):** Because $B = 1$ (or $B = 2$ under the Z3-certified 64-element antipodal-free Cross-Polytope Bi-Jet spectrum $\mathcal{S}_{64}$, `thm24`), distinct-abscissa 2-core collisions $x(R_1) \ne x(R_2)$ **never** cancel on $\mathcal{B}$ (`0 / 5,000` empirical degeneracies), cutting 2-core raw-hit thresholds by `2.921x..3.582x` and Sparse Wiedemann LA operations by up to `1,111x` `[pcc:unverified]`.

## 2. Cold `12..52`-Bit Pure-IC Summary (`[pcc:unverified]`)

- **46-Bit Matched Showdown (`p = 35,184,372,088,891`, `|B+L| = 1,379,228`):** Outperforms frozen `Pillar VIII` (`76.884 s`, `324.71B` ops) in **`13.259 s`** (`58.48B` ops — **`5.80x` faster wall time**, **`5.55x` fewer $\mathbb{F}_p$ ops**) `[pcc:unverified]`.
- **48-Bit Stage-II (`p = 140,737,488,355,369`, `r = 140,737,502,297,011`):** Cold solve in **`24.515 s`** (`125.58B` ops @ **`5,122 Mops/s`**, `243` LA ops, `d_rec = 86,980,559,911,319` verified) `[pcc:unverified]`.
- **50-Bit Half-Quadrillion (`p = 562,949,953,421,503`, `r = 562,949,932,762,303`):** Cold solve in **`195.397 s`** (`943.33B` ops @ `4,828 Mops/s`, `550` LA ops, `d_rec = 347,922,192,411,571` verified) `[pcc:unverified]`.
- **52-Bit Two-and-a-Quarter-Quadrillion (`p = 2,251,799,813,685,269`, `r = 2,251,799,806,317,533`, `j = 271,101,206,070,211`):** Cold solve in **`210.309 s`** (`1,132.53B` ops @ **`5,385 Mops/s`**, `|B+L| = 11,032,653 = 0.2325 sqrt(r)`, `1,933` LA ops, `[1009101229971204]G == P_0` and `[1391688816164665]G == Q` verified cold) `[pcc:unverified]`.
- **Empirical `32..52`-bit OLS $\mathbb{F}_p$-op scaling exponent:** **`0.71278 < 0.75`** (above generic analytical `0.50`; no sub-$\sqrt{r}$ claim is made) `[pcc:unverified]`.
