# A single angular estimate down to the two-center range

The notation and both tests are in [README.md](README.md). Put $H=\log p$. For
$$
 p^{-77/500}\le\tau\le1
$$
the number of ground-field genus-three hyperelliptic curve classes with separable integral Frobenius polynomial, no hit and $W\le\tau$ is
$$
 \boxed{\ll p^{5-3/22} H\,\tau^{21/20}.}
 \tag{1}
$$
At one the mass restriction may be dropped. The power of $\tau$ exceeds one, which allows division by the class mass all the way to the lower endpoint. [pcc:unverified]

## Trace on the five-dimensional base

On an ordering twist $X_\sigma$ of $M_{0,8}$, let $X_q$ count Frobenius-stable lines on six-dimensional $q$-torsion. Let $Z=\prod X_q^{e_q}$, $e_q=1,2$, on at most 28 distinct primes $5<q\le p^{1/22}$. Let $\chi_\lambda$ be a central-even irreducible symplectic character of dimension $D$, evaluated at normalized compact Frobenius $g$. The empty product and the trivial character are allowed. Write $\nu(Z)$ for the average on the product of uniform multiplier-$p$ cosets. Then
$$
 \sum_{x\in X_\sigma(\mathbf F_p)}\chi_\lambda(g_x)Z(x)
 =\mathbf1_{\lambda=0}p^5\nu(Z)
 +O\left(D\left[p^4\prod q^{4e_q-1}
                 +p^{7/2}\prod q^{5e_q}\right]\right).
 \tag{2}
$$

