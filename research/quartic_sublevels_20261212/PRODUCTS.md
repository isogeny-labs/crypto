# Original-center multiplicity and a sharp shear bound

Let $G_0=\mathrm{Sp}_4(\mathbf R)$, $K=U(2)$, and use [the domain notation](DOMAIN.md). Write $S_T=\{a\in G_0:F(a)<T\}$ for the full preimage and
$$
 R(T)=\sup_{a\in S_T} X(a).
$$
Then
$$
 R(T)=\frac{T-d\log T}{v}+O(1),\qquad d=C\sigma_*/2 . \tag{1}
$$
Indeed apply (1) of [DOMAIN.md](DOMAIN.md), splitting at $X=T/(2v)$ for the upper bound. For the lower bound take $X=(T-d\log T)/v-A$ on the characteristic ray with $A$ sufficiently large and fixed. We propose that (1) is the smallest possible up to bounded errors under the uniform pointwise comparison below. [pcc:unverified]

## What replaces the triangle inequality

At a lift of the center $gK$, suppose $gaK$ and $gbK$ are in the evaluation region and $\gamma gaK=gbK$. Then
$$
 g^{-1}\gamma g=bka^{-1}\in S_T S_T^{-1}
$$
for some $k\in K$, since $S_T$ is bi-invariant under $K$. In particular the product acts at the **original center**. It satisfies
$$
 F_0(g^{-1}\gamma g)<2T,\qquad
 \|g^{-1}\gamma g\|\le e^{R(T)}\ll e^{T/v}T^{-d/v}. \tag{2}
$$
The first assertion uses subadditivity of the homogeneous $F_0$ and $F_0\le F$ on each input. The second uses $\|a^{-1}\|=\|a\|=e^{X(a)/2}$ by reciprocal singular values. No claim that $F(g^{-1}\gamma g)<2T$ is made.

Fix one representative among all lifts of a quotient point in the evaluation region. The others are obtained by distinct elements of the sheet stabilizer, all satisfying (2). Thus the multiplicity is bounded by the number of such returns, including identity. This works almost everywhere and an ineffective central action only overcounts. On a fixed base chart, summing over sheets replaces the stabilizer indicator by the number of labels fixed by $\gamma$. Applying the [squared evaluation estimate](FIELD.md) to any unit vector in the harmonic space therefore bounds the squared norm of the evaluation operator by the multiplicity bound times $O(N^3e^{-T/C})$. Its squared Hilbert-Schmidt norm is at most this bound times the fiber dimension. That dimension is fifteen times coefficient rank for two-forms. Sum with the original algebraic multiplicities.

