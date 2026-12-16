# The principal estimate with separate entry and area bounds

Use [the distance $F$](GEOMETRY.md) and the fixed truncated charts of [#7972](https://github.com/isogeny-labs/crypto/blob/2d9abb2c1ed1486553eeac17e6487b3fc78fdecf/research/quartic_average_20261212/PACKING.md), with $T\asymp l=\log Y_{\rm sieve}$. We propose the following integrated bound on **nonunipotent** returns $\gamma\equiv I\bmod c$ with $F(gK,\gamma gK)\le 2T$ for odd squarefree $c$,
$$
 I_c(T)\ll_*e^{2T}c^{-5/2}. \tag{1}
$$
Here $\ll_*$ absorbs fixed powers of $l$. [pcc:unverified]

## Radius and divisibilities

At $F\le 2r$ the singular values of the real conjugate are $e^{\pm X/2},e^{\pm Y/2}$. The operator norms on vectors and exterior squares are bounded respectively by
$$
 E=e^{2r/5},\qquad D=e^{100r/151}.
$$
In particular $\sqrt D\le E$. For $A=\gamma-I$ the trace is $O(E)$ and the determinant is $O(D)$ by the exterior-power expansion and reciprocity. These two invariants are divisible by $c^2,c^4$ respectively, the first by expanding $\det(I+A)=1$. If both vanish then the reciprocal characteristic polynomial is $(Z-1)^4$. Thus a nonunipotent in the original count requires $c\ll e^{T/5}$.

Take $r=(5/2)\log c$ for large $c$. At $F\le2r$ we have $E=c$ and $D=c^{250/151}$. The divisibilities now force unipotence. We show the integrated count at this smaller displacement, including identity, is $\ll_*1$.

## Unfolding at level $c$

Use the [unipotent coordinates of #7957](https://github.com/isogeny-labs/crypto/blob/12518584035422c982cd13371a59e8ba2e3a9382/research/quartic_siegel_20261212/UNIPOTENT.md). The fixed charts map with bounded multiplicity into the region on the integral quotient with shortest vector of $g^{-1}\mathbf Z^4$ at least $e^{-L}$ for $L=O(l)$. Keep this condition on the unfolded domains. According to Jordan type the canonical image line, image Lagrangian plane or regular kernel flag is rational and can be moved to standard position by an integral symplectic matrix. Unfold the positive sum by this object. The level survives integral conjugation.

Write $U(S)$ for the upper symmetric shear with identity diagonal blocks, $M(A)=\operatorname{diag}(A,A^{-t})$ and $A_x$ for the two-dimensional upper shear of parameter $x$. Use
$g=U(T_0)M(A_x)M(\operatorname{diag}(e^s,e^t))k$.
Haar density in these coordinates is proportional to $e^{-4s-2t}$. The shortest-vector condition gives $s\le L$ from $e_1$ and $s+t\le 2L+O(1)$ by the covolume of the inverse image of the first integral plane.

**Line.** The unfolded element is $U(\operatorname{diag}(b,0))$ with $b\in c\mathbf Z$ nonzero. The entry constraint implies $|b|e^{-2s}\le E$. After integrating the compact radical quotient and finite-volume rank-one Levi quotient the bound is
$$
 \ll \sum_{0\ne b\in c\mathbf Z}\int_{|b|e^{-2s}\le E} e^{-4s}ds
 \ll E^2/c^2=1 .
$$

**Plane.** Write the element as $U(cS)$ with symmetric integral matrix $S$ having entries $a,b,d$ and $ad-b^2\ne0$. The radical variable integrates out. Put $z=s+t$, $w=s-t$. Binary reduction gives $|x|\ll1$, $w\ge-C_0$ for an absolute constant. The density becomes proportional to $e^{-3z-w}$. Conjugation by $M(A_x)$ replaces $S$ by $A_{-x}SA_{-x}^t$. With $B=Ee^z/c$, $J=De^{2z}/c^2$ the necessary entry and minor conditions are
$$
 |a-2xb+x^2d|\le Be^w,\quad |b-xd|\le B,\quad |d|\le Be^{-w},
 \qquad 1\le |ad-b^2|\le J.
$$
The last condition uses the upper-right two-by-two minor after diagonal scaling. Consequently
$$
 \log c-\tfrac12\log D\le z\le 2L+O(1),\qquad -C_0\le w\le2L-z.
$$
Both lengths are $O(1+L+r)$ and $B\ge\sqrt J\ge1$.

* If $d\ne0$ there are $O(B)$ possible $b$ per $d$ and at most $1+2J/|d|$ possible $a$ by the determinant interval. Summing gives $\ll_* B^2 e^{-w}+BJ$. The density turns the first term into $(E/c)^2e^{-z-2w}\ll E^2\sqrt D/c^3$ and the second into $ED e^{-w}/c^3\ll ED/c^3$.
* If $d=0$ then $1\le|b|\le\sqrt J$. For each $b$ there are $O(Be^w)$ choices of $a$. After multiplying by density the result is $\ll E\sqrt D e^{-z}/c^2\le ED/c^3$. The bound on $w$ from the shortest-vector cutoff is needed since this estimate is independent of $w$.

The total is $\ll_* (E^2\sqrt D+ED)/c^3$. Its powers at the small radius are $-1+125/151$ and $-2+250/151$, both negative. Replacing both constraints by the Riemannian radius $r/2.1$ would give a positive power from $(2+1/\sqrt2)(2.5/2.1)-3$.

**Regular flag.** Here the Riemannian parameter $R=r/2.1$ does suffice. Apply [the regular-flag integral](https://github.com/isogeny-labs/crypto/blob/12518584035422c982cd13371a59e8ba2e3a9382/research/quartic_siegel_20261212/UNIPOTENT.md) before weakening the level power. The two period integrations in the first and cross entries supply $c^{-2}$. The two nonzero simple entries sum with reciprocal weights over multiples of $c$, giving another $c^{-2}$ up to logs. The remaining maximal unipotent volume is $O(e^{(\sqrt5+1/10)R})$. Hence the power is at most $(\sqrt5+1/10)25/21-4<0$.

## Covering at the original center

For bounded $c$ use [the integrated count](GEOMETRY.md). Otherwise $1<r<2T$ in the nonempty range. Retract along a radial geodesic by up to $r-1$ and take a unit net on the ball of radius $2T-r+1$. Its cardinality is $\ll_* e^{2T-r}$ by disjoint half-balls and the volume bound. In each radius-$r$ ball compare all representatives with one of them. Their differences lie in the principal subgroup and move the **original** point by $F$ at most $2r$. The number in each ball is bounded pointwise by that same small-displacement count. Integrate after multiplying by the net size. This proves (1) without a cusp cutoff at any displaced center. ∎