Use [the original top-degree proof](https://github.com/isogeny-labs/crypto/blob/749e80298a3b70a5a5404e7edaaa1eeddbc6b4df/research/quartic_torelli_20261212/TRACE.md). The full complex ordered monodromy in the affine frame is the level-two symplectic lattice. Even transvection parameters and Chinese remaindering give independent finite groups. The finite kernel is Zariski dense in the algebraic symplectic group by using parameters divisible by twice the product. Hence there are no invariants for nontrivial angular type, also over the finite field by comparison. In trivial angular type the full finite-product invariant subspace is contained in the geometric invariant space and the dimensions agree. The averaging projector therefore gives the exact coset term. Arithmetic torsion Frobenius has multiplier $p$ and the line traces are unchanged by inversion. Use geometric Frobenius on first cohomology for the algebraic factor.

Before normalization the coefficient has weight $u=|\lambda|$. Apply [the low-degree result](MIDDLE.md) to the **dual**, with $w=-u$. By duality compact degree nine has weight $8+u$ and compact degree eight has at most that weight. The two weight-$8+u$ contributions cost $O(D\prod q^{4e_q-1})$ in dimension. All remaining errors have weights at most $7+u$ by integrality of the weights and Deligne's upper bound for compact cohomology. These systems come from finite covers and tensor powers of the degree-one curve system, with the algebraic irreducible obtained by a characteristic-zero summand. The [fixed-space comparison](COMPARISON.md), duality and a fixed finite CW model bound total dimensions by a constant times rank, $O(D\prod q^{5e_q})$. Divide the traces by $p^{u/2}$ to obtain (2).

A permutation twist splits over a finite extension, preserving weights and dimensions. The unique normalized projective change has two double-cover lifts differing by the deck sign, invisible on our coefficients. The genus-zero form splits over the finite field. A rational unordered branch orbit contributes on at least one twist by choosing an ordering, and a fixed twisted point determines at most one such orbit. Twice the sum over all $8!$ twists thus suffices for nonnegative sign-invariant statistics, allowing both constant twists. This covers nonsplit branch polynomials and extra automorphisms.

## Fourteen primes

Use the square of [#7950](https://github.com/isogeny-labs/crypto/blob/711dd63d1876ed7369e5df58c75fd753626cd335/research/quartic_inertia_20261212/TRACE.md) with the new scale
$$
 Y=p^{3/22}\tau^{7/8}.
$$
The minimum exponent of $Y$ in $p$ is $3/22-539/4000=71/44000>0$. Take squarefree products $N\in[Y/2,Y]$ of fourteen primes with exponents in $Y$ in $[0.069,0.073]$. The maximum prime exponent in $p$ is at most $219/22000<1/100$. Thus all primes exceed five eventually and fit both lists.

Write $M$ for the number of products. To see $M\asymp Y/H$, take thirteen distinct primes in the inner exponent band $1/14\pm1/10000$. At product $v$ the completing prime has exponent within $13/10000+O(1/\log Y)$ of $1/14$, hence inside the band. The prime theorem gives $\gg Y/(vH)$ choices after excluding repetitions. The initial reciprocal sum is bounded below by partial summation, repetitions have vanishing reciprocal weight and multiplicity is bounded by $14!$. Leaving one prime for last gives $O(Y/(dH))$ multiples for any proper divisor $d$ of any member, including one. Indeed the full band reciprocal sum is bounded. The sum of reciprocals of all possible proper divisors is bounded by summing powers zero through thirteen of that same bound. Distinct members do not divide one another. Consequently
$$
 \sum_{N\ne N'}(N,N')\ll\sum_{d\ \mathrm{proper}}d(M/d)^2\ll M^2,
 \qquad \sum_N N\asymp MY\asymp M^2H .
$$

Identify products with prime sets. Extend $X_q$ and $s_q=1-X_q$ multiplicatively. The nonnegative square is
$$
 P=M^{-2}\sum_I X_I^2\left(\sum_{N\supseteq I}s_{N\setminus I}\right)^2,
$$
over subsets of members including the empty set. Summing the unsquared expressions with one factor $X_I$ gives $M$ since $s_q+X_q=1$. On a miss every band prime with $X_q>0$ divides the nonzero sextic discriminant. A self-paired eigenvalue has even multiplicity by the symplectic pairing of generalized eigenspaces, and a simple rational eigenvalue otherwise yields a hit. The discriminant is $O(p^{15})$ and the band has a fixed positive lower power, so only boundedly many restored terms can be nonzero. Cauchy gives $P\gg1$.

The coset moments of $X_q$ are one and three by the orbits on lines and ordered pairs (equal, distinct perpendicular, nonperpendicular), each preserved by similitudes. Unequal products leave a centered singleton. On equal products each prime contributes either three or two, giving $\nu(P)=5^{14}/M$.

For every ordered pair the absolute coefficient sum after expansion is bounded by a fixed constant, including the shared subsets. Dropping occurrences of a prime only decreases the upper costs. The first product of (2) is at most
$$
 (NN')^3(N,N')
$$
since an overlapping prime costs $q^7$. The second is at most $(NN')^5$. Thus the respective averaged costs are $O(Y^6H)$ and $O(Y^{10})$.

## Character summation

Use [#7950's positive central-even majorant](https://github.com/isogeny-labs/crypto/blob/711dd63d1876ed7369e5df58c75fd753626cd335/research/quartic_inertia_20261212/ANGLES.md). Its Haar mean is $O(\tau^{21/10})$ and its sum of absolute coefficients weighted by character dimensions is $O(\tau^{-21/5})$. The review in [CHECKS.md](CHECKS.md) records the second-moment and strip bounds. At one use the constant one. Multiply by $P$, sum using the ordering rule and take the exact mean before the absolute errors. The resulting curve count is
$$
 \ll p^5H\tau^{21/10}/Y
 +p^4 H\tau^{-21/5}Y^6
 +p^{7/2}\tau^{-21/5}Y^{10}.
$$

| Term | Power of $p$ | Power of $\tau$ |
|---|---:|---:|
| Mean | $5-3/22$ | $49/40$ |
| Weight eight after normalization | $5-3/22-1/22$ | $21/20$ |
| Lower weights | $5-3/22$ | $91/20$ |

All three imply (1). This removes the loss from splitting the angular and unrestricted estimates in #7950. ∎
