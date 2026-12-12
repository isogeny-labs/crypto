# Weighted moments on a Morse pencil

Let $p$ be sufficiently large, $0<\theta\le1/22$ fixed, $p^{-9\theta/8}\le\tau\le1$. Set
$$
 Y=p^\theta\tau^{9/11}.
$$
Retain the primes $\ell\equiv1\bmod4$ in $[Y/2,Y]$ except the bounded deletions in the [incidence estimate](AUDIT.md). There are $M\asymp_\theta Y/\log p$ of them, uniformly by the prime theorem for the fixed progression, since $Y\ge p^{7\theta/88}$. In particular they exceed 5 eventually.

**Lemma.** The number of ground-field genus-three hyperelliptic curve classes whose integral Frobenius sextic is separable over $\mathbf Q$, has $W\le\tau$ and misses every prime in this band, is
$$
 \boxed{O_\theta(p^{5-\theta}\tau^{13/11}\log p)} .
$$
For $\tau=1$ we may omit the weight condition altogether. No independence between real angles and finite torsion is assumed. [pcc:unverified]

## 1. Joint geometric input

Use the smooth pencil $y^2=f(x)+t$, with $f$ monic of degree eight and zero constant coefficient. Assume $f'$ has seven simple roots with distinct critical values. The smooth parameter scheme $U$ is a projective line minus eight geometric punctures including infinity. Write $X_\ell(t)$ for the number of Frobenius-invariant lines on the six-dimensional $\ell$-torsion. Let $\mathcal P$ denote the permutation sheaf over $\overline{\mathbf Q}_5$ for one of the following finite étale sets over $U$.

| Set | Frobenius trace $Z(t)$ | Rank $d$ | Geometric orbits $b$ |
| --- | --- | ---: | ---: |
| Single point | $1$ | $1$ | 1 |
| Lines at $\ell$ | $X_\ell$ | $n_\ell$ | 1 |
| Ordered pairs at $\ell$ | $X_\ell^2$ | $n_\ell^2$ | 3 |
| Lines at $\ell,r$ with $\ell\ne r$ | $X_\ell X_r$ | $n_\ell n_r$ | 1 |

Here $n_\ell=1+\ell+\cdots+\ell^5$. All geometric orbits are Frobenius-stable. Indeed the geometric torsion image is the product of the symplectic groups for the distinct primes in the row. The three same-prime orbits are equality, independent perpendicular pairs and nonperpendicular pairs by symplectic basis completion. Similitudes preserve them separately. Inverting Frobenius leaves each permutation trace unchanged.

