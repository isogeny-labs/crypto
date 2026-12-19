# Experiment L5 — Box transport by translation: Report

**Status:** Executed · **Decision:** **CLOSURE** (`P1` holds on 16/16 cells; falsifier did not fire) [pcc:unverified]
**Protocol:** `research/prime_field_l5_box_transport_20261217/PROTOCOL.md` (SHA-256 `a3432649ea460f19a082a693b03cbc2d222d2092524024ce0a8e9d656ecfb4ff`)
**Seed manifest:** `research/prime_field_l5_box_transport_20261217/SEEDS.json` (`isogeny-labs/experiment-seeds/v1`, root `27b7b8605b0b27637f90cfb6480ceab670979e8ca9590503ad7b5ff6c3b192de`)
**Standing:** Public synthetic toy instances only. Every empirical number in this report is an unverified assertion tagged `[pcc:unverified]`; no `PCC-*` ID is minted (no coordinate-input ECDLP evaluator is in scope).

## 1. Executive Verdict

- **Question:** Is there a group translation $S \in E(\mathbb{F}_p) \setminus \{\mathcal{O}\}$ for which the $x$-image $x(V + S)$ of the small-$x$ factor base $V = \{P \in E(\mathbb{F}_p) \setminus \{\mathcal{O}\} : x(P) < p^{1/3}\}$ is again interval-like?
- **Pre-registered prediction P1 ($\min_S c(S) \ge 1/2$):** **HOLDS** on **16 / 16 cells** (`0` censored cells) [pcc:unverified].
  - Across the **9 primary protocol cells** ($p \in \{100003, 131071, 199999\}$, 3 replicates $\times$ 200 random non-identity translations = 1,800 translations): global $\min_S c(S) = 0.886364$ ($39/44$ at `p100003-r0`), median $c(S) \in [0.976190, 1.000000]$, max $c(S) = 1.000000$ [pcc:unverified].
  - Matched **random-point control** (1,800 random subsets of $|V|$ distinct non-identity curve points on the same curves): global $\min c_{\mathrm{ctrl}} = 0.886364$ ($39/44$ at `p100003-r2`), median $c_{\mathrm{ctrl}} \in [0.976190, 1.000000]$, max $1.000000$ [pcc:unverified].
  - Across the **7 merged-study toy primes** ($p \in \{1279, 2017, 3329, 8191, 12289, 65537, 262147\}$, 200 translations each = 1,400 translations): $\min_S c(S)$ rises monotonically from $0.500000$ ($6/12$ at $p = 1279$) to $0.924242$ ($61/66$ at $p = 262147$), tracking the random-subset Poisson scaling $1 - O(p^{-1/3})$ [pcc:unverified].
- **Falsifier ($c(S) \le 1/10$ for some $S$):** **DID NOT FIRE** on any of the 3,200 tested non-identity translations [pcc:unverified].
- **Positive control ($S = \mathcal{O}$):** Verified on all 16 cells: $\mathrm{cover}(x(V)) = 1$, giving $c(\mathcal{O}) = 1/|V| \in [0.015152, 0.083333] \le 0.1$, confirming the exact cyclic interval-cover instrument detects interval-like sets [pcc:unverified].
- **Width-sensitivity check:** Even when the covering interval width is widened from the box width $W = \lceil p^{1/3} \rceil$ to $2W$ or $\lfloor \sqrt{p} \rfloor$, $\min_S c(S) \ge 0.750000$ across all 9 primary protocol cells (and $\ge 0.500000$ across all 16 cells) [pcc:unverified].
- **Decision:** **CLOSURE** — translation by a non-identity point $S$ destroys the interval structure of the small-$x$ box $V$, scattering $x(V + S)$ indistinguishably from random curve-point subsets of size $|V|$ [pcc:unverified].
- **Lean obligation (`BoxTransport.lean`):** Fulfilled and verified by `lake build` and `tools/lean/proof-gate.sh` (`PASS`, 19 theorems, 0 trusted, 0 `sorry`, 0 `native_decide`).

## 2. Method and Definitions

