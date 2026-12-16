# Audit of the descending charge and the all-prime estimate

We review [#7937 at 0cce5e1c](https://github.com/isogeny-labs/crypto/blob/0cce5e1c3b6ecd8d4649ac8cfdb9b8d6efcd77b4/research/quartic_flags_20261212/PRODUCTS.md) and track both prime sets. Write $H=\log p$, $\theta_*=1/22$ and $p^{-6\theta_*/5}\le\tau\le1$. Let $\delta=1$ for all odd primes, or $1/2$ for primes congruent to one modulo four with the former bounded deletions. Each list ends at $p^{1/22}$ or $p^{1/100}$. Put
$$
 \gamma=\delta/2,\qquad Y=p^{\theta_*}\tau^{8/11}H^{(1-\gamma)/11},
 \qquad Z_0=p^{1/100000},\qquad R_*=p^{1/10000}.
$$
The number of genus-three hyperelliptic ground-field curve classes with separable integral Frobenius polynomial, $W\le\tau$, and no hit on the selected list is
$$
 \ll p^{5-\theta_*}\tau^{14/11} H^{10(1-\gamma)/11}.
$$
At $\tau=1$ one may omit the condition on $W$. This statement uses the mass coordinate and hit in [the theorem](README.md). [pcc:unverified]

## The change of prime set

For $q_0\le x\le Z_0$ with a fixed large $q_0>5$, use the eligible primes $\mathcal Q_x$ in $(x,Z_0]$. Only the harmonic sum changes at leading logarithmic order. For squarefree $d\le R_*$ supported there, including one, use $a_d=2^{-\omega(d)}$. Uniformly
$$
 \sum_d a_d/d\asymp G_x=\prod_{q\in\mathcal Q_x}(1+1/(2q))
 \asymp(H/\log x)^\gamma .
$$
Indeed taking logs gives half the reciprocal prime sum with bounded error. Use Mertens for all primes or the fixed progression prime theorem for modulus four. The finite deletions cost a bounded factor. Under the untruncated Euler measure the mean of $\log d$ is $\sum\log q/(2q+1)\le(1/2+o(1))\log Z_0$. Cutting at $10\log Z_0$ costs less than half by Markov.

For $Y/Z_0^{9/10}\le B\le Y$, form five-element primary prime sets $T$ at scale $B/d$ as follows. With $J=\lfloor\log_2(B/d)\rfloor$, take four dyadic indices within $0.001J$ of $(0.188,0.194,0.200,0.206)J$ and a fifth making the sum $J$. It lies between $0.208J$ and $0.216J$. Use one eligible prime from each interval $(2^{j-1},2^j]$. There are $\asymp H^4$ distinct index tuples, each giving $\asymp (B/d)/H^5$ sets by prime counting in the five disjoint intervals. The minimum exponent of $B/d$ is at least
$$
 h=7/(55\cdot22)-1/10000-9/1000000.
$$
All primary primes eventually exceed $p^{0.18h}>Z_0$, and $Y^{0.216}<p^{1/100}$ since $0.216/22<1/100$. Both checks include the ends of the shell range. The product in each set is at most $B/d$. Thus for the collection $\mathcal T_d$ of these sets,
$$
 M_d=|\mathcal T_d|\asymp B/(dH),\qquad M=\sum_d a_d M_d\asymp BG_x/H .
$$

## Response and diagonal

Let $X_q$ count invariant projective lines on the six-dimensional torsion and $s_q=1-X_q$. Use subscripts that are sets or squarefree products to denote multiplication of local quantities. For every subset $I$ of some primary set, including the empty set, use
$$
 L_I=\sum_d a_d s_d\sum_{T\in\mathcal T_d,\ T\supset I}s_{T\setminus I},
 \qquad P(B,x)=M^{-2}\sum_I X_I^2 L_I^2 ,
$$
where containment includes equality. The identity $\sum_I X_I L_I=\sum_d a_d M_d s_d$ follows by restoring each primary factor. On a separable miss only a bounded number of primary primes can have $X_q>0$. Indeed each must divide the nonzero discriminant of size $O(p^{15})$, since a self-paired generalized eigenspace has even dimension. The primary lower bound is a fixed positive power of $p$.

Under weights $a_dM_d/M$ the probability of containing any prescribed nonempty auxiliary prime set $J'$ is at most $C\prod_{q\in J'}(2q)^{-1}$ by extending the numerator to the full product and using the uniform two-sided estimates. The constant is independent of the size of $J'$. Expanding $s_d$ gives
$$
 |M^{-1}\sum_d a_d M_d s_d-1|
 \le C\left(\exp(\tfrac12\sum_{\mathcal Q_x}X_q/q)-1\right).
