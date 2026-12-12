# Squarefree auxiliary products and a descending cutoff

Use the unchanged eligible primes in [the theorem](README.md). Let $H=\log p$, $p^{-6/(5\cdot22)}\le\tau\le1$, and set
$$
 Y=p^{1/22}\tau^{8/11}H^{3/44},\qquad
 Z=p^{1/100000},\qquad R_*=p^{1/10000}.
$$
We prove that the number of ground-field genus-three hyperelliptic curve classes with separable integral Frobenius polynomial, no hit, and $W\le\tau$ is
$$
 \ll p^5\tau^2 H^{3/4}/Y + p^{9/2}\tau^{-6}Y^{10}
 \ll p^{5-1/22}\tau^{14/11}H^{15/22}.
$$
At $\tau=1$ omit the mass restriction altogether. No assumptions on independence of the actual curves are used. [pcc:unverified]

## 1. An auxiliary tail and five primary primes

Fix a large absolute $q_0>5$. For $q_0\le x\le Z$ let $\mathcal Q_x$ be the eligible primes in $(x,Z]$. A divisor $d$ is squarefree on these primes and $d\le R_*$, allowing $1$. Give it weight $a_d=2^{-\omega(d)}$. Uniformly in $x$,
$$
 G_x=\prod_{q\in\mathcal Q_x}(1+1/(2q))
 \asymp (H/\log x)^{1/4},
 \qquad \sum_d a_d/d\asymp G_x .
$$
The fixed progression prime theorem gives the first estimate by partial summation, with a bounded factor for the bounded deletions. In the full product measure with masses proportional to $a_d/d$, the expectation of $\log d$ is
$\sum_{q\in\mathcal Q_x}\log q/(2q+1)\le(1/2+o(1))\log Z$
even using all primes. Markov loses less than half at $\log R_*=10\log Z$. These estimates only require effective constants for fixed modulus four.

