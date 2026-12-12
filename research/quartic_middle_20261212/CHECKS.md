# Review and exact replication

The [design and digest](https://github.com/isogeny-labs/crypto/blob/548e6f87ee96455d1c62ea35bb356285b9899f46/research/quartic_middle_20261212/MODEL.md) were frozen before measurements. The isolated fifteen-directory replay passed on 64-bit Linux with rustc 1.100.0. [pcc:unverified]

Run `sh replay.sh` here with rustc, a POSIX shell, sha256sum and diff. The script checks the manifests, builds in a fresh temporary directory with warnings denied and overflow checks enabled and diffs the transcripts. The complete regression also uses awk, cmp and sed. Use [#7950 at 711dd63d](https://github.com/isogeny-labs/crypto/blob/711dd63d1876ed7369e5df58c75fd753626cd335/research/quartic_inertia_20261212/CHECKS.md) and the thirteen predecessor directories its chain pins. Separate checkouts may be needed while reviews are pending.

~~~sh
sh replay.sh ../quartic_inertia_20261212 ../quartic_faces_20261212 \
  ../quartic_lefschetz_20261212 ../quartic_torelli_20261212 \
  ../quartic_rotations_20261212 ../quartic_flags_20261212 \
  ../quartic_selberg_20261212 ../quartic_residue_20261212 \
  ../quartic_angles_20261212 ../quartic_tilt_20261212 \
  ../quartic_lines_20261212 ../quartic_sieve_20261212 \
  ../quartic_density_20261212 ../quartic_polarized_20261212
~~~

## Synthetic controls

All new examples are deterministic. [matrix.rs](matrix.rs) contains integer matrix operations and modular rank by elimination. The local and motion examples use both 101 and 1009. Agreement in these two characteristics is a finite control only.

**Local algebra.** [local.rs](local.rs) uses the ordinary alternating torus cochain complex for commuting generators $T_i$ and the subcomplex in which the summand for $I$ is the image of $\prod_{i\in I}(T_i-1)$. It generates each source image in the ambient space, then computes the differential rank on those generators. For separate nontrivial Jordan factors the ordinary prediction is the binomial vector by Künneth, since kernel and cokernel each have dimension one per factor. In the image version each one-variable map onto its image is surjective. The [results](local.txt) agree on all fourteen choices per characteristic, as well as a sign and a three-cycle control. Repeating a single length-three direction instead gives dimensions $(1,1,0)$ in the image model. The proof in [MIDDLE.md](MIDDLE.md) uses an external product argument on the independent locus and a separate rank bound elsewhere. It does not infer a general intersection complex formula from the test.

**Punctures.** [motion.rs](motion.rs) uses the permutations $i\mapsto k-i$ on $n$ indices with angular matrices
$$
 \begin{pmatrix}-1&k\\0&1\end{pmatrix},\qquad k=0,1 .
$$
Write $x,y$ for these involutions. The tuples are $(x,y,yx)$, $(x,y,y,x)$ and $(x,y,y,x,y,y)$. Direct elimination of the parabolic cocycle equation uses the images of the generator differences multiplied by the preceding partial products, then removes coboundaries. The second calculation uses Euler characteristic of the ordinary extension on the sphere. For rank $m$, $r$ punctures and stalk dimensions $f_i$ the middle dimension is $(r-2)m-\sum f_i+h^0+h^0_{\rm dual}$. The [transcript](motion.txt) gives zero and one in the first two cases. Six punctures give 7, 11 and 15, so the small bound relies on the ramification pattern.

**Torus.** On a square of side $n$ the two shifts are tensored with the length-three Jordan matrix $A$ and $A^2$. Direct cellular ranks on all sheets give $(1,2,1)$ at $n=2,3,5$, matching the independent calculation on the connected cover with generators $A^n,A^{2n}$. Counting that middle dimension once per sheet would give up to 50.

**Powers.** [budget.rs](budget.rs) checks every nonempty proper subset of the four gaps. Its block formula agrees with assigning nine distance factors to their largest gaps for all 24 orders. Minimum slack at excess $0.33$ is $0.015$ and at $1/3$ it is zero. The [budget](budget.txt) uses denominator $693000000000000$. The eleven margins are the volume, sampled trace, two vertical terms, three hit terms, two-center saving, box power, mesh and final width. Controls reject the earlier $1.31$ moment at this cutoff, the earlier box lower guarantee, the squared-gcd cost and angular slope $9/10$.

## Dependency review

**Finite versus angular.** [#7950's extension proof](https://github.com/isogeny-labs/crypto/blob/711dd63d1876ed7369e5df58c75fd753626cd335/research/quartic_inertia_20261212/WEIGHTS.md) works with finite permutation systems and local finite quotient charts. An algebraic tensor may have infinite unipotent inertia. The replacement in [COMPARISON.md](COMPARISON.md) uses finite reductions at each precision and stratum-by-stratum constructions. In [#7950's moving-point calculation](https://github.com/isogeny-labs/crypto/blob/711dd63d1876ed7369e5df58c75fd753626cd335/research/quartic_inertia_20261212/STRATA.md), pulling back to the elliptic double cover kills the four cusp actions but need not kill all angular motion. We retain the action on the stabilizer of each index, of rank at most $D$. The two-old-plus-motion shear has a two-by-two minor $-z^2$ in the first and third coordinates, so rank one requires $z=0$. Its three directions remain independent whether the moving flag is at an internal vertex or an end. For three arbitrary even seams, the empty trivalent center gives a signed relation and the three squares span the symmetric two-plane matrices. These are distinct cases in the proof. The previous finite comparison via the relative component cover has a prime-to-$p$ component action since the punctured total space surjects on the base fundamental group and the action is a quotient of the joint finite permutation action. Here the complex calculation on the partial compactification avoids requiring that conclusion for varying algebraic direct images.

**Angular kernel.** In [#7950](https://github.com/isogeny-labs/crypto/blob/711dd63d1876ed7369e5df58c75fd753626cd335/research/quartic_inertia_20261212/ANGLES.md) the coefficient Jacobian on the torus is $(2\pi)^3W$. Thus its flat moment of excess $1/10$ follows already from the old coefficient moment at $1.31$. For strip width $\delta=\tau^{7/10}$ the shifted frequency lines cost at most seven growing dimension factors and $O(1/\delta)$ indices. The residual neighborhood measure at radius $h$ costs $O(\tau^{21/10}+\tau^2 h^3/\delta^2+h^5)$. Cubing the convolution gives tail multiplier $O((\sqrt\tau/h)^6)$, summable at the inner scale for all three terms. The normalized central-even majorant therefore has mean $O(\tau^{21/10})$ and absolute character cost $O(\tau^{-21/5})$. Uniformity in $D$ is needed for this cost.

**Arithmetic inputs.** We retain [the incidence and mass proofs collected in #7943](https://github.com/isogeny-labs/crypto/blob/749e80298a3b70a5a5404e7edaaa1eeddbc6b4df/research/quartic_torelli_20261212/INPUTS.md). At a simple hit the two distinct reciprocal summands lift by Hensel, so invertibility does not require maximality elsewhere at the prime. Selection of a theta branch on an arc precedes reduction to first order. The mixed derivative obstruction uses division by a simple elliptic zero. Successive self-dual lattice moves realize the composite rotation with a full column modulo $p$. The octic norm degree after multiplicity removal is at most $27(\ell^{12}-\ell^6)/(\ell^6-\ell^5)$. Dividing by at least $(p-1)|\mathrm{PGL}_2(\mathbf F_p)|/8!$ binary forms per orbit and allowing the two twists gives the uniform $O(\ell^6p^4)$ incidence cost. For effective mass, the free quadratic order over the monogenic real order gives discriminant ratio $p^6W^2$. The imaginary-quadratic exclusion costs $O(p^{3/2})$ and amplification $O(p^{1/10})$. Cancellation of possible common close zeros and the reciprocal local factors through $H^{10^{10}}$ including conductor corrections at two give the lower bound with $(\log H)^3$ loss, without a Siegel lower bound. No explicit practical threshold is claimed.

## Sources and limitations

* [Beilinson, Bernstein and Deligne, *Faisceaux pervers*, Astérisque 100](https://www.numdam.org/item/AST_1982__100__1_0/), especially Proposition 2.1.11 on successive ordinary truncations, §5.3 on intermediate extension, strictness and geometric semisimplicity, and Corollary 5.4.3 on preservation of weights. See also [de Cataldo–Migliorini, arXiv 0712.0349v2](https://arxiv.org/pdf/0712.0349), §2.7 and Theorems 3.1.5–6, on the support conditions, proper pushforward and purity. These were consulted directly.
* [Brendle–Margalit–Putman, Proposition 2.1](https://arxiv.org/pdf/1211.4018) and [Hain, Theorem 3.2](https://arxiv.org/pdf/alg-geom/9512001) were checked for the seven-strand disk quotient and degree-one lattice vanishing used by the inherited residue argument.

The internal KB was unavailable. The standard comparison, purity, weight, compactification and arithmetic results cited here and in the pinned packages are inputs. The finite calculations do not prove these theorems, the new geometric argument or the asymptotic bound. No formal verification or priority claim is made.
