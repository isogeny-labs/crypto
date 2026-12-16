# Weighted tilted boxes at a deeper mesh

Take $p^{.24}\le Q\le p$. Use the [tilted Fourier construction](https://github.com/isogeny-labs/crypto/blob/c44860c2c7a7e98209fa4a08d048b37c5f39e3f5/research/quartic_shortlist_20261212/BOX.md) for an integral translate of the real cubic, shearing its three lower coefficients by $(A,B',C')\mapsto(A,B'+aA,C'+b'A)$. Widths $L_1\ge1$, $L_2,L_3\ge Q$ must satisfy
$$
 Q^2\left(\frac1{L_1L_3}+\frac{|a|}{L_2L_3}+
 \frac{|b'|}{L_3^2}+\frac1{L_2^2}\right)\le1.
$$
The proposed bound for separable misses in a translated box in the Weil region is
$$
 \mathcal E L_1 L_2 L_3 Q^{-1+u}
$$
with [the uniform notation](SLOTS.md). Here the $L_i$ are widths only. [pcc:unverified]

## Weighted second moment

Use the slot distribution at $Y=Q/10$ so that $Q/20\le q\le Q/10$ for each modulus. For a prime $\ell$ in the product, sum the indicators of $h(t+p/t)=0$ over nonzero $t$ with $t^2\ne p\bmod\ell$, subtracting $1/\ell$ per indicator. Each centered sum is bounded absolutely by seven. On a miss outside the discriminant primes it is $-1+O(1/\ell)$. For every fixed missed sextic, average the products over moduli with weights $\nu_q$. Products avoiding bad primes are $(-1)^k(1+o(1))$ uniformly. For $j$ bad factors the total absolute contribution with $j>0$ is at most $(7/6)\mathbf E(7^j-1)=o(1)$ by the conditional estimate. This also bounds their probability. The absolute weighted sum is therefore at least $1-o(1)$.

A nonzero Fourier coefficient for $q$ has size at most $\nu_q 2^k/q$ by the two preimages per slope. Its frequency $(x,y,z)/q$ has $z$ a unit and $(x+ay+b'z)z=y^2\bmod q$. As in the linked argument put $d=(q,r)$, $m=qr/d$ and write a close pair difference as $(U,V,W)/m$ in the reciprocal width windows. Reduction at $q/d,r/d$ gives divisibility of $(U+aV+b'W)W-V^2$ by $qr/d^2$. The absolute value is at most $m^2/Q^2<qr/d^2$, giving equality to zero. This uses only the width conditions and modulus interval.

Equal denominators force $V=W=0$ and then equal first residues. Conversely $W=0$ implies equal denominators by reduced last fractions. There are at most $Q^2$ diagonal pairs per modulus. Otherwise $U'=U+aV+b'W$ satisfies $U'W=V^2$ with bounds $X,Z$ on $|U'|,|W|$ given by
$$
 X=(Q^2/d)(1/L_1+|a|/L_2+|b'|/L_3),\qquad Z=Q^2/(dL_3).
$$
Both $Z,\sqrt{XZ}\le Q/d$. The zero $U'$ case costs $O(Z)$ triples. Otherwise sum $4\sqrt{XZ}/s$ over common squarefree parts $s\le Z$. Each triple has at most $d^2$ lifts since the two last differences have at most $d$ lifts each and first residues are forced. Thus there are $O(Qd\log Q)$ pairs for fixed distinct $q,r$.

The translated squared-sinc majorant of [the Fourier proof](https://github.com/isogeny-labs/crypto/blob/9139e930614c5f2c6f11aadd15a3863b3ac7e99d/research/quartic_tilt_20261212/BOX.md) now costs at most a constant times
$$
 L_1 L_2 L_3\,4^k Q^{-2}
 \left(Q^2\sum_q\nu_q^2+Q\log Q\sum_{q\ne r}\nu_q\nu_r(q,r)\right).
$$
Apply the diagonal bound and the first gcd moment from [SLOTS.md](SLOTS.md). Both terms fit the asserted bound. No lower bound $Q\ge p^{1/3}$ enters this argument.

## Two centers

Put $\alpha=.18530+.133u$, $T=p^{-\alpha}$ and $\rho=T^2$. Use the [dyadic cubic cover](https://github.com/isogeny-labs/crypto/blob/9139e930614c5f2c6f11aadd15a3863b3ac7e99d/research/quartic_tilt_20261212/COVER.md) with short gap $j$, span $s$ and left and right endpoint distances $l,r$, floored at $\rho$ then rounded up dyadically. Write
$$
 A=\max(l,j),\quad B_1=\max(r,s),\quad C_1=\max(l,s),\quad
 M=\min(A,B_1),\quad d=\min(l,j),\quad e=\min(r,s),\quad
 x=\sqrt{djse},\quad Q=cp x
$$
for small fixed $c$. We have $j\le s$, $\max(l,r,s)\asymp1$, $\sqrt p\,\rho\to\infty$ and $Q\ge cp\rho^2>p^{.24}$ eventually, since $1-4\alpha\ge.2455$. The root rounding uses $p^{-1/2}=o(\rho)$. The mesh still has $O(M/j)$ centers by the linked construction. Its geometric width proof extends as follows, with multipliers $(\sqrt p,p,p^{3/2})$.

* For $r\ge j$ use the translated widths $(e,js,djs)$. The trace interval keeps its offset. The middle width and determinant bounds follow from $de\le js$ and $e(djs)=x^2$. The squared last-width ratio up to the fixed factor is $p\,djs/e\ge p\rho^2$ since $e\le s$.
* For $r<j$ order $djs,rs^2$ as $D_1\le D_2$. The second center is separated by a distance comparable to $s$ since $r<j\le s$ excludes a floored span. Translate to the smaller evaluation and use the divided difference with integral shear $|a|\asymp s\sqrt p$, $b'=0$. Widths are $(j,D_2/s,D_1)$ with the trace offset. Since $D_1D_2=s^2 x^2$ and $D_2\le js^2$, the middle width works and the determinant terms after removing $p^{-2}$ are each $O(s^2/(D_1D_2))$. The squared last-width ratio up to a constant is $ps^2D_1/D_2\ge pD_1/j\ge p\rho s\ge p\rho^2$, since both evaluations have scale at least $\rho js$.

Both trace widths exceed one. The older sufficient condition $p\rho^3\gg1$ would fail on this mesh. The two improved comparisons above remove that restriction.

## Retaining the modulus size

Summing the box volumes divided by $Q$ over centers costs $O(p^2 K)$ per dyadic tuple for $K=M s x$ in either branch. Put $W_*=j s^2 B_1\sqrt{l A C_1 r}$. The [same cover](https://github.com/isogeny-labs/crypto/blob/9139e930614c5f2c6f11aadd15a3863b3ac7e99d/research/quartic_tilt_20261212/COVER.md) gives $W_*\ll T$ even with flooring since any floored endpoint contributes $\sqrt\rho$ and any floored gap contributes at most $O(\rho)$. Direct cancellation gives
$$
 K/W_*=\frac1{\max(A,B_1)\sqrt{B_1 C_1}}.
$$
Both $\max(A,B_1)$ and $\max(B_1,C_1)$ are comparable to one, and $W_*\ll\min(B_1,C_1)^{9/2}$. For the latter use $r,s,j\le B_1$ or $l,s,j,A\le C_1$. Hence $K\ll T^{8/9}$.

Crucially $x\le js\le M s$, so $x^2\le K$. Include the extra cost **before** taking the worst shape,
$$
 K Q^u\ll p^u K^{1+u/2}\ll p^u T^{(8/9)(1+u/2)}.
$$
After the four dyadic sums the number of missed polynomials with $W\le T$ is at most
$$
 \mathcal E p^{2-S},\qquad S=\frac89\alpha(1+u/2)-u.
$$
Bounding $Q^u$ by $p^u$ alone would miss the target at $g=40$. ∎