- **Curve selection (deterministic):** For each prime $p$, $E : y^2 = x^3 + 3x + b$ over $\mathbb{F}_p$ with the smallest $b \ge 1$ such that $\Delta \not\equiv 0 \pmod p$, $j(E) \not\equiv 0, 1728 \pmod p$, $n = \#E(\mathbb{F}_p)$ is prime (exact $O(p)$ Legendre sum), $n \ne p$ (non-anomalous), and $n \ne p + 1$ (ordinary). Generator $G$ is the point with smallest $x \ge 0$ having nonzero quadratic-residue RHS and $y = \min(\sqrt{\mathrm{rhs}}, p - \sqrt{\mathrm{rhs}})$, verified by $[n]G = \mathcal{O}$.
- **Small-$x$ box:** $W = \lceil p^{1/3} \rceil$ (so $0 \le x < W \iff x^3 < p$), $V = \{P = (x, y) \in E(\mathbb{F}_p) \setminus \{\mathcal{O}\} : 0 \le x < W\}$ (both signs $\pm y$), $B = |V|$.
- **Exact cyclic greedy interval cover:** For a sorted deduplicated set $A \subset \mathbb{Z}/p\mathbb{Z}$ of size $m$ and interval width $W$, `cover_cyclic(A, p, W)` tries every element $a \in A$ as the left endpoint of the first cyclic interval $[a, a + W - 1] \bmod p$ and runs a clockwise greedy sweep in $O(m^2)$. Because any optimal cyclic cover can be shifted so each interval's left endpoint lies in $A$ and the remaining problem is linear, this computes the **exact** minimum number of $\mathbb{F}_p$-intervals of width $W$ covering $A$. The normalized metric is $c(S) = \mathrm{cover}_{\mathrm{cyclic}}(x(V + S), p, W) / |V|$.
- **Execution envelope:** Standalone zero-dependency Rust crate `native/l5_box_transport` (`rustc 1.100.1`, `--release`, `5/5` unit tests PASS, `0` clippy warnings under `-D warnings`), executed via `run.sh` pinned to 1 thread on CPU 4 (`taskset -c 4`, off reserved CPUs `0-3,32-35`). Measured runtime: `2.01 s` user CPU, `2,148 KiB` (~2.1 MiB) max RSS (`< 4 GB` cap) [pcc:unverified].
- **Deterministic replay:** `l5_box_transport summarize` re-executed `p100003-r0` from scratch and verified byte-identical JSON output (`replay_identical: true`, SHA-256 `eadf3ca26cd2f13c6e2896a5d1297ff1804a4e87e80a8b3b5b0c59eae657836a`) [pcc:unverified].

## 3. Results Table (All 16 Cells) `[pcc:unverified]`

### 3.1 Primary Protocol Primes ($p \in \{100003, 131071, 199999\}$, 3 replicates $\times$ 200 trials)

| Cell | $p$ | $b$ | $n = \#E(\mathbb{F}_p)$ | $W$ | $B = |V|$ | $c(\mathcal{O})$ (pos ctrl) | Trans $c(S)$ min / med / max | Ctrl $c$ min / med / max | Trans min ($2W$) | Trans min ($\sqrt{p}$) | Verdict |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | --- | --- | ---: | ---: | --- |
| `p100003-r0` | 100003 | 13 | 100519 | 47 | 44 | 0.0227 | **0.8864** / 0.9773 / 1.0000 | 0.9091 / 0.9773 / 1.0000 | 0.8636 | 0.7500 | closure |
| `p100003-r1` | 100003 | 13 | 100519 | 47 | 44 | 0.0227 | 0.9318 / 0.9773 / 1.0000 | 0.9318 / 0.9773 / 1.0000 | 0.8864 | 0.7500 | closure |
| `p100003-r2` | 100003 | 13 | 100519 | 47 | 44 | 0.0227 | 0.9318 / 0.9773 / 1.0000 | **0.8864** / 0.9773 / 1.0000 | 0.8864 | 0.7727 | closure |
| `p131071-r0` | 131071 | 2 | 131321 | 51 | 42 | 0.0238 | 0.9048 / 0.9762 / 1.0000 | 0.9048 / 1.0000 / 1.0000 | 0.8810 | 0.7619 | closure |
| `p131071-r1` | 131071 | 2 | 131321 | 51 | 42 | 0.0238 | 0.9286 / 0.9762 / 1.0000 | 0.9048 / 0.9762 / 1.0000 | 0.8810 | 0.7619 | closure |
| `p131071-r2` | 131071 | 2 | 131321 | 51 | 42 | 0.0238 | 0.9048 / 1.0000 / 1.0000 | 0.9286 / 0.9762 / 1.0000 | 0.8810 | 0.7619 | closure |
| `p199999-r0` | 199999 | 11 | 199621 | 59 | 64 | 0.0156 | 0.9375 / 0.9844 / 1.0000 | 0.9219 / 0.9844 / 1.0000 | 0.8906 | 0.7656 | closure |
| `p199999-r1` | 199999 | 11 | 199621 | 59 | 64 | 0.0156 | 0.9062 / 0.9844 / 1.0000 | 0.9375 / 0.9844 / 1.0000 | 0.9062 | 0.7500 | closure |
| `p199999-r2` | 199999 | 11 | 199621 | 59 | 64 | 0.0156 | 0.9219 / 0.9844 / 1.0000 | 0.9219 / 0.9844 / 1.0000 | 0.8906 | 0.7812 | closure |

