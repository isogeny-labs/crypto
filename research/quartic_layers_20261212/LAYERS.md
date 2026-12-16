# Close pairs beyond the zero determinant layer

Use [the stated range](README.md), $G=gL$ and $\mathcal E=\exp(O(H/G))$. Fixed powers of $H$ and fixed products of these losses are again $\mathcal E$. For $15\le g\le40$ this also absorbs divisor counts of nonzero integers of polynomial height in $p$. Indeed for primes up to $\sqrt H$ the log cost is $O(\sqrt H\log H)$ by counting all integers and bounding exponents by $O(H)$. Larger prime factors counted with multiplicity number $O(H/L)$ and each occurrence costs at most two. [pcc:unverified]

Use the integral translation and shear $(A,B',C')\mapsto(A,B'+aA,C'+b'A)$ of [#8007](https://github.com/isogeny-labs/crypto/blob/cd65937373ca854e17b34294647069f8dbbf64ff/research/quartic_slots_20261212/BOX.md) with widths $L_1\ge1$, $L_2,L_3\ge Q$. Suppose
$$
 Q^2\left(\frac1{L_1L_3}+\frac{|a|}{L_2L_3}+\frac{|b'|}{L_3^2}+\frac1{L_2^2}\right)\le1,
 \qquad p^{.15}\le Q\le R\le\min(p,L_1L_2).
$$
Here $R$ denotes the new sampling scale. We bound separable misses inside a translated box of these widths in the Weil region by
$$
 \mathcal E L_1 L_2 L_3\left(\frac{(R/Q)^2}{Q}+R^{-1+u}\right).
$$
Taking $R=Q^{3/(3-u)}$ balances the two terms at $Q^{-1+\delta}$ for $\delta=2u/(3-u)$.

## Reduction to pairs

Use [conditional sampling](https://github.com/isogeny-labs/crypto/blob/cd65937373ca854e17b34294647069f8dbbf64ff/research/quartic_slots_20261212/SLOTS.md) at $Y=R$ with distribution $\nu_q$ on squarefree $q\in[R/2,R]$. The same proof applies down to $g=15$ as detailed in [COUNT.md](COUNT.md). For a cubic $h$ at each selected prime $\ell$ sum the indicators of $h(t+p/t)=0$ over nonzero $t$ with $t^2\ne p$, subtracting $1/\ell$ per indicator. The average over moduli of these products is bounded away from zero in absolute value on a separable miss. Off discriminant primes each local factor is $-1+O(1/\ell)$. The selected discriminant primes, say $j$ of them, contribute at most $7^j$, and $\mathbf E(7^j-1)=o(1)$ uniformly by the conditional estimate.

By the [tilted Fourier expansion](https://github.com/isogeny-labs/crypto/blob/9139e930614c5f2c6f11aadd15a3863b3ac7e99d/research/quartic_tilt_20261212/BOX.md) coefficients are bounded by $\nu_q 2^k/q$ for $k$ factors. Frequencies $(x,y,z)/q$ satisfy
$$
 (x+ay+b'z)z=y^2\bmod q,\qquad (z,q)=1.
$$
Translations only change phases. Denote by $N(q,r)$ the number of ordered frequency pairs at the two moduli within $1/L_i$ coordinatewise modulo one. The translated squared-sinc majorant gives a bound
$$
 \mathcal E L_1L_2L_3 R^{-2}\sum_{q,r}\nu_q\nu_r N(q,r).
$$
We will show
$$
 N(q,r)\le \mathcal E\left((R/Q)^2 R^2/Q+\mathbf1_{q=r}R^2\right).
$$
This suffices since $\sum_q\nu_q^2\le\mathcal E R^{-1+u}$.

## Centered numerators and local lifts

Write $d=(q,r)$, $m=qr/d$, $D=qr/d^2$. The centered difference is $(U,V,W)/m$ with $|U|\le m/L_1$ and similarly for $V,W$. Put $U'=U+aV+b'W$. At a prime occurring on just one side the numerator is a unit multiple of that frequency numerator, possibly negated. Thus
$$
 U'W-V^2=nD,\qquad |n|\le m^2/(Q^2D)=qr/Q^2\le(R/Q)^2 .
$$
Here $D$ is squarefree and coprime to $d$. At those solitary primes the difference determines the local numerator uniquely if it exists.

At a common prime $\ell$ the coefficients $r/d,q/d$ are units. Scaling by them and undoing the shear converts the count to differences on $xz=y^2$ with $z\ne0$. Parametrize the first point by $(s^2 z,sz,z)$ and subtract the prescribed difference $(U',V,W)$. The second point lies on the cone exactly when
$$
 z(U'-2sV+s^2W)=U'W-V^2,\qquad z\ne W.
$$
For nonzero right side each slope gives at most one $z$. For zero right side and nonzero difference the polynomial is a nonzero constant or has a double root, since $\ell$ is odd. This gives at most $\ell$ lifts in either case. At zero difference there are $\ell(\ell-1)$. Consequently the number of lifts by CRT is at most
$$
 d\,(d,U',V,W)\le d\sum_{\substack{f\mid d\\ f\mid U',V,W}} f.
$$
In particular $f$ also divides $U$ and $f^2\mid n$ since $(f,D)=1$. This calculation permits arbitrary common zero components.

## Counting the layers

Put $M=m/Q$. Then $M\ge R/(2Q)$ and $dM=qr/Q$. First take $W\ne0$ and fix $f$ from the lift bound.

**Zero layer.** Divide $U',V,W$ by $f$. The extreme absolute values have bounds
$$
 X=(m/f)(1/L_1+|a|/L_2+|b'|/L_3),\qquad Z=m/(f L_3).
$$
Both $Z,\sqrt{XZ}\le M/f$. If $U'=0$ then $V=0$ and there are at most $2Z$ choices. Otherwise the extreme entries have common squarefree part $s$. Summing $4\sqrt{XZ}/s$ up to $Z$ costs $\mathcal E M/f$. Multiplication by $df$ and summation over $f\mid d$ costs $\mathcal E R^2/Q$.

**Nonzero layer.** For each such integer $n$, $f\le\sqrt{|n|}\le R/Q\le2M$. Thus the number of possible $V/f$ including zero is $O(M/f)$. For each one the equation is
$$
 (U'/f)(W/f)=(V/f)^2+(n/f^2)D .
$$
If the right side is nonzero its absolute value is at most $2M^2/f^2$ and the signed divisor bound costs $\mathcal E$. If zero, there are at most two such middle entries for this $n,f$, and $U'=0$ since $W\ne0$. There are at most $2M/f$ choices for $W/f$. This covers the case $D\mid V$ forced by $D\mid V^2$ without dividing by a zero product. In each case $U$ is recovered uniquely. After the lift factor and the divisor sum the cost per layer is $\mathcal E R^2/Q$. Both signs of $n$ together cost $\mathcal E(R/Q)^2 R^2/Q$.

**Horizontal differences.** If $W=0$, the reduced last fractions force $q=r=m=d$. If also $V=0$, the cone determines the first coordinate, giving identical frequencies and at most $q^2$ pairs. For $V\ne0$ there are at most $2q/(fL_2)$ middle choices and $1+2q/(fL_1)$ first choices since $f\mid U$. Including $qf$ lifts and summing over divisors costs
$$
 \mathcal E(q^2/L_2+q^3/(L_1L_2))\le \mathcal E R^2.
$$
This is where the extra width condition enters. Equal denominators with $W\ne0$ were already included in the layer calculation. This proves the claimed weighted bound. ∎
