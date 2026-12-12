# A short Euler product for almost all signed representations

Let $\mathscr F$ contain one copy of each inequivalent irreducible signed representation in [FIELDS.md](FIELDS.md) arising at $p$. The number of representations is $O(p^3)$ by the coefficient box. Each accounts for a bounded number of polynomials. Let $H=\log p$, $\sigma_0=1+1/H$, and fix
$$
 B_0=40000000,\quad A_0=10000000000,\quad X_0=H^{A_0}.
$$
Only sufficiently large $p$ with $X_0<p$ need be considered. All constants in this argument are effective. They are far too large for a practical threshold.

**Lemma.** Outside $O(p^{1/10})$ representations in $\mathscr F$ we have, for the minimal order and its polarized count,
$$
 \boxed{L\gg p^3 W/(\log\log p)^3}.
$$
The estimate uses actual Galois representations. It allows their splitting fields to intersect. [pcc:unverified]

## 1. A Gram estimate

For $\rho\in\mathscr F$, put $t_\rho(q)=\operatorname{Tr}\rho(\mathrm{Frob}_q)$ for primes unramified in its normal closure, zero otherwise. These are real and bounded by three. Set $a_\rho(n)=\mu^2(n)\prod_{q\mid n}t_\rho(q)$, where $\mu$ is the Möbius function. For $N\ge p^{B_0}$ use the vectors
$$
 v_\rho(n)=a_\rho(n)e^{-n/(2N)},\qquad n\ge1.
$$
We claim for any finitely supported $c$
$$
 \sum_{\rho\in\mathscr F} |\langle c,v_\rho\rangle|^2
 \ll N(1+\log N)^8\sum_n |c(n)|^2 .
 \tag{1}
$$

