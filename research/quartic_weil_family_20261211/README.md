# Prime orders in an explicit family of ordinary threefolds

**Theorem.** For sufficiently large $R$, the construction below gives
$\Theta(R^{4/3}/(\log R)^2)$ distinct pairs of a prime field and an isogeny class of ordinary absolutely simple abelian threefolds. Their orders $r$ are prime in $[R,2R)$. Each class contains a principally polarized representative. Each gives a smooth plane quartic over the original field whose Jacobian has either the prescribed Frobenius polynomial or its quadratic twist. The two alternatives have different base-field orders. [pcc:unverified]

Under uniform sampling of the constructed field and class pairs, the prime exceptions in [PR #7841](https://github.com/isogeny-labs/crypto/blob/081330d80600fe92021db9722835f6e230e4fcda/research/quartic_prime_blocks_20261211/README.md) have mass $O(R^{-1/12}(\log R)^2)$. This supplies an unconditional transfer of **order avoidance** to actual abelian isogeny classes. Applying the signed first-link theorem to plane-quartic Jacobians still requires the correct sign over the ground field and its other model hypotheses. [The geometric argument](DESCENT.md) isolates that issue.

See the [protocol](MODEL.md), [finite audit](CHECKS.md) and [transcript](finite.txt). No target recovery or timing measurements enter this study.

## Constructing the family

Use every prime $p$ with $5R/4\le p^3\le 7R/4$. For each such field use every prime

$$
p^3+\frac{p^{5/2}}{32}\le r\le p^3+\frac{3p^{5/2}}{32}.
$$

These intervals lie inside the block for sufficiently large $R$. Consider the Frobenius characteristic polynomial in the monic convention

$$
F(T)=T^6+aT^5+bT^4+cT^3+pbT^2+p^2aT+p^3.
$$

Set $a$ equal to the nearest even integer to

$$
v=\frac{r-p^3-1-p(p+1)/2}{p^2+1}
$$

with ties downward. Put $\Delta=r-p^3-1-(p^2+1)a$. Use every even integer $b$ for which $c=\Delta-(p+1)b$ gives

$$
0<a\le\sqrt p/8,\qquad -5p/8\le b\le13p/8,\qquad
|c|\le p^{3/2}/8,\qquad p\nmid c. \tag{1}
$$

Thus $F(1)=r$. Since $p,r$ are odd and $a,b$ are even, $c$ is odd.

For large $p$, $v$ lies between $\sqrt p/32-1/2+O(1/p)$ and $3\sqrt p/32-1/2+O(1/p)$. Rounding changes it by at most one, so the first condition holds eventually. Furthermore

$$
\left|\frac{\Delta}{p+1}-\frac p2\right|
\le\frac{p^2+1}{p+1}<p.
$$

The interval for $b$ imposed by the size of $c$ has center $\Delta/(p+1)$ and radius $p^{3/2}/(8(p+1))<\sqrt p/8$. It lies inside the stated $b$ range. Hence the number of even integers in it is $p^{3/2}/(8(p+1))+O(1)$. For $b=2j$, the excluded congruence $2j\equiv\Delta\bmod p$ removes at most one, since the interval for $j$ has length less than $p$. There are $\Theta(\sqrt p)$ choices uniformly in the selected order. The construction places no unproved prime constraint on any of these final coefficient choices.

## Weil roots, ordinarity and realization

Form the real cubic
$$
h(x)=x^3+ax^2+(b-3p)x+c-2pa,\qquad F(T)=T^3h(T+p/T).
$$
Write $A=a/\sqrt p$, $B=b/p$, $C=c/p^{3/2}$. Then $p^{-3/2}h(z\sqrt p)=z^3+(B-3)z+A(z^2-2)+C$. The signs at $z=-2,-1,1,2$ are respectively negative, positive, negative, positive. Indeed at $\pm2$ the odd part has absolute value $2(1+B)\ge3/4$ while the remaining part has magnitude at most $3/8$. At $\pm1$ the odd part has magnitude $2-B\ge3/8$ while the remaining part is at most $1/4$ in absolute value. Thus $h$ has three distinct roots strictly between $-2\sqrt p$ and $2\sqrt p$. Each gives two conjugate nonreal roots of $F$ of absolute value $\sqrt p$.

Modulo two, $F=T^6+T^3+1=\Phi_9(T)$. This is irreducible over $\mathbf F_2$ since 2 has order 6 modulo 9, and is separable. Hence $F$ is irreducible over $\mathbf Q$. In particular the possible splitting of the Jacobian order into smaller factors is not being used as a substitute for irreducibility.

Write $\pi$ for a root and $K=\mathbf Q(\pi)$. The Newton polygon at $p$ has slopes $-1$ and 0, each of horizontal length three, since the middle coefficient is a unit and the reciprocal coefficients have the indicated powers of $p$. Hence the normalized valuations of the roots are 0 and 1, three of each.

Here we use Honda–Tate in the following precise form. A $p$-Weil number gives a simple isogeny class over $\mathbf F_p$ with characteristic polynomial a power of its minimal polynomial. The exponent is the least common denominator of the endomorphism algebra's local invariants. At places over $p$ these are the normalized valuation of $\pi$ times the local degree, modulo one. Other finite invariants vanish and there are no real places here. All invariants therefore vanish. The exponent is one and the dimension is three. The slopes give ordinarity. The order of rational points is $F(1)=r$. Different $b$ give different characteristic polynomials, and different $r$ at one field cannot duplicate a polynomial. See [DESCENT.md](DESCENT.md) for the additional proof of absolute simplicity.

## Counting fields, orders and classes

Put $P=R^{1/3}$. There are $\Theta(P/\log P)$ allowed prime fields by the prime number theorem on a fixed-ratio interval. The only short-interval input we need is the classical unconditional prime number theorem for intervals of length $x^\theta$ at a fixed $\theta>7/12$ and $\theta<1$ (Huxley's theorem). In fact $\theta=3/4$ suffices. Starting at the lower endpoint, concatenate intervals of length $x^{3/4}$ with $x$ the current left endpoint until the next full interval would exceed the upper endpoint. All endpoints are asymptotic to $p^3$. The total length is $p^{5/2}/16$, while the unused length is $O(p^{9/4})=o(p^{5/2}/\log p)$. Each full interval has prime count asymptotic to its length divided by $3\log p$, uniformly since its left endpoint tends to infinity. Endpoint rounding changes no main term. The total is asymptotic to $p^{5/2}/(48\log p)$ for each $p$.

Multiplying the numbers of fields, primes per field and choices per prime gives

$$
\Theta\!\left(\frac{P}{\log P}\frac{P^{5/2}}{\log P}\sqrt P\right)
=\Theta\!\left(\frac{R^{4/3}}{(\log R)^2}\right).
$$

No independence of prime events is assumed. Intervals for different fields may overlap. One order $r$ forces $p=r^{1/3}+O(\sqrt P)$ by the prescribed window, giving $O(\sqrt P)$ possible integer fields. For each of them $a$ is fixed and there are $O(\sqrt P)$ choices of $b$. Thus any single order has at most $O(P)$ pairs. In particular the family has $\Omega(R/(\log R)^2)$ distinct prime orders.

## What transfers

The two simultaneous statements of [L7](https://github.com/isogeny-labs/crypto/blob/081330d80600fe92021db9722835f6e230e4fcda/research/quartic_prime_blocks_20261211/README.md) exclude at most $2R^{11/12}$ prime orders in the block. At most $O(R^{11/12}P)=O(R^{5/4})$ constructed pairs have any of those orders. Dividing by the family count proves the claimed vanishing mass. It holds also under uniform sampling of the distinct orders of this family, by the distinct-order lower bound. These are two different laws. Neither is the distribution of a random smooth quartic.

Let $T_R$ count distinct constructed field and isogeny class pairs containing at least one **original-field plane-quartic Jacobian with characteristic polynomial $F$**. The fraction of these pairs on excluded orders is bounded by $O(R^{5/4}/T_R)$. Thus $T_R/R^{5/4}\to\infty$ suffices for transfer under uniform sampling of realized pairs. Equivalently it is sufficient for the realized fraction of the constructed family to dominate $R^{-1/12}(\log R)^2$ by a factor tending to infinity. For weighted samples one can instead require maximum mass per constructed pair $o(R^{-5/4})$, or use the order-mass criterion in [L7's transfer note](https://github.com/isogeny-labs/crypto/blob/081330d80600fe92021db9722835f6e230e4fcda/research/quartic_prime_blocks_20261211/TRANSFER.md). No such prevalence of ground-field realizations is assumed here.

For any realized good-order pair the model also needs a rational origin, automatic on a smooth genus-three curve for large $p$ by Weil, and all the L7 first-link, representation, input-law, history, pre-start and cold-work hypotheses. Under those hypotheses the L7 lower bounds are $\Omega(r^{5/18})$ at menu size $O(r^{2/5})$ and $\Omega(r^{101/400})$ at menu size $O(r^{1/2})$. The uniform fallback from [L6](https://github.com/isogeny-labs/crypto/blob/5e4524c87d986f33f5c11f4f508559073b25984a/research/quartic_spectral_tail_20261211/README.md) remains valid for realized classes on excluded orders. The count alone does not apply these bounds to a twisted Jacobian of a different order.

## External inputs

* M. N. Huxley, *On the difference between consecutive primes*, Inventiones Mathematicae **15** (1972), 164–170. The short-interval PNT above is used only at the fixed exponent $3/4$.
* J. Tate, *Classes d'isogénie des variétés abéliennes sur un corps fini (d'après T. Honda)*, Séminaire Bourbaki, Exp. 352. We use the Weil-number classification and local invariant formula in the ordinary nonreal case.
* The polarization, Torelli and descent inputs and the finite verification status are specified in [DESCENT.md](DESCENT.md) and [CHECKS.md](CHECKS.md).
