# Conditional prime estimates

Use [the stated range](README.md). Put $G=gL=\log P$, $K_0=H/G$. Write $\mathcal E$ for any upper loss $\exp(O(K_0))=p^{O(1/(gL))}$, changing the absolute constant at each occurrence. A fixed product of these losses, or multiplication by any fixed power of $H$, remains of that form. Throughout $p^{1/70000}\le Y\le p$ and $u=1/g$. [pcc:unverified]

## Ordered sampling

Let $k=\lceil\log Y/(G-3)\rceil$ and $\mu=(\log Y)/k$. Uniformly
$$
 G-3-O(G^2/\log Y)\le\mu\le G-3,\qquad G^2/\log Y=o(1).
$$
Our running error is the sum of $\log q-\mu$ over factors already drawn. For the first $k-1$ slots take a fresh prime with deviation in $[-2,-1]$ if the error is nonnegative, in $[1,2]$ otherwise. Draw with weights $1/q$ on that interval. The absolute error stays at most two by induction. Given prefix product $v$ choose the last fresh prime uniformly in $[Y/(2v),Y/v]$. Its deviation is minus the error plus an element of $[-\log 2,0]$. Hence all primes lie in $[e^{-7}P,P]$ eventually. The product $m$ is squarefree and lies in $[Y/2,Y]$.

Each interval before exclusions has at least $c P/G$ primes for an absolute $c>0$ by the effective prime theorem on fixed ratios, for instance with error $O(x/\log^2 x)$. Removing $k=O(H/G)$ primes is negligible as $P\ge H^{40}$. Every conditional probability for a specified prime $q$, on **every** attainable history, is at most $C G/q$ for a fixed absolute $C$. In particular this includes the dependent completion slot.

## Combining orders

Let $\nu_m$ be the total probability of all paths with product $m$. For squarefree $e$ of $r$ eligible factors, expose the $r$ specified slots in chronological order, summing over intervening choices by conditional expectation. Sum over injections of the factors into slots. This gives
$$
 \Pr(e\mid m)\le (k)_r(CG)^r/e\le(C_1 H)^r/e
$$
with zero probability for $r>k$, and $(k)_r=k!/(k-r)!$ otherwise. Since
$$
 k\log(C_1 H)\le (\log Y)/g+O(H/G)
$$
by $k\le(\log Y)/(G-3)+1$, $L/G=1/g$ and $L\ll H/G$, we have
$$
 \Pr(e\mid m)\le \mathcal E Y^u/e,\qquad
 \sum_m\nu_m^2\le\max_m\nu_m\le \mathcal E Y^{-1+u}.
$$
For the last bound use $e=m$ as a fixed candidate product. The falling factorial here includes the ordering cost.

Let $m,n$ be independent and $h=(m,n)$. Conditional on $m$ apply the injection bound to divisors of $m$ in the second draw. For $0\le\theta\le1$,
$$
 \mathbf E(h^\theta\mid m)\le\prod_{q\mid m}(1+C_1 H q^{\theta-1}).
$$
At $\theta=1$ this is $\le\mathcal E Y^u$. For $\theta\le1/2$ it is $1+o(1)$ as an upper bound since $kH P^{-1/2}=o(1)$. A crude two-sided estimate from the maximum mass would lose a fixed multiple of $u$ even at the fractional moment.

## Original square and exceptional primes

For a separable miss, any prime in the band with a Frobenius-stable projective line divides the sextic discriminant. Indeed a simple eigenvalue would qualify unless self-paired, and a self-paired generalized eigenspace is symplectic of even dimension. The nonzero discriminant is $O(p^{15})$, so this set has size $O(H/G)=O(K_0)$. The same bound holds for band primes dividing any fixed nonzero integer of polynomial height in $p$.

Write $X_q$ for the stable line count, $s_q=1-X_q$, extended multiplicatively on squarefree products. Use
$$
 \mathcal S=\sum_I X_I^2\left(\sum_{I\mid m}\nu_m s_{m/I}\right)^2
$$
over squarefree subsets including one. On a miss at most $2^{O(K_0)}$ summands can contribute. The unsquared terms with one $X_I$ sum to one since $X_q+s_q=1$. Cauchy gives $1/\mathcal S\le\mathcal E$. No bound on $X_q$ enters. Under independent multiplier cosets the line moments are one and three by the [ordered pair orbits](https://github.com/isogeny-labs/crypto/blob/c72a5ea7423585fec2fa1742c72a4dddde737fca/research/quartic_cyclic_20261212/SIEVE.md). Distinct products have a centered singleton, while a repeated factor costs $2+3=5$. The exact mean is $5^k\sum_m\nu_m^2\le\mathcal E Y^{-1+u}$.

A second consequence is needed for the [box argument](BOX.md). If $B_0$ is a fixed set of $O(K_0)$ band primes and $j$ counts selected factors therein, then
$$
 \mathbf E(7^j-1)\le (1+6 C e^7 G |B_0|/P)^k-1=o(1)
$$
by conditioning one draw at a time on all earlier choices. This also follows by expanding over subsets. A union bound multiplied by $7^k$ would fail for fixed $g$. ∎
