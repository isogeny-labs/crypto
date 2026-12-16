# Rank-sensitive counting and a common arithmetic bound

Use the [distance of #7983](https://github.com/isogeny-labs/crypto/blob/8454e154b4802ee05c5fe3d9c1e4549f131ee6a0/research/quartic_axis_20261212/GEOMETRY.md), $C=1+\sqrt{(13+5\sqrt{17})/8}$ and $\delta=1/C$. Let $Y$ denote the sieve scale and $l=\log Y$. With notation as in [#7984](https://github.com/isogeny-labs/crypto/blob/9cf21a41ef13eab8c5f184fbccc78a5ed8368993/research/quartic_unfold_20261212/AVERAGE.md) we propose average absolute dimension bounds
$$
 O(DN^3Y^{10-v\delta}),\qquad O(DN^3Y^{6-11/50}l)
 \tag{1}
$$
at normalized compact weights seven and eight for fixed $2.2\le v<5/2$ and $N\le Y$. Here $D$ is angular dimension and $N$ one plus angular partition size. Constants may depend on the strict margin in $v$. We give two proofs for the higher-rank contribution, the first covering $v<240/109$ and the second the whole stated range. [pcc:unverified]

## Common setup

Take two independent uniform squarefree fifteen-prime products $m,n\in[Y/2,Y]$ in the fixed bands of [COUNT.md](COUNT.md). A prescribed divisor $z$ has frequency $O(l/z)$ and $O(1/z)$ for a proper divisor. For $h=(m,n)$ the moments $\mathbf E h\ll l$ and $\mathbf E h^\delta\ll1$ follow by divisor expansion and separating the diagonal. Use $U=1$ for $h=1$ and dyadic $U\le h<2U$ otherwise. Retain the probabilities of these events.

At seven put $T=vl-\log U$. By [the common charts](https://github.com/isogeny-labs/crypto/blob/2d9abb2c1ed1486553eeac17e6487b3fc78fdecf/research/quartic_average_20261212/AVERAGE.md) and [stress evaluation](https://github.com/isogeny-labs/crypto/blob/8454e154b4802ee05c5fe3d9c1e4549f131ee6a0/research/quartic_axis_20261212/GEOMETRY.md), extract $DN^3Y^{-v\delta}$. It suffices to bound by $O(Y^{10})$ the sum of the average integrated fixed counts for displacements $F\le2T$, weighted by $U^\delta$. Identity fits by the fractional moment. We write $\ll_*$ for estimates allowing fixed powers of $l$ on terms with strict power margins. All local bounds permit deletions.

Put $A=\gamma-I$ on the symplectic four-space. The real conjugate of $\gamma$ and its exterior square have norms bounded by $E=e^{2T/5}$ and $J=e^{100T/151}$. In particular $|\operatorname{tr}A|\ll E$ and $|\det A|\ll J$ by expansion in exterior traces and reciprocity. The charts and the matrices have polynomial height in $Y$, uniformly since $T\asymp l$ in all ranges.

## Arithmetic at ranks three and four

Consider nonunipotents with rational rank of $A$ at least three, except $\gamma=-I$. The latter costs $O(Y^6 U^\delta)$ per range. Call a band prime exceptional if $\operatorname{rank}_q A\le2$ or $\gamma=-I\bmod q$. A nonzero third minor and a nonzero entry of $\gamma+I$ bound the number of exceptional primes at a fixed matrix. For $m$ let $z_m$ be their product within $m$, $d_m$ the product for ranks at most one, and $a_m$ that for rank zero. Put $x_m=d_m a_m$ and likewise for $n$.

The fixed count for $m$ is $\ll Y^2 z_m x_m$. Indeed the two stationary coordinates extend the one-eigenspace by two. Off the exceptional set all eigenspaces have dimension at most three, since any other four-dimensional eigenspace forces scalar action on the moving coordinates. At a prime of rank two or scalar minus the bound costs one extra power, at rank one two, and at rank zero three. On prescribing the exceptional subsets, the factors $z_m z_n$ are canceled up to $O(l^2)$ by the two independent divisor frequencies. This argument is pointwise at each matrix on the common charts. In particular one must first bound $x_m x_n$ **under the original range condition** if using $h<2U$, then drop the range indicator for this frequency estimate. There are boundedly many possible subset choices before integration.

Two divisibilities hold simultaneously,
$$
 x_m\mid\operatorname{tr} A,\qquad x_m^2\mid\det A.
$$
At rank one modulo $q$ the one-eigenspace has dimension three, so the characteristic polynomial has only eigenvalue one by determinant one. The determinant of $A$ is divisible by $q^3$ by rank. At rank zero the trace difference is divisible by $q^2$ by expanding $\det(I+A)=1$, and $\det A$ by $q^4$.

## First estimate using the two ranks separately

**Rank four.** Here $\det A\ne0$, so $x_m x_n\le|\det A|\ll J$. The all-return bound gives
$$
 \ll_* Y^4 U^\delta e^{(2+100/151)T}.
$$
It fits if $(2+100/151)v<6$.

**Rank three.** Here $\det A=0$ but $\operatorname{tr}A\ne0$, since trace four and a root one in a reciprocal quartic force unipotence. Thus $x_m x_n\ll E^2$. Retain the rank restriction through the next integrated count.

For any finite-index subgroup of index $d$ the integrated count at this displacement satisfies
$$
 I_d(T)\ll_* e^{2T}/d+e^{17T/10}.
$$
Use [#7981's periodization](https://github.com/isogeny-labs/crypto/blob/df203d4f4d6e0b00dc7105d3201dcd1ca2880f8c/research/quartic_mixing_20261212/COVERS.md) with [#7983's integrated exponent](https://github.com/isogeny-labs/crypto/blob/8454e154b4802ee05c5fe3d9c1e4549f131ee6a0/research/quartic_axis_20261212/GEOMETRY.md). A mass-one right compact-invariant bump at the original center on the subgroup quotient has constant squared norm $1/(d\,\mathrm{vol}(\Gamma\backslash G))$ in unnormalized Haar measure. The full squared norm is bounded by the full-group displacement-two count. Its integral costs two chart logarithms by root-width packing. Enlarging $F$ by six covers both ends. The nonconstant estimate is uniform over the orthogonal complement of constants by [the rotation argument](https://github.com/isogeny-labs/crypto/blob/df203d4f4d6e0b00dc7105d3201dcd1ca2880f8c/research/quartic_mixing_20261212/MIXING.md), and the density times decay is bounded up to a polynomial by $e^{17F/20}$. No displaced cusp truncation or level-dependent polynomial is introduced.

Choose a prime $Q\asymp e^{3T/40}$ by Bertrand. Reduction is transitive on nonzero vectors by symplectic transvections, so each vector stabilizer has index $Q^4-1$. Every rank-three $A$ has at least $Q-1$ nonzero kernel vectors after reduction. Sum over the $Q^4-1$ stabilizers and divide by $Q-1$. The integrated count of such returns is at most
$$
 \ll_* Q^{-1} e^{2T}+Q^3 e^{17T/10}\ll_*e^{77T/40}.
$$
The error includes every stabilizer. The prime is purely auxiliary and may vary with the range. The resulting rank-three cost is
$$
 \ll_* Y^4 U^\delta e^{109T/40}.
$$
The two exponents on $U$ after substitution are negative. Both estimates have strict slack at $v=2.2$ and $2.2017$. This already breaks the previous $15/7$ limit.

## Second estimate using the common multiple

For the same fixed matrix, let $w=[x_m,x_n]$ be the least common multiple. The two divisibilities imply $w\mid\operatorname{tr} A$ and $w^2\mid\det A$ by prime valuations. Since $x_m\mid m^2$ and $x_n\mid n^2$,
$$
 x_m x_n=w(x_m,x_n)\le w h^2\le4wU^2.
$$
This remains valid if a prime is exceptional in both members with full identity multiplicity. A single factor $h$ would not suffice. At rank three $w\ll E$, and at rank four $w\ll\sqrt J$. Apply the ordinary integrated count at index one in both cases. The resulting estimates after paying for the exceptional subsets are

| Rank | Bound up to fixed log powers | Power of $U$ |
|---|---|---|
| Three | $Y^4 U^{2+\delta} e^{(2+2/5)T}$ | $\delta-2/5$ |
| Four | $Y^4 U^{2+\delta} e^{(2+50/151)T}$ | $\delta-50/151$ |

Both $U$ exponents are negative since $\delta<0.328<50/151$. The powers of $Y$ are below ten for $v<5/2$. Combining the shared charge with the full vector gain would instead give $U^{\delta-13/40}$ at rank three, a positive exponent. The displayed estimates need no such combination.

## Other returns at seven

Use [#7984's lower-rank argument](https://github.com/isogeny-labs/crypto/blob/9cf21a41ef13eab8c5f184fbccc78a5ed8368993/research/quartic_unfold_20261212/AVERAGE.md), with $c=[a_m,a_n]$. The factor $a_m a_n$ is at most $c^2$. At rank at least two a nonzero second minor bounds the number of primes of rank at most one, and divisor frequencies pay $d_m d_n$ as there. At rank one sum the bounded choices of divisors per pair. The resulting costs, allowing fixed log powers, are

| Type | Bound |
|---|---|
| Unipotent line | $Y^8 U^\delta E^2$ |
| Higher unipotents | $Y^6 U^\delta e^{(2+1/\sqrt2)T/2.1}\sum_{c\le Y^2}c^{-1}$ |
| Nonunipotent rank two | $Y^6 U^\delta E^{7/2}\sum_{c\le Y^2} c^{-2}$ |

These use [the separate unipotent bounds](https://github.com/isogeny-labs/crypto/blob/8454e154b4802ee05c5fe3d9c1e4549f131ee6a0/research/quartic_axis_20261212/PACKING.md) and [the audited plane integral](AUDIT.md). All powers of $U$ are negative and the strict tests are $4v/5<2$, $(2+1/\sqrt2)v/2.1<4$ and $7v/5<4$. Thus all fixed logarithms are absorbed and no leading-radius log correction is needed.

## Eight and the other weights

Take $T=(11/50)Cl$. Use [the signed quotient argument](https://github.com/isogeny-labs/crypto/blob/9cf21a41ef13eab8c5f184fbccc78a5ed8368993/research/quartic_unfold_20261212/AVERAGE.md) with the [pair check](AUDIT.md). For $t(w)$ the product of distinct scalar primes of either sign in $w$, the charge is $\ll Y^4 h\,t(mn)t(h)$. Off the two global signs the scalar band set is bounded. At fixed gcd $h$, prescribing scalar subsets of the two quotients with products $a,b$ costs $O(l^2/(h^2 ab))$. Since $t(mn)=t(h)ab$, this gives $\mathbf E[h\,t(mn)]\ll l^2\sum_{h\le Y}t(h)/h\ll_*1$ by divisor expansion.

When neither sign is unipotent, $t(h)\ll E$ by the trace-square difference from 16 or the signed determinant at trace $\pm4$. This costs $\ll_* Y^4 e^{12T/5}$ with $(12/5)(11/50)C<2$. For noncentral signed unipotents use $t(h)\le Y$ and the separate unipotent count. This costs $\ll_*Y^5 e^{(2+1/\sqrt2)T/2.1}$ with $(2+1/\sqrt2)(11/50)C/2.1<1$. The global signs contribute $O(Y^6\mathbf E h)=O(Y^6 l)$ before decay. Multiplication by $e^{-\delta T}=Y^{-11/50}$ gives (1). The [nonharmonic bounds](https://github.com/isogeny-labs/crypto/blob/30614b62f84006168ec268248b59fb2528650dcb/research/quartic_stress_20261212/RETURNS.md) $O(DY^8l)$ and $O(DY^{11/2}l)$ fit, and lower weights use $O(DY^{10})$. ∎
