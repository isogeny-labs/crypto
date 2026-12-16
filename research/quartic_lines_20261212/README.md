# Projective lines and a thinner exceptional set in genus three

[Input audit](AUDIT.md) · [Pencil estimate](LINES.md) · [Boundary cover](COVER.md) · [Reproduction](CHECKS.md)

**Theorem for review.** For primes $p$ tending to infinity, all but
$$
 \boxed{O_\epsilon(p^{\,2-1/66+\epsilon})}
 \qquad\text{and in particular}\qquad
 \boxed{O(p^{\,2-1/67})}
$$
ordinary absolutely simple genus-three Frobenius sign orbits pass the polarized count below. Each passing orbit contains the Jacobian of a smooth plane quartic over $\mathbf F_p$ with geometric endomorphism order exactly $\mathbf Z[\pi,p/\pi]$. This is an unconditional written argument with ineffective constants, subject to mathematical review. It imposes no parity, nonzero-trace, or conductor restriction. [pcc:unverified]

The test extends the auxiliary-prime list of [#7920](https://github.com/isogeny-labs/crypto/pull/7920). **Keeping that list unchanged** also improves the bound, to $O_\epsilon(p^{2-1/300+\epsilon})$. The two statements concern different sufficient tests. Neither conclusion specifies which sign represents a plane curve.

## The count

Write
$$
 F(T)=T^6+aT^5+bT^4+cT^3+pbT^2+p^2aT+p^3=T^3h(T+p/T),
 \qquad h(X)=X^3+aX^2+(b-3p)X+c-2pa.
$$
Use the member of $\{F(T),F(-T)\}$ with $a>0$ or $a=0,c>0$. Ordinarity excludes $c=0$. Put $R=\mathbf Z[\pi,p/\pi]$ for a root $\pi$. Write $x_i$ for the three roots of $h$ divided by $\sqrt p$. Set
$$
 W=\prod_{i<j}|x_i-x_j|\prod_i\sqrt{4-x_i^2}.
$$

Let $L$ count ground-field principally polarized Deligne classes with underlying lattice an invertible $R$-ideal. Let $N$ count those among them which are geometrically nonhyperelliptic Jacobians. By [the order calculation](AUDIT.md), each vertex has geometric endomorphism order $R$ and $L\gg_\kappa p^{3-\kappa}W$ for any fixed $\kappa>0$. Absolute simplicity implies geometric indecomposability. The dimension-three Jacobian theorem of Oort and Ueno and arithmetic Torelli give a descended curve up to the central sign. In the hyperelliptic case the involution absorbs this sign. In the other case the canonical model is a plane quartic, and a sign change preserves the geometric order. See [the earlier descent argument](https://github.com/isogeny-labs/crypto/blob/18f1c4689577b8f14f7444e423b5d032502a44c3/research/quartic_density_20261212/README.md).

Use primes $\ell\equiv1\bmod4$ through $p^\theta$, deleting the bounded set of low-order rotations in [the incidence argument](AUDIT.md). A **hit** is a simple root $t\ne0$ of $F$ modulo such a prime with $t^2\ne p$. Use the least hitting prime and least such root. Keep the same rotation choices and deletions on overlapping lists.

* Pass if the number $H_F$ of ground-field hyperelliptic curve classes with polynomial $F$, of any endomorphism order, is less than $L/2$. Torelli gives $L-N\le H_F$.
* Also pass if there is a hit and the number $E$ of hyperelliptic vertices sent to hyperelliptic vertices by the following permutation is less than $L/2$. For $P=(\ell,\pi-t)$ multiply the ideal by $P/\bar P$ with the trace-polarization parameter unchanged. The two simple reciprocal factors give distinct $\mathbf Z_\ell$ summands even if other factors repeat. Thus $P$ is invertible and this ratio has norm one. Multiplication by $\ell$ from the old lattice to the new has elementary divisors $(1,\ell,\ell,\ell,\ell,\ell^2)$ and multiplier $\ell^2$. Since $E\ge L-2N$, this criterion forces $N>L/4$.

Thus either test suffices. A failure leaves existence undecided. The objects counted are polarized isomorphism classes, so the conclusion does not count distinct underlying unpolarized varieties.

## Cost of failures

Take $\theta=1/22$, $\alpha=1/33$, $\eta=1/125$, $\beta=37/40$ and $0<\kappa\le1/20000$. Only the analysis uses the shorter cutoff $p^\eta$. A hit there remains the selected least hit on the longer list. This nesting is important for the assertion about the specified test.

**Very small $W$.** Count every triple with $W\le p^{-\beta}$. The [fixed-trace sublevel estimate](AUDIT.md) gives
$$
 O(p^{3-11\beta/10}+p^{2-\beta/2}+p^{3/2}).
$$

**Hits.** On $p^{-\beta}<W\le p^{-\alpha}$ first handle hits through $p^\eta$. On $W>p^{-\alpha}$ handle hits through $p^\theta$. For a failure with a hit, $E\ge L/2$. For each fixed $\ell$ all assigned source sets at different sextics are disjoint by their Frobenius polynomials. Each hyperelliptic polarized source determines a ground-field curve by Torelli. The [uniform incidence estimate](AUDIT.md) bounds their total at this prime by $O(\ell^6p^4)$. Sum over the primes and divide by the corresponding lower bound for $L/2$. This gives the two terms
$$
 O(p^{1+7\eta+\beta+\kappa}+p^{1+7\theta+\alpha+\kappa}).
$$

**Near the boundary without a small hit.** Count all remaining triples in the first range, even if they have a larger hit. The [translated cover](COVER.md) with $u=p^{-\alpha/2}$ gives
$$
 O_\eta(p^{2-\alpha/2}(\log p)^2).
$$

**Interior without a hit.** A remaining failure has $H_F\ge L/2\gg_\kappa p^{3-\alpha-\kappa}$. All these curve classes miss every prime in the upper dyadic band of the longer list. Their polynomials are separable over $\mathbf Q$. By the [line-cover estimate](LINES.md), at most $O_\theta(p^{5-\theta}\log p)$ curve classes qualify in total. Division gives
$$
 O_{\theta,\kappa}(p^{2-\theta+\alpha+\kappa}\log p).
$$

The first five exponents are at most $1.9825$. The final two savings before logs are $\alpha/2=1/66$ and $\theta-\alpha-\kappa=1/66-\kappa$. Let $\kappa$ be smaller than $\epsilon$ and absorb the logs to get the first assertion. For the pure power take $\kappa=1/20000$. Even the smaller saving exceeds $1/67$ by $15578/88440000$, strictly positive. ∎

**Original list.** For the test of #7920 take $\theta=1/100$ and $\alpha=1/150$, retaining the other parameters and letting $\kappa$ be arbitrarily small. The same inequalities hold, with savings $\alpha/2=1/300$ and $\theta-\alpha-\kappa=1/300-\kappa$. This proves the stated original-list estimate.

## Limits of the argument

* A single cutoff plugged into these specific global hit and pencil bounds would be wasteful. At $1/22$ the low-mass hit cost $1+7\theta+\beta+\kappa$ exceeds two. At $1/125$ the interior saving with $\alpha=1/33$ is negative. A second cutoff costs nothing in the test because it selects the least hit.
* With a band of size $Y=p^\theta$, termwise Hasse–Weil on pairs gives an interior curve saving at most $\min(\theta,1/2-10\theta)$ by this estimate. Its maximum is $1/22$. Matching the resulting interior cost to $\alpha/2$ caps this proof at a saving of $1/66$ before class-number and logarithmic losses. This is a limitation of the estimates used. It gives no lower bound on exceptions. Improving it would require a sharper thin-set estimate, cancellation in the family errors, or a different way to charge failed counts.
* The absolute upper bound also holds on the subset with both $F(1)$ and $F(-1)$ prime. A relative bound there requires a denominator estimate. The result supplies neither a prescribed sign nor an effective finite-field threshold.
* [Exact tests](CHECKS.md) exercise the algebraic and counting ingredients. The monodromy, incidence, class-number and asymptotic statements rely on the written proofs and their cited inputs.
