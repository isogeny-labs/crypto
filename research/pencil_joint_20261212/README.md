# Joint memory cost for one synthetic incidence certificate

[PR #7979](https://github.com/isogeny-labs/crypto/pull/7979) · [Paper](../../papers/pencil-joint/joint.pdf) · [Frozen protocol](PROTOCOL.md) · [Claim map](REVIEW.md) · [Lean](proof/README.md) · [Leads](LEADS.md)

How much information about the first set of relations must survive
when later sets have yet to be sampled? Keep the same fixed target,
terminal scan, work and failure tests as in #7973. Charge peak bits M
throughout and switch bits S immediately before learning sum two.

Write H = pμ log(1/μ) for μ = √A/L. The draft derives the following
bounds for sufficiently large fixed D and fixed 1 ≤ b ≤ c₀D.

- Even E M ≤ p/b forces E S ≥ c₁ H exp(−D + c₂b).
- One policy has M ≤ p/b and S ≤ C₁ H exp(−D + C₂b) on every path.

Factors are independent of D and b. The onset can depend on both.
This prices the logarithm of the penalty over the standalone switch
scale H exp(−D). Taking b proportional to D rules out simultaneously
attaining both standalone orders with factors uniform in D.

Analytic draft awaiting independent review. The verifier and sealed
trace use separate space and their work is billed. No empirical
results or comparison with generic algorithms follows.
