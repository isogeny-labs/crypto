# Twelve primary primes and the overlap cost

Let $H=\log p$. For $p^{-63/500}\le\tau\le1$, the number of ground-field genus-three hyperelliptic curve classes with separable integral Frobenius polynomial, no [hit](README.md) and $W\le\tau$ satisfies
$$
 \boxed{\ll p^{5-1/9} H \tau^{46/45}}.
 \tag{1}
$$
At $\tau=1$ the mass restriction may be dropped. We use only the primary square of [#7943](https://github.com/isogeny-labs/crypto/blob/749e80298a3b70a5a5404e7edaaa1eeddbc6b4df/research/quartic_torelli_20261212/SIEVE.md). This costs logarithms and keeps the number of primes per monomial bounded. [pcc:unverified]

## Products and common divisors

Put $Y=p^{1/9}\tau^{79/90}$. Its exponent in $p$ is at least $1/9-(63/500)(79/90)=23/45000>0$. Form the set $\mathcal N$ of squarefree products $N\in[Y/2,Y]$ of 12 primes, all in $[Y^{0.078},Y^{0.089}]$. They exceed five eventually and
$$
 Y^{0.089}\le p^{89/9000}<p^{1/100}<p^{1/22}.
$$
Thus both unchanged tests include every prime used.

Write $M=|\mathcal N|$. To obtain $M\gg Y/H$, choose eleven distinct primes with exponents in $Y$ between $1/12\pm 1/2500$. For their product $u$ the completing prime in $[Y/(2u),Y/u]$ has exponent within $11/2500+O(1/\log Y)$ of $1/12$, inside the full band for large $p$. The prime number theorem gives $\gg Y/(uH)$ completions after deleting repetitions. The reciprocal sum on the inner band is bounded below by a positive constant by partial summation. Repetitions in its eleventh power have vanishing total weight, and multiplicity of any product is at most $12!$.

For a proper divisor $d$ of any member, including one, the count of multiples $M_d$ is $O(Y/(dH))$. Sum over the remaining primes leaving one for last, using the upper prime bound for that last interval whenever it meets the band, and the bounded reciprocal sum over the full band. Thus $M\asymp Y/H$, $M_d\ll M/d$ and $\sum_{d\ \mathrm{proper}}1/d\ll1$ by taking powers up to eleven of the full reciprocal sum. Distinct members cannot divide one another. Consequently
$$
 \sum_{N\ne N'}(N,N')\le\sum_{d\ \mathrm{proper}} d M_d^2\ll M^2,
 \qquad \sum_N N\asymp MY\asymp M^2H .
 \tag{2}
$$
This treats large proper overlaps as well as disjoint products. The diagonal would invalidate the first estimate if included.

## Square and mean

Identify products with sets of prime factors. Write $X_q$ for the fixed-line count, $s_q=1-X_q$, and extend both multiplicatively to sets. Use
$$
 L_I=\sum_{N\supseteq I}s_{N\setminus I},\qquad
 P=M^{-2}\sum_I X_I^2 L_I^2,
$$
summing over all subsets of members, including the empty set. We have $\sum_I X_I L_I=M$ since $s_q+X_q=1$. On a miss with separable integral sextic, every band prime with $X_q>0$ divides the discriminant. Indeed the eigenvalue is nonzero, and a self-paired eigenvalue has even multiplicity by the symplectic pairing on generalized eigenspaces. Every other simple eigenvalue in the field would be a hit. The nonzero discriminant is $O(p^{15})$ by the root bound. Hence only a bounded number of primes in this fixed power band have positive counts. Only boundedly many restored terms can be nonzero, so Cauchy gives $P\gg1$.

For the product measure on multiplier cosets, $\mathbf E X_q=1$, $\mathbf E X_q^2=3$. The symplectic group is transitive on lines and its three orbits on ordered pairs (equal, distinct orthogonal, nonorthogonal) are each preserved by similitudes. Apply the orbit averaging projector. Unequal $N,N'$ leave a centered singleton outside $I$ in $L_I^2$. For equal sets each prime contributes either $\mathbf E X_q^2=3$ or $\mathbf E s_q^2=2$. Thus $\mathbf E P=5^{12}/M$.

## Summing the trace

For each ordered pair, expansion including all its shared subsets has bounded absolute coefficient sum. For the first error of [the trace estimate](INERTIA.md), the product of the local costs is at most
$$
 \prod_{q\mid NN'} q^{5v_q(NN')-1}
 =(NN')^4 (N,N').
$$
Dropping any occurrences only reduces this upper bound. The second cost is at most $(NN')^5$. After division by $M^2$, (2) gives $O(Y^8 H)$ and $O(Y^{10})$, respectively.

Use the nonnegative [angular majorant](https://github.com/isogeny-labs/crypto/blob/749e80298a3b70a5a5404e7edaaa1eeddbc6b4df/research/quartic_torelli_20261212/TRACE.md) symmetrized in the central sign. Its Haar mean is $O(\tau^2)$ and its absolute character cost weighted by dimensions is $O(\tau^{-6})$. At one take the constant one. Sum over all label twists and count the two possible constant twists of each branch configuration. Use the exact product mean in the top term. This bounds the desired count by a constant times
$$
 p^5\tau^2 H/Y
 +p^4\tau^{-6}Y^8H
 +p^{7/2}\tau^{-6}Y^{10}.
$$
The first two terms have power $5-1/9$ in $p$ and powers $101/90,46/45$ in $\tau$. The third has powers $7/2+10/9$ and $25/9$, respectively. This proves (1). ∎

With $\tau=1$ and $Y=p^b$, the three termwise savings are $b,1-8b,3/2-10b$ up to logs. Their minimum peaks at $1/9$. Without the cyclic saving the second term gives $1-10b$ and the peak drops to $1/11$. The local orbit dimensions have the indicated orders even for a single meridian and trivial angular system. Further progress by this approach would require controlling how much of those spaces contributes, or introducing cancellation. This is a limitation of the bound only.
