# Low cohomology via the boundary of the labelled space

Work on $X=M_{0,8}$ and use the genus-three double cover as in [#7943](https://github.com/isogeny-labs/crypto/blob/749e80298a3b70a5a5404e7edaaa1eeddbc6b4df/research/quartic_torelli_20261212/TRACE.md). For each of at most 24 distinct primes $5<q\le p^{1/22}$ take $e_q=1$ or 2 copies of the permutation module on lines of the six-dimensional symplectic space over $\mathbf F_q$. Tensor their product with a central-even algebraic angular module of dimension $D$. Call this system $V$. An empty product and the trivial angular module are allowed. Use characteristic-zero coefficients. The following bound holds also for the dual, for every ordering twist, and uniformly in the angular weight. [pcc:unverified]

$$
 \boxed{\displaystyle
 \dim H^i(X_{\overline{\mathbf F}_p},V)
 \ll D\prod_q q^{5e_q-1}\quad (i=1,2).}
 \tag{1}
$$

The improvement applies to the **whole** second cohomology. This avoids any weight comparison for singular compactifications of level covers.

## 1. Which strata matter

By [comparison](https://github.com/isogeny-labs/crypto/blob/749e80298a3b70a5a5404e7edaaa1eeddbc6b4df/research/quartic_torelli_20261212/COMPARISON.md) it is enough to prove (1) over the complex numbers. Take the usual stable compactification with inclusions $j:X\to\bar X=\overline M_{0,8}$ and $i_\partial:\partial\bar X\to\bar X$. Use the triangle
$$
 j_! V\longrightarrow Rj_*V\longrightarrow
 i_{\partial *}i_\partial^*Rj_*V\longrightarrow .
$$
The space $X$ is smooth affine of dimension five, by putting three labels at $0,1,\infty$. For any smooth complex affine variety of dimension $m$ and finite rank local system $L$, $H_c^a(L)=0$ for $a<m$ by duality and the affine CW dimension theorem (Andreotti–Frankel), equivalently Artin vanishing. Thus for $i=1,2$ both adjacent compactly supported groups of $X$ vanish, and the middle cohomology in degree $i$ is the cohomology of the boundary complex.

Filter the boundary by closed unions of strata of dimension at most $m$. The successive open differences consist of disjoint strata $S$ of stable labelled trees. For $k$ internal edges,
$$
 S=\prod_v M_{0,\mathrm{val}(v)},\qquad m=5-k .
$$
There are no residual tree automorphisms fixing every leaf. The standard stable-curve charts have one smoothing coordinate per node, giving simple normal crossings. In particular $(R^b j_*V)|_S$ is locally constant by the local product description and its stalk is the cohomology of a product of $k$ punctured disks with these coefficients.

The long exact sequences for the filtration and compact support hypercohomology on each difference bound the dimension in degree $i$ by a sum of dimensions of
$$
 H_c^a(S,(R^b j_* V)|_S),\qquad a+b=i .
$$
Each $S$ is smooth affine. Hence $a\ge m$ for any nonzero summand, and $b\ge0$. Only $m\le2$ can enter. There is no assumption of degeneration of a spectral sequence here.

If every internal edge separates the marks into odd sets, every incident direction at a vertex accounts for an odd number of the eight marks. Each valence is even and at least four. Summing gives $8+2k\ge4(k+1)$, whence $k\le2$ and $m\ge3$. Consequently every contributing stratum has an even split. This also explains why applying the same proof in degree three would lose the guarantee.

## 2. A single meridian

Choose one such edge. In a disk with the eighth mark at infinity the side avoiding infinity contains 2, 4 or 6 marks. The meridian is a full twist about their enclosing circle. One sees this by rotating the smoothing parameter once at a generic point of the boundary divisor. At crossings it is the corresponding generator of the local torus, by moving the remaining parameters off their divisors. Changes of marking conjugate the action.

The annulus around the circle lifts to two annuli mapping with degree one because the enclosed branch count is even. The covers on the two sides are connected since both have branch points. Thus the lifted circles are nonseparating, primitive in homology and homologous up to sign (together they bound one side). The base twist lifts to the product of the two twists, as one can take identity off the annuli. The other lift differs by the covering involution. On homology this gives the square of a primitive transvection up to common sign and possible inversion by orientation. Compare the disk-cover description in [Brendle–Margalit–Putman](https://arxiv.org/pdf/1211.4018) and [the integral model](https://github.com/isogeny-labs/crypto/blob/749e80298a3b70a5a5404e7edaaa1eeddbc6b4df/research/quartic_torelli_20261212/RESIDUES.md). The signs are immaterial for the given modules.

Modulo $q$ the square has nonzero parameter and order $q$. Its fixed lines lie exactly in the hyperplane perpendicular to the transvection vector. Put $n=(q^6-1)/(q-1)$ and $f=(q^5-1)/(q-1)$. On ordered $e$-tuples of lines, including repetitions, it has
$$
 o_q(e)=f^e+(n^e-f^e)/q\le 3q^{5e-1},\qquad e=1,2
$$
orbits. Indeed $n\le(7/6)q^5$ and $f\le(7/6)q^4$. The simultaneous cyclic action across distinct primes is the product of the cyclic groups by the Chinese remainder theorem. At one prime the copies move together. In particular $o_q(2)$ has order $q^9$.

An invariant in the tensor with the angular module is determined by at most one vector of dimension $D$ on each permutation orbit. Coinvariants have the same dimension by rank-nullity for the single generator. This argument even allows arbitrary invertible angular monodromy. Taking cohomology of the chosen infinite cyclic subgroup in $\mathbf Z^k$ leaves only these two spaces in degrees zero and one. The quotient $\mathbf Z^{k-1}$ acts on them, possibly nontrivially. Its exterior cochain complex bounds the sum of the stalk dimensions over $b$ by
$$
 2^k D\prod_q o_q(e_q).
$$
This is the group cohomology spectral sequence for the local torus. It accounts for the other meridians without assuming independent actions.

The fixed strata have finite CW models, so by duality their compactly supported Betti numbers with local coefficients are bounded by a constant times rank. Summing over this fixed finite set and absorbing $3^{24}$ proves (1). Only dimensions have been transported between characteristics.

## 3. The resulting trace

Let $X_q(x)$ count Frobenius-stable lines, $Z=\prod X_q^{e_q}$, and $\nu(Z)$ be its average over independent uniform multiplier-$p$ cosets. Use an irreducible angular character $\chi_\lambda$ of even central parity, normalized on the compact class $g_x$, with $D=\dim V_\lambda$. On **each** label twist $X_\sigma$ we have
$$
 \sum_{x\in X_\sigma(\mathbf F_p)}\chi_\lambda(g_x) Z(x)
 ={\bf1}_{\lambda=0}p^5\nu(Z)
 +O\left(D\left[p^4\prod_q q^{5e_q-1}
                +p^{7/2}\prod_q q^{5e_q}\right]\right).
 \tag{2}
$$
Indeed use [the reviewed degree-ten term and odd-cluster purity](REVIEW.md). Before division by $p^{|\lambda|/2}$ the weight in compact degree nine is $8+|\lambda|$, and at most that in degree eight. By duality (1) bounds their dimensions. In compact degrees at most seven use Deligne's weight bound and the fixed CW bound for the full rank. Twisting changes neither geometric dimensions nor weights, since the label permutation dies over a finite extension. The permutation characters take identical values on inverses. This proves (2). ∎