The diagonal norm squared is at most $\sum_n d_9(n)e^{-n/N}\ll N(1+\log N)^8$ by the elementary divisor sum. For distinct $\rho,\rho'$ the Dirichlet series of the unsmoothed inner product is
$$
 \prod_q\big(1+t_\rho(q)t_{\rho'}(q)q^{-s}\big)
 =L(s,\rho\otimes\rho')\,D(s).
$$
The tensor representation is a signed permutation action on nine coordinate pairs. For each orbit it is induced from the sign character on the stabilizer of one basis line. A trivial stabilizer **character** would supply an invariant vector by induction. But the representations are irreducible, self-dual and inequivalent, so there is no invariant. Consequently each summand gives a nontrivial quadratic Hecke function over an intermediate field of degree at most nine by Artin formalism. This argument uses the common compositum group. Taking a product group without verifying disjointness could give a wrong answer. The diagonal has a trivial constituent and has already been separated.

Here are uniform bounds to justify the contour shift.

* For $\Re s\ge3/4$ the correction $D(s)$ is holomorphic. At every jointly unramified prime the local factor is the displayed linear polynomial times the tensor inverse Euler polynomial, with first-order terms cancelling. The product of the $1+O(q^{-3/2})$ factors is bounded in absolute value. At the remaining primes the inverse Euler polynomials on inertia invariants have size at most $(1+q^{-3/4})^9$. These primes divide the two field discriminants with product at most $p^{20}$. Their correction is $\ll p$ effectively, since for large $q$ each factor is at most $q^{1/20}$ and the remaining finite product is absolute.
* For each quadratic character over a stabilizer field $E$, let $E'$ be its quadratic extension inside the compositum. The conductor in the completed Hecke function is $|d_E|N\mathfrak f=|d_{E'}|/|d_E|$ by the quadratic conductor-discriminant identity. It is at most $p^{600000}$ by [the discriminant bound](RESIDUE.md). On $\Re s=5/4$ the Euler product is bounded by $\zeta(5/4)^9$. On $\Re s=-1/4$ the functional equation and gamma ratios give $\ll p^{600000}(1+|\Im s|)^{10}$, even allowing the conductor to the first power. The nontrivial finite-order Hecke functions are entire of finite order. The strip bound follows by Phragmén–Lindelöf after dividing by $(s+2)^{10}$. These estimates use only the classical functional equation, with gamma arguments shifted by the real parities. In particular they do not use a lower bound on any Hecke value.
* There are at most nine summands. Thus the product including $D$ is $\ll p^{6000000}(1+|\Im s|)^{100}$ on $3/4\le\Re s\le5/4$. Mellin inversion of $e^{-n/N}$ and shifting from $5/4$ to $3/4$ give an off-diagonal inner product $\ll p^{6000000}N^{3/4}$ by the exponential decay of $\Gamma(s)$. No division by a possibly vanishing Euler polynomial is needed.

The absolute off-diagonal row sum is $\ll p^{6000003}N^{3/4}\ll N$. Bounding the operator norm of the Gram matrix by the largest absolute row sum and using duality proves (1).

## 2. Amplifying a large signed prime sum

Take a dyadic block $X<q\le2X$ starting at $X_0$ and ending no later than $2p$, with $X<p$. Write
$$
 S_\rho=\sum_{X<q\le2X}t_\rho(q) q^{-\sigma_0},
 \quad k=\left\lceil\frac{B_0 H}{\log(2X)}\right\rceil,
 \quad N=(2X)^k .
$$
Thus $p^{B_0}\le N\le 2p^{B_0+1}$ and $k\log X\le(B_0+1)H$. We will bound the number with $|S_\rho|\ge(\log X)^{-2}$.

For real summands $u_q$ with sum $S\ne0$, let $R_2=\sum |u_q|^2/|S|^2$. If $k^2R_2\le1/16$, the ordered distinct-index sum differs from $S^k$ by at most $|S|^k/2$. Indeed after normalizing $z_q=u_q/S$,
$$
 \prod_q(1+z_q T)=e^T
 \exp\left(\sum_{j\ge2}(-1)^{j+1}T^j\sum_q z_q^j/j\right).
$$
We have $|\sum z_q^j|\le R_2^{j/2}$ for $j\ge2$. Extract degree $k$ and multiply by $k!$. Bounding $k!/(k-i)!\le k^i$ shows the absolute error from one is at most
$$
 \exp\left(\sum_{j\ge2}(k\sqrt{R_2})^j/j\right)-1
 \le e^{1/24}-1<1/2 .
$$
This handles signs without estimating collisions by a power of the absolute first moment. In our large-sum case $\sum |u_q|^2\ll1/X$ and $k^2(\log X)^4/X=o(1)$ uniformly, since $X\ge H^{A_0}$.

Use (1) with $c(n)=k!n^{-\sigma_0}e^{n/(2N)}$ on products of $k$ distinct block primes and zero elsewhere. Its pairing is exactly the ordered distinct-index sum. Since $n\le N$ on this support,
$$
 \sum_n|c(n)|^2\le e\,k!\left(\sum_{X<q\le2X}q^{-2\sigma_0}\right)^k
 \le e\,k!(2/X)^k .
$$
Consequently the number of large sums is
$$
 \ll (1+\log N)^8\, k!\,4^k(\log X)^{4k}
$$
after cancellation of $X^k$. The factorial is essential. For all sufficiently large $p$, $\log(4k)\le2\log\log X$ since $k\le 1+B_0 H$ and $\log X\ge A_0\log H$. Hence the last three factors together are at most
$$
 \exp(6k\log\log X)
 \le p^{6(B_0+1)/A_0}.
$$
Here $\log\log X\le\log H$ and $k\le(B_0+1)H/(A_0\log H)$. The exponent is below $0.025$. Summing $O(H)$ blocks and absorbing the fixed logarithms gives $O(p^{1/10})$ exceptions, with effective constants.

## 3. Restoring all local factors

For every remaining representation the sum of block errors is $O(1)$ since the logarithms of the block endpoints increase by $\log 2$. The sum of all higher prime powers in the logarithm is bounded absolutely by $O(\sum_q q^{-2})$. The tail after the last full block is bounded by
$$
 3\sum_{q>p}q^{-1-1/H}\ll 1
$$
by the elementary prime counting upper bound and partial summation, substituting $v=(\log t)/H$ in the integral. This tail estimate would fail with the same constant if one used all integers in place of primes.

The large primes in $\mathcal B$ from [the local comparison](RESIDUE.md) can be inserted or removed at bounded total cost in the logarithm. Indeed $\sum_{q\in\mathcal B,\ q>X_0}1/q\ll H/X_0$. This covers ramification, indices and any difference between the zero convention for $t_\rho$ and the actual ramified factor. All factors above $X_0$ in the corrected relative product therefore have a product bounded below by a positive absolute constant.

At primes up to $X_0$ each replaced or unreplaced factor is at least $(1+1/q)^{-3}$. Mertens' product estimate gives
$$
 \prod_{q\le X_0}(1+1/q)^{-3}\gg (\log X_0)^{-3}
 =A_0^{-3}(\log\log p)^{-3}.
$$
Together with the local comparison this proves the lemma. ∎

The three log-log powers come from the worst possible sign on all three degree-one factors at the small primes. This proof gives no matching lower bound on the frequency of that event. Averaging the small-prime factors over the already sparse missed family is a separate issue.
