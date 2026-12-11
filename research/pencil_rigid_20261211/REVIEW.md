# Proof review for #7844

Self-review, 2026-12-11. External mathematical review remains pending.
This review uses identities and boundary cases only. The finite audit in
[#7834](https://github.com/isogeny-labs/crypto/pull/7834) remains separate.

| Potential failure | Check against the [paper](../../papers/rigid-pencil-gap/rigid.pdf) |
|---|---|
| An automorphism defined only over an extension | Work with all geometric roots. Every nonaxis affine line meeting d grid points would project bijectively to both factors. Infinity meets none. Only the two concurrency points lie on three or more d-secants. Their unordered pair fixes the line at infinity, reducing the entire projective problem to the two affine cases of §3. |
| A diagonal test misses a symmetry | Set v=u. A factor self-map must have zero translation by the coefficient of degree d−1 and unit scale by the linear and constant coefficients. Nevertheless the permutation of the two variables is a nonidentity projectivity. |
| Bad primes or intersection at infinity | The two leading pure powers cannot vanish simultaneously on the line at infinity. The critical-point calculation divides only by d and d−1. At most 2(d−1) nonzero residues are lost. At d=4 the smallest permitted prime is 17. No assertion below the frozen threshold is needed. |
| Wrong transport direction | For a column of generators P, the new equation is vᵀM P(Tx). The old pair is (Tx,Mᵀv). The gradient uses Tᵀ and both maps are invertible, including on the base. |
| Losses correlated across layers | Expanding g/f in §7 gives the same determinant factor for every positive layer. The degree-m leading term comes from m linear terms in P. The constant layer uses the second row test separately. A single slope may lose many hits. Only the total number of missing incidence entries is used. |
| Counting the same hit twice | Fix a second row. Each nonzero quotient monomial uses a distinct earlier pivot, with nonzero normalization scalar. All these columns precede the second block. For k=0 the one constant survives. For k=d−2 the omitted terms of degree d−1 still do not enter. |
| Sampling bias | For a fixed nonzero shear each eligible slope allows p−1 first-row scales and (p−2)(p−1) second rows. The three forbidden second directions are distinct because e and c+erᵈ are both nonzero on the first direction. All failures count in the original denominator. |
| Undercharging setup or output | Even a failed selector multiplies and tests. For success, two generators times two elementary shifts times two directions gives eight shifts. Each triangular update uses two operations. Coefficient reversal tests, sortedness, rank and output checks use comparisons and index arithmetic. All normalization and merge field work is included. A zero c saves a merge without changing residual support. |
| Later fill or a cheaper output formula | Later fill cannot undo earlier visits. The universal ceiling allows dense pivots. A direct complete-intersection formula bypasses the kernel and falls outside this comparison. |

[Lean replay and proof boundary](proof/README.md) · [Frozen question](QUESTION.md).
The grid background is consistent with [Affine Cartesian codes](https://arxiv.org/abs/1202.0085),
Lemmas 2.2–2.3. The proof here is self-contained. The local knowledge-base
search executable was unavailable. Literature priority has not been established.