### 3.2 Merged-Study Toy Primes ($p \in \{1279, 2017, 3329, 8191, 12289, 65537, 262147\}$, 200 trials each)

| Cell | $p$ | $b$ | $n = \#E(\mathbb{F}_p)$ | $W$ | $B = |V|$ | $c(\mathcal{O})$ (pos ctrl) | Trans $c(S)$ min / med / max | Ctrl $c$ min / med / max | Trans min ($2W$) | Trans min ($\sqrt{p}$) | Verdict |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | --- | --- | ---: | ---: | --- |
| `p1279-r0` | 1279 | 8 | 1291 | 11 | 12 | 0.0833 | **0.5000** / 0.9167 / 1.0000 | 0.6667 / 0.9167 / 1.0000 | 0.5000 | 0.5000 | closure |
| `p2017-r0` | 2017 | 2 | 2027 | 13 | 14 | 0.0714 | 0.7143 / 0.9286 / 1.0000 | 0.7857 / 0.9286 / 1.0000 | 0.6429 | 0.5714 | closure |
| `p3329-r0` | 3329 | 17 | 3407 | 15 | 16 | 0.0625 | 0.7500 / 0.9375 / 1.0000 | 0.7500 / 0.9375 / 1.0000 | 0.6250 | 0.5625 | closure |
| `p8191-r0` | 8191 | 2 | 8219 | 21 | 20 | 0.0500 | 0.7500 / 0.9500 / 1.0000 | 0.8000 / 0.9500 / 1.0000 | 0.7500 | 0.7000 | closure |
| `p12289-r0` | 12289 | 9 | 12143 | 24 | 24 | 0.0417 | 0.8333 / 0.9583 / 1.0000 | 0.8333 / 0.9583 / 1.0000 | 0.7917 | 0.6667 | closure |
| `p65537-r0` | 65537 | 73 | 65983 | 41 | 38 | 0.0263 | 0.8947 / 0.9737 / 1.0000 | 0.8684 / 0.9737 / 1.0000 | 0.8421 | 0.6842 | closure |
| `p262147-r0` | 262147 | 16 | 262027 | 65 | 66 | 0.0152 | 0.9242 / 0.9848 / 1.0000 | 0.9394 / 0.9848 / 1.0000 | 0.9091 | 0.7576 | closure |

### 3.3 Counted Operation Ledger (Same Binary, Group Ops and Field Mul/Inv Separated) `[pcc:unverified]`

Representative primary cells (`rep = 0`, 200 trials per arm; full ledger for all 16 cells in `out/cells.jsonl` and `out/cell-*.json`):

| Cell | Translation arm: group ops / field (mul+sqr) / field inv | Control arm: group ops / field (mul+sqr) / field inv |
| --- | --- | --- |
| `p100003-r0` | 13,168 / 42,452 / 13,168 | 191,705 / 704,356 / 191,705 |
| `p131071-r0` | 12,897 / 41,702 / 12,897 | 188,815 / 692,289 / 188,815 |
| `p199999-r0` | 17,475 / 55,587 / 17,475 | 298,594 / 1,096,367 / 298,594 |

(The control arm performs more scalar multiplications because it samples $200 \times |V|$ independent random curve points via $[k]G$, whereas the translation arm samples $200$ points $S = [k]G$ and performs $200 \times |V|$ affine additions $P + S$.)

## 4. Lean 4 Formalization (`lean/BoxTransport.lean`)

- **Toolchain:** `leanprover/lean4:v4.35.0` (zero external dependencies).
- **Gate verification:** `tools/lean/proof-gate.sh research/prime_field_l5_box_transport_20261217/lean` → **`PASS` (19 theorems, 0 trusted)**.
- **Exact statements proved** [pcc:unverified]:

