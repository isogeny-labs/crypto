# Bounding the multiplicity after taking invariants

Here $S$ and $P$ are the products of single and repeated primes. Use the radical $H_q$ and elliptic group $G_q=\mathrm{SL}(W)$ of [PARENT.md](PARENT.md), with $\dim W=2$. All modules have characteristic zero. The old labels are the orbits under the two diagonal shears, so a simultaneous Heisenberg action on two lines must use the **same** parameters. We prove the two estimates used for the filled families. [pcc:unverified]

## Elementary ranks

On one line write $(c,w,f)$ for the components in $A,W,A^*$. If $f=0$ there are $O(q^3)$ lines. Otherwise normalize $f$ to a fixed representative of its projective direction. For $m$ nonzero coordinates in $f$, there are $q^2$ choices of $w$ and $q^{2-m}$ choices left for $c$ after taking old orbits. The $m=1$ directions have only two possibilities. Thus the old rank at a single prime is $O(q^3)$, sufficient for both estimates.

For pairs we distinguish the rank of the matrix whose columns are $f_1,f_2$ from the two lines.

* Rank zero gives $O(q^6)$ even before old orbits.
* With exactly one nonzero column the zero-column line is unchanged by the old group, so the preceding single-line estimate on the other line actually gives $O(q^6)$.
* For two proportional nonzero columns normalize to the same vector $f$. If its support has size $m$ there are $q^4$ choices of the two $w_i$ and $q^{4-m}$ choices of the two $c_i$ modulo old orbits. Summing the $O(q)$ full-support and two exceptional directions gives $O(q^7)$. The difference $w_1-w_2$ is radical invariant and elliptic equivariant. The zero difference costs only $O(q^5)$. The nonzero choices form a transitive set of size $q^2-1$ under the elliptic group. Thus on taking base invariants only $O(q^5)$ labels need be charged here as well. For the separate count of radical orbits alone, translations take $w_1$ to any desired vector for fixed $f$, giving the same $q^2$ gain without the elliptic action.

For independent columns normalize each by its own projective direction. There are $O(q^2)$ choices of directions. Fix also the alternating pairing of the normalized vectors, with $q$ choices. Each such set of old labels is a copy of $H_q$ with the left regular action. Indeed the translations change $(w_1,w_2)$ freely and transitively since the columns are independent. With the $w_i$ fixed, the variations of the $c_i$ preserving the pairing are exactly the symmetric maps applied to the two independent columns, by the single alternating constraint on a two-by-two matrix. Modulo the old diagonal shears this leaves a free transitive central action. Choose as origin a label with $w_1=w_2=0$, fixed by $G_q$. Thus $G_q$ acts by the specified automorphisms of the regular set. In particular the radical orbit count here is $O(q^3)$.

This proves the required $O(S^3 P^6)$ bound for the number of radical orbits by multiplication. For nonzero central sectors the independent case still needs analysis.

## Regular sets under the elliptic group

On one regular set the center-trivial part is the regular module of $W\oplus W$ with its natural $G_q$ action. Fourier transform gives one-dimensional translation characters. Their indices form $O(q)$ elliptic orbits, by identifying $W^*$ with $W$ and classifying a pair of vectors by rank, ratio in rank one and determinant in rank two. Only one index per orbit needs to be charged for base invariants.

For a nontrivial central character $\psi$, on $V_\psi=\mathbf C[W]$ use
$$
 (u,v,z)e_s=\psi(z+[v,s])e_{s+u},\qquad g e_s=e_{gs}\quad(g\in G_q).
$$
The multiplication law and conjugation are immediate from the pairing. The $q^4$ operators at $z=0$ are a basis of $\operatorname{End}(V_\psi)$ since the shifts have disjoint matrix diagonals and the multipliers on each diagonal form a Fourier basis. Thus the corresponding central part of the group algebra identifies equivariantly with
$$
 V_\psi\otimes V_\psi^* .
$$
Left radical motion acts only on the first factor. The elliptic group acts on both, with the second factor a permutation module on $W$ having just two orbits. This uses the actual linear action preserving the two translation spaces. No choice of projective lifts of a Weil representation is needed.

## Simultaneous primes and base transport

The base group projects onto the product of the $G_q$. To make explicit why the savings multiply, first group all nonzero proportional differences and all center-trivial Fourier indices at independent primes into joint orbits. These indices specify sub-local systems on a fixed fiber since the fiber motion is radical. They are permuted by base transport. Invariants of a sum over one orbit inject by evaluation on one index into invariants for its stabilizer. The index orbits are products and the stabilizer still surjects onto every **joint product** of the other elliptic groups. This follows by prescribing the identity in the indexed coordinates.

Next fix the nontrivial characters at the remaining independent primes, say those in $J$. On the representative summand the fiber degree-two space has the form
$$
 B_0\otimes\bigotimes_{q\in J} V_{\psi_q}^* .
$$
Indeed all multiplicity factors here are pulled back from the base by the elliptic quotient, so they factor out of fiber cohomology with the indicated transport. The other factors, including the actions on the spaces $V_{\psi_q}$, are absorbed into $B_0$. For the fixed fiber topology the dimension of $B_0$ costs at most a constant times its remaining coefficient rank. No semisimplicity of its base action is required. The tensor of the displayed permutation factors has $2^{|J|}$ orbits under the stabilizer. Invariant vectors are determined by their $B_0$-values on orbit representatives, costing at most $2^{|J|}\dim B_0$.

One may keep the other prime coordinates unsplit when taking this bound, projecting to prescribed central sectors by equivariant summands and summing their ranks. Equivalently split them first, since all central characters are fixed by base motion. The sum of dimensions over disjoint index choices is additive. Consequently the local charges for an independent repeated prime are at most
$$
 O(q^3)\left(O(q)+(q-1)\,2q^2\right)=O(q^6).
$$
The first factor counts directions and pairing. The two terms inside account respectively for trivial and nontrivial local central character, regardless of what happens at the other primes. Combining with the other ranks above proves the base invariant bound $O(S^3P^6)$. The number of primes is bounded by thirty. ∎
