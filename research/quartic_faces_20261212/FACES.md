# Saving two powers per distinct prime

Let $j:X=M_{0,8}\to\bar X=\overline M_{0,8}$ and let $V$ be as in [#7944](https://github.com/isogeny-labs/crypto/blob/20d2f3625cb383554fe9a5b13502ea9c5e78c077/research/quartic_lefschetz_20261212/INERTIA.md), now allowing up to **26** distinct primes. At $5<q\le p^{1/22}$ use $e_q=1$ or 2 copies of the permutation module on projective lines in symplectic dimension six. Tensor all factors with a central-even algebraic angular module of dimension $D$. With characteristic-zero coefficients, for $i=1,2$,
$$
 \boxed{\displaystyle \dim H^i(X_{\overline{\mathbf F}_p},V)
       \ll D\prod_q q^{5e_q-2}=:B.}
 \tag{1}
$$
The same holds for duals and ordering twists. We prove this for the entire cohomology groups, with no smoothness assumption on a compactification of the line covers. [pcc:unverified]

By [the comparison and descent review](https://github.com/isogeny-labs/crypto/blob/20d2f3625cb383554fe9a5b13502ea9c5e78c077/research/quartic_lefschetz_20261212/REVIEW.md) it suffices to bound dimensions over the complex numbers. Characteristic-zero scalar extension is harmless. The finite modules are permutation modules, the algebraic modules come from integral homology or its dual, and we can compute ranks over a splitting field. We use ordinary Betti cohomology with local coefficients in the proof.

## 1. Two even edges

Call a split even if both sides have even numbers of labels. Its meridian acts by a squared primitive transvection up to a simultaneous sign, as in [the one-edge proof](https://github.com/isogeny-labs/crypto/blob/20d2f3625cb383554fe9a5b13502ea9c5e78c077/research/quartic_lefschetz_20261212/INERTIA.md). Choose any two distinct even edges of the same tree and smooth the other nodes for the topological description. On the marked sphere the two disjoint separating circles cut off two end disks and leave a middle annulus. Both disks contain positive even numbers of marks. The middle has an even number as well, positive since otherwise the splits would be identical. This works also for nested clusters by choosing the two end disks on the sphere.

Each region therefore has connected double cover. Over each seam are two circles. Cut along just one of the two lifts at each seam. The other lifts still connect all three pieces. The two chosen circles have disjoint representatives and generate a primitive rank-two isotropic sublattice. Indeed paths in the connected cut surface joining corresponding banks give dual cycles with intersection matrix the identity. Thus their directions stay independent at **every** prime. In particular one need not deduce independence of vanishing cycles just from distinct labels.

Write $n_j=(q^j-1)/(q-1)$. The two commuting transvections generate $\mathbf F_q^2$ at odd $q$, with the two separate parameters. In an element with $s$ nonzero parameters the nilpotent part has rank $s$ and square zero, so only the eigenvalue one occurs and the fixed-line count is $n_{6-s}$. Burnside gives
$$
 q^{-2}\left(n_6^e+2(q-1)n_5^e+(q-1)^2n_4^e\right)
 \ll q^{5e-2},\qquad e=1,2 .
 \tag{2}
$$
In particular the two copies at a repeated prime move together. The cyclic parameters across distinct primes separate by Chinese remaindering.

At a stratum with $k$ edges the stalk of $R^b j_*V$ is $H^b(\mathbf Z^k,V)$ by the node charts. Decompose the finite module by the simultaneous characters of the two meridians. On any nontrivial joint character at least one generator minus identity is invertible after tensoring with the angular factor, since its angular action is unipotent. The common lift sign disappears by central parity. All other meridians preserve the decomposition, so the torus complex on such a summand is acyclic. On the trivial part sum the exterior cochain dimensions, obtaining at most $2^k D$ times the number of joint orbits. By (2) this is $O(B)$, uniformly since there are at most 26 primes.

## 2. What remains after affine vanishing

Put $K=(Rj_*V)|_{\partial\bar X}$. The triangle for extension by zero computes $H^i(X,V)$ as boundary hypercohomology for $i=1,2$, since $H_c^a(X,V)=0$ for $a<5$. The stratum for a labelled tree of $k$ internal edges is a product of $M_{0,v}$ for its valences $v$, smooth affine of dimension $5-k$. There is no label stabilizer on this space. The cohomology sheaves of $K$ restrict to local systems by simple normal crossings. In dimension $m$ compact hypercohomology vanishes below $m$ and in degree $m$ is canonically the compact cohomology in that degree of $\mathcal H^0 K$. This follows by affine vanishing and ordinary truncation, since the positive truncation starts contributing in degree $m+1$. Compact cohomology on each fixed stratum is bounded by constant times rank by duality and a finite CW model.

If there are $r$ even edges, at most $2r$ vertices can have odd valence. Indeed a vertex not incident to any even edge partitions eight into odd parts. Hence
$$
 8+2k\ge4(k+1)-2r,\qquad r\ge k-2.
$$
All strata of dimension at most one therefore satisfy the two-edge bound. A two-dimensional stratum with only one even edge realizes equality. The endpoints of this edge are trivalent, and the other two vertices have valence four. Contracting the even edge gives three four-valent vertices joined by two odd edges. Conversely at any such parent each direction accounts for an odd number of marks, so each of the three resolutions of each vertex creates an even split. There are nine such faces and each has a unique all-odd parent.

For detail on the differential, discard the open union of strata of dimension at least four. This leaves degrees one and two unchanged by successive compact support sequences. In the remaining closed skeleton the union of dimensions at most one costs $O(B)$ in either degree by the previous bounds. It remains to bound compact cohomology on the open union $U$ of dimensions two and three. In degree one it vanishes. Write $Z$ for its closed two-dimensional part and $S$ for its open three-dimensional part. In degree two the compact support sequence identifies the answer with the kernel of
$$
 \delta:H_c^2(Z,L|_Z)\longrightarrow H_c^3(S,L|_S),
 \qquad L=\mathcal H^0 K .
 \tag{3}
$$
Indeed $H_c^2(S,K)=0$ and the natural map $L\to K$ is an isomorphism on the two indicated cohomology groups, compatibly with the connecting map. This is the first adjacent-stratum map. We use no degeneration assertion.

Drop from the domain the two-or-more-even summands at a cost at most their dimension $O(B)$, by projecting the kernel to those summands. Project the target to all-odd parents, which can only increase the remaining kernel. For such a parent $T$, its closure in $U$ is $T$ with its nine faces. Restrict (3) to this closed subspace by proper pullback. On the open strata this projects onto $T$, and on the closed strata it projects to its nine faces. This follows from naturality of the localization triangle for the induced open and closed partition. Hence the projected calculation is a direct sum over parents.

## 3. The actual sheaf and map on a parent

Let $C=M_{0,4}=\mathbf P^1\setminus\{0,1,\infty\}$. The labelled gluing map gives the stratum closure in the stable compactification as $(\mathbf P^1)^3$, with $T=C^3$. Indeed the two specified nodes are uniquely distinguished by their splits and cutting them is inverse to gluing, also in families on the corresponding intersection of boundary divisors. In $U$ only the points with at most one cusp coordinate remain. Call this space $P$ and let $u:T\to P$. Then
$$
 L|_P \simeq u_*(L|_T).
 \tag{4}
$$
The adjunction map is an isomorphism on stalks. At a face use local parameters for the two old nodes and the extra node. On the left are simultaneous invariants under the three local meridians. On the right one first takes invariants of the two old meridians and then invariants around the remaining puncture. The map is the identity on these subspaces by restricting locally constant sections. This explains why there is no replacement by a sum of unrelated boundary fibers.

Here is a description of $L|_T$ including the marking ambiguity. The double cover at each four-valent vertex is a torus branched at its four special points. Each old node has odd split. Its lifted seam is connected and separating. Capping the three pieces identifies integral homology of the smoothed surface with the orthogonal sum of the three rank-two homologies. To see the splitting, glue along separating boundary circles one at a time. The connecting graph is a tree and boundary classes die on capping. A turn about an odd seam lifts to a half turn on the covering annulus with the deck involution on one side and identity on the other, up to overall deck transformation. Indeed the annulus covers with degree two, so the twist angle at its inner boundary is divided by two. On capped homology the action changes signs on the blocks on one side. The two such changes and overall sign generate the independent block signs (root the tree and take successive subtree differences). Overall sign already acts trivially. Thus the old inertia invariants are invariant under all block signs.

Moving the four marked points of any component transports the corresponding capped branched cover, uniquely up to its deck transformation. More explicitly, trivialize small disks at the nodes along a path and glue the complement covers by the annuli. Changes of the disk framings contribute seam twists, and the choices of lifts on the complements differ by block signs. Both disappear on these invariants. Components are distinguished by labelled flags. Consequently on $L|_T$ the action is induced by the three separate four-point monodromies on the sign-invariant summand. Choosing an ordering of flags and the family $y^2=x(x-1)(x-t)$ on each factor gives actual lifts. This uses no finite cover of the base whose degree might grow with level.

This local system is semisimple and a sum of external products $E_1\boxtimes E_2\boxtimes E_3$. For clarity, the loops at zero and one in each four-point factor act up to signs by squares of transvections about lifts of adjacent intervals. The lifts intersect once by their single common branch point in a local square-root coordinate. Squaring the loops removes signs, and fourth powers of these two transvections generate the two elementary parameter groups modulo the product of the odd primes by Chinese remaindering. They generate the product of the finite $\mathrm{SL}_2$ groups. Powers killing the finite action remain Zariski dense in algebraic $\mathrm{SL}_2$ by the two unipotent subgroups. Thus for each independent factor the simultaneous image has Zariski closure the product of the algebraic group and the finite image. The tensor representation and its block-sign invariants are semisimple by reductivity and characteristic zero. Irreducibles of the three-factor product are external products. Equivalently take the restriction first to the three independent block groups, then the block-sign summand.

For one external summand write
$$
 A_i=\bigoplus_{c=0,1,\infty} E_i^{I_c},\qquad
 B_i=H_c^1(C,E_i),\qquad
 f_i:A_i\longrightarrow B_i
$$
for the connecting map on $\mathbf P^1$ with ordinary direct image across the cusps. The kernel is $H^0(C,E_i)$ by localization, since $H_c^0(C,E_i)=0$. Put $a_i=\dim A_i$, $b_i=\dim B_i$, $h_i=\dim\ker f_i$.

By (4), Künneth and compact support localization, the map into $B_1\otimes B_2\otimes B_3$ from the three groups of faces is the sum of $f_i$ tensored with identities on the other two $B_j$, up to the ordering signs. Indeed for one group take the open subset $\mathbf P^1\times C\times C$ with that coordinate first, and extend by zero into $P$. The induced map of triangles is identity on $T$ and includes exactly that group on the closed part. There the direct image sheaf is the corresponding one-factor direct image times the two remaining systems by stalks. Only degree one from each open factor can contribute in the indicated degrees. Changing the coordinate order introduces only the Koszul signs, harmless by multiplying domain summands by signs.

Split each $B_i$ into the image and a complement. In the resulting tensor decomposition an image in $s$ directions gives $s-1$ redundancies for $s\ge1$, bounded by the number of pairs among those directions. The kernel dimension is therefore at most
$$
 \sum_i h_i\prod_{j\ne i} b_j
 +\sum_{i<j}a_i a_j b_k,\qquad k\notin\{i,j\}.
 \tag{5}
$$
This includes overlap among three images. Summing just the individual kernels need not be valid.

## 4. Bounding both terms

Use $b_i\ll\operatorname{rank}E_i$ from the fixed punctured line. Sum (5) over the external decomposition with multiplicities.

* The pair terms are bounded by a constant times the sum over pairs of cusps on two different factors of the joint invariant ranks on $L|_T$. These are independent transvections in two orthogonal blocks, up to block signs acting trivially. Formula (2) applies on the full tensor space as an upper bound, since invariants in the summand embed there. The angular factor costs at most $D$, either by the eigenspace argument or by choosing one vector per orbit.
* The individual terms cost at most a constant times the ranks invariant under one full factor on $L|_T$. For this use the sign-free subgroup generated by the squared loops above. On finite labels it contains the product of block $\mathrm{SL}_2(\mathbf F_q)$ actions. On any orbit an invariant angular-valued section is determined by one vector, irrespective of the stabilizer action. For a single prime this group acts on a plane fixing a four-space pointwise. The identity fixes $n_6$ lines. The $O(q^2)$ nonidentity matrices with eigenvalue one fix $n_5$ lines (trace two gives the count by solving the determinant equation). All other matrices fix at most $n_4+q+1$ lines since a fixed line with nonzero four-space projection must have eigenvalue one. Dividing the fixed-tuple sum by $q(q^2-1)$ gives
$$
 O(q^{5e-3}+q^{4e-1}+q^{3e})=O(q^{5e-2})
$$
for $e=1,2$. Across primes the orbit counts multiply.

There are only finitely many labelled parents. Both parts of (5) cost $O(B)$, proving (1). ∎
