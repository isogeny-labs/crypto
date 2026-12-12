# Effective comparison for a relative residue

Use the [field notation](FIELDS.md). Assume $\rho_K$ is irreducible. Write $H=\log p$, $\sigma_0=1+1/H$ and
$$
 \mathcal L(s)=L(s,\rho_K)=\zeta_K(s)/\zeta_k(s).
$$
This is the nontrivial quadratic Hecke function over $k$. The ratio at one is the ratio of residues. We prove
$$
 \boxed{\mathcal L(1)\asymp\mathcal L(\sigma_0)}
$$
with effective absolute constants. We specify deliberately loose constants so that no uniformity near small field discriminants is implicit. [pcc:unverified]

## 1. Bounds for discriminants

The polynomial discriminant of a Weil sextic is $O(p^{15})$, but the smaller discriminant of $R=\mathbf Z[\pi,p/\pi]$ is $O(p^9)$ by the free quadratic basis over $B=\mathbf Z[\pi+p/\pi]$. Indeed $|\operatorname{disc}R|=(\operatorname{disc}B)^2 N(4p-w^2)$, $w=\pi+p/\pi$, and the two factors before squaring and multiplying are each $O(p^3)$. Thus $|d_K|\le p^{10}$ for large $p$ with an effective threshold. The same holds for $k$.

The compositum $U$ of any two normal closures has degree $n\le48^2=2304$. It is unramified outside primes dividing the two field discriminants, since unramified local extensions remain unramified under conjugation and compositum. At a ramified prime $q$ the local different exponent is at most $e-1+e v_q(e)$ with $e$ the ramification index, by the Eisenstein derivative bound after the unramified part. Hence $v_q(d_U)\le n(1+\log_2 n)\le13n$. It follows that $|d_U|\le p^{600000}$, since $13\cdot2304\cdot20<600000$. This covers a single closure too. Subfield discriminants are bounded by the same quantity by the tower formula.

## 2. At most one zero and its character

We use the classical Hadamard product for the completed Dedekind zeta function. For a field $F$ as above and real $1<s\le2$ it gives, with nontrivial zeros counted with multiplicity,
$$
 \sum_\omega \Re\frac1{s-\omega}
 =\frac1{s-1}+\frac1s+\tfrac12\log|d_F|
   +\frac{\gamma'_F}{\gamma_F}(s)+\frac{\zeta'_F}{\zeta_F}(s).
$$
Here $\gamma_F$ is the archimedean factor excluding the discriminant. This follows by logarithmic differentiation after multiplication by $s(s-1)$ and use of the functional equation to cancel the real constant. The real-part sum converges. The gamma term is bounded effectively in these degrees by the digamma function on fixed compact intervals. The last term is nonpositive by the Euler product.

Take $a=10^{-8}$ and $s=1+a/H$. For all large $p$ the right side is at most $1.01 H/a$ using the discriminant bound. A zero with $|1-\omega|\le a/(10H)$ contributes at least $(H/a)/(1.1)^2$ since $\Re\omega\le1$. Thus there is at most one such zero, counted with multiplicity. It is real and simple if present. The same disk works for all these fields regardless of how small their discriminants are.

Here is the character argument for the Galois field $M$. For a point $s_*$ in this disk other than one put
$$
 \Theta=\sum_{\psi\in\mathrm{Irr}(G)}
   \operatorname{ord}_{s_*}L(s,\psi)\,\psi .
$$
Orders are integers by Brauer meromorphic continuation. By the regular representation $\Theta(1)=\operatorname{ord}_{s_*}\zeta_M(s)\in\{0,1\}$. On every cyclic subgroup $C$, the inner product of the restriction with a linear character $\lambda$ equals the order at $s_*$ of its induced Artin function. This follows from Frobenius reciprocity and Artin induction formalism. That function is a finite-order Hecke function over $M^C$, holomorphic at $s_*$ even for the trivial character since $s_*\ne1$. Thus the restriction is an actual character of degree at most one. In particular $|\Theta(g)|\le1$ for every $g$. Orthogonality forces the sum of squares of its integral coefficients to be at most one. If nonzero it must be a single positive linear character by its degree. This is the cyclic restriction argument behind exceptional-zero descent. It requires no Artin holomorphy conjecture.

It follows that the irreducible degree-three factor $\mathcal L$ has order zero throughout this punctured disk. At one the two zeta poles cancel with nonzero ratio. No ineffective estimate on a possible real zero of another factor has entered.