As in [#7972](https://github.com/isogeny-labs/crypto/blob/2d9abb2c1ed1486553eeac17e6487b3fc78fdecf/research/quartic_average_20261212/AVERAGE.md), integrate on the same fixed charts with simple root logs bounded by a sufficiently large multiple of $l=\log Y$, now using $Y$ for sieve scale. The [cusp argument](https://github.com/isogeny-labs/crypto/blob/12518584035422c982cd13371a59e8ba2e3a9382/research/quartic_siegel_20261212/HODGE.md) captures a fixed fraction of each global norm at the centers. The period divides $4M$ for retained radical $M\le Y^2$, the nonconstant-mode estimates cost fixed powers of $MN$ with $N\le Y$, and the constant-mode translation estimate is independent of the domain. Neither the rescaled centered elliptic estimate nor these global truncation estimates use its shape. The two-lift argument counts the full lifted integral with multiplicity and does not truncate the displaced points. In particular it introduces no new cusp charts. The chart representatives $g,g^{-1}$ have polynomial height in $Y$. For $T\asymp l$ so do all counted integral matrices by (2). A specified nonzero minor or entry difference has boundedly many prime divisors in a band of fixed positive powers of $Y$.

Thus for angular dimension $D_0$, the interior term at seven costs at most a constant times
$$
 D_0 N^3 e^{-T/C} \int\sum_{\gamma\text{ satisfying (2)}}\#\operatorname{Fix}(\gamma)\,dx . \tag{3}
$$
Here the charts include a bounded-volume base and the group can be enlarged to the full integral group by positivity and invariance of the fixed counts under integral conjugation, as in [the earlier reduction](https://github.com/isogeny-labs/crypto/blob/3a7bc8bdd821d6f40e7da61822ad445d37a32fc9/research/quartic_flux_20261212/RETURNS.md). Use [RETURNS.md](RETURNS.md) for the average.

## Exact interval for real transvections

This part applies to any bi-$K$-invariant $S_T$. A rank-one symplectic difference from identity is $u f$ with $f$ proportional to symplectic pairing with $u$, by preservation of the pairing. In an orthonormal symplectic frame starting with $u/|u|$ and its complex partner it is a shear of size $j$ on the first plane and identity on the other. The moving block's Gram trace is $2+j^2$, its determinant one. Its norm $m\ge1$ satisfies $|j|=m-m^{-1}$. Thus
$$
 \sup\{|j|:\text{such a transvection lies in }S_T S_T^{-1}\}
 = e^{R(T)}-e^{-R(T)}. \tag{4}
$$
For the upper bound use the operator norm in (2). For the reverse, choose any $(X,Y)$ occurring in $S_T$. Use a diagonal representative with blocks $D_X=\operatorname{diag}(e^{X/2},e^{-X/2})$ and $D_Y$. Its inverse is in the same double coset by quarter turns. Thus the product set contains the block product $D_X R_\theta D_X$ in the first plane and $D_Y R_{\pi/2}D_Y$ in the second, using independent rotations. The latter is compact. The former has Gram trace
$$
 2+(e^X-e^{-X})^2\cos^2\theta .
$$
It has the same ordered singular values as the shear of either sign with $|j|=(e^X-e^{-X})|\cos\theta|$. Cartan decomposition and bi-invariance put that shear in the product set. This realizes the entire open interval up to the supremum. The endpoint need not belong to the open domain.

## Optimality of the uniform geometric cutoff

Allow any fixed proper invariant radial exhaustion comparable to $r$, globally Lipschitz on the flat, satisfying the [primitive tests of #7999](https://github.com/isogeny-labs/crypto/blob/34920fa97c21f95f9c79becf3556736873ccebce/research/quartic_dual_20261212/README.md) with the same $C$, uniformly positive exterior bulk, bounded speed or bounded bulk, and integrable dyadic error envelope. Retain the given compact symmetries. The proof up to reflection in [#7999](https://github.com/isogeny-labs/crypto/blob/34920fa97c21f95f9c79becf3556736873ccebce/research/quartic_dual_20261212/KERNEL.md) applies. In detail, compact averaging uses invariance of the exhaustion and the primitive family. The bounded flat gradient needed to divide the boundary comparison is assumed here directly. The [two-column inequality](https://github.com/isogeny-labs/crypto/blob/34920fa97c21f95f9c79becf3556736873ccebce/research/quartic_dual_20261212/DUAL.md) is local and uses no stable norm. Starting one positive profile at a fixed large section supplies positive weighted flux, bounded below independently of the terminal $X$ by the integrable error and inward endpoint signs. The kernel integral is $O(X^{\sigma_*/2})$ and the flux row is bounded above. Consequently at some point of each large section
$$
 e^{-(F(X,Y)-vX)/C}\gg X^{-\sigma_*/2},\qquad
 F(X,Y)\le vX+d\log X+O(1).
$$
We stop here, before reflection, without assuming $F\ge vX$ or $P\le1$. Substituting the same test $X$ as in (1) proves $R(T)\ge(T-d\log T)/v-O(1)$. Together with (4) this proves sharpness up to constant factors for the largest **real** shear between two points under these assumptions. It implies no matching lower bound for an arithmetic fixed-label integral or for class counts. ∎
