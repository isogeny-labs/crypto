# A one-eighth saving from the genus-three boundary maps

[Boundary differential](FACES.md) · [Angular strips](ANGLES.md) · [Checks and audit](CHECKS.md)

**Theorem for mathematical review.** On each unchanged list of all odd primes through $p^{1/100}$ or $p^{1/22}$ the number of ordinary absolutely simple genus-three Frobenius sign orbits over $\mathbf F_p$ left uncertified by [the test of #7944](https://github.com/isogeny-labs/crypto/blob/20d2f3625cb383554fe9a5b13502ea9c5e78c077/research/quartic_lefschetz_20261212/README.md) is
$$
 \boxed{O\!\left(p^{2-1/8}\log p\,(\log\log p)^3\right)}.
$$
A passing orbit has a smooth plane-quartic Jacobian over the ground field with geometric endomorphism ring $\mathbf Z[\pi,p/\pi]$ for some sign. This includes trace zero, arbitrary parities and all conductors. Restricting to $F(1),F(-1)$ both prime gives the same **absolute** bound. We make no prescribed-sign or relative paired-prime assertion. [pcc:unverified]

The previous power saving was $1/9$. Two changes give $1/8$. First, a map between adjacent strata saves a second prime factor in low cohomology. Second, separating narrow strips around single walls reduces the cost of the angular estimate from $\tau^{-6}$ to $\tau^{-17/4}$. Without the second change we still obtain $1/9+1/3600$ by a split below.

## Certificate and notation

Write
$$
 F(X)=X^6+aX^5+bX^4+cX^3+pbX^2+p^2aX+p^3=X^3h(X+p/X).
$$
Select $a>0$ or $a=0,c>0$ in the sign orbit, using $p\nmid c$. Write $\pi$ for a root and $R=\mathbf Z[\pi,p/\pi]$. For roots $\sqrt p\,x_i$ of $h$ put
$$
 W=\prod_{i<j}|x_i-x_j|\prod_i\sqrt{4-x_i^2},\qquad H=\log p.
$$
Let $L$ count ground-field principally polarized Deligne classes on invertible fractional $R$-ideals and $N$ those geometrically nonhyperelliptic.

* Pass if fewer than $L/2$ ground-field hyperelliptic curve classes across all orders have polynomial $F$. Then $N>L/2$.
* A hit is a simple nonzero root $t$ of $F$ modulo a listed prime $\ell$, with $t^2\ne p$ modulo $\ell$. At the least hit prime and least such root set $P=(\ell,\pi-t)$ and multiply the lattice by $P/\bar P$ preserving the trace parameter. Pass if fewer than $L/2$ hyperelliptic vertices have hyperelliptic image under this permutation. Their count is at least $L-2N$, so passage gives $N>L/4$.

We use [the inherited order, incidence and descent results](https://github.com/isogeny-labs/crypto/blob/20d2f3625cb383554fe9a5b13502ea9c5e78c077/research/quartic_lefschetz_20261212/REVIEW.md). Invertibility gives multiplier ring $R$, and absolute simplicity and ordinarity keep the field fixed under all Frobenius powers. Arithmetic Torelli gives descent up to sign with the twist absorbed for hyperelliptic curves. A nonhyperelliptic vertex gives a smooth canonical quartic for one sign, and both signs generate the same order. Failure leaves existence undecided.

## Trace with two prime factors saved per distinct modulus prime

Let $X_q$ count stable projective lines of Frobenius on six-dimensional $q$-torsion and $Z=\prod X_q^{e_q}$ for $e_q=1,2$, over at most 26 distinct primes $5<q\le p^{1/22}$. Include the empty product. For an even central angular character $\chi_\lambda$ of dimension $D$ on normalized Frobenius and on each permutation twist $X_\sigma$ of $M_{0,8}$,
$$
 \sum_{x\in X_\sigma(\mathbf F_p)}\chi_\lambda(g_x) Z(x)
 =\mathbf1_{\lambda=0}p^5\nu(Z)
 +O\left(D\left[p^4\prod_q q^{5e_q-2}
                   +p^{7/2}\prod_q q^{5e_q}\right]\right).
 \tag{1}
$$
Here $\nu$ averages over independent multiplier-$p$ cosets. Apply [the trace proof](https://github.com/isogeny-labs/crypto/blob/20d2f3625cb383554fe9a5b13502ea9c5e78c077/research/quartic_lefschetz_20261212/INERTIA.md) with [the new bound](FACES.md) for ordinary degrees one and two of the dual. Before normalization compact degree nine has weight $8+|\lambda|$ by the odd-cluster argument, degree eight has at most that weight, and lower degrees at most $7+|\lambda|$. In the last range use the full rank. The change from 24 to 26 primes affects only an absolute constant. See [the audit](CHECKS.md) for comparison and twists.

## Sieve

For $p^{-71/500}\le\tau\le1$ set $Y=p^{1/8}\tau^{25/32}$. Its exponent in $p$ is at least $9/640$. Take all squarefree $N\in[Y/2,Y]$ with thirteen prime factors in $[Y^{0.074},Y^{0.0795}]$. All eventually exceed five, and $0.0795/8<1/100$, so both lists work. With $M$ the count, $M\asymp Y/H$. Indeed choose twelve distinct primes in the inner exponent band $1/13\pm1/6000$. The completing prime has exponent within $12/6000+O(1/\log Y)$ of $1/13$, inside the full band. The prime theorem and partial summation give a reciprocal sum bounded below in the inner band, negligible repeated-prime weight, and $\gg Y/(uH)$ choices at inner product $u$. Multiplicity is at most $13!$. Leaving a prime for last and summing reciprocal weights over the full band bounds the number of multiples of any proper divisor $d$ of a member by $O(Y/(dH))$, including $d=1$.

For distinct pairs all common divisors are proper. The reciprocal sum of possible proper divisors is bounded by the first thirteen powers starting at zero of the full band reciprocal sum. As in [#7944](https://github.com/isogeny-labs/crypto/blob/20d2f3625cb383554fe9a5b13502ea9c5e78c077/research/quartic_lefschetz_20261212/SIEVE.md),
$$
 \sum_{N\ne N'}(N,N')\ll M^2 .
$$
Thus the sum of squared gcds over distinct pairs is $O(YM^2)$ by $(N,N')\le Y$. The diagonal adds $\asymp MY^2\asymp M^2YH$. This diagonal sets the larger price.

Identify products with prime sets. Extend $X_q$ and $s_q=1-X_q$ multiplicatively. Use
$$
 L_I=\sum_{N\supseteq I}s_{N\setminus I},\qquad
 P_0=M^{-2}\sum_I X_I^2 L_I^2
$$
over subsets including the empty set. Expanding gives $\sum_I X_I L_I=M$. On a miss with separable integral sextic, each band prime with $X_q>0$ divides the discriminant. A self-paired eigenvalue has even multiplicity and any other simple rational eigenvalue gives a hit. The nonzero discriminant is $O(p^{15})$ and the band has a fixed positive lower exponent. Thus only boundedly many restored terms can be nonzero, giving $P_0\gg1$ by Cauchy. The coset moments of $X_q$ are one and three by the symplectic orbits on lines and ordered pairs, each preserved by similitudes. Unequal products leave a centered singleton outside $I$, and each equal-product prime contributes either three or two. Hence $\nu(P_0)=5^{13}/M$.

In the expansion each ordered pair has bounded absolute coefficient sum, including its shared subsets. The first local cost in (1) multiplies to at most
$$
 \prod_{q\mid NN'} q^{5v_q(NN')-2}=(NN')^3(N,N')^2,
$$
also when some occurrences are dropped. The second is bounded by $(NN')^5$. After averaging these give $O(Y^7H)$ and $O(Y^{10})$.

Multiply by [the angular majorant](ANGLES.md), using the constant one for the unrestricted version at $\tau=1$. Sum (1) over the label twists, allowing both constant square classes and taking the exact mean before absolute errors. The number of ground-field genus-three hyperelliptic curve classes with separable sextic, no hit and $W\le\tau$ is therefore
$$
 \ll p^5\tau^2H/Y+p^4\tau^{-17/4}Y^7H+p^{7/2}\tau^{-17/4}Y^{10}
 \ll p^{5-1/8}H\tau^{39/32}.
 \tag{2}
$$
The first two terms have exactly those powers. The third has powers $19/4$ and $114/32$. For unrestricted curves the savings at $Y=p^b$ are $\min(b,1-7b,3/2-10b)$ up to logs. Their maximum is $1/8$. Improving the off-diagonal alone cannot move this balance with the present diagonal estimate.

## From curves to classes

Set $\alpha=71/500$, $\beta=43/50$, $\eta=1/10000$, $T=p^{-\alpha}$ and let $\theta$ be either list exponent. With the inherited effective mass comparison discard $O(p^{3/2}+p^{1/10})$ polynomials, using $L\gg p^3 W/(\log H)^3$ elsewhere.

1. For $W\le p^{-\beta}$ count all strict triples by [#7944's volume and trace grid](https://github.com/isogeny-labs/crypto/blob/20d2f3625cb383554fe9a5b13502ea9c5e78c077/research/quartic_lefschetz_20261212/BOUNDARY.md). The powers are $3-1.31\beta$, $5/2-1.108\beta$, $2-\beta/2$ and $3/2$, with largest $1.8734<1.875$.
2. Charge failed classes having a hit through $p^\eta$ in $p^{-\beta}<W\le T$, and any listed hit in $W>T$. The least hit belongs to the range used. Each failure consumes at least $L/2$ distinct incidence sources, disjoint across polynomials. The uniform $O(\ell^6p^4)$ estimate gives cost $O((\log H)^3(p^{1+7\eta+\beta}+p^{1+7\theta+\alpha}))$, with largest power $1.8607$.
3. Remaining classes at or below $T$ lack a short hit. The [two-center proof](https://github.com/isogeny-labs/crypto/blob/20d2f3625cb383554fe9a5b13502ea9c5e78c077/research/quartic_lefschetz_20261212/BOUNDARY.md) gives $O(p^2T^{8/9}H^5)$ with the following explicit range extension. Replace the box lower limit by $Q\ge p^{0.42}$. In the fixed $k$ prime construction each factor is still at least $p^{0.42/(2k)}$ and at most $p^{2/k}$ with $2/k<\eta$. The discriminant deletions remain bounded and $\log Q\asymp H$. The determinant and squarefree-part bounds there only require the dual-window inequalities and denominators at most $Q/10$. With floor $r=T^2$ the center mesh has $\sqrt p\,r=p^{0.216}$, both last-width tests have $pr^3=p^{0.148}$, and $Q\gg pT^4=p^{0.432}>p^{0.42}$ eventually after fixed constants. Thus the same two shears and four dyadic sums work. The saving $8\alpha/9$ exceeds $1/8$ by $11/9000$.
4. In $T<W\le1$ use $\tau/2<W\le\tau$, $\tau=2^{-j}$ for $j\ge0$, retaining only $W>T$ even on the last shell. Thus $\tau\ge T$. Each remaining failure supplies at least $L/2\gg p^3\tau/(\log H)^3$ hyperelliptic classes without a hit. They have separable sextic. Divide (2) by this mass. The remaining $\tau^{7/32}$ sums geometrically. For $W>1$ use (2) without the mass restriction and divide by the lower bound at one. This proves the asserted class bound. ∎

**Finite-coefficient fallback.** Retain the old $\alpha=63/500$ and the old boundary proof with saving $14/125$. Above $W=p^{-1/80}$ divide the new unrestricted bound by the mass at the split, for saving $1/8-1/80$. Below or at that split down to the old $T$, use [#7944's angular estimate](https://github.com/isogeny-labs/crypto/blob/20d2f3625cb383554fe9a5b13502ea9c5e78c077/research/quartic_lefschetz_20261212/SIEVE.md) with the first upper endpoint at the split and subsequent endpoints halved. After division the summable power is $\tau^{1/45}$. The weaker saving is $1/9+1/3600>1/9+1/5000$, also below $14/125$. All other powers above retain slack. This route needs only trivial angular coefficients in the new cohomology bound.
