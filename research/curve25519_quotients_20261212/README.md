# Curve25519 quotient isogenies for ecdb (2026-12-12)

Computes and certifies `E -> E/<T2>` (degree 2) and `E -> E/<T4>`
(degree 4) for Curve25519 — the catalogue gap where every standardised
cofactor curve has `isogeny_count = 0` in ecdb. See `REPORT.md` for the
models, certificates, and reproduction commands.

- Producer/certifier: `src/bin/curve25519_quotients.rs` (28 checks
  [pcc:unverified]).
- Dataset: `curve25519_quotients.json`; figure: `volcano.svg`.
- Walk replay: `runs/walk-ell2-depth2/` (`isogeny_walk verify` passes
  [pcc:unverified]).
- ecdb wiring: `ecdb/src/import/cofactor_quotients.rs`, the walk
  importer's default files, and the Lambda input list.
