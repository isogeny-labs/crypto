# Absolute simplicity and the ground-field sign

Fix one [constructed polynomial](README.md) $F$ and put $K=\mathbf Q(\pi)$ for a root $\pi$. We use that $F$ is ordinary, is irreducible of degree six, has nonzero trace $-a$, and reduces to $\Phi_9$ modulo two. The following argument also applies outside the coefficient box when these hypotheses are known independently.

## 1. No power loses degree

Since $\Phi_9$ is separable irreducible of degree six over $\mathbf F_2$, the discriminant of the power basis is odd. Thus two is unramified and inert in $K$, with residue field $\mathbf F_{64}$ in which $\pi$ reduces to an element of order nine.

Suppose that $E=\mathbf Q(\pi^n)$ is a proper subfield for some $n\ge1$. Complex conjugation restricts to $K$ and $E$ since $\overline\pi=p/\pi$. A real $\pi^n$ would imply $\pi^{2n}=p^n$, contradicting the ordinary valuations 0 and 1. Thus conjugation acts nontrivially on $E$, whose degree must be even and divide six. Consequently $E$ is imaginary quadratic and $[K:E]=3$.

Write $\beta=\operatorname{Tr}_{K/E}(\pi)$. This is nonzero since its rational trace is $-a\ne0$. Each conjugate of $\pi$ over $E$ has the same nth power, so $\beta/\pi$ is a sum of three nth roots of unity. Hence $\pi$ belongs to the compositum of $E$ and a cyclotomic field. This compositum is abelian over $\mathbf Q$, so $K/\mathbf Q$ is Galois and abelian. This conclusion uses the nonzero trace before assuming the relative extension is Galois.

Let $\sigma$ generate the group of order three over $E$. Inertness and absence of ramification identify the Galois group of $K$ with the residue-field group at two. The reduction of $\sigma$ therefore acts by the fourth or sixteenth power. The root of unity $\zeta=\sigma(\pi)/\pi$ has reduction of order three, since $4-1$ and $16-1$ each have gcd three with nine. Reduction on roots of unity of odd order is injective at two: a root of odd order $d$ congruent to one but unequal to one would give $1+z+\cdots+z^{d-1}=0$ reducing to $d=1$ modulo two. Thus the odd part of the order of $\zeta$ is three. If four divided its order, $K$ would contain the twelfth cyclotomic field of degree four, impossible in degree six. Hence $\zeta$ has order three or six.

The automorphism $\sigma$ fixes $\zeta$ because its order is three and the automorphism group of either cyclic root group has order two. Applying $\sigma$ three times to $\pi$ gives $\zeta^3=1$, so $\zeta$ is a primitive cube root. Now $\beta=\pi(1+\zeta+\zeta^2)=0$, a contradiction.

Therefore $\mathbf Q(\pi^n)=K$ for every $n$. The six conjugate nth powers remain distinct and form an irreducible Frobenius polynomial over every finite extension. A proper abelian subvariety over the algebraic closure would be defined over some finite extension, forcing a factorization there. This proves absolute simplicity.

**Trace control.** Over the field of size 5 the polynomial $T^6+T^3+125$ has the same mod-two pattern and is ordinary. Its real cubic has the required signs, and its value at one is the prime 127. Its roots have just two distinct cubes, the roots of $Y^2+Y+125$. The variety over the cubic extension is isogenous to a cube of an ordinary elliptic curve by Honda–Tate. Dropping the trace hypothesis can therefore change the conclusion.

## 2. Principal polarization and exclusion of the hyperelliptic locus

We use Howe's odd-dimensional ordinary isogeny-class theorem: an ordinary isogeny class of odd dimension over a finite field contains a principally polarized abelian variety over that field. Here the dimension is three and ordinarity follows from the Newton polygon. Choose such a representative $(A,\lambda)$ in the class. This is an existence statement within the class, with no claim about all its members or polarizations.

Over the algebraic closure absolute simplicity implies geometric indecomposability as a polarized variety. The classical dimension-three Jacobian theorem identifies every indecomposable principally polarized abelian threefold over an algebraically closed field with the canonically polarized Jacobian of a smooth genus-three curve. We use this in odd characteristic.

