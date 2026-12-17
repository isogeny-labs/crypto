# Exponent-level closure of the net-evaluation route into index calculus

PR #8558, 2026-12-17. Closes the one sub-argument of #8504 §4 that was asserted
rather than argued: that the elliptic net's `O(m)` evaluation of `S_m` cannot
help prime-field index calculus.

- `NOTE.md` — the argument, tables, scope and consolidated status of the line.
- `report.typ` / `report.pdf` — one-page report (typst 0.14.2).
- `figure.py` / `closure.svg` / `closure.png` — the figure. Frozen evidence
  script under the AGENTS.md no-Python exception (#8503/#8529 precedent);
  rendered with the system matplotlib. The canonical implementation is the Rust
  instrument `src/cryptanalysis/elliptic_net_ic_closure.rs` (6 unit tests).

Result: an enumerate-and-test route needs `|F|^m >~ m! q` for decompositions to
exist at all, so a *free* decomposition test still costs `~q = rho^2`, for every
`m` and every factor-base size. No curve measured, no speed-up claimed;
everything `[pcc:unverified]`.
