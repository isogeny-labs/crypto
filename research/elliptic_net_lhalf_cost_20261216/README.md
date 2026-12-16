# Elliptic-net \(L[1/2]\): explicit-constant and small-space frontier

Extension of K. Zhang, *Elliptic Curve Discrete Logarithms in \(L[1/2]\) Time*
(Hexagon `2612.02490v1`, 2026-12-15/16; upstream tags `ec-dlog-sqrt12-v1`,
`ec-dlog-lean-v1`).

## Exact cost frontier

The current paper proves `T <= 2^{O(sqrt n)}(Y^{10} + Y^6 n^{d/2})`, i.e.
`(A,v,R)=(6,1/2,10)` in the model
`log2 T <= SM * (Y^{A+o(1)} n^{(v+o(1)) d} + Y^{R+o(1)})`, with
`d ~ t sqrt(n/log2 n)` and `log2 Y = (1/t+o(1)) X_n`.
The leading constant is

`c(A,v,R) = min_{t>0} max(A/t + v t, R/t)`,
which is `2 sqrt(A v)` for `R <= 2 A` and `R sqrt(v/(R-A))` otherwise.

For `A = 6 - delta`, `v = 1/2 - eps`:

- current baseline `(6,1/2,10)`: `c = sqrt(12)`;
- `sqrt(10)` in the current `R=10` model iff
  `delta + 12 eps - 2 delta eps >= 1` (equivalent to `A v <= 5/2`);
  in particular `A=5,v=1/2` gives `sqrt(10)`;
- `c = 3` in the current `R=10` model iff
  `delta + 12 eps - 2 delta eps >= 3/2` for `delta <= 1`, and
  `9 delta + 100 eps >= 14` for `1 < delta < 6`;
  e.g. `(6,3/8,10)` and `(40/9,1/2,10)` are endpoints.

No general-input proof lowering `A` or `v` is in the upstream notes:
`shell-cutoff` gives the sufficient shell bound `m_h <= B^{3/2+o(1)}` only
as finite certificates; the other routes are conditional or obstructed.

## Proved special-case corollary

Using the computed odd prime-to-`p` block `M` of `#E(F_q)` and
`b = 3 + ceil(log2 M)` in place of `n` in the search parameters:

`log2 T <= (sqrt(12)+o(1)) sqrt(b log2 b) + O(sqrt b + log n)`.

Thus `b <= (gamma+o(1)) n` gives `c <= sqrt(12 gamma)`: `gamma=5/6`
gives `sqrt(10)`, `gamma=3/4` gives `3`, `gamma=1/2` gives `sqrt(6)`,
`gamma=1/3` gives `2`.  This is unconditional per input (Schoof point count
gives `M`), but does not improve the uniform worst case.

## Small-space corollary

The 15 December multitape streaming algorithm has time
`SM(Y^{12}+Y^6 n^{d/2})`, space `SM = 2^{O(sqrt n)}` bits, and still attains
`sqrt(12)` at `alpha=sqrt(12)` (the extra `Y^2` over the dense `Y^10` term
is not active at the optimum).  Standard one-tape simulation costs
`O(T S)` transitions and `O(S)` space; since `log2 SM = O(sqrt n)=o(X_n)`,
a deterministic single-tape machine with worst-case time
`L_q[1/2,sqrt(12)]` and working space `2^{O(sqrt n)}` bits follows.
The 16 December dense single-tape proof has space `SM Y^2 =
2^{Theta(sqrt(n log n))}`.  A literal line-by-line port of the streaming
stage into the rational-shell/`p`-adic lifting formalism is still open, but is
not needed for the theorem-level corollary.

## Rust tool

`src/cryptanalysis/elliptic_net_lhalf_costs.rs` implements the closed form,
optimal parameter, golden-section cross-check, target frontier predicates,
odd-block constants and dense/streaming/space exponents, with unit tests.

## Sources checked (KB)

The earlier session queries (`elliptic nets ECDLP`,
`elliptic divisibility sequences discrete logarithm`, `EV-NET-001`) returned
`source:8660fc1adcaaded9fa1206a072f861b8`
(`crypto-autoresearcher:knowledge/techniques/KN-TECH-009.md`),
`source:f0f0be76db5752b110cdd1bb0c01d477`
(`crypto-autoresearcher:knowledge/leads/ecdlp/exotic/LEAD-EXO-elliptic-net-eds.yaml`),
and `source:58e62846b4ad9dcd763f129aca383f00`
(`crypto:research/notes/cm-isogeny/RESEARCH_EDS_RESIDUE.md`).  The KB
catalog (refreshed 2026-11-20) predates the 2026-12-15/16 preprints; the
imported paper and upstream supplement notes are the primary sources.
[pcc:unverified]
