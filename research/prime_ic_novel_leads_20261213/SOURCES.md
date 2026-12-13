# Sources Checked (`research-kb` MCP & Lead Atlas Receipt)

**Study ID:** `PRIME-IC-NOVEL-LEADS-20261213`  
**Conductor task:** `T-13997`  
**Pull request:** `https://github.com/isogeny-labs/crypto/pull/8125`  
**KB retrieval channel:** `research-kb mcp` (JSON-RPC 2.0 stdio MCP server, configured globally in `~/.pi/agent/mcp.json`, connected with 8 tools via `pi mcp list`).

## 1. Knowledge-Base Status Receipt (`kb_status` via MCP)

- `revision`: `45fa3ffafaf44b8d8af56eca5f65eef1`
- `last_refresh`: `2026-12-12T20:06:27Z`
- `documents`: `50582` (`active_documents`: `50470`)
- `passages`: `485790`
- `declarations`: `23120`
- `backend`: `sqlite-fts5`, `ready`: `true`

## 2. MCP Queries Executed (Positive, Negative, and Lean Declarations)

### Lead 1 — Riemann-Roch Rational-Graph Factor Bases (`g(x)y = h(x)`)

- `search_knowledge` (positive): `"Riemann-Roch rational function g(x) y = h(x) divisor tree factor base split graph"` — zero prior hits for rational-graph bases `g(x)y = h(x)` or binary Miller-divisor tree construction. Nearest hits:
  - `source:abae5c25dda31ef721a7d9e56490c7c3` (`crypto-autoresearcher:knowledge/leads/ecdlp/ic-prime/LEAD-ICP-split-graph-secant-presentation.yaml`) — polynomial split-graph `y = h(x)` only.
  - `source:a4037da5a062b371997da0e03e30cdf0` (`crypto-autoresearcher-live:docs/reports/ecdlp-lead-discovery-20261024/scouting/gate-coding-theory-informatio-C1-Riemann-Roch-excess-lemma-no-AG-code-.md`) — AG-code excess lemma (unrelated to rational-graph factor bases).
  - `paper:1f3fdc7bb52ada73454e39c4064db64a4ef0b43c0c3cee642ab8e895f6910e39` (`research-pdfs:files/treatise.pdf`, §23.4) — polynomial split-graph `y = h(x)` requiring complete splitting of `h^2 - f`.
- `search_knowledge` (negative): `"split graph polynomial h(x)^2 - f(x) obstruction cannot scale splitting probability"` and `"rational function graph factor base negative obstruction fails"`.
- Cross-repo current-main check (post-KB Dec 13 landings): `isogeny-labs/cryptanalysis` PR `#2736` (`research/prime_field_qq_prym_relations_20261212/REPORT.md`) and PR `#2755` (`research/prime_field_m3_pencil_ratchet_20261213/REPORT.md`) — both operate strictly on polynomial split-graph bases `y = h(x)` (`d <= 6`), using Gray-code barycentric Frobenius search to find splitting polynomials.
- `lead_atlas.py --match "Riemann-Roch rational graph g(x)y=h(x) binary Miller divisor tree split-graph factor base secant parabola"`: top scores `14` on unrelated binary/Coppersmith leads; no matching rational-graph lead exists.

### Lead 2 — Semaev Projective Resultant-Coefficient Varieties `V_k` & Exact `S_7` `3|3` Bond Rank

- `search_knowledge` (positive): `"Semaev resultant coefficient variety bond rank S_5 S_6 S_7 tensor unfolding"`.
- `search_knowledge` (negative): `"Semaev bond rank quadratic no subexponential compression KN-OPEN-007"`.
- Accepted sources:
  - `source:1bf2594f2c0c737a92b1b3e337305667` (`crypto-autoresearcher:knowledge/open-problems/KN-OPEN-007.md`).
  - `source:9981d9a164228d1d2133ef0d602cf1e0` (`crypto-autoresearcher-live:knowledge/open-problems/KN-OPEN-007.md`).
  - `source:f239672643a1d2a06ecae3e8cfd9a41c` (`crypto-autoresearcher-live:docs/reports/ecdlp-lead-discovery-20261024/FOLD.md`).
- Cross-repo current-main check (Dec 12 landings): `crypto:research/semaev_bond_rank_20261212/RUN.md` (PR `#7895`, `S_5` middle bond `15/81`) and `crypto:research/semaev_s6_bond_rank_20261212/RUN.md` (`S_6` `2|3` bond `45/289`, empirically noticing `(d+2)(d+4)/8` without projective-variety derivation and without computing `S_7` `3|3`).
- `search_theorems` (`"Semaev"`): returned 5 declarations (`source:4ee7829c684393d829ebf85fea4c4632`, `source:2e7eb0c4b8e447a5c64610afad7e2810`, `source:bb7601d1c1d23e951fb48321482b8412`), none covering resultant-coefficient varieties `V_k` or `S_7` bond ranks.

### Lead 3 — Miller-Cocycle Canonical Primitive `U(R)` (`LEAD-TRF-miller-cocycle-nonhom-transfer`)

- `search_knowledge` (positive): `"IDEA-20261017-e3a6f1 Miller cocycle primitive U gcd(N, p-1) = 1"`.
- `search_knowledge` (negative): `"Miller cocycle primitive U equidistribution random hash no correlation"`.
- `get_source` and `get_context` retrieved verbatim via MCP:
  - `source:fa657d5cb8c328a658d8726ddc74fc75` (`crypto-autoresearcher:ledger/proposals/IDEA-20261017-e3a6f1.yaml`, defining claims K1, K2 [unreviewed], and K3/H1).
  - `source:a2b53326db9d28095c27fd0df45abb21` (`crypto-autoresearcher:knowledge/leads/ecdlp/transfer/LEAD-TRF-miller-cocycle-nonhom-transfer.yaml`, disposition `open_unexamined`).
  - `source:f549e9b450b165f13e498c9ae2dccaea` (`crypto-autoresearcher:knowledge/leads/ecdlp/exotic/LEAD-EXO-miller-pairing-cocycle.yaml`).
  - `source:ed916717c15e018c9416e37034199127` (`crypto-autoresearcher-live:docs/reports/ecdlp-lead-discovery-20261024/scouting/scout-padic-tropical.md`, C2 predicting Weil-Deligne constant `2` for the character-twisted Miller primitive).
  - `source:b3bb46f4f1a1f3bf2033310ef998dba5` (`crypto-autoresearcher-live:docs/reports/ecdlp-lead-discovery-20261024/scouting/gate-p-adic-and-tropical-geom-C1-the-Miller-primitive-U-is-the-Lauter-.md`).
- `search_theorems` (`"Miller"`, `"secant"`): zero matching Lean declarations prior to this study.
- `lead_atlas.py --match "Miller cocycle canonical primitive U gcd(N,p-1)=1 equidistribution character correlation non-homomorphic transfer"`: top hits `LEAD-EXO-miller-pairing-cocycle` (`20`, `open_next_step`) and `LEAD-TRF-miller-cocycle-nonhom-transfer` (`17`, `open_unexamined`).