## 3. Moving the point of evaluation

In the difference of the two zeta logarithmic derivatives for $K$ and $k$ the pole terms cancel. Zeros inside the small disk also cancel with multiplicity by the preceding paragraph. For a remaining zero $\omega$ and $1<s\le\sigma_0$,
$$
 |s-\omega|\ge|1-\omega|\ge a/(10H),
 \quad |\sigma_0-\omega|\le(1+10/a)|s-\omega|.
$$
Since $s-\Re\omega\le\sigma_0-\Re\omega$, the real part of the reciprocal at $s$ is at most $(1+10/a)^2$ times that at $\sigma_0$. The complete positive sum for either field there is $O(H)$ by the same zeta identity. The discriminant and gamma terms are $O(H)$ too. Thus $|(\log\mathcal L)'(s)|\ll H$ uniformly, with a computable constant. Integration over length $1/H$ gives the boxed comparison. This remains valid when both zeta functions have the same very close zero.

The analytic inputs here are the completed zeta functional equation and product, Artin formalism and Brauer induction, and the classical continuation and functional equation for finite-order Hecke functions. See also Stark, *Some effective cases of the Brauer–Siegel theorem*, Invent. Math. 23 (1974), for the exceptional-zero method. The disk and comparison above use only the displayed estimates.

## 4. Local factors in arbitrary orders

For a local order $S_q$ write $u_q(S)$ for the additive proportion of units, equivalently the fraction of units modulo $q$. The order class-number formula by extension of invertible classes gives
$$
 h(S)=h(\mathcal O_F)\,
 \frac{[\mathcal O_F:S]}{[\mathcal O_F^\times:S^\times]}
 \prod_q\frac{u_q(\mathcal O_F)}{u_q(S)} .
$$
Indeed the kernel of extension is the product of the local unit quotients modulo global maximal units. Taking additive volumes gives each local index. This deals with every prime of the index, including wild ramification.

For the two maximal orders $u_q(\mathcal O_K)/u_q(\mathcal O_k)=1/\mathcal L_q(1)$ by the local zeta factors. For the two possibly nonmaximal orders set $A_q=u_q(B)/u_q(R)$. Reduce the free quadratic algebra $R=B[X]/(X^2-wX+p)$ over each residue field of $B/qB$, of size $Q$. Reduction modulo the radical loses only a nilpotent ideal after extension, hence preserves the unit fraction. Over that residue field the quadratic algebra has unit fraction $(1-1/Q)^2$, $1-1/Q^2$ or $1-1/Q$ according as it splits, is inert or has a double root. The contribution to $A_q$ is respectively
$$
 (1-1/Q)^{-1},\quad(1+1/Q)^{-1},\quad 1 .
$$
There are at most three residue factors, so $A_q\ge(1+1/q)^{-3}$. This calculation includes characteristic two and nonreduced residue algebras.

Let $\mathcal B$ be the primes dividing either order index or $d_K$. The product of their distinct primes is $p^{O(1)}$ or smaller by Section 1. The [polarized comparison](AUDIT.md) and analytic class-number formula now give
$$
 L\gg p^3 W\, \mathcal L(\sigma_0)
 \prod_{q\in\mathcal B}\frac{A_q}{\mathcal L_q(1)}.
$$
At a maximal prime the correction is exactly one. For every $q$ the local logarithmic derivative on $[1,\sigma_0]$ is $O((\log q)/q)$ by the three eigenvalues of modulus at most one on inertia invariants. Thus replacing every denominator in this product by $\mathcal L_q(\sigma_0)$ costs only an absolute constant, since $\sum_{q\in\mathcal B}\log q\ll H$.

**Pointwise fallback.** The resulting product has factors $A_q$ on $\mathcal B$ and $\mathcal L_q(\sigma_0)$ elsewhere. The latter are at least $(1+q^{-\sigma_0})^{-3}$ by the Euler factors. At the former primes replacing $q^{-1}$ by $q^{-\sigma_0}$ costs a bounded factor in aggregate by the same derivative estimate. Comparison with $\zeta(\sigma_0)^{-3}$ gives $L\gg p^3 W/(\log p)^3$ uniformly on the retained family. This alone gives a four-logarithm result. [AVERAGE.md](AVERAGE.md) improves it by excluding a further sparse set.