Take $Y/Z^{9/10}\le B\le Y$. For each $d$, use [the five-bin construction](https://github.com/isogeny-labs/crypto/blob/1a128ddfeacfbd81ba7b07a80c2450214f64d1c9/research/quartic_selberg_20261212/TUPLES_PROOF.md) at scale $B/d$, on **both** lists. In detail, take $J=\lfloor\log_2(B/d)\rfloor$. Choose four indices within $0.001J$ of $0.188J,0.194J,0.200J,0.206J$, then a fifth to make their sum $J$. It lies in $[0.208J,0.216J]$. Take one eligible prime in each corresponding interval $(2^{j-1},2^j]$. Call the resulting set of five primes $T$ and its collection $\mathcal T_d$.

* The minimum exponent of $B/d$ is at least $h=7/(55\cdot22)-1/10000-9/1000000$. Every primary prime exceeds $p^{0.18h}>Z$ for large $p$. The largest is at most $Y^{0.216}<p^{1/100}$ eventually. This strict margin allows the positive log power in $Y$.
* Each choice occurs once for its $d$ since the bins are strictly increasing. The number of index choices is comparable to $H^4$ uniformly and each gives comparable to $(B/d)/H^5$ prime choices, by the fixed progression prime theorem. Also $\prod_{\ell\in T}\ell\le B/d$.

Consequently $M_d=|\mathcal T_d|\asymp B/(dH)$ and $M=\sum_d a_d M_d\asymp BG_x/H$. Sets may overlap freely between different $d$. Implicit constants are uniform over shells and cutoffs.

## 2. One square with corrections

Use the invariant line counts $X_\ell$, set $s_\ell=1-X_\ell$, and abbreviate products by $s_T,s_d,X_I$ over the indicated primes. For every subset $I$ of some primary $T$, including the empty set, form
$$
 L_I=\sum_d a_d s_d \sum_{\substack{T\in\mathcal T_d\\T\supseteq I}}s_{T\setminus I},
 \qquad A(B,x)=\sum_I X_I^2 L_I^2 .
$$
Restoring primary coordinates gives exactly
$$
 \sum_I X_I L_I=\sum_d a_d M_d s_d .
$$
Indeed $s_\ell+X_\ell=1$. On a miss every positive primary count forces a prime divisor of the integral discriminant. Away from that discriminant a self-paired eigenvalue cannot occur as its generalized eigenspace is symplectic of even dimension. The discriminant is nonzero and $O(p^{15})$ by the Weil bound. At most a constant $C$ primary primes can therefore contribute, uniformly across all $d$. There are at most $2^C$ nonzero summands on the left. No similar sparsity is required on auxiliary primes.

**Uniform response.** In the measure on $d$ with probabilities $a_d M_d/M$, the probability of containing a nonempty set $J'$ of auxiliary primes is at most
$$
 C_1 \prod_{q\in J'} 1/(2q)
$$
by the two-sided size bounds and extension of the numerator to the full Euler product. Here $C_1$ is a single absolute constant independent of the number of factors. Expanding $s_d-1$ and bounding absolutely gives
$$
 \left|M^{-1}\sum_d a_dM_d s_d-1\right|
 \le C_1\left(\exp\left(\tfrac12\sum_{q\in\mathcal Q_x}X_q/q\right)-1\right).
$$
Fix $\epsilon>0$ so that $C_1(e^{\epsilon/2}-1)\le1/2$. For instance take $2\log(1+1/(2C_1))$. Whenever the sum of $X_q/q$ is at most $\epsilon$ on a miss, Cauchy's inequality yields $A(B,x)\ge 2^{-C-2} M^2$. The threshold depends on the counting constants. The [finite check](CHECKS.md) shows the danger of guessing a universal numerical value.

**Coset mean.** In the product model of independent uniform multiplier cosets, $\mathbf E s_\ell=0$, $\mathbf E s_\ell^2=2$, $\mathbf E X_\ell^2=3$. These follow by the three orbits on pairs of lines as in [#7935](https://github.com/isogeny-labs/crypto/blob/1a128ddfeacfbd81ba7b07a80c2450214f64d1c9/research/quartic_selberg_20261212/MOMENTS.md). For fixed $I$ two different indices $(d,T)$ in $L_I^2$ leave a centered variable appearing once outside $I$. This holds even when some primary bins coincide between different scales, because auxiliary primes are disjoint from all primary bins. Only the diagonal survives. Thus
$$
 \mathbf E A=5^5\sum_d a_d^2 2^{\omega(d)} M_d=5^5 M.
$$

**Character cost.** Use the sum of absolute coefficients times dimensions in an explicit character expansion. This cost is subadditive and submultiplicative, including for repeated factors. For $X_\ell$ and $s_\ell$ it is at most $1+n_\ell\le\ell^5(1+c/\ell)$ with an absolute $c$. For an ordered pair of terms, there are at most $32$ possible shared $I$. Each side of the pair, including one copy of $X_I$, has cost at most
$$
 C_2 B^5\prod_{q\mid d}(1+c/q).
$$
Here five primary factors cost a bounded overhead. For the unbounded number of auxiliary factors we use
$$
 \sum_d a_d M_d\prod_{q\mid d}(1+c/q)
 \ll (B/H)\prod_{q\in\mathcal Q_x}(1+(1+c/q)/(2q))\ll M
$$
by convergence of the sum of inverse squares. Thus $A/M^2$ costs $O(B^{10})$ without an extra log. Bounding the local cost by a fixed multiple of $\ell^5$ at every auxiliary prime could lose this estimate.

## 3. Charge every prime through the first crossing

Write $P(B,x)=A(B,x)/M(B,x)^2$ for the normalized square. Consider the nonnegative function
$$
 J=P(Y,q_0)+\sum_{q\in\mathcal Q_{q_0}}\frac{D_q}{q}\,P(Y/q^{9/10},q),
$$
where $D_q$ is the [flag and self-pair correction](FLAGS.md). **On every separable miss, $J\gg1$.** If the entire reciprocal sum is at most $\epsilon$, use the first term. Otherwise scan the auxiliary primes in descending order through the first one making the running sum exceed $\epsilon$. At every visited $q$ the strict upper tail has sum at most $\epsilon$. Its normalized square therefore has a uniform positive lower bound. Since $D_q\ge X_q$ on a miss, the terms through the crossing together contribute $\gg\epsilon$. Charging only the last prime would be unjustified. The proof uses the scan to verify a pointwise inequality. The function being averaged sums over **all** the primes and requires no conditioning on an event in the trace estimate.

In the independent coset model $D_q$ and the square beside it involve disjoint primes. We obtain
$$
 \mathbf E J\ll \frac{H^{3/4}}Y
 \left(1+\sum_{q\le Z}\frac{(\log q)^{1/4}}{q^{11/10}}\right)
 \ll H^{3/4}/Y .
$$
Here $1/M(Y/q^{9/10},q)\ll H^{3/4}q^{9/10}(\log q)^{1/4}/Y$ and $\mathbf E D_q\ll1/q$. The character cost is
$$
 \ll Y^{10}\left(1+\sum_{q\le Z} q^{8-9-1}\right)\ll Y^{10}.
$$
Both series converge absolutely. The power $9/10$ could be any fixed $b$ strictly between $4/5$ and $1$ subject to the same scale checks. Replacing the flag cost by degree ten would require $b>1$ in this absolute series calculation.

For comparison, starting at $H^4$ gives $G_{H^4}\asymp(H/\log H)^{1/4}$. One can then use just a primary square at each charging prime, since $\sum_{q>H^4}q^{-11/10}\ll H^{-2/5}$. The descending argument retains the gain down to a fixed cutoff and avoids that log-log cost.

## 4. Pencil estimate and passage to curves

Use [the joint trace argument](https://github.com/isogeny-labs/crypto/blob/1a128ddfeacfbd81ba7b07a80c2450214f64d1c9/research/quartic_selberg_20261212/MOMENTS.md) and the [input checks](INPUTS.md). Multiply $J$ by the nonnegative angular majorant for $W\le\tau$, or by one for the unrestricted estimate. Its Haar mean is $O(\tau^2)$ and dimension-weighted character cost $O(\tau^{-6})$. On each good pencil the smooth parameter count of separable misses in the shell sublevel is thus
$$
 \ll p\tau^2 H^{3/4}/Y + \sqrt p\,\tau^{-6} Y^{10}.
$$
All expansions are finite and the main term is evaluated before absolute values on the error. In particular the finite coset means may be used even for the unbounded flag counts.

There are at most $p^7$ such pencils of monic octics, and $O(p^7)$ individual bad models from the critical-value discriminant locus. Its defining polynomial is nonzero by $x^8+x$ for large $p$. The bad model bound is absorbed since $1-1/22-14(6/(5\cdot22))/11>0$. Each rational branch orbit has $\gg p^3$ monic models since the projective stabilizer embeds in the permutations on eight points and at most $8/(p+1)$ of the coordinate changes put a branch at infinity. The genus-zero quotient over a finite field splits. At most two constant twists give the rational curve classes. Negating Frobenius preserves the miss, separability and $W$, so division is valid. This proves the estimate at the start of this note. ∎

## 5. Limits of this calculation

With no auxiliary products and $Y=p^{1/22}\tau^{8/11}H^{1/11}$ the same primary argument gives $H^{10/11}$ in the curve bound. The prime size margin is still strict. More generally give each auxiliary prime weight $w\in[0,1]$ multiplicatively. For the full tail the response size gains $H^{w/2}$ and the diagonal variance grows by $H^{w^2}$ from local factors $1+2w^2/q$. The truncation changes these by bounded factors by the same first log moment (even $2\log Z$ suffices). Thus the net saving in the normalized mean is $H^{w-w^2}$, maximized at $w=1/2$. Equivalently Cauchy gives for any real weights $b_d$
$$
 \frac{(\sum_d b_d M_d)^2}{\sum_d b_d^2 2^{\omega(d)} M_d}
 \le \sum_d 2^{-\omega(d)} M_d .
$$
The chosen weights attain equality. Balancing $H^{3/4}/Y$ against $Y^{10}/\sqrt p$ with the angular powers gives $H^{15/22}$. This limits the diagonal and termwise rank estimates with this five-prime family. It is not a lower bound on the curve count or on the cost of another choice of representation.
