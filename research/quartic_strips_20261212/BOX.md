# The short list down to the new mesh floor

We use the [tilted box proof](https://github.com/isogeny-labs/crypto/blob/9139e930614c5f2c6f11aadd15a3863b3ac7e99d/research/quartic_tilt_20261212/BOX.md) with $p^{1/3}\le Q\le p$ and cutoff $p^{1/1000}$. We give the uniformity and width checks for this extension of [#7972](https://github.com/isogeny-labs/crypto/blob/2d9abb2c1ed1486553eeac17e6487b3fc78fdecf/research/quartic_average_20261212/COUNT.md). [pcc:unverified]

After integral translation of the cubic, shear the coefficients $(A,B,C)$ to $(A,B+aA,C+bA)$. Retain $L_1\ge1$, $L_2,L_3\ge Q$ and
$$
 Q^2(1/(L_1L_3)+|a|/(L_2L_3)+|b|/L_3^2+1/L_2^2)\le1 .
$$
The count of separable misses in such a translated box inside the Weil region is $\ll L_1L_2L_3 Q^{-1}\log p$.

Indeed take $k=2001$ and complete $k-1$ distinct primes of exponents $1/k\pm1/(10k^2)$ in base $Q$ to a squarefree product in $[Q/20,Q/10]$. All factors eventually lie between $Q^{1/(2k)}$ and $Q^{2/k}$, thus above $p^{1/(6k)}$ and below the cutoff. The fixed band has reciprocal sum bounded above and below by positive constants. By the prime theorem the number $M$ of products is comparable to $Q/\log Q$, since repetitions are negligible and multiplicity bounded. Leaving a further prime free gives $O(M/d)$ members divisible by any proper divisor $d$. Summing reciprocal products over the band through length $k-1$ gives $O(1)$, so the off-diagonal sum of gcds is $O(M^2)$. The discriminant has boundedly many prime divisors in this band. They affect $o(M)$ products. The centered sums of the original proof are bounded by seven per prime and on the remaining products have common sign and magnitude bounded below for misses. Hence the absolute sum over products is $\gg M$.

The nonzero frequencies for a product $q$ have coefficients $\ll 2^k/q$ and numerators $(x,y,z)$ with $z$ invertible and $(x+ay+bz)z=y^2\bmod q$. For two products $q,r$ with gcd $d$ write the centered difference as $(U,V,W)/m$, $m=qr/d$. Reduction at the coprime moduli $q/d,r/d$ forces
$$
 (U+aV+bW)W-V^2=0\bmod qr/d^2 .
$$
In the Fourier windows $|U|\le m/L_1$ and likewise for $V,W$, the absolute value is at most $m^2/Q^2<qr/d^2$. The lifted integer $U'=U+aV+bW$ thus satisfies $U'W=V^2$ exactly. The shear terms in the window are essential.

Equal denominators force $V=W=0$ and then equality by the cone. Conversely $W=0$ forces equal denominators. The diagonal costs $O(MQ^2)$. Otherwise bound $|U'|,|W|$ respectively by
$$
 X=(Q^2/d)(1/L_1+|a|/L_2+|b|/L_3),\quad Z=Q^2/(dL_3).
$$
Both $\sqrt{XZ}$ and $Z$ are at most $Q/d$. The zero case $U'=0$ costs $O(Z)$. For nonzero entries their absolute values have the same squarefree part. Summing $4\sqrt{X/s}\sqrt{Z/s}$ for $s\le Z$ costs $O((Q/d)\log Q)$. Each middle and last numerator difference has at most $d$ lifts by the cyclic difference map, then the first residues are fixed. Thus the off-diagonal costs $O(QM^2\log Q)$. Together these give $O(Q^3/\log Q)$. Applying the translated squared-sinc majorant of the linked proof, multiplying by $O(L_1 L_2 L_3/Q^2)$ and dividing by $M^2$ proves the box bound.

## Widths for the two centers

Use [the dyadic root cover](https://github.com/isogeny-labs/crypto/blob/9139e930614c5f2c6f11aadd15a3863b3ac7e99d/research/quartic_tilt_20261212/COVER.md) at $T=p^{-0.1659}$ with $\rho=T^2$. The mesh has $\sqrt p\,\rho=p^{0.1682}$ and $p\rho^3=p^{0.0046}$. In the notation there, $g,s$ are the short gap and span, $L,R$ the endpoint gaps, all floored at $\rho$ and rounded up dyadically. Put $d=\min(L,g)$, $e=\min(R,s)$ and take $Q=c p\sqrt{dgse}$ for small fixed $c$. Thus $Q\gg p^{0.3364}$ eventually exceeds $p^{1/3}$. Use scaling factors $(\sqrt p,p,p^{3/2})$ on the widths below.

* For $R\ge g$ the widths are $(e,gs,dgs)$ without shear. The middle width works since $de\le gs$, and the last by $p\,dgs/e\gg p\rho^3$. The determinant test follows from $de\le gs$ and $e(dgs)=dgse$.
* For $R<g$ order $dgs,Rs^2$ as $D_1\le D_2$. Translate first to the smaller evaluation and use the integral divided difference $|a|\asymp s\sqrt p$, $b=0$. The widths are $(g,D_2/s,D_1)$ with the trace offset retained. The middle width follows from ordering, the last from $ps^2D_1/D_2\ge pD_1/g\gg p\rho^3$. The three determinant terms after removing $p^{-2}$ are bounded by constant multiples of $1/(gD_1),s^2/(D_1D_2),s^2/D_2^2$, all $O(s^2/(D_1D_2))$ since $D_2\le gs^2$. Here $D_1D_2=dg s^3e$.

Both trace widths exceed one. The mesh and rounding use only $p^{-1/2}=o(\rho)$. The cost per center in units $p^2\log p$ is $O(gs\sqrt{dgse})$ in both branches. With $A=\max(L,g), B=\max(R,s), C=\max(L,s)$ there are $O(\min(A,B)/g)$ centers. Dividing the resulting scale by $W_*=gs^2B\sqrt{LACR}$ gives $1/(\max(A,B)\sqrt{BC})$. Both $\max(A,B)$ and $\max(B,C)$ are comparable to one. The cover gives $W_*\ll T$ even after flooring, and $W_*\ll\min(B,C)^{9/2}$ by inspection. Hence the scale costs $O(T^{8/9})$. Summing four dyadic parameters proves the short estimate used in [COUNT.md](COUNT.md). ∎
