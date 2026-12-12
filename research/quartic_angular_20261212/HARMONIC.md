# A uniform estimate for homogeneous coefficients

Use $G=\mathrm{Sp}_4(\mathbf R)$, $K=U(2)$, $\Gamma=\mathrm{Sp}_4(\mathbf Z)$, $\Gamma(4)$ its principal subgroup and the labels $\Omega$ of [SUPPORT.md](SUPPORT.md) with the action fixing a complementary plane. For an irreducible algebraic representation $E$ of $G$ of dimension $r$ and partition size at most $N-1$ we prove
$$
 \dim H^2(\Gamma(4),\mathbf C[\Omega]\otimes E)
 \ll r d N^6 M^{-1/4}.
 \tag{1}
$$
The constant is independent of $E$. If $N>M$ or $M$ is bounded, the fixed cellular rank bound suffices. Thus take $N\le M$ and $M$ large. [pcc:unverified]

## Boundary and interior

Compute on the possibly disconnected sheet cover with coefficient $E$. The [Borel–Serre argument of #7957](https://github.com/isogeny-labs/crypto/blob/1beda22dba6d822c3d0669660f1268c04fdb6fdd/research/quartic_siegel_20261212/REDUCTION.md) costs $O(rd/M)$ on its boundary. Indeed each radical lattice has $O(d/M)$ orbits by a transvection. On each connected nilmanifold fiber the action on $E$ has a filtration of length $r$ with trivial one-dimensional quotients by unipotence. Its Betti sum therefore costs at most $r$ times the uniform trivial-coefficient bound from Nomizu. The Levi bases are fixed and compact support costs a constant times rank in the face filtration.

The remaining image of compact supports is bounded by the dimension of square-integrable harmonic forms with the metric below. The proof by pairing in [#7957](https://github.com/isogeny-labs/crypto/blob/1beda22dba6d822c3d0669660f1268c04fdb6fdd/research/quartic_siegel_20261212/REDUCTION.md) uses compactly supported forms of the **dual flat system** in complementary degree. Integration of their wedge against an $L^2$ limit of exact forms still vanishes. The complete-manifold Hilbert complex applies here since the zero-order algebraic terms are bounded for each representation. Explicitly minimal and maximal extensions agree by distance cutoffs with gradient tending to zero and local smooth approximation. Uniformity in $N$ is needed for the subsequent estimates, not this qualitative identification.

## The compatible metric and ball decay

Give $E$ a Hermitian inner product invariant under the compact real form of the complex group. Then $\mathfrak k$ acts by skew-adjoint and $\mathfrak p$ by self-adjoint operators. In the frame at $gK$ use $g^{-1}$ to transport the flat fiber to this metric. For a fixed unit Lie algebra vector the infinitesimal action has operator norm $O(N)$, by restricting a tensor power of the standard module with its compact metric. Constants are independent of multiplicities.

In the moving frame the flat differential on forms is
$$
 d_E=D+T,\qquad
 T=\sum_i\epsilon_i A_i,\qquad T^*=\sum_i\iota_i A_i,
 \qquad A_i=dE(X_i)
$$
where $D$ is the exterior covariant differential of the canonical unitary connection, $X_i$ an orthonormal tangent frame and $\epsilon_i,\iota_i$ exterior multiplication and contraction. This follows by separating the compact and noncompact components of the Maurer–Cartan form. The tensor $X\mapsto dE(X)$ is parallel for the canonical connections, by $K$ equivariance on the symmetric space. In a normal frame the derivative cross terms of the Laplacian are
$$
 \sum_{ij}\big(\{\epsilon_i,\iota_j\}-\{\iota_i,\epsilon_j\}\big)A_j\nabla_i=0
$$
and derivatives of the tensor vanish. Thus
$$
 \Delta_E=DD^*+D^*D+TT^*+T^*T .
$$
For an $L^2$ harmonic $\alpha$, all four first-order or algebraic factors $D,D^*,T,T^*$ kill it. Indeed apply the quadratic form identity to a distance cutoff times $\alpha$ and let the gradient bound tend to zero. This is the needed Matsushima–Murakami splitting.

The canonical unitary connection has curvature of type $(1,1)$ since its curvature is given by $-[X,Y]_{\mathfrak k}$ and the holomorphic tangent algebra is abelian, as is its conjugate. Hence the two type components $\partial,\bar\partial$ of $D$ each square to zero. The Kähler commutator identities for this unitary connection follow in a normal unitary frame from the scalar identities, since they are first order. In particular the mixed anticommutators $\{\partial,\bar\partial^*\}$ and $\{\bar\partial,\partial^*\}$ vanish by the corresponding square-zero identities. Thus the connection Laplacian is the sum of the two type Laplacians. The same cutoff argument gives $\partial\alpha=\bar\partial\alpha=0$, whence $D^*(\omega\wedge\alpha)=0$ by the commutator with Lefschetz multiplication.

On the universal space with metric $\operatorname{tr}(Y^{-1}dZ\,Y^{-1}d\bar Z)$ use the primitive $\eta=\operatorname{tr}(Y^{-1}dX)$ as in [#7957](https://github.com/isogeny-labs/crypto/blob/1beda22dba6d822c3d0669660f1268c04fdb6fdd/research/quartic_siegel_20261212/HODGE.md). Then
$$
 \omega\wedge\alpha=D(\eta\wedge\alpha),\qquad
 |\alpha|^2\le|\omega\wedge\alpha|^2\le4|\alpha|^2 .
$$
Integration by parts with the **unitary** connection on the radius-$s$ ball gives $I(s)\le\sqrt2 I'(s)$ for $I=\int|\omega\wedge\alpha|^2$. This retains the full rate for every $E$.

To evaluate at a point use a ball of radius $c/N$. In a smooth local $K$ frame, the connection matrices and each fixed number of their derivatives have operator norm $O(N)$, from fixed smooth connection forms and the infinitesimal action. Rescale the coordinate ball by $N$. The second-order equation $(DD^*+D^*D)\alpha=0$ then has uniformly elliptic scalar leading symbol and uniformly bounded coefficients and derivatives in operator norm. Indeed first-order terms before scaling are $O(N)$ and zero-order terms $O(N^2)$. Interior elliptic and Sobolev constants can be taken independent of $r$. Apply scalar leading-part interior estimates componentwise and sum squares, absorbing the lower derivatives by interpolation on nested balls, then differentiate up to a fixed Sobolev order greater than three. Point evaluation likewise sums componentwise. In real dimension six this costs $N^6$ in the squared estimate. Combining with the ball inequality yields
$$
 |\alpha(x)|^2\ll N^6 e^{-R/\sqrt2}\int_{B_R(x)}|\alpha|^2,\quad R\ge1.
 \tag{2}
$$
The same estimates for any fixed number of derivatives have polynomial loss in $N$. Horizontal frame derivatives use the connection, vertical ones use the $K$ action of norm $O(N)$. Integrating fixed-ball local bounds on the frame quotient, with lifts counted by Haar invariance, gives global derivative bounds polynomial in $N$ times the global norm.

## Truncation without fixed infinitesimal character

We verify both modifications of [#7957's truncation](https://github.com/isogeny-labs/crypto/blob/1beda22dba6d822c3d0669660f1268c04fdb6fdd/research/quartic_siegel_20261212/HODGE.md). In the moving frame the components of a form on the sheet cover transform on the left by permutations only. The right $K$ action includes $E$. Thus the period for an unipotent radical of either maximal parabolic is still $4M$ on the full vector, and four on its squared norm. For simple root log $z$ and other root log bounded below, subtract the full principal-period average $F_0$ from the moving-frame function $F$. The polynomial box derivative bound, Euclidean Poincaré estimate and Jensen bound there now give
$$
 \int_{\mathrm{chart},z>Z}|F-F_0|^2\ll (2MN)^j e^{-2Z}\|\alpha\|_2^2,\qquad
 \int_{\mathrm{chart}}|F_0|^2\ll\|\alpha\|_2^2 .
$$
Only fixed derivative orders are used, so $j$ is absolute. Since $N\le M$ the first term is small at a sufficiently large multiple of $\log(2M)$.

For the average, let $\mathcal V$ denote smooth vectors for the right action on square-integrable scalar sheet functions. The cochain of $F$ belongs to
$$
 \operatorname{Hom}_K(\wedge^2\mathfrak p\otimes E^*,\mathcal V)
$$
by the derivative estimates. Use the relative resolution of the trivial module tensored with $E^*$. This resolves $E^*$ by relative projectives, since tensoring with a finite-dimensional representation has exact tensor-dual adjoint and preserves compact splittings. The Hom differential is $d_E$ in the moving frame. Multiplication on the resolution by a central element and the infinitesimal scalar on $E^*$ are two lifts of the same map and are chain homotopic. Hence right infinitesimal center action minus this scalar takes the closed form to an exact form with square-integrable smooth primitive. It is also coclosed, since right central action commutes with the frame differential adjoint including algebraic factors. Integration by parts gives zero. This proves the character statement on each component without a spectral multiplicity assumption.

The full unipotent average preserves these central equations. Use the radical-first parabolic projection of [#7957](https://github.com/isogeny-labs/crypto/blob/1beda22dba6d822c3d0669660f1268c04fdb6fdd/research/quartic_siegel_20261212/HODGE.md). If $\mu=(a,b)$ is the dominant weight of $E^*$, let $\rho=(2,1)$ in the $s,t$ coordinates of that proof. The dual simple directions are $H_u=(1,0)$, $H_v=(1/2,1/2)$. On a left radical-invariant function restricted to the Levi, the split derivative has an annihilating polynomial with roots
$$
 \rho(H_z)+(w(\mu+\rho))(H_z),\quad w\in W(C_2).
$$
Indeed order the positive radical first and use the compatible **opposite** positive system for highest-weight projection, so the ordinary Cartan polynomial of a central element is its Weyl-invariant polynomial evaluated at the variable minus $\rho$. Projecting in stages is compatible with this order. The product over the Weyl orbit of the linear factor in the shifted variable has invariant coefficients. On the Levi the split variable is central and the Levi half-sum vanishes on it. Substituting the infinitesimal character gives the displayed equation, also with repetitions retained. For the opposite chamber the parameter is Weyl conjugate to $\mu+\rho$. This fixes the shift sign, in particular the trivial representation allows exponent zero before weighting.

Multiplication by $e^{-\rho(H_z)z}$ absorbs the Haar density in squared norm. The shifted exponents lie in $\tfrac12\mathbf Z$ and there are at most eight counting multiplicity. For almost every remaining coordinate, Jensen leaves an $L^2$ solution on the half-line. Only negative exponents survive, with decay at least $1/2$. A gap alone would not justify uniform norm equivalence for varying exponentials. Instead translate by $2\log 2$ on this scalar solution space with its half-line $L^2$ norm. Translation is a contraction of dimension at most eight with eigenvalues at most $1/2$ in modulus. In a unitary triangular basis its $n$th power has norm $O((1+n)^7 2^{-n})$, by expanding paths with at most seven strict upper steps and every entry bounded by one. This is uniform even for repeated roots. The resulting exponential tail estimate sums over all coordinates and components without a dimension loss.

Thus a fixed fraction of harmonic mass lies on the same polynomial-height charts, including any residual contribution.

## Return count

For each sheet, evaluation in (2) has target dimension $15r$. Summing over an orthonormal family and integrating on the truncated charts uses exactly the displacement multiplicities of [#7957](https://github.com/isogeny-labs/crypto/blob/1beda22dba6d822c3d0669660f1268c04fdb6fdd/research/quartic_siegel_20261212/RETURNS.md). The coefficient metric is invariant under the combined deck and fiber action, so every lift contributes the same norm. In particular the multiplicity uses the fixed **labels** alone. With $R=(\log M)/\sqrt8$ the bound divided by $rdN^6$ is
$$
 \ll e^{-R/\sqrt2}\left(1+(1+\log M)^4
 \left[M^{-2}e^{(2\sqrt5+1)R}+M^{-1}e^{(2+1/\sqrt2)R}\right]\right).
$$
Both powers in brackets are strictly negative in $M$. This proves (1) with all representation dependence explicit. ∎