We also need geometric Zariski density in $\mathrm{Sp}_6$ of $\mathcal H=R^1 f_{\mathrm{fam},*}\overline{\mathbf Q}_5$ on each good pencil, where $f_{\mathrm{fam}}$ denotes the smooth projective curve family. Here are details for both statements, extending [the finite argument of #7924](https://github.com/isogeny-labs/crypto/blob/5eabbe87e6cb523d7658cb72afa60e6d7deb41f9/research/quartic_lines_20261212/LINES.md).

* Use the geometric hyperelliptic monodromy theorem of Achter and Pries, *The integral monodromy of hyperelliptic and trielliptic curves*, Math. Ann. 338 (2007), for every odd prime away from the characteristic, including the integral representation at 5. The binary octic presentation preserves the full image by the connected change-of-frame group of the projective line with its degree-four line bundle. Restricting to dense opens preserves the image by normality and irreducibility of connected finite étale covers. Separating the leading coefficient as a quadratic twist contributes at most a central sign. For each finite field factor perfectness makes the monic image full. For the 5-adic image even an index at most two suffices for density, since the full integral group is Zariski dense in the connected algebraic group. Restrict once more to the good coefficient open.
* In the total good family consider the connected geometric torsor for the image on one or two band primes, or separately modulo $5^a$ for any $a$. Its group order is prime to $p$. Indeed $|\mathrm{Sp}_6(\mathbf F_\ell)|=\ell^9\prod_{i=1}^3(\ell^{2i}-1)$ has each displayed factor smaller than $p$ for the band, and reduction at 5 has a 5-group kernel with the remaining factors fixed. This also shows that wild inertia acts trivially on all these systems, including at infinity.
* The deleted divisor over the good coefficient open is finite étale. Normalizing the relative projective line in the torsor gives a smooth proper family. Locally after strict henselization, adjoining a root of a boundary parameter of order the torsor group order kills the codimension-one ramification by tame Abhyankar. Purity over the regular root chart makes the normalized pullback étale and split. Each original branch is a quotient by a cyclic subgroup acting on the relative parameter, hence smooth. By Stein factorization the components of the geometric fibers form a connected finite étale cover of the base. Removing the points above punctures preserves them. The transitive base action commutes with deck transformations, so the deck stabilizers of all components are equal. These are conjugates of the geometric pencil image by the torsor description. Hence the pencil image is normal in the total geometric image at each finite level.
* At a finite critical value the node is nonseparating, with thickness one. Picard–Lefschetz gives a transvection with primitive vanishing cycle by the single-loop monodromy pairing (SGA 7). For distinct band primes, powering isolates each prime. Normality and the full projections give all transvection directions, and powers give all parameters over the prime field. This proves the claimed joint finite image.
* At 5, normality at all levels implies normality of the compact pencil image in the total image. The same inertia gives a nontrivial unipotent of infinite order there. The Zariski closure is normal in $\mathrm{Sp}_6$ by density. In characteristic zero a normal algebraic subgroup containing this unipotent is all of $\mathrm{Sp}_6$, by simplicity of the symplectic Lie algebra and connectedness. Equivalently use the one-parameter transvection obtained by taking the closure of powers and conjugating it. Duality between first cohomology and the Tate module does not change geometric density.
* Restriction to the kernel of any finite permutation action preserves this Zariski density. A connected algebraic group cannot be a union of finitely many translates of a proper closed subgroup. This is the only independence statement about the characteristic-zero system that is needed.

## 2. Trace and error for a single character

Use geometric Frobenius on $\mathcal H$ with multiplier $p$ at a rational parameter. Its eigenvalues divided by $\sqrt p$ give the compact class $g_t$ after semisimplification and a fixed complex embedding. For the dominant weight $\lambda=(\lambda_1,\lambda_2,\lambda_3)$ let $m=|\lambda|=\sum\lambda_i$. Use the algebraic representation of $\mathrm{GSp}_6$ extending $V_\lambda$ with central scalar $z$ acting by $z^m$. It exists by the central isogeny from $\mathbf G_m\times\mathrm{Sp}_6$, since $-I$ acts on $V_\lambda$ by $(-1)^m$. It can also be realized in tensor degree $m$ by the fundamental exterior powers and the highest-weight summand. Thus the associated sheaf is pure of weight $m$, including at all closed points, by purity of first cohomology. Its trace at $t$ is $p^{m/2}\chi_\lambda(g_t)$. We normalize the estimate after taking traces, so no half Tate twist is required.

Tensor with $\mathcal P$ and put $D=d\dim V_\lambda$. This lisse system is tame at all eight punctures. Neither arbitrary highest weights nor large permutation ranks introduce Swan terms, because wild inertia is trivial on the original representations. For $\lambda\ne0$ there are no geometric coinvariants, as is seen by restricting to the finite-index kernel above, or taking invariants in the dual. For $\lambda=0$ the coinvariants are the $b$ orbit classes and Frobenius fixes all of them. Thus compactly supported $H^2$ contributes $bp$ only for the trivial character. Compactly supported $H^0$ vanishes since the curve is connected and nonproper.

The Grothendieck–Ogg–Shafarevich formula gives $\chi_c=-6D$, hence $\dim H_c^1\le7D$. By the trace formula and Deligne's weight bound on $H_c^1$, after dividing by $p^{m/2}$,
$$
 \sum_{t\in U(\mathbf F_p)}\chi_\lambda(g_t) Z(t)
 ={\bf1}_{\lambda=0}bp+O(7d\,\dim V_\lambda\,\sqrt p).
$$
The implied constant is absolute. This uses the trace and Euler characteristic formulas for lisse sheaves on curves and Deligne, *La conjecture de Weil II*, Publ. Math. IHÉS 52 (1980), Théorème 3.3.1. Dependence on $m$ is confined to the dimension after normalization.

## 3. Weighted misses

Use $P=P_\tau$ from [the angular lemma](ANGLES.md), or $P=1$ at $\tau=1$ for the unrestricted case. Write $\mu=\mu(P)$. Summing the previous estimate over the characters, even using the weaker dimension cost, gives
$$
 \sum_t P(g_t) Z(t)=bp\mu+O(d\sqrt p\,\tau^{-7}),\qquad \mu\ll\tau^2.
$$
All smooth fibers occur here. The separation hypothesis is only needed when passing from a miss to a cost.

Expand the centered square. For distinct primes the four main terms cancel, while the same-prime main coefficient is $3-2+1=2$. Since every rank is $O(Y^{10})$,
$$
 \sum_t P(g_t)\left(\sum_\ell(X_\ell(t)-1)\right)^2
 \ll p\mu M+M^2Y^{10}\sqrt p\,\tau^{-7}.
$$
Likewise
$$
 \sum_t P(g_t)\sum_\ell X_\ell(t)^2
 \ll p\mu M+M Y^{10}\sqrt p\,\tau^{-7}.
$$

For a counted fiber the nonzero sextic discriminant has size $O(p^{15})$ by the Weil bound. Hence only $O_\theta(1)$ primes in the band can divide it. At all other primes a fixed line gives a simple eigenvalue, and that eigenvalue cannot be its own reciprocal partner under $a\mapsto p/a$ since the self-paired generalized eigenspace is symplectic of even dimension. Consequently on a miss at most $O_\theta(1)$ of the $X_\ell$ are nonzero. If their sum is at most $M/2$ the centered square costs at least $M^2/4$. Otherwise the individual squares sum to $\gg_\theta M^2$ by Cauchy on the support. This includes scalar matrices. Nonnegativity of $P$ and $P\ge1$ on the counted fibers give the pencil bound
$$
 \ll_\theta p\tau^2/M+Y^{10}\sqrt p\,\tau^{-7}
 \ll_\theta p^{1-\theta}\tau^{13/11}\log p .
$$
Indeed $2-9/11=90/11-7=13/11$ and $1/2+10\theta\le1-\theta$. With the stronger norm one can instead take slope $8/11$ and obtain $14/11$ in the last power of $\tau$.

## 4. From pencils to curves

There are at most $p^7$ good coefficient vectors. The bad locus has $O(p^6)$ rational vectors by the nonzero fixed-degree discriminant of the critical-value resultant, with $x^8+x$ an example for $p>7$. Allowing the constant term gives $O(p^7)$ bad models. This is absorbed since $p^{1-\theta}\tau^{13/11}\ge p^{1-(1+117/88)\theta}$ grows in the whole range.

Over a finite field the genus-zero quotient is split. A branch orbit yields $\gg p^3$ monic octics, since its projectivity stabilizer embeds into the permutation group of eight points and at most $8/(p+1)$ of the projectivities send a branch to infinity. There are at most two constant twists over a branch orbit. Twisting negates eigenvalues and preserves both $W$ and the miss condition. We use only these invariant conditions to divide the model count, independently of whether the majorant itself is twist invariant. This proves the lemma. ∎
