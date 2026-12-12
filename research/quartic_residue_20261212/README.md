# A one-logarithm bound up to three log-log powers

[Quadratic fields](FIELDS.md) · [Effective residue comparison](RESIDUE.md) · [Euler product average](AVERAGE.md) · [Inherited inputs](AUDIT.md) · [Exact checks](CHECKS.md)

**Theorem for review.** For either $\theta=1/22$ or $\theta=1/100$, as the prime $p$ tends to infinity, the number of ordinary absolutely simple genus-three Frobenius sign orbits failing the corresponding polarized test of [#7931](https://github.com/isogeny-labs/crypto/pull/7931) is
$$
 \boxed{O_\theta\!\left(p^{2-\theta}\log p\,(\log\log p)^3\right)} .
$$
Every passing orbit contains a smooth plane-quartic Jacobian over $\mathbf F_p$ with geometric endomorphism ring exactly $\mathbf Z[\pi,p/\pi]$. The two tests are unchanged. This is an unconditional written argument awaiting mathematical review. It covers zero trace, every coefficient parity and arbitrary conductors. [pcc:unverified]

The earlier bound lost $p^\epsilon$ from the order comparison and logarithms. Here the number-theoretic estimates are effective and avoid a Siegel lower bound. No numerical threshold for the geometric inputs or full theorem is claimed. A separate pointwise argument after removing the quadratic-containing family gives $O_\theta(p^{2-\theta}(\log p)^4)$ without the averaging step.

## Setting and certificate

Write
$$
 F(T)=T^6+aT^5+bT^4+cT^3+pbT^2+p^2aT+p^3=T^3h(T+p/T),
 \quad h(X)=X^3+aX^2+(b-3p)X+c-2pa.
$$
Choose from $F(T)$ and $F(-T)$ the representative with $a>0$ or $a=0,c>0$. Ordinarity implies $p\nmid c$. For a root $\pi$ put $K=\mathbf Q(\pi)$, $k=\mathbf Q(\pi+p/\pi)$, $R=\mathbf Z[\pi,p/\pi]$ and $B=\mathbf Z[\pi+p/\pi]$. For the three roots $u_i$ of $h$ divided by $\sqrt p$, let
$$
 W=\prod_{i<j}|u_i-u_j|\prod_i\sqrt{4-u_i^2}.
$$

Count ground-field principally polarized Deligne classes on invertible $R$-ideals by $L$. Let $N$ count the geometrically nonhyperelliptic Jacobians among these. By [the order and descent argument](AUDIT.md), $N>0$ suffices for the sign-orbit conclusion.

Use primes $\ell\equiv1\bmod4$ through $p^\theta$ with the earlier bounded rotation deletions. A hit is a simple nonzero root $t$ of $F$ modulo an eligible prime, with $t^2\ne p$.

* The orbit passes if the total number of ground-field hyperelliptic curve classes with polynomial $F$, of all endomorphism orders, is below $L/2$. Then $N>L/2$.
* It also passes if there is a hit and the number $E$ of hyperelliptic vertices with hyperelliptic image in the neighbor permutation is below $L/2$. Take the least hitting prime and least such root. For $P=(\ell,\pi-t)$ multiply the ideal by $P/\bar P$ with unchanged polarization parameter. Since $E\ge L-2N$, this gives $N>L/4$.

A failure leaves existence undecided. The statement does not prescribe a sign or count distinct unpolarized varieties. The same absolute exceptional bound holds on every subset, including the subset where $F(1)$ and $F(-1)$ are both prime. A proportion within that subset would require its own denominator estimate.

## 1. New mass bound

[The field argument](FIELDS.md) discards $O(p^{3/2})$ sextics whose CM field contains a quadratic subfield. It bounds the entire population of that type by the relative trace and norm. On the remaining fields the degree-three relative Artin representation is irreducible. [The residue estimate](RESIDUE.md) then compares its value at one with the Euler product at $1+1/\log p$, uniformly even if both Dedekind zeta functions have a common real zero nearby. Including the local order corrections yields
$$
 L\gg p^3W/(\log p)^3 .
$$

The [signed character average](AVERAGE.md) discards a further $O(p^{1/10})$ polynomials and gives
$$
 L\gg p^3W/D(p),\qquad D(p)=(\log\log p)^3 .
$$
Here and below the discarded polynomials are charged in full. The averaging argument runs over the whole family of distinct irreducible representations. It requires no equidistribution assertion within the subset missing primes. The count also works with $D(p)=(\log p)^3$ by omitting that argument.

## 2. Summing the costs

Set $\eta=1/2000$, $\beta=19/20$, $\alpha=6\theta/5$ and $T=p^{-\alpha}$. We use the [audited estimates](AUDIT.md).

**Extremely small mass.** The fixed-trace bound counts all $W\le p^{-\beta}$ at cost
$$
 O(p^{3-(1+27/250)\beta}+p^{2-\beta/2}+p^{3/2}).
$$
All exponents are at most $1.9474$.

**Hits.** For $p^{-\beta}<W\le T$ charge failures with a hit through $p^\eta$. This shorter list contains the selected least prime whenever it has a hit. For $W>T$ charge failures with any hit through $p^\theta$. At fixed $\ell$ the incidence estimate gives $O(\ell^6p^4)$ possible hyperelliptic sources. Distinct polynomials use disjoint source sets and each failure costs at least $L/2$. Summing the two ranges therefore costs
$$
 O\!\left(D(p)(p^{1+7\eta+\beta}+p^{1+7\theta+\alpha})\right).
$$
The larger exponent is $1.9535<2-1/22$.

**Boundary without a short hit.** Count all remaining triples with $W\le T$, even if a later prime hits. The two-center bound applies since $\alpha<1/12$. Its cost is
$$
 O(p^2 T^{8/9}(\log p)^5)=O(p^{2-16\theta/15}(\log p)^5).
$$
The spare $\theta/15$ absorbs all five logarithms. At the old choice $\alpha=9\theta/8$ this spare power would vanish.

**Interior without a hit.** For $W>1$ use the unrestricted line estimate with $Y=p^\theta$. The number of missed hyperelliptic curve classes with separable polynomial is $O_\theta(p^{5-\theta}\log p)$ and each failure now costs $\gg p^3/D(p)$ classes.

For $T<W\le1$ use dyadic shells $\tau/2<W\le\tau$, retaining only $W>T$. The band $[Y/2,Y]$ with $Y=p^\theta\tau^{8/11}$ is within the specified list after deletion, with
$$
 Y\ge p^{7\theta/55}.
$$
Thus the stronger character norm in the earlier angle argument gives the missed-curve bound
$$
 O_\theta(p^{5-\theta}\tau^{14/11}\log p).
$$
The first test fails, so a remaining polynomial costs at least $L/2\gg p^3\tau/D(p)$ classes. The total per shell is $O_\theta(p^{2-\theta}D(p)\tau^{3/11}\log p)$. These powers of $\tau$ form a bounded geometric sum. Combining the costs gives the asserted bound for either choice of $D(p)$. ∎

## 3. What remains open

The single $\log p$ comes from the number of primes in the line-count band. The three log-log powers come from bounding small corrected Euler factors individually. Removing them by averaging over all fields would require enough control of the distribution **on the missed population** or an exceptional family even smaller than the bound being proved here. The new estimate is upper-bound evidence only and does not imply these losses are necessary.

The zero comparison and field exclusions supply effective analytic constants with very large exponents in the proof. The inherited incidence argument spreads fixed equations, jets and compactification data after excluding unspecified characteristics. We have not computed those exclusions or the jet order. This paper gives no explicit finite-field performance threshold. The [native checks](CHECKS.md) certify finite identities independently of the analytic and geometric inputs.
