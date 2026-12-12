# Counting missed primes with projective lines

**Lemma.** Fix $0<\theta\le1/22$. Set $Y=p^\theta$ and take the primes $\ell\equiv1\bmod4$ in $[Y/2,Y]$, deleting any bounded number depending on $p$. Among smooth genus-three hyperelliptic curves over $\mathbf F_p$ with separable Frobenius polynomial over $\mathbf Q$, at most
$$
 O_\theta(p^{5-\theta}\log p)
$$
ground-field isomorphism classes have no simple nonzero Frobenius root $a$ with $a^2\ne p$ at any of these primes. Constants can also depend on the deletion bound. [pcc:unverified]

## 1. Why the line covers are tame and connected

Use $y^2=f(x)+t$, where $f$ is monic of degree eight with zero constant term. Good coefficient vectors in affine seven-space have seven simple critical points with distinct critical values. The complement has $O(p^6)$ rational vectors by the fixed-degree resultant discriminant test and the example $x^8+x$ for $p>7$. On each good pencil the smooth parameters form the projective line minus seven geometric finite punctures and infinity.

We use the [pencil monodromy proof of #7920](https://github.com/isogeny-labs/crypto/blob/bc966e44f991ceff5504cb4a8fadc78ff56439d7/research/quartic_sieve_20261212/PENCILS.md) with one modified size check. For one or two distinct primes let $G$ denote the product of the groups $\mathrm{Sp}_6(\mathbf F_\ell)$. We need $p\nmid |G|$. Indeed
$$
 |\mathrm{Sp}_6(\mathbf F_\ell)|=\ell^9(\ell^2-1)(\ell^4-1)(\ell^6-1),
$$
and each displayed factor is positive and smaller than $p$ in this range. The product for two primes may exceed $p$. The argument only needs its invertibility.

For clarity, the geometric image on **each** good pencil is $G$ for the following reasons.

1. The geometric image on the total good family surjects to each factor by the hyperelliptic monodromy theorem of Achter and Pries, *The integral monodromy of hyperelliptic and trielliptic curves*, Math. Ann. 338 (2007). The binary octic presentation has connected change-of-frame group, since the choices of coordinates on the quotient and of the degree-four line bundle frame form an extension of $\mathrm{PGL}_2$ by $\mathbf G_m$. The atlas thus preserves connected finite étale covers. Restricting to dense opens preserves the image on a smooth irreducible base. Passing from nonzero leading coefficient to monic loses at most the central sign by quadratic twisting. The image in each factor is still full by perfectness.
2. Write $G_0\subset G$ for that total geometric image. Its connected torsor over the good family compactifies by normalization over the relative projective line. The boundary is a finite étale divisor over the good coefficient open. Locally at it, strict henselization and adjoining a $|G_0|$-th root of a relative parameter kill the tame ramification by Abhyankar's lemma. Purity on the regular root chart makes the normalized pullback étale, hence split there. The original branches are quotients by subgroups of the cyclic parameter action, so are smooth over the coefficient open. Away from the boundary the morphism is already smooth. Thus the compactification is smooth and proper over that open.
3. Its fiber components form a finite étale scheme by Stein factorization. This scheme is connected by connectedness of the total space. Over any geometric coefficient vector the resulting transitive action on components commutes with the deck action of $G_0$. Removing points over the punctures preserves those components. Their $G_0$ stabilizers coincide by the commuting transitive action. The deck group acts transitively on them since each meets the same smooth torsor fiber. Consequently the image of the pencil fundamental group, a component stabilizer, is normal in $G_0$.
4. A single finite critical value has one ordinary node with connected normalization and thickness one. The Picard–Lefschetz formula gives a transvection of order $\ell$ on each factor for a generator of tame inertia. Primitivity follows from the single loop of length one in the dual graph and its monodromy pairing (SGA 7). For two primes, taking a power equal to the other prime isolates each transvection. Normality and surjectivity of the projections give all symplectic conjugates. Their powers in the prime field give all parameters. These transvections generate each symplectic group. This proves the joint assertion.

## 2. First and second moments

For a smooth rational parameter $t$, let $X_\ell(t)$ count Frobenius-invariant lines in the six-dimensional $\ell$-torsion. They are exactly the rational points over $t$ of the finite étale scheme of one-dimensional subspaces, of degree
$$
 n_\ell=1+\ell+\cdots+\ell^5.
$$
The scheme of ordered pairs over the same base counts products, including the diagonal in a square. The geometric components correspond to the following orbits.

| Fiber | Number | Reason |
| --- | ---: | --- |
| One line | 1 | Every nonzero vector extends to a symplectic basis |
| Lines at distinct primes | 1 | The geometric image is the product |
| Two lines at the same prime | 3 | Equal, distinct orthogonal, or nonorthogonal |

In the third row, independent orthogonal vectors extend to an isotropic basis and then a symplectic basis. For a nonorthogonal pair normalize the second vector so the pairing is one, then complete the hyperbolic pair. Equality and vanishing of the pairing are preserved by all similitudes. Thus each geometric component is defined over the ground field, even with nontrivial Frobenius multiplier. This avoids any assumption that all torsion frames are rational.

On a component of degree $d$, compactify by normalization. Its geometric Galois closure has order dividing $|G|$, so ramification is tame at the eight punctures. Riemann–Hurwitz gives genus at most $1+3d$. Hasse–Weil followed by removal of at most $8d$ points gives $p+O(d\sqrt p)$ rational points. Summing over the components, uniformly on every good rational pencil,
$$
 \sum_t X_\ell=p+O(Y^5\sqrt p),\quad
 \sum_t X_\ell^2=3p+O(Y^{10}\sqrt p),\quad
 \sum_t X_\ell X_r=p+O(Y^{10}\sqrt p)\quad(\ell\ne r).
$$
All sums are over smooth rational parameters, $p+O(1)$ in number. For $M\asymp_\theta Y/\log p$ retained primes by the prime number theorem in a fixed progression, we obtain
$$
 \sum_t\left(\sum_\ell (X_\ell-1)\right)^2
 \ll pM+M^2Y^{10}\sqrt p,\qquad
 \sum_t\sum_\ell X_\ell^2\ll pM .
$$
The second estimate uses $10\theta\le1/2$. All fibers enter the upper bounds, including ones with inseparable reduction or repeated eigenvalues.

## 3. The cost of large eigenspaces

On a fiber counted in the lemma the integral sextic discriminant is nonzero and $O(p^{15})$ by the Weil bound on pairwise root differences. Hence at most $C_\theta=O_\theta(1)$ primes in the band divide it. At other primes every eigenvalue is simple. The multiplier-$p$ pairing sends eigenvalues to reciprocal partners $a\leftrightarrow p/a$. The generalized eigenspace of a self-partner carries a nondegenerate alternating pairing, so its multiplicity is even. This follows by identifying the space with its multiplier-twisted dual, which pairs generalized eigenspaces only with their partners. Thus any invariant line at a good discriminant prime gives a hit.

It follows that at most $C_\theta$ of the $X_\ell$ are nonzero on a missed fiber. A single scalar matrix could contribute $n_\ell$ lines, so treating these terms as bounded would invalidate a direct deviation argument. Put $S=\sum X_\ell$.

* If $S\le M/2$, the centered square is at least $M^2/4$.
* If $S>M/2$, Cauchy's inequality gives $\sum X_\ell^2>M^2/(4C_\theta)$, taking $C_\theta\ge1$.

The two moment estimates now bound the number of missed fibers per good pencil by
$$
 O_\theta(p/M+Y^{10}\sqrt p)=O_\theta(p^{1-\theta}\log p),
$$
since $1/2+10\theta\le1-\theta$. There is no pointwise truncation of a large eigenspace.

## 4. Ground-field classes

There are at most $p^7$ good rational vectors, with at most $O(p^7)$ further monic models from the bad vectors including the free constant. This gives $O_\theta(p^{8-\theta}\log p)$ missed monic octics. Every genus-zero quotient here is a projective line over a finite field. Each rational branch orbit gives $\gg p^3$ monic octics since at most an $8/(p+1)$ fraction of projectivities place a branch at infinity and the stabilizer embeds in the permutation group on eight letters. At most two constant twists lie over each orbit. Twisting negates all the eigenvalues, preserving both separability and the hit test. Dividing proves the lemma. ∎