We next work over the ground field. Strong Torelli gives descent of the geometric curve to a curve $C/\mathbf F_p$ and identifies the polarized variety with its Jacobian up to a quadratic twist by $[-1]$. To see the sign, choose a geometric polarized identification and transport the Frobenius descent datum to the Jacobian. Each polarized isomorphism between the conjugate Jacobians is induced by a curve isomorphism up to a sign. For a hyperelliptic curve the involution induces $[-1]$ and the sign is absorbed. Otherwise the curve isomorphism and sign are unique, so the cocycle identity separates into curve descent data and a character into $\{\pm1\}$. These data factor through a finite extension and give effective descent of the curve. Equivalently this is Serre's arithmetic Torelli theorem.

A genus-three hyperelliptic curve in odd characteristic has eight geometric branch points. Its geometric two-torsion is the space of even subsets of these points modulo complementation. Galois acts through their permutations. No element of $S_8$ has order divisible by nine, since the least common multiple of cycle lengths would require a cycle of length divisible by nine. On $A[2]$, however, Frobenius has characteristic polynomial $\Phi_9$ over $\mathbf F_2$ and acts with order nine. This polynomial is independent of the chosen representative, by reducing the common integral characteristic polynomial of the 2-adic Tate module. A sign twist acts identically on two-torsion. Therefore $C$ cannot be hyperelliptic. Its canonical system gives a smooth plane quartic over $\mathbf F_p$.

## 3. What descends and what remains open

The sign character is trivial or the unique nontrivial quadratic character of the finite field. Accordingly the monic Frobenius polynomial of $J(C)$ is $F(T)$ or $F(-T)$, since the dimension of the Tate module is even. The orders are

$$
r=F(1)=p^3+1+(p^2+1)a+(p+1)b+c,
$$
$$
r'=F(-1)=p^3+1-(p^2+1)a+(p+1)b-c.
$$

In the frozen family $a$ is even and positive, hence at least two. The bounds $b\le13p/8$ and $|c|\le p^{3/2}/8$ give $r'<p^3<r$ for sufficiently large $p$. The sign can be read off from an actual curve's point count, $p+1+a$ in the first case and $p+1-a$ in the second. Over the quadratic extension the two Frobenius polynomials become identical after squaring the roots, and the group order there is $rr'$. Neither that extension nor the common two-torsion action certifies the required prime order over the original field.

There is a further unconditional count. For each constructed pair choose one principal polarization and descended quartic as above. Two choices from **different** pairs cannot produce the same field and Jacobian polynomial. For fixed field, the unordered sets $\{F(T),F(-T)\}$ are disjoint across the family, since all original $a$ are positive. Thus at least $\Omega(R^{4/3}/(\log R)^2)$ distinct field and plane-quartic Jacobian polynomial pairs occur **up to the choice of sign**. Their orders remain in the block for sufficiently large $R$ by the interior field window and Weil bounds. We do not count the opposite-sign orders as prime.

For application of L7 to the prescribed prime orders, it would suffice that more than $R^{5/4}$ constructed pairs by a factor tending to infinity admit some principal polarization with trivial sign. This may use any representative in each isogeny class. A nontrivial sign on a particular representative does not exclude a different polarized representative with trivial sign. The present proof does not establish a frequency for the two signs. The [finite witnesses](CHECKS.md) illustrate how the sign is observable with actual curve data.

## Geometric inputs

* E. W. Howe, *Principally polarized ordinary abelian varieties over finite fields*, Transactions of the American Mathematical Society **347** (1995), 2361–2401. Used for existence of a principally polarized representative in odd dimension.
* F. Oort and K. Ueno, *Principally polarized abelian varieties of dimension two or three are Jacobian varieties*, Journal of the Faculty of Science, University of Tokyo, Sect. IA Math. **20** (1973), 377–381. The indecomposable case is used over the algebraic closure.
* Strong Torelli and the arithmetic descent result of Serre, as presented in G. Lachaud, C. Ritzenthaler and A. Zykin, *Jacobians among abelian threefolds: a formula of Klein and a question of Serre*, Mathematical Research Letters **17** (2010), 323–333. The sign dichotomy is stated above with its hypotheses.
* Standard hyperelliptic two-torsion description. Differences of ramification points generate the two-torsion, and complementary even subsets define the same class by the ramification divisor relation. Only the resulting permutation action is used.
