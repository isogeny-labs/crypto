# When one observation changes the deadline

[Paper](../../papers/pencil-threshold/threshold.pdf) · [Frozen protocol](PROTOCOL.md) · [Claim map and self-review](REVIEW.md) · [Lean and replay](proof/README.md) · [Leads](LEADS.md)

Require one checked synthetic incidence difference or explicit
failure. For q=h/(gp)→∞ with q=o(log p), fixed rational β>1,
η=q^(−β), T=β log q+log 2 and δ=η^(1/3), require failure ≤η
and gδ/log q→∞. Use the exact price conventions of §10.

The draft gives independent and adaptive infimum caps
3h+gp(T+C*δ+o(δ)) and 3h+gp(T+o(δ)), respectively, with
C*=6/2^(4/3). A single test before the second installation
suffices for the adaptive cap. Both bills have the same leading
terms. [pcc:unverified]

At fixed rational C>C* the paper prices the independent mean
under cap 3h+gp(T+Cδ) to o(gp), including failures, mixtures
and paid early checks. The adaptive construction has a stated
mean but its optimality for that objective remains open.

Independent mathematical review pending. Written proof with a
finite directional estimate in Lean. No empirical or cryptographic
performance claims.
