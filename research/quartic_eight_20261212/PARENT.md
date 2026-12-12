# A parent with two specified pairs

Fix two disjoint pairs of marks, each on its own terminal component. The closed stratum is $D=\overline M_{0,6}$, with four branch marks and two attachment flags on the central component. For the ordinary finite extension $L$ and the products $S,P$ of single and repeated label primes of [WEIGHT.md](WEIGHT.md), we prove
$$
 \dim H^2(D,L|_D)\ll S^3 P^6 .
 \tag{1}
$$
All dimensions here can be computed over $\mathbf C$ by [the finite comparison](https://github.com/isogeny-labs/crypto/blob/711dd63d1876ed7369e5df58c75fd753626cd335/research/quartic_inertia_20261212/WEIGHTS.md). The gain is on repeated labels. [pcc:unverified]

## Restrict to the open central component

Write $a,b$ for the two primitive seam directions. They are independent by cutting along one lift per seam. The system on $M_{0,6}$ is the permutation module of old orbits, meaning orbits on line tuples by the two diagonal shears in $a,b$. Restriction of $L$ to $D$ is ordinary extension of this system over the whole compactification.

The kernel on restriction in degree two costs $O(S^2 P^6)$. On the finite normalization this follows from support duality and rational smoothness, as in [#7957](https://github.com/isogeny-labs/crypto/blob/12518584035422c982cd13371a59e8ba2e3a9382/research/quartic_siegel_20261212/REDUCTION.md). Degree two with support over the boundary counts at most the irreducible surfaces above it. For each new divisor count components by the orbits of its generic motion together with all old and new meridians.

* A third even edge can always be refined by a fourth even edge. In the path with two marks per vertex split the two marks off an internal vertex. In the star with two central marks split off that pair. In the star with empty center split a pair off the four-mark end. The fourth meridian is available by taking a loop on the three-edge stratum. The four-shear count of [FACES.md](FACES.md) applies.
* A new odd split leaves an elliptic block with four odd flags. In detail, it separates either three singles or one single with one attachment from the rest, up to switching sides. On the component with three singleton marks their adjacent intervals give the elliptic action. The two old directions lie in the symplectic complement of this plane. The orbits of two old shears together with the elliptic action cost at most those of the three diagonal directions, and we need a further gain on pairs. To see it directly, project to the complementary four-space. On a line with nonzero projection fix a representative of its projected line. The elliptic group acts on the remaining vector, with $O(1)$ orbits on one vector and $O(q)$ on two. Two independent diagonal shears in dimension four have $O(q)$ orbits on projective singles and $O(q^4)$ on pairs by Burnside (one identity, $O(q)$ rank one and the rest rank two). Pure elliptic lines add at most a constant number of orbits against one elliptic vector or another pure line. Thus even $O(q)$ and $O(q^5)$ suffice. The old shears can rescale the chosen representatives only by the projective normalization, which cannot increase this bound after selecting one projected representative per orbit.

It remains to control the **image** of proper cohomology on the open. It would cost too much to count every class on that open.

## Lifting both attachment points

Project to $C=M_{0,4}$ by forgetting the attachments. Let $E\to C$ be the double cover of the four-pointed sphere, normalized as the Legendre family with a ramification section as origin. Lifting both ordered attachments gives a degree-four étale cover of the open, namely
$$
 Z^\circ=\{(x,y)\in Z=E\times_C E:\ x,y\notin E[2],\ x\ne\pm y\}.
$$
Restriction to the cover is injective by transfer. We may take a further fixed cover of degree a power of two to remove simultaneous sign choices. More explicitly, the lifted points distinguish the two banks on the genus-one component at each node, hence orient the two seam directions up to a common deck sign. Choose that sign by comparison with the specified Legendre double cover. Equivalently take the kernel of the sign actions on the two integral directions and the possible quadratic discrepancy on the elliptic quotient. The common deck sign is invisible on labels. On a fixed elliptic fiber the Legendre curve itself stays fixed and the chosen points distinguish the banks, so no further fiber cover is needed. Any remaining common sign discrepancy comes from the base. One can also work with homology lifts modulo common sign, using the representative fixing $a,b$.

The residual symplectic space $W=\langle a,b\rangle^\perp/\langle a,b\rangle$ is the elliptic homology. This follows by cutting the two annuli and capping, or normalizing the two pairs of branches on the main component. Motions in the fiber act trivially on $W$, and the base gives elliptic monodromy surjecting onto the product of the $\mathrm{SL}_2(\mathbf F_q)$ at the label primes. The two pure adjacent twists and their fixed powers give this by Chinese remaindering. An additional sign does not affect the conclusion by taking even powers.

## The radical and the two collision divisors

At each prime split the six-space as $A\oplus W\oplus A^*$ with $A=\langle a,b\rangle$. Use the alternating form
$$
 \langle (c,w,f),(c',w',f')\rangle=c^tf'-f^tc'+[w,w'] .
$$
The subgroup fixing $A$ pointwise and acting trivially on $W$ modulo $A$ is the radical of the plane parabolic. Its center consists of the symmetric shears $c\mapsto c+Bf$. Modulo the old diagonal shears it becomes the five-dimensional Heisenberg group
$$
 H_q=\{(u,v,z):u,v\in W,\ z\in\mathbf F_q\},\qquad
 (u,v,z)(u',v',z')=(u+u',v+v',z+z'+[v,u']).
$$
Indeed $w$ changes by $u f_1+v f_2$, and $c$ changes by $([u,w],[v,w])^t+B f$ with $B_{12}=z+[u,v], B_{21}=z$ and arbitrary diagonal. Direct substitution preserves the form and gives the law. The elliptic group acts on $u,v$ in the standard way and fixes $z$. We use the product over the primes. The tensor of old orbit modules is a module for this semidirect product.

Here are topological checks on the action, independent of the finite model.

1. On the fiber move one attachment around a pair of nearby branch marks while keeping the other fixed. This preserves its lift. As in [#7950, §5](https://github.com/isogeny-labs/crypto/blob/711dd63d1876ed7369e5df58c75fd753626cd335/research/quartic_inertia_20261212/STRATA.md), the enclosing twist divided by the stationary pair twist acts by $T_{a\pm c}^2 T_c^{-2}$ modulo old twists, where $c$ caps to the cycle of the pair in $W$. In the radical quotient by the center this gives a nonzero factor $\pm2$ times that cycle in the first translation coordinate. Indeed the unbranched pair of pants gives the signed sum of the two directions. Two adjacent pairs give a basis of elliptic homology. Doing the same for $b$ gives the second coordinate. Choose the loops at a convenient configuration with the attachments outside the small branch disks and transport to the base point. Thus the fiber image projects onto all four translations. Their commutators supply the center, independently at every prime. In particular the fiber image is the full product of the $H_q$.
2. At $x=\pm y$ a meridian is the twist enclosing both attachments. The two inner directions give $a\pm b$ up to sign by the same unbranched pants relation. The twist therefore supplies a pure nonzero central shear with off-diagonal entry $\pm2$ modulo the old ones. Crossing from one choice of lift to the other reverses one bank. Both meridians generate the cyclic product of the prime centers, so any nontrivial product character is nontrivial on each.
3. At $x\in E[2]$ or $y\in E[2]$ away from crossings the projected loop is the square of an odd meridian and acts trivially. This uses the ramification of the elliptic coordinate at a branch mark.

## Filling and descent in degree two

Decompose the pulled-back system by characters $\chi$ of the product center. They are preserved because the base elliptic action fixes the center. For $\chi=1$ the projected system extends to all of $Z$. For $\chi\ne1$ it extends to
$$
 Z'=Z\setminus\{x=\pm y\}.
$$
Indeed the omitted smooth divisors to be filled have trivial meridians for the indicated summand, which suffices by normal generation of the kernel on fundamental groups. We claim the image of proper degree two on $Z^\circ$ in either summand comes from degree two on its indicated filling.

To see this, the rational map $Z\dashrightarrow D$ extends off a set of complex codimension at least two by properness and smoothness of the source. Restrict to this domain in the chosen filling. The pullback of $L|_D$ maps to the extended local system by adjunction from the projection on $Z^\circ$. The ordinary direct image of that local system from $Z^\circ$ is its lisse extension where it extends, by connected local complements. This gives the claimed factorization on cohomology after deleting the indeterminacy set. Deleting that set leaves degree two unchanged for a local system on a smooth space, by support purity on a smooth stratification (real codimension at least four). The argument applies on the fixed base cover as well.

For trivial central character, the geometric fiber of $Z$ is an elliptic square. Its higher cohomology with the finite local system costs at most a constant times the number of fiber orbits on old labels. Indeed a connected finite étale cover of a complex torus is a torus. Equivalently all nontrivial finite characters of its fundamental group have zero cohomology. The number of orbits is $O(S^3P^6)$ by the [radical calculation](LABELS.md). Leray over the fixed base gives the same upper bound in degree two.

For $\chi\ne1$ the fiber of $Z'$ is a degree-four étale cover of the product of two punctured elliptic curves via $(x,y)\mapsto(x+y,x-y)$. Its direct image on the product has zero invariants on either factor, since a small loop at the puncture lifts to meridians of the indicated diagonal, with no eigenvalue one. This direct image has finite monodromy. Decompose under the commuting finite images into external products. Künneth gives $H^0=H^1=0$ on the fiber. The family is topologically locally trivial, using local real torus markings that preserve the origin and addition. Leray thus leaves only **base invariants of fiber degree two**. Total fiber cohomology costs a constant times rank by a fixed cellular model, but it is essential to take these invariants on multiplicities before charging the cost. [LABELS.md](LABELS.md) bounds them by $O(S^3P^6)$ over all nontrivial characters together. This proves (1). ∎
