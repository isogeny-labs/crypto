# Two ordinary degrees at normalized weight eight

On $X=M_{0,8}$ take the permutation system $V$ on ordered tuples of lines in six-dimensional hyperelliptic torsion. For at most thirty distinct primes $5<q\le p^{1/22}$ let $e_q=1,2$. Put
$$
 S=\prod_{e_q=1} q,\quad P=\prod_{e_q=2} q,\quad M=SP,\quad B=S^3P^7 .
$$
All empty products are one. We prove
$$
 \dim H^1(X,V)+\dim\operatorname{Gr}_2^W H^2(X,V)
 \ll B M^{-1/10}.
 \tag{1}
$$
The superscript denotes Frobenius weights. Only finite permutation systems are used. [pcc:unverified]

## First cohomology and the proper model

Use [the squared-twist detection of #7950](https://github.com/isogeny-labs/crypto/blob/711dd63d1876ed7369e5df58c75fd753626cd335/research/quartic_inertia_20261212/WEIGHTS.md). On the ordered seven-strand disk a first cohomology class is detected by its cocycle values on the squared twists enclosing subsets of size three, five or seven. Each such value is invariant by the centralizer. Take a three-mark subdisk and a disjoint pair subdisk, each nested inside or disjoint from the enclosing twist. For size three use a pair outside, for five and seven one can use both inside. Their pure motions supply the plane group $\mathrm{Sp}_2$ and a transvection on its orthogonal four-space. Their actions are independent over all primes by powers and the Chinese remainder theorem.

The simultaneous orbit costs on singles and pairs are $O(q^2)$ and $O(q^6)$. Indeed on projected projective lines in the four-space a transvection has $O(q^2)$ orbits, and on ordered pairs $O(q^5)$ by its order $q$ and $n_3$ fixed lines. Normalize nonzero projections. The elliptic vectors above have $O(1)$ orbits for one vector and $O(q)$ for two by rank, ratio and determinant. Pure plane lines alongside a vector give boundedly many types. This proves a bound $O(B/M)$ on degree one.

Put $Y=\overline M_{0,8}$ and $L=j_*V$ for $j:X\to Y$ in ordinary degree zero. By [#7950](https://github.com/isogeny-labs/crypto/blob/711dd63d1876ed7369e5df58c75fd753626cd335/research/quartic_inertia_20261212/WEIGHTS.md) the desired weight-two part in degree two is covered by $H^2(Y,L)$. On each closed intersection the restriction of $L$ is the ordinary extension of the old meridian invariants, and its proper cohomology is pure of the cohomological degree. These facts use tame root charts and finite normalization, with rational smoothness of the local finite quotients. The same comparison allows all proper dimensions to be computed over $\mathbf C$. Increasing the number of primes to thirty leaves the tame-order check unchanged. The dimension estimates below do not identify complex dimensions with finite-field weights.

## A quotient of the label set

For one odd split $3+5$ the elliptic and genus-two homologies are orthogonal. Write $A$ for the elliptic plane and $W$ for the four-space. Let $\Lambda_q$ be the orbits of $\mathrm{Sp}(A)$ on $\mathbf P(A\oplus W)^{e_q}$. Set $\Lambda=\prod\Lambda_q$. The four-block action descends to this set. With $f=(q^4-1)/(q-1)$,
$$
 |\Lambda_q|=\begin{cases}2f+1&e_q=1,\\(2q+1)f^2+6f+2&e_q=2.\end{cases}
$$
A nonzero projected line fixes a normalization, leaving a zero or nonzero plane vector. For two such projections the plane-vector types are both zero, exactly one nonzero, nonzero proportional with prescribed ratio, or independent with prescribed determinant. One pure plane line and one projected label give three possibilities in either order. Two pure lines have two types. Thus $|\Lambda|\asymp B$.

A nonscalar on $W$ fixes $O(q^2)$ projected lines since its rational eigenspaces have dimension at most three. A fixed orbit in $\Lambda_q$ requires all its nonzero projections fixed. Using the enumeration gives fixed fraction $O(1/q)$ for both multiplicities. A scalar on the symplectic four-space can be $+I$ or $-I$ and fixes all these orbits. A fourth power transvection consequently has $O(|\Lambda_q|/q)$ cycles. This last assertion also follows from its order $q$.

## A Siegel bound for the quotient

For $\Gamma=\mathrm{Sp}_4(\mathbf Z)$ we need
$$
 \dim H^2(\Gamma(4),\mathbf C[\Lambda])\ll B M^{-1/10}.
 \tag{2}
$$
Apply [the boundary argument](https://github.com/isogeny-labs/crypto/blob/12518584035422c982cd13371a59e8ba2e3a9382/research/quartic_siegel_20261212/REDUCTION.md) and [harmonic estimates](https://github.com/isogeny-labs/crypto/blob/12518584035422c982cd13371a59e8ba2e3a9382/research/quartic_siegel_20261212/HODGE.md) of #7957. Each radical lattice contains a fourth power transvection, giving total boundary cost $O(B/M)$ by the cycle count, the nilmanifold Betti bound and fixed Levi bases. The interior image is bounded by the harmonic dimension. The full period is still $4M$ and all the fixed-rank analytic estimates on the sum of sheets are unchanged. Only the average displacement count needs adjustment.

Use a ball of radius $R=(\sqrt2/10)\log M$ for large $M$. In the [return calculation](https://github.com/isogeny-labs/crypto/blob/12518584035422c982cd13371a59e8ba2e3a9382/research/quartic_siegel_20261212/RETURNS.md), enlarge the counting group to $\Gamma$ on the truncated quotient, treating $\pm I$ separately at bounded cost. For any other matrix $\gamma$ put $m=\prod_{q\mid M,\ \gamma\equiv\pm I\bmod q}q$, allowing different signs at different primes. The fixed fraction is $O(m/M)$. We distinguish three cases for displacement at most $2R$.

* If $\operatorname{tr}(\gamma)\ne\pm4$, then $m$ divides $\operatorname{tr}(\gamma)^2-16$ and $m\ll e^{2R}$.
* If $\operatorname{tr}(\gamma)=4\epsilon$ for $\epsilon=\pm1$, only the scalar sign $\epsilon$ can occur at the indicated odd primes. When $\det(\gamma-\epsilon I)\ne0$ this determinant is divisible by $m^4$ and of size $O(e^{\sqrt2 R})$ by the exterior-power bounds.
* Otherwise $\epsilon\gamma$ is a nonidentity unipotent by the reciprocal quartic. The [unfolded integral](https://github.com/isogeny-labs/crypto/blob/12518584035422c982cd13371a59e8ba2e3a9382/research/quartic_siegel_20261212/UNIPOTENT.md) for congruence $m$ cancels the factor $m$, for either sign. Sum over the bounded divisor set.

The resulting dimension divided by $B$ is at most a constant times
$$
 e^{-R/\sqrt2}\left(1+(1+\log M)^4 M^{-1}
 [e^{(2\sqrt5+2)R}+e^{(2+1/\sqrt2)R}]\right).
$$
Both exponents inside give strict savings since $\sqrt2(2\sqrt5+2)<10$. This proves (2), without assuming that a nonidentity matrix on the four-space acts nontrivially on the quotient.

## Odd divisors

Let $Z$ be the union of the full closed odd divisors. As in [#7957](https://github.com/isogeny-labs/crypto/blob/12518584035422c982cd13371a59e8ba2e3a9382/research/quartic_siegel_20261212/REDUCTION.md) it suffices for weight two on $Z$ to sum degree two on individual divisors. The closed-union kernel is an image of degree one on proper overlaps, of weights at most one. Each individual divisor is $\mathbf P^1\times\overline M_{0,6}$. The seam and common deck sign leave both block signs trivial. Split the invariant system into external products under the independent finite motions. Their ordinary extensions remain external by simultaneous invariant stalks.

* In bidegree $(2,0)$ both blocks contribute invariants, using proper top degree on the first by duality. The simultaneous plane and complementary transvection bound applies.
* For $(1,1)$ the degree one on the second proper factor injects into degree one on $M_{0,6}$ by ordinary direct image. Apply the genus-two Torelli identification and Gysin of [#7957](https://github.com/isogeny-labs/crypto/blob/12518584035422c982cd13371a59e8ba2e3a9382/research/quartic_siegel_20261212/REDUCTION.md). The full Siegel orbifold has zero degree one with these finite coefficients by restriction to the finite kernel and property T. What remains injects into degree zero on the decomposable divisors. After transfer the two elliptic motions supply a plane and a disjoint transvection. Charge the first factor by rank and sum. The cost is again $O(B/M)$.
* In $(0,2)$ take elliptic invariants **first**. The finite pure motions give the product of the full plane groups independently by squared adjacent twists. Hence the remaining system is precisely the module on $\Lambda$, since the common sign acts trivially and taking plane invariants also kills the seam. In restricting from $\overline M_{0,6}$ to its open, the support kernel is bounded by surface components in the finite normalization. At an even divisor use the transvection cycles on $\Lambda$. At a $3+3$ split use such cycles from an elliptic motion along that divisor. Both cost $O(B/M)$. By Gysin, opening the indecomposable locus in the level-two Siegel orbifold adds at most degree one on the decomposable divisors. By transfer to the product of level-four elliptic groups, Künneth forces degree zero in a block, again giving the transvection cycle bound. The remaining term is covered by (2) by restriction and transfer.

Here the common genus-two sign in the Torelli comparison acts trivially on the retained coefficients. The independent signs at products are allowed in the level-two orbifold, and passage to torsion-free level four only enlarges the bound. The product components have no further intersections in the open Siegel space, by uniqueness of the polarized splitting.

## Two bounds on one kernel

Let $K_0$ be the kernel of restriction from $H^2(Y,L)$ to $H^2(Z,L)$. By [FACES.md](FACES.md),
$$
 \dim K_0\ll S^2 P^7=B/S .
$$
Now enlarge $Z$ by all closed strata with two specified disjoint terminal pairs. Its complement consists of whole affine strata of dimension at least three. Indeed any all-even tree with three or more edges contains such pairs. Thus restriction to the enlarged closed union is injective in degree two by compact support localization. The map onward to individual proper pieces has kernel of weights at most one, hence is injective on the pure weight-two image. In particular $K_0$ injects into the direct sum on the pair parents. By [PARENT.md](PARENT.md),
$$
 \dim K_0\ll S^3 P^6=B/P .
$$
Taking the smaller bound gives $O(B/\sqrt M)$, since $SP=M$. Adding the odd contribution proves (1). This argument applies to arbitrary mixtures of the two multiplicities, including either product equal to one. ∎
