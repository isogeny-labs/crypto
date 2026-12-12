# Input audit and change of range

The proof uses [#7931 at 866ae9ff](https://github.com/isogeny-labs/crypto/tree/866ae9ff51b2e15e4f813047d0feb75b412079fd/research/quartic_angles_20261212). The earlier epsilon result does not need a correction for the new argument. Its ineffective class-number estimate is replaced here, and its weighted lemma is required over a slightly larger interval. We verify that extension below. These are written arguments without Lean verification. [pcc:unverified]

## 1. Polarization and the order formula

Use the [algebraic part of #7915](https://github.com/isogeny-labs/crypto/blob/18f1c4689577b8f14f7444e423b5d032502a44c3/research/quartic_density_20261212/MASS.md). Ordinary Honda–Tate and absolute simplicity give $[K:\mathbf Q]=6$ and $\mathbf Q(\pi^n)=K$ for all positive $n$. Every geometric endomorphism is defined over a finite extension, hence commutes with $\pi$ and descends. The Deligne module of an invertible $R$-ideal has multiplier ring $R$, the minimal possible geometric order.

For $w=\pi+\bar\pi$ the free bases $B=\mathbf Z[w]$, $R=B+B\pi$ give trace dual $\delta^{-1}R$, where $\delta=h'(w)(\pi-\bar\pi)$. A starting lattice admitting the principal trace form in the given order is necessary. Choose the sign in $\pm1/(\delta v)$ so that the required real signature of $v\in k$ has even negative parity. This uses the odd real degree. Impose congruence to one at a modulus containing the quadratic conductor and sufficiently divisible multiples of both order conductors. By approximation and reciprocity the resulting principal ray class, with all real places included, has trivial Artin image in $K/k$. A prime in that class splits and has an integral generator $v$ with the desired congruences and signature. Contraction of one prime above it gives an invertible ideal $I$ with $I\bar I=vR$. Thus the Deligne–Howe criterion gives a principal polarization. This argument uses existence of a prime, with no numerical size bound.

The norms of generators of a locally free rank-one ideal define an invertible $B$-ideal since $R_q\cap k_q=B_q$. Principal changes contribute totally positive norms. Multiplying $I$ by representatives of the kernel of $\mathrm{Pic}(R)\to\mathrm{Pic}^+(B)$ and dividing the trace parameter by the corresponding positive generator gives distinct underlying lattices by cancellation. Consequently
$$
 L\ge h(R)/h^+(B)\ge h(R)/(8h(B)).
$$

For the passage to [RESIDUE.md](RESIDUE.md) write $i_S=[\mathcal O_F:S]$ for the index of an order in its maximal order and $u_q$ for its local unit proportion. The two order class-number formulas and the analytic class-number formula give
$$
 L\gg \frac{i_R}{i_B}\sqrt{|d_K|/d_k}\,
 \mathcal L(1)
 \prod_q\frac{u_q(\mathcal O_K)u_q(B)}{u_q(R)u_q(\mathcal O_k)} .
$$
Indeed $[\mathcal O_K^\times:R^\times]\le[\mathcal O_K^\times:\mathcal O_k^\times][\mathcal O_k^\times:B^\times]$, and the first factor is bounded via $u/\bar u$ by the roots of unity in bounded degree. This controls the maximal-order regulator ratio too, with the standard doubling of complex logarithms. The archimedean factors are bounded in these degrees. The discriminant and index factor is
$$
 \sqrt{|\operatorname{disc}R|/\operatorname{disc}B}
 =\sqrt{\operatorname{disc}(h)N_{k/\mathbf Q}(4p-w^2)}
 =p^3W .
$$
No estimate of a maximal-order class number in isolation is needed.

By geometric indecomposability and the dimension-three theorem of Oort and Ueno every vertex is geometrically a smooth Jacobian. Arithmetic Torelli descends the curve up to the central sign. The hyperelliptic involution absorbs that sign for hyperelliptic Jacobians, so these determine ground-field curves. A nonhyperelliptic curve has its canonical plane model, and negation preserves $R$. The [earlier descent argument](https://github.com/isogeny-labs/crypto/blob/18f1c4689577b8f14f7444e423b5d032502a44c3/research/quartic_density_20261212/README.md) therefore applies in exactly the required sign-orbit form.

## 2. Incidence and the two boundary estimates

The neighbor map uses distinct simple reciprocal local summands even when other factors repeat, so $P$ is invertible and $P/\bar P$ has norm one. The inverse permutation uses the conjugate ratio. Multiplication by $\ell$ to the new lattice has multiplier $\ell^2$ and kernel type $(1,\ell,\ell,\ell,\ell,\ell^2)$. Thus $E\ge L-2N$.

The [geometric estimate](https://github.com/isogeny-labs/crypto/blob/18f1c4689577b8f14f7444e423b5d032502a44c3/research/quartic_density_20261212/GEOMETRY.md) in the [larger prime range](https://github.com/isogeny-labs/crypto/blob/5eabbe87e6cb523d7658cb72afa60e6d7deb41f9/research/quartic_lines_20261212/AUDIT.md) counts $O(\ell^6p^4)$ rational hyperelliptic curve classes with a geometric hyperelliptic neighbor.

* Isotropic descent and polarized duality give finite étale projections. The primitive-vector kernel description gives degree $(\ell^{12}-\ell^6)/(\ell^6-\ell^5)$. Monodromy on the smooth hyperelliptic stack modulo $\ell^2$ by Achter–Pries and transitivity give irreducibility over the closure by étale openness.
* A preserved closure would transport formal arcs at the triple elliptic product, including diagonal derivatives from compact-type smoothing. A fixed fine-level local equation with nonzero leading jet of order $m$ spreads outside finitely many characteristics. For $\ell=u^2+v^2$, a rational plane rotation with column $(u^2-v^2,2uv)/\ell$ is a composite of two normalized lattice moves by the Smith factors $1,\ell^2$ and the contragredient action on the second Tate half. The intermediate self-dual lattice defines the first quotient. The composite acts on symmetric tangents by congruence.
* Distinct rotations stay distinct through $p^{1/22}$ by cross differences of size at most $2p^{2/22}<p$. Only boundedly many have order at most $4m$. For the rest Laurent interpolation in three independent rotation powers contradicts the leading equation, since the three rotation derivatives at diagonal $(0,1,2)$ give the off-diagonal directions. Fixed Satake data, normal extension and Serre vanishing then control the degree of the norm of a target equation along the ambient source correspondence. That norm is generically nonzero on the restriction by irreducibility. The fixed equations spread by constructibility using stable reduction and compact-type gluing. Pullback to binary octics and division by $\gg p^4$ scalar and coordinate representatives, with at most two twists, give the stated bound.

The [fixed-trace estimate](https://github.com/isogeny-labs/crypto/blob/bc966e44f991ceff5504cb4a8fadc78ff56439d7/research/quartic_sieve_20261212/BOUNDARY.md) uses $\rho=27/250$ as in #7931. The Vandermonde radial and angular exponents are $18\rho<2$, $6\rho<1$ and the endpoint power is $9(1+\rho)/10<1$. The normalized squared weight has leading quartic coefficient 27 in the constant variable. Four root disks and bounded semialgebraic complexity of length superlevel sets give the uniform layer-cake rounding cost $O(p^2\sqrt t+p^{3/2})$, including at trace zero.

The [two-center cover](https://github.com/isogeny-labs/crypto/blob/9139e930614c5f2c6f11aadd15a3863b3ac7e99d/research/quartic_tilt_20261212/COVER.md) requires $p^{-1/12}\le T\le1$. Here $6\theta/5<1/12$. Flooring at $T^2$ absorbs center rounding and ensures $Q\gg pT^4\ge p^{2/3}$. The integral shear in the [box proof](https://github.com/isogeny-labs/crypto/blob/9139e930614c5f2c6f11aadd15a3863b3ac7e99d/research/quartic_tilt_20261212/BOX.md) retains the last reduced frequency and lifts the first before testing the determinant. The two last difference maps cost at most the squared gcd, and the proper-divisor estimate excludes the diagonal. The sieve uses any fixed $\eta>0$, hence also $1/2000$. The cover costs $O(p^2T^{8/9}(\log p)^5)$ as required.

## 3. Extending the weighted lemma

Let $p^{-6\theta/5}\le\tau\le1$, $Y=p^\theta\tau^{8/11}$. Then $p^{7\theta/55}\le Y\le p^\theta$ and the eligible band has $M\asymp_\theta Y/\log p$ primes. All of the following estimates are uniform in this enlarged range.

**Angles.** On the compact symplectic torus, $W$ is the product of the nine type-$C_3$ root chords. The Weyl density is $W^2/48$. The [majorant in #7931](https://github.com/isogeny-labs/crypto/blob/866ae9ff51b2e15e4f813047d0feb75b412079fd/research/quartic_angles_20261212/ANGLES.md) is twice the square of a convolution probability with a fourth-power kernel at scale $\sigma=\tau^{2/3}$. When $W$ exceeds a fixed multiple of $\tau$, reaching the enlarged set requires shifting a distance comparable to the nearest wall distance $m$, unless $m\le8\sigma$. The kernel second moment $O(\sigma^2)$ and squaring give a bound $O(\min(1,\sigma^4/m^4))$. Integrating with the wall factor $O(m^2)$ costs $O(\sigma^3)=O(\tau^2)$. The bandwidth is $O(\sigma^{-1})$. Orthogonality gives coefficient norm $O(\tau)$ in $\ell^2$, with $O(\sigma^{-3})$ characters and dimension $O(\sigma^{-9})$. Thus the dimension-weighted absolute sum is $O(\tau\sigma^{-21/2})=O(\tau^{-6})$. The stronger norm is essential to the slope used here.

**Sheaves.** On the good monic octic pencil with seven distinct simple critical values and infinity deleted, use [the joint monodromy argument](https://github.com/isogeny-labs/crypto/blob/866ae9ff51b2e15e4f813047d0feb75b412079fd/research/quartic_angles_20261212/MOMENTS.md). The total geometric family surjects on each band factor by Achter–Pries, connected change of frame, dense open restriction and perfectness after removing the scalar twist. At 5 an index at most two suffices. The finite symplectic group factors $\ell^9,\ell^{2i}-1$ for $1\le i\le3$ are each prime to $p$ and the higher 5-power kernels are 5-groups. The normalization of the geometric torsor over the relative projective line is smooth and proper by tame Kummer charts and purity. Stein factorization gives normality of the pencil image via transitive commuting actions on fiber components. The nonseparating node of thickness one gives a transvection by Picard–Lefschetz. Powering isolates distinct band primes and conjugation gives the full product. At 5 normality at every level and an infinite-order unipotent give Zariski density. Passing to a finite-index kernel preserves it by connectedness.

For the line permutation sheaves the ranks for one or two primes are $O(Y^5)$ and $O(Y^{10})$. Single lines and distinct-prime pairs are transitive. Same-prime pairs have three components, each stable under similitudes. Tensoring with a nontrivial characteristic-zero character representation gives no geometric coinvariants by density on the kernel. Its central exponent $|\lambda|$ normalizes the Frobenius trace by $p^{|\lambda|/2}$. Tameness at all eight punctures gives compactly supported first cohomology dimension at most seven times rank by the Euler characteristic formula. Deligne's weight estimate therefore costs at most a constant times the combined rank times $\sqrt p$ after normalization. Only the trivial character contributes to the top term, with the indicated orbit counts.

**Cost of a miss.** For a missed separable integral sextic only $O_\theta(1)$ band primes divide its discriminant, since $Y\ge p^{7\theta/55}$ and the absolute discriminant is $O(p^{15})$. At the other primes every invariant line gives a simple non-self-paired eigenvalue by the alternating pairing. Either the total line count is at most $M/2$ or the sum of individual squares is $\gg_\theta M^2$. Using both nonnegative statistics handles arbitrary multiplicities. For the centered square the mixed main terms cancel. Applying the majorant and dividing by $M^2$ gives a bound per pencil of
$$
 O_\theta\left(p\tau^2/M+Y^{10}\sqrt p\,\tau^{-6}\right)
 \ll_\theta p^{1-\theta}\tau^{14/11}\log p ,
$$
because $2-8/11=80/11-6$ and $1/2+10\theta\le1-\theta$. At $\tau=1$ one can simply use the constant function one to count all misses.

The $O(p^6)$ bad coefficient vectors by the critical-value resultant add $O(p^7)$ models. These are absorbed since $p^{1-\theta}\tau^{14/11}\ge p^{1-(1+84/55)\theta}$ grows. Summing over at most $p^7$ good pencils and dividing by $\gg p^3$ monic representatives per rational branch orbit, with at most two twists, gives $O_\theta(p^{5-\theta}\tau^{14/11}\log p)$ missed curve classes as used in the proof. Both $W$ and the miss property are invariant under twisting.
