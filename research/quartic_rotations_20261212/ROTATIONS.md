# Noncontainment for every odd prime below the characteristic

Over an algebraically closed field of prime characteristic $p\ge5$ let $\ell<p$ be any odd prime. In the notation of [the theta argument](THETA.md), consider the source and quotient maps $s,t:\mathcal T_\ell\to\mathcal A_3$ for polarized isogenies of multiplier $\ell^2$ with elementary divisors
$$
 (1,\ell,\ell,\ell,\ell,\ell^2).
$$
We prove that $s^{-1}(Z)$ is irreducible and its image under $t$ is not contained in $Z$. This replaces the fixed-jet interpolation and low-order deletions of [the previous incidence argument](https://github.com/isogeny-labs/crypto/blob/18f1c4689577b8f14f7444e423b5d032502a44c3/research/quartic_density_20261212/GEOMETRY.md). [pcc:unverified]

## Sheets over the hyperelliptic locus

The kernel is a maximal isotropic subgroup of the symplectic module $A[\ell^2]$. Conversely isotropic descent of the polarization gives the quotient and its principal polarization. The source map is finite étale by trivializing the prime-to-characteristic torsion. Polarized duality preserves the elementary divisor list by taking complementary divisors in reverse order, so the quotient map is finite étale too.

Given a primitive kernel vector $x$, the killed part must be the entire five-dimensional hyperplane $\ell(\bar x^\perp)$, where bars denote reduction modulo $\ell$ and multiplication by $\ell$ identifies the residue module with the killed part of the ambient module. This is forced by isotropy and the elementary divisors. Conversely adjoining $x$ to that hyperplane gives the required kernel. Each kernel contains $\ell^6-\ell^5$ primitive vectors. Therefore
$$
 d_\ell=\deg s=(\ell^{12}-\ell^6)/(\ell^6-\ell^5)
 =\ell(1+\ell+\ell^2+\ell^3+\ell^4+\ell^5).
$$
Symplectic basis completion over the local ring gives transitivity on primitive vectors.

By [Achter and Pries, Theorem 3.4 and Corollary 3.5](https://arxiv.org/pdf/math/0608038), for algebraically closed base with $2\ell$ invertible the hyperelliptic geometric monodromy on the Tate module is the full symplectic group. This includes $\ell=3$. Reduction modulo $\ell^2$ and the preceding transitivity give connectedness on the smooth hyperelliptic stack, hence irreducibility by smoothness. The image of this pullback is dense in $s^{-1}(Z)$ by openness of the base-changed étale map and density of the smooth hyperelliptic image in $Z$. This proves the required irreducibility.

## Quaternion matrices

Choose integers $a,b,c,d$ with $a^2+b^2+c^2+d^2=\ell$ by Lagrange's four-square theorem. Conjugation of pure quaternions by $(a,b,c,d)$ gives $U=N/\ell$ with
$$
 N=\begin{pmatrix}
 \ell-2(c^2+d^2)&2(bc-ad)&2(bd+ac)\\
 2(bc+ad)&\ell-2(b^2+d^2)&2(cd-ab)\\
 2(bd-ac)&2(cd+ab)&\ell-2(b^2+c^2)
 \end{pmatrix}.
$$
Thus $N^tN=\ell^2 I$, $\det N=\ell^3$ and $\operatorname{adj}N=\ell N^t$. Its content divides a power of $\ell$. If all entries were divisible by $\ell$, the diagonal identities force $b^2+c^2,b^2+d^2,c^2+d^2$ all zero modulo $\ell$. Since $\ell$ is odd this forces all four coordinates zero modulo $\ell$, impossible. Hence the content is one, the gcd of the two-row minors is $\ell$, and the Smith factors are $1,\ell,\ell^2$.

Every integer entry has magnitude at most $\ell<p$. Its zero pattern is unchanged by reduction. There cannot be just one nonzero in each column since orthogonality would make $N$ equal to $\ell$ times a signed permutation. If some column has three nonzero entries use $U$ directly. Otherwise one has exactly two. Any other column intersecting its support must share both positions, since a single nonzero product cannot sum to zero. Invertibility forces exactly one more column with that support and a singleton on the complementary row. Choose a permutation $P$ taking the two nonzero coordinates of the first chosen column to a two-entry column index and the singleton column index. The corresponding column of $UPU$ has full support: the second multiplication combines two columns with disjoint supports using nonzero coefficients. This works modulo $p$ without any size bound on the entries of $NPN$.

## Realization by two lattice moves per rotation

Use $A_0=E^3$ with the product polarization. The rational matrix $U$ acts by a polarized self-quasi-isogeny. In a common symplectic basis for the three copies of the elliptic Tate module its matrix is $\operatorname{diag}(U,U^{-t})$ since $U$ is orthogonal. The Smith calculation gives
$$
 U=L\operatorname{diag}(\ell^{-1},1,\ell)R=U_2U_1
$$
with $L,R$ unimodular and $U_1=\operatorname{diag}(\ell^{-1},1,1)R$, $U_2=L\operatorname{diag}(1,1,\ell)$. Set $g_i=\operatorname{diag}(U_i,U_i^{-t})$. Each is symplectic and $\ell g_i$ has exactly the displayed six elementary divisors.

Starting with the self-dual lattice $\Lambda$, take the successive lattices
$$
 \Lambda,\quad g_1^{-1}\Lambda,\quad (g_2g_1)^{-1}\Lambda .
$$
Multiplication by $\ell$ at each step has matrix $\ell g_i$ in the respective bases. For successive lattices $M,M'$ the subgroup $\ell^{-1}M'/M$ of the rational Tate space modulo $M$ gives the requisite kernel. It lies in the $\ell^2$-torsion and is isotropic by self-duality of $M'$, with the correct order and type. The quotient realizes $M'$ upon identifying rational Tate spaces by the isogeny divided by $\ell$. No rational endomorphism realization of the individual $g_i$ is needed. The composite and $\ell^2 U$ have the same kernel by the final lattice and the absence of any other prime in the degrees. Both pull back the polarization to $\ell^4$ times the source polarization. Identifying their targets by the induced polarized isomorphism gives the claimed normalized rotation.

## Arc contradiction

Suppose $t(s^{-1}(Z))\subset Z$. The preimage is reduced by étaleness, so the map factors through $Z$. Every formal arc in $Z$ lifts through each prescribed source kernel by étaleness over the strictly henselian base. At the end of two moves the arc is again based at $A_0$ after the identification above. Permutations of factors are polarized automorphisms and can be inserted between rotations.

The tangent transport is $D\mapsto UDU^t$ in common coordinates. Indeed an isogeny invertible in the characteristic induces isomorphisms on Lie algebras and on $H^1(\mathcal O)$, and the deformation classes are compatible by functoriality. With the principal polarization used to identify the dual factors the normalized transport acts by congruence. The multiplier cancels the square of the scalar used for normalization. In particular for $E^3$ the maps on the Lie coordinates are just the reduced scalar matrices from the rational rotation. Equivalently this is transport of the symmetric deformation of the Hodge Lagrangian by its symplectic identification. Inverse conventions give the same available rotations by taking the conjugate quaternion.

Take $G=U$ or $UPU$ with a full column $v=G e_i$ modulo $p$. The diagonal derivative $e_i e_i^t$ comes from a product arc varying only the $i$th elliptic curve, using smoothness and Kodaira–Spencer on an étale chart of the elliptic stack. This arc lies in $Z$ by compact-type gluing. The transported derivative $vv^t$ has **every** mixed entry nonzero. This contradicts [the mixed derivative lemma](THETA.md). Thus the assumed containment is impossible. ∎