| Declaration | Scope & Statement | Axioms (`#print axioms`) |
| --- | --- | --- |
| `BoxTransport.chord_x_cleared` | Over `Int` (hence every commutative ring / $\mathbb{F}_p$): on $y^2 = x^3 + A x + B$, $(y_P - y_S)^2 - (x_P + x_S)(x_P - x_S)^2 = (x_P x_S + A)(x_P + x_S) + 2B - 2 y_P y_S$ | `propext`, `Classical.choice`, `Quot.sound` |
| `BoxTransport.chord_neg_x_cleared` | Replacing $P = (x_P, y_P)$ by $-P = (x_P, -y_P)$ flips the sign of $2 y_P y_S$ | `propext`, `Classical.choice`, `Quot.sound` |
| `BoxTransport.sign_decomposition_cleared` | For any sign $\sigma$, `xAddNum A B xP (σ * yP) xS yS = xMidNum A B xP xS - 2 * σ * yS * yP` | `propext`, `Classical.choice`, `Quot.sound` |
| `BoxTransport.vieta_sum_cleared` | Sum of the two sign branches is $2 \cdot \mathrm{xMidNum}(x_P, x_S)$, independent of $y_P, y_S$ | `propext`, `Classical.choice`, `Quot.sound` |
| `BoxTransport.vieta_diff_cleared` | Difference of the two sign branches is $-4 y_S y_P$ | `propext`, `Classical.choice`, `Quot.sound` |
| `BoxTransport.vieta_prod_cleared` | Product of the two numerators factors as $(x_P - x_S)^2 \cdot ((x_P x_S - A)^2 - 4 B (x_P + x_S))$ | `propext`, `Classical.choice`, `Quot.sound` |
| `BoxTransport.sub_sq_ne_zero` | Over any `CommField F`: $x_P \ne x_S \implies (x_P - x_S)^2 \ne 0$ | **none** |
| `BoxTransport.xAddF_eq_mobius_plus_sign` | Over any `CommField F`, for $P, S \in E(F)$ with $x_P \ne x_S$: $x(P + S) = \bigl(((x_P x_S + A)(x_P + x_S) + 2B) - 2 y_S y_P\bigr) / (x_P - x_S)^2$ | **none** |
| `BoxTransport.xAddF_pair_sum` | Over any `CommField F`: $x(P + S) + x(-P + S) = 2 ((x_P x_S + A)(x_P + x_S) + 2B) / (x_P - x_S)^2$ | **none** |

**Structural implication:** For fixed $S = (x_S, y_S)$, the $x$-coordinate of $P + S$ is a degree-2/degree-2 Möbius-like rational function of $x_P$ with double pole at $x_P = x_S$, shifted by $\mp 2 y_S y_P / (x_P - x_S)^2$ according to the sign of $y_P = \pm \sqrt{x_P^3 + A x_P + B}$. Over $\mathbb{F}_p$, both the modular inversion $(x_P - x_S)^{-2} \bmod p$ and the quadratic-residue square root $y_P \bmod p$ scramble small-$x$ intervals across $\mathbb{F}_p$, matching the empirical closure $c(S) \approx 1 - O(p^{-1/3})$.

## 5. Sources Checked (KB)

- `research-kb` MCP (`kb_status`: `ready=true`, `revision=60cbb2d67f504d5689d28ad66770ed53`, `last_refresh=2026-12-15T15:53:51Z`, `hybrid_current=false`).
- Queried `box transport translation small-x interval elliptic curve` and `L5 box transport interval cover`:
  - `source:4548c0e85d97245e74d1630798b03532` (`crypto:docs/ic/ECDLP_RESEARCH_TECHNIQUES.md`): small-$x$ factor-base yield background; confirmed no prior L5 translation-stability measurement existed.
  - `source:aff64d0fbcc6ff5d95ae24929df0b0e9` (`crypto-autoresearcher:ledger/proposals/IDEA-20260905-ab4a6e.yaml`): noted that box/interval membership is not compatible with generic group translation.
- Local spec: `experiments/specs/EXP-PRIMEIC-L5-001.yaml` (matched crate path `native/l5_box_transport`, `cell`/`summarize` CLI contract, and `p{100003,131071,199999}-r{0,1,2}` cell matrix).

## 6. Artifact Inventory

- `PROTOCOL.md` — frozen protocol.
- `SEEDS.json` — frozen `isogeny-labs/experiment-seeds/v1` seed manifest.
- `run.sh` — deterministic single-threaded runner (`taskset -c 4`).
- `native/l5_box_transport/` — standalone zero-dependency Rust crate (`5/5` tests, `0` clippy warnings).
- `lean/BoxTransport.lean`, `lean/lakefile.toml`, `lean/lean-toolchain` — Lean 4.35.0 formalization (`proof-gate.sh` PASS).
- `out/summary.json` — aggregate summary and deterministic replay receipt.
- `out/cells.jsonl` — per-cell summary JSONL (16 rows).
- `out/cell-*.json` — per-cell JSON files matching `EXP-PRIMEIC-L5-001.yaml` (16 files).
- `out/trials-*.jsonl` — row-level per-trial JSONL (400 rows per cell, all `< 48 KiB`).
- `out/run.rusage.txt` — `/usr/bin/time -v` resource accounting.
