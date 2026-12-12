# Rebalancing the averaged dimensions

Use the [#7981 ordered-pair setup](https://github.com/isogeny-labs/crypto/blob/df203d4f4d6e0b00dc7105d3201dcd1ca2880f8c/research/quartic_mixing_20261212/AVERAGE.md), $\delta=1/C$ from [GEOMETRY.md](GEOMETRY.md), and
$$
 v=10309/5000=2.0618,\quad s=1237/5000=0.2474,\quad \eta=2v-4=0.1236.
$$
For angular dimension $D_0$ and one plus angular partition size $N\le Y$, the proposed average bounds at normalized compact weights seven and eight are
$$
 O(D_0 N^3 Y^{10-v\delta}),\qquad
 O(D_0 N^3 Y^{6-0.163}\log Y).
$$
Here $Y$ is the sieve scale. These estimates allow all deletions of occurrences. [pcc:unverified]

Let $m,n$ be independent uniform squarefree fifteen-prime members of $[Y/2,Y]$ with band $[Y^{0.064},Y^{0.0685}]$. By [the divisor estimates](https://github.com/isogeny-labs/crypto/blob/30614b62f84006168ec268248b59fb2528650dcb/research/quartic_stress_20261212/RETURNS.md), a divisor $d$ has frequency $O(1/d)$ if proper, $O(l/d)$ always with $l=\log Y$. For $h=(m,n)$ we have $\mathbf E h\ll l$ and $\mathbf E h^\delta\ll1$. Take $U=1$ for $h=1$, otherwise use dyadic $U\le h<2U$. Do not renormalize probabilities on these ranges.

Use $T=vl-\log U$ at seven. By [the common truncation and evaluation argument](https://github.com/isogeny-labs/crypto/blob/2d9abb2c1ed1486553eeac17e6487b3fc78fdecf/research/quartic_average_20261212/AVERAGE.md) and [our distance](GEOMETRY.md), extract $D_0 N^3Y^{-v\delta}$. The remaining task is to bound by $O(Y^{10})$ the sum over ranges of the average integrated fixed counts of returns at $F\le2T$, weighted by $U^\delta$. Identity fits by the fractional moment. For the other terms $\ll_*$ allows fixed log powers as all inequalities below have strict power margins.

## Unipotents

Per occurrence of $q$ the number of fixed six-space lines is $O(q^{5-\min(2,r_q)})$ for $r_q=\operatorname{rank}_q(\gamma-I)$ on the four-space. This follows from eigenspace dimensions with two stationary coordinates and also bounds a deletion. Write $a,b$ for products of rank-zero primes in the respective members, $c=[a,b]$ their least common multiple, and $d_m,d_n$ for products of primes of rank at most one.

At rational rank one the charge is $\ll Y^8 ab$. For each pair sum the bounded divisor choices, using $ab\le c^2$ and [the line integral](PACKING.md) with $E=e^{2T/5}$. The result is $\ll_*Y^8 U^\delta e^{4T/5}$, sufficient by $4v/5<2$ and $\delta<4/5$.

At rational rank at least two use $Y^6 d_m d_n ab$. On the common charts all matrices have polynomial height, so a nonzero minor of order two bounds the number of exceptional band primes uniformly. At each matrix prescribe the subsets occurring in each member. The product divisibility probabilities cancel $d_m d_n$ up to two logs. The bounded number of subset choices is used before interchanging the positive level sum and integral. Keeping $\gamma\equiv I\bmod c$ and $ab\le c^2$, the [plane and regular estimates](https://github.com/isogeny-labs/crypto/blob/2d9abb2c1ed1486553eeac17e6487b3fc78fdecf/research/quartic_average_20261212/PACKING.md) at the Riemannian parameter $T/2.1$ give
$$
 \ll_* Y^6 U^\delta e^{(2+1/\sqrt2)T/2.1}\sum_{c\le Y^2}c^{-1}.
$$
Here $(2+1/\sqrt2)v/2.1<4$ and the net exponent on $U$ is negative.

## Nonunipotents of rational rank at least three

There is a single estimate for all levels in this range. Separate $-I$ at cost $O(Y^6 U^\delta)$ per range. For each other matrix the band primes where $r_q\le2$ or $\gamma=-I\bmod q$ belong to a bounded set by a nonzero third minor and an entry of $\gamma+I$. Denote their product within $m$ by $z_m$. Outside them every eigenspace on the six-space has dimension at most three, since a four-dimensional eigenspace away from eigenvalue one would force a scalar symplectic action. The fixed count on $m$ is therefore
$$
 \ll Y^2 z_m d_m a.
$$
This charges one extra power at each exceptional occurrence, one more at rank at most one, and a third at identity. Prescribing all exceptional subsets costs $\ll l/z_m$ even if they exhaust the member.

Set $A=\gamma-I$. We have $d_m a\mid\operatorname{tr}A$ and $(d_m a)^2\mid\det A$. At identity use level-square trace and level-four determinant divisibility. At rank one the reciprocal characteristic polynomial has at least three roots one counting multiplicity and hence all four. The determinant is divisible by at least $q^3$ by the rank condition. Since at least one invariant is nonzero, the [entry and area estimates](PACKING.md) imply
$$
 d_m a \ll \max(e^{2T/5}, e^{50T/151})=e^{2T/5}.
$$
The same holds for $d_n b$. At each fixed matrix and $U$ drop the gcd indicator after fixing the displacement range and use independence. Now the two members together cost $\ll_*Y^4 e^{4T/5}$. The all-return bound at level one gives $\ll_*Y^4 U^\delta e^{(2+4/5)T}$, sufficient since $4+2.8v<10$. In particular this argument also covers $c=1$ without needing a good prime in either member.

## Nonunipotents of rational rank two

Use the same $Y^6 d_m d_n ab$ estimate and frequency cancellation as for higher unipotents. Relative to $Y^{10+\eta}=Y^6 e^{2vl}$ we need a saving greater than $\eta$. At $c=1$ use [the vector cover](GEOMETRY.md) at an auxiliary prime $Q$ between $Y^{1/10}$ and $2Y^{1/10}$. The remaining factors are
$$
 \ll_* Y^{-1/5} U^{\delta-2}+Y^{-0.3v+1/5}U^{\delta-1.7}.
$$
At $c>1$ keep $ab=c(a,b)\le2cU$. Use [mixing](GEOMETRY.md) through $Y^s$ and [packing](PACKING.md) beyond it. The following factors remain after the same division.

| Contribution | Level factor | Saving | Power of $U$ |
|---|---|---:|---|
| Principal main term | $\sum_{c\ge Y^{0.064}}c^{-9}$ | $0.512$ | $\delta-1$ |
| Principal error | $Y^{-0.3v}\sum_{c\le Y^s}c$ | $0.12374$ | $\delta-0.7$ |
| Principal tail | $\sum_{c>Y^s}c^{-3/2}$ | $0.12370$ | $\delta-1$ |

The savings exceed $\eta$ and the $U$ powers are negative. Every nonidentity term thus absorbs all fixed logs. The two strict split tests $\eta<s/2$ and $\eta<0.3v-2s$ require $v<200/97$. Both hold also at $v=2.06,s=0.246$. This restriction concerns these estimates only.

## Weight eight and the remaining terms

Take $T=0.163Cl$. The [quotient-label calculation](https://github.com/isogeny-labs/crypto/blob/2d9abb2c1ed1486553eeac17e6487b3fc78fdecf/research/quartic_average_20261212/AVERAGE.md) separates both global scalar signs at cost $O(Y^6 l)$ before decay. For other matrices let $t(w)$ be the product of primes dividing $w$ where the reduction is either scalar sign. The fixed charge is $\ll (mn)^2h^2 t(mn)$. Prescribe the bounded scalar subsets of the two quotients by $h$ and pay whole-member frequencies. This gives $\ll Y^4 l^2\sum_{h\le Y} t(h)\ll Y^5 l^2$ by divisor expansion. It fits after integration because $0.326C<1$. The [nonharmonic contributions](https://github.com/isogeny-labs/crypto/blob/30614b62f84006168ec268248b59fb2528650dcb/research/quartic_stress_20261212/RETURNS.md) of $O(D_0Y^8l)$ and $O(D_0Y^{11/2}l)$ fit as well. At lower weights retain $O(D_0Y^{10})$. ∎