$$
Choose a fixed $\epsilon>0$ small enough to make the right side at most half for sums at most $\epsilon$. Then $P(B,x)\gg1$ by Cauchy on the bounded number of nonzero restored terms. The finite $1/8$ failure in [the earlier controls](https://github.com/isogeny-labs/crypto/blob/0cce5e1c3b6ecd8d4649ac8cfdb9b8d6efcd77b4/research/quartic_flags_20261212/CHECKS.md) is consistent with this choice, which depends on $C$.

In the product of uniform multiplier-$p$ cosets, $\mathbf E X_q=1$ and $\mathbf E X_q^2=3$ by the symplectic orbits on single lines and on equal, distinct perpendicular and nonperpendicular pairs. Similitudes preserve every such orbit. In $L_I^2$ unequal divisors give a centered auxiliary variable appearing once. Equal divisors with unequal primary sets give a centered primary variable outside $I$ appearing once. The remaining terms give
$$
 \mathbf E P=5^5 M^{-2}\sum_d a_d^2 2^{\omega(d)} M_d=5^5/M
$$
since for each primary coordinate the two options contribute three and two. The identity does not depend on density. Cauchy shows $a_d$ maximizes squared response divided by diagonal variance for this family. The extra saving comes from more available divisors.

The dimension-weighted character norm of $P$ is $O(B^{10})$. For an ordered pair of terms there are at most 32 shared subsets. One side including $X_I$ costs at most
$O(B^5)\prod_{q\mid d}(1+c/q)$
since the line permutation degree is $1+q+\cdots+q^5$. The average overhead under $a_dM_d/M$ is bounded by the Euler product comparison with relative factors $1+O(1/q^2)$. This prevents a constant per auxiliary factor from accumulating.

## Repeated roots

Use [the flag lemma](https://github.com/isogeny-labs/crypto/blob/0cce5e1c3b6ecd8d4649ac8cfdb9b8d6efcd77b4/research/quartic_flags_20261212/FLAGS.md). On a miss $X_q\le D_q$ where $D_q$ counts self-paired lines plus stable totally isotropic flags of dimensions one and two with equal diagonal scalars. A nonself eigenline in a repeated generalized eigenspace has an eigenline in its quotient, yielding a flag even for a single Jordan block. The generalized space is isotropic by adjoint pairing of reciprocal eigenvalues. Stabilizer scalars are uniform by symplectic basis completion and independent diagonal scaling, so $\mathbf E D_q\le3/(q-1)$. Averaging induced multiplicative characters of the diagonal ratio or of the squared line scalar divided by the multiplier costs $O(q^8)$, the scale of the flag variety.

Use the nonnegative sum
$$
 P(Y,q_0)+\sum_{q\in\mathcal Q_{q_0}}\frac{D_q}{q}P(Y/q^{9/10},q).
$$
If the full reciprocal sum is small use the first term. Otherwise scan down through the first crossing of $\epsilon$. Every visited prime has strict upper tail at most $\epsilon$, so the **sum** of the visited terms is bounded below by a positive constant. The averaged function includes every prime with no event conditioning. The charging prime is disjoint from its strict upper tail and from all primary factors. Consequently the mean is at most
$$
 O\left(\frac{H^{1-\gamma}}Y\right)
 \left(1+\sum_q (\log q)^\gamma q^{-11/10}\right)
 \ll H^{1-\gamma}/Y .
$$
The character cost is $O(Y^{10})(1+\sum_q q^{8-9-1})\ll Y^{10}$. Both sums converge for both densities.

## Trace and passage to curves

Use [the joint pencil estimate](https://github.com/isogeny-labs/crypto/blob/1a128ddfeacfbd81ba7b07a80c2450214f64d1c9/research/quartic_selberg_20261212/MOMENTS.md) as reviewed in [#7937](https://github.com/isogeny-labs/crypto/blob/0cce5e1c3b6ecd8d4649ac8cfdb9b8d6efcd77b4/research/quartic_flags_20261212/INPUTS.md). Its proof has no progression requirement. For each finite prime used, $q^9$ and $q^{2i}-1$ for $i\le3$ are smaller than $p$. Thus even the growing product is prime to $p$. The geometric projections are full by Achter–Pries and passage to the monic open. Tame compactification over the good octic coefficient space gives normal pencil image by the commuting transport and deck actions on fiber components. A simple critical point gives a transvection. Powering by the other primes isolates each factor, so conjugation gives the full product. The five-adic angular image stays Zariski dense on finite kernels, with five excluded from the finite statistics even though it can be a hit in the test.

On the eight-puncture good pencils tame Euler characteristic bounds compactly supported degree-one dimension by seven times rank. The geometric projector gives the exact multiplier coset average. Deligne's weight bound and the nonnegative angular majorant with Haar mean $O(\tau^2)$ and character cost $O(\tau^{-6})$ therefore give
$$
 \ll p\tau^2 H^{1-\gamma}/Y + \sqrt p\,\tau^{-6}Y^{10}
 \ll p^{1-\theta_*}\tau^{14/11} H^{10(1-\gamma)/11}
$$
per pencil. At $\tau=1$ take the constant majorant. There are at most $p^7$ good coefficient vectors, and $O(p^7)$ individual bad octics by the critical-value discriminant. This is absorbed even at the smallest shell since $1-\theta_*-14(6\theta_*/5)/11>0$. Each rational branch orbit gives $\gg p^3$ monic models by bounded stabilizer and at most $8/(p+1)$ of coordinate changes putting a branch at infinity. There are at most two constant twists, and sign preserves $W$, separability and absence of hits. Division gives the stated curve count. ∎
