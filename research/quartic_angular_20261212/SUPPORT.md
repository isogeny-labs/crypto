# Removing even faces before computing the odd contribution

Write $j:X=M_{0,8}\hookrightarrow Y=\overline M_{0,8}$. Use the system $F$ of [#7953](https://github.com/isogeny-labs/crypto/blob/e43341e71aec564b72ae77dd3e2da22efe3b4478/research/quartic_middle_20261212/MIDDLE.md) or its dual. Its finite part acts on
$$
 \Omega=\prod_{q\mid M}\mathbf P(\mathbf F_q^6)^{e_q},\quad d=|\Omega|,
 \qquad e_q=1,2,
$$
for a squarefree product $M$ of at most thirty primes $5<q\le p^{1/22}$. Empty products are allowed. Its algebraic part is central-even of dimension $D$ and symplectic highest weight $\lambda$. Set $N=1+|\lambda|$ with $|\lambda|$ the sum of the three partition coordinates. Write $w$ for the pure weight before normalization. We claim
$$
 \dim\operatorname{Gr}^W_{w+3}H^2(X,F)\ll Dd/M,\qquad
 \dim\operatorname{Gr}^W_{w+3}H^3(X,F)\ll Dd\,N^6 M^{-1/4}.
 \tag{1}
$$
The cost $N^6$ needs to be paid only at weight seven of the normalized compact trace. [pcc:unverified]

## A support bound for both duals

Put $K=j_{!*}(F[5])[-5]$, and $Q=\mathrm{Cone}(K\to Rj_*F)$. Work first on geometric fibers over finite fields. By [#7953, §2](https://github.com/isogeny-labs/crypto/blob/e43341e71aec564b72ae77dd3e2da22efe3b4478/research/quartic_middle_20261212/MIDDLE.md), $H^i(Y,K)$ is pure of weight $w+i$ and $H^i(Y,Q)$ has weights at least $w+i+1$. Thus (1) follows from the same respective bounds for
$$
 \dim H^2(Y,Q),\qquad \dim H^3(Y,K).
$$
This step uses strictness, including when $w$ is negative. Compute **only dimensions** on the complex fiber via [the relative comparison](https://github.com/isogeny-labs/crypto/blob/e43341e71aec564b72ae77dd3e2da22efe3b4478/research/quartic_middle_20261212/COMPARISON.md). For the cone, the map is the adjunction from the Deligne truncation construction, hence also compatible with base change. Increasing the absolute number of primes by two does not change the tame-order test. The algebraic part at finite precision still factors through a five-adic congruence quotient of the fixed similitude group. Hereafter all support and dimension arguments can take place over $\mathbf C$.

Write $E$ for the union of divisors with an even number of marks on either side of the split and $U=Y\setminus E$. On each stratum of $E$ all stalk degrees together of $K,Rj_*F,Q$ cost $O(Dd/M)$, also for the dual system. Indeed choose one even meridian. Its finite action is a squared transvection, and on the algebraic part it acts unipotently since any simultaneous sign is invisible. A nonidentity finite eigenvalue makes the meridian minus identity invertible, killing the local derived direct image by the commuting circle complex. It kills the intermediate stalk too, by adjoining this coordinate last as in [#7953, §3](https://github.com/isogeny-labs/crypto/blob/e43341e71aec564b72ae77dd3e2da22efe3b4478/research/quartic_middle_20261212/MIDDLE.md). The meridian orbit count at $q$ is
$$
 n_5^{e_q}+(n_6^{e_q}-n_5^{e_q})/q,\qquad n_i=(q^i-1)/(q-1).
$$
Chinese remaindering gives independent powers and the surviving dimension is $O(Dd/M)$. The local torus complex and the fixed-depth truncation argument of that section cost a constant times the surviving rank. No independence of different even directions is required.

A fixed stratification, duality on each smooth stratum and its finite cellular model thus bound compact hypercohomology of the restrictions to $E$ by $O(Dd/M)$. Verdier duality also bounds cohomology with support in $E$ of $K$ by the same quantity, using the **restriction of the dual middle extension** and ignoring its dimension shift. In particular
$$
 \dim H^2(Y,Q)\le O(Dd/M)+\dim H_c^2(U,Q),\qquad
 \dim H^3(Y,K)\le O(Dd/M)+\dim H^3(U,K).
$$
The different support conventions here are intentional.

## Only odd seams remain

On $U$ the old meridians are commuting involutions. Locally splitting their simultaneous eigenspaces shows that $K|_U$ is the ordinary extension $L$ in degree zero. The nontrivial characters have zero extension stalks and the trivial summands extend locally constantly. This is a local assertion about normal coordinates, allowing arbitrary motion tangent to the stratum. In particular $Q|_U$ has cohomology starting in degree one and is supported off $X$. An all-odd tree has at most two edges since every vertex has even valence at least four. Its boundary strata have dimension four or three and are affine products of marked configuration spaces. The compact support groups of their local systems vanish below their dimension. Filtering by these strata gives
$$
 H_c^2(U,Q)=0 .
$$
This controls the residues including all crossings without treating an even unipotent as a finite meridian.

For degree three, $H_c^3(X,F)=0$ by affine vanishing. Hence $H^3(U,L)$ injects into ordinary degree three on the closed union of odd divisors inside $U$. There are no triple overlaps. Pair overlaps are products $M_{0,4}^3$, and their ordinary degree **two** bounds the kernel of restriction to individual divisors by the closed-union sequence. The old signs together with the simultaneous sign supply the three independent block signs on capped homology. The remaining three motions are independent, modulo those signs.

We use the following product rule here and below. Split the finite module into external products under the finite block images. Restrict the algebraic representation to the product of the symplectic block groups and decompose by complete reducibility. Tensor these decompositions and retain the allowed central signs on the tensor. This is an external decomposition even if the two signs on the finite and algebraic modules separately are nontrivial. Each four-point block contains a pure adjacent twist whose fourth power action on the finite labels gives the transvection orbit bound above. Invariants on the full tensor have dimension at most $D$ times the number of orbits since one vector determines all values on each orbit. The same upper bound holds inside the invariant summand of the seam signs. Whenever Künneth forces degree zero on a block with such motion, summing the costs of the other factors by rank gives $O(Dd/M)$. This handles every pair overlap.

## The single odd divisor

With one seam its two capped blocks have ranks two and four. Its part inside $U$ is
$$
 C\times B,\qquad C=M_{0,4},\quad
 B=\overline M_{0,6}\setminus\{\text{even divisors}\}.
$$
On $C\times M_{0,6}$ the seam and simultaneous signs leave the subspace invariant under both block signs. The changes in framings are invisible on that subspace. At any further odd seam ordinary extension takes the next invariants, so the restriction is the external extension of the indicated products over $B$. The two factors cost a constant times rank in total cohomology by fixed constructible triangulations. Degree zero on $C$ gives the preceding saving, and $C$ has cohomological dimension one. It remains to bound the degree-two contribution on $B$, charging $H^1(C)$ by rank.

The map from this degree two to degree two on $M_{0,6}$ has kernel of size $O(Dd/M)$ after including all multiplicities. The omitted $3+3$ divisors are disjoint inside $B$. At each, split the normal sign into its two characters. The nontrivial character has zero local cohomology with support because extension by zero agrees with derived direct image. On the invariant part the support complex is the invariant local system shifted by two degrees by smooth purity. Thus only degree zero on a product of two four-point spaces occurs. The same block orbit bound applies. This argument does not assume trivial separating inertia.

Use the [level-two genus-two identification of #7957](https://github.com/isogeny-labs/crypto/blob/1beda22dba6d822c3d0669660f1268c04fdb6fdd/research/quartic_siegel_20261212/REDUCTION.md). A symplectic marking labels the six Weierstrass points via the odd theta characteristics. On the indecomposable locus of the orbifold $[\Gamma(2)\backslash\mathcal H_2]$ only the common sign remains over the ordered coarse space, and the retained **total** system is sign invariant. It is the restriction of the tensor of the finite and algebraic modules on the orbifold. The decomposable divisors are disjoint upstairs by uniqueness of the polarized splitting. Gysin bounds degree two on the open by degree two on the full orbifold and degree one on the product divisors. Passing to level four on both elliptic factors by transfer handles stabilizers and interchanges. Degree one there has a degree-zero factor, giving $O(Dd/M)$ as before.

Finally pass to torsion-free $\Gamma(4)$ by restriction and transfer. Forget the sign projection for an upper bound, since the invariant summand splits. The four-dimensional action on $\Omega$ fixes the complementary two coordinates. Every irreducible algebraic constituent on this block has highest weight size at most $|\lambda|$, by embedding the original module in a tensor power of the standard representation (duals agree symplectically). Summing [the uniform Siegel estimate](HARMONIC.md) over these constituents with their multiplicities gives $O(Dd N^6 M^{-1/4})$. The factors on the first block have already been charged by their ranks. This proves (1). ∎
