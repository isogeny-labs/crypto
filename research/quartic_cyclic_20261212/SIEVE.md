# A weighted sieve with auxiliary primes

Use the [notation and scope](README.md) with $H=\log p$, $L_2=\log H$. Throughout $\log Y\asymp H$ and we use the near-shell scale of [COUNT.md](COUNT.md). Fix
$$
 \epsilon=1/1000,\qquad \delta=1/100000.
$$
Write $m=cd$ with $Y/2\le m\le Y$. Its core $c$ is a product of fifteen distinct primes in $[Y^{0.064},Y^{0.0675}]$. Its auxiliary part $d\le Y^\epsilon$ is squarefree with primes in $\mathcal A=[H^2,Y^\delta]$, allowing one. These roles are disjoint. The decomposition is unique. Give $m$ weight $w_d=2^{-\omega(d)}$ and put $J=\sum_m w_d$. We propose the following bounds with effective constants. [pcc:unverified]

## Size and probabilities

Uniformly for each allowed $d$ the number of cores is comparable to $Y/(dH)$. For a lower bound, take fourteen exponents within $1/20000$ of $1/15$ and complete by one prime in a dyadic interval. The final exponent lies between
$$
 1/15-0.0007-\epsilon-O(1/\log Y)\quad\text{and}\quad 1/15+0.0007.
$$
Both lie strictly inside the core band eventually. Effective prime estimates and the bounded positive reciprocal sum over each fixed band of powers give the lower bound after excluding repetitions and allowing bounded overcounting. For the upper bound leave one free prime last, using the same estimates. Prescribing any proper part $e$ of the core gives an upper bound $O(Y/(deH))$ by this method.

Without the size cutoff on $d$, the reciprocal sum is
$$
 Z=\prod_{q\in\mathcal A}(1+1/(2q))\asymp\sqrt{H/L_2}
$$
by Mertens, since the logarithm of the product is half the prime reciprocal sum up to bounded error. Under the probability proportional to $w_d/d$ its expected log size is
$$
 \sum_{q\in\mathcal A}\frac{\log q}{2q+1}\le (\delta/2)\log Y+O(1).
$$
By Markov, at least half the mass remains after truncation for sufficiently large $p$. Thus
$$
 J\asymp (Y/H) Z\asymp Y/\sqrt{H L_2}.
$$
Only prime estimates on real intervals and the two classical Mertens estimates with effective constants are needed.

Choose members independently with probability $w_d/J$. For squarefree $e,f$ supported on the core and auxiliary bands respectively, with fewer than fifteen factors in $e$, we get
$$
 \Pr(ef\mid m)\ll \frac{w_f}{ef}.
$$
Indeed use the proper core count and bound the remaining reciprocal sum by $w_f Z/f$. In general $\Pr(a\mid m)\ll H/a$ by counting all multiples up to $Y$ and using $w_d\le1$. For $h=(m,n)$ it follows that
$$
 \mathbf E h^\theta\ll_\theta 1\quad(0<\theta<1\ \text{fixed}),\qquad
 \mathbf E h\ll H^3.
$$
Sum $a^\theta\Pr(a\mid m)^2$ over divisors. Terms containing the entire core have $a\ge Y^{0.96}$, so the crude bound contributes $O_\theta(H^2Y^{-0.96(1-\theta)})$ for $\theta<1$. For the first moment the crude bound alone suffices. For the gcd of the two cores alone the same upper bounds apply by divisibility.

## The mixed square

Write $X_q$ for the number of stable six-space lines and $s_q=1-X_q$. Extend both by multiplication on prime sets, with empty product one. Identify each squarefree product with its set of primes. Use
$$
 \mathcal S=J^{-2}\sum_{I}X_I^2
 \left(\sum_{m=cd,\ I\subseteq c}w_d\,s_{c\setminus I}s_d\right)^2,
$$
where $I$ ranges only over subsets of cores. The auxiliary factors are always centered. This changes the [core square](https://github.com/isogeny-labs/crypto/blob/e619d192e8e219d1f158313213f864afed27ca1b/research/quartic_eight_20261212/SIEVE.md).

For a miss with separable sextic, every prime with $X_q>0$ in these bands divides the nonzero sextic discriminant. Indeed a simple eigenvalue would be a qualifying root unless it is self-paired. A self-paired generalized eigenspace is symplectic and has even dimension. The discriminant is $O(p^{15})$ by the root sizes. Thus only boundedly many core primes admit lines. The number of nonzero outer summands is bounded independently of $p$, including the empty set.

Let $B$ be the set of auxiliary primes with $X_q>0$. On the restricted misses under consideration $X_q\le6$ there. We have $|B|\ll H/\log H$ and $\sum_{q\in B}1/q\ll 1/(H\log H)$. By expanding the product and the divisor bound,
$$
 \mathbf E |s_d-1|\le \sum_{\emptyset\ne f\subseteq B} 6^{|f|}\Pr(f\mid m)
 \ll \prod_{q\in B}(1+3/q)-1=o(1).
$$
This handles negative factors and arbitrarily many bad auxiliaries. Summing the unsquared terms, including one copy of $X_I$, gives $\sum_m w_d s_d$ exactly because $\prod_{q\mid c}(s_q+X_q)=1$. After normalization this is $1+o(1)$. Cauchy on the bounded support gives $\mathcal S\gg1$. No bound on the core values $X_q$ was used.

## Independent multiplier cosets

Under the independent coset law, the local means of $X_q$ and $X_q^2$ are one and three. Indeed the symplectic group acts transitively on lines, and on ordered pairs the three orbits are equality, distinct orthogonal and nonorthogonal. Every similitude preserves each orbit. Averaging the permutation trace on a coset is the trace of the representative on the invariant subspace. In particular $\mathbf E s_q=0$ and $\mathbf E s_q^2=2$.

For two different members some prime occurs only once and cannot be in the common retained subset. Its centered factor kills the mean. On the diagonal a core prime contributes $2+3=5$ after summing over retention, and an auxiliary prime contributes two. Consequently
$$
 \nu(\mathcal S)=J^{-2}5^{15}\sum_m w_d^2 2^{\omega(d)}
 =5^{15}/J\asymp \sqrt{H L_2}/Y.
$$
The weight choice is also the equality choice for Cauchy applied to the diagonal cost with total weight fixed. This optimization concerns this square only.

For a general noncyclic miss $X_q$ can be at least $q+1$. The preceding absolute deviation bound then need not be small. [CHECKS.md](CHECKS.md) illustrates this obstruction. The [old estimate](https://github.com/isogeny-labs/crypto/blob/6968d7fb8383aef2556cd94d3de712014b86c716/research/quartic_sublevels_20261212/README.md) remains the unrestricted one. ∎
