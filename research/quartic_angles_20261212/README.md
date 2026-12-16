# Localizing genus-three line counts by Frobenius angle

[Positive majorant](ANGLES.md) · [Weighted moments](MOMENTS.md) · [Audit of earlier results](AUDIT.md) · [Reproduction](CHECKS.md)

**Theorem for review.** For the polarized certification rule of [#7924](https://github.com/isogeny-labs/crypto/pull/7924), the number of exceptional ordinary absolutely simple genus-three Frobenius sign orbits over $\mathbf F_p$ satisfies
$$
 \boxed{O_\epsilon(p^{2-1/22+\epsilon})},
 \qquad\text{in particular}\qquad \boxed{O(p^{2-1/23})}.
$$
With the original list of [#7920](https://github.com/isogeny-labs/crypto/pull/7920), the respective bounds are $O_\epsilon(p^{2-1/100+\epsilon})$ and $O(p^{2-1/101})$. Every passing orbit contains a smooth plane-quartic Jacobian over $\mathbf F_p$ with geometric endomorphism order exactly $\mathbf Z[\pi,p/\pi]$. This is an unconditional written argument, with ineffective constants and pending mathematical review. It covers all parities, zero trace and arbitrary conductors. [pcc:unverified]

The previous [two-center proof](https://github.com/isogeny-labs/crypto/pull/7929) saved $8\theta/17$ up to epsilon, where $\theta$ is the prime-list exponent. Its global missed-curve estimate lost a factor $1/W$ when divided by the mass at small $W$. Here a weighted family estimate recovers more than that factor. The certificate and the prime lists are unchanged.

## What the count certifies

Use the sign orbit of $F(T)$ and $F(-T)$, writing
$$
 F(T)=T^6+aT^5+bT^4+cT^3+pbT^2+p^2aT+p^3=T^3 h(T+p/T),
 \qquad h(X)=X^3+aX^2+(b-3p)X+c-2pa.
$$
Choose $a>0$ or $a=0,c>0$. Ordinarity implies $p\nmid c$. For a root $\pi$ put $R=\mathbf Z[\pi,p/\pi]$. If the roots of $h$ divided by $\sqrt p$ are $u_i=2\cos(2\pi x_i)$ then
$$
 W=\prod_{i<j}|u_i-u_j|\prod_i\sqrt{4-u_i^2}.
$$

Let $L$ count ground-field principally polarized Deligne classes on invertible $R$-ideals, and $N$ the geometrically nonhyperelliptic Jacobians among them. The [order and descent argument](AUDIT.md) gives $L\gg_\kappa p^{3-\kappa}W$ at any fixed $\kappa>0$, and $N>0$ suffices for the assertion about the orbit.

Use the primes $\ell\equiv1\bmod4$ through $p^\theta$, with $\theta=1/22$ or $1/100$ and the same bounded rotation deletions as before. A hit means a simple nonzero root $t$ of $F$ modulo $\ell$ with $t^2\ne p$.

* The orbit passes if fewer than $L/2$ ground-field hyperelliptic curve classes, of any order, have polynomial $F$. Then $N>L/2$.
* It also passes if there is a hit and the neighbor count $E$ is below $L/2$. Use the least prime giving a hit and its least such root. With $P=(\ell,\pi-t)$, the neighbor permutation multiplies the lattice by $P/\bar P$ with unchanged trace parameter. Count hyperelliptic sources with hyperelliptic image. Since $E\ge L-2N$, this test gives $N>L/4$.

An exception fails both tests. It may still contain a plane Jacobian. Neither test guarantees the prescribed sign or counts distinct unpolarized underlying varieties. On any subset, including those with $F(1)$ and $F(-1)$ both prime, the bound is absolute. A relative estimate there needs a denominator theorem.

## Proof

Take
$$
 \beta=19/20,\qquad \eta=1/2000,\qquad
 \alpha=9\theta/8,\qquad T=p^{-\alpha},\qquad 0<\kappa\le1/20000 .
$$
Use the [audited inputs](AUDIT.md) as follows.

**Very small mass.** Count all triples with $W\le p^{-\beta}$ using the fixed-trace gain $27/250$. This costs
$$
 O\!\left(p^{3-(1+27/250)\beta}+p^{2-\beta/2}+p^{3/2}\right).
$$

**Hits.** For $p^{-\beta}<W\le T$ charge failures with a hit through $p^\eta$. This shorter list is an initial segment, hence includes the selected least hit whenever nonempty for that polynomial. For $W>T$ charge failures with any hit through $p^\theta$. At each prime the hyperelliptic source sets for distinct polynomials are disjoint. By incidence there are $O(\ell^6p^4)$ possible source classes, and each failure with a hit uses at least $L/2$ of them. Summing over the two ranges and dividing by the respective lower bounds gives
$$
 O_\kappa(p^{1+7\eta+\beta+\kappa}+p^{1+7\theta+\alpha+\kappa}).
$$

**Boundary without a short hit.** Count all remaining triples with $W\le T$, even those with a later hit. Since $\alpha<1/12$, the [two-center bound](https://github.com/isogeny-labs/crypto/blob/9139e930614c5f2c6f11aadd15a3863b3ac7e99d/research/quartic_tilt_20261212/COVER.md) gives
$$
 O(p^2 T^{8/9}(\log p)^5)=O(p^{2-\theta}(\log p)^5).
$$

**Remaining misses.** For $W>1$ use the unrestricted [pencil bound](MOMENTS.md) at $Y=p^\theta$. There are $O_\theta(p^{5-\theta}\log p)$ hyperelliptic curve classes missing that band with separable sextic. Each failure now requires at least $L/2\gg_\kappa p^{3-\kappa}$ such curve classes by the first test.

For $T<W\le1$, take shells $\tau/2<W\le\tau$ with $\tau=2^{-j}\ge T$, retaining only $W>T$. In each shell analyze the band
$$
 [Y/2,Y],\qquad Y=p^\theta\tau^{9/11}.
$$
The band is contained in the allowed range before the same bounded deletions. The absence of any hit through $p^\theta$ implies a miss there, even though the band depends on the shell. By the [weighted pencil lemma](MOMENTS.md) there are at most
$$
 O_\theta(p^{5-\theta}\tau^{13/11}\log p)
$$
qualifying hyperelliptic curve classes in that shell. This counts curve classes with all endomorphism orders. Each failing polynomial accounts for $\gg_\kappa p^{3-\kappa}\tau$ of them, and different polynomials use disjoint classes. The resulting shell cost is
$$
 O_{\theta,\kappa}(p^{2-\theta+\kappa}\tau^{2/11}\log p).
$$
The sum of $\tau^{2/11}$ is bounded independently of $p$. Thus including $W>1$ the cost is $O_{\theta,\kappa}(p^{2-\theta+\kappa}\log p)$.

**Conclusion.** The very-small-mass and two hit estimates have exponents at most $1.95355$, strictly below $2-1/22$. This gives the combined bound
$$
 O_{\theta,\kappa}\big(p^{2-\theta}(\log p)^5+p^{2-\theta+\kappa}\log p\big).
$$
Choose $\kappa<\epsilon$ to obtain both epsilon bounds. With $\kappa=1/20000$, the savings $1/22-\kappa$ and $1/100-\kappa$ exceed $1/23$ and $1/101$, so the stated pure powers follow. ∎

## Remaining limits

On the bulk $W\asymp1$, the two-prime permutation sheaf has rank of order $Y^{10}$. For a single band $Y=p^\gamma$, termwise square-root estimates and the diagonal term yield a saving $\min(\gamma,1/2-10\gamma)$ up to logs, with $\gamma\le\theta$. The maximum here is $\theta$. Localization eliminates the small-mass loss but does not improve that bulk estimate. Surpassing it requires new input. This is a restriction of the argument, with no implication of a matching lower bound on exceptions.

The epsilon absorbs sieve logarithms and the arbitrarily small power lost in the order-class comparison. No effective validity threshold or sign distribution is deduced. The [finite controls](CHECKS.md) check algebra and bookkeeping separately from the geometric and analytic arguments.
