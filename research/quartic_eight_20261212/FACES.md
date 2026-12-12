# The complementary estimate from individual even strata

Use the notation of [WEIGHT.md](WEIGHT.md). We show that the part of $H^2(Y,L)$ vanishing on the odd union has dimension
$$
 \ll S^2P^7 .
 \tag{1}
$$
This estimate favors singles. [PARENT.md](PARENT.md) favors repeated labels. The geometry here also supplies the four-edge count used for boundary kernels in that argument. [pcc:unverified]

## The trees

A stratum having only even nodes and $k$ edges has dimension $5-k$. Every vertex carries an even number of marks, since cutting the incident edges partitions its complement into even sets. Empty vertices have degree at least three. For $k=3$ either all four vertices have two marks and the tree is a path or a star, or one is an empty trivalent center with end sizes $2,2,4$. For $k=4$ at least one vertex is empty. Two empty vertices would require total degree at least $3+3+1+1+1>8$. Thus there is exactly one, trivalent or four-valent, and each other vertex has two marks. In particular every triple includes two disjoint terminal pair splits. Every tree with more edges also has such splits by smoothing down to three.

## Old shear ranks

Use the integral bank-cutting calculation of [#7950](https://github.com/isogeny-labs/crypto/blob/711dd63d1876ed7369e5df58c75fd753626cd335/research/quartic_inertia_20261212/STRATA.md). With one lift of each even seam cut, if all complementary sphere regions carry marks the lifted surface stays connected via the other banks, giving a primitive independent isotropic system. At an empty vertex the two copies of its punctured sphere give the signed sum relation on the incident directions. Omitting one incident edge merges that vertex with a marked neighbor and leaves the others primitive independent. This justifies the following coordinate choices over every odd label field.

For a symmetric matrix $B$ on the isotropic directions the shear adds $Bf$ to their coordinates and fixes the rest. At rank $r$ it fixes $n_{6-r}$ projective lines with $n_j=(q^j-1)/(q-1)$. Each old direction supplies its rank-one symmetric square, with the common multiplier two invertible. The powers are independent at all primes by Chinese remaindering.

* Three independent directions give the full diagonal three-space. At rank $r$ there are $\binom3r(q-1)^r$ elements. Burnside on $e=1,2$ copies therefore costs respectively $O(q^2),O(q^7)$.
* The empty trivalent triple gives the symmetric two-space of matrices on a plane, of parameter dimension three. The resulting bound can be as large as order $q^3$ on singles since every shear has rank at most two.
* For four edges the matrices are the direct sum of a symmetric plane and a scalar in the trivalent case. In the four-valent case they are a diagonal matrix plus a multiple of the all-ones matrix after choosing signs. In each case the parameter dimension is four. There are $O(q^2)$ rank-one matrices and $O(q^3)$ matrices of rank at most two. For the direct sum use the binary determinant equation. With equal off-diagonal entries, a nonzero common entry uniquely determines the diagonals at rank one by the minors. In either case the determinant is a nonzero polynomial of degree three. Burnside gives $O(q^2),O(q^6)$ since
$$
 q^{-4}\big(n_6^e+O(q^2)n_5^e+O(q^3)n_4^e+O(q^4)n_3^e\big)
$$
has those orders. The same bound holds for every refinement with at least four even edges by retaining four.

## The empty center with a four-mark end

The stratum is $M_{0,5}$ with one moving even attachment to that end and four singleton branch marks. Its old system is the orbit system of the symmetric-plane shears. Use the relative curve calculation of [#7950, §§4–5](https://github.com/isogeny-labs/crypto/blob/711dd63d1876ed7369e5df58c75fd753626cd335/research/quartic_inertia_20261212/STRATA.md). We detail what changes in its application here.

Project to $M_{0,4}$ by forgetting the attachment. Compactify the punctured line fibers and take ordinary extension on the total family. The degree-two compact support kernel from the four omitted sections has weights at most one since it comes from their compact degree one with finite stalks. On the filled family compact support Leray in degree two leaves base degree two on components and base degree one on fiber first cohomology, since the base is an affine curve and compact degree zero of a local system vanishes. Every collision is an odd split, so cusp orders divide two. Each connected compactified fiber component has genus at most one by Riemann–Hurwitz. Its contribution therefore costs a constant times the number of components in a geometric fiber. For uniformity use the same Legendre pullback as in the cited proof. On pulling back by the double cover branched at the four sections, the normalized family is finite étale over the elliptic family. Its first direct image is the Legendre system times the finite component system by pullback on elliptic fibers. The original is a direct summand by trace, and the component count increases at most twofold. Equivalently compare the compactified family's dimensions to the fixed complex base. The argument requires only the same tame old-orbit and cusp actions, independent of the third seam relation.

Let $a$ be the seam at the four-mark end and $b$ another old seam. Write $c$ for the cycle surrounding two of the four marks. After smoothing the third old edge the three splits $a,b,c$ have four marked regions and are primitive independent. Moving the even attachment around the selected pair gives $T_{a\pm c}^2 T_c^{-2}$ modulo old twists, by the nested disk and unbranched pants computation in [#7950](https://github.com/isogeny-labs/crypto/blob/711dd63d1876ed7369e5df58c75fd753626cd335/research/quartic_inertia_20261212/STRATA.md). Together with the old symmetric plane this gives the four-dimensional family
$$
 \begin{pmatrix}x&z&t\\ z&y&0\\ t&0&0\end{pmatrix}.
$$
At rank one $t=0$ and $xy=z^2$. The determinant is $-yt^2$. Hence the four-parameter bound above applies to fiber components as well, giving $O(S^2P^6)$ in weight two.

## Filtering the complement

The localization kernel in (1) comes from compact degree two on the complement of the whole odd union. Take weight two by strictness, since the target is proper pure of weight two. Filter the complement by dimension. Strata of dimension greater than two vanish by affine vanishing, and points have no degree two. Curves cost $O(S^2P^6)$ by four-edge ranks. On surfaces with independent triples the total compact Betti number costs a constant times the old rank by fixed finite cellular comparison, so $O(S^2P^7)$. The remaining surfaces were covered by the moving-point argument. This proves (1). ∎
