# Prime-field cube-root ECDLP: new decomposition-oracle leads

Task T-194, 2026-12-11. Draft tracking PR; the ACTIVE.md line is pending release of a conflicting
Conductor scope (T-193).

Goal: derive and test new leads for the prime-field cube-root ECDLP algorithm. The recorded
binding gap is the m=6 decomposition oracle: the balanced 3+3 MITM engine costs about p^1/2 per
residual against the p^1/3 envelope. This directory will contain the derived leads, their cost
models and falsification conditions, and native Rust experiments with exact recovery controls.

Scope: toy/synthetic prime-field curves only; no deployed target, no unqualified cube-root or rho
claim; all results [pcc:unverified].
