# Box transport by translation: is the small-x box stable under a group translation? (L5)

**Status:** Executed — **CLOSURE** (`P1` holds on 16/16 cells; falsifier did not fire; `BoxTransport.lean` verified by `proof-gate.sh`) [pcc:unverified].

## Question
Is there a translation $S \in E(\mathbb{F}_p) \setminus \{\mathcal{O}\}$ for which the $x$-image of the small-$x$ factor base $V = \{P : x(P) < p^{1/3}\}$ is again interval-like?

## Summary
- **Primary protocol primes** ($p \in \{100003, 131071, 199999\}$, 3 replicates $\times$ 200 random translations): $\min_S c(S) = 0.8864 \ge 1/2$, median $0.9762$–$1.0000$, indistinguishable from the matched random-point control ($\min = 0.8864$, median $0.9762$–$1.0000$) [pcc:unverified].
- **Merged-study toy primes** ($p \in \{1279, 2017, 3329, 8191, 12289, 65537, 262147\}$, 200 random translations each): $\min_S c(S) \in [0.5000, 0.9242] \ge 1/2$ on all 7 cells [pcc:unverified].
- **Falsifier ($c(S) \le 1/10$):** Did not fire on any of the 3,200 tested non-identity translations (positive control $S = \mathcal{O}$ verified $c(\mathcal{O}) = 1/|V| \le 0.0833$ on all 16 cells) [pcc:unverified].
- **Lean obligation:** `lean/BoxTransport.lean` (`lake build` + `tools/lean/proof-gate.sh` PASS: 19 theorems, 0 trusted).
- **Full report:** [`REPORT.md`](REPORT.md).
- **Reproduce:** `bash research/prime_field_l5_box_transport_20261217/run.sh`.

## Protocol
`PROTOCOL.md` in this directory (also filed in the registry: isogeny-labs/cryptanalysis#2987).

## Standing
Public synthetic toy instances only. Every empirical number is an unverified assertion tagged `[pcc:unverified]`. No `PCC-*` id without a coordinate-input evaluator. No sub-rho or NIST-size claim.
