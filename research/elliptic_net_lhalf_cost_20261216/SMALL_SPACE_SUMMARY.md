# Final summary — small-space extension

Deliverables:
- `note.md`: rigorous note, derivations, source citations, port analysis, gaps.
- `cost_check.py`: quick numerical check of the exponent identities/minimizer.
- `SUMMARY.md`: this summary.

## Bottom line

A small-space single-tape version is **already rigorously available** as a
corollary of the 15 December preprint:

> deterministic single-tape worst-case bit time
> $L_q[1/2,\sqrt{12}]$ with working space $2^{O(\sqrt n)}$ bits.

Reason: the 15 December multitape algorithm has
$T_{15}\le\SM(Y^{12}+Y^6n^{(1/2+o(1))d})$ and $S_{15}\le\SM$ bits
(`cost.tex`, `eq:total`, `storage.tex` streaming evaluation). Standard
single-tape simulation costs $O(T_{15}S_{15})$ transitions and $O(S_{15})$
space. Since $\log_2\SM=O(\sqrt n)=o(X_n)$, the $S_{15}$ factor does not
change the leading constant. At $\alpha=\sqrt{12}$,
$\max\{12/\alpha,6/\alpha+\alpha/2\}=\sqrt{12}$.

## Comparison with 16 December dense single-tape proof

- 16 Dec dense: $T\le\SM(Y^{10}+Y^6n^{d/2})$, space $\SM Y^2$.
  At $\alpha=\sqrt{12}$, space is $2^{\Theta(X_n)}=2^{\Theta(\sqrt{n\log n})}$,
  not $2^{O(\sqrt n)}$.
- 15 Dec streaming: $T\le\SM(Y^{12}+Y^6n^{(1/2+o(1))d})$, space $\SM$ bits.
  It avoids degree-$K$ coefficient arrays via streaming geometric
  interpolation, finite residue extraction, per-node scalar evaluation in
  $K^5 n^{O(1)}$ time and $n^{O(1)}$ working bits, and the one-node-at-a-time
  transpose formula `eq:transpose`.
- Direct port into single-tape accounting yields the same small-space bound
  $T\le\SM(Y^{12}+Y^6n^{d/2})$, $S\le\SM$, with no leading-constant loss.

## Remaining gap

A literal line-by-line port into the 16 December
rational-shell-weights + $p$-adic-lifting formalism (`lifting.tex`,
$R=(\Z/p^{e+1}\Z)[t_0]/(\widetilde f)$, interpolation before division by
$p^e$) is not written upstream. It requires either (a) using the 15 December
$\F_p$-valued shell construction (no $p\mid N_0$), or (b) proving the
streaming/transpose evaluation over $R$, including nonunit/zero node bases
and commutation of the transposed functional with deferred $p^e$ division.
This is not needed for the theorem-level corollary above, which follows via
the 15 December proof plus simulation. Also note both explicit-constant
proofs are mathematical, not end-to-end Lean-verified (the Lean theorem is a
different algorithm with an existential constant).
